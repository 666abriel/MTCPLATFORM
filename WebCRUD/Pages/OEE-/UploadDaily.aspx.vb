Imports System.Data
Imports System.Data.SqlClient
Imports OfficeOpenXml

' ============================================================
' UploadDaily.aspx.vb  v4
'
' Fix A — UT start row:
'   File has header on row 1 → data starts row 2.
'   Was: For r = 1 To ...   → inserted header as data row.
'   Now: For r = 2 To ...
'
' Fix B — UT column constants corrected (from header inspection):
'   Col 1  = Serial no.          → SerialNo
'   Col 4  = Station desc.       → StationDesc
'   Col 5  = Product ID (num)    → ProductID
'   Col 6  = State               → State
'   Col 7  = Created on          → TxDate
'   Col 8  = Order no.           → OrderNo
'   Col 9  = Part no. (string)   → ProductName
'   Col 10 = Station no. (num)   → StationNo
'   Col 12 = Cycle time          → CycleTime
'   Col 13 = MSL expiration date → always NULL, mapped to Failure (DBNull)
'
'   Was wrong:
'     C_STNO=3  (col3='Pos. no./booking', not StationNo)
'     C_PRODUCT=9  (col9='Part no.'=ProductName, not ProductID)
'     C_PRODNAME=10 (col10='Station no.'=StationNo, not ProductName)
'
' Fix C — SPT values converted minutes → hours (/60):
'   ep-wk1 stores SPT/DT/UT in minutes.
'   DB_Drive1.Daily_SPT expects hours.
'   Was: stored raw minute values (e.g. 59.98 instead of ~1.0).
'   Now: Dbl(...) / 60.0 for SPT, DT, UT.
'
' Fix F — SPT aggregate before insert:
'   File LDS punya banyak rows per jam per line per shift.
'   Insert per-row + duplicate guard → hanya row pertama masuk (SPT kecil).
'   Fix: aggregate (SUM) in-memory by ShiftDate+Shift+LineName, insert 1 row per group.
'
' Fix G — Dbl() bypass ToString() untuk numeric types:
'   EPPlus return Double dengan number_format '#,##0.00'.
'   ToString() di Windows locale Indonesia → "59,98" (koma=desimal).
'   InvariantCulture TryParse → koma=thousands → 5998 atau nilai raksasa.
'   Fix: cast langsung jika value sudah Double/Single/Decimal/Int.
'   ColMap normalises double-spaces in header keys.
'
' Fix E (carried from v3) — OEE calc uses ExecuteNonQuery:
'   sp_Daily_CalcRange emits multiple result sets; ExecuteReader
'   would crash on "DatesProcessed" column lookup.
' ============================================================
Public Class UploadDaily
    Inherits System.Web.UI.Page

    Private ReadOnly ConnStr As String =
        "Server=10.155.128.50;Database=DBRecord;" &
        "User=automation;Password=Pass1234;TrustServerCertificate=True;Connect Timeout=60;"

    ' ══════════════════════════════════════════════════════════
    ' PAGE LOAD
    ' ══════════════════════════════════════════════════════════
    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load
        If Session("Username") Is Nothing Then
            Response.Redirect("~/Pages/Auth/login.aspx")
            Return
        End If
        If Not IsPostBack Then LoadLog()
    End Sub

    ' ══════════════════════════════════════════════════════════
    ' LOG
    ' ══════════════════════════════════════════════════════════
    Private Sub LoadLog()
        Using conn As New SqlConnection(ConnStr)
            Try
                conn.Open()
                Dim dt As New DataTable()
                Using cmd As New SqlCommand(
                    "SELECT TOP 40 UploadDate,FileType,FileName,YearNum,WeekNum," &
                    "RowsInserted,Status,UploadedBy FROM UploadLog " &
                    "ORDER BY UploadDate DESC", conn)
                    dt.Load(cmd.ExecuteReader())
                End Using
                gvLog.DataSource = dt : gvLog.DataBind()
            Catch : End Try
        End Using
    End Sub

    ' ══════════════════════════════════════════════════════════
    ' EXCEL HELPERS
    ' ══════════════════════════════════════════════════════════

    ' Normalize whitespace: trim edges + collapse internal runs to single space
    Private Shared Function NormWS(s As String) As String
        If s Is Nothing Then Return ""
        s = s.Trim()
        Do While s.Contains("  ")
            s = s.Replace("  ", " ")
        Loop
        Return s
    End Function

    ' Build header→column-index map (case-insensitive, whitespace-normalised)
    Private Function ColMap(ws As ExcelWorksheet) As Dictionary(Of String, Integer)
        Dim m As New Dictionary(Of String, Integer)(StringComparer.OrdinalIgnoreCase)
        If ws.Dimension Is Nothing Then Return m
        For c = 1 To ws.Dimension.End.Column
            Dim raw = ws.Cells(1, c).Value?.ToString()
            If raw Is Nothing Then Continue For
            Dim h = NormWS(raw)
            If Not String.IsNullOrEmpty(h) AndAlso Not m.ContainsKey(h) Then
                m(h) = c
            End If
        Next
        Return m
    End Function

    ' Return first matching column index (case-insensitive, whitespace-normalised)
    Private Function CI(m As Dictionary(Of String, Integer),
                        ParamArray names() As String) As Integer
        For Each n In names
            If m.ContainsKey(n) Then Return m(n)
        Next
        For Each n In names
            Dim nNorm = NormWS(n)
            For Each kv In m
                If String.Equals(kv.Key, nNorm, StringComparison.OrdinalIgnoreCase) Then
                    Return kv.Value
                End If
            Next
        Next
        Return -1
    End Function

    ' Safe cell → String
    Private Function Str(ws As ExcelWorksheet, r As Integer, c As Integer) As String
        If c < 1 Then Return ""
        Return If(ws.Cells(r, c).Value?.ToString().Trim(), "")
    End Function

    ' Safe cell → Double (NaN/Infinity guarded)
    Private Function Dbl(ws As ExcelWorksheet, r As Integer, c As Integer) As Double
        If c < 1 Then Return 0.0
        Dim v = ws.Cells(r, c).Value
        If v Is Nothing OrElse TypeOf v Is DBNull Then Return 0.0

        ' ── Numeric types dari EPPlus: cast langsung, jangan lewat ToString()
        '    Hindari regional-locale bug: ToString() pada sistem Indonesian
        '    menghasilkan "59,98" (koma=desimal), lalu InvariantCulture
        '    membaca koma sebagai thousands-sep → 5998 atau nilai raksasa.
        If TypeOf v Is Double Then
            Dim dv = CType(v, Double)
            If Double.IsNaN(dv) OrElse Double.IsInfinity(dv) Then Return 0.0
            Return dv
        End If
        If TypeOf v Is Single Then
            Dim sv = CDbl(CType(v, Single))
            If Double.IsNaN(sv) OrElse Double.IsInfinity(sv) Then Return 0.0
            Return sv
        End If
        If TypeOf v Is Decimal Then Return CDbl(CType(v, Decimal))
        If TypeOf v Is Int64 Then Return CDbl(CType(v, Int64))
        If TypeOf v Is Int32 Then Return CDbl(CType(v, Int32))
        If TypeOf v Is Int16 Then Return CDbl(CType(v, Int16))
        If TypeOf v Is Byte Then Return CDbl(CType(v, Byte))

        ' ── String fallback: normalise separator sebelum parse
        '    Deteksi apakah string pakai koma sebagai desimal separator.
        '    Pattern: ...digit,digit(1-15 digit)$  → koma = desimal
        '    Ganti koma→titik, hapus titik-ribuan jika ada.
        Dim s As String = v.ToString().Trim()
        If s = "" Then Return 0.0

        ' Hapus currency/whitespace symbols
        s = s.Replace("$", "").Replace("€", "").Replace(" ", "").Trim()

        Dim commaPos = s.LastIndexOf(","c)
        Dim dotPos = s.LastIndexOf("."c)

        If commaPos > dotPos Then
            ' Koma adalah desimal separator (e.g. "59,98" atau "1.234,56")
            s = s.Replace(".", "")   ' hapus thousands-dot
            s = s.Replace(",", ".")  ' koma → titik desimal
        Else
            ' Titik adalah desimal separator (e.g. "59.98" atau "1,234.56")
            s = s.Replace(",", "")   ' hapus thousands-comma
        End If

        Dim d As Double
        If Not Double.TryParse(s, Globalization.NumberStyles.Any,
                               Globalization.CultureInfo.InvariantCulture, d) Then
            Return 0.0
        End If
        If Double.IsNaN(d) OrElse Double.IsInfinity(d) Then Return 0.0
        Return d
    End Function

    ' Safe cell → Integer (overflow guarded)
    Private Function Int_(ws As ExcelWorksheet, r As Integer, c As Integer) As Integer
        Dim d = Dbl(ws, r, c)
        If d < Integer.MinValue OrElse d > Integer.MaxValue Then Return 0
        Return CInt(Math.Round(d))
    End Function

    ' Shift value as Integer in [minV..maxV]
    Private Function ShiftVal(ws As ExcelWorksheet, r As Integer, c As Integer,
                               Optional minV As Integer = 1,
                               Optional maxV As Integer = 9) As Integer
        If c < 1 Then Return minV
        Dim d = Dbl(ws, r, c)
        If d < minV OrElse d = 0 Then Return minV
        If d > maxV Then Return maxV
        Return CInt(Math.Round(d))
    End Function

    ' Safe cell → DateTime (handles EPPlus Double/Long OA serials + string formats)
    Private Function DtVal(ws As ExcelWorksheet, r As Integer, c As Integer) As Object
        If c < 1 Then Return DBNull.Value
        Dim v = ws.Cells(r, c).Value
        If v Is Nothing OrElse TypeOf v Is DBNull Then Return DBNull.Value

        If TypeOf v Is DateTime Then Return CType(v, DateTime)

        If TypeOf v Is Double Then
            Dim oad = CType(v, Double)
            If Not Double.IsNaN(oad) AndAlso Not Double.IsInfinity(oad) AndAlso oad > 1000 Then
                Try : Return DateTime.FromOADate(oad) : Catch : End Try
            End If
            Return DBNull.Value
        End If

        If TypeOf v Is Int64 OrElse TypeOf v Is Int32 Then
            Try
                Dim oaL = CDbl(v)
                If oaL > 1000 Then Return DateTime.FromOADate(oaL)
            Catch : End Try
        End If

        Dim s As String = v.ToString().Trim()
        If s = "" Then Return DBNull.Value

        Dim oaNum As Double
        If Double.TryParse(s, Globalization.NumberStyles.Any,
                           Globalization.CultureInfo.InvariantCulture, oaNum) AndAlso
           oaNum > 1000 AndAlso Not Double.IsNaN(oaNum) Then
            Try : Return DateTime.FromOADate(oaNum) : Catch : End Try
        End If

        Dim formats() As String = {
            "MM/dd/yyyy HH.mm.ss", "M/d/yyyy HH.mm.ss",
            "MM/dd/yyyy H.mm.ss", "M/d/yyyy H.mm.ss",
            "MM/dd/yyyy HH:mm:ss", "M/d/yyyy HH:mm:ss",
            "MM/dd/yyyy H:mm:ss", "M/d/yyyy H:mm:ss",
            "dd/MM/yyyy HH.mm.ss", "d/M/yyyy HH.mm.ss",
            "dd/MM/yyyy H.mm.ss", "d/M/yyyy H.mm.ss",
            "dd/MM/yyyy HH:mm:ss", "d/M/yyyy HH:mm:ss",
            "dd/MM/yyyy H:mm:ss", "d/M/yyyy H:mm:ss",
            "yyyy-MM-dd HH:mm:ss", "yyyy-MM-dd HH.mm.ss",
            "yyyy-MM-dd H:mm:ss",
            "yyyy-MM-dd", "dd/MM/yyyy", "M/d/yyyy", "MM/dd/yyyy"
        }
        Dim dt As DateTime
        If DateTime.TryParseExact(s, formats,
                Globalization.CultureInfo.InvariantCulture,
                Globalization.DateTimeStyles.None, dt) Then Return dt
        If DateTime.TryParse(s, dt) Then Return dt
        Return DBNull.Value
    End Function

    ' Parse BD_Hours from PeriodNorm ("0000:MM:SS" / OA fraction / decimal hours)
    Private Function ParseBD(ws As ExcelWorksheet, r As Integer, c As Integer) As Double
        If c < 1 Then Return 0.0
        Dim v = ws.Cells(r, c).Value
        If v Is Nothing OrElse TypeOf v Is DBNull Then Return 0.0

        If TypeOf v Is DateTime Then
            Try
                Dim hrs = (CDate(v) - New DateTime(1899, 12, 30)).TotalHours
                If Double.IsNaN(hrs) OrElse Double.IsInfinity(hrs) Then Return 0.0
                Return Math.Round(Math.Abs(hrs), 4)
            Catch : Return 0.0
            End Try
        End If

        Dim s As String = v.ToString().Trim()
        If s = "" Then Return 0.0

        Dim oaNum As Double
        If Double.TryParse(s, Globalization.NumberStyles.Any,
                           Globalization.CultureInfo.InvariantCulture, oaNum) Then
            If Double.IsNaN(oaNum) OrElse Double.IsInfinity(oaNum) Then Return 0.0
            If oaNum > 0 AndAlso oaNum < 1 Then Return Math.Round(oaNum * 24.0, 4)
            If oaNum >= 1 AndAlso oaNum < 9999 Then Return Math.Round(oaNum, 4)
        End If

        ' "HHHH:MM:SS" — LDS Andon format e.g. "0000:12:41"
        If s.Length >= 5 AndAlso s(4) = ":"c Then
            Dim p2 = s.Split(":"c)
            Dim h2 As Double = 0, mm2 As Double = 0, ss2 As Double = 0
            Select Case p2.Length
                Case 3 : Double.TryParse(p2(0), h2) : Double.TryParse(p2(1), mm2) : Double.TryParse(p2(2), ss2)
                Case 2 : Double.TryParse(p2(0), h2) : Double.TryParse(p2(1), mm2)
                Case 1 : Double.TryParse(p2(0), h2)
            End Select
            Return Math.Round(h2 + mm2 / 60.0 + ss2 / 3600.0, 4)
        End If

        Dim raw = If(s.Length > 2, s.Substring(2).Trim(), s.Trim())
        Dim p = raw.Split(":"c)
        Dim h As Double = 0, mm As Double = 0, ss As Double = 0
        Select Case p.Length
            Case 3 : Double.TryParse(p(0), h) : Double.TryParse(p(1), mm) : Double.TryParse(p(2), ss)
            Case 2 : Double.TryParse(p(0), h) : Double.TryParse(p(1), mm)
            Case 1 : Double.TryParse(p(0), h)
        End Select
        Return Math.Round(h + mm / 60.0 + ss / 3600.0, 4)
    End Function

    ' ISO-8601 week number
    Private Function ISOWeek(d As DateTime) As Integer
        Dim day = Globalization.CultureInfo.InvariantCulture.Calendar.GetDayOfWeek(d)
        If day >= DayOfWeek.Monday AndAlso day <= DayOfWeek.Wednesday Then d = d.AddDays(3)
        Return Globalization.CultureInfo.InvariantCulture.Calendar.GetWeekOfYear(
            d, Globalization.CalendarWeekRule.FirstFourDayWeek, DayOfWeek.Monday)
    End Function

    Private Sub WriteLog(conn As SqlConnection, fType As String, fName As String,
                         yr As Integer, wk As Integer, rows As Integer,
                         status As String, Optional err As String = "")
        Using cmd As New SqlCommand(
            "INSERT INTO UploadLog(FileType,FileName,YearNum,WeekNum," &
            "RowsInserted,Status,ErrorMsg,UploadedBy) " &
            "VALUES(@ft,@fn,@yr,@wk,@r,@s,@e,@b)", conn)
            cmd.Parameters.AddWithValue("@ft", fType)
            cmd.Parameters.AddWithValue("@fn", fName)
            cmd.Parameters.AddWithValue("@yr", yr)
            cmd.Parameters.AddWithValue("@wk", wk)
            cmd.Parameters.AddWithValue("@r", rows)
            cmd.Parameters.AddWithValue("@s", status)
            cmd.Parameters.AddWithValue("@e",
                If(String.IsNullOrEmpty(err), CType(DBNull.Value, Object), err))
            cmd.Parameters.AddWithValue("@b",
                If(Session("Username")?.ToString(), "system"))
            cmd.ExecuteNonQuery()
        End Using
    End Sub

    Private Sub ShowOK(msg As String)
        lblMsg.Text = "✓  " & msg : lblMsg.CssClass = "status-bar ok" : lblMsg.Visible = True
    End Sub
    Private Sub ShowWarn(msg As String)
        lblMsg.Text = "⚠  " & msg : lblMsg.CssClass = "status-bar warn" : lblMsg.Visible = True
    End Sub
    Private Sub ShowErr(msg As String)
        lblMsg.Text = "✗  " & msg : lblMsg.CssClass = "status-bar err" : lblMsg.Visible = True
    End Sub

    ' ══════════════════════════════════════════════════════════
    ' SPT UPLOAD → Daily_SPT
    '
    ' Source: LDS Performance export (ep-wk1.xlsx, LDS_Performance_1.xlsx, dll)
    ' Has header row — uses ColMap/CI.
    ' Insert PER ROW (per ProductionOrder per jam) — tidak di-aggregate di sini.
    ' SUM(SPT_Hours) GROUP BY LineName dilakukan di sp_Daily_CalcOEE.
    ' Duplicate guard per row: ShiftDate+Shift+LineName+PO+StartTime.
    ' SPT/DT/UT dalam MENIT → dibagi 60 sebelum insert.
    ' ══════════════════════════════════════════════════════════
    Protected Sub btnSPT_Click(sender As Object, e As EventArgs)
        If Not fuSPT.HasFile Then ShowErr("Select an SPT file first.") : Return
        Dim fn = fuSPT.FileName
        Dim rows As Integer = 0, rowErr As Integer = 0

        Using conn As New SqlConnection(ConnStr)
            Try
                conn.Open()
                Using pkg As New ExcelPackage(fuSPT.PostedFile.InputStream)
                    Dim ws = pkg.Workbook.Worksheets(1)
                    Dim m = ColMap(ws)

                    ' ── Column lookup ────────────────────────────────────
                    Dim cSh = CI(m, "Shift", "SHIFT")
                    Dim cSd = CI(m, "ShiftDate", "Shift Date", "Date")
                    Dim cLn = CI(m, "Line Name", "LineName", "Line", "LINE")
                    Dim cNd = CI(m, "Node", "NodePath")
                    Dim cPO = CI(m, "Production Order", "ProductionOrderNo")
                    Dim cPrd = CI(m, "Product ID", "ProductID")
                    Dim cPN = CI(m, "Product Name", "ProductName")
                    Dim cFam = CI(m, "Product Family Name", "ProductFamily")
                    Dim cSPT = CI(m, "SPT")
                    Dim cDT = CI(m, "DT")
                    Dim cUT = CI(m, "UT")
                    Dim cGd = CI(m, "Good Parts", "GoodParts", "Good")
                    Dim cBd = CI(m, "Bad Parts", "BadParts", "Bad")
                    Dim cOp = CI(m, "Operators", "Operator")
                    Dim cOEE = CI(m, "OEE_SPT", "OEE SPT", "OEE")
                    Dim cSt = CI(m, "Start Time", "StartTime")
                    ' ─────────────────────────────────────────────────────

                    ' Duplicate guard per row: ShiftDate+Shift+LineName+PO+StartTime
                    ' SUM dilakukan di sp_Daily_CalcOEE (SUM(SPT_Hours) GROUP BY LineName)
                    Dim sql =
                        "IF NOT EXISTS(SELECT 1 FROM Daily_SPT " &
                        " WHERE ShiftDate=@td AND Shift=@sh AND LineName=@ln " &
                        "   AND ISNULL(ProductionOrderNo,'')=ISNULL(@po,'') " &
                        "   AND ISNULL(CAST(StartTime AS NVARCHAR(30)),'')=ISNULL(CAST(@st AS NVARCHAR(30)),'')" &
                        ") " &
                        "INSERT INTO Daily_SPT " &
                        "(ShiftDate,YearNum,MonthNum,WeekNum,Shift,LineName," &
                        " NodePath,ProductionOrderNo,ProductID,ProductName,ProductFamily," &
                        " SPT_Hours,DT_Hours,UT_Hours,GoodParts,BadParts,Operators,OEE_SPT,StartTime) " &
                        "VALUES(@td,@yr,@mo,@wk,@sh,@ln," &
                        " @nd,@po,@pi,@pn,@pf," &
                        " @spt,@dt,@ut,@gd,@bd,@op,@oee,@st)"

                    For r = 2 To ws.Dimension.End.Row
                        Try
                            Dim ln = Str(ws, r, cLn)
                            If ln = "" Then Continue For

                            Dim sdObj = If(cSd > 0, DtVal(ws, r, cSd), DBNull.Value)
                            Dim txDate As Date = Date.Today
                            Dim yr As Integer = txDate.Year
                            Dim mo As Integer = txDate.Month
                            Dim wk As Integer = ISOWeek(txDate)
                            If sdObj IsNot DBNull.Value Then
                                txDate = CDate(sdObj)
                                yr = txDate.Year : mo = txDate.Month : wk = ISOWeek(txDate)
                            End If

                            Dim sh As Integer = ShiftVal(ws, r, cSh)
                            Dim stObj As Object = If(cSt > 0, DtVal(ws, r, cSt), DBNull.Value)
                            Dim poStr As String = If(cPO > 0, Str(ws, r, cPO), "").Trim()
                            Dim poVal As Object = If(poStr <> "", CType(poStr, Object), DBNull.Value)

                            Using cmd As New SqlCommand(sql, conn)
                                cmd.Parameters.AddWithValue("@td", txDate.Date)
                                cmd.Parameters.AddWithValue("@yr", yr)
                                cmd.Parameters.AddWithValue("@mo", mo)
                                cmd.Parameters.AddWithValue("@wk", wk)
                                cmd.Parameters.AddWithValue("@sh", sh)
                                cmd.Parameters.AddWithValue("@ln", ln)
                                cmd.Parameters.AddWithValue("@nd", If(cNd > 0, CType(Str(ws, r, cNd), Object), DBNull.Value))
                                cmd.Parameters.AddWithValue("@po", poVal)
                                cmd.Parameters.AddWithValue("@pi", If(cPrd > 0, CType(Str(ws, r, cPrd), Object), DBNull.Value))
                                cmd.Parameters.AddWithValue("@pn", If(cPN > 0, CType(Str(ws, r, cPN), Object), DBNull.Value))
                                cmd.Parameters.AddWithValue("@pf", If(cFam > 0, CType(Str(ws, r, cFam), Object), DBNull.Value))
                                cmd.Parameters.AddWithValue("@spt", If(cSPT > 0, Dbl(ws, r, cSPT) / 60.0, 0.0))
                                cmd.Parameters.AddWithValue("@dt", If(cDT > 0, Dbl(ws, r, cDT) / 60.0, 0.0))
                                cmd.Parameters.AddWithValue("@ut", If(cUT > 0, Dbl(ws, r, cUT) / 60.0, 0.0))
                                cmd.Parameters.AddWithValue("@gd", If(cGd > 0, Int_(ws, r, cGd), 0))
                                cmd.Parameters.AddWithValue("@bd", If(cBd > 0, Int_(ws, r, cBd), 0))
                                cmd.Parameters.AddWithValue("@op", If(cOp > 0, CType(Dbl(ws, r, cOp), Object), DBNull.Value))
                                cmd.Parameters.AddWithValue("@oee", If(cOEE > 0, CType(Dbl(ws, r, cOEE), Object), DBNull.Value))
                                cmd.Parameters.AddWithValue("@st", stObj)
                                cmd.ExecuteNonQuery()
                                rows += 1
                            End Using
                        Catch ex2 As Exception
                            rowErr += 1
                            If rowErr = 1 Then
                                ShowWarn("First row error (SPT): " & ex2.Message)
                            End If
                        End Try
                    Next r
                End Using

                WriteLog(conn, "SPT-Daily", fn, Date.Today.Year, ISOWeek(Date.Today), rows, "Success")
                If rowErr = 0 Then
                    ShowOK($"SPT uploaded: {rows:N0} rows → Daily_SPT.")
                Else
                    ShowWarn($"SPT uploaded: {rows:N0} rows → Daily_SPT.  {rowErr} rows skipped (data error).")
                End If
                LoadLog()
            Catch ex As Exception
                ShowErr("SPT upload failed: " & ex.Message)
            End Try
        End Using
    End Sub

    ' ══════════════════════════════════════════════════════════
    ' UT UPLOAD → Daily_UT
    '
    ' Source: iTAC export (UT-*.xlsx)
    ' Has header row on row 1 → data starts row 2.  (FIX A)
    ' Positional column mapping (from actual iTAC header):  (FIX B)
    '   C_SERIAL  = 1   "Serial no."
    '   C_STATION = 4   "Station desc."
    '   C_PRODUCT = 5   "Product ID"       ← numeric
    '   C_STATE   = 6   "State"
    '   C_CREATED = 7   "Created on"
    '   C_ORDER   = 8   "Order no."
    '   C_PRODNAME= 9   "Part no."         ← string (ProductName)
    '   C_STNO    = 10  "Station no."      ← numeric
    '   C_CYCLE   = 12  "Cycle time"
    '   Failure   = DBNull (col 13 = MSL exp date, always NULL)
    '
    ' DMH is looked up from MasterMTM via ProductID + StationDesc.
    ' ══════════════════════════════════════════════════════════
    Protected Sub btnUT_Click(sender As Object, e As EventArgs)
        If Not fuUT.HasFile Then ShowErr("Select a UT file first.") : Return
        Dim fn = fuUT.FileName
        Dim rows As Integer = 0, rowErr As Integer = 0

        ' FIX B: corrected column constants based on actual iTAC header
        Const C_SERIAL = 1   ' Serial no.
        Const C_STATION = 4   ' Station desc.
        Const C_PRODUCT = 5   ' Product ID       (numeric → ProductID)
        Const C_STATE = 6   ' State
        Const C_CREATED = 7   ' Created on       → TxDate
        Const C_ORDER = 8   ' Order no.
        Const C_PRODNAME = 9   ' Part no.         (string → ProductName)
        Const C_STNO = 10  ' Station no.      (numeric → StationNo)
        Const C_CYCLE = 12  ' Cycle time

        Using conn As New SqlConnection(ConnStr)
            Try
                conn.Open()
                Using pkg As New ExcelPackage(fuUT.PostedFile.InputStream)
                    Dim ws = pkg.Workbook.Worksheets(1)
                    If ws.Dimension Is Nothing Then ShowErr("UT file is empty.") : Return

                    Dim sql =
                        "INSERT INTO Daily_UT " &
                        "(TxDate,YearNum,MonthNum,WeekNum," &
                        " SerialNo,StationNo,StationDesc,ProductID,ProductName," &
                        " OrderNo,State,CycleTime,Failure,DMH) " &
                        "VALUES(@td,@yr,@mo,@wk," &
                        " @sn,@stno,@st,@pi,@pn," &
                        " @on,@sta,@cy,@fa," &
                        " ISNULL((SELECT MAX(ISNULL(DMH_Hours,DMH)) FROM MasterMTM " &
                        "          WHERE LTRIM(RTRIM(StationDesc))=LTRIM(RTRIM(@st)) " &
                        "            AND LTRIM(RTRIM(ProductRef))  =LTRIM(RTRIM(@pi)) " &
                        "            AND ISNULL(DMH_Hours,DMH) > 0), 0))"

                    ' FIX A: start from row 2 — row 1 is header
                    For r = 2 To ws.Dimension.End.Row
                        Try
                            Dim stVal = Str(ws, r, C_STATION)
                            If stVal = "" Then Continue For

                            Dim crObj = DtVal(ws, r, C_CREATED)
                            Dim txDate As Date = Date.Today
                            Dim yr As Integer = txDate.Year
                            Dim mo As Integer = txDate.Month
                            Dim wk As Integer = ISOWeek(txDate)
                            If crObj IsNot DBNull.Value Then
                                txDate = CDate(crObj).Date
                                yr = txDate.Year : mo = txDate.Month : wk = ISOWeek(txDate)
                            End If

                            Dim stateVal = Str(ws, r, C_STATE)
                            If stateVal = "" Then stateVal = "Pass"

                            ' CycleTime — stored as number (seconds) in iTAC export
                            Dim cyVal As Object = DBNull.Value
                            Dim cyRaw = ws.Cells(r, C_CYCLE).Value
                            If cyRaw IsNot Nothing AndAlso Not TypeOf cyRaw Is DBNull Then
                                If TypeOf cyRaw Is TimeSpan Then
                                    cyVal = CType(cyRaw, TimeSpan).TotalSeconds.ToString("F0")
                                ElseIf TypeOf cyRaw Is DateTime Then
                                    cyVal = (CDate(cyRaw) - New DateTime(1899, 12, 30)).TotalSeconds.ToString("F0")
                                Else
                                    Dim cs = cyRaw.ToString().Trim()
                                    If cs <> "" Then cyVal = cs
                                End If
                            End If

                            ' ProductID from col 5 — numeric, convert to string for DB
                            Dim piVal As Object = DBNull.Value
                            Dim piRaw = ws.Cells(r, C_PRODUCT).Value
                            If piRaw IsNot Nothing AndAlso Not TypeOf piRaw Is DBNull Then
                                Dim piStr = piRaw.ToString().Trim()
                                If piStr <> "" Then piVal = piStr
                            End If

                            ' StationNo from col 10 — numeric
                            Dim stNoVal As Object = DBNull.Value
                            Dim stNoRaw = ws.Cells(r, C_STNO).Value
                            If stNoRaw IsNot Nothing AndAlso Not TypeOf stNoRaw Is DBNull Then
                                Dim stNoStr = stNoRaw.ToString().Trim()
                                If stNoStr <> "" Then stNoVal = stNoStr
                            End If

                            Using cmd As New SqlCommand(sql, conn)
                                cmd.Parameters.AddWithValue("@td", txDate)
                                cmd.Parameters.AddWithValue("@yr", yr)
                                cmd.Parameters.AddWithValue("@mo", mo)
                                cmd.Parameters.AddWithValue("@wk", wk)
                                cmd.Parameters.AddWithValue("@sn", CType(Str(ws, r, C_SERIAL), Object))
                                cmd.Parameters.AddWithValue("@stno", stNoVal)
                                cmd.Parameters.AddWithValue("@st", stVal)
                                cmd.Parameters.AddWithValue("@pi", piVal)           ' ProductID   (col 5)
                                cmd.Parameters.AddWithValue("@pn", CType(Str(ws, r, C_PRODNAME), Object)) ' ProductName (col 9)
                                cmd.Parameters.AddWithValue("@on", CType(Str(ws, r, C_ORDER), Object))
                                cmd.Parameters.AddWithValue("@sta", stateVal)
                                cmd.Parameters.AddWithValue("@cy", cyVal)
                                cmd.Parameters.AddWithValue("@fa", DBNull.Value)    ' col 13 = MSL exp date, always NULL
                                cmd.ExecuteNonQuery()
                                rows += 1
                            End Using
                        Catch : rowErr += 1
                        End Try
                    Next r
                End Using

                Dim unmatched = UpdateDailyUTDMH(conn)
                WriteLog(conn, "UT-Daily", fn, Date.Today.Year, ISOWeek(Date.Today), rows, "Success")
                If rowErr = 0 Then
                    ShowOK($"UT uploaded: {rows:N0} rows → Daily_UT.  DMH unmatched: {unmatched:N0}")
                Else
                    ShowWarn($"UT uploaded: {rows:N0} rows → Daily_UT.  DMH unmatched: {unmatched:N0}.  {rowErr} rows skipped.")
                End If
                LoadLog()
            Catch ex As Exception
                ShowErr("UT upload failed: " & ex.Message)
            End Try
        End Using
    End Sub

    Private Function UpdateDailyUTDMH(conn As SqlConnection) As Integer
        Try
            Using cmd As New SqlCommand("sp_Daily_UpdateUTDMH", conn)
                cmd.CommandType = CommandType.StoredProcedure
                cmd.CommandTimeout = 120
                Using dr = cmd.ExecuteReader()
                    Do
                        If dr.Read() Then
                            Try : Return CInt(dr("UnmatchedRows")) : Catch : End Try
                        End If
                    Loop While dr.NextResult()
                End Using
            End Using
        Catch : End Try
        Return 0
    End Function

    ' ══════════════════════════════════════════════════════════
    ' ANDON UPLOAD → Daily_Andon
    '
    ' Source: LDS Andon export (andon-wk1.xlsx)
    ' Has header row — uses ColMap/CI.
    ' Only rows where ANDON Type contains "machine" are inserted.
    ' BD_Hours parsed from "Period Norm" column ("0000:MM:SS" format).
    ' ══════════════════════════════════════════════════════════
    Protected Sub btnAndon_Click(sender As Object, e As EventArgs)
        If Not fuAndon.HasFile Then ShowErr("Select an Andon file first.") : Return
        Dim fn = fuAndon.FileName
        Dim rows As Integer = 0, skipped As Integer = 0, rowErr As Integer = 0

        Using conn As New SqlConnection(ConnStr)
            Try
                conn.Open()
                Using pkg As New ExcelPackage(fuAndon.PostedFile.InputStream)
                    Dim ws = pkg.Workbook.Worksheets(1)
                    Dim m = ColMap(ws)

                    ' ── Column lookup ────────────────────────────────────
                    Dim cSh = CI(m, "Shift", "SHIFT")
                    Dim cTS = CI(m, "TSDate", "TS Date", "TSdate")
                    Dim cTypee = CI(m, "ANDON Type", "AndonType", "Andon Type", "ANDON type")
                    Dim cIssue = CI(m, "Issue", "ISSUE")
                    Dim cNode = CI(m, "Node Name", "NodeName", "NODE NAME")
                    Dim cPath = CI(m, "Node", "NodePath", "NODE")
                    Dim cState = CI(m, "Event State", "EventState", "EVENT STATE")
                    Dim cNorm = CI(m, "Period Norm", "PeriodNorm", "PERIOD NORM")
                    Dim cAct = CI(m, "Date Time Act", "DateTimeAct", "DateTime Act", "Date TimeAct", "DATE TIME ACT")
                    Dim cNormDT = CI(m, "Date Time Norm", "DateTimeNorm", "DateTime Norm", "Date TimeNorm", "DATE TIME NORM")
                    Dim cUser = CI(m, "User Name Norm", "UserNameNorm", "USER NAME NORM")
                    Dim cComAct = CI(m, "Comment Act", "CommentAct", "COMMENT ACT")
                    Dim cComNm = CI(m, "Comment Norm", "CommentNorm", "COMMENT NORM")
                    ' ─────────────────────────────────────────────────────

                    Dim sql =
                        "INSERT INTO Daily_Andon " &
                        "(TxDate,YearNum,MonthNum,WeekNum,Shift,TSDate," &
                        " AndonType,Issue,NodeName,NodePath,EventState," &
                        " BD_Hours,PeriodNorm,DateTimeAct,DateTimeNorm," &
                        " CommentAct,UserNameNorm,CommentNorm) " &
                        "VALUES(@td,@yr,@mo,@wk,@sh,@ts," &
                        " @at,@is,@nn,@np,@es," &
                        " @bd,@pn,@da,@dn," &
                        " @ca,@un,@cn)"

                    For r = 2 To ws.Dimension.End.Row
                        Try
                            Dim nn = Str(ws, r, cNode)
                            If nn = "" Then Continue For

                            ' Filter: only Machine-type Andon rows
                            Dim andonType = If(cTypee > 0, Str(ws, r, cTypee), "")
                            If Not andonType.ToLower().Contains("machine") Then
                                skipped += 1 : Continue For
                            End If

                            Dim tsObj = If(cTS > 0, DtVal(ws, r, cTS), DBNull.Value)
                            Dim txDate As Date = Date.Today
                            Dim yr As Integer = txDate.Year
                            Dim mo As Integer = txDate.Month
                            Dim wk As Integer = ISOWeek(txDate)
                            If tsObj IsNot DBNull.Value Then
                                txDate = CDate(tsObj).Date
                                yr = txDate.Year : mo = txDate.Month : wk = ISOWeek(txDate)
                            End If

                            ' BD_Hours from Period Norm ("0000:MM:SS")
                            Dim bdHours As Double = If(cNorm > 0, ParseBD(ws, r, cNorm), 0.0)

                            ' NodePath — only set if different column from NodeName
                            Dim nodePath As Object = DBNull.Value
                            If cPath > 0 AndAlso cPath <> cNode Then
                                Dim np = Str(ws, r, cPath)
                                If np <> "" Then nodePath = np
                            End If

                            ' PeriodNorm — store raw string value
                            Dim pnVal As Object = DBNull.Value
                            If cNorm > 0 Then
                                Dim rawPn = ws.Cells(r, cNorm).Value?.ToString().Trim()
                                If Not String.IsNullOrEmpty(rawPn) Then pnVal = rawPn
                            End If

                            Dim daVal = If(cAct > 0, DtVal(ws, r, cAct), DBNull.Value)
                            Dim dnVal = If(cNormDT > 0, DtVal(ws, r, cNormDT), DBNull.Value)
                            Dim sh As Integer = ShiftVal(ws, r, cSh)

                            Using cmd As New SqlCommand(sql, conn)
                                cmd.Parameters.AddWithValue("@td", txDate)
                                cmd.Parameters.AddWithValue("@yr", yr)
                                cmd.Parameters.AddWithValue("@mo", mo)
                                cmd.Parameters.AddWithValue("@wk", wk)
                                cmd.Parameters.AddWithValue("@sh", sh)
                                cmd.Parameters.AddWithValue("@ts", tsObj)
                                cmd.Parameters.AddWithValue("@at", andonType)
                                cmd.Parameters.AddWithValue("@is", If(cIssue > 0, CType(Str(ws, r, cIssue), Object), DBNull.Value))
                                cmd.Parameters.AddWithValue("@nn", nn)
                                cmd.Parameters.AddWithValue("@np", nodePath)
                                cmd.Parameters.AddWithValue("@es", If(cState > 0, CType(Str(ws, r, cState), Object), DBNull.Value))
                                cmd.Parameters.AddWithValue("@bd", bdHours)
                                cmd.Parameters.AddWithValue("@pn", pnVal)
                                cmd.Parameters.AddWithValue("@da", daVal)
                                cmd.Parameters.AddWithValue("@dn", dnVal)
                                cmd.Parameters.AddWithValue("@ca", If(cComAct > 0, CType(Str(ws, r, cComAct), Object), DBNull.Value))
                                cmd.Parameters.AddWithValue("@un", If(cUser > 0, CType(Str(ws, r, cUser), Object), DBNull.Value))
                                cmd.Parameters.AddWithValue("@cn", If(cComNm > 0, CType(Str(ws, r, cComNm), Object), DBNull.Value))
                                cmd.ExecuteNonQuery()
                                rows += 1
                            End Using
                        Catch : rowErr += 1
                        End Try
                    Next r
                End Using

                WriteLog(conn, "ANDON-Daily", fn, Date.Today.Year, ISOWeek(Date.Today), rows, "Success")
                Dim msg As String = $"Andon uploaded: {rows:N0} Machine rows → Daily_Andon.  " &
                                    $"{skipped:N0} non-machine rows skipped."
                If rowErr > 0 Then
                    ShowWarn(msg & $"  {rowErr} rows had data errors and were skipped.")
                Else
                    ShowOK(msg)
                End If
                LoadLog()
            Catch ex As Exception
                ShowErr("Andon upload failed: " & ex.Message)
            End Try
        End Using
    End Sub

    ' ══════════════════════════════════════════════════════════
    ' CALCULATE OEE → sp_Daily_CalcRange
    '
    ' Uses ExecuteNonQuery — sp_Daily_CalcRange emits multiple
    ' result sets per date; reading them would crash on column
    ' lookup ("DatesProcessed"). We don't need the count in UI.
    ' ══════════════════════════════════════════════════════════
    Protected Sub btnCalc_Click(sender As Object, e As EventArgs)
        Dim dtf As Date, dtt As Date
        If Not Date.TryParse(hfCalcFrom.Value, dtf) Then dtf = New Date(Date.Now.Year, 1, 1)
        If Not Date.TryParse(hfCalcTo.Value, dtt) Then dtt = Date.Today
        If dtf > dtt Then Dim t = dtf : dtf = dtt : dtt = t

        Using conn As New SqlConnection(ConnStr)
            Try
                conn.Open()
                Using cmd As New SqlCommand("sp_Daily_CalcRange", conn)
                    cmd.CommandType = CommandType.StoredProcedure
                    cmd.CommandTimeout = 600
                    cmd.Parameters.AddWithValue("@DateFrom", dtf)
                    cmd.Parameters.AddWithValue("@DateTo", dtt)
                    'cmd.Parameters.AddWithValue("@WeekdaysOnly", 1)
                    cmd.ExecuteNonQuery()
                End Using
                Dim calDays = CInt((dtt - dtf).TotalDays) + 1
                ShowOK($"OEE calculated ({dtf:dd MMM yyyy} → {dtt:dd MMM yyyy}, " &
                       $"~{calDays} calendar days).  " &
                       $"<a href='OEEDailyDash.aspx' style='color:inherit;font-weight:700;" &
                       $"text-decoration:underline'>View Dashboard →</a>")
            Catch ex As Exception
                ShowErr("OEE calculation failed: " & ex.Message)
            End Try
        End Using
    End Sub

    ' ══════════════════════════════════════════════════════════
    ' MIGRATE FROM WEEKLY
    ' ══════════════════════════════════════════════════════════
    Protected Sub btnMigrate_Click(sender As Object, e As EventArgs)
        Dim yrF As Integer = 0, yrT As Integer = 0
        If Not Integer.TryParse(hfMigFrom.Value, yrF) Then yrF = Date.Now.Year - 1
        If Not Integer.TryParse(hfMigTo.Value, yrT) Then yrT = Date.Now.Year

        Using conn As New SqlConnection(ConnStr)
            Try
                conn.Open()
                Using cmd As New SqlCommand("sp_Daily_MigrateFromWeekly", conn)
                    cmd.CommandType = CommandType.StoredProcedure
                    cmd.CommandTimeout = 600
                    cmd.Parameters.AddWithValue("@YearFrom", yrF)
                    cmd.Parameters.AddWithValue("@YearTo", yrT)
                    cmd.Parameters.AddWithValue("@CalcOEE", 1)
                    Using dr = cmd.ExecuteReader()
                        If dr.Read() Then
                            ShowOK($"Migration complete ({yrF}→{yrT}): " &
                                   $"SPT {dr("SPT_Rows_Inserted"):N0} · " &
                                   $"Andon {dr("Andon_Rows_Inserted"):N0} · " &
                                   $"UT {dr("UT_Rows_Inserted"):N0} rows.")
                        End If
                    End Using
                End Using
            Catch ex As Exception
                ShowErr("Migration failed: " & ex.Message)
            End Try
        End Using
    End Sub

End Class