Imports System
Imports System.Collections.Generic
Imports System.Data.SqlClient
Imports System.Linq
Imports System.Text
Imports System.Web.Script.Serialization
Imports System.Web.Services

Partial Public Class DashboardOEE
    Inherits System.Web.UI.Page

#Region "Models"

    Private Class OEEResult
        Public Property TxDate As Date
        Public Property AreaName As String
        Public Property LineName As String
        Public Property StationDesc As String
        Public Property MC As String
        Public Property SPT As Decimal
        Public Property Downtime As Decimal
        Public Property UPT As Decimal
        Public Property UT_Good As Decimal
        Public Property UT_Bad As Decimal
        Public Property GoodParts As Integer
        Public Property BadParts As Integer
        Public Property TotalParts As Integer
        Public Property Availability As Decimal
        Public Property Performance As Decimal
        Public Property Quality As Decimal
        Public Property OEE As Decimal
        Public Property TargetAvailability As Decimal
        Public Property TargetPerformance As Decimal
        Public Property TargetQuality As Decimal
        Public Property TargetOEE As Decimal
    End Class

    Private Class AndonEvent
        Public Property TxDate As Date
        Public Property LineName As String
        Public Property IssueName As String
        Public Property TypeName As String
        Public Property TotalMinutes As Decimal
        Public Property EventCount As Integer
        Public Property IsTester As Boolean
    End Class

    Private Class SPTRecord
        Public Property LineName As String
        Public Property TxDate As Date
        Public Property SPT As Decimal
        Public Property TargetAvailability As Decimal
        Public Property TargetPerformance As Decimal
        Public Property TargetQuality As Decimal
        Public Property TargetOEE As Decimal
    End Class

    Private Class UnitRecord
        Public Property StationDesc As String
        Public Property LineName As String
        Public Property TxDate As Date
        Public Property UT_Good As Decimal
        Public Property UT_Bad As Decimal
        Public Property GoodParts As Integer
        Public Property BadParts As Integer
    End Class

#End Region

#Region "Connection"

    Private Function Conn(name As String) As SqlConnection
        Return New SqlConnection(
            System.Configuration.ConfigurationManager.ConnectionStrings(name).ConnectionString)
    End Function

#End Region

#Region "DAL – SPT"

    Private Function GetSPT(df As Date, dt As Date, sector As String, line As String) As List(Of SPTRecord)
        Dim res As New List(Of SPTRecord)
        Dim sb As New StringBuilder
        sb.AppendLine("SELECT b.LineName, CAST(a.TSDate AS DATE) AS TSDate,")
        sb.AppendLine("  SUM(a.SPT) AS SPT,")
        sb.AppendLine("  MIN(ISNULL(a.TargetAvailability,0)) AS TgtA,")
        sb.AppendLine("  MIN(ISNULL(a.TargetPerformance,0))  AS TgtP,")
        sb.AppendLine("  MIN(ISNULL(a.TargetQuality,0))      AS TgtQ,")
        sb.AppendLine("  MIN(ISNULL(a.TargetOEE,0))          AS TgtO")
        sb.AppendLine("FROM [GSCMES_PEL].[dbo].[ESIMHistory] a")
        sb.AppendLine("LEFT JOIN [GSCMES_PEL].[dbo].[Nodes] b ON a.LineId=b.NodeId")
        sb.AppendLine("WHERE CAST(a.TSDate AS DATE) BETWEEN @df AND @dt")
        sb.AppendLine("  AND b.AreaName IN ('DRIVE','AUTO')")
        sb.AppendLine("  AND b.LineName IS NOT NULL")
        If sector <> "" Then sb.AppendLine("  AND b.AreaName=@sector")
        If line <> "" Then sb.AppendLine("  AND b.LineName=@line")
        sb.AppendLine("GROUP BY b.LineName, CAST(a.TSDate AS DATE)")
        sb.AppendLine("ORDER BY b.LineName, TSDate")
        Try
            Using c = Conn("GSCMES_PEL") : c.Open()
                Using cmd As New SqlCommand(sb.ToString, c)
                    cmd.Parameters.AddWithValue("@df", df)
                    cmd.Parameters.AddWithValue("@dt", dt)
                    If sector <> "" Then cmd.Parameters.AddWithValue("@sector", sector)
                    If line <> "" Then cmd.Parameters.AddWithValue("@line", line)
                    Using dr = cmd.ExecuteReader()
                        While dr.Read()
                            res.Add(New SPTRecord With {
                                .LineName = Safe(dr, "LineName"),
                                .TxDate = CDate(dr("TSDate")),
                                .SPT = Dec(dr, "SPT"),
                                .TargetAvailability = Dec(dr, "TgtA"),
                                .TargetPerformance = Dec(dr, "TgtP"),
                                .TargetQuality = Dec(dr, "TgtQ"),
                                .TargetOEE = Dec(dr, "TgtO")
                            })
                        End While
                    End Using
                End Using
            End Using
        Catch ex As Exception : LogErr("GetSPT", ex)
        End Try
        Return res
    End Function

#End Region

