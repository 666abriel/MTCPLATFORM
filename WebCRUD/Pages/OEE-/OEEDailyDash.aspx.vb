Imports System.Data
Imports System.Data.SqlClient
Imports System.Web.Script.Serialization

' ============================================================
' OEEDailyDash.aspx.vb
' OEE Daily Dashboard — Code Behind
' Supports Daily / Weekly / Monthly / Yearly period views.
'
' Source daily tables (populated via migration / upload):
'   Daily_OEE     – OEE per station per date
'   Daily_Andon   – Andon events per date  (from WeeklyAndon.TSDate)
'   Daily_SPT     – SPT data per date      (from WeeklySPT.ShiftDate)
'   Daily_UT      – Unit list per date     (from tbl_UnitList)
'
' Reference tables (read-only):
'   MasterStation, MasterMTM
' ============================================================

Public Class OEEDailyDash
    Inherits System.Web.UI.Page

    Private ReadOnly ConnStr As String =
        "Server=10.155.128.50;Database=DBRecord;" &
        "User=automation;Password=Pass1234;TrustServerCertificate=True;" &
        "Connect Timeout=30;"

    Private ReadOnly JS As New JavaScriptSerializer() With {.MaxJsonLength = 25_000_000}

    ' ── Filter container ──────────────────────────────────────
    Private Structure FilterSet
        Dim DtFrom As Date
        Dim DtTo As Date
        Dim Line As String
        Dim Station As String
        Dim Period As String   ' daily | weekly | monthly | yearly
    End Structure

    ' ══════════════════════════════════════════════════════════
    '  PAGE LOAD
    ' ══════════════════════════════════════════════════════════
    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load
        If Session("Username") Is Nothing Then
            Response.Redirect("~/Pages/Auth/login.aspx")
            Return
        End If
        ' Persist active tab across postbacks
        Dim postedPage = Request.Form(hfActivePage.UniqueID)
        If Not String.IsNullOrEmpty(postedPage) Then
            Session("DailyActivePage") = postedPage
        End If

        If Not IsPostBack Then
            InitDefaults()
            InitDropdowns()
        End If

        LoadAllData()
    End Sub

    ' ── Set default date range: 1 Jan current year → today ────
    Private Sub InitDefaults()
        Dim dtFrom As New Date(Date.Now.Year, 1, 1)
        hfDateFrom.Value = dtFrom.ToString("yyyy-MM-dd")
        hfDateTo.Value = Date.Today.ToString("yyyy-MM-dd")
        hfPeriod.Value = "weekly"
    End Sub

    ' ── Populate Line DDL from MasterStation ──────────────────
    Private Sub InitDropdowns()
        ddlLine.Items.Clear()
        ddlLine.Items.Add(New Web.UI.WebControls.ListItem("All Lines", ""))
        ddlStation.Items.Clear()
        ddlStation.Items.Add(New Web.UI.WebControls.ListItem("All Stations", ""))

        Using conn As New SqlConnection(ConnStr)
            Try
                conn.Open()
                Using cmd As New SqlCommand(
                    "SELECT DISTINCT LineName FROM MasterStation " &
                    "WHERE IsActive=1 ORDER BY LineName", conn)
                    Using dr = cmd.ExecuteReader()
                        While dr.Read()
                            ddlLine.Items.Add(New Web.UI.WebControls.ListItem(
                                dr.GetString(0), dr.GetString(0)))
                        End While
                    End Using
                End Using
            Catch : End Try
        End Using
    End Sub

    ' ── Line changed → reload Station DDL ─────────────────────
    Protected Sub LineChanged(sender As Object, e As EventArgs)
        ddlStation.Items.Clear()
        ddlStation.Items.Add(New Web.UI.WebControls.ListItem("All Stations", ""))
        Dim ln = ddlLine.SelectedValue
        If Not String.IsNullOrEmpty(ln) Then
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

    Protected Sub FilterChanged(sender As Object, e As EventArgs)
        LoadAllData()
    End Sub

    ' ══════════════════════════════════════════════════════════
    '  FILTER RESOLVER
    ' ══════════════════════════════════════════════════════════
    Private Function GetFilter() As FilterSet
        Dim f As FilterSet
        Dim dtf, dtt As Date
        If Not Date.TryParse(hfDateFrom.Value, dtf) Then dtf = New Date(Date.Now.Year, 1, 1)
        If Not Date.TryParse(hfDateTo.Value, dtt) Then dtt = Date.Today
        If dtf > dtt Then Dim t = dtf : dtf = dtt : dtt = t
        f.DtFrom = dtf
        f.DtTo = dtt
        f.Line = If(ddlLine.SelectedValue, "")
        f.Station = If(ddlStation.SelectedValue, "")
        f.Period = If(hfPeriod.Value <> "", hfPeriod.Value.ToLower(), "weekly")
        Return f
    End Function

    ' ══════════════════════════════════════════════════════════
    '  SQL FRAGMENT HELPERS
    ' ══════════════════════════════════════════════════════════

    ' Date range WHERE clause
    Private Shared Function DateWhere(tbl As String) As String
        Return $"{tbl}.TxDate BETWEEN @dtFrom AND @dtTo"
    End Function

    ' Optional extra WHERE for line/station (OEE tables)
    Private Shared Function LineW(tbl As String, ln As String) As String
        Return If(String.IsNullOrEmpty(ln), "", $" AND {tbl}.LineName=@line")
    End Function
    Private Shared Function StW(tbl As String, st As String) As String
        Return If(String.IsNullOrEmpty(st), "", $" AND {tbl}.StationDesc=@station")
    End Function
    ' For Andon tables (NodeName instead of LineName)
    Private Shared Function NodeW(tbl As String, ln As String) As String
        Return If(String.IsNullOrEmpty(ln), "", $" AND {tbl}.NodeName=@line")
    End Function

    Private Shared Sub AddDateP(cmd As SqlCommand, dtf As Date, dtt As Date)
        cmd.Parameters.AddWithValue("@dtFrom", dtf)
        cmd.Parameters.AddWithValue("@dtTo", dtt)
    End Sub
    Private Shared Sub AddLineP(cmd As SqlCommand, ln As String)
        If Not String.IsNullOrEmpty(ln) Then cmd.Parameters.AddWithValue("@line", ln)
    End Sub
    Private Shared Sub AddStP(cmd As SqlCommand, st As String)
        If Not String.IsNullOrEmpty(st) Then cmd.Parameters.AddWithValue("@station", st)
    End Sub

    ' ── Period GROUP BY / label SQL expressions ───────────────
    Private Shared Function PeriodGrp(tbl As String, p As String) As String
        Select Case p
            Case "weekly" : Return $"{tbl}.YearNum,{tbl}.WeekNum"
            Case "monthly" : Return $"{tbl}.YearNum,{tbl}.MonthNum"
            Case "yearly" : Return $"{tbl}.YearNum"
            Case Else : Return $"{tbl}.TxDate"
        End Select
    End Function

    Private Shared Function PeriodLbl(tbl As String, p As String) As String
        Select Case p
            Case "weekly" : Return $"CONCAT('WK',RIGHT('0'+CAST({tbl}.WeekNum AS VARCHAR(2)),2),' ',{tbl}.YearNum)"
            Case "monthly" : Return $"CONCAT(DATENAME(MONTH,MIN({tbl}.TxDate)),' ',{tbl}.YearNum)"
            Case "yearly" : Return $"CAST({tbl}.YearNum AS VARCHAR(4))"
            Case Else : Return $"FORMAT({tbl}.TxDate,'dd MMM yyyy')"
        End Select
    End Function

    ' ══════════════════════════════════════════════════════════
    '  MAIN LOADER
    ' ══════════════════════════════════════════════════════════
    Private Sub LoadAllData()
        Dim f = GetFilter()

        ' Build range label for display
        Dim rangeLabel As String
        Select Case f.Period
            Case "weekly" : rangeLabel = $"WK{ISOWeek(f.DtFrom):D2}–WK{ISOWeek(f.DtTo):D2} {f.DtFrom.Year}"
            Case "monthly" : rangeLabel = $"{f.DtFrom:MMM yyyy}–{f.DtTo:MMM yyyy}"
            Case "yearly" : rangeLabel = $"{f.DtFrom.Year}–{f.DtTo.Year}"
            Case Else : rangeLabel = $"{f.DtFrom:dd MMM yyyy} – {f.DtTo:dd MMM yyyy}"
        End Select
        If Not String.IsNullOrEmpty(f.Line) Then rangeLabel &= $" · {f.Line}"
        If Not String.IsNullOrEmpty(f.Station) Then rangeLabel &= $" · {f.Station}"

        Using conn As New SqlConnection(ConnStr)
            Try
                conn.Open()
                hfOEE.Value = LoadOEEStations(conn, f)
                hfTrend.Value = LoadOEETrend(conn, f)
                hfLineSumm.Value = LoadLineSummary(conn, f)
                hfAndonLine.Value = LoadAndonByLine(conn, f)
                hfAndonIssue.Value = LoadAndonByIssue(conn, f)
                hfAndonPrd.Value = LoadAndonByPeriod(conn, f)
                hfAndonShift.Value = LoadAndonShift(conn, f)
                hfAndonILW.Value = LoadAndonILW(conn, f)
                hfMTTR.Value = LoadMTTR(conn, f)
                hfIncidents.Value = LoadIncidents(conn, f)
                hfKPIs.Value = LoadKPIs(conn, f)
                hfHoursSummary.Value = LoadHoursSummary(conn, f)
                hfWorkstationState.Value = LoadWorkstationState(conn, f)
                hfMeta.Value = JS.Serialize(New Dictionary(Of String, Object) From {
                    {"rangeLabel", rangeLabel}, {"period", f.Period},
                    {"dtFrom", f.DtFrom.ToString("dd MMM yyyy")},
                    {"dtTo", f.DtTo.ToString("dd MMM yyyy")},
                    {"updated", DateTime.Now.ToString("dd MMM yyyy HH:mm")}
                })

            Catch ex As Exception
                Dim empty = "[]"
                For Each hf In {hfOEE, hfTrend, hfLineSumm, hfAndonLine, hfAndonIssue,
                                 hfAndonPrd, hfAndonShift, hfAndonILW, hfMTTR, hfIncidents}
                    hf.Value = empty
                Next
                hfKPIs.Value = "{}"
                hfHoursSummary.Value = "[]"
                hfWorkstationState.Value = "[]"
                hfMeta.Value = JS.Serialize(New Dictionary(Of String, Object) From {
                    {"rangeLabel", rangeLabel}, {"period", f.Period},
                    {"updated", "—"}, {"error", ex.Message}
                })
            End Try
        End Using
    End Sub

    ' ══════════════════════════════════════════════════════════
    '  DATA LOADERS — each returns a JSON string
    ' ══════════════════════════════════════════════════════════

    ' 1. Raw station rows for Station Detail page
    ' 1. Station rows — period-aware grouping so table reflects selected period
    Private Function LoadOEEStations(conn As SqlConnection, f As FilterSet) As String
        Dim where = DateWhere("o") & LineW("o", f.Line) & StW("o", f.Station)
        Dim grp = PeriodGrp("o", f.Period) & ",o.LineName,o.StationDesc"
        Dim lbl = PeriodLbl("o", f.Period)
        ' Always use MIN() for yr/mo/wk — avoids GROUP BY error on daily period
        ' (for daily: one row per date, MIN = the actual value; for longer periods: first value in group)
        Dim extraCols As String = "MIN(o.YearNum) AS yr, MIN(o.MonthNum) AS mo, MIN(o.WeekNum) AS wk,"

        Dim sql = $"
            SELECT
                {lbl}                          AS dateLabel,
                MIN(o.TxDate)                  AS txDate,
                {extraCols}
                o.LineName                     AS line,
                o.StationDesc                  AS station,
                ROUND(SUM(ISNULL(o.SPT,0)),3)              AS spt,
                ROUND(SUM(ISNULL(o.POT,0)),3)              AS pot,
                ROUND(SUM(ISNULL(o.Downtime,0)),3)         AS dt,
                ROUND(SUM(ISNULL(o.UPT,0)),3)              AS upt,
                ROUND(SUM(ISNULL(o.RT,0)),3)               AS rt,
                ROUND(SUM(ISNULL(o.UT_Good,0)),3)          AS utGood,
                ROUND(SUM(ISNULL(o.UT_Bad,0)),3)           AS utBad,
                
                ROUND(
                    CASE WHEN SUM(ISNULL(o.SPT,0)) > 0
                         THEN (SUM(ISNULL(o.UPT,0)) / SUM(ISNULL(o.SPT,0))) * 100
                    END,2) AS avail,

                ROUND(
                    CASE WHEN SUM(ISNULL(o.UPT,0)) > 0
                         THEN (SUM(ISNULL(o.RT,0)) / SUM(ISNULL(o.UPT,0))) * 100
                    END,2) AS perf,

                ROUND(
                    CASE WHEN SUM(ISNULL(o.RT,0)) > 0
                         THEN (SUM(ISNULL(o.UT_Good,0)) / SUM(ISNULL(o.RT,0))) * 100
                    END,2) AS qual,

                ROUND(
                    CASE WHEN SUM(ISNULL(o.SPT,0)) > 0
                         THEN (SUM(ISNULL(o.UT_Good,0)) / SUM(ISNULL(o.SPT,0))) * 100
                    END,2) AS oee

            FROM Daily_OEE o
            WHERE {where} AND o.SPT > 0
            GROUP BY {grp}
            ORDER BY MIN(o.TxDate) DESC, o.LineName, o.StationDesc"

        Return QueryJSON(conn, sql,
            Sub(cmd)
                AddDateP(cmd, f.DtFrom, f.DtTo)
                AddLineP(cmd, f.Line)
                AddStP(cmd, f.Station)
            End Sub,
            Function(dr) New Dictionary(Of String, Object) From {
                {"txDate", CDate(dr("txDate")).ToString("yyyy-MM-dd")},
                {"dateLabel", dr("dateLabel").ToString()},
                {"yr", ToInt(dr, "yr")}, {"mo", ToInt(dr, "mo")}, {"wk", ToInt(dr, "wk")},
                {"line", dr("line").ToString()}, {"station", dr("station").ToString()},
                {"spt", ToDbl(dr, "spt")}, {"pot", ToDbl(dr, "pot")}, {"dt", ToDbl(dr, "dt")},
                {"upt", ToDbl(dr, "upt")}, {"rt", ToDbl(dr, "rt")},
                {"utGood", ToDbl(dr, "utGood")}, {"utBad", ToDbl(dr, "utBad")},
                {"avail", ToDbl(dr, "avail")}, {"perf", ToDbl(dr, "perf")},
                {"qual", ToDbl(dr, "qual")}, {"oee", ToDbl(dr, "oee")}
            })
    End Function

    ' 2. Period-aggregated OEE trend per line
    Private Function LoadOEETrend(conn As SqlConnection, f As FilterSet) As String
        Dim where = DateWhere("o") & LineW("o", f.Line) & StW("o", f.Station)
        Dim grp = PeriodGrp("o", f.Period) & ",o.LineName"
        Dim lbl = PeriodLbl("o", f.Period)
        Dim sql = $"
            SELECT
                {lbl} AS lbl,
                o.LineName AS line,

                ROUND(
                    CASE WHEN SUM(ISNULL(o.SPT,0)) > 0
                         THEN (SUM(ISNULL(o.UPT,0)) / SUM(ISNULL(o.SPT,0))) * 100
                    END, 2
                ) AS avail,

                ROUND(
                    CASE WHEN SUM(ISNULL(o.UPT,0)) > 0
                         THEN (SUM(ISNULL(o.RT,0)) / SUM(ISNULL(o.UPT,0))) * 100
                    END, 2
                ) AS perf,

                ROUND(
                    CASE WHEN SUM(ISNULL(o.RT,0)) > 0
                         THEN (SUM(ISNULL(o.UT_Good,0)) / SUM(ISNULL(o.RT,0))) * 100
                    END, 2
                ) AS qual,

                ROUND(
                    CASE WHEN SUM(ISNULL(o.SPT,0)) > 0
                         THEN (SUM(ISNULL(o.UT_Good,0)) / SUM(ISNULL(o.SPT,0))) * 100
                    END, 2
                ) AS oee,

                MIN(o.TxDate) AS sortDate

            FROM Daily_OEE o
            WHERE {where}
              AND o.SPT > 0
            GROUP BY {grp}, o.LineName
            ORDER BY sortDate, o.LineName;"

        Return QueryJSON(conn, sql,
            Sub(cmd)
                AddDateP(cmd, f.DtFrom, f.DtTo)
                AddLineP(cmd, f.Line)
                AddStP(cmd, f.Station)
            End Sub,
            Function(dr) New Dictionary(Of String, Object) From {
                {"label", dr("lbl").ToString()}, {"line", dr("line").ToString()},
                {"avail", ToDbl(dr, "avail")}, {"perf", ToDbl(dr, "perf")},
                {"qual", ToDbl(dr, "qual")}, {"oee", ToDbl(dr, "oee")}
            })
    End Function

    ' 3. Line summary — average across range
    Private Function LoadLineSummary(conn As SqlConnection, f As FilterSet) As String
        Dim where = DateWhere("o") & LineW("o", f.Line)
        Dim sql = $"
            SELECT
                o.LineName AS line,
                COUNT(DISTINCT o.StationDesc) AS stations,
                MAX(o.TxDate) AS latestDate,

                ROUND(
                    CASE WHEN SUM(ISNULL(o.SPT,0)) > 0
                         THEN SUM(ISNULL(o.UPT,0)) * 100.0
                              / SUM(ISNULL(o.SPT,0))
                    END, 2
                ) AS avail,

                ROUND(
                    CASE WHEN SUM(ISNULL(o.UPT,0)) > 0
                         THEN SUM(ISNULL(o.RT,0)) * 100.0
                              / SUM(ISNULL(o.UPT,0))
                    END, 2
                ) AS perf,

                ROUND(
                    CASE WHEN SUM(ISNULL(o.RT,0)) > 0
                         THEN SUM(ISNULL(o.UT_Good,0)) * 100.0
                              / SUM(ISNULL(o.RT,0))
                    END, 2
                ) AS qual,

                ROUND(
                    CASE WHEN SUM(ISNULL(o.SPT,0)) > 0
                         THEN SUM(ISNULL(o.UT_Good,0)) * 100.0
                              / SUM(ISNULL(o.SPT,0))
                    END, 2
                ) AS oee,

                ROUND(SUM(ISNULL(o.Downtime,0)), 3) AS dt,
                ROUND(SUM(ISNULL(o.SPT,0)), 3) AS spt

            FROM Daily_OEE o
            WHERE {where}
              AND o.SPT > 0
            GROUP BY o.LineName
            ORDER BY
                CASE WHEN SUM(ISNULL(o.SPT,0)) > 0
                     THEN SUM(ISNULL(o.UT_Good,0))
                          / SUM(ISNULL(o.SPT,0))
                END DESC;"

        Return QueryJSON(conn, sql,
            Sub(cmd)
                AddDateP(cmd, f.DtFrom, f.DtTo)
                AddLineP(cmd, f.Line)
            End Sub,
            Function(dr) New Dictionary(Of String, Object) From {
                {"line", dr("line").ToString()}, {"stations", ToInt(dr, "stations")},
                {"latestDate", CDate(dr("latestDate")).ToString("dd MMM yyyy")},
                {"avail", ToDbl(dr, "avail")}, {"perf", ToDbl(dr, "perf")},
                {"qual", ToDbl(dr, "qual")}, {"oee", ToDbl(dr, "oee")},
                {"dt", ToDbl(dr, "dt")}, {"spt", ToDbl(dr, "spt")}
            })
    End Function

    ' 4. Andon BD by Line (NodeName)
    Private Function LoadAndonByLine(conn As SqlConnection, f As FilterSet) As String
        Dim where = DateWhere("a") & NodeW("a", f.Line)
        Dim sql = $"
            SELECT a.NodeName AS line,
                   COUNT(*)             AS ev,
                   ROUND(SUM(a.BD_Hours),3) AS bd
            FROM Daily_Andon a
            WHERE {where} AND a.BD_Hours>0
            GROUP BY a.NodeName ORDER BY bd DESC"

        Return QueryJSON(conn, sql,
            Sub(cmd)
                AddDateP(cmd, f.DtFrom, f.DtTo)
                AddLineP(cmd, f.Line)
            End Sub,
            Function(dr) New Dictionary(Of String, Object) From {
                {"line", dr("line").ToString()},
                {"ev", ToInt(dr, "ev")}, {"bd", ToDbl(dr, "bd")}
            })
    End Function

    ' 5. Andon Pareto by Issue
    Private Function LoadAndonByIssue(conn As SqlConnection, f As FilterSet) As String
        Dim where = DateWhere("a") & NodeW("a", f.Line)
        Dim sql = $"
            SELECT a.Issue AS issue,
                   COUNT(*) AS ev,
                   ROUND(SUM(a.BD_Hours),3) AS bd
            FROM Daily_Andon a
            WHERE {where} AND a.Issue IS NOT NULL AND a.BD_Hours>0
            GROUP BY a.Issue ORDER BY bd DESC"

        Return QueryJSON(conn, sql,
            Sub(cmd)
                AddDateP(cmd, f.DtFrom, f.DtTo)
                AddLineP(cmd, f.Line)
            End Sub,
            Function(dr) New Dictionary(Of String, Object) From {
                {"issue", dr("issue").ToString()},
                {"ev", ToInt(dr, "ev")}, {"bd", ToDbl(dr, "bd")}
            })
    End Function

    ' 6. Andon trend by period
    Private Function LoadAndonByPeriod(conn As SqlConnection, f As FilterSet) As String
        Dim where = DateWhere("a") & NodeW("a", f.Line)
        Dim grp = PeriodGrp("a", f.Period)
        Dim lbl = PeriodLbl("a", f.Period)
        Dim sql = $"
            SELECT {lbl} AS lbl,
                   COUNT(*) AS ev,
                   ROUND(SUM(a.BD_Hours),3) AS bd,
                   MIN(a.TxDate) AS sortDate
            FROM Daily_Andon a
            WHERE {where} AND a.BD_Hours>0
            GROUP BY {grp} ORDER BY sortDate"

        Return QueryJSON(conn, sql,
            Sub(cmd)
                AddDateP(cmd, f.DtFrom, f.DtTo)
                AddLineP(cmd, f.Line)
            End Sub,
            Function(dr) New Dictionary(Of String, Object) From {
                {"label", dr("lbl").ToString()},
                {"ev", ToInt(dr, "ev")}, {"bd", ToDbl(dr, "bd")}
            })
    End Function

    ' 7. Andon by Shift
    Private Function LoadAndonShift(conn As SqlConnection, f As FilterSet) As String
        Dim where = DateWhere("a") & NodeW("a", f.Line)
        Dim sql = $"
            SELECT CAST(ISNULL(a.Shift,0) AS INT) AS sh,
                   COUNT(*) AS ev,
                   ROUND(SUM(a.BD_Hours),3) AS bd
            FROM Daily_Andon a
            WHERE {where} AND a.BD_Hours>0
            GROUP BY CAST(ISNULL(a.Shift,0) AS INT)
            ORDER BY sh"

        Return QueryJSON(conn, sql,
            Sub(cmd)
                AddDateP(cmd, f.DtFrom, f.DtTo)
                AddLineP(cmd, f.Line)
            End Sub,
            Function(dr) New Dictionary(Of String, Object) From {
                {"sh", ToInt(dr, "sh")}, {"ev", ToInt(dr, "ev")}, {"bd", ToDbl(dr, "bd")}
            })
    End Function

    ' 8. Issue × Line × Period matrix
    Private Function LoadAndonILW(conn As SqlConnection, f As FilterSet) As String
        Dim where = DateWhere("a") & NodeW("a", f.Line)
        Dim grp = PeriodGrp("a", f.Period) & ",a.NodeName,a.Issue"
        Dim lbl = PeriodLbl("a", f.Period)
        Dim sql = $"
            SELECT {lbl} AS lbl, a.NodeName AS line, a.Issue AS issue,
                   COUNT(*) AS ev,
                   ROUND(SUM(a.BD_Hours),3) AS bd,
                   MIN(a.TxDate) AS sortDate
            FROM Daily_Andon a
            WHERE {where} AND a.Issue IS NOT NULL AND a.BD_Hours>0
            GROUP BY {grp}
            ORDER BY sortDate, bd DESC"

        Return QueryJSON(conn, sql,
            Sub(cmd)
                AddDateP(cmd, f.DtFrom, f.DtTo)
                AddLineP(cmd, f.Line)
            End Sub,
            Function(dr) New Dictionary(Of String, Object) From {
                {"label", dr("lbl").ToString()}, {"line", dr("line").ToString()},
                {"issue", dr("issue").ToString()},
                {"ev", ToInt(dr, "ev")}, {"bd", ToDbl(dr, "bd")}
            })
    End Function

    ' 9. MTTR per UserNameNorm (technician)
    Private Function LoadMTTR(conn As SqlConnection, f As FilterSet) As String
        Dim where = DateWhere("a") & NodeW("a", f.Line)
        Dim sql = $"
            SELECT
                ISNULL(NULLIF(LTRIM(RTRIM(a.UserNameNorm)),''),'Unknown') AS tech,
                COUNT(*)                              AS ev,
                ROUND(SUM(a.BD_Hours),3)              AS totalBD,
                ROUND(SUM(a.BD_Hours)/COUNT(*),3)     AS mttr
            FROM Daily_Andon a
            WHERE {where} AND a.BD_Hours>0
              AND LTRIM(RTRIM(ISNULL(a.UserNameNorm,''))) <> ''
            GROUP BY LTRIM(RTRIM(a.UserNameNorm))
            ORDER BY mttr DESC"

        Return QueryJSON(conn, sql,
            Sub(cmd)
                AddDateP(cmd, f.DtFrom, f.DtTo)
                AddLineP(cmd, f.Line)
            End Sub,
            Function(dr) New Dictionary(Of String, Object) From {
                {"tech", dr("tech").ToString()},
                {"ev", ToInt(dr, "ev")},
                {"totalBD", ToDbl(dr, "totalBD")}, {"mttr", ToDbl(dr, "mttr")}
            })
    End Function

    ' 10. Top Incidents — includes EventState, PeriodNorm from real schema
    Private Function LoadIncidents(conn As SqlConnection, f As FilterSet) As String
        Dim where = DateWhere("a") & NodeW("a", f.Line)
        Dim sql = $"
            SELECT TOP 300
                FORMAT(a.TxDate,'dd MMM yyyy')                          AS d,
                a.NodeName                                               AS line,
                ISNULL(a.Issue,'')                                       AS issue,
                ISNULL(CAST(a.Shift AS INT),1)                          AS sh,
                ROUND(a.BD_Hours,3)                                      AS bd,
                ISNULL(a.UserNameNorm,'')                                AS tech,
                ISNULL(a.EventState,'')                                  AS evState,
                ISNULL(a.PeriodNorm,'')                                  AS period,
                CONCAT('WK',RIGHT('0'+CAST(a.WeekNum AS VARCHAR(2)),2)) AS wkLabel,
                DATENAME(MONTH,a.TxDate)                                 AS monthLabel,
                LEFT(ISNULL(a.CommentAct,''),200)                        AS c,
                LEFT(ISNULL(a.CommentNorm,''),200)                       AS cn
            FROM Daily_Andon a
            WHERE {where} AND a.BD_Hours>0
            ORDER BY a.BD_Hours DESC"

        Return QueryJSON(conn, sql,
            Sub(cmd)
                AddDateP(cmd, f.DtFrom, f.DtTo)
                AddLineP(cmd, f.Line)
            End Sub,
            Function(dr) New Dictionary(Of String, Object) From {
                {"d", dr("d").ToString()},
                {"line", dr("line").ToString()},
                {"issue", dr("issue").ToString()},
                {"sh", ToInt(dr, "sh")},
                {"bd", ToDbl(dr, "bd")},
                {"tech", dr("tech").ToString()},
                {"evState", dr("evState").ToString()},
                {"period", dr("period").ToString()},
                {"wkLabel", dr("wkLabel").ToString()},
                {"monthLabel", dr("monthLabel").ToString()},
                {"c", dr("c").ToString()},
                {"cn", dr("cn").ToString()}
            })
    End Function

    ' 11. Summary KPIs
    Private Function LoadKPIs(conn As SqlConnection, f As FilterSet) As String
        Dim kpi As New Dictionary(Of String, Object)
        Dim oLnW = LineW("o", f.Line)
        Dim aLnW = NodeW("a", f.Line)

        ' ── OEE KPIs ──────────────────────────────────────────
        Dim sqlOEE = $"
            SELECT
                COUNT(DISTINCT o.LineName)    AS lineCount,
                COUNT(DISTINCT o.StationDesc) AS stationCount,
                COUNT(DISTINCT o.TxDate)      AS dateCnt,

                ROUND(
                    CASE WHEN SUM(ISNULL(o.SPT,0)) > 0
                         THEN SUM(ISNULL(o.UPT,0)) * 100.0
                              / SUM(ISNULL(o.SPT,0))
                    END, 2
                ) AS avgAvail,

                ROUND(
                    CASE WHEN SUM(ISNULL(o.UPT,0)) > 0
                         THEN SUM(ISNULL(o.RT,0)) * 100.0
                              / SUM(ISNULL(o.UPT,0))
                    END, 2
                ) AS avgPerf,

                ROUND(
                    CASE WHEN SUM(ISNULL(o.RT,0)) > 0
                         THEN SUM(ISNULL(o.UT_Good,0)) * 100.0
                              / SUM(ISNULL(o.RT,0))
                    END, 2
                ) AS avgQual,

                ROUND(
                    CASE WHEN SUM(ISNULL(o.SPT,0)) > 0
                         THEN SUM(ISNULL(o.UT_Good,0)) * 100.0
                              / SUM(ISNULL(o.SPT,0))
                    END, 2
                ) AS avgOEE

            FROM Daily_OEE o
            WHERE {DateWhere("o")}
              {oLnW}
              AND o.SPT > 0;"

        Using cmd As New SqlCommand(sqlOEE, conn)
            AddDateP(cmd, f.DtFrom, f.DtTo) : AddLineP(cmd, f.Line)
            Using dr = cmd.ExecuteReader()
                If dr.Read() Then
                    kpi("lineCount") = ToInt(dr, "lineCount")
                    kpi("stationCount") = ToInt(dr, "stationCount")
                    kpi("dateCnt") = ToInt(dr, "dateCnt")
                    kpi("avgAvail") = ToDbl(dr, "avgAvail")
                    kpi("avgPerf") = ToDbl(dr, "avgPerf")
                    kpi("avgQual") = ToDbl(dr, "avgQual")
                    kpi("avgOEE") = ToDbl(dr, "avgOEE")
                End If
            End Using
        End Using

        ' ── Best Line ──────────────────────────────────────────
        Dim sqlBest = $"
            SELECT TOP 1 LineName
            FROM Daily_OEE
            WHERE {DateWhere("Daily_OEE")}{LineW("Daily_OEE", f.Line)} AND SPT>0
            GROUP BY LineName ORDER BY AVG(ISNULL(OEE,0)) DESC"
        Using cmd As New SqlCommand(sqlBest, conn)
            cmd.Parameters.AddWithValue("@dtFrom", f.DtFrom)
            cmd.Parameters.AddWithValue("@dtTo", f.DtTo)
            If Not String.IsNullOrEmpty(f.Line) Then cmd.Parameters.AddWithValue("@line", f.Line)
            Dim result = cmd.ExecuteScalar()
            kpi("bestLine") = If(result IsNot Nothing AndAlso result IsNot DBNull.Value,
                                 result.ToString(), "—")
        End Using

        ' ── Andon KPIs ─────────────────────────────────────────
        Dim sqlAndon = $"
            SELECT
                ROUND(SUM(a.BD_Hours),2)                    AS totalDT,
                COUNT(*)                                     AS totalEv,
                ROUND(SUM(a.BD_Hours)/NULLIF(COUNT(*),0),3) AS avgBD
            FROM Daily_Andon a
            WHERE {DateWhere("a")}{aLnW} AND a.BD_Hours>0"
        Using cmd As New SqlCommand(sqlAndon, conn)
            AddDateP(cmd, f.DtFrom, f.DtTo) : AddLineP(cmd, f.Line)
            Using dr = cmd.ExecuteReader()
                If dr.Read() Then
                    kpi("totalDT") = ToDbl(dr, "totalDT")
                    kpi("totalEv") = ToInt(dr, "totalEv")
                    kpi("avgBD") = ToDbl(dr, "avgBD")
                End If
            End Using
        End Using

        Return JS.Serialize(kpi)
    End Function

    ' ══════════════════════════════════════════════════════════
    '  GENERIC QUERY HELPER → JSON string
    ' ══════════════════════════════════════════════════════════
    Private Function QueryJSON(
            conn As SqlConnection,
            sql As String,
            paramSetup As Action(Of SqlCommand),
            mapper As Func(Of SqlDataReader, Dictionary(Of String, Object))
    ) As String
        Dim rows As New List(Of Dictionary(Of String, Object))()
        Using cmd As New SqlCommand(sql, conn)
            paramSetup(cmd)
            Using dr = cmd.ExecuteReader()
                While dr.Read() : rows.Add(mapper(dr)) : End While
            End Using
        End Using
        Return JS.Serialize(rows)
    End Function

    ' ══════════════════════════════════════════════════════════
    '  TYPE HELPERS
    ' ══════════════════════════════════════════════════════════
    Private Shared Function ToDbl(dr As SqlDataReader, col As String) As Double
        If IsDBNull(dr(col)) Then Return 0.0
        Dim v As Double
        Return If(Double.TryParse(dr(col).ToString(), v), v, 0.0)
    End Function
    Private Shared Function ToInt(dr As SqlDataReader, col As String) As Integer
        If IsDBNull(dr(col)) Then Return 0
        Dim v As Integer
        Return If(Integer.TryParse(dr(col).ToString(), v), v, 0)
    End Function

    ' ISO-8601 week number helper
    Private Shared Function ISOWeek(d As Date) As Integer
        Dim ci = System.Globalization.CultureInfo.InvariantCulture
        Dim d2 = d
        If d2.DayOfWeek >= DayOfWeek.Monday AndAlso d2.DayOfWeek <= DayOfWeek.Wednesday Then
            d2 = d2.AddDays(3)
        End If
        Return ci.Calendar.GetWeekOfYear(d2,
            System.Globalization.CalendarWeekRule.FirstFourDayWeek,
            DayOfWeek.Monday)
    End Function

    ' ══════════════════════════════════════════════════════════
    '  12. Hours Summary — per-station per-day breakdown
    '      Used by pg-hours stacked bar + gauges.
    '      Groups by TxDate + LineName + StationDesc so the
    '      client can further aggregate by date or by station.
    ' ══════════════════════════════════════════════════════════
    Private Function LoadHoursSummary(conn As SqlConnection, f As FilterSet) As String
        Dim where = DateWhere("o") & LineW("o", f.Line) & StW("o", f.Station)
        Dim sql = $"
            SELECT
                o.TxDate,
                FORMAT(o.TxDate,'dd MMM yyyy') AS dateLabel,
                FORMAT(o.TxDate,'dd MMM')      AS shortLabel,
                o.LineName                     AS line,
                o.StationDesc                  AS station,

                ROUND(SUM(ISNULL(o.SPT,0)),      4) AS spt,
                ROUND(SUM(ISNULL(o.UPT,0)),      4) AS upt,
                ROUND(SUM(ISNULL(o.Downtime,0)), 4) AS dt,
                ROUND(SUM(ISNULL(o.RT,0)),       4) AS rt,
                ROUND(SUM(ISNULL(o.UT_Good,0)),  4) AS utGood,
                ROUND(SUM(ISNULL(o.UT_Bad,0)),   4) AS utBad,

                ROUND(
                    CASE WHEN SUM(ISNULL(o.SPT,0)) > 0
                         THEN SUM(ISNULL(o.UPT,0)) * 100.0
                              / SUM(ISNULL(o.SPT,0))
                    END, 2
                ) AS avail,

                ROUND(
                    CASE WHEN SUM(ISNULL(o.UPT,0)) > 0
                         THEN SUM(ISNULL(o.RT,0)) * 100.0
                              / SUM(ISNULL(o.UPT,0))
                    END, 2
                ) AS perf,

                ROUND(
                    CASE WHEN SUM(ISNULL(o.RT,0)) > 0
                         THEN SUM(ISNULL(o.UT_Good,0)) * 100.0
                              / SUM(ISNULL(o.RT,0))
                    END, 2
                ) AS qual,

                ROUND(
                    CASE WHEN SUM(ISNULL(o.SPT,0)) > 0
                         THEN SUM(ISNULL(o.UT_Good,0)) * 100.0
                              / SUM(ISNULL(o.SPT,0))
                    END, 2
                ) AS oee

            FROM Daily_OEE o
            WHERE {where}
              AND o.SPT > 0
            GROUP BY
                o.TxDate,
                o.LineName,
                o.StationDesc
            ORDER BY
                o.TxDate,
                o.LineName,
                o.StationDesc"

        Return QueryJSON(conn, sql,
            Sub(cmd)
                AddDateP(cmd, f.DtFrom, f.DtTo)
                AddLineP(cmd, f.Line)
                AddStP(cmd, f.Station)
            End Sub,
            Function(dr) New Dictionary(Of String, Object) From {
                {"txDate", CDate(dr("TxDate")).ToString("yyyy-MM-dd")},
                {"dateLabel", dr("dateLabel").ToString()},
                {"shortLabel", dr("shortLabel").ToString()},
                {"line", dr("line").ToString()},
                {"station", dr("station").ToString()},
                {"spt", ToDbl(dr, "spt")},
                {"upt", ToDbl(dr, "upt")},
                {"dt", ToDbl(dr, "dt")},
                {"rt", ToDbl(dr, "rt")},
                {"utGood", ToDbl(dr, "utGood")},
                {"utBad", ToDbl(dr, "utBad")},
                {"avail", ToDbl(dr, "avail")},
                {"perf", ToDbl(dr, "perf")},
                {"qual", ToDbl(dr, "qual")},
                {"oee", ToDbl(dr, "oee")}
            })
    End Function

    ' ══════════════════════════════════════════════════════════
    '  13. Workstation State timeline
    '      Returns Andon events with DateTimeAct / DateTimeNorm
    '      converted to minutes-from-midnight for SVG rendering.
    '      Falls back to DateTimeAct + BD_Hours when DateTimeNorm is NULL.
    ' ══════════════════════════════════════════════════════════
    Private Function LoadWorkstationState(conn As SqlConnection, f As FilterSet) As String
        Dim where = DateWhere("a") & NodeW("a", f.Line)
        Dim sql = $"
            SELECT TOP 300
                CONVERT(VARCHAR(10), a.TxDate, 120)       AS txDate,
                FORMAT(a.TxDate, 'dd MMM')                AS dateLabel,
                a.NodeName                                 AS line,
                ISNULL(a.Issue,'')                         AS issue,
                ROUND(a.BD_Hours, 3)                       AS bdHours,
                -- start minute from midnight
                CASE WHEN a.DateTimeAct IS NOT NULL
                     THEN DATEPART(HOUR,a.DateTimeAct)*60 + DATEPART(MINUTE,a.DateTimeAct)
                     ELSE -1 END                           AS startMin,
                -- end minute: prefer DateTimeNorm, fall back to Act + BD_Hours
                CASE WHEN a.DateTimeNorm IS NOT NULL
                     THEN DATEPART(HOUR,a.DateTimeNorm)*60 + DATEPART(MINUTE,a.DateTimeNorm)
                     WHEN a.DateTimeAct IS NOT NULL
                     THEN DATEPART(HOUR,a.DateTimeAct)*60 + DATEPART(MINUTE,a.DateTimeAct)
                          + CAST(a.BD_Hours*60 AS INT)
                     ELSE -1 END                           AS endMin,
                CASE WHEN a.DateTimeAct  IS NOT NULL THEN FORMAT(a.DateTimeAct, 'HH:mm')  ELSE '' END AS startLabel,
                CASE WHEN a.DateTimeNorm IS NOT NULL THEN FORMAT(a.DateTimeNorm,'HH:mm')
                     WHEN a.DateTimeAct  IS NOT NULL
                     THEN FORMAT(DATEADD(MINUTE,CAST(a.BD_Hours*60 AS INT),a.DateTimeAct),'HH:mm')
                     ELSE '' END                           AS endLabel
            FROM Daily_Andon a
            WHERE {where} AND a.BD_Hours > 0 AND a.DateTimeAct IS NOT NULL
            ORDER BY a.TxDate, a.DateTimeAct"

        Return QueryJSON(conn, sql,
            Sub(cmd)
                AddDateP(cmd, f.DtFrom, f.DtTo)
                AddLineP(cmd, f.Line)
            End Sub,
            Function(dr) New Dictionary(Of String, Object) From {
                {"txDate", dr("txDate").ToString()},
                {"dateLabel", dr("dateLabel").ToString()},
                {"line", dr("line").ToString()},
                {"issue", dr("issue").ToString()},
                {"bdHours", ToDbl(dr, "bdHours")},
                {"startMin", ToInt(dr, "startMin")},
                {"endMin", ToInt(dr, "endMin")},
                {"startLabel", dr("startLabel").ToString()},
                {"endLabel", dr("endLabel").ToString()}
            })
    End Function

End Class