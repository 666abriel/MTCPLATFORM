Imports System.Data
Imports System.Data.SqlClient
Imports System.Text

Public Class _Report
    Inherits System.Web.UI.Page

    Private ReadOnly connStr As String = "Server=10.155.128.50; Database=DB_Drive1; User=automation; Password=Pass1234; TrustServerCertificate=True"

    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load
        If Not IsPostBack Then
            PopulateDropdowns()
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
        ' Year
        ddlYear.Items.Clear()
        Dim yr = DateTime.Now.Year
        For y = yr To yr - 2 Step -1
            ddlYear.Items.Add(New Web.UI.WebControls.ListItem(y.ToString(), y.ToString()))
        Next

        ' Weeks
        ddlWeekFrom.Items.Clear()
        ddlWeekTo.Items.Clear()
        Dim curWk = GetIsoWeekNumber(DateTime.Now)
        For w = 1 To 52
            ddlWeekFrom.Items.Add(New Web.UI.WebControls.ListItem($"WK {w:D2}", w.ToString()))
            ddlWeekTo.Items.Add(New Web.UI.WebControls.ListItem($"WK {w:D2}", w.ToString()))
        Next
        Dim fromWk = Math.Max(1, curWk - 7)
        Try : ddlWeekFrom.SelectedValue = fromWk.ToString() : Catch : End Try
        Try : ddlWeekTo.SelectedValue = curWk.ToString() : Catch : End Try

        ' Lines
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
            Catch : End Try
        End Using
    End Sub

    Protected Sub btnGenerate_Click(sender As Object, e As EventArgs)
        Dim yr = CInt(ddlYear.SelectedValue)
        Dim wkFrom = CInt(ddlWeekFrom.SelectedValue)
        Dim wkTo = CInt(ddlWeekTo.SelectedValue)
        Dim line = If(ddlLine.SelectedValue = "", Nothing, ddlLine.SelectedValue)

        If wkFrom > wkTo Then
            Dim tmp = wkFrom : wkFrom = wkTo : wkTo = tmp
        End If

        Using conn As New SqlConnection(connStr)
            Try
                conn.Open()
                LoadDetailTable(conn, yr, wkFrom, wkTo, line)
                BuildHeatmap(conn, yr, wkFrom, wkTo, line)
                BuildChartData(conn, yr, wkFrom, wkTo, line)
            Catch ex As Exception
                litHeatmap.Text = $"<div style='padding:20px;color:red'>Error: {Server.HtmlEncode(ex.Message)}</div>"
            End Try
        End Using
    End Sub

    Private Sub LoadDetailTable(conn As SqlConnection, yr As Integer, wkFrom As Integer, wkTo As Integer, line As String)
        Dim sql = "SELECT w.WeekNum, o.LineName, o.StationDesc, " &
                  "  ROUND(o.SPT,2) AS SPT, ROUND(o.Downtime,2) AS Downtime, ROUND(o.UPT,2) AS UPT, " &
                  "  ROUND(o.RT,2)  AS RT,  ROUND(o.UT_Good,2)  AS UT_Good,  ROUND(o.UT_Bad,2) AS UT_Bad, " &
                  "  ROUND(ISNULL(o.Availability,0)*100,1) AS Availability_Pct, " &
                  "  ROUND(ISNULL(o.Performance, 0)*100,1) AS Performance_Pct, " &
                  "  ROUND(ISNULL(o.Quality,     0)*100,1) AS Quality_Pct, " &
                  "  ROUND(ISNULL(o.OEE,         0)*100,1) AS OEE_Pct " &
                  "FROM OEE_Weekly o " &
                  "CROSS JOIN (SELECT DISTINCT WeekNum FROM OEE_Weekly WHERE YearNum=@yr AND WeekNum BETWEEN @wf AND @wt) w " &
                  "WHERE o.YearNum=@yr AND o.WeekNum=w.WeekNum " &
                  "AND (@line IS NULL OR o.LineName=@line) " &
                  "ORDER BY w.WeekNum, o.LineName, o.StationDesc"

        Using cmd As New SqlCommand(sql, conn)
            cmd.Parameters.AddWithValue("@yr", yr)
            cmd.Parameters.AddWithValue("@wf", wkFrom)
            cmd.Parameters.AddWithValue("@wt", wkTo)
            cmd.Parameters.AddWithValue("@line", If(line, CType(DBNull.Value, Object)))
            Dim dt As New DataTable()
            dt.Load(cmd.ExecuteReader())
            gvDetail.DataSource = dt
            gvDetail.DataBind()
        End Using
    End Sub

    Private Sub BuildHeatmap(conn As SqlConnection, yr As Integer, wkFrom As Integer, wkTo As Integer, line As String)
        ' Get all station+week OEE values
        Dim sql = "SELECT o.LineName, o.StationDesc, o.WeekNum, " &
                  "  ROUND(ISNULL(o.OEE,0)*100,1) AS OEE_Pct " &
                  "FROM OEE_Weekly o " &
                  "WHERE o.YearNum=@yr AND o.WeekNum BETWEEN @wf AND @wt " &
                  "AND (@line IS NULL OR o.LineName=@line) " &
                  "ORDER BY o.LineName, o.StationDesc, o.WeekNum"

        Dim dt As New DataTable()
        Using cmd As New SqlCommand(sql, conn)
            cmd.Parameters.AddWithValue("@yr", yr)
            cmd.Parameters.AddWithValue("@wf", wkFrom)
            cmd.Parameters.AddWithValue("@wt", wkTo)
            cmd.Parameters.AddWithValue("@line", If(line, CType(DBNull.Value, Object)))
            dt.Load(cmd.ExecuteReader())
        End Using

        If dt.Rows.Count = 0 Then
            litHeatmap.Text = "<div style='padding:20px;color:#718096'>No data in selected range.</div>"
            Return
        End If

        ' Build week columns
        Dim weeks As New List(Of Integer)()
        For w = wkFrom To wkTo
            weeks.Add(w)
        Next

        ' Index: (LineName+Station, WeekNum) -> OEE
        Dim data As New Dictionary(Of String, Dictionary(Of Integer, Double))()
        Dim stationOrder As New List(Of String)()

        For Each row As DataRow In dt.Rows
            Dim key = row("LineName").ToString() & " › " & row("StationDesc").ToString()
            Dim wk = CInt(row("WeekNum"))
            Dim oee = CDbl(row("OEE_Pct"))
            If Not data.ContainsKey(key) Then
                data(key) = New Dictionary(Of Integer, Double)()
                stationOrder.Add(key)
            End If
            data(key)(wk) = oee
        Next

        ' Build HTML table
        Dim sb As New StringBuilder()
        sb.Append("<table style='min-width:100%;font-size:12px;'>")
        sb.Append("<thead><tr><th style='text-align:left;padding:8px 12px;background:#F7FAFC;border-bottom:1px solid #E2E8F0'>Station</th>")
        For Each w In weeks
            sb.Append($"<th style='text-align:center;padding:8px 6px;background:#F7FAFC;border-bottom:1px solid #E2E8F0;min-width:44px'>WK{w:D2}</th>")
        Next
        sb.Append("</tr></thead><tbody>")

        Dim prevLine = ""
        For Each st In stationOrder
            Dim parts = st.Split(New String() {" › "}, StringSplitOptions.None)
            Dim thisLine = If(parts.Length > 0, parts(0), "")
            If thisLine <> prevLine Then
                sb.Append($"<tr><td colspan='{weeks.Count + 1}' style='background:#EBF4FF;color:#2B6CB0;font-weight:600;font-size:11px;padding:6px 12px;'>{Server.HtmlEncode(thisLine)}</td></tr>")
                prevLine = thisLine
            End If

            sb.Append("<tr>")
            sb.Append($"<td style='padding:8px 12px;white-space:nowrap'>{Server.HtmlEncode(If(parts.Length > 1, parts(1), st))}</td>")
            For Each w In weeks
                If data(st).ContainsKey(w) Then
                    Dim oee = data(st)(w)
                    Dim cls = If(oee >= 65, "oee-high", If(oee >= 50, "oee-mid", "oee-low"))
                    sb.Append($"<td style='text-align:center;padding:4px'><span class='heatmap-cell {cls}'>{oee:N0}</span></td>")
                Else
                    sb.Append("<td style='text-align:center;padding:4px'><span class='heatmap-cell oee-empty'>—</span></td>")
                End If
            Next
            sb.Append("</tr>")
        Next

        sb.Append("</tbody></table>")
        litHeatmap.Text = sb.ToString()
    End Sub

    Private Sub BuildChartData(conn As SqlConnection, yr As Integer, wkFrom As Integer, wkTo As Integer, line As String)
        Dim sql = "SELECT WeekNum, " &
                  "  ROUND(AVG(ISNULL(Availability,0))*100,1) AS Avail, " &
                  "  ROUND(AVG(ISNULL(Performance, 0))*100,1) AS Perf, " &
                  "  ROUND(AVG(ISNULL(Quality,     0))*100,1) AS Qual, " &
                  "  ROUND(AVG(ISNULL(OEE,         0))*100,1) AS OEE " &
                  "FROM OEE_Weekly " &
                  "WHERE YearNum=@yr AND WeekNum BETWEEN @wf AND @wt " &
                  "AND (@line IS NULL OR LineName=@line) " &
                  "GROUP BY WeekNum ORDER BY WeekNum"

        Using cmd As New SqlCommand(sql, conn)
            cmd.Parameters.AddWithValue("@yr", yr)
            cmd.Parameters.AddWithValue("@wf", wkFrom)
            cmd.Parameters.AddWithValue("@wt", wkTo)
            cmd.Parameters.AddWithValue("@line", If(line, CType(DBNull.Value, Object)))

            Dim dt As New DataTable()
            dt.Load(cmd.ExecuteReader())

            Dim labels As New List(Of String)()
            Dim oeeArr As New List(Of String)()
            Dim availArr As New List(Of String)()
            Dim perfArr As New List(Of String)()
            Dim qualArr As New List(Of String)()

            For Each row As DataRow In dt.Rows
                labels.Add($"WK{CInt(row("WeekNum")):D2}")
                oeeArr.Add(CDbl(row("OEE")).ToString("F1"))
                availArr.Add(CDbl(row("Avail")).ToString("F1"))
                perfArr.Add(CDbl(row("Perf")).ToString("F1"))
                qualArr.Add(CDbl(row("Qual")).ToString("F1"))
            Next

            hfChartLabels.Value = "[""" & String.Join(""",""", labels) & """]"
            hfChartOEE.Value = "[" & String.Join(",", oeeArr) & "]"
            hfChartAvail.Value = "[" & String.Join(",", availArr) & "]"
            hfChartPerf.Value = "[" & String.Join(",", perfArr) & "]"
            hfChartQual.Value = "[" & String.Join(",", qualArr) & "]"
        End Using
    End Sub
End Class