#Region "DAL – Andon"

    Private Function GetAndon(df As Date, dt As Date, sector As String, line As String) As List(Of AndonEvent)
        Dim res As New List(Of AndonEvent)
        Dim sb As New StringBuilder
        sb.AppendLine("SELECT")
        sb.AppendLine("  b.LineName,")
        sb.AppendLine("  ISNULL(d.Name,'(Unknown)')  AS IssueName,")
        sb.AppendLine("  ISNULL(c.Name,'(Unknown)')  AS TypeName,")
        sb.AppendLine("  CAST(a.TSDate AS DATE) AS TxDate,")
        sb.AppendLine("  SUM(ISNULL(a.PeriodAck,0)+ISNULL(a.PeriodNorm,0))/60.0 AS TotalMin,")
        sb.AppendLine("  COUNT(a.EventId) AS EventCount,")
        sb.AppendLine("  CASE WHEN a.IssueId IN (8,9) THEN 1 ELSE 0 END AS IsTester")
        sb.AppendLine("FROM [GSCMES_PEL].[dbo].[ANDONHistory] a")
        sb.AppendLine("LEFT JOIN [GSCMES_PEL].[dbo].[Nodes]       b ON a.NodeId =b.NodeId")
        sb.AppendLine("LEFT JOIN [GSCMES_PEL].[dbo].[AndonTypes]  c ON a.TypeId =c.TypeId")
        sb.AppendLine("LEFT JOIN [GSCMES_PEL].[dbo].[AndonIssues] d ON a.IssueId=d.IssueId")
        sb.AppendLine("WHERE CAST(a.TSDate AS DATE) BETWEEN @df AND @dt")
        sb.AppendLine("  AND b.AreaName IN ('DRIVE','AUTO')")
        sb.AppendLine("  AND b.LineName IS NOT NULL")
        If sector <> "" Then sb.AppendLine("  AND b.AreaName=@sector")
        If line <> "" Then sb.AppendLine("  AND b.LineName=@line")
        sb.AppendLine("GROUP BY b.LineName,d.Name,c.Name,CAST(a.TSDate AS DATE),")
        sb.AppendLine("         CASE WHEN a.IssueId IN (8,9) THEN 1 ELSE 0 END")
        sb.AppendLine("ORDER BY TotalMin DESC")
        Try
            Using c = Conn("GSCMES_PEL") : c.Open()
                Using cmd As New SqlCommand(sb.ToString, c)
                    cmd.Parameters.AddWithValue("@df", df)
                    cmd.Parameters.AddWithValue("@dt", dt)
                    If sector <> "" Then cmd.Parameters.AddWithValue("@sector", sector)
                    If line <> "" Then cmd.Parameters.AddWithValue("@line", line)
                    Using dr = cmd.ExecuteReader()
                        While dr.Read()
                            res.Add(New AndonEvent With {
                                .LineName = Safe(dr, "LineName"),
                                .IssueName = Safe(dr, "IssueName"),
                                .TypeName = Safe(dr, "TypeName"),
                                .TxDate = CDate(dr("TxDate")),
                                .TotalMinutes = Dec(dr, "TotalMin"),
                                .EventCount = CInt(dr("EventCount")),
                                .IsTester = CInt(dr("IsTester")) = 1
                            })
                        End While
                    End Using
                End Using
            End Using
        Catch ex As Exception : LogErr("GetAndon", ex)
        End Try
        Return res
    End Function

#End Region

#Region "DAL – UnitList"

    Private Function GetUnits(df As Date, dt As Date, line As String, station As String) As List(Of UnitRecord)
        Dim res As New List(Of UnitRecord)
        Dim sb As New StringBuilder
        sb.AppendLine("SELECT u.StationDesc, m.LineName,")
        sb.AppendLine("  CAST(u.CreatedOn AS DATE) AS TxDate,")
        sb.AppendLine("  SUM(CASE WHEN u.State='Pass' THEN ISNULL(u.DMH,0) ELSE 0 END) AS UT_Good,")
        sb.AppendLine("  SUM(CASE WHEN u.State='Fail' THEN ISNULL(u.DMH,0) ELSE 0 END) AS UT_Bad,")
        sb.AppendLine("  SUM(CASE WHEN u.State='Pass' THEN 1 ELSE 0 END) AS GoodParts,")
        sb.AppendLine("  SUM(CASE WHEN u.State='Fail' THEN 1 ELSE 0 END) AS BadParts")
        sb.AppendLine("FROM [DB_Drive1].[dbo].[tbl_UnitList] u")
        sb.AppendLine("INNER JOIN [DB_Drive1].[dbo].[MasterMTM] m ON u.StationDesc=m.StationDesc")
        sb.AppendLine("WHERE CAST(u.CreatedOn AS DATE) BETWEEN @df AND @dt")
        sb.AppendLine("  AND u.State IN ('Pass','Fail')")
        sb.AppendLine("  AND m.LineName IS NOT NULL")
        If line <> "" Then sb.AppendLine("  AND m.LineName=@line")
        If station <> "" Then sb.AppendLine("  AND u.StationDesc=@station")
        sb.AppendLine("GROUP BY u.StationDesc,m.LineName,CAST(u.CreatedOn AS DATE)")
        sb.AppendLine("ORDER BY m.LineName,u.StationDesc,TxDate")
        Try
            Using c = Conn("DB_Drive1") : c.Open()
                Using cmd As New SqlCommand(sb.ToString, c)
                    cmd.Parameters.AddWithValue("@df", df)
                    cmd.Parameters.AddWithValue("@dt", dt)
                    If line <> "" Then cmd.Parameters.AddWithValue("@line", line)
                    If station <> "" Then cmd.Parameters.AddWithValue("@station", station)
                    Using dr = cmd.ExecuteReader()
                        While dr.Read()
                            res.Add(New UnitRecord With {
                                .StationDesc = Safe(dr, "StationDesc"),
                                .LineName = Safe(dr, "LineName"),
                                .TxDate = CDate(dr("TxDate")),
                                .UT_Good = Dec(dr, "UT_Good"),
                                .UT_Bad = Dec(dr, "UT_Bad"),
                                .GoodParts = CInt(dr("GoodParts")),
                                .BadParts = CInt(dr("BadParts"))
                            })
                        End While
                    End Using
                End Using
            End Using
        Catch ex As Exception : LogErr("GetUnits", ex)
        End Try
        Return res
    End Function

    Private Function GetMCMap() As Dictionary(Of String, String)
        Dim m As New Dictionary(Of String, String)(StringComparer.OrdinalIgnoreCase)
        Try
            Using c = Conn("DB_Drive1") : c.Open()
                Using cmd As New SqlCommand(
                    "SELECT DISTINCT StationDesc,ISNULL(MC,'') AS MC FROM [DB_Drive1].[dbo].[MasterMTM] WHERE StationDesc IS NOT NULL", c)
                    Using dr = cmd.ExecuteReader()
                        While dr.Read()
                            Dim k = Safe(dr, "StationDesc")
                            If Not m.ContainsKey(k) Then m(k) = Safe(dr, "MC")
                        End While
                    End Using
                End Using
            End Using
        Catch ex As Exception : LogErr("GetMCMap", ex)
        End Try
        Return m
    End Function

    '''<summary>
    '''Load mapping MTM LineName → MES LineName + AreaName dari OEE_LineMapping table.
    '''Key = MTM_Line (uppercase). Jika tabel belum ada, fallback ke exact match.
    '''</summary>
    Private Function GetLineMappings() As Dictionary(Of String, Tuple(Of String, String))
        ' Key: MTM_Line (OrdinalIgnoreCase) → (MES_Line, AreaName)
        Dim m As New Dictionary(Of String, Tuple(Of String, String))(StringComparer.OrdinalIgnoreCase)
        Try
            Using c = Conn("DB_Drive1") : c.Open()
                Using cmd As New SqlCommand(
                    "SELECT MTM_Line, MES_Line, AreaName FROM [DB_Drive1].[dbo].[OEE_LineMapping] WHERE IsActive=1", c)
                    Using dr = cmd.ExecuteReader()
                        While dr.Read()
                            Dim k = Safe(dr, "MTM_Line")
                            Dim mes = Safe(dr, "MES_Line")
                            Dim ar = Safe(dr, "AreaName")
                            If Not m.ContainsKey(k) Then m(k) = Tuple.Create(mes, ar)
                        End While
                    End Using
                End Using
            End Using
        Catch
            ' Tabel belum ada - fallback: identity mapping (MTM_Line = MES_Line)
            LogErr("GetLineMappings", New Exception("OEE_LineMapping table not found - using identity mapping"))
        End Try
        Return m
    End Function

