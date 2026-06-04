Imports System.ComponentModel
Imports System.Data
Imports System.Data.SqlClient
Imports System.IO
Imports OfficeOpenXml   ' EPPlus NuGet package

Public Class _Upload
    Inherits System.Web.UI.Page

    Private ReadOnly connStr As String = "Server=10.155.128.50; Database=DB_Drive1; User=automation; Password=Pass1234; TrustServerCertificate=True"

    ' ─────────────────────────────────────────────────────────────
    ' PAGE LOAD
    ' ─────────────────────────────────────────────────────────────
    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load
        If Not IsPostBack Then
            PopulateDropdowns()
            LoadUploadLog()
        End If
    End Sub

    Private Function GetIsoWeekNumber(d As DateTime) As Integer
        Dim day = System.Globalization.CultureInfo.InvariantCulture.Calendar.GetDayOfWeek(d)
        If day >= DayOfWeek.Monday AndAlso day <= DayOfWeek.Wednesday Then
            d = d.AddDays(3)
        End If
        Return System.Globalization.CultureInfo.InvariantCulture.Calendar.GetWeekOfYear(
        d,
        System.Globalization.CalendarWeekRule.FirstFourDayWeek,
        DayOfWeek.Monday)
    End Function

    Private Sub PopulateDropdowns()
        ddlYear.Items.Clear()
        Dim yr = DateTime.Now.Year
        For y = yr To yr - 2 Step -1
            ddlYear.Items.Add(New Web.UI.WebControls.ListItem(y.ToString(), y.ToString()))
        Next
        ddlYear.SelectedValue = yr.ToString()

        ddlWeek.Items.Clear()
        Dim curWk = GetIsoWeekNumber(DateTime.Now)
        For w = 1 To 52
            ddlWeek.Items.Add(New Web.UI.WebControls.ListItem($"WK {w:D2}", w.ToString()))
        Next
        Try : ddlWeek.SelectedValue = curWk.ToString() : Catch : End Try
    End Sub

    Private Sub LoadUploadLog()
        Using conn As New SqlConnection(connStr)
            Try
                conn.Open()
                Dim sql = "SELECT TOP 20 UploadDate, FileType, FileName, YearNum, WeekNum, RowsInserted, Status, ErrorMsg, UploadedBy FROM UploadLog ORDER BY UploadDate DESC"
                Using cmd As New SqlCommand(sql, conn)
                    Dim dt As New DataTable()
                    dt.Load(cmd.ExecuteReader())
                    gvLog.DataSource = dt
                    gvLog.DataBind()
                End Using
            Catch
                ' ignore if table not ready
            End Try
        End Using
    End Sub

    ' ─────────────────────────────────────────────────────────────
    ' COMMON HELPERS
    ' ─────────────────────────────────────────────────────────────
    Private Function GetYear() As Integer
        Return CInt(If(ddlYear.SelectedValue <> "", ddlYear.SelectedValue, DateTime.Now.Year.ToString()))
    End Function

    Private Function GetWeek() As Integer
        Return CInt(If(ddlWeek.SelectedValue <> "", ddlWeek.SelectedValue, "1"))
    End Function

    Private Function SafeStr(ws As OfficeOpenXml.ExcelWorksheet, row As Integer, col As Integer) As String
        Dim v = ws.Cells(row, col).Value
        Return If(v IsNot Nothing, v.ToString().Trim(), "")
    End Function

    Private Function SafeDbl(ws As OfficeOpenXml.ExcelWorksheet, row As Integer, col As Integer) As Double
        Dim v = ws.Cells(row, col).Value
        If v Is Nothing Then Return 0.0
        Dim d As Double
        If Double.TryParse(v.ToString(), d) Then Return d
        Return 0.0
    End Function

    Private Function SafeInt(ws As OfficeOpenXml.ExcelWorksheet, row As Integer, col As Integer) As Integer
        Return CInt(Math.Round(SafeDbl(ws, row, col)))
    End Function

    Private Function SafeDate(ws As OfficeOpenXml.ExcelWorksheet, row As Integer, col As Integer) As Object
        Dim v = ws.Cells(row, col).Value
        If v Is Nothing Then Return DBNull.Value
        If TypeOf v Is DateTime Then Return CType(v, DateTime)
        Dim dt As DateTime
        If DateTime.TryParse(v.ToString(), dt) Then Return dt
        Return DBNull.Value
    End Function

    Private Sub LogUpload(conn As SqlConnection, fileType As String, fileName As String,
                          yr As Integer, wk As Integer, rows As Integer,
                          status As String, Optional errMsg As String = "")
        Dim sql = "INSERT INTO UploadLog (FileType,FileName,YearNum,WeekNum,RowsInserted,Status,ErrorMsg,UploadedBy) " &
                  "VALUES (@ft,@fn,@yr,@wk,@rows,@st,@err,@by)"
        Using cmd As New SqlCommand(sql, conn)
            cmd.Parameters.AddWithValue("@ft", fileType)
            cmd.Parameters.AddWithValue("@fn", fileName)
            cmd.Parameters.AddWithValue("@yr", yr)
            cmd.Parameters.AddWithValue("@wk", wk)
            cmd.Parameters.AddWithValue("@rows", rows)
            cmd.Parameters.AddWithValue("@st", status)
            cmd.Parameters.AddWithValue("@err", If(errMsg = "", CType(DBNull.Value, Object), errMsg))
            cmd.Parameters.AddWithValue("@by", If(HttpContext.Current.User?.Identity?.Name, "system"))
            cmd.ExecuteNonQuery()
        End Using
    End Sub

    ' Build column index map from header row
    Private Function BuildColMap(ws As OfficeOpenXml.ExcelWorksheet) As Dictionary(Of String, Integer)
        Dim map As New Dictionary(Of String, Integer)(StringComparer.OrdinalIgnoreCase)
        For c = 1 To ws.Dimension.End.Column
            Dim h = ws.Cells(1, c).Value?.ToString().Trim()
            If h IsNot Nothing AndAlso Not map.ContainsKey(h) Then
                map(h) = c
            End If
        Next
        Return map
    End Function

    Private Function Col(map As Dictionary(Of String, Integer), ParamArray names() As String) As Integer
        For Each n In names
            If map.ContainsKey(n) Then Return map(n)
        Next
        Return -1
    End Function

    ' ─────────────────────────────────────────────────────────────
    ' UPLOAD SPT
    ' ─────────────────────────────────────────────────────────────
    Protected Sub btnUploadSPT_Click(sender As Object, e As EventArgs)
        If Not fuSPT.HasFile Then
            ShowError("Please select an SPT file first.")
            Return
        End If
        Dim yr = GetYear() : Dim wk = GetWeek()
        Dim fileName = fuSPT.FileName
        Dim rows = 0

        Using conn As New SqlConnection(connStr)
            Try
                conn.Open()
                ' Delete existing data for this week
                Using cmd As New SqlCommand("DELETE FROM WeeklySPT WHERE YearNum=@y AND WeekNum=@w", conn)
                    cmd.Parameters.AddWithValue("@y", yr) : cmd.Parameters.AddWithValue("@w", wk)
                    cmd.ExecuteNonQuery()
                End Using

                ' Read Excel using EPPlus
                'ExcelPackage.LicenseContext = LicenseContext.NonCommercial
                Using pkg As New ExcelPackage(fuSPT.PostedFile.InputStream)
                    Dim ws = pkg.Workbook.Worksheets(1)
                    If ws.Dimension Is Nothing Then Throw New Exception("Sheet is empty")
                    Dim m = BuildColMap(ws)

                    Dim cYear = Col(m, "Year")
                    Dim cMonth = Col(m, "Month")
                    Dim cWeek = Col(m, "Weeknum", "Week")
                    Dim cShift = Col(m, "Shift")
                    Dim cSDate = Col(m, "ShiftDate")
                    Dim cLine = Col(m, "Line Name", "LineName")
                    Dim cNode = Col(m, "Node")
                    Dim cOrder = Col(m, "Production Order", "ProductionOrderNo", "Production Order No")
                    Dim cProdID = Col(m, "Product ID", "ProductID")
                    Dim cProdNm = Col(m, "Product Name", "ProductName")
                    Dim cFamily = Col(m, "Product Family Name", "ProductFamily")
                    Dim cSPT = Col(m, "SPT")
                    Dim cDT = Col(m, "DT")
                    Dim cUT = Col(m, "UT")
                    Dim cGood = Col(m, "Good Parts", "GoodParts")
                    Dim cBad = Col(m, "Bad Parts", "BadParts")
                    Dim cOps = Col(m, "Operators")
                    Dim cOEE = Col(m, "OEE")

                    Dim sql = "INSERT INTO WeeklySPT " &
                              "(YearNum,MonthNum,WeekNum,Shift,ShiftDate,LineName,NodePath,ProductionOrderNo," &
                              "ProductID,ProductName,ProductFamily,SPT_Hours,DT_Hours,UT_Hours,GoodParts,BadParts,Operators,OEE_SPT,UploadedBy) " &
                              "VALUES (@yr,@mo,@wk,@sh,@sd,@ln,@nd,@po,@pi,@pn,@pf,@spt,@dt,@ut,@gd,@bd,@op,@oe,@by)"

                    For r = 2 To ws.Dimension.End.Row
                        Dim lineName = If(cLine > 0, SafeStr(ws, r, cLine), "")
                        If lineName = "" Then Continue For

                        Using cmd As New SqlCommand(sql, conn)
                            cmd.Parameters.AddWithValue("@yr", If(cYear > 0, SafeInt(ws, r, cYear), yr))
                            cmd.Parameters.AddWithValue("@mo", If(cMonth > 0, SafeInt(ws, r, cMonth), 1))
                            cmd.Parameters.AddWithValue("@wk", If(cWeek > 0, SafeInt(ws, r, cWeek), wk))
                            cmd.Parameters.AddWithValue("@sh", If(cShift > 0, SafeInt(ws, r, cShift), 1))
                            cmd.Parameters.AddWithValue("@sd", If(cSDate > 0, SafeDate(ws, r, cSDate), DBNull.Value))
                            cmd.Parameters.AddWithValue("@ln", lineName)
                            cmd.Parameters.AddWithValue("@nd", If(cNode > 0, CType(SafeStr(ws, r, cNode), Object), DBNull.Value))
                            cmd.Parameters.AddWithValue("@po", If(cOrder > 0, CType(SafeStr(ws, r, cOrder), Object), DBNull.Value))
                            cmd.Parameters.AddWithValue("@pi", If(cProdID > 0, CType(SafeStr(ws, r, cProdID), Object), DBNull.Value))
                            cmd.Parameters.AddWithValue("@pn", If(cProdNm > 0, CType(SafeStr(ws, r, cProdNm), Object), DBNull.Value))
                            cmd.Parameters.AddWithValue("@pf", If(cFamily > 0, CType(SafeStr(ws, r, cFamily), Object), DBNull.Value))
                            cmd.Parameters.AddWithValue("@spt", If(cSPT > 0, SafeDbl(ws, r, cSPT), 0.0))
                            cmd.Parameters.AddWithValue("@dt", If(cDT > 0, SafeDbl(ws, r, cDT), 0.0))
                            cmd.Parameters.AddWithValue("@ut", If(cUT > 0, SafeDbl(ws, r, cUT), 0.0))
                            cmd.Parameters.AddWithValue("@gd", If(cGood > 0, SafeInt(ws, r, cGood), 0))
                            cmd.Parameters.AddWithValue("@bd", If(cBad > 0, SafeInt(ws, r, cBad), 0))
                            cmd.Parameters.AddWithValue("@op", If(cOps > 0, CType(SafeDbl(ws, r, cOps), Object), DBNull.Value))
                            cmd.Parameters.AddWithValue("@oe", If(cOEE > 0, CType(SafeDbl(ws, r, cOEE), Object), DBNull.Value))
                            cmd.Parameters.AddWithValue("@by", If(HttpContext.Current.User?.Identity?.Name, "system"))
                            cmd.ExecuteNonQuery()
                            rows += 1
                        End Using
                    Next
                End Using

                LogUpload(conn, "SPT", fileName, yr, wk, rows, "Success")
                ShowSuccess($"✅ SPT uploaded: {rows} rows inserted for Year {yr} Week {wk}.")
                LoadUploadLog()

            Catch ex As Exception
                Using conn2 As New SqlConnection(connStr)
                    Try
                        conn2.Open()
                        LogUpload(conn2, "SPT", fileName, yr, wk, 0, "Error", ex.Message)
                    Catch : End Try
                End Using
                ShowError("SPT Upload Error: " & ex.Message)
            End Try
        End Using
    End Sub

    ' ─────────────────────────────────────────────────────────────
    ' UPLOAD UT (iTAC)
    ' ─────────────────────────────────────────────────────────────
    Protected Sub btnUploadUT_Click(sender As Object, e As EventArgs)
        If Not fuUT.HasFile Then
            ShowError("Please select a UT file first.")
            Return
        End If
        Dim yr = GetYear() : Dim wk = GetWeek()
        Dim fileName = fuUT.FileName
        Dim rows = 0

        Using conn As New SqlConnection(connStr)
            Try
                conn.Open()
                Using cmd As New SqlCommand("DELETE FROM WeeklyUT WHERE YearNum=@y AND WeekNum=@w", conn)
                    cmd.Parameters.AddWithValue("@y", yr) : cmd.Parameters.AddWithValue("@w", wk)
                    cmd.ExecuteNonQuery()
                End Using

                'ExcelPackage.LicenseContext = LicenseContext.NonCommercial
                Using pkg As New ExcelPackage(fuUT.PostedFile.InputStream)
                    Dim ws = pkg.Workbook.Worksheets(1)
                    If ws.Dimension Is Nothing Then Throw New Exception("Sheet is empty")
                    Dim m = BuildColMap(ws)

                    Dim cYear = Col(m, "Year")
                    Dim cMonth = Col(m, "Month")
                    Dim cWeek = Col(m, "Week")
                    Dim cSec = Col(m, "Second")
                    Dim cDMH = Col(m, "DMH")
                    Dim cSerial = Col(m, "Serial no.", "Serial No", "SerialNo")
                    Dim cStation = Col(m, "Station desc.", "Station Desc", "StationDesc")
                    Dim cProd = Col(m, "Product ID", "ProductID", "Part no.", "Part No")
                    Dim cOrder = Col(m, "Order no.", "Order No", "OrderNo")
                    Dim cState = Col(m, "State")
                    Dim cSeq = Col(m, "Seq. no.", "Seq No", "SeqNo")
                    Dim cCreated = Col(m, "Created on", "Created On", "CreatedOn")
                    Dim cBooked = Col(m, "Booked on", "Booked On", "BookedOn")
                    Dim cCycle = Col(m, "Cycle time", "Cycle Time", "CycleTime")

                    Dim sql = "INSERT INTO WeeklyUT " &
                              "(YearNum,MonthNum,WeekNum,SerialNo,StationDesc,ProductID,OrderNo,State,DMH,SeqNo,CreatedOn,BookedOn,CycleTime,UploadedBy) " &
                              "VALUES (@yr,@mo,@wk,@sn,@st,@pi,@on,@sta,@dmh,@seq,@cr,@bk,@cy,@by)"

                    For r = 2 To ws.Dimension.End.Row
                        Dim stationDesc = If(cStation > 0, SafeStr(ws, r, cStation), "")
                        If stationDesc = "" Then Continue For
                        Dim stateVal = If(cState > 0, SafeStr(ws, r, cState), "Pass")
                        If stateVal = "" Then stateVal = "Pass"

                        Using cmd As New SqlCommand(sql, conn)
                            cmd.Parameters.AddWithValue("@yr", If(cYear > 0, SafeInt(ws, r, cYear), yr))
                            cmd.Parameters.AddWithValue("@mo", If(cMonth > 0, SafeInt(ws, r, cMonth), 1))
                            cmd.Parameters.AddWithValue("@wk", If(cWeek > 0, SafeInt(ws, r, cWeek), wk))
                            cmd.Parameters.AddWithValue("@sn", If(cSerial > 0, CType(SafeStr(ws, r, cSerial), Object), DBNull.Value))
                            cmd.Parameters.AddWithValue("@st", stationDesc)
                            cmd.Parameters.AddWithValue("@pi", If(cProd > 0, CType(SafeStr(ws, r, cProd), Object), DBNull.Value))
                            cmd.Parameters.AddWithValue("@on", If(cOrder > 0, CType(SafeStr(ws, r, cOrder), Object), DBNull.Value))
                            cmd.Parameters.AddWithValue("@sta", stateVal)
                            cmd.Parameters.AddWithValue("@dmh", If(cDMH > 0, SafeDbl(ws, r, cDMH), 0.0))
                            cmd.Parameters.AddWithValue("@seq", If(cSeq > 0, CType(SafeInt(ws, r, cSeq), Object), DBNull.Value))
                            cmd.Parameters.AddWithValue("@cr", If(cCreated > 0, SafeDate(ws, r, cCreated), DBNull.Value))
                            cmd.Parameters.AddWithValue("@bk", If(cBooked > 0, SafeDate(ws, r, cBooked), DBNull.Value))
                            cmd.Parameters.AddWithValue("@cy", If(cCycle > 0, CType(SafeStr(ws, r, cCycle), Object), DBNull.Value))
                            cmd.Parameters.AddWithValue("@by", If(HttpContext.Current.User?.Identity?.Name, "system"))
                            cmd.ExecuteNonQuery()
                            rows += 1
                        End Using
                    Next
                End Using

                LogUpload(conn, "UT", fileName, yr, wk, rows, "Success")
                ShowSuccess($"✅ UT uploaded: {rows} rows inserted for Year {yr} Week {wk}.")
                LoadUploadLog()

            Catch ex As Exception
                Using conn2 As New SqlConnection(connStr)
                    Try : conn2.Open() : LogUpload(conn2, "UT", fileName, yr, wk, 0, "Error", ex.Message) : Catch : End Try
                End Using
                ShowError("UT Upload Error: " & ex.Message)
            End Try
        End Using
    End Sub

    ' ─────────────────────────────────────────────────────────────
    ' UPLOAD ANDON
    ' ─────────────────────────────────────────────────────────────
    Protected Sub btnUploadAndon_Click(sender As Object, e As EventArgs)
        If Not fuAndon.HasFile Then
            ShowError("Please select an Andon file first.")
            Return
        End If
        Dim yr = GetYear() : Dim wk = GetWeek()
        Dim fileName = fuAndon.FileName
        Dim rows = 0

        Using conn As New SqlConnection(connStr)
            Try
                conn.Open()
                Using cmd As New SqlCommand("DELETE FROM WeeklyAndon WHERE YearNum=@y AND WeekNum=@w", conn)
                    cmd.Parameters.AddWithValue("@y", yr) : cmd.Parameters.AddWithValue("@w", wk)
                    cmd.ExecuteNonQuery()
                End Using

                'ExcelPackage.LicenseContext = LicenseContext.NonCommercial
                Using pkg As New ExcelPackage(fuAndon.PostedFile.InputStream)
                    Dim ws = pkg.Workbook.Worksheets(1)
                    If ws.Dimension Is Nothing Then Throw New Exception("Sheet is empty")
                    Dim m = BuildColMap(ws)

                    Dim cYear = Col(m, "Year")
                    Dim cMonth = Col(m, "Month")
                    Dim cWeek = Col(m, "Week")
                    Dim cShift = Col(m, "Shift")
                    Dim cTSDate = Col(m, "TSDate")
                    Dim cTypee = Col(m, "ANDON Type", "AndonType")
                    Dim cIssue = Col(m, "Issue")
                    Dim cNode = Col(m, "Node Name", "NodeName")
                    Dim cPath = Col(m, "Node", "NodePath")
                    Dim cState = Col(m, "Event State", "EventState")
                    Dim cBD = Col(m, "BD")
                    Dim cNorm = Col(m, "Period Norm", "PeriodNorm")
                    Dim cBreak = Col(m, "Breakdown")
                    Dim cAct = Col(m, "Date Time Act", "DateTimeAct")
                    Dim cNormDT = Col(m, "Date Time Norm", "DateTimeNorm")
                    Dim cComAct = Col(m, "Comment Act", "CommentAct")
                    Dim cComNorm = Col(m, "Comment Norm", "CommentNorm")

                    Dim sql = "INSERT INTO WeeklyAndon " &
                              "(YearNum,MonthNum,WeekNum,Shift,TSDate,AndonType,Issue,NodeName,NodePath,EventState," &
                              "BD_Hours,PeriodNorm,IsBreakdown,DateTimeAct,DateTimeNorm,CommentAct,CommentNorm,UploadedBy) " &
                              "VALUES (@yr,@mo,@wk,@sh,@ts,@at,@is,@nn,@np,@es,@bd,@pn,@br,@da,@dn,@ca,@cn,@by)"

                    For r = 2 To ws.Dimension.End.Row
                        Dim nodeName = If(cNode > 0, SafeStr(ws, r, cNode), "")
                        If nodeName = "" Then Continue For

                        Using cmd As New SqlCommand(sql, conn)
                            cmd.Parameters.AddWithValue("@yr", If(cYear > 0, SafeInt(ws, r, cYear), yr))
                            cmd.Parameters.AddWithValue("@mo", If(cMonth > 0, SafeInt(ws, r, cMonth), 1))
                            cmd.Parameters.AddWithValue("@wk", If(cWeek > 0, SafeInt(ws, r, cWeek), wk))
                            cmd.Parameters.AddWithValue("@sh", If(cShift > 0, CType(SafeInt(ws, r, cShift), Object), DBNull.Value))
                            cmd.Parameters.AddWithValue("@ts", If(cTSDate > 0, SafeDate(ws, r, cTSDate), DBNull.Value))
                            cmd.Parameters.AddWithValue("@at", If(cTypee > 0, CType(SafeStr(ws, r, cTypee), Object), DBNull.Value))
                            cmd.Parameters.AddWithValue("@is", If(cIssue > 0, CType(SafeStr(ws, r, cIssue), Object), DBNull.Value))
                            cmd.Parameters.AddWithValue("@nn", nodeName)
                            cmd.Parameters.AddWithValue("@np", If(cPath > 0, CType(SafeStr(ws, r, cPath), Object), DBNull.Value))
                            cmd.Parameters.AddWithValue("@es", If(cState > 0, CType(SafeStr(ws, r, cState), Object), DBNull.Value))
                            cmd.Parameters.AddWithValue("@bd", If(cBD > 0, SafeDbl(ws, r, cBD), 0.0))
                            cmd.Parameters.AddWithValue("@pn", If(cNorm > 0, CType(SafeStr(ws, r, cNorm), Object), DBNull.Value))
                            cmd.Parameters.AddWithValue("@br", If(cBreak > 0, CType(SafeStr(ws, r, cBreak), Object), DBNull.Value))
                            cmd.Parameters.AddWithValue("@da", If(cAct > 0, SafeDate(ws, r, cAct), DBNull.Value))
                            cmd.Parameters.AddWithValue("@dn", If(cNormDT > 0, SafeDate(ws, r, cNormDT), DBNull.Value))
                            cmd.Parameters.AddWithValue("@ca", If(cComAct > 0, CType(SafeStr(ws, r, cComAct), Object), DBNull.Value))
                            cmd.Parameters.AddWithValue("@cn", If(cComNorm > 0, CType(SafeStr(ws, r, cComNorm), Object), DBNull.Value))
                            cmd.Parameters.AddWithValue("@by", If(HttpContext.Current.User?.Identity?.Name, "system"))
                            cmd.ExecuteNonQuery()
                            rows += 1
                        End Using
                    Next
                End Using

                LogUpload(conn, "ANDON", fileName, yr, wk, rows, "Success")
                ShowSuccess($"✅ Andon uploaded: {rows} rows inserted for Year {yr} Week {wk}.")
                LoadUploadLog()

            Catch ex As Exception
                Using conn2 As New SqlConnection(connStr)
                    Try : conn2.Open() : LogUpload(conn2, "ANDON", fileName, yr, wk, 0, "Error", ex.Message) : Catch : End Try
                End Using
                ShowError("Andon Upload Error: " & ex.Message)
            End Try
        End Using
    End Sub

    ' ─────────────────────────────────────────────────────────────
    ' CALCULATE OEE
    ' ─────────────────────────────────────────────────────────────
    Protected Sub btnCalcOEE_Click(sender As Object, e As EventArgs)
        Dim yr = GetYear() : Dim wk = GetWeek()
        Using conn As New SqlConnection(connStr)
            Try
                conn.Open()
                Using cmd As New SqlCommand("sp_CalculateOEE", conn)
                    cmd.CommandType = CommandType.StoredProcedure
                    cmd.Parameters.AddWithValue("@YearNum", yr)
                    cmd.Parameters.AddWithValue("@WeekNum", wk)
                    cmd.ExecuteNonQuery()
                End Using
                ShowSuccess($"✅ OEE calculated successfully for Year {yr} Week {wk}. <a href='Default.aspx'>View Dashboard →</a>")
            Catch ex As Exception
                ShowError("Calculation Error: " & ex.Message)
            End Try
        End Using
    End Sub

    ' ─────────────────────────────────────────────────────────────
    ' MESSAGES
    ' ─────────────────────────────────────────────────────────────
    Private Sub ShowSuccess(msg As String)
        lblMsg.Text = msg
        lblMsg.CssClass = "msg-success"
        lblMsg.Visible = True
    End Sub

    Private Sub ShowError(msg As String)
        lblMsg.Text = msg
        lblMsg.CssClass = "msg-error"
        lblMsg.Visible = True
    End Sub
End Class