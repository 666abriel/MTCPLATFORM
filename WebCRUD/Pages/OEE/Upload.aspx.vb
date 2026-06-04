Imports System.Data
Imports System.Data.SqlClient
Imports OfficeOpenXml
Imports System.Globalization

Partial Public Class Upload
    Inherits System.Web.UI.Page

    Private ReadOnly ConnStr As String =
        "Server=10.155.128.50; Database=DB_Drive1; User=automation; Password=Pass1234; TrustServerCertificate=True"

    ' =====================================================================
    ' PAGE LOAD
    ' =====================================================================
    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load
        If Not IsPostBack Then
            FillYearDdl()
            FillWeekDdl()
            LoadLog()
        End If
    End Sub

    Private Sub FillYearDdl()
        ddlYear.Items.Clear()
        Dim yr = DateTime.Now.Year
        For y = yr To yr - 2 Step -1
            ddlYear.Items.Add(New Web.UI.WebControls.ListItem(y.ToString(), y.ToString()))
        Next
    End Sub

    ' ISO WEEK MANUAL — WAJIB UNTUK WEBSITE PROJECT
    Private Function GetIsoWeekNumber(d As DateTime) As Integer
        Dim day = CultureInfo.InvariantCulture.Calendar.GetDayOfWeek(d)
        If day >= DayOfWeek.Monday AndAlso day <= DayOfWeek.Wednesday Then
            d = d.AddDays(3)
        End If
        Return CultureInfo.InvariantCulture.Calendar.GetWeekOfYear(
            d,
            CalendarWeekRule.FirstFourDayWeek,
            DayOfWeek.Monday)
    End Function

    Private Sub FillWeekDdl()
        ddlWeek.Items.Clear()
        Dim curWk = GetIsoWeekNumber(DateTime.Now)

        For w = 1 To 52
            ddlWeek.Items.Add(New Web.UI.WebControls.ListItem("WK " & w.ToString("D2"), w.ToString()))
        Next

        Try
            ddlWeek.SelectedValue = curWk.ToString()
        Catch
        End Try
    End Sub

    Private Sub LoadLog()
        Using conn As New SqlConnection(ConnStr)
            Try
                conn.Open()
                Dim dt As New DataTable()
                Using cmd As New SqlCommand("SELECT TOP 25 UploadDate,FileType,FileName,YearNum,WeekNum,RowsInserted,Status FROM UploadLog ORDER BY UploadDate DESC", conn)
                    dt.Load(cmd.ExecuteReader())
                End Using
                gvLog.DataSource = dt
                gvLog.DataBind()
            Catch
            End Try
        End Using
    End Sub

    ' =====================================================================
    ' SHARED HELPERS
    ' =====================================================================
    Private Function GetYr() As Integer
        Return CInt(ddlYear.SelectedValue)
    End Function

    Private Function GetWk() As Integer
        Return CInt(ddlWeek.SelectedValue)
    End Function

    Private Function SafeStr(ws As ExcelWorksheet, r As Integer, c As Integer) As String
        If ws.Cells(r, c).Value Is Nothing Then Return ""
        Return ws.Cells(r, c).Value.ToString().Trim()
    End Function

    Private Function SafeDbl(ws As ExcelWorksheet, r As Integer, c As Integer) As Double
        Dim v = ws.Cells(r, c).Value
        If v Is Nothing Then Return 0.0
        Dim d As Double
        If Double.TryParse(v.ToString(), d) Then Return d
        Return 0.0
    End Function

    Private Function SafeInt(ws As ExcelWorksheet, r As Integer, c As Integer) As Integer
        Return CInt(Math.Round(SafeDbl(ws, r, c)))
    End Function

    Private Function SafeDate(ws As ExcelWorksheet, r As Integer, c As Integer) As Object
        Dim v = ws.Cells(r, c).Value
        If v Is Nothing Then Return DBNull.Value
        If TypeOf v Is DateTime Then Return CType(v, DateTime)
        Dim dt As DateTime
        If DateTime.TryParse(v.ToString(), dt) Then Return dt
        Return DBNull.Value
    End Function

    Private Function ColMap(ws As ExcelWorksheet) As Dictionary(Of String, Integer)
        Dim m As New Dictionary(Of String, Integer)(StringComparer.OrdinalIgnoreCase)

        For c As Integer = 1 To ws.Dimension.End.Column
            Dim h As String = Nothing
            If ws.Cells(1, c).Value IsNot Nothing Then
                h = ws.Cells(1, c).Value.ToString().Trim()
            End If

            If Not String.IsNullOrEmpty(h) AndAlso Not m.ContainsKey(h) Then
                m(h) = c
            End If
        Next

        Return m
    End Function

    Private Function C(m As Dictionary(Of String, Integer), ParamArray names() As String) As Integer
        For Each n As String In names
            If m.ContainsKey(n) Then Return m(n)
        Next
        Return -1
    End Function

    Private Sub LogIt(conn As SqlConnection, fType As String, fName As String,
                      yr As Integer, wk As Integer, rows As Integer, status As String,
                      Optional err As String = "")
        Using cmd As New SqlCommand("
            INSERT INTO UploadLog(FileType,FileName,YearNum,WeekNum,RowsInserted,Status,ErrorMsg,UploadedBy)
            VALUES(@ft,@fn,@yr,@wk,@r,@s,@e,@b)", conn)

            cmd.Parameters.AddWithValue("@ft", fType)
            cmd.Parameters.AddWithValue("@fn", fName)
            cmd.Parameters.AddWithValue("@yr", yr)
            cmd.Parameters.AddWithValue("@wk", wk)
            cmd.Parameters.AddWithValue("@r", rows)
            cmd.Parameters.AddWithValue("@s", status)
            cmd.Parameters.AddWithValue("@e", If(err = "", DBNull.Value, CType(err, Object)))
            cmd.Parameters.AddWithValue("@b", If(User?.Identity?.Name, "system"))

            cmd.ExecuteNonQuery()
        End Using
    End Sub

    Private Sub ShowOK(msg As String)
        lblMsg.Text = msg
        lblMsg.CssClass = "msg-ok"
        lblMsg.Visible = True
    End Sub

    Private Sub ShowErr(msg As String)
        lblMsg.Text = msg
        lblMsg.CssClass = "msg-err"
        lblMsg.Visible = True
    End Sub

    ' =====================================================================
    ' SPT UPLOAD
    ' =====================================================================
    Protected Sub btnSPT_Click(sender As Object, e As EventArgs)
        If Not fuSPT.HasFile Then
            ShowErr("Select an SPT file first.")
            Return
        End If

        Dim yr = GetYr()
        Dim wk = GetWk()
        Dim rows = 0
        Dim fn = fuSPT.FileName

        Using conn As New SqlConnection(ConnStr)
            Try
                conn.Open()
                ExecDelete(conn, "WeeklySPT", yr, wk)

                Using pkg As New ExcelPackage(fuSPT.PostedFile.InputStream)
                    Dim ws = pkg.Workbook.Worksheets(0)
                    If ws.Dimension Is Nothing Then Throw New Exception("Empty sheet")

                    Dim m = ColMap(ws)
                    Dim cLine = C(m, "Line Name", "LineName")
                    Dim cSPT = C(m, "SPT")
                    Dim cDT = C(m, "DT")
                    Dim cUT = C(m, "UT")
                    Dim cGood = C(m, "Good Parts", "GoodParts")
                    Dim cBad = C(m, "Bad Parts", "BadParts")
                    Dim cShift = C(m, "Shift")
                    Dim cSDate = C(m, "ShiftDate")
                    Dim cYear = C(m, "Year")
                    Dim cMonth = C(m, "Month")
                    Dim cWeek = C(m, "Weeknum", "Week")
                    Dim cNode = C(m, "Node")
                    Dim cOrder = C(m, "Production Order")
                    Dim cProd = C(m, "Product ID", "ProductID")
                    Dim cOps = C(m, "Operators")

                    Dim sql As String =
                        "INSERT INTO WeeklySPT(YearNum,MonthNum,WeekNum,Shift,ShiftDate,LineName,NodePath,
                         ProductionOrderNo,ProductID,SPT_Hours,DT_Hours,UT_Hours,GoodParts,BadParts,Operators,UploadedBy)
                         VALUES(@yr,@mo,@wk,@sh,@sd,@ln,@nd,@po,@pi,@spt,@dt,@ut,@gd,@bd,@op,@by)"

                    For r As Integer = 2 To ws.Dimension.End.Row
                        Dim ln = If(cLine > 0, SafeStr(ws, r, cLine), "")
                        If ln = "" Then Continue For

                        Using cmd As New SqlCommand(sql, conn)
                            cmd.Parameters.AddWithValue("@yr", If(cYear > 0, SafeInt(ws, r, cYear), yr))
                            cmd.Parameters.AddWithValue("@mo", If(cMonth > 0, SafeInt(ws, r, cMonth), 1))
                            cmd.Parameters.AddWithValue("@wk", If(cWeek > 0, SafeInt(ws, r, cWeek), wk))
                            cmd.Parameters.AddWithValue("@sh", If(cShift > 0, SafeInt(ws, r, cShift), 1))
                            cmd.Parameters.AddWithValue("@sd", If(cSDate > 0, SafeDate(ws, r, cSDate), DBNull.Value))
                            cmd.Parameters.AddWithValue("@ln", ln)
                            cmd.Parameters.AddWithValue("@nd", If(cNode > 0, CType(SafeStr(ws, r, cNode), Object), DBNull.Value))
                            cmd.Parameters.AddWithValue("@po", If(cOrder > 0, CType(SafeStr(ws, r, cOrder), Object), DBNull.Value))
                            cmd.Parameters.AddWithValue("@pi", If(cProd > 0, CType(SafeStr(ws, r, cProd), Object), DBNull.Value))
                            cmd.Parameters.AddWithValue("@spt", If(cSPT > 0, SafeDbl(ws, r, cSPT), 0.0))
                            cmd.Parameters.AddWithValue("@dt", If(cDT > 0, SafeDbl(ws, r, cDT), 0.0))
                            cmd.Parameters.AddWithValue("@ut", If(cUT > 0, SafeDbl(ws, r, cUT), 0.0))
                            cmd.Parameters.AddWithValue("@gd", If(cGood > 0, SafeInt(ws, r, cGood), 0))
                            cmd.Parameters.AddWithValue("@bd", If(cBad > 0, SafeInt(ws, r, cBad), 0))
                            cmd.Parameters.AddWithValue("@op", If(cOps > 0, CType(SafeDbl(ws, r, cOps), Object), DBNull.Value))
                            cmd.Parameters.AddWithValue("@by", If(User?.Identity?.Name, "system"))

                            cmd.ExecuteNonQuery()
                            rows += 1
                        End Using
                    Next
                End Using

                LogIt(conn, "SPT", fn, yr, wk, rows, "Success")
                ShowOK(" SPT uploaded: " & rows & " rows.  Year " & yr & " Week " & wk)
                LoadLog()

            Catch ex As Exception
                Using c2 As New SqlConnection(ConnStr)
                    c2.Open()
                    LogIt(c2, "SPT", fn, yr, wk, 0, "Error", ex.Message)
                End Using
                ShowErr("SPT Error: " & ex.Message)
            End Try
        End Using
    End Sub

    ' =====================================================================
    ' UT UPLOAD
    ' =====================================================================
    Protected Sub btnUT_Click(sender As Object, e As EventArgs)
        If Not fuUT.HasFile Then
            ShowErr("Select a UT file first.")
            Return
        End If

        Dim yr = GetYr()
        Dim wk = GetWk()
        Dim rows = 0
        Dim fn = fuUT.FileName

        Using conn As New SqlConnection(ConnStr)
            Try
                conn.Open()
                ExecDelete(conn, "WeeklyUT", yr, wk)

                Using pkg As New ExcelPackage(fuUT.PostedFile.InputStream)
                    Dim ws = pkg.Workbook.Worksheets(0)
                    If ws.Dimension Is Nothing Then Throw New Exception("Empty sheet")

                    Dim m = ColMap(ws)
                    Dim cYear = C(m, "Year")
                    Dim cMonth = C(m, "Month")
                    Dim cWeek = C(m, "Week")
                    Dim cDMH = C(m, "DMH")
                    Dim cSerial = C(m, "Serial no.", "SerialNo")
                    Dim cStation = C(m, "Station desc.", "StationDesc")
                    Dim cProd = C(m, "Product ID", "Part no.")
                    Dim cState = C(m, "State")
                    Dim cCreated = C(m, "Created on", "CreatedOn")
                    Dim cBooked = C(m, "Booked on", "BookedOn")
                    Dim cOrder = C(m, "Order no.")
                    Dim cSeq = C(m, "Seq. no.", "Seq No")

                    Dim sql =
                        "INSERT INTO WeeklyUT(YearNum,MonthNum,WeekNum,SerialNo,StationDesc,ProductID,OrderNo,State,DMH,SeqNo,CreatedOn,BookedOn,UploadedBy)
                         VALUES(@yr,@mo,@wk,@sn,@st,@pi,@on,@sta,@dmh,@seq,@cr,@bk,@by)"

                    For r As Integer = 2 To ws.Dimension.End.Row

                        Dim st = If(cStation > 0, SafeStr(ws, r, cStation), "")
                        If st = "" Then Continue For

                        Using cmd As New SqlCommand(sql, conn)
                            cmd.Parameters.AddWithValue("@yr", If(cYear > 0, SafeInt(ws, r, cYear), yr))
                            cmd.Parameters.AddWithValue("@mo", If(cMonth > 0, SafeInt(ws, r, cMonth), 1))
                            cmd.Parameters.AddWithValue("@wk", If(cWeek > 0, SafeInt(ws, r, cWeek), wk))
                            cmd.Parameters.AddWithValue("@sn", If(cSerial > 0, CType(SafeStr(ws, r, cSerial), Object), DBNull.Value))
                            cmd.Parameters.AddWithValue("@st", st)
                            cmd.Parameters.AddWithValue("@pi", If(cProd > 0, CType(SafeStr(ws, r, cProd), Object), DBNull.Value))
                            cmd.Parameters.AddWithValue("@on", If(cOrder > 0, CType(SafeStr(ws, r, cOrder), Object), DBNull.Value))
                            cmd.Parameters.AddWithValue("@sta", If(cState > 0, SafeStr(ws, r, cState), "Pass"))
                            cmd.Parameters.AddWithValue("@dmh", If(cDMH > 0, SafeDbl(ws, r, cDMH), 0.0))
                            cmd.Parameters.AddWithValue("@seq", If(cSeq > 0, CType(SafeInt(ws, r, cSeq), Object), DBNull.Value))
                            cmd.Parameters.AddWithValue("@cr", If(cCreated > 0, SafeDate(ws, r, cCreated), DBNull.Value))
                            cmd.Parameters.AddWithValue("@bk", If(cBooked > 0, SafeDate(ws, r, cBooked), DBNull.Value))
                            cmd.Parameters.AddWithValue("@by", If(User?.Identity?.Name, "system"))

                            cmd.ExecuteNonQuery()
                            rows += 1
                        End Using
                    Next
                End Using

                LogIt(conn, "UT", fn, yr, wk, rows, "Success")
                LoadLog()

            Catch ex As Exception
                Using c2 As New SqlConnection(ConnStr)
                    c2.Open()
                    LogIt(c2, "UT", fn, yr, wk, 0, "Error", ex.Message)
                End Using
                ShowErr("UT Error: " & ex.Message)
            End Try
        End Using
    End Sub

    ' =====================================================================
    ' ANDON UPLOAD
    ' =====================================================================
    Protected Sub btnAndon_Click(sender As Object, e As EventArgs)
        If Not fuAndon.HasFile Then
            ShowErr("Select an Andon file first.")
            Return
        End If

        Dim yr = GetYr()
        Dim wk = GetWk()
        Dim rows = 0
        Dim fn = fuAndon.FileName

        Using conn As New SqlConnection(ConnStr)
            Try
                conn.Open()
                ExecDelete(conn, "WeeklyAndon", yr, wk)

                Using pkg As New ExcelPackage(fuAndon.PostedFile.InputStream)
                    Dim ws = pkg.Workbook.Worksheets(0)
                    If ws.Dimension Is Nothing Then Throw New Exception("Empty sheet")

                    Dim m = ColMap(ws)
                    Dim cYear = C(m, "Year")
                    Dim cMonth = C(m, "Month")
                    Dim cWeek = C(m, "Week")
                    Dim cShift = C(m, "Shift")
                    Dim cTSDate = C(m, "TSDate")
                    Dim cTypee = C(m, "ANDON Type", "AndonType")
                    Dim cIssue = C(m, "Issue")
                    Dim cNode = C(m, "Node Name", "NodeName")
                    Dim cPath = C(m, "Node")
                    Dim cState = C(m, "Event State")
                    Dim cBD = C(m, "BD")
                    Dim cNorm = C(m, "Period Norm")
                    Dim cBreak = C(m, "Breakdown")
                    Dim cAct = C(m, "Date Time Act")
                    Dim cNormDT = C(m, "Date Time Norm")
                    Dim cComAct = C(m, "Comment Act")
                    Dim cComNorm = C(m, "Comment Norm")

                    Dim sql =
                        "INSERT INTO WeeklyAndon(YearNum,MonthNum,WeekNum,Shift,TSDate,AndonType,Issue,NodeName,NodePath,
                         EventState,BD_Hours,PeriodNorm,IsBreakdown,DateTimeAct,DateTimeNorm,CommentAct,CommentNorm,UploadedBy)
                         VALUES(@yr,@mo,@wk,@sh,@ts,@at,@is,@nn,@np,@es,@bd,@pn,@br,@da,@dn,@ca,@cn,@by)"

                    For r As Integer = 2 To ws.Dimension.End.Row

                        Dim nn = If(cNode > 0, SafeStr(ws, r, cNode), "")
                        If nn = "" Then Continue For

                        Using cmd As New SqlCommand(sql, conn)
                            cmd.Parameters.AddWithValue("@yr", If(cYear > 0, SafeInt(ws, r, cYear), yr))
                            cmd.Parameters.AddWithValue("@mo", If(cMonth > 0, SafeInt(ws, r, cMonth), 1))
                            cmd.Parameters.AddWithValue("@wk", If(cWeek > 0, SafeInt(ws, r, cWeek), wk))
                            cmd.Parameters.AddWithValue("@sh", If(cShift > 0, CType(SafeDbl(ws, r, cShift), Object), DBNull.Value))
                            cmd.Parameters.AddWithValue("@ts", If(cTSDate > 0, SafeDate(ws, r, cTSDate), DBNull.Value))
                            cmd.Parameters.AddWithValue("@at", If(cTypee > 0, CType(SafeStr(ws, r, cTypee), Object), DBNull.Value))
                            cmd.Parameters.AddWithValue("@is", If(cIssue > 0, CType(SafeStr(ws, r, cIssue), Object), DBNull.Value))
                            cmd.Parameters.AddWithValue("@nn", nn)
                            cmd.Parameters.AddWithValue("@np", If(cPath > 0, CType(SafeStr(ws, r, cPath), Object), DBNull.Value))
                            cmd.Parameters.AddWithValue("@es", If(cState > 0, CType(SafeStr(ws, r, cState), Object), DBNull.Value))
                            cmd.Parameters.AddWithValue("@bd", If(cBD > 0, SafeDbl(ws, r, cBD), 0.0))
                            cmd.Parameters.AddWithValue("@pn", If(cNorm > 0, CType(SafeStr(ws, r, cNorm), Object), DBNull.Value))
                            cmd.Parameters.AddWithValue("@br", If(cBreak > 0, CType(SafeStr(ws, r, cBreak), Object), DBNull.Value))
                            cmd.Parameters.AddWithValue("@da", If(cAct > 0, SafeDate(ws, r, cAct), DBNull.Value))
                            cmd.Parameters.AddWithValue("@dn", If(cNormDT > 0, SafeDate(ws, r, cNormDT), DBNull.Value))
                            cmd.Parameters.AddWithValue("@ca", If(cComAct > 0, CType(SafeStr(ws, r, cComAct), Object), DBNull.Value))
                            cmd.Parameters.AddWithValue("@cn", If(cComNorm > 0, CType(SafeStr(ws, r, cComNorm), Object), DBNull.Value))
                            cmd.Parameters.AddWithValue("@by", If(User?.Identity?.Name, "system"))

                            cmd.ExecuteNonQuery()
                            rows += 1
                        End Using
                    Next
                End Using

                LogIt(conn, "ANDON", fn, yr, wk, rows, "Success")
                ShowOK("✓ Andon uploaded: " & rows & " rows • Year " & yr & " Week " & wk)
                LoadLog()

            Catch ex As Exception
                Using c2 As New SqlConnection(ConnStr)
                    c2.Open()
                    LogIt(c2, "ANDON", fn, yr, wk, 0, "Error", ex.Message)
                End Using
                ShowErr("Andon Error: " & ex.Message)
            End Try
        End Using
    End Sub

    ' =====================================================================
    ' CALC OEE
    ' =====================================================================
    Protected Sub btnCalc_Click(sender As Object, e As EventArgs)
        Dim yr = GetYr()
        Dim wk = GetWk()

        Using conn As New SqlConnection(ConnStr)
            Try
                conn.Open()
                Using cmd As New SqlCommand("sp_CalculateOEE", conn)
                    cmd.CommandType = CommandType.StoredProcedure
                    cmd.Parameters.AddWithValue("@YearNum", yr)
                    cmd.Parameters.AddWithValue("@WeekNum", wk)
                    cmd.ExecuteNonQuery()
                End Using
            Catch ex As Exception
                ShowErr("Calculation Error: " & ex.Message)
            End Try
        End Using
    End Sub

    ' =====================================================================
    ' DELETE HELPER
    ' =====================================================================
    Private Sub ExecDelete(conn As SqlConnection, tbl As String, yr As Integer, wk As Integer)
        Using cmd As New SqlCommand("DELETE FROM " & tbl & " WHERE YearNum=@y AND WeekNum=@w", conn)
            cmd.Parameters.AddWithValue("@y", yr)
            cmd.Parameters.AddWithValue("@w", wk)
            cmd.ExecuteNonQuery()
        End Using
    End Sub

End Class