#End Region


#Region "DAL – OEE_Daily"

    Private Sub SaveOEE(recs As List(Of OEEResult))
        If recs Is Nothing OrElse recs.Count = 0 Then Return
        Dim sql =
            "MERGE [DB_Drive1].[dbo].[OEE_Daily] AS T " &
            "USING (VALUES(@d,@ln,@st)) AS S(TxDate,LineName,StationDesc) " &
            "ON T.TxDate=S.TxDate AND T.LineName=S.LineName AND T.StationDesc=S.StationDesc " &
            "WHEN MATCHED THEN UPDATE SET " &
            "  AreaName=@area,MC=@mc,SPT=@spt,Downtime=@dtime,UPT=@upt," &
            "  UT_Good=@utg,UT_Bad=@utb,GoodParts=@gp,BadParts=@bp,TotalParts=@tp," &
            "  Availability=@a,Performance=@p,Quality=@q,OEE=@oee," &
            "  TargetAvailability=@ta,TargetPerformance=@tperf,TargetQuality=@tq,TargetOEE=@to,UpdatedOn=GETDATE() " &
            "WHEN NOT MATCHED THEN INSERT " &
            "  (TxDate,AreaName,LineName,StationDesc,MC,SPT,Downtime,UPT,UT_Good,UT_Bad," &
            "   GoodParts,BadParts,TotalParts,Availability,Performance,Quality,OEE," &
            "   TargetAvailability,TargetPerformance,TargetQuality,TargetOEE) " &
            "VALUES(@d,@area,@ln,@st,@mc,@spt,@dtime,@upt,@utg,@utb," &
            "  @gp,@bp,@tp,@a,@p,@q,@oee,@ta,@tperf,@tq,@to);"
        Try
            Using c = Conn("DB_Drive1") : c.Open()
                Using tr = c.BeginTransaction()
                    Try
                        For Each r In recs
                            Using cmd As New SqlCommand(sql, c, tr)
                                cmd.Parameters.AddWithValue("@d", r.TxDate)
                                cmd.Parameters.AddWithValue("@area", r.AreaName)
                                cmd.Parameters.AddWithValue("@ln", r.LineName)
                                cmd.Parameters.AddWithValue("@st", r.StationDesc)
                                cmd.Parameters.AddWithValue("@mc", r.MC)
                                cmd.Parameters.AddWithValue("@spt", r.SPT)
                                cmd.Parameters.AddWithValue("@dtime", r.Downtime)
                                cmd.Parameters.AddWithValue("@upt", r.UPT)
                                cmd.Parameters.AddWithValue("@utg", r.UT_Good)
                                cmd.Parameters.AddWithValue("@utb", r.UT_Bad)
                                cmd.Parameters.AddWithValue("@gp", r.GoodParts)
                                cmd.Parameters.AddWithValue("@bp", r.BadParts)
                                cmd.Parameters.AddWithValue("@tp", r.TotalParts)
                                cmd.Parameters.AddWithValue("@a", r.Availability)
                                cmd.Parameters.AddWithValue("@p", r.Performance)
                                cmd.Parameters.AddWithValue("@q", r.Quality)
                                cmd.Parameters.AddWithValue("@oee", r.OEE)
                                cmd.Parameters.AddWithValue("@ta", r.TargetAvailability)
                                cmd.Parameters.AddWithValue("@tperf", r.TargetPerformance)
                                cmd.Parameters.AddWithValue("@tq", r.TargetQuality)
                                cmd.Parameters.AddWithValue("@to", r.TargetOEE)
                                cmd.ExecuteNonQuery()
                            End Using
                        Next
                        tr.Commit()
                    Catch
                        tr.Rollback()
                        Throw
                    End Try
                End Using
            End Using
        Catch ex As Exception : LogErr("SaveOEE", ex) : Throw
        End Try
    End Sub

    Private Function ReadOEE(df As Date, dt As Date, sector As String, line As String, station As String) As List(Of OEEResult)
        Dim res As New List(Of OEEResult)
        Dim sb As New StringBuilder
        sb.AppendLine("SELECT TxDate,AreaName,LineName,StationDesc,MC,SPT,Downtime,UPT,")
        sb.AppendLine("  UT_Good,UT_Bad,GoodParts,BadParts,TotalParts,")
        sb.AppendLine("  Availability,Performance,Quality,OEE,")
        sb.AppendLine("  TargetAvailability,TargetPerformance,TargetQuality,TargetOEE")
        sb.AppendLine("FROM [DB_Drive1].[dbo].[OEE_Daily]")
        sb.AppendLine("WHERE TxDate BETWEEN @df AND @dt")
        If sector <> "" Then sb.AppendLine("  AND AreaName=@sector")
        If line <> "" Then sb.AppendLine("  AND LineName=@line")
        If station <> "" Then sb.AppendLine("  AND StationDesc=@station")
        sb.AppendLine("ORDER BY TxDate,LineName,StationDesc")
        Try
            Using c = Conn("DB_Drive1") : c.Open()
                Using cmd As New SqlCommand(sb.ToString, c)
                    cmd.Parameters.AddWithValue("@df", df)
                    cmd.Parameters.AddWithValue("@dt", dt)
                    If sector <> "" Then cmd.Parameters.AddWithValue("@sector", sector)
                    If line <> "" Then cmd.Parameters.AddWithValue("@line", line)
                    If station <> "" Then cmd.Parameters.AddWithValue("@station", station)
                    Using dr = cmd.ExecuteReader()
                        While dr.Read()
                            res.Add(New OEEResult With {
                                .TxDate = CDate(dr("TxDate")),
                                .AreaName = Safe(dr, "AreaName"),
                                .LineName = Safe(dr, "LineName"),
                                .StationDesc = Safe(dr, "StationDesc"),
                                .MC = Safe(dr, "MC"),
                                .SPT = Dec(dr, "SPT"),
                                .Downtime = Dec(dr, "Downtime"),
                                .UPT = Dec(dr, "UPT"),
                                .UT_Good = Dec(dr, "UT_Good"),
                                .UT_Bad = Dec(dr, "UT_Bad"),
                                .GoodParts = CInt(dr("GoodParts")),
                                .BadParts = CInt(dr("BadParts")),
                                .TotalParts = CInt(dr("TotalParts")),
                                .Availability = Dec(dr, "Availability"),
                                .Performance = Dec(dr, "Performance"),
                                .Quality = Dec(dr, "Quality"),
                                .OEE = Dec(dr, "OEE"),
                                .TargetAvailability = Dec(dr, "TargetAvailability"),
                                .TargetPerformance = Dec(dr, "TargetPerformance"),
                                .TargetQuality = Dec(dr, "TargetQuality"),
                                .TargetOEE = Dec(dr, "TargetOEE")
                            })
                        End While
                    End Using
                End Using
            End Using
        Catch ex As Exception : LogErr("ReadOEE", ex)
        End Try
        Return res
    End Function

