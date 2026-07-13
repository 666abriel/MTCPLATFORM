Imports System.Data
Imports System.Data.SqlClient
Imports System.Web.Script.Serialization

Public Class Dashboard
    Inherits System.Web.UI.Page

    Private ReadOnly ConnStr As String = "Server=10.155.128.50; Database=DB_Drive1; User=automation; Password=Pass1234; TrustServerCertificate=True"
    Private ReadOnly JS As New JavaScriptSerializer() With {.MaxJsonLength = 10_000_000}

    ' ─────────────────────────────────────────────
    ' PAGE LOAD
    ' ─────────────────────────────────────────────
    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load


        If Request.Form(hfActivePage.UniqueID) IsNot Nothing Then
            Session("ActivePage") = Request.Form(hfActivePage.UniqueID)
        End If

        If Not IsPostBack Then
            InitDropdowns()
        End If

        LoadAllData()

        'If Session("Role") Is Nothing Then
        'navUpload.Visible = False : navMTM.Visible = False : Return
        'End If
        'Dim role As String = Session("Role").ToString().ToLower()
        'navUpload.Visible = (role = "administrator" OrElse role = "engineer")
        'navMTM.Visible = navUpload.Visible
    End Sub

    ' ─────────────────────────────────────────────
    Private Function GetIsoWeek(d As DateTime) As Integer
        Dim day = Globalization.CultureInfo.InvariantCulture.Calendar.GetDayOfWeek(d)
        If day >= DayOfWeek.Monday AndAlso day <= DayOfWeek.Wednesday Then d = d.AddDays(3)
        Return Globalization.CultureInfo.InvariantCulture.Calendar.GetWeekOfYear(
            d, Globalization.CalendarWeekRule.FirstFourDayWeek, DayOfWeek.Monday)
    End Function

    ' ─────────────────────────────────────────────
    ' INIT DROPDOWNS
    ' ─────────────────────────────────────────────
    Private Sub InitDropdowns()
        Dim curYear As Integer = DateTime.Now.Year
        Dim curWk As Integer = GetIsoWeek(DateTime.Now)

        ' Year dropdowns
        For Each ddl In {ddlYrFrom, ddlYrTo}
            ddl.Items.Clear()
            For y = curYear To curYear - 3 Step -1
                ddl.Items.Add(New Web.UI.WebControls.ListItem(y.ToString(), y.ToString()))
            Next
        Next

        ' Week dropdowns
        For Each ddl In {ddlWkFrom, ddlWkTo}
            ddl.Items.Clear()
            For w = 1 To 52
                ddl.Items.Add(New Web.UI.WebControls.ListItem($"WK{w:D2}", w.ToString()))
            Next
        Next

        ' Line dropdown — from MasterStation
        ddlLine.Items.Clear()
        ddlLine.Items.Add(New Web.UI.WebControls.ListItem("All Lines", ""))

        ' Station dropdown — all stations initially
        ddlStation.Items.Clear()
        ddlStation.Items.Add(New Web.UI.WebControls.ListItem("All Stations", ""))

        Using conn As New SqlConnection(ConnStr)
            Try
                conn.Open()

                ' Fill Line list
                Using cmd As New SqlCommand(
                    "SELECT DISTINCT LineName FROM MasterStation WHERE IsActive=1 ORDER BY LineName", conn)
                    Using dr = cmd.ExecuteReader()
                        While dr.Read()
                            ddlLine.Items.Add(New Web.UI.WebControls.ListItem(dr.GetString(0), dr.GetString(0)))
                        End While
                    End Using
                End Using

                ' Auto-select latest 2 weeks from DB
                Dim wks As New List(Of Integer)()
                Using cmd As New SqlCommand(
                    "SELECT TOP 2 WeekNum FROM OEE_Weekly WHERE YearNum=@yr GROUP BY WeekNum ORDER BY WeekNum DESC", conn)
                    cmd.Parameters.AddWithValue("@yr", curYear)
                    Using dr = cmd.ExecuteReader()
                        While dr.Read() : wks.Add(CInt(dr("WeekNum"))) : End While
                    End Using
                End Using

                If wks.Count >= 2 Then
                    Try : ddlWkFrom.SelectedValue = wks(1).ToString() : Catch : End Try
                    Try : ddlWkTo.SelectedValue = wks(0).ToString() : Catch : End Try
                ElseIf wks.Count = 1 Then
                    Try : ddlWkFrom.SelectedValue = wks(0).ToString() : Catch : End Try
                    Try : ddlWkTo.SelectedValue = wks(0).ToString() : Catch : End Try
                Else
                    Try : ddlWkFrom.SelectedValue = Math.Max(1, curWk - 1).ToString() : Catch : End Try
                    Try : ddlWkTo.SelectedValue = curWk.ToString() : Catch : End Try
                End If

                Try : ddlYrFrom.SelectedValue = curYear.ToString() : Catch : End Try
                Try : ddlYrTo.SelectedValue = curYear.ToString() : Catch : End Try

            Catch
                Try : ddlWkFrom.SelectedValue = Math.Max(1, curWk - 1).ToString() : Catch : End Try
                Try : ddlWkTo.SelectedValue = curWk.ToString() : Catch : End Try
                Try : ddlYrFrom.SelectedValue = curYear.ToString() : Catch : End Try
                Try : ddlYrTo.SelectedValue = curYear.ToString() : Catch : End Try
            End Try
        End Using
    End Sub

    Protected Sub FilterChanged(sender As Object, e As EventArgs)
        LoadAllData()
    End Sub

    ' Fired when Line changes: reload Station DDL then reload data
    Protected Sub LineChanged(sender As Object, e As EventArgs)
        ddlStation.Items.Clear()
        ddlStation.Items.Add(New Web.UI.WebControls.ListItem("All Stations", ""))
        Dim ln = ddlLine.SelectedValue
        If ln <> "" Then
            Using conn As New SqlConnection(ConnStr)
                Try
                    conn.Open()
                    Using cmd As New SqlCommand(
                        "SELECT DISTINCT StationDesc FROM MasterStation " &
                        "WHERE IsActive=1 AND LineName=@ln ORDER BY StationDesc", conn)
                        cmd.Parameters.AddWithValue("@ln", ln)
                        Using dr = cmd.ExecuteReader()
                            While dr.Read()
                                ddlStation.Items.Add(New Web.UI.WebControls.ListItem(
                                    dr.GetString(0), dr.GetString(0)))
                            End While
                        End Using
                    End Using
                Catch : End Try
            End Using
        End If
        LoadAllData()
    End Sub

    ' ─────────────────────────────────────────────
    ' RESOLVE FILTER — (yrFrom,wkFrom) → (yrTo,wkTo) + line
    ' Ensures From ≤ To regardless of user selection order
    ' ─────────────────────────────────────────────
    Private Function GetFilter() As (yrFrom As Integer, wkFrom As Integer,
                                     yrTo As Integer, wkTo As Integer,
                                     line As String, station As String)
        Dim yf = CInt(If(ddlYrFrom.SelectedValue <> "", ddlYrFrom.SelectedValue, DateTime.Now.Year.ToString()))
        Dim yt = CInt(If(ddlYrTo.SelectedValue <> "", ddlYrTo.SelectedValue, DateTime.Now.Year.ToString()))
        Dim wf = CInt(If(ddlWkFrom.SelectedValue <> "", ddlWkFrom.SelectedValue, "1"))
        Dim wt = CInt(If(ddlWkTo.SelectedValue <> "", ddlWkTo.SelectedValue, "1"))
        Dim ln = If(ddlLine.SelectedValue, "")
        Dim st = If(ddlStation.SelectedValue, "")
        ' Swap if From > To
        If yf > yt OrElse (yf = yt AndAlso wf > wt) Then
            Return (yt, wt, yf, wf, ln, st)
        End If
        Return (yf, wf, yt, wt, ln, st)
    End Function

    ' ─────────────────────────────────────────────
    ' RANGE WHERE — handles same-year and cross-year
    ' ─────────────────────────────────────────────
    Private Function RangeWhere(tbl As String, yrFrom As Integer, wkFrom As Integer,
                                yrTo As Integer, wkTo As Integer) As String
        If yrFrom = yrTo Then
            Return $"{tbl}.YearNum=@yrFrom AND {tbl}.WeekNum BETWEEN @wkFrom AND @wkTo"
        Else
            Return $"(({tbl}.YearNum=@yrFrom AND {tbl}.WeekNum>=@wkFrom)" &
                   $" OR ({tbl}.YearNum=@yrTo AND {tbl}.WeekNum<=@wkTo)" &
                   $" OR ({tbl}.YearNum>@yrFrom AND {tbl}.YearNum<@yrTo))"
        End If
    End Function

    Private Sub AddRangeParams(cmd As SqlCommand, yrFrom As Integer, wkFrom As Integer,
                               yrTo As Integer, wkTo As Integer)
        cmd.Parameters.AddWithValue("@yrFrom", yrFrom)
        cmd.Parameters.AddWithValue("@wkFrom", wkFrom)
        cmd.Parameters.AddWithValue("@yrTo", yrTo)
        cmd.Parameters.AddWithValue("@wkTo", wkTo)
    End Sub

    ' ─────────────────────────────────────────────
    ' LINE FILTER helpers — appended after existing WHERE
    ' OEE tables use LineName; Andon tables use NodeName
    ' ─────────────────────────────────────────────
    Private Function OeeLineWhere(tbl As String, line As String) As String
        Return If(String.IsNullOrEmpty(line), "", $" AND {tbl}.LineName=@line")
    End Function
    Private Function OeeStationWhere(tbl As String, station As String) As String
        Return If(String.IsNullOrEmpty(station), "", $" AND {tbl}.StationDesc=@station")
    End Function
    Private Function AndonLineWhere(tbl As String, line As String) As String
        Return If(String.IsNullOrEmpty(line), "", $" AND {tbl}.NodeName=@line")
    End Function
    Private Sub AddLineParam(cmd As SqlCommand, line As String)
        If Not String.IsNullOrEmpty(line) Then cmd.Parameters.AddWithValue("@line", line)
    End Sub
    Private Sub AddStationParam(cmd As SqlCommand, station As String)
        If Not String.IsNullOrEmpty(station) Then cmd.Parameters.AddWithValue("@station", station)
    End Sub

    ' ─────────────────────────────────────────────
    ' MAIN DATA LOADER
    ' ─────────────────────────────────────────────
    Private Sub LoadAllData()
        Dim f = GetFilter()
        Dim yf = f.yrFrom : Dim wf = f.wkFrom
        Dim yt = f.yrTo : Dim wt = f.wkTo
        Dim ln = f.line : Dim st = f.station

        Dim wkLabel As String
        If yf = yt Then
            wkLabel = $"WK{wf:D2}–WK{wt:D2} {yf}"
        Else
            wkLabel = $"WK{wf:D2} {yf} – WK{wt:D2} {yt}"
        End If
        If Not String.IsNullOrEmpty(ln) Then wkLabel &= $" · {ln}"
        If Not String.IsNullOrEmpty(st) Then wkLabel &= $" · {st}"

        Using conn As New SqlConnection(ConnStr)
            Try
                conn.Open()
                hfOEE.Value = LoadOEEStations(conn, yf, wf, yt, wt, ln, st)
                hfOEETrend.Value = LoadOEETrend(conn, yf, wf, yt, wt, ln, st)
                hfLineSumm.Value = LoadLineSummary(conn, yt, wt, ln)
                hfAndonLine.Value = LoadAndonByLine(conn, yf, wf, yt, wt, ln)
                hfAndonIssue.Value = LoadAndonByIssue(conn, yf, wf, yt, wt, ln)
                hfAndonDaily.Value = LoadAndonDaily(conn, yf, wf, yt, wt, ln)
                hfAndonShift.Value = LoadAndonShift(conn, yf, wf, yt, wt, ln)
                hfAndonILW.Value = LoadAndonILW(conn, yf, wf, yt, wt, ln)
                hfMTTR.Value = LoadMTTR(conn, yf, wf, yt, wt, ln)
                hfIncidents.Value = LoadIncidents(conn, yf, wf, yt, wt, ln)
                hfKPIs.Value = LoadKPIs(conn, yt, wt, yf, wf, yt, wt, ln)
                hfMeta.Value = JS.Serialize(New Dictionary(Of String, Object) From {
                    {"year", yt}, {"wkLabel", wkLabel},
                    {"updated", DateTime.Now.ToString("dd MMM yyyy HH:mm")}
                })
            Catch ex As Exception
                Dim empty = "[]"
                hfOEE.Value = empty : hfOEETrend.Value = empty : hfLineSumm.Value = empty
                hfAndonLine.Value = empty : hfAndonIssue.Value = empty
                hfAndonDaily.Value = empty : hfAndonShift.Value = empty
                hfAndonILW.Value = empty : hfMTTR.Value = empty
                hfIncidents.Value = empty : hfKPIs.Value = "{}"
                hfMeta.Value = JS.Serialize(New Dictionary(Of String, Object) From {
                    {"year", yt}, {"wkLabel", wkLabel},
                    {"updated", "—"}, {"error", ex.Message}
                })
            End Try
        End Using
    End Sub

    ' ─────────────────────────────────────────────
    ' OEE STATIONS — full range, optional line
    ' ─────────────────────────────────────────────
    Private Function LoadOEEStations(conn As SqlConnection,
                                     yf As Integer, wf As Integer,
                                     yt As Integer, wt As Integer,
                                     ln As String, st As String) As String
        Dim where = RangeWhere("o", yf, wf, yt, wt) & OeeLineWhere("o", ln) & OeeStationWhere("o", st)
        Dim sql = $"
            SELECT o.YearNum AS yr, o.WeekNum AS wk,
                   o.LineName AS line, o.StationDesc AS station,
                   ROUND(ISNULL(o.SPT,0),2)              AS spt,
                   ROUND(ISNULL(o.POT,0),2)              AS pot,
                   ROUND(ISNULL(o.Downtime,0),2)         AS dt,
                   ROUND(ISNULL(o.UPT,0),2)              AS upt,
                   ROUND(ISNULL(o.RT,0),2)               AS rt,
                   ROUND(ISNULL(o.UT_Good,0),2)          AS utGood,
                   ROUND(ISNULL(o.UT_Bad,0),2)           AS utBad,
                   ROUND(ISNULL(o.Availability,0)*100,1) AS avail,
                   ROUND(ISNULL(o.Performance,0)*100,1)  AS perf,
                   ROUND(ISNULL(o.Quality,0)*100,1)      AS qual,
                   ROUND(ISNULL(o.OEE,0)*100,1)          AS oee
            FROM OEE_Weekly o
            WHERE {where} AND o.SPT > 0
            ORDER BY o.YearNum, o.WeekNum, o.LineName, o.StationDesc"

        Dim rows As New List(Of Dictionary(Of String, Object))()
        Using cmd As New SqlCommand(sql, conn)
            AddRangeParams(cmd, yf, wf, yt, wt)
            AddLineParam(cmd, ln)
            AddStationParam(cmd, st)
            Using dr = cmd.ExecuteReader()
                While dr.Read()
                    rows.Add(New Dictionary(Of String, Object) From {
                        {"yr", dr("yr")}, {"wk", dr("wk")},
                        {"line", dr("line").ToString()}, {"station", dr("station").ToString()},
                        {"spt", Dbl(dr, "spt")}, {"pot", Dbl(dr, "pot")}, {"dt", Dbl(dr, "dt")},
                        {"upt", Dbl(dr, "upt")}, {"rt", Dbl(dr, "rt")},
                        {"utGood", Dbl(dr, "utGood")}, {"utBad", Dbl(dr, "utBad")},
                        {"avail", Dbl(dr, "avail")}, {"perf", Dbl(dr, "perf")},
                        {"qual", Dbl(dr, "qual")}, {"oee", Dbl(dr, "oee")}
                    })
                End While
            End Using
        End Using
        Return JS.Serialize(rows)
    End Function

    ' ─────────────────────────────────────────────
    ' OEE TREND — avg per line per week across range
    ' ─────────────────────────────────────────────
    Private Function LoadOEETrend(conn As SqlConnection,
                                  yf As Integer, wf As Integer,
                                  yt As Integer, wt As Integer,
                                  ln As String, st As String) As String
        Dim where = RangeWhere("o", yf, wf, yt, wt) & OeeLineWhere("o", ln) & OeeStationWhere("o", st)
        ' When station selected: trend per station; else: avg per line
        Dim groupBy = If(String.IsNullOrEmpty(st),
                         "o.YearNum, o.WeekNum, o.LineName",
                         "o.YearNum, o.WeekNum, o.LineName, o.StationDesc")
        Dim stationCol = If(String.IsNullOrEmpty(st), "NULL", "o.StationDesc")
        Dim sql = $"
            SELECT o.WeekNum AS wk, o.YearNum AS yr, o.LineName AS line,
                {stationCol} AS station,
                ROUND(AVG(ISNULL(o.Availability,0))*100,1) AS avail,
                ROUND(AVG(ISNULL(o.Performance,0))*100,1)  AS perf,
                ROUND(AVG(ISNULL(o.Quality,0))*100,1)      AS qual,
                ROUND(AVG(ISNULL(o.OEE,0))*100,1)          AS oee
            FROM OEE_Weekly o
            WHERE {where} AND o.SPT > 0
            GROUP BY {groupBy}
            ORDER BY o.YearNum, o.WeekNum, o.LineName"

        Return QueryJSON(conn, sql,
            Sub(cmd)
                AddRangeParams(cmd, yf, wf, yt, wt)
                AddLineParam(cmd, ln)
                AddStationParam(cmd, st)
            End Sub,
            Function(dr) New Dictionary(Of String, Object) From {
                {"wk", dr("wk")}, {"yr", dr("yr")}, {"line", dr("line").ToString()},
                {"station", If(IsDBNull(dr("station")), "", dr("station").ToString())},
                {"avail", Dbl(dr, "avail")}, {"perf", Dbl(dr, "perf")},
                {"qual", Dbl(dr, "qual")}, {"oee", Dbl(dr, "oee")}
            })
    End Function

    ' ─────────────────────────────────────────────
    ' LINE SUMMARY — latest week in range
    ' ─────────────────────────────────────────────
    Private Function LoadLineSummary(conn As SqlConnection, yr As Integer, wk As Integer,
                                     ln As String) As String
        Dim lnWhere = OeeLineWhere("o", ln)
        Dim sql = $"
            SELECT o.LineName AS line, COUNT(o.StationDesc) AS stations,
                ROUND(AVG(ISNULL(o.Availability,0))*100,1) AS avail,
                ROUND(AVG(ISNULL(o.Performance,0))*100,1)  AS perf,
                ROUND(AVG(ISNULL(o.Quality,0))*100,1)      AS qual,
                ROUND(AVG(ISNULL(o.OEE,0))*100,1)          AS oee,
                ROUND(SUM(ISNULL(o.Downtime,0)),2)         AS dt,
                ROUND(SUM(ISNULL(o.SPT,0)),2)              AS spt
            FROM OEE_Weekly o
            WHERE o.YearNum=@yr AND o.WeekNum=@wk{lnWhere}
            GROUP BY o.LineName
            ORDER BY AVG(ISNULL(o.OEE,0)) DESC"

        Return QueryJSON(conn, sql,
            Sub(cmd)
                cmd.Parameters.AddWithValue("@yr", yr)
                cmd.Parameters.AddWithValue("@wk", wk)
                AddLineParam(cmd, ln)
            End Sub,
            Function(dr) New Dictionary(Of String, Object) From {
                {"line", dr("line").ToString()}, {"stations", Int_(dr, "stations")},
                {"avail", Dbl(dr, "avail")}, {"perf", Dbl(dr, "perf")},
                {"qual", Dbl(dr, "qual")}, {"oee", Dbl(dr, "oee")},
                {"dt", Dbl(dr, "dt")}, {"spt", Dbl(dr, "spt")}
            })
    End Function

    ' ─────────────────────────────────────────────
    ' ANDON — BY LINE
    ' ─────────────────────────────────────────────
    Private Function LoadAndonByLine(conn As SqlConnection,
                                     yf As Integer, wf As Integer,
                                     yt As Integer, wt As Integer,
                                     ln As String) As String
        Dim where = RangeWhere("a", yf, wf, yt, wt) & AndonLineWhere("a", ln)
        Dim sql = $"
            SELECT a.WeekNum AS wk, a.NodeName AS line,
                   COUNT(*) AS ev, ROUND(SUM(a.BD_Hours),2) AS bd
            FROM WeeklyAndon a
            WHERE {where} AND a.BD_Hours > 0
            GROUP BY a.WeekNum, a.NodeName
            ORDER BY bd DESC"

        Return QueryJSON(conn, sql,
            Sub(cmd)
                AddRangeParams(cmd, yf, wf, yt, wt)
                AddLineParam(cmd, ln)
            End Sub,
            Function(dr) New Dictionary(Of String, Object) From {
                {"wk", dr("wk")}, {"line", dr("line").ToString()},
                {"ev", Int_(dr, "ev")}, {"bd", Dbl(dr, "bd")}
            })
    End Function

    ' ─────────────────────────────────────────────
    ' ANDON — BY ISSUE
    ' ─────────────────────────────────────────────
    Private Function LoadAndonByIssue(conn As SqlConnection,
                                      yf As Integer, wf As Integer,
                                      yt As Integer, wt As Integer,
                                      ln As String) As String
        Dim where = RangeWhere("a", yf, wf, yt, wt) & AndonLineWhere("a", ln)
        Dim sql = $"
            SELECT a.Issue AS issue, COUNT(*) AS ev, ROUND(SUM(a.BD_Hours),2) AS bd
            FROM WeeklyAndon a
            WHERE {where} AND a.Issue IS NOT NULL AND a.BD_Hours > 0
            GROUP BY a.Issue
            ORDER BY bd DESC"

        Return QueryJSON(conn, sql,
            Sub(cmd)
                AddRangeParams(cmd, yf, wf, yt, wt)
                AddLineParam(cmd, ln)
            End Sub,
            Function(dr) New Dictionary(Of String, Object) From {
                {"issue", dr("issue").ToString()},
                {"ev", Int_(dr, "ev")}, {"bd", Dbl(dr, "bd")}
            })
    End Function

    ' ─────────────────────────────────────────────
    ' ANDON — DAILY
    ' ─────────────────────────────────────────────
    Private Function LoadAndonDaily(conn As SqlConnection,
                                    yf As Integer, wf As Integer,
                                    yt As Integer, wt As Integer,
                                    ln As String) As String
        Dim where = RangeWhere("a", yf, wf, yt, wt) & AndonLineWhere("a", ln)
        Dim sql = $"
            SELECT CAST(a.TSDate AS DATE) AS d,
                   COUNT(*) AS ev, ROUND(SUM(a.BD_Hours),2) AS bd
            FROM WeeklyAndon a
            WHERE {where} AND a.TSDate IS NOT NULL AND a.BD_Hours > 0
            GROUP BY CAST(a.TSDate AS DATE)
            ORDER BY d"

        Dim rows As New List(Of Dictionary(Of String, Object))()
        Using cmd As New SqlCommand(sql, conn)
            AddRangeParams(cmd, yf, wf, yt, wt) : AddLineParam(cmd, ln)
            Using dr = cmd.ExecuteReader()
                While dr.Read()
                    rows.Add(New Dictionary(Of String, Object) From {
                        {"d", CDate(dr("d")).ToString("dd MMM")},
                        {"ev", Int_(dr, "ev")}, {"bd", Dbl(dr, "bd")}
                    })
                End While
            End Using
        End Using
        Return JS.Serialize(rows)
    End Function

    ' ─────────────────────────────────────────────
    ' ANDON — SHIFT
    ' ─────────────────────────────────────────────
    Private Function LoadAndonShift(conn As SqlConnection,
                                    yf As Integer, wf As Integer,
                                    yt As Integer, wt As Integer,
                                    ln As String) As String
        Dim where = RangeWhere("a", yf, wf, yt, wt) & AndonLineWhere("a", ln)
        Dim sql = $"
            SELECT ISNULL(CAST(a.Shift AS INT),0) AS sh,
                   COUNT(*) AS ev, ROUND(SUM(a.BD_Hours),2) AS bd
            FROM WeeklyAndon a
            WHERE {where} AND a.BD_Hours > 0
            GROUP BY CAST(a.Shift AS INT)
            ORDER BY sh"

        Return QueryJSON(conn, sql,
            Sub(cmd)
                AddRangeParams(cmd, yf, wf, yt, wt)
                AddLineParam(cmd, ln)
            End Sub,
            Function(dr) New Dictionary(Of String, Object) From {
                {"sh", Int_(dr, "sh")}, {"ev", Int_(dr, "ev")}, {"bd", Dbl(dr, "bd")}
            })
    End Function

    ' ─────────────────────────────────────────────
    ' ANDON — ISSUE × LINE × WEEK MATRIX
    ' ─────────────────────────────────────────────
    Private Function LoadAndonILW(conn As SqlConnection,
                                  yf As Integer, wf As Integer,
                                  yt As Integer, wt As Integer,
                                  ln As String) As String
        Dim where = RangeWhere("a", yf, wf, yt, wt) & AndonLineWhere("a", ln)
        Dim sql = $"
            SELECT a.WeekNum AS wk, a.NodeName AS line, a.Issue AS issue,
                   COUNT(*) AS ev, ROUND(SUM(a.BD_Hours),2) AS bd
            FROM WeeklyAndon a
            WHERE {where} AND a.Issue IS NOT NULL AND a.BD_Hours > 0
            GROUP BY a.WeekNum, a.NodeName, a.Issue
            ORDER BY bd DESC"

        Return QueryJSON(conn, sql,
            Sub(cmd)
                AddRangeParams(cmd, yf, wf, yt, wt)
                AddLineParam(cmd, ln)
            End Sub,
            Function(dr) New Dictionary(Of String, Object) From {
                {"wk", dr("wk")}, {"line", dr("line").ToString()},
                {"issue", dr("issue").ToString()},
                {"ev", Int_(dr, "ev")}, {"bd", Dbl(dr, "bd")}
            })
    End Function

    ' ─────────────────────────────────────────────
    ' MTTR
    ' ─────────────────────────────────────────────
    Private Function LoadMTTR(conn As SqlConnection,
                              yf As Integer, wf As Integer,
                              yt As Integer, wt As Integer,
                              ln As String) As String
        Dim where = RangeWhere("a", yf, wf, yt, wt) & AndonLineWhere("a", ln)
        Dim sql = $"
            SELECT
                ISNULL(NULLIF(LTRIM(RTRIM(a.UserNameNorm)),''), 'Unknown') AS tech,
                COUNT(*)                             AS ev,
                ROUND(SUM(a.BD_Hours),3)             AS totalBD,
                ROUND(SUM(a.BD_Hours)/COUNT(*),3)    AS mttr
            FROM WeeklyAndon a
            WHERE {where} AND a.BD_Hours > 0
              AND LTRIM(RTRIM(a.UserNameNorm)) <> ''
            GROUP BY LTRIM(RTRIM(a.UserNameNorm))
            ORDER BY mttr DESC"

        Return QueryJSON(conn, sql,
            Sub(cmd)
                AddRangeParams(cmd, yf, wf, yt, wt)
                AddLineParam(cmd, ln)
            End Sub,
            Function(dr) New Dictionary(Of String, Object) From {
                {"tech", dr("tech").ToString()},
                {"ev", Int_(dr, "ev")},
                {"totalBD", Dbl(dr, "totalBD")},
                {"mttr", Dbl(dr, "mttr")}
            })
    End Function

    ' ─────────────────────────────────────────────
    ' TOP INCIDENTS
    ' ─────────────────────────────────────────────
    Private Function LoadIncidents(conn As SqlConnection,
                                   yf As Integer, wf As Integer,
                                   yt As Integer, wt As Integer,
                                   ln As String) As String
        Dim where = RangeWhere("a", yf, wf, yt, wt) & AndonLineWhere("a", ln)
        Dim sql = $"
            SELECT TOP 200
                a.WeekNum AS wk,
                FORMAT(a.TSDate,'dd MMM') AS d,
                a.NodeName AS line,
                ISNULL(a.Issue,'') AS issue,
                ISNULL(CAST(a.Shift AS INT),1) AS sh,
                ROUND(a.BD_Hours,2) AS bd,
                LEFT(ISNULL(a.CommentAct,''),150) AS c
            FROM WeeklyAndon a
            WHERE {where} AND a.BD_Hours > 0
            ORDER BY a.BD_Hours DESC"

        Return QueryJSON(conn, sql,
            Sub(cmd)
                AddRangeParams(cmd, yf, wf, yt, wt)
                AddLineParam(cmd, ln)
            End Sub,
            Function(dr) New Dictionary(Of String, Object) From {
                {"wk", dr("wk")}, {"d", dr("d").ToString()},
                {"line", dr("line").ToString()}, {"issue", dr("issue").ToString()},
                {"sh", Int_(dr, "sh")}, {"bd", Dbl(dr, "bd")}, {"c", dr("c").ToString()}
            })
    End Function

    ' ─────────────────────────────────────────────
    ' KPIs — OEE from latest week, Andon from full range
    ' ─────────────────────────────────────────────
    Private Function LoadKPIs(conn As SqlConnection,
                              yrLatest As Integer, wkLatest As Integer,
                              yf As Integer, wf As Integer,
                              yt As Integer, wt As Integer,
                              ln As String) As String
        Dim kpi As New Dictionary(Of String, Object)
        Dim oLnWhere = OeeLineWhere("o", ln)
        Dim aLnWhere = AndonLineWhere("a", ln)

        ' OEE KPIs — latest week
        Using cmd As New SqlCommand($"
            SELECT COUNT(DISTINCT o.LineName) AS lineCount,
                   COUNT(*) AS stationCount,
                   ROUND(AVG(ISNULL(o.Availability,0))*100,1) AS avgAvail,
                   ROUND(AVG(ISNULL(o.Performance,0))*100,1)  AS avgPerf,
                   ROUND(AVG(ISNULL(o.Quality,0))*100,1)      AS avgQual,
                   ROUND(AVG(ISNULL(o.OEE,0))*100,1)          AS avgOEE
            FROM OEE_Weekly o
            WHERE o.YearNum=@yr AND o.WeekNum=@wk AND o.SPT>0{oLnWhere}", conn)
            cmd.Parameters.AddWithValue("@yr", yrLatest)
            cmd.Parameters.AddWithValue("@wk", wkLatest)
            AddLineParam(cmd, ln)
            Using dr = cmd.ExecuteReader()
                If dr.Read() Then
                    kpi("lineCount") = Int_(dr, "lineCount")
                    kpi("stationCount") = Int_(dr, "stationCount")
                    kpi("avgAvail") = Dbl(dr, "avgAvail")
                    kpi("avgPerf") = Dbl(dr, "avgPerf")
                    kpi("avgQual") = Dbl(dr, "avgQual")
                    kpi("avgOEE") = Dbl(dr, "avgOEE")
                End If
            End Using
        End Using

        ' Andon KPIs — full range
        Dim aWhere = RangeWhere("a", yf, wf, yt, wt) & aLnWhere
        Using cmd As New SqlCommand($"
            SELECT ROUND(SUM(a.BD_Hours),1) AS totalDT, COUNT(*) AS totalEv
            FROM WeeklyAndon a
            WHERE {aWhere} AND a.BD_Hours > 0", conn)
            AddRangeParams(cmd, yf, wf, yt, wt)
            AddLineParam(cmd, ln)
            Using dr = cmd.ExecuteReader()
                If dr.Read() Then
                    kpi("totalDT") = Dbl(dr, "totalDT")
                    kpi("totalEv") = Int_(dr, "totalEv")
                End If
            End Using
        End Using

        Return JS.Serialize(kpi)
    End Function

    ' ─────────────────────────────────────────────
    ' GENERIC QUERY → JSON
    ' ─────────────────────────────────────────────
    Private Function QueryJSON(conn As SqlConnection, sql As String,
                               paramSetter As Action(Of SqlCommand),
                               mapper As Func(Of SqlDataReader, Dictionary(Of String, Object))) As String
        Dim rows As New List(Of Dictionary(Of String, Object))()
        Using cmd As New SqlCommand(sql, conn)
            paramSetter(cmd)
            Using dr = cmd.ExecuteReader()
                While dr.Read() : rows.Add(mapper(dr)) : End While
            End Using
        End Using
        Return JS.Serialize(rows)
    End Function

    ' ─────────────────────────────────────────────
    ' TYPE-SAFE READERS
    ' ─────────────────────────────────────────────
    Private Shared Function Dbl(dr As SqlDataReader, col As String) As Double
        If IsDBNull(dr(col)) Then Return 0.0
        Dim d As Double
        If Double.TryParse(dr(col).ToString(), d) Then Return d
        Return 0.0
    End Function

    Private Shared Function Int_(dr As SqlDataReader, col As String) As Integer
        If IsDBNull(dr(col)) Then Return 0
        Dim i As Integer
        If Integer.TryParse(dr(col).ToString(), i) Then Return i
        Return 0
    End Function


End Class