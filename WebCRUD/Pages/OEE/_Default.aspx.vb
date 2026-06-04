Imports System.Data
Imports System.Data.SqlClient
Imports System.Text
Imports System.Web.UI
Imports System

Public Class _Default
    Inherits System.Web.UI.Page

    Private ReadOnly connStr As String = "Server=10.155.128.50; Database=DB_Drive1; User=automation; Password=Pass1234; TrustServerCertificate=True"

    ' ─────────────────────────────────────────────────────────────
    ' PAGE LOAD
    ' ─────────────────────────────────────────────────────────────
    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load
        If Not IsPostBack Then
            PopulateYearDropdown()
            PopulateWeekDropdown()
            PopulateLineDropdown()
            LoadDashboard()
        End If
    End Sub

    ' ─────────────────────────────────────────────────────────────
    ' DROPDOWNS
    ' ─────────────────────────────────────────────────────────────
    Private Sub PopulateYearDropdown()
        ddlYear.Items.Clear()
        Dim currentYear As Integer = DateTime.Now.Year
        For y As Integer = currentYear To currentYear - 2 Step -1
            ddlYear.Items.Add(New Web.UI.WebControls.ListItem(y.ToString(), y.ToString()))
        Next
        ' Try to set year from available data
        Using conn As New SqlConnection(connStr)
            Try
                conn.Open()
                Using cmd As New SqlCommand("SELECT DISTINCT YearNum FROM OEE_Weekly ORDER BY YearNum DESC", conn)
                    Dim dr As SqlDataReader = cmd.ExecuteReader()
                    While dr.Read()
                        Dim yr = dr("YearNum").ToString()
                        If ddlYear.Items.FindByValue(yr) Is Nothing Then
                            ddlYear.Items.Add(New Web.UI.WebControls.ListItem(yr, yr))
                        End If
                    End While
                End Using
                ddlYear.SelectedValue = currentYear.ToString()
            Catch
                ' Ignore if table not ready yet
            End Try
        End Using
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


    Private Sub PopulateWeekDropdown()
        ddlWeek.Items.Clear()
        Dim currentWeek As Integer = GetIsoWeekNumber(DateTime.Now)
        For w As Integer = 1 To 52
            ddlWeek.Items.Add(New Web.UI.WebControls.ListItem($"WK {w:D2}", w.ToString()))
        Next
        ' Default to current week or latest with data
        Using conn As New SqlConnection(connStr)
            Try
                conn.Open()
                Dim yearVal = If(ddlYear.SelectedValue <> "", ddlYear.SelectedValue, DateTime.Now.Year.ToString())
                Dim sql = "SELECT TOP 1 WeekNum FROM OEE_Weekly WHERE YearNum=@y ORDER BY WeekNum DESC"
                Using cmd As New SqlCommand(sql, conn)
                    cmd.Parameters.AddWithValue("@y", yearVal)
                    Dim result = cmd.ExecuteScalar()
                    If result IsNot Nothing Then
                        ddlWeek.SelectedValue = result.ToString()
                    Else
                        ddlWeek.SelectedValue = currentWeek.ToString()
                    End If
                End Using
            Catch
                Try
                    ddlWeek.SelectedValue = currentWeek.ToString()
                Catch : End Try
            End Try
        End Using
    End Sub

    Private Sub PopulateLineDropdown()
        ddlLine.Items.Clear()
        ddlLine.Items.Add(New Web.UI.WebControls.ListItem("— All Lines —", ""))
        Using conn As New SqlConnection(connStr)
            Try
                conn.Open()
                Using cmd As New SqlCommand("SELECT DISTINCT LineName FROM MasterStation WHERE IsActive=1 ORDER BY LineName", conn)
                    Dim dr = cmd.ExecuteReader()
                    While dr.Read()
                        ddlLine.Items.Add(dr("LineName").ToString())
                    End While
                End Using
            Catch
                ' seed fallback
                Dim lines = {"ATV320C 1st Line", "ATV320C 2nd Line", "ATV320C 3rd Line",
                             "ATV320B 1ST LINE", "ATV320B 2ND LINE", "VFS15 1ST LINE",
                             "VFS15 2ND LINE", "ATS FLEXIBLE LINE", "ATS480",
                             "ATV212/312 1ST LINE", "ATV212/312 2ND LINE"}
                For Each l In lines
                    ddlLine.Items.Add(l)
                Next
            End Try
        End Using
    End Sub

    ' ─────────────────────────────────────────────────────────────
    ' LOAD DASHBOARD
    ' ─────────────────────────────────────────────────────────────
    Private Sub LoadDashboard()
        Dim yearVal = CInt(If(ddlYear.SelectedValue <> "", ddlYear.SelectedValue, DateTime.Now.Year.ToString()))
        Dim weekVal = CInt(If(ddlWeek.SelectedValue <> "", ddlWeek.SelectedValue, "1"))
        Dim lineVal = If(ddlLine.SelectedValue = "", Nothing, ddlLine.SelectedValue)

        lblWeekLabel.Text = $"Year {yearVal} — Week {weekVal:D2}"

        Using conn As New SqlConnection(connStr)
            Try
                conn.Open()
                LoadKPIs(conn, yearVal, weekVal, lineVal)
                LoadStationTable(conn, yearVal, weekVal, lineVal)
                LoadAndonTable(conn, yearVal, weekVal)
                LoadLineSummary(conn, yearVal, weekVal)
                LoadTrendChart(conn, yearVal, weekVal)
                LoadLineChart(conn, yearVal, weekVal)
            Catch ex As Exception
                ShowError("DB Error: " & ex.Message)
            End Try
        End Using
    End Sub

    ' ─────────────────────────────────────────────────────────────
    ' KPI SUMMARY
    ' ─────────────────────────────────────────────────────────────
    Private Sub LoadKPIs(conn As SqlConnection, yr As Integer, wk As Integer, line As String)
        Dim sql As New StringBuilder()
        sql.Append("SELECT ")
        sql.Append("  AVG(ISNULL(Availability,0))*100 AS AvgAvail, ")
        sql.Append("  AVG(ISNULL(Performance,0))*100  AS AvgPerf, ")
        sql.Append("  AVG(ISNULL(Quality,0))*100      AS AvgQual, ")
        sql.Append("  AVG(ISNULL(OEE,0))*100          AS AvgOEE, ")
        sql.Append("  SUM(Downtime)                   AS TotalDT ")
        sql.Append("FROM OEE_Weekly WHERE YearNum=@y AND WeekNum=@w ")
        If line IsNot Nothing Then sql.Append("AND LineName=@l")

        Using cmd As New SqlCommand(sql.ToString(), conn)
            cmd.Parameters.AddWithValue("@y", yr)
            cmd.Parameters.AddWithValue("@w", wk)
            If line IsNot Nothing Then cmd.Parameters.AddWithValue("@l", line)

            Using dr = cmd.ExecuteReader()
                If dr.Read() AndAlso Not IsDBNull(dr("AvgOEE")) Then
                    Dim oee = CDbl(dr("AvgOEE"))
                    Dim avail = CDbl(dr("AvgAvail"))
                    Dim perf = CDbl(dr("AvgPerf"))
                    Dim qual = CDbl(dr("AvgQual"))
                    Dim dt = If(IsDBNull(dr("TotalDT")), 0.0, CDbl(dr("TotalDT")))

                    lblOEE.Text = $"{oee:N1}%"
                    lblAvail.Text = $"{avail:N1}%"
                    lblPerf.Text = $"{perf:N1}%"
                    lblQual.Text = $"{qual:N1}%"
                    lblDowntime.Text = $"{dt:N1}h"

                    hfKpiOEE.Value = oee.ToString("F1")
                    hfKpiAvail.Value = avail.ToString("F1")
                    hfKpiPerf.Value = perf.ToString("F1")
                    hfKpiQual.Value = qual.ToString("F1")
                End If
            End Using
        End Using
    End Sub

    ' ─────────────────────────────────────────────────────────────
    ' STATION TABLE
    ' ─────────────────────────────────────────────────────────────
    Private Sub LoadStationTable(conn As SqlConnection, yr As Integer, wk As Integer, line As String)
        Using cmd As New SqlCommand("sp_GetOEEDashboard", conn)
            cmd.CommandType = CommandType.StoredProcedure
            cmd.Parameters.AddWithValue("@YearNum", yr)
            cmd.Parameters.AddWithValue("@WeekNum", wk)
            cmd.Parameters.AddWithValue("@LineName", If(line, CType(DBNull.Value, Object)))
            Dim dt As New DataTable()
            dt.Load(cmd.ExecuteReader())
            gvStation.DataSource = dt
            gvStation.DataBind()
        End Using
    End Sub

    ' ─────────────────────────────────────────────────────────────
    ' ANDON TABLE
    ' ─────────────────────────────────────────────────────────────
    Private Sub LoadAndonTable(conn As SqlConnection, yr As Integer, wk As Integer)
        Using cmd As New SqlCommand("sp_GetAndonSummary", conn)
            cmd.CommandType = CommandType.StoredProcedure
            cmd.Parameters.AddWithValue("@YearNum", yr)
            cmd.Parameters.AddWithValue("@WeekNum", wk)
            Dim dt As New DataTable()
            dt.Load(cmd.ExecuteReader())
            gvAndon.DataSource = dt
            gvAndon.DataBind()
        End Using
    End Sub

    ' ─────────────────────────────────────────────────────────────
    ' LINE SUMMARY
    ' ─────────────────────────────────────────────────────────────
    Private Sub LoadLineSummary(conn As SqlConnection, yr As Integer, wk As Integer)
        Using cmd As New SqlCommand("sp_GetLineSummary", conn)
            cmd.CommandType = CommandType.StoredProcedure
            cmd.Parameters.AddWithValue("@YearNum", yr)
            cmd.Parameters.AddWithValue("@WeekNum", wk)
            Dim dt As New DataTable()
            dt.Load(cmd.ExecuteReader())
            gvLineSummary.DataSource = dt
            gvLineSummary.DataBind()
        End Using
    End Sub

    ' ─────────────────────────────────────────────────────────────
    ' TREND CHART (last 12 weeks)
    ' ─────────────────────────────────────────────────────────────
    Private Sub LoadTrendChart(conn As SqlConnection, yr As Integer, wk As Integer)
        Dim fromWk = Math.Max(1, wk - 11)
        Using cmd As New SqlCommand("sp_GetOEETrend", conn)
            cmd.CommandType = CommandType.StoredProcedure
            cmd.Parameters.AddWithValue("@YearNum", yr)
            cmd.Parameters.AddWithValue("@WeekFrom", fromWk)
            cmd.Parameters.AddWithValue("@WeekTo", wk)
            cmd.Parameters.AddWithValue("@LineName", DBNull.Value)
            cmd.Parameters.AddWithValue("@StationDesc", DBNull.Value)

            Dim dt As New DataTable()
            dt.Load(cmd.ExecuteReader())

            ' Aggregate by week
            Dim byWeek As New Dictionary(Of Integer, (Double, Double, Double, Double))()
            For Each row As DataRow In dt.Rows
                Dim w = CInt(row("WeekNum"))
                Dim oee = If(IsDBNull(row("Avg_OEE")), 0.0, CDbl(row("Avg_OEE")))
                Dim avail = If(IsDBNull(row("Avg_Availability")), 0.0, CDbl(row("Avg_Availability")))
                Dim perf = If(IsDBNull(row("Avg_Performance")), 0.0, CDbl(row("Avg_Performance")))
                Dim qual = If(IsDBNull(row("Avg_Quality")), 0.0, CDbl(row("Avg_Quality")))
                If byWeek.ContainsKey(w) Then
                    Dim prev = byWeek(w)
                    byWeek(w) = ((prev.Item1 + oee) / 2, (prev.Item2 + avail) / 2,
                                 (prev.Item3 + perf) / 2, (prev.Item4 + qual) / 2)
                Else
                    byWeek(w) = (oee, avail, perf, qual)
                End If
            Next

            Dim labels As New List(Of String)()
            Dim oeeArr As New List(Of String)()
            Dim availArr As New List(Of String)()
            Dim perfArr As New List(Of String)()
            Dim qualArr As New List(Of String)()

            For w = fromWk To wk
                labels.Add($"WK{w:D2}")
                If byWeek.ContainsKey(w) Then
                    Dim v = byWeek(w)
                    oeeArr.Add(v.Item1.ToString("F1"))
                    availArr.Add(v.Item2.ToString("F1"))
                    perfArr.Add(v.Item3.ToString("F1"))
                    qualArr.Add(v.Item4.ToString("F1"))
                Else
                    oeeArr.Add("null")
                    availArr.Add("null")
                    perfArr.Add("null")
                    qualArr.Add("null")
                End If
            Next

            hfTrendLabels.Value = "[""" & String.Join(""",""", labels) & """]"
            hfTrendOEE.Value = "[" & String.Join(",", oeeArr) & "]"
            hfTrendAvail.Value = "[" & String.Join(",", availArr) & "]"
            hfTrendPerf.Value = "[" & String.Join(",", perfArr) & "]"
            hfTrendQual.Value = "[" & String.Join(",", qualArr) & "]"
        End Using
    End Sub

    ' ─────────────────────────────────────────────────────────────
    ' LINE CHART
    ' ─────────────────────────────────────────────────────────────
    Private Sub LoadLineChart(conn As SqlConnection, yr As Integer, wk As Integer)
        Using cmd As New SqlCommand("sp_GetLineSummary", conn)
            cmd.CommandType = CommandType.StoredProcedure
            cmd.Parameters.AddWithValue("@YearNum", yr)
            cmd.Parameters.AddWithValue("@WeekNum", wk)

            Dim dt As New DataTable()
            dt.Load(cmd.ExecuteReader())

            Dim labels As New List(Of String)()
            Dim oeeArr As New List(Of String)()
            For Each row As DataRow In dt.Rows
                labels.Add(row("LineName").ToString().Replace("""", ""))
                oeeArr.Add(If(IsDBNull(row("Avg_OEE")), "0", CDbl(row("Avg_OEE")).ToString("F1")))
            Next

            hfLineLabels.Value = "[""" & String.Join(""",""", labels) & """]"
            hfLineOEE.Value = "[" & String.Join(",", oeeArr) & "]"
        End Using
    End Sub

    ' ─────────────────────────────────────────────────────────────
    ' BUTTON HANDLERS
    ' ─────────────────────────────────────────────────────────────
    Protected Sub btnFilter_Click(sender As Object, e As EventArgs)
        LoadDashboard()
    End Sub

    Protected Sub btnCalc_Click(sender As Object, e As EventArgs)
        Dim yearVal = CInt(If(ddlYear.SelectedValue <> "", ddlYear.SelectedValue, DateTime.Now.Year.ToString()))
        Dim weekVal = CInt(If(ddlWeek.SelectedValue <> "", ddlWeek.SelectedValue, "1"))

        Using conn As New SqlConnection(connStr)
            Try
                conn.Open()
                Using cmd As New SqlCommand("sp_CalculateOEE", conn)
                    cmd.CommandType = CommandType.StoredProcedure
                    cmd.Parameters.AddWithValue("@YearNum", yearVal)
                    cmd.Parameters.AddWithValue("@WeekNum", weekVal)
                    cmd.ExecuteNonQuery()
                End Using
                ShowSuccess($"OEE recalculated for Year {yearVal} Week {weekVal}.")
                LoadDashboard()
            Catch ex As Exception
                ShowError("Calculation error: " & ex.Message)
            End Try
        End Using
    End Sub

    ' ─────────────────────────────────────────────────────────────
    ' HELPERS
    ' ─────────────────────────────────────────────────────────────
    Protected Function GetOEEBadgeClass(val As Object) As String
        If IsDBNull(val) OrElse val Is Nothing Then Return "badge-red"
        Dim pct = CDbl(val)
        If pct >= 65 Then Return "badge-green"
        If pct >= 50 Then Return "badge-yellow"
        Return "badge-red"
    End Function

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