#End Region

#Region "OEE Calculator"

    Private Function Calculate(df As Date, dt As Date, sector As String, line As String, station As String) As List(Of OEEResult)
        Dim res As New List(Of OEEResult)

        ' 1. Get unit production data (keyed by MTM LineName)
        Dim unitList = GetUnits(df, dt, line, station)
        If unitList.Count = 0 Then
            LogErr("Calculate", New Exception($"UnitList empty for {df:yyyy-MM-dd} to {dt:yyyy-MM-dd}"))
            Return res
        End If

        ' 2. Load line mapping: MTM_Line → (MES_Line, AreaName)
        Dim lineMap = GetLineMappings()

        ' 3. Get ESIMHistory SPT — keyed by MES LineName|date
        '    If sector/line filter passed, translate MTM→MES first
        Dim mesLine As String = line
        If line <> "" AndAlso lineMap.ContainsKey(line) Then
            mesLine = lineMap(line).Item1
        End If
        Dim sptList = GetSPT(df, dt, sector, mesLine)
        Dim andonAll = GetAndon(df, dt, sector, mesLine)
        Dim mcMap = GetMCMap()

        ' Build SPT lookup: MES_LineName|date → SPTRecord
        Dim sptMap As New Dictionary(Of String, SPTRecord)(StringComparer.OrdinalIgnoreCase)
        For Each s In sptList
            Dim k = s.LineName & "|" & s.TxDate.ToString("yyyyMMdd")
            If Not sptMap.ContainsKey(k) Then sptMap(k) = s
        Next

        ' Build Tester downtime: MES_LineName|date → minutes
        Dim dtMap As New Dictionary(Of String, Decimal)(StringComparer.OrdinalIgnoreCase)
        For Each a In andonAll.Where(Function(x) x.IsTester)
            Dim k = a.LineName & "|" & a.TxDate.ToString("yyyyMMdd")
            If dtMap.ContainsKey(k) Then dtMap(k) += a.TotalMinutes Else dtMap(k) = a.TotalMinutes
        Next

        ' 4. Calculate per unit record
        For Each u In unitList
            Dim mtmLine = u.LineName    ' LineName dari MasterMTM
            Dim dateStr = u.TxDate.ToString("yyyyMMdd")

            ' Translate MTM LineName → MES LineName for SPT/Andon lookup
            Dim mesLn As String = mtmLine
            Dim areaName As String = "DRIVE"
            If lineMap.ContainsKey(mtmLine) Then
                mesLn = lineMap(mtmLine).Item1
                areaName = lineMap(mtmLine).Item2
            End If

            ' Find SPT by MES LineName
            Dim sptRec As SPTRecord = Nothing
            sptMap.TryGetValue(mesLn & "|" & dateStr, sptRec)

            Dim spt As Decimal = If(sptRec IsNot Nothing, sptRec.SPT, 0D)
            Dim downtime As Decimal = 0D
            dtMap.TryGetValue(mesLn & "|" & dateStr, downtime)

            Dim utGoodMin = u.UT_Good * 60D   ' DMH jam → menit
            Dim utBadMin = u.UT_Bad * 60D
            Dim upt = Math.Max(spt - downtime, 0D)
            Dim avail = If(spt > 0, Math.Min(upt / spt, 1D), 0D)
            Dim perf = If(upt > 0, Math.Min((utGoodMin + utBadMin) / upt, 1D), 0D)
            Dim total = u.GoodParts + u.BadParts
            Dim qual = If(total > 0, CDec(u.GoodParts) / CDec(total), 0D)
            Dim oee = avail * perf * qual

            Dim mc As String = "" : mcMap.TryGetValue(u.StationDesc, mc)

            ' Target values dari ESIMHistory sudah dalam % (100 = 100%)
            ' Convert ke 0-1 untuk konsistensi
            Dim tgtA = If(sptRec IsNot Nothing, sptRec.TargetAvailability / 100D, 0D)
            Dim tgtP = If(sptRec IsNot Nothing, sptRec.TargetPerformance / 100D, 0D)
            Dim tgtQ = If(sptRec IsNot Nothing, sptRec.TargetQuality / 100D, 0D)
            Dim tgtO = If(sptRec IsNot Nothing, sptRec.TargetOEE / 100D, 0D)

            res.Add(New OEEResult With {
                .TxDate = u.TxDate,
                .AreaName = areaName,
                .LineName = mtmLine,
                .StationDesc = u.StationDesc,
                .MC = mc,
                .SPT = spt,
                .Downtime = downtime,
                .UPT = upt,
                .UT_Good = u.UT_Good,
                .UT_Bad = u.UT_Bad,
                .GoodParts = u.GoodParts,
                .BadParts = u.BadParts,
                .TotalParts = total,
                .Availability = Math.Round(avail, 4),
                .Performance = Math.Round(perf, 4),
                .Quality = Math.Round(qual, 4),
                .OEE = Math.Round(oee, 4),
                .TargetAvailability = tgtA,
                .TargetPerformance = tgtP,
                .TargetQuality = tgtQ,
                .TargetOEE = tgtO
            })
        Next

        LogErr("Calculate", New Exception($"OK: {res.Count} records | UnitList={unitList.Count} | SPT={sptList.Count} | Andon={andonAll.Count} | LineMap={lineMap.Count}"))
        Return res
    End Function


#End Region

