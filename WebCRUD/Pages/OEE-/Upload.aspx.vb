Imports System.ComponentModel
Imports System.Data
Imports System.Data.SqlClient
Imports System.Net.NetworkInformation
Imports System.Windows.Media.Imaging
Imports OfficeOpenXml
Imports OfficeOpenXml.Drawing
Imports OfficeOpenXml.FormulaParsing.Excel.Functions.Math
Imports OfficeOpenXml.FormulaParsing.Excel.Functions.Text
Imports OfficeOpenXml.Style

Public Class Upload
    Inherits System.Web.UI.Page

    Private ReadOnly ConnStr As String =
        "Server=10.155.128.50; Database=DB_Drive1; User=automation; Password=Pass1234; TrustServerCertificate=True"

    ' ─────────────────────────────────────────────
    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load
        If Not IsPostBack Then
            FillYear()
            FillWeek()
            LoadLog()
        End If
    End Sub

    Private Function GetIsoWeekNumber(d As DateTime) As Integer
        Dim day = Globalization.CultureInfo.InvariantCulture.Calendar.GetDayOfWeek(d)
        If day >= DayOfWeek.Monday AndAlso day <= DayOfWeek.Wednesday Then d = d.AddDays(3)
        Return Globalization.CultureInfo.InvariantCulture.Calendar.GetWeekOfYear(
            d, Globalization.CalendarWeekRule.FirstFourDayWeek, DayOfWeek.Monday)
    End Function

    Private Sub LoadLog()
        Using conn As New SqlConnection(ConnStr)
            Try
                conn.Open()
                Dim dt As New DataTable()
                Using cmd As New SqlCommand(
                    "SELECT TOP 30 UploadDate,FileType,FileName,YearNum,WeekNum,RowsInserted,Status,UploadedBy " &
                    "FROM UploadLog ORDER BY UploadDate DESC", conn)
                    dt.Load(cmd.ExecuteReader())
                End Using
                gvLog.DataSource = dt : gvLog.DataBind()
            Catch : End Try
        End Using
    End Sub

    Private Sub FillYear()
        ddlYear.Items.Clear()
        Dim y = DateTime.Now.Year
        For i = y To y - 3 Step -1
            ddlYear.Items.Add(New Web.UI.WebControls.ListItem(i.ToString(), i.ToString()))
        Next
    End Sub

    Private Sub FillWeek()
        ddlWeek.Items.Clear()
        Dim curWk = GetIsoWeekNumber(DateTime.Now)
        For w = 1 To 52
            ddlWeek.Items.Add(New Web.UI.WebControls.ListItem($"WK {w:D2}", w.ToString()))
        Next
        Try : ddlWeek.SelectedValue = curWk.ToString() : Catch : End Try
    End Sub

    Private Function GetYear() As Integer
        Return CInt(ddlYear.SelectedValue)
    End Function

    Private Function GetWeek() As Integer
        Return CInt(ddlWeek.SelectedValue)
    End Function

    ' ─────────────────────────────────────────────
    ' EXCEL HELPERS
    ' ─────────────────────────────────────────────
    Private Function ColMap(ws As ExcelWorksheet) As Dictionary(Of String, Integer)
        Dim m As New Dictionary(Of String, Integer)(StringComparer.OrdinalIgnoreCase)
        If ws.Dimension Is Nothing Then Return m
        For C = 1 To ws.Dimension.End.Column
            Dim h = ws.Cells(1, C).Value?.ToString().Trim()
            If h IsNot Nothing AndAlso Not m.ContainsKey(h) Then m(h) = C
        Next
        Return m
    End Function

    Private Function ColIndex(m As Dictionary(Of String, Integer), ParamArray names() As String) As Integer
        For Each n In names
            If m.ContainsKey(n) Then Return m(n)
        Next
        Return -1
    End Function

    Private Function Str(ws As ExcelWorksheet, r As Integer, c As Integer) As String
        If c < 1 Then Return ""
        Return If(ws.Cells(r, c).Value?.ToString().Trim(), "")
    End Function

    Private Function Dbl(ws As ExcelWorksheet, r As Integer, c As Integer) As Double
        If c < 1 Then
            Return 0.0
        End If

        Dim v = ws.Cells(r, c).Value
        If v Is Nothing Then
            Return 0.0
        End If

        Dim d As Double

        If Double.TryParse(v.ToString(), d) Then
            Return d
        End If

        Return 0.0
    End Function

    Private Function Int_(ws As ExcelWorksheet, r As Integer, c As Integer) As Integer
        Return CInt(Math.Round(Dbl(ws, r, c)))
    End Function

    Private Function DtVal(ws As ExcelWorksheet, r As Integer, c As Integer) As Object
        If c < 1 Then Return DBNull.Value
        Dim v = ws.Cells(r, c).Value
        If v Is Nothing Then Return DBNull.Value
        If TypeOf v Is DateTime Then Return CType(v, DateTime)
        Dim s As String = v.ToString().Trim()
        If s = "" Then Return DBNull.Value
        Dim oaNum As Double
        If Double.TryParse(s, oaNum) AndAlso oaNum > 1000 Then
            Try : Return DateTime.FromOADate(oaNum) : Catch : End Try
        End If
        Dim formats() As String = {
            "MM/dd/yyyy HH.mm.ss", "M/d/yyyy HH.mm.ss",
            "MM/dd/yyyy H.mm.ss", "M/d/yyyy H.mm.ss",
            "MM/dd/yyyy HH:mm:ss", "M/d/yyyy HH:mm:ss",
            "yyyy-MM-dd HH:mm:ss", "yyyy-MM-dd",
            "dd/MM/yyyy HH:mm:ss", "dd/MM/yyyy"
        }
        Dim dt As DateTime
        If DateTime.TryParseExact(s, formats,
                Globalization.CultureInfo.InvariantCulture,
                Globalization.DateTimeStyles.None, dt) Then Return dt
        If DateTime.TryParse(s, dt) Then Return dt
        Return DBNull.Value
    End Function

    ' ─────────────────────────────────────────────
    ' ANDON — Parse BD_Hours dari PeriodNorm
    ' Format: "0000:20:03" (HHHH:MM:SS) → strip 2 chars → H:MM:SS
    ' ─────────────────────────────────────────────
    Private Function ParseBDFromPeriodNorm(ws As ExcelWorksheet, r As Integer, c As Integer) As Double
        If c < 1 Then Return 0.0
        Dim v = ws.Cells(r, c).Value
        If v Is Nothing Then Return 0.0

        If TypeOf v Is DateTime Then
            Dim dtVal As DateTime = CDate(v)
            Dim totalHours As Double = (dtVal - New DateTime(1899, 12, 30)).TotalHours
            Return Math.Round(Math.Abs(totalHours), 4)
        End If

        Dim s As String = v.ToString().Trim()
        If s = "" Then Return 0.0

        Dim oaNum As Double
        If Double.TryParse(s, Globalization.NumberStyles.Any,
                           Globalization.CultureInfo.InvariantCulture, oaNum) Then
            If oaNum > 0 AndAlso oaNum < 1 Then
                Return Math.Round(oaNum * 24.0, 4)
            End If
        End If

        Dim raw As String = If(s.Length > 2, s.Substring(2).Trim(), s.Trim())
        Dim parts() As String = raw.Split(":"c)
        Dim hours As Double = 0, mins As Double = 0, secs As Double = 0
        Select Case parts.Length
            Case 3 : Double.TryParse(parts(0), hours) : Double.TryParse(parts(1), mins) : Double.TryParse(parts(2), secs)
            Case 2 : Double.TryParse(parts(0), hours) : Double.TryParse(parts(1), mins)
            Case 1 : Double.TryParse(parts(0), hours)
        End Select
        Return Math.Round(hours + mins / 60.0 + secs / 3600.0, 4)
    End Function

    Private Sub Log_(conn As SqlConnection, fType As String, fName As String,
                    yr As Integer, wk As Integer, rows As Integer, status As String,
                    Optional err As String = "")
        Using cmd As New SqlCommand(
            "INSERT INTO UploadLog(FileType,FileName,YearNum,WeekNum,RowsInserted,Status,ErrorMsg,UploadedBy) " &
            "VALUES(@ft,@fn,@yr,@wk,@r,@s,@e,@b)", conn)
            cmd.Parameters.AddWithValue("@ft", fType)
            cmd.Parameters.AddWithValue("@fn", fName)
            cmd.Parameters.AddWithValue("@yr", yr)
            cmd.Parameters.AddWithValue("@wk", wk)
            cmd.Parameters.AddWithValue("@r", rows)
            cmd.Parameters.AddWithValue("@s", status)
            cmd.Parameters.AddWithValue("@e", If(String.IsNullOrEmpty(err), CType(DBNull.Value, Object), err))
            cmd.Parameters.AddWithValue("@b", If(Session("Username")?.ToString(), "system"))
            cmd.ExecuteNonQuery()
        End Using
    End Sub

    Private Sub Del(conn As SqlConnection, tbl As String, yr As Integer, wk As Integer)
        Using cmd As New SqlCommand($"DELETE FROM {tbl} WHERE YearNum=@y AND WeekNum=@w", conn)
            cmd.Parameters.AddWithValue("@y", yr) : cmd.Parameters.AddWithValue("@w", wk)
            cmd.ExecuteNonQuery()
        End Using
    End Sub

    Private Sub ShowOK(msg As String)
        lblMsg.Text = "✓  " & msg : lblMsg.CssClass = "status-bar ok" : lblMsg.Visible = True
    End Sub
    Private Sub ShowErr(msg As String)
        lblMsg.Text = "✗  " & msg : lblMsg.CssClass = "status-bar err" : lblMsg.Visible = True
    End Sub

    Private Function ExcelIntOrNull(ws As ExcelWorksheet, r As Integer, c As Integer) As Object
        If c < 1 Then Return DBNull.Value
        Dim v = ws.Cells(r, c).Value
        If v Is Nothing OrElse v.ToString().Trim() = "" Then Return DBNull.Value
        Return CInt(Math.Round(CDbl(v.ToString())))
    End Function

    ' ─────────────────────────────────────────────
    ' SPT UPLOAD
    ' File: header row ada. Year/Month/Week dari ShiftDate.
    ' WeeklySPT columns:
    '   YearNum, MonthNum, WeekNum, Shift, ShiftDate, LineName,
    '   NodePath, ProductionOrderNo, ProductID, ProductName,
    '   ProductFamily, SPT_Hours, DT_Hours, UT_Hours,
    '   GoodParts, BadParts, Operators, UploadedBy
    ' ─────────────────────────────────────────────
    Protected Sub btnSPT_Click(sender As Object, e As EventArgs)
        If Not fuSPT.HasFile Then ShowErr("Select an SPT file first.") : Return
        Dim fn = fuSPT.FileName : Dim rows As Integer = 0

        Using conn As New SqlConnection(ConnStr)
            Try
                conn.Open()
                Using pkg As New ExcelPackage(fuSPT.PostedFile.InputStream)
                    Dim ws = pkg.Workbook.Worksheets(1)
                    Dim m = ColMap(ws)
                    Dim cSh = ColIndex(m, "Shift", "SHIFT")
                    Dim cSd = ColIndex(m, "ShiftDate", "Shift Date")
                    Dim cLine = ColIndex(m, "Line Name", "LineName", "Line", "LINE")
                    Dim cNode = ColIndex(m, "Node", "NODE")
                    Dim cPO = ColIndex(m, "Production Order", "ProductionOrderNo")
                    Dim cProd = ColIndex(m, "Product ID", "ProductID")
                    Dim cPName = ColIndex(m, "Product Name", "ProductName")
                    Dim cFam = ColIndex(m, "Product Family Name", "ProductFamily")
                    Dim cSPT = ColIndex(m, "SPT")
                    Dim cDT = ColIndex(m, "DT")
                    Dim cUT = ColIndex(m, "UT")
                    Dim cGood = ColIndex(m, "Good Parts", "GoodParts", "Good")
                    Dim cBad = ColIndex(m, "Bad Parts", "BadParts", "Bad")
                    Dim cOps = ColIndex(m, "Operators", "Operator")

                    Dim sql = "INSERT INTO WeeklySPT" &
                              "(YearNum,MonthNum,WeekNum,Shift,ShiftDate,LineName," &
                              "NodePath,ProductionOrderNo,ProductID,ProductName,ProductFamily," &
                              "SPT_Hours,DT_Hours,UT_Hours,GoodParts,BadParts,Operators,UploadedBy) " &
                              "VALUES(@yr,@mo,@wk,@sh,@sd,@ln,@nd,@po,@pi,@pn,@pf," &
                              "@spt,@dt,@ut,@gd,@bd,@op,@by)"

                    For r = 2 To ws.Dimension.End.Row
                        Dim ln = Str(ws, r, cLine)
                        If ln = "" Then Continue For

                        Dim sdObj = If(cSd > 0, DtVal(ws, r, cSd), DBNull.Value)
                        Dim yrVal As Integer
                        Dim moVal As Integer
                        Dim wkVal As Integer

                        If sdObj IsNot DBNull.Value Then
                            Dim sd = CDate(sdObj)
                            yrVal = sd.Year
                            moVal = sd.Month
                            wkVal = GetIsoWeekNumber(sd)
                        Else
                            yrVal = DateTime.Now.Year
                            moVal = DateTime.Now.Month
                            wkVal = GetIsoWeekNumber(DateTime.Now)
                        End If

                        Using cmd As New SqlCommand(sql, conn)
                            cmd.Parameters.AddWithValue("@yr", yrVal)
                            cmd.Parameters.AddWithValue("@mo", moVal)
                            cmd.Parameters.AddWithValue("@wk", wkVal)
                            cmd.Parameters.AddWithValue("@sh", If(cSh > 0, Int_(ws, r, cSh), 1))
                            cmd.Parameters.AddWithValue("@sd", sdObj)
                            cmd.Parameters.AddWithValue("@ln", ln)
                            cmd.Parameters.AddWithValue("@nd", If(cNode > 0, CType(Str(ws, r, cNode), Object), DBNull.Value))
                            cmd.Parameters.AddWithValue("@po", If(cPO > 0, CType(Str(ws, r, cPO), Object), DBNull.Value))
                            cmd.Parameters.AddWithValue("@pi", If(cProd > 0, CType(Str(ws, r, cProd), Object), DBNull.Value))
                            cmd.Parameters.AddWithValue("@pn", If(cPName > 0, CType(Str(ws, r, cPName), Object), DBNull.Value))
                            cmd.Parameters.AddWithValue("@pf", If(cFam > 0, CType(Str(ws, r, cFam), Object), DBNull.Value))
                            cmd.Parameters.AddWithValue("@spt", If(cSPT > 0, Dbl(ws, r, cSPT), 0.0))
                            cmd.Parameters.AddWithValue("@dt", If(cDT > 0, Dbl(ws, r, cDT), 0.0))
                            cmd.Parameters.AddWithValue("@ut", If(cUT > 0, Dbl(ws, r, cUT), 0.0))
                            cmd.Parameters.AddWithValue("@gd", If(cGood > 0, Int_(ws, r, cGood), 0))
                            cmd.Parameters.AddWithValue("@bd", If(cBad > 0, Int_(ws, r, cBad), 0))
                            cmd.Parameters.AddWithValue("@op", If(cOps > 0, CType(Dbl(ws, r, cOps), Object), DBNull.Value))
                            cmd.Parameters.AddWithValue("@by", If(Session("Username")?.ToString(), "system"))
                            cmd.ExecuteNonQuery()
                            rows += 1
                        End Using
                    Next
                End Using
                Dim curYear As Integer = DateTime.Now.Year
                Dim curWk As Integer = GetIsoWeekNumber(DateTime.Now)
                Log_(conn, "SPT", fn, curYear, curWk, rows, "Success")
                ShowOK($"SPT uploaded: {rows:N0} rows.")
                LoadLog()
            Catch ex As Exception
                ShowErr("SPT upload failed: " & ex.Message)
            End Try
        End Using
    End Sub

    ' ─────────────────────────────────────────────
    ' UT UPLOAD
    '
    ' File: TIDAK ADA header row — semua baris adalah data.
    ' Mapping posisional (1-based):
    '   Col 1  = SerialNo
    '   Col 4  = StationDesc
    '   Col 6  = State ("Pass" / "Fail")
    '   Col 7  = CreatedOn (datetime) → sumber Year/Month/Week
    '   Col 8  = OrderNo
    '   Col 9  = ProductID
    '   Col 11 = BookedOn (datetime)
    '   Col 12 = CycleTime
    '   Col 15 = Shift (1/2/3)  ← hanya untuk referensi, tidak ada di WeeklyUT schema
    '
    ' WeeklyUT columns (dari schema):
    '   YearNum, MonthNum, WeekNum, SerialNo, StationDesc,
    '   ProductID, OrderNo, State, DMH (=0, diisi sp_UpdateUTDMH),
    '   SeqNo (nullable), CreatedOn, BookedOn, CycleTime, UploadedBy
    '
    ' CATATAN: WeeklyUT tidak punya kolom Shift → tidak diinsert.
    ' ─────────────────────────────────────────────
    Private Function UpdateUTDMH(conn As SqlConnection) As Integer
        ' Jalankan SP (UPDATE WeeklyUT.DMH dari MasterMTM)
        Using cmd As New SqlCommand("sp_UpdateUTDMH", conn)
            cmd.CommandType = CommandType.StoredProcedure
            cmd.CommandTimeout = 120
            ' SP punya dua statement: UPDATE lalu SELECT COUNT
            ' Gunakan ExecuteReader + NextResult agar keduanya dieksekusi
            Using dr = cmd.ExecuteReader()
                Do
                    If dr.Read() Then
                        Try : Return CInt(dr("Unmatched")) : Catch : End Try
                    End If
                Loop While dr.NextResult()
            End Using
        End Using
        Return 0
    End Function

    Protected Sub btnUT_Click(sender As Object, e As EventArgs)
        If Not fuUT.HasFile Then ShowErr("Select a UT file first.") : Return
        Dim fn = fuUT.FileName : Dim rows As Integer = 0

        ' Positional column constants (1-based, no header row)
        Const C_SERIAL As Integer = 1
        Const C_STATION As Integer = 4
        Const C_STATE As Integer = 6
        Const C_CREATED As Integer = 7
        Const C_ORDER As Integer = 8
        Const C_PRODUCT As Integer = 9
        Const C_BOOKED As Integer = 11
        Const C_CYCLE As Integer = 12

        Using conn As New SqlConnection(ConnStr)
            Try
                conn.Open()
                Using pkg As New ExcelPackage(fuUT.PostedFile.InputStream)
                    Dim ws = pkg.Workbook.Worksheets(1)
                    If ws.Dimension Is Nothing Then
                        ShowErr("UT file is empty.") : Return
                    End If

                    ' INSERT langsung ambil DMH dari MasterMTM via subquery
                    ' Tidak perlu SP terpisah — lebih reliable
                    Dim sql =
                        "INSERT INTO WeeklyUT" &
                        "(YearNum,MonthNum,WeekNum,SerialNo,StationDesc," &
                        "ProductID,OrderNo,State,DMH,CreatedOn,BookedOn,CycleTime,UploadedBy) " &
                        "VALUES(@yr,@mo,@wk,@sn,@st,@pi,@on,@sta," &
                        "ISNULL((SELECT MAX(DMH_Hours) FROM MasterMTM " &
                        "        WHERE LTRIM(RTRIM(StationDesc))=LTRIM(RTRIM(@st)) " &
                        "          AND LTRIM(RTRIM(ProductRef))=LTRIM(RTRIM(@pi)) " &
                        "          AND DMH_Hours > 0),0)," &
                        "@cr,@bk,@cy,@by)"

                    For r = 1 To ws.Dimension.End.Row   ' Row 1 = data pertama (no header)
                        Dim stVal = Str(ws, r, C_STATION)
                        If stVal = "" Then Continue For

                        ' Derive Year/Month/Week dari CreatedOn
                        Dim crObj = DtVal(ws, r, C_CREATED)
                        Dim yrVal As Integer
                        Dim moVal As Integer
                        Dim wkVal As Integer

                        If crObj IsNot DBNull.Value Then
                            Dim crDate = CDate(crObj)
                            yrVal = crDate.Year
                            moVal = crDate.Month
                            wkVal = GetIsoWeekNumber(crDate)
                        Else
                            yrVal = DateTime.Now.Year
                            moVal = DateTime.Now.Month
                            wkVal = GetIsoWeekNumber(DateTime.Now)
                        End If

                        ' State: default "Pass" jika kosong
                        Dim stateVal = Str(ws, r, C_STATE)
                        If stateVal = "" Then stateVal = "Pass"

                        ' CycleTime: bisa timedelta Excel (stored as days from 1899-12-30)
                        Dim cyVal As Object = DBNull.Value
                        Dim cyRaw = ws.Cells(r, C_CYCLE).Value
                        If cyRaw IsNot Nothing Then
                            If TypeOf cyRaw Is TimeSpan Then
                                cyVal = CType(cyRaw, TimeSpan).TotalSeconds.ToString("F0")
                            ElseIf TypeOf cyRaw Is DateTime Then
                                Dim cyDt = CDate(cyRaw)
                                Dim totalSec = (cyDt - New DateTime(1899, 12, 30)).TotalSeconds
                                cyVal = totalSec.ToString("F0")
                            Else
                                Dim cyStr = cyRaw.ToString().Trim()
                                If cyStr <> "" Then cyVal = cyStr
                            End If
                        End If

                        Using cmd As New SqlCommand(sql, conn)
                            cmd.Parameters.AddWithValue("@yr", yrVal)
                            cmd.Parameters.AddWithValue("@mo", moVal)
                            cmd.Parameters.AddWithValue("@wk", wkVal)
                            cmd.Parameters.AddWithValue("@sn", CType(Str(ws, r, C_SERIAL), Object))
                            cmd.Parameters.AddWithValue("@st", stVal)
                            cmd.Parameters.AddWithValue("@pi", CType(Str(ws, r, C_PRODUCT), Object))
                            cmd.Parameters.AddWithValue("@on", CType(Str(ws, r, C_ORDER), Object))
                            cmd.Parameters.AddWithValue("@sta", stateVal)
                            cmd.Parameters.AddWithValue("@cr", crObj)
                            cmd.Parameters.AddWithValue("@bk", DtVal(ws, r, C_BOOKED))
                            cmd.Parameters.AddWithValue("@cy", cyVal)
                            cmd.Parameters.AddWithValue("@by", If(Session("Username")?.ToString(), "system"))
                            cmd.ExecuteNonQuery()
                            rows += 1
                        End Using
                    Next
                End Using

                Dim unmatched = UpdateUTDMH(conn)
                Dim curYear As Integer = DateTime.Now.Year
                Dim curWk As Integer = GetIsoWeekNumber(DateTime.Now)
                Log_(conn, "UT", fn, curYear, curWk, rows, "Success")
                ShowOK($"UT uploaded: {rows:N0} rows. DMH unmatched: {unmatched}")
                LoadLog()
            Catch ex As Exception
                ShowErr("UT upload failed: " & ex.Message)
            End Try
        End Using
    End Sub


    ' ─────────────────────────────────────────────
    ' ANDON UPLOAD
    '
    ' Filter: hanya ANDON Type yang mengandung "Machine" yang diinsert.
    ' Process Quality, Material, Safety → dilewati.
    ' WeeklyAndon columns:
    '   YearNum, MonthNum, WeekNum, Shift, TSDate, AndonType,
    '   Issue, NodeName, NodePath, EventState, BD_Hours, PeriodNorm,
    '   DateTimeAct, DateTimeNorm, CommentAct, UserNameNorm, CommentNorm, UploadedBy
    ' ─────────────────────────────────────────────
    Protected Sub btnAndon_Click(sender As Object, e As EventArgs)
        If Not fuAndon.HasFile Then ShowErr("Select an Andon file first.") : Return
        Dim fn = fuAndon.FileName : Dim rows As Integer = 0, skipped As Integer = 0

        Using conn As New SqlConnection(ConnStr)
            Try
                conn.Open()
                Using pkg As New ExcelPackage(fuAndon.PostedFile.InputStream)
                    Dim ws = pkg.Workbook.Worksheets(1)
                    Dim m = ColMap(ws)

                    Dim cSh = ColIndex(m, "Shift", "SHIFT")
                    Dim cTS = ColIndex(m, "TSDate", "TS Date", "TSdate")
                    Dim cTypee = ColIndex(m, "ANDON Type", "AndonType", "Andon Type")
                    Dim cIssue = ColIndex(m, "Issue", "ISSUE")
                    Dim cNode = ColIndex(m, "Node Name", "NodeName")
                    Dim cPath = ColIndex(m, "Node", "NodePath")
                    Dim cState = ColIndex(m, "Event State", "EventState")
                    Dim cNorm = ColIndex(m, "Period Norm", "PeriodNorm")
                    Dim cAct = ColIndex(m, "Date Time Act", "DateTimeAct")
                    Dim cNormDT = ColIndex(m, "Date Time Norm", "DateTimeNorm")
                    Dim cNormNm = ColIndex(m, "User Name Norm", "UserNameNorm")
                    Dim cComAct = ColIndex(m, "Comment Act", "CommentAct")
                    Dim cComNorm = ColIndex(m, "Comment Norm", "CommentNorm")

                    ' WeeklyAndon schema: DateTimeNorm dulu, baru CommentAct, UserNameNorm, CommentNorm
                    Dim sql = "INSERT INTO WeeklyAndon" &
                              "(YearNum,MonthNum,WeekNum,Shift,TSDate,AndonType," &
                              "Issue,NodeName,NodePath,EventState,BD_Hours,PeriodNorm," &
                              "DateTimeAct,DateTimeNorm,CommentAct,UserNameNorm,CommentNorm,UploadedBy) " &
                              "VALUES(@yr,@mo,@wk,@sh,@ts,@at,@is,@nn,@np,@es,@bd,@pn," &
                              "@da,@dn,@ca,@un,@cn,@by)"

                    For r = 2 To ws.Dimension.End.Row
                        Dim nn = Str(ws, r, cNode)
                        If nn = "" Then Continue For

                        ' FILTER: Machine type only
                        Dim andonType = If(cTypee > 0, Str(ws, r, cTypee), "")
                        If Not andonType.ToLower().Contains("machine") Then
                            skipped += 1
                            Continue For
                        End If

                        ' Derive Year/Month/Week dari TSDate
                        Dim tsDateObj = If(cTS > 0, DtVal(ws, r, cTS), DBNull.Value)
                        Dim yr As Object = DBNull.Value
                        Dim mo As Object = DBNull.Value
                        Dim wk As Object = DBNull.Value
                        If tsDateObj IsNot DBNull.Value Then
                            Dim tsDate = CDate(tsDateObj)
                            yr = tsDate.Year
                            mo = tsDate.Month
                            wk = GetIsoWeekNumber(tsDate)
                        End If

                        ' BD_Hours dari PeriodNorm
                        Dim bdHours As Double = 0.0
                        If cNorm > 0 Then bdHours = ParseBDFromPeriodNorm(ws, r, cNorm)

                        ' NodePath
                        Dim nodePath As Object = DBNull.Value
                        If cPath > 0 AndAlso cPath <> cNode Then
                            Dim np = Str(ws, r, cPath)
                            If np <> "" Then nodePath = np
                        End If

                        ' PeriodNorm raw string
                        Dim pnVal As Object = DBNull.Value
                        If cNorm > 0 Then
                            Dim rawCell = ws.Cells(r, cNorm).Value
                            If rawCell IsNot Nothing Then
                                Dim pnStr = rawCell.ToString().Trim()
                                If pnStr <> "" Then pnVal = pnStr
                            End If
                        End If

                        Using cmd As New SqlCommand(sql, conn)
                            cmd.Parameters.AddWithValue("@yr", yr)
                            cmd.Parameters.AddWithValue("@mo", mo)
                            cmd.Parameters.AddWithValue("@wk", wk)
                            cmd.Parameters.AddWithValue("@sh", If(cSh > 0, CType(Dbl(ws, r, cSh), Object), DBNull.Value))
                            cmd.Parameters.AddWithValue("@ts", tsDateObj)
                            cmd.Parameters.AddWithValue("@at", andonType)
                            cmd.Parameters.AddWithValue("@is", If(cIssue > 0, CType(Str(ws, r, cIssue), Object), DBNull.Value))
                            cmd.Parameters.AddWithValue("@nn", nn)
                            cmd.Parameters.AddWithValue("@np", nodePath)
                            cmd.Parameters.AddWithValue("@es", If(cState > 0, CType(Str(ws, r, cState), Object), DBNull.Value))
                            cmd.Parameters.AddWithValue("@bd", bdHours)
                            cmd.Parameters.AddWithValue("@pn", pnVal)
                            cmd.Parameters.AddWithValue("@da", If(cAct > 0, DtVal(ws, r, cAct), DBNull.Value))
                            cmd.Parameters.AddWithValue("@dn", If(cNormDT > 0, DtVal(ws, r, cNormDT), DBNull.Value))
                            cmd.Parameters.AddWithValue("@ca", If(cComAct > 0, CType(Str(ws, r, cComAct), Object), DBNull.Value))
                            cmd.Parameters.AddWithValue("@un", If(cNormNm > 0, CType(Str(ws, r, cNormNm), Object), DBNull.Value))
                            cmd.Parameters.AddWithValue("@cn", If(cComNorm > 0, CType(Str(ws, r, cComNorm), Object), DBNull.Value))
                            cmd.Parameters.AddWithValue("@by", If(Session("Username")?.ToString(), "system"))
                            cmd.ExecuteNonQuery()
                            rows += 1
                        End Using
                    Next
                End Using

                Dim curYear As Integer = DateTime.Now.Year
                Dim curWk As Integer = GetIsoWeekNumber(DateTime.Now)
                Log_(conn, "ANDON", fn, curYear, curWk, rows, "Success")
                ShowOK($"Andon uploaded: {rows:N0} rows (Machine only). {skipped:N0} non-machine rows skipped.")
                LoadLog()
            Catch ex As Exception
                ShowErr("Andon upload failed: " & ex.Message)
            End Try
        End Using
    End Sub

    ' ─────────────────────────────────────────────
    ' CALCULATE OEE
    ' ─────────────────────────────────────────────
    Protected Sub btnCalc_Click(sender As Object, e As EventArgs)
        Dim yr = GetYear() : Dim wk = GetWeek()
        Using conn As New SqlConnection(ConnStr)
            Try
                conn.Open()
                Using cmd As New SqlCommand("sp_CalculateOEE", conn)
                    cmd.CommandType = CommandType.StoredProcedure
                    cmd.Parameters.AddWithValue("@YearNum", yr)
                    cmd.Parameters.AddWithValue("@WeekNum", wk)
                    cmd.ExecuteNonQuery()
                End Using
                ShowOK($"OEE calculated for Year {yr} WK{wk:D2}. " &
                       $"<a href='Dashboard.aspx' style='color:inherit;font-weight:700;text-decoration:underline'>View Dashboard →</a>")
            Catch ex As Exception
                ShowErr("OEE calculation failed: " & ex.Message)
            End Try
        End Using
    End Sub
End Class