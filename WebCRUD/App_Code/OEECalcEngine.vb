Imports System.Data
Imports System.Data.SqlClient
Imports System.Configuration

' ============================================================
' OEECalcEngine.vb  (v3 — fix: hilangkan named tuple, compatible
'                    dengan .NET Framework versi lama / VB classic)
'
' Pengganti sp_Daily_CalcOEE — sumber data baru:
'   - Andon      : GSCMES_PEL.dbo.ANDONHistory   (129.223, live)
'   - SPT        : GSCMES_PEL.dbo.ESIMHistory    (129.223, live)
'   - UT         : DB_Drive1.dbo.tbl_UnitList    (128.50, lokal)
'   - Reference  : DB_Drive1.dbo.MasterStation   (128.50)
'
' Output tetap granular: 1 baris = 1 TxDate + LineName + StationDesc
' di tabel Daily_OEE (128.50) — TIDAK ADA PERUBAHAN STRUKTUR TABEL.
' Dashboard (OEEDailyDash.aspx.vb) TIDAK PERLU DIUBAH.
'
' BD_Hours Andon = (PeriodAck + PeriodNorm) / 3600.0
' SPT ESIMHistory = SUM(SPT) / 60.0   (kolom SPT dalam satuan menit)
' DMH tbl_UnitList = sudah dalam jam (tidak perlu dibagi lagi)
' LineName SUDAH SAMA antara MasterStation (128.50) dan Nodes (129.223)
'   — tidak perlu mapping table.
'
' FIX v3 vs v2:
'   - Named tuple (Group As String, Keywords As String()) DIHAPUS
'     karena menyebabkan BC30370/BC30035 di compiler project ini.
'     Diganti dengan Class StationGroupRule kecil — 100% compatible
'     VB.NET classic (WebForms .NET Framework).
'   - Class name disamakan dengan nama file: OEECalcEngine
'     (sebelumnya OeeCalcEngine, menyebabkan BC30002 not defined
'      karena casing/nama tidak konsisten dengan referensi di
'      CalcOEETrigger.aspx.vb).
' ============================================================
Public Class OEECalcEngine

    Private ReadOnly GscmesConnStr As String =
        ConfigurationManager.AppSettings("GSCMESConnStr")
    Private ReadOnly DriveConnStr As String =
        ConfigurationManager.AppSettings("DriveConnStr")

    ' ══════════════════════════════════════════════════════════
    '  STATION GROUP RULE — pengganti named tuple.
    '  Tambah instance baru di STATION_GROUP_KEYWORDS jika ada
    '  tipe station baru (misal "Laser Marking", "Screwing", dst).
    ' ══════════════════════════════════════════════════════════
    Private Class StationGroupRule
        Public Group As String
        Public Keywords As String()
        Public Sub New(g As String, k As String())
            Group = g
            Keywords = k
        End Sub
    End Class

    ' Urutan penting: yang lebih spesifik letakkan lebih dulu.
    Private Shared ReadOnly STATION_GROUP_KEYWORDS As List(Of StationGroupRule) = BuildStationGroupKeywords()

    Private Shared Function BuildStationGroupKeywords() As List(Of StationGroupRule)
        Dim list As New List(Of StationGroupRule)
        list.Add(New StationGroupRule("Hipot", New String() {"hipot", "pre test", "reliability"}))
        list.Add(New StationGroupRule("UHT", New String() {"uht", "post", "final"}))
        ' Tambah baris baru di sini untuk tipe station lain, contoh:
        ' list.Add(New StationGroupRule("Laser", New String() {"laser", "marking"}))
        ' list.Add(New StationGroupRule("Screwing", New String() {"screw"}))
        Return list
    End Function

    ' Issue keyword → StationGroup mapping (replikasi "Pre Tester"/"Final Tester" di SP asli)
    Private Shared ReadOnly ISSUE_TO_GROUP As List(Of StationGroupRule) = BuildIssueToGroup()

    Private Shared Function BuildIssueToGroup() As List(Of StationGroupRule)
        Dim list As New List(Of StationGroupRule)
        list.Add(New StationGroupRule("Hipot", New String() {"pre tester"}))
        list.Add(New StationGroupRule("UHT", New String() {"final tester"}))
        ' Tambah baris baru jika ada Issue baru yang map ke group lain
        Return list
    End Function

    ' ── Data holder classes ───────────────────────────────────
    Private Class StationInfo
        Public Sector As String
        Public LineName As String
        Public StationDesc As String
        Public StationGroup As String = ""   ' "" = tidak masuk grup cavity manapun (non-cavity station)
        Public CavityNum As Integer = 0      ' 0 = bukan station bercavity spesifik
    End Class

    Private Class AndonRow
        Public LineName As String
        Public Issue As String
        Public BDHours As Double
        Public CommentCavity As Integer
    End Class

    Private Class SptRow
        Public LineName As String
        Public SptTotal As Double
        Public DtTotal As Double
    End Class

    Private Class UtRow
        Public StationDesc As String
        Public UTGood As Double
        Public UTBad As Double
    End Class

    Public Class CalcResult
        Public DatesProcessed As Integer
        Public RowsUpserted As Integer
        Public UnmatchedDTHours As Double = 0.0   ' total DT Andon yang tidak ketemu station cavity-nya
        Public ErrorMsg As String = ""
        Public Success As Boolean = True
    End Class

    ' ══════════════════════════════════════════════════════════
    '  ENTRY POINT — proses range tanggal (weekday saja jika diminta)
    ' ══════════════════════════════════════════════════════════
    Public Function Run(dtFrom As Date, dtTo As Date,
                         Optional weekdaysOnly As Boolean = False) As CalcResult
        Dim result As New CalcResult()

        Try
            Dim stations = LoadMasterStation()
            ' Cavity count per Line + StationGroup, key "LineName|Group" -> jumlah station
            Dim cavCount = BuildCavityCount(stations)

            Dim d = dtFrom.Date
            While d <= dtTo.Date
                If Not weekdaysOnly OrElse
                   (d.DayOfWeek <> DayOfWeek.Saturday AndAlso d.DayOfWeek <> DayOfWeek.Sunday) Then
                    Dim unmatched As Double = 0.0
                    Dim rows = CalcOneDate(d, stations, cavCount, unmatched)
                    result.RowsUpserted += UpsertDailyOEE(rows)
                    result.UnmatchedDTHours += unmatched
                    result.DatesProcessed += 1
                End If
                d = d.AddDays(1)
            End While

        Catch ex As Exception
            result.Success = False
            result.ErrorMsg = ex.Message
        End Try

        Return result
    End Function

    ' ══════════════════════════════════════════════════════════
    '  LOAD MASTER STATION (128.50) — sekali, dicache di memory
    ' ══════════════════════════════════════════════════════════
    Private Function LoadMasterStation() As List(Of StationInfo)
        Dim list As New List(Of StationInfo)
        Using conn As New SqlConnection(DriveConnStr)
            conn.Open()
            Using cmd As New SqlCommand(
                "SELECT Sector, LineName, StationDesc FROM MasterStation WHERE IsActive = 1", conn)
                Using dr = cmd.ExecuteReader()
                    While dr.Read()
                        Dim sd = dr("StationDesc").ToString()
                        Dim sdLow = sd.ToLower()
                        Dim si As New StationInfo
                        si.Sector = dr("Sector").ToString()
                        si.LineName = dr("LineName").ToString()
                        si.StationDesc = sd
                        si.StationGroup = DetectStationGroup(sdLow)
                        si.CavityNum = DetectCavityFromStationDesc(sdLow)
                        list.Add(si)
                    End While
                End Using
            End Using
        End Using
        Return list
    End Function

    ' Deteksi group berdasarkan STATION_GROUP_KEYWORDS — urutan list = priority
    Private Function DetectStationGroup(sdLow As String) As String
        For Each entry In STATION_GROUP_KEYWORDS
            For Each kw In entry.Keywords
                If sdLow.Contains(kw) Then Return entry.Group
            Next
        Next
        Return ""   ' tidak masuk grup manapun = non-cavity station
    End Function

    Private Function DetectGroupFromIssue(issueLow As String) As String
        For Each entry In ISSUE_TO_GROUP
            For Each kw In entry.Keywords
                If issueLow.Contains(kw) Then Return entry.Group
            Next
        Next
        Return ""
    End Function

    Private Function DetectCavityFromStationDesc(sdLow As String) As Integer
        If sdLow.Contains("uht1") OrElse sdLow.Contains("uht #1") OrElse sdLow.Contains("uht 1") OrElse
           sdLow.Contains("hipot #1") OrElse sdLow.Contains("1-1") OrElse sdLow.Contains("test 1") Then Return 1
        If sdLow.Contains("uht2") OrElse sdLow.Contains("uht #2") OrElse sdLow.Contains("uht 2") OrElse
           sdLow.Contains("hipot #2") OrElse sdLow.Contains("2-1") OrElse sdLow.Contains("test 2") Then Return 2
        If sdLow.Contains("uht3") OrElse sdLow.Contains("uht #3") OrElse sdLow.Contains("uht 3") OrElse
           sdLow.Contains("hipot #3") Then Return 3
        Return 0
    End Function

    ' Hitung jumlah cavity per LineName + StationGroup
    ' Key: "LineName|StationGroup" -> jumlah station dengan group itu di line tersebut
    Private Function BuildCavityCount(stations As List(Of StationInfo)) As Dictionary(Of String, Integer)
        Dim dict As New Dictionary(Of String, Integer)
        For Each st In stations
            If st.StationGroup = "" Then Continue For
            Dim key = st.LineName & "|" & st.StationGroup
            If Not dict.ContainsKey(key) Then
                dict(key) = 0
            End If
            dict(key) += 1
        Next
        Return dict
    End Function

    ' ══════════════════════════════════════════════════════════
    '  KALKULASI SATU TANGGAL
    ' ══════════════════════════════════════════════════════════
    Private Function CalcOneDate(txDate As Date,
                                  stations As List(Of StationInfo),
                                  cavCount As Dictionary(Of String, Integer),
                                  ByRef unmatchedDT As Double
                                  ) As List(Of Dictionary(Of String, Object))

        Dim yearNum = txDate.Year
        Dim monthNum = txDate.Month
        Dim weekNum = ISOWeek(txDate)
        Dim dayNum = CInt(((CInt(txDate.DayOfWeek) + 6) Mod 7) + 1)

        Dim andonRows = LoadAndonForDate(txDate)
        Dim sptRows = LoadSptForDate(txDate)
        Dim sptByLine As New Dictionary(Of String, SptRow)
        For Each s In sptRows
            sptByLine(s.LineName) = s
        Next

        Dim utRows = LoadUtForDate(txDate)
        Dim utByStation As New Dictionary(Of String, UtRow)
        For Each u In utRows
            utByStation(u.StationDesc) = u
        Next

        ' Key: "LineName|StationGroup|CavityNum" -> total DT_Hours (exact cavity assignment)
        Dim andonByExactCavity As Dictionary(Of String, Double) = Nothing
        Dim thisUnmatched As Double = 0.0
        AssignAndAggregateAndon(andonRows, cavCount, andonByExactCavity, thisUnmatched)
        unmatchedDT += thisUnmatched

        Dim output As New List(Of Dictionary(Of String, Object))

        For Each st In stations
            Dim utGood As Double = 0
            Dim utBad As Double = 0
            If utByStation.ContainsKey(st.StationDesc) Then
                utGood = utByStation(st.StationDesc).UTGood
                utBad = utByStation(st.StationDesc).UTBad
            End If
            Dim rt = utGood + utBad

            Dim spt As Double = 0
            Dim pot As Double = 0
            If sptByLine.ContainsKey(st.LineName) Then
                Dim lineSpt = sptByLine(st.LineName).SptTotal
                Dim lineDt = sptByLine(st.LineName).DtTotal
                If st.StationGroup <> "" Then
                    Dim cavKey = st.LineName & "|" & st.StationGroup
                    Dim cavN As Integer = 1
                    If cavCount.ContainsKey(cavKey) Then cavN = cavCount(cavKey)
                    spt = lineSpt / cavN
                    pot = lineDt / cavN
                Else
                    spt = lineSpt
                    pot = lineDt
                End If
            End If

            ' Downtime — EXACT match by LineName + StationGroup + CavityNum
            Dim downtime As Double = 0
            If st.StationGroup <> "" AndAlso st.CavityNum > 0 Then
                Dim exactKey = st.LineName & "|" & st.StationGroup & "|" & st.CavityNum.ToString()
                If andonByExactCavity.ContainsKey(exactKey) Then
                    downtime = andonByExactCavity(exactKey)
                End If
            End If

            Dim upt = Math.Max(0.0, spt - downtime)

            Dim availability As Object = DBNull.Value
            If spt > 0 Then availability = upt / spt

            Dim performance As Object = DBNull.Value
            If upt > 0 Then performance = rt / upt

            Dim quality As Object = DBNull.Value
            If rt > 0 Then quality = utGood / rt

            Dim oee As Object = DBNull.Value
            If spt > 0 AndAlso rt > 0 Then oee = utGood / spt

            If spt = 0 AndAlso rt = 0 AndAlso downtime = 0 Then Continue For

            Dim rowDict As New Dictionary(Of String, Object)
            rowDict("TxDate") = txDate
            rowDict("YearNum") = yearNum
            rowDict("MonthNum") = monthNum
            rowDict("WeekNum") = weekNum
            rowDict("DayNum") = dayNum
            rowDict("Sector") = st.Sector
            rowDict("LineName") = st.LineName
            rowDict("StationDesc") = st.StationDesc
            rowDict("UT_Good") = utGood
            rowDict("UT_Bad") = utBad
            rowDict("RT") = rt
            rowDict("SPT") = spt
            rowDict("POT") = pot
            rowDict("Downtime") = downtime
            rowDict("UPT") = upt
            rowDict("Availability") = availability
            rowDict("Performance") = performance
            rowDict("Quality") = quality
            rowDict("OEE") = oee
            output.Add(rowDict)
        Next

        Return output
    End Function

    ' ══════════════════════════════════════════════════════════
    '  LOAD ANDON — GSCMES_PEL.dbo.ANDONHistory (129.223)
    '  BD_Hours = (PeriodAck + PeriodNorm) / 3600.0
    ' ══════════════════════════════════════════════════════════
    Private Function LoadAndonForDate(txDate As Date) As List(Of AndonRow)
        Dim list As New List(Of AndonRow)
        Dim sql = "
            SELECT b.LineName,
                   d.Name AS Issue,
                   ISNULL(a.PeriodAck,0) AS PeriodAck,
                   ISNULL(a.PeriodNorm,0) AS PeriodNorm,
                   ISNULL(a.Comment,'') + ' ' + ISNULL(a.CommentNorm,'') AS FullComment
            FROM [GSCMES_PEL].[dbo].[ANDONHistory] a
            LEFT JOIN [GSCMES_PEL].[dbo].[Nodes] b ON a.NodeId = b.NodeId
            LEFT JOIN [GSCMES_PEL].[dbo].[AndonIssues] d ON a.IssueId = d.IssueId
            WHERE a.TypeId = 1
              AND (b.AreaName = 'DRIVE' OR b.AreaName = 'AUTO')
              AND CAST(a.TSDate AS DATE) = @td"

        Using conn As New SqlConnection(GscmesConnStr)
            conn.Open()
            Using cmd As New SqlCommand(sql, conn)
                cmd.Parameters.AddWithValue("@td", txDate.Date)
                Using dr = cmd.ExecuteReader()
                    While dr.Read()
                        Dim periodAck = SafeDbl(dr("PeriodAck"))
                        Dim periodNorm = SafeDbl(dr("PeriodNorm"))
                        Dim bdHours = (periodAck + periodNorm) / 3600.0
                        If bdHours <= 0 Then Continue While

                        Dim lineName As String = ""
                        If Not IsDBNull(dr("LineName")) Then lineName = dr("LineName").ToString()
                        If lineName = "" Then Continue While

                        Dim comment As String = ""
                        If Not IsDBNull(dr("FullComment")) Then comment = dr("FullComment").ToString().ToLower()

                        Dim issueTxt As String = ""
                        If Not IsDBNull(dr("Issue")) Then issueTxt = dr("Issue").ToString()

                        Dim ar As New AndonRow
                        ar.LineName = lineName
                        ar.Issue = issueTxt
                        ar.BDHours = bdHours
                        ar.CommentCavity = DetectCavityFromComment(comment)
                        list.Add(ar)
                    End While
                End Using
            End Using
        End Using
        Return list
    End Function

    Private Function DetectCavityFromComment(c As String) As Integer
        Dim k1 As String() = {"uht 1", "uht1", "hipot 1", "cavity 1", "cav 1", "cav1", "final 1", "final", "pre 1", "tester 1"}
        Dim k2 As String() = {"uht 2", "uht2", "hipot 2", "cavity 2", "cav 2", "cav2", "final 2", "pre 2", "tester 2"}
        Dim k3 As String() = {"uht 3", "uht3", "hipot 3", "cavity 3", "cav 3", "cav3", "final 3", "pre 3", "tester 3"}
        For Each k In k1
            If c.Contains(k) Then Return 1
        Next
        For Each k In k2
            If c.Contains(k) Then Return 2
        Next
        For Each k In k3
            If c.Contains(k) Then Return 3
        Next
        Return 0
    End Function

    ' ══════════════════════════════════════════════════════════
    '  ASSIGN + AGGREGATE ANDON — EXACT cavity matching
    '  Replikasi #D_AAsn + #D_AAgg dari SP asli:
    '    1. Tentukan StationGroup dari Issue (Pre Tester->Hipot, dst)
    '    2. Assign cavity: comment-based (prioritas) atau round-robin
    '    3. Agregasi ke key "LineName|StationGroup|CavityNum"
    '  Jika line tidak punya station dengan group itu sama sekali
    '  (cavCount tidak ketemu), DT dicatat sebagai unmatched.
    ' ══════════════════════════════════════════════════════════
    Private Sub AssignAndAggregateAndon(
            rows As List(Of AndonRow),
            cavCount As Dictionary(Of String, Integer),
            ByRef result As Dictionary(Of String, Double),
            ByRef unmatchedTotal As Double)

        result = New Dictionary(Of String, Double)
        unmatchedTotal = 0.0
        Dim rrCounter As New Dictionary(Of String, Integer)   ' round-robin counter per "LineName|StationGroup"

        For Each r In rows
            Dim issueLow = r.Issue.ToLower()
            Dim grp = DetectGroupFromIssue(issueLow)
            If grp = "" Then Continue For   ' issue tidak relevan untuk cavity-aware DT

            Dim cavKey = r.LineName & "|" & grp
            If Not cavCount.ContainsKey(cavKey) Then
                ' Line ini tidak punya station dengan group ini sama sekali
                unmatchedTotal += r.BDHours
                Continue For
            End If
            Dim cavMax = cavCount(cavKey)

            Dim assignedCavity As Integer
            If r.CommentCavity > 0 AndAlso r.CommentCavity <= cavMax Then
                assignedCavity = r.CommentCavity
            Else
                Dim cur As Integer = 0
                If rrCounter.ContainsKey(cavKey) Then cur = rrCounter(cavKey)
                assignedCavity = (cur Mod cavMax) + 1
                rrCounter(cavKey) = cur + 1
            End If

            Dim exactKey = r.LineName & "|" & grp & "|" & assignedCavity.ToString()
            If Not result.ContainsKey(exactKey) Then result(exactKey) = 0.0
            result(exactKey) += r.BDHours
        Next
    End Sub

    ' ══════════════════════════════════════════════════════════
    '  LOAD SPT — GSCMES_PEL.dbo.ESIMHistory (129.223)
    ' ══════════════════════════════════════════════════════════
    Private Function LoadSptForDate(txDate As Date) As List(Of SptRow)
        Dim list As New List(Of SptRow)
        Dim sql = "
            SELECT b.LineName,
                   SUM(ISNULL(a.SPT,0)) AS SumSPT,
                   SUM(ISNULL(a.DT,0))  AS SumDT
            FROM [GSCMES_PEL].[dbo].[ESIMHistory] a
            LEFT JOIN [GSCMES_PEL].[dbo].[Nodes] b ON a.LineID = b.NodeId
            WHERE (b.AreaName = 'DRIVE' OR b.AreaName = 'AUTO')
              AND CAST(a.TSDate AS DATE) = @td
            GROUP BY b.LineName"

        Using conn As New SqlConnection(GscmesConnStr)
            conn.Open()
            Using cmd As New SqlCommand(sql, conn)
                cmd.Parameters.AddWithValue("@td", txDate.Date)
                Using dr = cmd.ExecuteReader()
                    While dr.Read()
                        Dim lineName As String = ""
                        If Not IsDBNull(dr("LineName")) Then lineName = dr("LineName").ToString()
                        If lineName = "" Then Continue While

                        Dim sumSpt = SafeDbl(dr("SumSPT"))
                        Dim sumDt = SafeDbl(dr("SumDT"))
                        Dim sptHours = sumSpt / 60.0
                        Dim dtHours As Double = 0.0
                        If sumSpt > 0 Then dtHours = sptHours * (sumDt / sumSpt)

                        Dim sr As New SptRow
                        sr.LineName = lineName
                        sr.SptTotal = sptHours
                        sr.DtTotal = dtHours
                        list.Add(sr)
                    End While
                End Using
            End Using
        End Using
        Return list
    End Function

    ' ══════════════════════════════════════════════════════════
    '  LOAD UT — DB_Drive1.dbo.tbl_UnitList (128.50, lokal)
    ' ══════════════════════════════════════════════════════════
    Private Function LoadUtForDate(txDate As Date) As List(Of UtRow)
        Dim list As New List(Of UtRow)
        Dim sql = "
            SELECT StationDesc,
                   SUM(CASE WHEN State='Pass' THEN ISNULL(DMH,0) ELSE 0 END) AS UTGood,
                   SUM(CASE WHEN State='Fail' THEN ISNULL(DMH,0) ELSE 0 END) AS UTBad
            FROM tbl_UnitList
            WHERE CAST(CreatedOn AS DATE) = @td
            GROUP BY StationDesc"

        Using conn As New SqlConnection(DriveConnStr)
            conn.Open()
            Using cmd As New SqlCommand(sql, conn)
                cmd.Parameters.AddWithValue("@td", txDate.Date)
                Using dr = cmd.ExecuteReader()
                    While dr.Read()
                        Dim ur As New UtRow
                        ur.StationDesc = dr("StationDesc").ToString()
                        ur.UTGood = SafeDbl(dr("UTGood"))
                        ur.UTBad = SafeDbl(dr("UTBad"))
                        list.Add(ur)
                    End While
                End Using
            End Using
        End Using
        Return list
    End Function

    ' ══════════════════════════════════════════════════════════
    '  UPSERT ke Daily_OEE (128.50) — tabel TIDAK berubah struktur
    ' ══════════════════════════════════════════════════════════
    Private Function UpsertDailyOEE(rows As List(Of Dictionary(Of String, Object))) As Integer
        If rows.Count = 0 Then Return 0
        Dim affected As Integer = 0

        Dim sql = "
            MERGE Daily_OEE AS tgt
            USING (SELECT @TxDate AS TxDate, @LineName AS LineName, @StationDesc AS StationDesc) AS src
            ON tgt.TxDate = src.TxDate AND tgt.LineName = src.LineName AND tgt.StationDesc = src.StationDesc
            WHEN MATCHED THEN UPDATE SET
                YearNum=@YearNum, MonthNum=@MonthNum, WeekNum=@WeekNum, DayNum=@DayNum,
                Sector=@Sector, UT_Good=@UT_Good, UT_Bad=@UT_Bad, RT=@RT,
                SPT=@SPT, POT=@POT, Downtime=@Downtime, UPT=@UPT,
                Availability=@Availability, Performance=@Performance,
                Quality=@Quality, OEE=@OEE, CalcDate=GETDATE()
            WHEN NOT MATCHED THEN INSERT
                (TxDate,YearNum,MonthNum,WeekNum,DayNum,Sector,LineName,StationDesc,
                 UT_Good,UT_Bad,RT,SPT,POT,Downtime,UPT,
                 Availability,Performance,Quality,OEE,CalcDate)
            VALUES
                (@TxDate,@YearNum,@MonthNum,@WeekNum,@DayNum,@Sector,@LineName,@StationDesc,
                 @UT_Good,@UT_Bad,@RT,@SPT,@POT,@Downtime,@UPT,
                 @Availability,@Performance,@Quality,@OEE,GETDATE());"

        Using conn As New SqlConnection(DriveConnStr)
            conn.Open()
            For Each row In rows
                Using cmd As New SqlCommand(sql, conn)
                    For Each kv In row
                        Dim paramVal As Object = kv.Value
                        If paramVal Is Nothing Then paramVal = DBNull.Value
                        cmd.Parameters.AddWithValue("@" & kv.Key, paramVal)
                    Next
                    cmd.ExecuteNonQuery()
                    affected += 1
                End Using
            Next
        End Using

        Return affected
    End Function

    ' ══════════════════════════════════════════════════════════
    '  HELPERS
    ' ══════════════════════════════════════════════════════════
    Private Function SafeDbl(v As Object) As Double
        If v Is Nothing OrElse IsDBNull(v) Then Return 0.0
        Dim d As Double
        If Double.TryParse(v.ToString(), d) Then Return d
        Return 0.0
    End Function

    Private Function ISOWeek(d As Date) As Integer
        Dim ci = Globalization.CultureInfo.InvariantCulture
        Dim d2 = d
        If d2.DayOfWeek >= DayOfWeek.Monday AndAlso d2.DayOfWeek <= DayOfWeek.Wednesday Then
            d2 = d2.AddDays(3)
        End If
        Return ci.Calendar.GetWeekOfYear(d2,
            Globalization.CalendarWeekRule.FirstFourDayWeek, DayOfWeek.Monday)
    End Function

End Class