#Region "Page Events"

    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load
        If Not IsPostBack Then
            txtDateFrom.Text = Date.Today.AddDays(-7).ToString("yyyy-MM-dd")
            txtDateTo.Text = Date.Today.ToString("yyyy-MM-dd")
            LoadLines("", "")
            litTable.Text = EmptyTable()
            litAndon.Text = EmptyAndon()
        End If
    End Sub

    Protected Sub btnLoad_Click(sender As Object, e As EventArgs)
        Try
            Dim df = ParseDate(txtDateFrom.Text, Date.Today.AddDays(-7))
            Dim dt = ParseDate(txtDateTo.Text, Date.Today)
            Dim sec = ddlSector.SelectedValue
            Dim ln = ddlLine.SelectedValue
            Dim st = ddlStation.SelectedValue

            Dim oeeData = ReadOEE(df, dt, sec, ln, st)
            If oeeData.Count = 0 Then
                litTable.Text = "<div class='empty'><span class='material-symbols-outlined'>info</span>" &
                                "<p>No data found for this period. Click <b>Process OEE</b> first.</p></div>"
                litAndon.Text = EmptyAndon()
                Return
            End If

            ' Andon for display: no line filter (show all issues for downtime section)
            Dim andonAll = GetAndon(df, dt, sec, "")
            BindAll(oeeData, andonAll)

        Catch ex As Exception
            LogErr("btnLoad_Click", ex)
            litTable.Text = "<div class='empty'><span class='material-symbols-outlined'>error</span><p>Error: " & ex.Message & "</p></div>"
        End Try
    End Sub

    Protected Sub btnProcess_Click(sender As Object, e As EventArgs)
        Dim debugLog As New System.Text.StringBuilder
        Try
            Dim df = ParseDate(txtDateFrom.Text, Date.Today.AddDays(-7))
            Dim dt = ParseDate(txtDateTo.Text, Date.Today)
            Dim sec = ddlSector.SelectedValue
            Dim ln = ddlLine.SelectedValue

            debugLog.AppendLine($"<b>Date:</b> {df:yyyy-MM-dd} to {dt:yyyy-MM-dd}")
            debugLog.AppendLine($"<b>Sector:</b> '{sec}' | <b>Line:</b> '{ln}'")

            ' Step 1: Check UnitList
            Dim unitList = GetUnits(df, dt, ln, "")
            debugLog.AppendLine($"<b>UnitList rows:</b> {unitList.Count}")
            If unitList.Count > 0 Then
                Dim sample = unitList.First()
                debugLog.AppendLine($"&nbsp;&nbsp;Sample: StationDesc='{sample.StationDesc}' LineName='{sample.LineName}' TxDate='{sample.TxDate:yyyy-MM-dd}' Good={sample.GoodParts} Fail={sample.BadParts}")
            End If

            ' Step 2: Check LineMapping
            Dim lineMap = GetLineMappings()
            debugLog.AppendLine($"<b>LineMapping rows:</b> {lineMap.Count}")
            If lineMap.Count = 0 Then
                debugLog.AppendLine("&nbsp;&nbsp;<span style='color:red'>⚠ OEE_LineMapping table empty or not found! Run 02_LineMapping.sql first.</span>")
            End If

            ' Step 3: Translate line filter
            Dim mesLine As String = ln
            If ln <> "" AndAlso lineMap.ContainsKey(ln) Then
                mesLine = lineMap(ln).Item1
                debugLog.AppendLine($"<b>Line translated:</b> '{ln}' → '{mesLine}'")
            End If

            ' Step 4: Check SPT
            Dim sptList = GetSPT(df, dt, sec, mesLine)
            debugLog.AppendLine($"<b>SPT rows:</b> {sptList.Count}")
            If sptList.Count > 0 Then
                Dim s = sptList.First()
                debugLog.AppendLine($"&nbsp;&nbsp;Sample: LineName='{s.LineName}' Date='{s.TxDate:yyyy-MM-dd}' SPT={s.SPT}")
            End If

            ' Step 5: Check Andon
            ' Andon uses MES LineName. Only filter by line if mapping exists.
            Dim andonMESLine As String = If(lineMap.Count > 0 AndAlso ln <> "", mesLine, "")
            Dim andonAll = GetAndon(df, dt, sec, andonMESLine)
            debugLog.AppendLine($"<b>Andon rows:</b> {andonAll.Count}")
            If andonAll.Count > 0 Then
                Dim a = andonAll.First()
                debugLog.AppendLine($"&nbsp;&nbsp;Sample: LineName='{a.LineName}' Issue='{a.IssueName}' Min={a.TotalMinutes:N1} IsTester={a.IsTester}")
            End If

            ' Step 6: Check matching
            If unitList.Count > 0 AndAlso lineMap.Count > 0 Then
                Dim u = unitList.First()
                Dim hasMapped = lineMap.ContainsKey(u.LineName)
                debugLog.AppendLine($"<b>First unit LineName '{u.LineName}' in LineMap:</b> {hasMapped}")
                If hasMapped Then
                    debugLog.AppendLine($"&nbsp;&nbsp;→ MES='{lineMap(u.LineName).Item1}' Area='{lineMap(u.LineName).Item2}'")
                    ' Check SPT for this mapping
                    Dim sptKey = lineMap(u.LineName).Item1 & "|" & u.TxDate.ToString("yyyyMMdd")
                    Dim hasSpt = sptList.Any(Function(s) s.LineName & "|" & s.TxDate.ToString("yyyyMMdd") = sptKey)
                    debugLog.AppendLine($"&nbsp;&nbsp;SPT key '{sptKey}' found: {hasSpt}")
                End If
            End If

            ' Show debug immediately
            litTable.Text = $"<div style='background:var(--s3);border:1px solid var(--border);border-radius:8px;padding:16px;font-size:12px;line-height:1.8;font-family:monospace;margin-bottom:16px;'><b>DEBUG LOG</b><br/>{debugLog.ToString().Replace(Chr(10), "<br/>")}</div>"

            ' Now run full calculate
            Dim oeeData = Calculate(df, dt, sec, ln, "")
            debugLog.AppendLine($"<b>OEE Result rows:</b> {oeeData.Count}")

            If oeeData.Count = 0 Then
                litTable.Text = $"<div style='background:var(--s3);border:1px solid var(--border-hi);border-radius:8px;padding:16px;font-size:12px;line-height:1.8;font-family:monospace;margin-bottom:16px;'><b>DEBUG LOG</b><br/>{debugLog.ToString().Replace(Chr(10), "<br/>")}</div>" &
                                "<div class='empty'><span class='material-symbols-outlined'>warning</span><p>No OEE data calculated. See debug above.</p></div>"
                If andonAll.Count > 0 Then
                    litAndon.Text = BuildAndonTable(andonAll)
                    BindDowntimeOnly(andonAll)
                End If
                Return
            End If

            SaveOEE(oeeData)
            ' For display, use full andon (no line filter) for downtime section
            Dim andonDisplay = GetAndon(df, dt, sec, "")
            BindAll(oeeData, andonDisplay)
            litTable.Text = $"<div style='background:var(--s3);border:1px solid var(--border);border-radius:8px;padding:16px;font-size:12px;line-height:1.8;font-family:monospace;margin-bottom:16px;'><b>DEBUG LOG — {oeeData.Count} records processed</b><br/>{debugLog.ToString().Replace(Chr(10), "<br/>")}</div>" & litTable.Text

        Catch ex As Exception
            LogErr("btnProcess_Click", ex)
            litTable.Text = $"<div style='background:var(--error-container);border:1px solid var(--err);border-radius:8px;padding:16px;font-size:12px;font-family:monospace;'><b>ERROR:</b> {ex.Message}<br/><br/><b>Stack:</b><br/>{ex.StackTrace?.Replace(Chr(10), "<br/>")}</div>"
        End Try
    End Sub

    Private Sub LoadLines(sector As String, ln As String)
        ddlLine.Items.Clear()
        ddlLine.Items.Add(New System.Web.UI.WebControls.ListItem("All Lines", ""))
        Try
            Using c = Conn("GSCMES_PEL") : c.Open()
                Dim sql = "SELECT DISTINCT LineName FROM [GSCMES_PEL].[dbo].[Nodes] " &
                          "WHERE AreaName IN ('DRIVE','AUTO') AND LineName IS NOT NULL" &
                          If(sector <> "", " AND AreaName=@s", "") & " ORDER BY LineName"
                Using cmd As New SqlCommand(sql, c)
                    If sector <> "" Then cmd.Parameters.AddWithValue("@s", sector)
                    Using dr = cmd.ExecuteReader()
                        While dr.Read()
                            Dim v = CStr(dr("LineName"))
                            ddlLine.Items.Add(New System.Web.UI.WebControls.ListItem(v, v))
                        End While
                    End Using
                End Using
            End Using
        Catch ex As Exception : LogErr("LoadLines", ex)
        End Try
    End Sub

#End Region

#Region "Bind"

    Private Sub BindAll(oeeData As List(Of OEEResult), andonAll As List(Of AndonEvent))
        Dim ser As New JavaScriptSerializer()

        ' KPI
        Dim avgOEE = Avg(oeeData, Function(x) x.OEE)
        Dim avgAvail = Avg(oeeData, Function(x) x.Availability)
        Dim avgPerf = Avg(oeeData, Function(x) x.Performance)
        Dim avgQual = Avg(oeeData, Function(x) x.Quality)
        Dim sumSPT = oeeData.Sum(Function(x) x.SPT)
        Dim sumUPT = oeeData.Sum(Function(x) x.UPT)

        hfKpi.Value = ser.Serialize(New With {
            .oee = P(avgOEE), .tgtOee = P(AvgPos(oeeData, Function(x) x.TargetOEE)),
            .avail = P(avgAvail), .tgtAvail = P(AvgPos(oeeData, Function(x) x.TargetAvailability)),
            .perf = P(avgPerf), .tgtPerf = P(AvgPos(oeeData, Function(x) x.TargetPerformance)),
            .quality = P(avgQual), .tgtQual = P(AvgPos(oeeData, Function(x) x.TargetQuality)),
            .spt = Math.Round(sumSPT, 1),
            .upt = Math.Round(sumUPT, 1)
        })

        ' Summary
        hfSummary.Value = ser.Serialize(New With {
            .spt = Math.Round(sumSPT, 1),
            .downtime = Math.Round(andonAll.Sum(Function(x) x.TotalMinutes), 1),
            .upt = Math.Round(sumUPT, 1),
            .good = oeeData.Sum(Function(x) x.GoodParts),
            .bad = oeeData.Sum(Function(x) x.BadParts),
            .events = andonAll.Sum(Function(x) x.EventCount)
        })

        ' Trend by date
        Dim byDate = oeeData.GroupBy(Function(x) x.TxDate).OrderBy(Function(g) g.Key).ToList()
        hfTrend.Value = ser.Serialize(New With {
            .labels = byDate.Select(Function(g) g.Key.ToString("dd/MM")).ToList(),
            .oee = byDate.Select(Function(g) Math.Round(g.Average(Function(x) x.OEE) * 100, 1)).ToList(),
            .avail = byDate.Select(Function(g) Math.Round(g.Average(Function(x) x.Availability) * 100, 1)).ToList(),
            .perf = byDate.Select(Function(g) Math.Round(g.Average(Function(x) x.Performance) * 100, 1)).ToList(),
            .quality = byDate.Select(Function(g) Math.Round(g.Average(Function(x) x.Quality) * 100, 1)).ToList()
        })

        ' OEE by Line
        Dim byLine = oeeData.GroupBy(Function(x) x.LineName).OrderBy(Function(g) g.Key).ToList()
        hfLineBar.Value = ser.Serialize(New With {
            .labels = byLine.Select(Function(g) g.Key).ToList(),
            .oee = byLine.Select(Function(g) Math.Round(g.Average(Function(x) x.OEE) * 100, 1)).ToList(),
            .avail = byLine.Select(Function(g) Math.Round(g.Average(Function(x) x.Availability) * 100, 1)).ToList(),
            .perf = byLine.Select(Function(g) Math.Round(g.Average(Function(x) x.Performance) * 100, 1)).ToList()
        })

        ' Downtime trend ALL andon by date
        Dim dtByDate = andonAll.GroupBy(Function(x) x.TxDate).OrderBy(Function(g) g.Key).ToList()
        hfDTTrend.Value = ser.Serialize(New With {
            .labels = dtByDate.Select(Function(g) g.Key.ToString("dd/MM")).ToList(),
            .values = dtByDate.Select(Function(g) Math.Round(g.Sum(Function(x) x.TotalMinutes), 1)).ToList()
        })

        ' Downtime bars + donut by issue
        Dim dtByIssue = andonAll.GroupBy(Function(x) x.IssueName) _
                                .OrderByDescending(Function(g) g.Sum(Function(x) x.TotalMinutes)) _
                                .Take(12).ToList()
        hfDTBars.Value = ser.Serialize(dtByIssue.Select(Function(g) New With {
            .n = g.Key,
            .m = Math.Round(g.Sum(Function(x) x.TotalMinutes), 1),
            .e = g.Sum(Function(x) x.EventCount)
        }).ToList())
        hfDTDonut.Value = ser.Serialize(New With {
            .labels = dtByIssue.Select(Function(g) g.Key).ToList(),
            .values = dtByIssue.Select(Function(g) Math.Round(g.Sum(Function(x) x.TotalMinutes), 1)).ToList()
        })

        ' Station chart
        Dim bySt = oeeData.GroupBy(Function(x) x.StationDesc) _
                          .OrderByDescending(Function(g) g.Average(Function(x) x.OEE)).ToList()
        hfStation.Value = ser.Serialize(New With {
            .labels = bySt.Select(Function(g) g.Key).ToList(),
            .oee = bySt.Select(Function(g) Math.Round(g.Average(Function(x) x.OEE) * 100, 1)).ToList()
        })

        ' Tables
        litTable.Text = BuildStationTable(oeeData)
        litAndon.Text = BuildAndonTable(andonAll)
    End Sub

    Private Sub BindDowntimeOnly(andonAll As List(Of AndonEvent))
        Dim ser As New JavaScriptSerializer()
        Dim dtByIssue = andonAll.GroupBy(Function(x) x.IssueName) _
                                .OrderByDescending(Function(g) g.Sum(Function(x) x.TotalMinutes)) _
                                .Take(12).ToList()
        hfDTBars.Value = ser.Serialize(dtByIssue.Select(Function(g) New With {
            .n = g.Key, .m = Math.Round(g.Sum(Function(x) x.TotalMinutes), 1),
            .e = g.Sum(Function(x) x.EventCount)
        }).ToList())
        hfDTDonut.Value = ser.Serialize(New With {
            .labels = dtByIssue.Select(Function(g) g.Key).ToList(),
            .values = dtByIssue.Select(Function(g) Math.Round(g.Sum(Function(x) x.TotalMinutes), 1)).ToList()
        })
        Dim dtByDate = andonAll.GroupBy(Function(x) x.TxDate).OrderBy(Function(g) g.Key).ToList()
        hfDTTrend.Value = ser.Serialize(New With {
            .labels = dtByDate.Select(Function(g) g.Key.ToString("dd/MM")).ToList(),
            .values = dtByDate.Select(Function(g) Math.Round(g.Sum(Function(x) x.TotalMinutes), 1)).ToList()
        })
        hfSummary.Value = ser.Serialize(New With {
            .spt = 0, .downtime = Math.Round(andonAll.Sum(Function(x) x.TotalMinutes), 1),
            .upt = 0, .good = 0, .bad = 0, .events = andonAll.Sum(Function(x) x.EventCount)
        })
    End Sub

#End Region

#Region "HTML Builders"

    Private Function BuildStationTable(data As List(Of OEEResult)) As String
        If data.Count = 0 Then Return EmptyTable()
        Dim sb As New StringBuilder
        sb.AppendLine("<table class='gt'>")
        sb.AppendLine("<thead><tr>")
        For Each h In {"Date", "Sector", "Line", "Station", "MC", "SPT(min)", "DT Tester(min)", "UPT(min)", "UT Good(h)", "UT Bad(h)", "Good", "Bad", "Total", "FPY", "Availability", "Performance", "Quality", "OEE"}
            sb.AppendLine($"<th>{h}</th>")
        Next
        sb.AppendLine("</tr></thead><tbody>")
        For Each r In data
            Dim op = P(r.OEE) : Dim ap = P(r.Availability)
            Dim pp = P(r.Performance) : Dim qp = P(r.Quality)
            Dim fpy = If(r.TotalParts > 0, Math.Round(CDec(r.GoodParts) / CDec(r.TotalParts) * 100, 1), 0D)
            sb.AppendLine("<tr>")
            sb.AppendLine($"<td class='mono'>{r.TxDate:dd/MM/yy}</td>")
            sb.AppendLine($"<td><span class='badge b-neu'>{r.AreaName}</span></td>")
            sb.AppendLine($"<td style='white-space:nowrap'>{r.LineName}</td>")
            sb.AppendLine($"<td>{r.StationDesc}</td>")
            sb.AppendLine($"<td><span class='badge b-neu'>{r.MC}</span></td>")
            sb.AppendLine($"<td class='mono'>{r.SPT:N1}</td>")
            sb.AppendLine($"<td class='mono' style='color:var(--err)'>{r.Downtime:N1}</td>")
            sb.AppendLine($"<td class='mono'>{r.UPT:N1}</td>")
            sb.AppendLine($"<td class='mono' style='color:var(--ok)'>{r.UT_Good:N4}</td>")
            sb.AppendLine($"<td class='mono' style='color:var(--err)'>{r.UT_Bad:N4}</td>")
            sb.AppendLine($"<td class='mono' style='color:var(--ok)'>{r.GoodParts:N0}</td>")
            sb.AppendLine($"<td class='mono' style='color:var(--err)'>{r.BadParts:N0}</td>")
            sb.AppendLine($"<td class='mono'>{r.TotalParts:N0}</td>")
            sb.AppendLine($"<td class='mono'>{fpy:N1}%</td>")
            sb.AppendLine($"<td><div class='oee-cell'><span class='mono' style='min-width:42px'>{ap:N1}%</span><div class='oee-mini-track'><div class='oee-mini-fill' style='width:{Math.Min(ap, 100)}%;background:var(--secondary)'></div></div></div></td>")
            sb.AppendLine($"<td><div class='oee-cell'><span class='mono' style='min-width:42px'>{pp:N1}%</span><div class='oee-mini-track'><div class='oee-mini-fill' style='width:{Math.Min(pp, 100)}%;background:var(--tertiary)'></div></div></div></td>")
            sb.AppendLine($"<td><div class='oee-cell'><span class='mono' style='min-width:42px'>{qp:N1}%</span><div class='oee-mini-track'><div class='oee-mini-fill' style='width:{Math.Min(qp, 100)}%;background:var(--blue)'></div></div></div></td>")
            sb.AppendLine($"<td><span class='badge {OEEBadge(op)}'>{op:N1}%</span></td>")
            sb.AppendLine("</tr>")
        Next
        sb.AppendLine("</tbody></table>")
        Return sb.ToString
    End Function

    Private Function BuildAndonTable(data As List(Of AndonEvent)) As String
        If data.Count = 0 Then Return EmptyAndon()
        Dim sb As New StringBuilder
        sb.AppendLine("<table class='gt'>")
        sb.AppendLine("<thead><tr>")
        For Each h In {"Date", "Line", "Issue", "Type", "DT (min)", "Events", "Used for OEE"}
            sb.AppendLine($"<th>{h}</th>")
        Next
        sb.AppendLine("</tr></thead><tbody>")
        For Each r In data.OrderByDescending(Function(x) x.TotalMinutes)
            Dim badge = If(r.IsTester, "<span class='badge b-warn'>✓ Tester OEE</span>", "<span class='badge b-neu'>—</span>")
            sb.AppendLine("<tr>")
            sb.AppendLine($"<td class='mono'>{r.TxDate:dd/MM/yy}</td>")
            sb.AppendLine($"<td style='white-space:nowrap'>{r.LineName}</td>")
            sb.AppendLine($"<td>{r.IssueName}</td>")
            sb.AppendLine($"<td><span class='badge b-neu'>{r.TypeName}</span></td>")
            sb.AppendLine($"<td class='mono' style='color:var(--err)'>{r.TotalMinutes:N1}</td>")
            sb.AppendLine($"<td class='mono'>{r.EventCount}</td>")
            sb.AppendLine($"<td>{badge}</td>")
            sb.AppendLine("</tr>")
        Next
        sb.AppendLine("</tbody></table>")
        Return sb.ToString
    End Function

    Private Function EmptyTable() As String
        Return "<div class='empty'><span class='material-symbols-outlined'>analytics</span><p>Click <b>Process OEE</b> to generate data, then <b>Load</b> to display.</p></div>"
    End Function

    Private Function EmptyAndon() As String
        Return "<div class='empty'><span class='material-symbols-outlined'>warning</span><p>No andon data loaded.</p></div>"
    End Function

    Private Function OEEBadge(v As Decimal) As String
        If v >= 85 Then Return "b-ok"
        If v >= 70 Then Return "b-warn"
        Return "b-bad"
    End Function

#End Region

#Region "PageMethods"

    <WebMethod()>
    Public Shared Function GetLines(sector As String) As List(Of String)
        Dim res As New List(Of String)
        Try
            ' Return LineName dari MasterMTM (yg punya data UnitList)
            ' Filter by sector via OEE_LineMapping jika ada
            Dim cs = System.Configuration.ConfigurationManager.ConnectionStrings("DB_Drive1").ConnectionString
            Using c As New SqlConnection(cs) : c.Open()
                Dim sql As String
                If sector <> "" Then
                    sql = "SELECT DISTINCT m.LineName FROM [DB_Drive1].[dbo].[MasterMTM] m " &
                          "INNER JOIN [DB_Drive1].[dbo].[OEE_LineMapping] lm ON m.LineName=lm.MTM_Line " &
                          "WHERE lm.AreaName=@s AND lm.IsActive=1 ORDER BY m.LineName"
                Else
                    sql = "SELECT DISTINCT LineName FROM [DB_Drive1].[dbo].[MasterMTM] " &
                          "WHERE LineName IS NOT NULL ORDER BY LineName"
                End If
                Using cmd As New SqlCommand(sql, c)
                    If sector <> "" Then cmd.Parameters.AddWithValue("@s", sector)
                    Using dr = cmd.ExecuteReader()
                        While dr.Read() : res.Add(CStr(dr("LineName"))) : End While
                    End Using
                End Using
            End Using
        Catch
            ' Fallback ke Nodes jika OEE_LineMapping belum ada
            Try
                Dim cs2 = System.Configuration.ConfigurationManager.ConnectionStrings("GSCMES_PEL").ConnectionString
                Using c As New SqlConnection(cs2) : c.Open()
                    Dim sql = "SELECT DISTINCT LineName FROM [GSCMES_PEL].[dbo].[Nodes] " &
                              "WHERE AreaName IN ('DRIVE','AUTO') AND LineName IS NOT NULL" &
                              If(sector <> "", " AND AreaName=@s", "") & " ORDER BY LineName"
                    Using cmd As New SqlCommand(sql, c)
                        If sector <> "" Then cmd.Parameters.AddWithValue("@s", sector)
                        Using dr = cmd.ExecuteReader()
                            While dr.Read() : res.Add(CStr(dr("LineName"))) : End While
                        End Using
                    End Using
                End Using
            Catch : End Try
        End Try
        Return res
    End Function

    <WebMethod()>
    Public Shared Function GetStations(sector As String, lineName As String) As List(Of String)
        Dim res As New List(Of String)
        Try
            Dim cs = System.Configuration.ConfigurationManager.ConnectionStrings("DB_Drive1").ConnectionString
            Using c As New SqlConnection(cs) : c.Open()
                Dim sql = "SELECT DISTINCT u.StationDesc FROM [DB_Drive1].[dbo].[tbl_UnitList] u " &
                          "INNER JOIN [DB_Drive1].[dbo].[MasterMTM] m ON u.StationDesc=m.StationDesc " &
                          "WHERE 1=1"
                If lineName <> "" Then sql &= " AND m.LineName=@ln"
                sql &= " ORDER BY u.StationDesc"
                Using cmd As New SqlCommand(sql, c)
                    If lineName <> "" Then cmd.Parameters.AddWithValue("@ln", lineName)
                    Using dr = cmd.ExecuteReader()
                        While dr.Read() : res.Add(CStr(dr("StationDesc"))) : End While
                    End Using
                End Using
            End Using
        Catch : End Try
        Return res
    End Function

#End Region

#Region "Helpers"

    Private Function ParseDate(v As String, fallback As Date) As Date
        Dim d As Date : Return If(Date.TryParse(v, d), d, fallback)
    End Function

    Private Function Safe(dr As SqlDataReader, col As String) As String
        Return If(IsDBNull(dr(col)), "", CStr(dr(col)))
    End Function

    Private Function Dec(dr As SqlDataReader, col As String) As Decimal
        Return If(IsDBNull(dr(col)), 0D, CDec(dr(col)))
    End Function

    Private Function P(v As Decimal) As Decimal
        Return Math.Round(v * 100, 2)
    End Function

    Private Function Avg(data As List(Of OEEResult), sel As Func(Of OEEResult, Decimal)) As Decimal
        Return If(data.Any, data.Average(sel), 0D)
    End Function

    Private Function AvgPos(data As List(Of OEEResult), sel As Func(Of OEEResult, Decimal)) As Decimal
        Dim items = data.Where(Function(x) sel(x) > 0).Select(sel)
        Return If(items.Any, items.Average(), 0D)
    End Function

    Private Sub LogErr(src As String, ex As Exception)
        System.Diagnostics.Debug.WriteLine($"[OEE] {src}: {ex.Message}")
    End Sub

#End Region

End Class