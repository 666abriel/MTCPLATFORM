Imports System.Data
Imports System.Data.SqlClient
Imports System.Web.Script.Serialization

Public Class OEEAutoSync
    Inherits System.Web.UI.Page

    Private ReadOnly ConnStr As String =
        "Server=10.155.128.50;Database=DBRecord;" &
        "User=automation;Password=Pass1234;TrustServerCertificate=True;" &
        "Connect Timeout=30;"

    Private ReadOnly JS As New JavaScriptSerializer() With {.MaxJsonLength = 25_000_000}

    Private Structure FilterSet
        Dim DtFrom As Date
        Dim DtTo As Date
        Dim Line As String
        Dim Station As String
        Dim Area As String   ' = Sector (DRIVE / AUTO / etc.)
        Dim Period As String
    End Structure

    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load
        ' Force UTF-8 output regardless of any server/web.config globalization
        ' override — this is what was corrupting emoji icons into "?" / "??".
        Response.Charset = "utf-8"
        Response.ContentEncoding = System.Text.Encoding.UTF8

        If Session("Username") Is Nothing Then
            Response.Redirect("~/Pages/Auth/login.aspx")
            Return
        End If
        Dim postedPage = Request.Form(hfActivePage.UniqueID)
        If Not String.IsNullOrEmpty(postedPage) Then
            Session("DailyActivePage") = postedPage
        End If
        If Not IsPostBack Then
            InitDefaults()
            InitDropdowns()
            'CascadeDropdowns() 
            LoadAllData()   ' initial page load only
        End If
        ' NOTE: data is otherwise only (re)loaded via the auto-apply flow
        ' (AreaChanged/LineChanged/StationChanged or the hidden btnAutoApply
        ' button click) — never automatically just because Page_Load ran.
    End Sub

    Private Sub InitDefaults()
        hfDateFrom.Value = New Date(Date.Now.Year, 1, 1).ToString("yyyy-MM-dd")
        hfDateTo.Value = Date.Today.ToString("yyyy-MM-dd")
        hfPeriod.Value = "weekly"
    End Sub

    Private Sub InitDropdowns()
        ddlArea.Items.Clear()
        ddlArea.Items.Add(New Web.UI.WebControls.ListItem("All Areas", ""))
        ddlLine.Items.Clear()
        ddlLine.Items.Add(New Web.UI.WebControls.ListItem("All Lines", ""))
        ddlStation.Items.Clear()
        ddlStation.Items.Add(New Web.UI.WebControls.ListItem("All Stations", ""))

        Using conn As New SqlConnection(ConnStr)
            Try
                conn.Open()
                ' Area (Sector)
                Using cmd As New SqlCommand(
                    "SELECT DISTINCT Sector FROM MasterStation " &
                    "WHERE IsActive=1 AND Sector IS NOT NULL ORDER BY Sector", conn)
                    Using dr = cmd.ExecuteReader()
                        While dr.Read()
                            ddlArea.Items.Add(New Web.UI.WebControls.ListItem(
                                dr.GetString(0), dr.GetString(0)))
                        End While
                    End Using
                End Using
                ' Line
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

    ' Area/Line changes AutoPostBack and cascade live (AreaChanged/LineChanged
    ' below). Station has no AutoPostBack — its list refreshes on that same
    Private Sub CascadeDropdowns()
        Dim prevLine = ddlLine.SelectedValue
        Dim prevStation = ddlStation.SelectedValue
        Dim area = ddlArea.SelectedValue

        ' -- rebuild Line list for the selected Area --
        ddlLine.Items.Clear()
        ddlLine.Items.Add(New Web.UI.WebControls.ListItem("All Lines", ""))
        Using conn As New SqlConnection(ConnStr)
            Try
                conn.Open()
                Dim sql = "SELECT DISTINCT LineName FROM MasterStation WHERE IsActive=1" &
                          If(String.IsNullOrEmpty(area), "", " AND Sector=@a") & " ORDER BY LineName"
                Using cmd As New SqlCommand(sql, conn)
                    If Not String.IsNullOrEmpty(area) Then cmd.Parameters.AddWithValue("@a", area)
                    Using dr = cmd.ExecuteReader()
                        While dr.Read()
                            ddlLine.Items.Add(New Web.UI.WebControls.ListItem(
                                dr.GetString(0), dr.GetString(0)))
                        End While
                    End Using
                End Using
            Catch : End Try
        End Using
        ' Keep the previously selected Line if it still exists in the new list
        If ddlLine.Items.FindByValue(prevLine) IsNot Nothing Then
            ddlLine.SelectedValue = prevLine
        Else
            prevStation = ""   ' Line changed/cleared -> Station selection no longer valid
        End If

        ' -- rebuild Station list for the (possibly restored) selected Line --
        Dim ln = ddlLine.SelectedValue
        ddlStation.Items.Clear()
        ddlStation.Items.Add(New Web.UI.WebControls.ListItem("All Stations", ""))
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
        If ddlStation.Items.FindByValue(prevStation) IsNot Nothing Then
            ddlStation.SelectedValue = prevStation
        End If
    End Sub

    ' Fired automatically when Area changes (AutoPostBack): rebuilds the Line/
    ' Station lists for that Area, then immediately re-queries SQL so the
    ' dashboard reflects the new filter — no separate "Filter" button needed.
    Protected Sub AreaChanged(sender As Object, e As EventArgs)
        CascadeDropdowns()
        LoadAllData()
    End Sub

    ' Fired automatically when Line changes (AutoPostBack): rebuilds the Station
    ' list for that Line, then re-queries SQL.
    Protected Sub LineChanged(sender As Object, e As EventArgs)
        CascadeDropdowns()
        LoadAllData()
    End Sub

    ' Fired automatically when Station changes (AutoPostBack): re-queries SQL
    ' with the selected Station.
    Protected Sub StationChanged(sender As Object, e As EventArgs)
        LoadAllData()
    End Sub

    ' Fired by the hidden btnAutoApply button, clicked from JS whenever the
    ' period pill, date, week/month/year value changes, or on the 5-second
    ' auto-sync timer. This is the ONLY remaining path (besides first page
    ' load and the dropdown handlers above) that re-queries SQL — replacing
    ' the old manual "Filter" and "Sync Data" buttons entirely.
    Protected Sub AutoApplyClicked(sender As Object, e As EventArgs)
        CascadeDropdowns()
        LoadAllData()
    End Sub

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
        f.Area = If(ddlArea.SelectedValue, "")
        f.Period = If(hfPeriod.Value <> "", hfPeriod.Value.ToLower(), "weekly")
        Return f
    End Function

    ' -- SQL helpers -------------------------------------------
    Private Shared Function DateWhere(tbl As String) As String
        Return $"{tbl}.TxDate BETWEEN @dtFrom AND @dtTo"
    End Function
    Private Shared Function LineW(tbl As String, ln As String) As String
        Return If(String.IsNullOrEmpty(ln), "", $" AND {tbl}.LineName=@line")
    End Function
    Private Shared Function StW(tbl As String, st As String) As String
        Return If(String.IsNullOrEmpty(st), "", $" AND {tbl}.StationDesc=@station")
    End Function
    Private Shared Function NodeW(tbl As String, ln As String) As String
        If String.IsNullOrEmpty(ln) Then Return ""

        If ln = "Slice IO Auto Assembly" Then
            ' Daily_Andon_Auto.NodeName never literally equals 'Slice IO Auto
            ' Assembly' — it matches the 9 individual per-station registrations
            ' in MasterStation (LineName='SLIO-101 - Housing & Lever Assy', etc.)
            ' that share the same StationDesc ('Slice_IO - Assy 1'..'9') as this
            ' line. Bridge through that shared StationDesc instead of exact match.
            Return $" AND EXISTS (" &
               $"SELECT 1 FROM MasterStation ms2 " &
               $"WHERE ms2.StationDesc IN (SELECT StationDesc FROM MasterStation WHERE LineName=@line) " &
               $"AND ({tbl}.NodeName LIKE '%' + ms2.LineName + '%' " &
               $"OR ms2.LineName LIKE '%' + {tbl}.NodeName + '%' " &
               $"OR {tbl}.NodeName LIKE '%' + ms2.StationDesc + '%' " &
               $"OR ms2.StationDesc LIKE '%' + {tbl}.NodeName + '%'))"
        End If

        Return $" AND {tbl}.NodeName=@line"
    End Function
    ' Sector filter for Daily_OEE_Auto
    Private Shared Function SectorW(tbl As String, area As String) As String
        Return If(String.IsNullOrEmpty(area), "", $" AND {tbl}.Sector=@area")
    End Function
    ' AreaName filter for Daily_Andon_Auto
    Private Shared Function AndonAreaW(tbl As String, area As String) As String
        Return If(String.IsNullOrEmpty(area), "", $" AND {tbl}.AreaName=@area")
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
    Private Shared Sub AddAreaP(cmd As SqlCommand, area As String)
        If Not String.IsNullOrEmpty(area) Then cmd.Parameters.AddWithValue("@area", area)
    End Sub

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

    Private Sub LoadAllData()
        Dim f = GetFilter()
        Dim rangeLabel As String
        Select Case f.Period
            Case "weekly" : rangeLabel = $"WK{ISOWeek(f.DtFrom):D2}–WK{ISOWeek(f.DtTo):D2} {f.DtFrom.Year}"
            Case "monthly" : rangeLabel = $"{f.DtFrom:MMM yyyy}–{f.DtTo:MMM yyyy}"
            Case "yearly" : rangeLabel = $"{f.DtFrom.Year}–{f.DtTo.Year}"
            Case Else : rangeLabel = $"{f.DtFrom:dd MMM yyyy} – {f.DtTo:dd MMM yyyy}"
        End Select
        If Not String.IsNullOrEmpty(f.Area) Then rangeLabel &= $" · {f.Area}"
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
                    {"updated", DateTime.Now.ToString("dd MMM yyyy HH:mm")}})
            Catch ex As Exception
                For Each hf In {hfOEE, hfTrend, hfLineSumm, hfAndonLine, hfAndonIssue,
                                 hfAndonPrd, hfAndonShift, hfAndonILW, hfMTTR, hfIncidents}
                    hf.Value = "[]"
                Next
                hfKPIs.Value = "{}"
                hfHoursSummary.Value = "[]"
                hfWorkstationState.Value = "[]"
                hfMeta.Value = JS.Serialize(New Dictionary(Of String, Object) From {
                    {"rangeLabel", rangeLabel}, {"period", f.Period},
                    {"updated", "—"}, {"error", ex.Message}})
            End Try
        End Using
    End Sub

    ' -- 1. OEE Stations (Daily_OEE_Auto) ---------------------
    Private Function LoadOEEStations(conn As SqlConnection, f As FilterSet) As String
        Dim where = DateWhere("o") & LineW("o", f.Line) & StW("o", f.Station) & SectorW("o", f.Area)
        Dim grp = PeriodGrp("o", f.Period) & ",o.LineName,o.StationDesc"
        Dim lbl = PeriodLbl("o", f.Period)
        Dim sql = $"
            SELECT {lbl} AS dateLabel, MIN(o.TxDate) AS txDate,
                   MIN(o.YearNum) AS yr, MIN(o.MonthNum) AS mo, MIN(o.WeekNum) AS wk,
                   o.LineName AS line, o.StationDesc AS station,
                   ROUND(SUM(ISNULL(o.SPT,0)),3) AS spt,
                   ROUND(SUM(ISNULL(o.POT,0)),3) AS pot,
                   ROUND(SUM(ISNULL(o.Downtime,0)),3) AS dt,
                   ROUND(SUM(ISNULL(o.UPT,0)),3) AS upt,
                   ROUND(SUM(ISNULL(o.RT,0)),3) AS rt,
                   ROUND(SUM(ISNULL(o.UT_Good,0)),3) AS utGood,
                   ROUND(SUM(ISNULL(o.UT_Bad,0)),3) AS utBad,
                   ROUND(CASE WHEN SUM(ISNULL(o.SPT,0))>0
                         THEN SUM(ISNULL(o.UPT,0))/SUM(ISNULL(o.SPT,0))*100 END,2) AS avail,
                   ROUND(CASE WHEN SUM(ISNULL(o.UPT,0))>0
                         THEN SUM(ISNULL(o.RT,0))/SUM(ISNULL(o.UPT,0))*100 END,2) AS perf,
                   ROUND(CASE WHEN SUM(ISNULL(o.RT,0))>0
                         THEN SUM(ISNULL(o.UT_Good,0))/SUM(ISNULL(o.RT,0))*100 END,2) AS qual,
                   ROUND(CASE WHEN SUM(ISNULL(o.SPT,0))>0
                         THEN SUM(ISNULL(o.UT_Good,0))/SUM(ISNULL(o.SPT,0))*100 END,2) AS oee
            FROM Daily_OEE_Auto o
            WHERE {where} AND o.SPT>0
            GROUP BY {grp}
            ORDER BY MIN(o.TxDate) DESC, o.LineName, o.StationDesc"
        Return QueryJSON(conn, sql,
            Sub(cmd)
                AddDateP(cmd, f.DtFrom, f.DtTo)
                AddLineP(cmd, f.Line)
                AddStP(cmd, f.Station)
                AddAreaP(cmd, f.Area)
            End Sub,
            Function(dr) New Dictionary(Of String, Object) From {
                {"txDate", dr("txDate").ToString()}, {"dateLabel", dr("dateLabel").ToString()},
                {"yr", ToInt(dr, "yr")}, {"mo", ToInt(dr, "mo")}, {"wk", ToInt(dr, "wk")},
                {"line", dr("line").ToString()}, {"station", dr("station").ToString()},
                {"spt", ToDbl(dr, "spt")}, {"pot", ToDbl(dr, "pot")}, {"dt", ToDbl(dr, "dt")},
                {"upt", ToDbl(dr, "upt")}, {"rt", ToDbl(dr, "rt")},
                {"utGood", ToDbl(dr, "utGood")}, {"utBad", ToDbl(dr, "utBad")},
                {"avail", ToDbl(dr, "avail")}, {"perf", ToDbl(dr, "perf")},
                {"qual", ToDbl(dr, "qual")}, {"oee", ToDbl(dr, "oee")}})
    End Function

    ' -- 2. OEE Trend -----------------------------------------
    Private Function LoadOEETrend(conn As SqlConnection, f As FilterSet) As String
        Dim where = DateWhere("o") & LineW("o", f.Line) & StW("o", f.Station) & SectorW("o", f.Area)
        Dim grp = PeriodGrp("o", f.Period) & ",o.LineName"
        Dim lbl = PeriodLbl("o", f.Period)
        Dim sql = $"
            SELECT {lbl} AS lbl, o.LineName AS line,
                   ROUND(CASE WHEN SUM(ISNULL(o.SPT,0))>0
                         THEN SUM(ISNULL(o.UPT,0))/SUM(ISNULL(o.SPT,0))*100 END,2) AS avail,
                   ROUND(CASE WHEN SUM(ISNULL(o.UPT,0))>0
                         THEN SUM(ISNULL(o.RT,0))/SUM(ISNULL(o.UPT,0))*100 END,2) AS perf,
                   ROUND(CASE WHEN SUM(ISNULL(o.RT,0))>0
                         THEN SUM(ISNULL(o.UT_Good,0))/SUM(ISNULL(o.RT,0))*100 END,2) AS qual,
                   ROUND(CASE WHEN SUM(ISNULL(o.SPT,0))>0
                         THEN SUM(ISNULL(o.UT_Good,0))/SUM(ISNULL(o.SPT,0))*100 END,2) AS oee,
                   MIN(o.TxDate) AS sortDate
            FROM Daily_OEE_Auto o WHERE {where} AND o.SPT>0
            GROUP BY {grp} ORDER BY sortDate, o.LineName"
        Return QueryJSON(conn, sql,
            Sub(cmd)
                AddDateP(cmd, f.DtFrom, f.DtTo)
                AddLineP(cmd, f.Line)
                AddStP(cmd, f.Station)
                AddAreaP(cmd, f.Area)
            End Sub,
            Function(dr) New Dictionary(Of String, Object) From {
                {"label", dr("lbl").ToString()}, {"line", dr("line").ToString()},
                {"avail", ToDbl(dr, "avail")}, {"perf", ToDbl(dr, "perf")},
                {"qual", ToDbl(dr, "qual")}, {"oee", ToDbl(dr, "oee")}})
    End Function

    ' -- 3. Line Summary --------------------------------------
    Private Function LoadLineSummary(conn As SqlConnection, f As FilterSet) As String
        Dim where = DateWhere("o") & LineW("o", f.Line) & SectorW("o", f.Area)
        Dim sql = $"
            SELECT o.LineName AS line, COUNT(DISTINCT o.StationDesc) AS stations,
                   MAX(o.TxDate) AS latestDate,
                   ROUND(CASE WHEN SUM(ISNULL(o.SPT,0))>0
                         THEN SUM(ISNULL(o.UPT,0))*100.0/SUM(ISNULL(o.SPT,0)) END,2) AS avail,
                   ROUND(CASE WHEN SUM(ISNULL(o.UPT,0))>0
                         THEN SUM(ISNULL(o.RT,0))*100.0/SUM(ISNULL(o.UPT,0)) END,2) AS perf,
                   ROUND(CASE WHEN SUM(ISNULL(o.RT,0))>0
                         THEN SUM(ISNULL(o.UT_Good,0))*100.0/SUM(ISNULL(o.RT,0)) END,2) AS qual,
                   ROUND(CASE WHEN SUM(ISNULL(o.SPT,0))>0
                         THEN SUM(ISNULL(o.UT_Good,0))*100.0/SUM(ISNULL(o.SPT,0)) END,2) AS oee,
                   ROUND(SUM(ISNULL(o.Downtime,0)),3) AS dt,
                   ROUND(SUM(ISNULL(o.SPT,0)),3) AS spt
            FROM Daily_OEE_Auto o WHERE {where} AND o.SPT>0
            GROUP BY o.LineName
            ORDER BY CASE WHEN SUM(ISNULL(o.SPT,0))>0 THEN SUM(ISNULL(o.UT_Good,0))/SUM(ISNULL(o.SPT,0)) END DESC"
        Return QueryJSON(conn, sql,
            Sub(cmd)
                AddDateP(cmd, f.DtFrom, f.DtTo)
                AddLineP(cmd, f.Line)
                AddAreaP(cmd, f.Area)
            End Sub,
            Function(dr) New Dictionary(Of String, Object) From {
                {"line", dr("line").ToString()}, {"stations", ToInt(dr, "stations")},
                {"latestDate", CDate(dr("latestDate")).ToString("dd MMM yyyy")},
                {"avail", ToDbl(dr, "avail")}, {"perf", ToDbl(dr, "perf")},
                {"qual", ToDbl(dr, "qual")}, {"oee", ToDbl(dr, "oee")},
                {"dt", ToDbl(dr, "dt")}, {"spt", ToDbl(dr, "spt")}})
    End Function

    ' -- 4-10. Andon loaders (Daily_Andon_Auto) ---------------
    Private Function LoadAndonByLine(conn As SqlConnection, f As FilterSet) As String
        Dim where = DateWhere("a") & NodeW("a", f.Line) & AndonAreaW("a", f.Area)
        Dim sql = $"SELECT a.NodeName AS line, COUNT(*) AS ev, ROUND(SUM(a.BD_Hours),3) AS bd
                   FROM Daily_Andon_Auto a WHERE {where} AND a.BD_Hours>0
                   GROUP BY a.NodeName ORDER BY bd DESC"
        Return QueryJSON(conn, sql,
            Sub(cmd)
                AddDateP(cmd, f.DtFrom, f.DtTo)
                AddLineP(cmd, f.Line)
                AddAreaP(cmd, f.Area)
            End Sub,
            Function(dr) New Dictionary(Of String, Object) From {
                {"line", dr("line").ToString()}, {"ev", ToInt(dr, "ev")}, {"bd", ToDbl(dr, "bd")}})
    End Function

    Private Function LoadAndonByIssue(conn As SqlConnection, f As FilterSet) As String
        Dim where = DateWhere("a") & NodeW("a", f.Line) & AndonAreaW("a", f.Area)
        Dim sql = $"SELECT a.Issue AS issue, COUNT(*) AS ev, ROUND(SUM(a.BD_Hours),3) AS bd
                   FROM Daily_Andon_Auto a WHERE {where} AND a.Issue IS NOT NULL AND a.BD_Hours>0
                   GROUP BY a.Issue ORDER BY bd DESC"
        Return QueryJSON(conn, sql,
            Sub(cmd)
                AddDateP(cmd, f.DtFrom, f.DtTo)
                AddLineP(cmd, f.Line)
                AddAreaP(cmd, f.Area)
            End Sub,
            Function(dr) New Dictionary(Of String, Object) From {
                {"issue", dr("issue").ToString()}, {"ev", ToInt(dr, "ev")}, {"bd", ToDbl(dr, "bd")}})
    End Function

    Private Function LoadAndonByPeriod(conn As SqlConnection, f As FilterSet) As String
        Dim where = DateWhere("a") & NodeW("a", f.Line) & AndonAreaW("a", f.Area)
        Dim grp = PeriodGrp("a", f.Period)
        Dim lbl = PeriodLbl("a", f.Period)
        Dim sql = $"SELECT {lbl} AS lbl, COUNT(*) AS ev, ROUND(SUM(a.BD_Hours),3) AS bd, MIN(a.TxDate) AS sortDate
                   FROM Daily_Andon_Auto a WHERE {where} AND a.BD_Hours>0
                   GROUP BY {grp} ORDER BY sortDate"
        Return QueryJSON(conn, sql,
            Sub(cmd)
                AddDateP(cmd, f.DtFrom, f.DtTo)
                AddLineP(cmd, f.Line)
                AddAreaP(cmd, f.Area)
            End Sub,
            Function(dr) New Dictionary(Of String, Object) From {
                {"label", dr("lbl").ToString()}, {"ev", ToInt(dr, "ev")}, {"bd", ToDbl(dr, "bd")}})
    End Function

    Private Function LoadAndonShift(conn As SqlConnection, f As FilterSet) As String
        Dim where = DateWhere("a") & NodeW("a", f.Line) & AndonAreaW("a", f.Area)
        Dim sql = $"SELECT CAST(ISNULL(a.Shift,0) AS INT) AS sh, COUNT(*) AS ev, ROUND(SUM(a.BD_Hours),3) AS bd
                   FROM Daily_Andon_Auto a WHERE {where} AND a.BD_Hours>0
                   GROUP BY CAST(ISNULL(a.Shift,0) AS INT) ORDER BY sh"
        Return QueryJSON(conn, sql,
            Sub(cmd)
                AddDateP(cmd, f.DtFrom, f.DtTo)
                AddLineP(cmd, f.Line)
                AddAreaP(cmd, f.Area)
            End Sub,
            Function(dr) New Dictionary(Of String, Object) From {
                {"sh", ToInt(dr, "sh")}, {"ev", ToInt(dr, "ev")}, {"bd", ToDbl(dr, "bd")}})
    End Function

    Private Function LoadAndonILW(conn As SqlConnection, f As FilterSet) As String
        Dim where = DateWhere("a") & NodeW("a", f.Line) & AndonAreaW("a", f.Area)
        Dim grp = PeriodGrp("a", f.Period) & ",a.NodeName,a.Issue"
        Dim lbl = PeriodLbl("a", f.Period)
        Dim sql = $"SELECT {lbl} AS lbl, a.NodeName AS line, a.Issue AS issue,
                          COUNT(*) AS ev, ROUND(SUM(a.BD_Hours),3) AS bd, MIN(a.TxDate) AS sortDate
                   FROM Daily_Andon_Auto a WHERE {where} AND a.Issue IS NOT NULL AND a.BD_Hours>0
                   GROUP BY {grp} ORDER BY sortDate, bd DESC"
        Return QueryJSON(conn, sql,
            Sub(cmd)
                AddDateP(cmd, f.DtFrom, f.DtTo)
                AddLineP(cmd, f.Line)
                AddAreaP(cmd, f.Area)
            End Sub,
            Function(dr) New Dictionary(Of String, Object) From {
                {"label", dr("lbl").ToString()}, {"line", dr("line").ToString()},
                {"issue", dr("issue").ToString()}, {"ev", ToInt(dr, "ev")}, {"bd", ToDbl(dr, "bd")}})
    End Function

    Private Function LoadMTTR(conn As SqlConnection, f As FilterSet) As String
        Dim where = DateWhere("a") & NodeW("a", f.Line) & AndonAreaW("a", f.Area)
        Dim sql = $"SELECT ISNULL(NULLIF(LTRIM(RTRIM(a.UserNameNorm)),''),'Unknown') AS tech,
                          COUNT(*) AS ev, ROUND(SUM(a.BD_Hours),3) AS totalBD,
                          ROUND(SUM(a.BD_Hours)/COUNT(*),3) AS mttr
                   FROM Daily_Andon_Auto a WHERE {where} AND a.BD_Hours>0
                     AND LTRIM(RTRIM(ISNULL(a.UserNameNorm,''))) <> ''
                   GROUP BY LTRIM(RTRIM(a.UserNameNorm)) ORDER BY mttr DESC"
        Return QueryJSON(conn, sql,
            Sub(cmd)
                AddDateP(cmd, f.DtFrom, f.DtTo)
                AddLineP(cmd, f.Line)
                AddAreaP(cmd, f.Area)
            End Sub,
            Function(dr) New Dictionary(Of String, Object) From {
                {"tech", dr("tech").ToString()}, {"ev", ToInt(dr, "ev")},
                {"totalBD", ToDbl(dr, "totalBD")}, {"mttr", ToDbl(dr, "mttr")}})
    End Function

    Private Function LoadIncidents(conn As SqlConnection, f As FilterSet) As String
        Dim where = DateWhere("a") & NodeW("a", f.Line) & AndonAreaW("a", f.Area)
        Dim sql = $"SELECT TOP 300
                          FORMAT(a.TxDate,'dd MMM yyyy') AS d,
                          a.NodeName AS line, ISNULL(a.Issue,'') AS issue,
                          ISNULL(CAST(a.Shift AS INT),1) AS sh, ROUND(ISNULL(a.BD_Hours,0),3) AS bd,
                          ISNULL(a.UserNameNorm,'') AS tech, ISNULL(a.UserNameAck,'') AS techAck,
                          ISNULL(a.EventState,'') AS evState,
                          ISNULL(a.PeriodNorm,'') AS period,
                          CONCAT('WK',RIGHT('0'+CAST(a.WeekNum AS VARCHAR(2)),2)) AS wkLabel,
                          DATENAME(MONTH,a.TxDate) AS monthLabel,
                          LEFT(ISNULL(a.CommentAct,''),200) AS c,
                          LEFT(ISNULL(a.CommentNorm,''),200) AS cn,
                          a.DateTimeNorm AS dateTimeNorm,
                          CASE WHEN a.DateTimeAct IS NOT NULL 
                             THEN RIGHT('0'+CAST(DATEPART(HOUR,a.DateTimeAct) AS VARCHAR(2)),2) + ':' + RIGHT('0'+CAST(DATEPART(MINUTE,a.DateTimeAct) AS VARCHAR(2)),2)
                             ELSE '' END AS timeAct
                   FROM Daily_Andon_Auto a
                   WHERE {where} AND (a.BD_Hours>0 OR a.DateTimeNorm IS NULL)
                   ORDER BY CASE WHEN a.DateTimeNorm IS NULL THEN 0 ELSE 1 END, a.BD_Hours DESC"
        Return QueryJSON(conn, sql,
            Sub(cmd)
                AddDateP(cmd, f.DtFrom, f.DtTo)
                AddLineP(cmd, f.Line)
                AddAreaP(cmd, f.Area)
            End Sub,
            Function(dr) New Dictionary(Of String, Object) From {
                {"d", dr("d").ToString()}, {"line", dr("line").ToString()},
                {"issue", dr("issue").ToString()}, {"sh", ToInt(dr, "sh")}, {"bd", ToDbl(dr, "bd")},
                {"tech", dr("tech").ToString()}, {"techAck", dr("techAck").ToString()}, {"evState", dr("evState").ToString()},
                {"period", dr("period").ToString()}, {"wkLabel", dr("wkLabel").ToString()},
                {"monthLabel", dr("monthLabel").ToString()}, {"c", dr("c").ToString()}, {"cn", dr("cn").ToString()},
                {"dateTimeNorm", ToNullableDateStr(dr, "dateTimeNorm")}, {"timeAct", dr("timeAct").ToString()}})
    End Function

    ' -- 11. KPIs ---------------------------------------------
    Private Function LoadKPIs(conn As SqlConnection, f As FilterSet) As String
        Dim kpi As New Dictionary(Of String, Object)
        Dim oW = LineW("o", f.Line) & SectorW("o", f.Area)
        Dim aW = NodeW("a", f.Line) & AndonAreaW("a", f.Area)

        Dim sqlOEE = $"SELECT COUNT(DISTINCT o.LineName) AS lineCount,
                              COUNT(DISTINCT o.StationDesc) AS stationCount,
                              COUNT(DISTINCT o.TxDate) AS dateCnt,
                              ROUND(CASE WHEN SUM(ISNULL(o.SPT,0))>0 THEN SUM(ISNULL(o.UPT,0))*100.0/SUM(ISNULL(o.SPT,0)) END,2) AS avgAvail,
                              ROUND(CASE WHEN SUM(ISNULL(o.UPT,0))>0 THEN SUM(ISNULL(o.RT,0))*100.0/SUM(ISNULL(o.UPT,0)) END,2) AS avgPerf,
                              ROUND(CASE WHEN SUM(ISNULL(o.RT,0))>0 THEN SUM(ISNULL(o.UT_Good,0))*100.0/SUM(ISNULL(o.RT,0)) END,2) AS avgQual,
                              ROUND(CASE WHEN SUM(ISNULL(o.SPT,0))>0 THEN SUM(ISNULL(o.UT_Good,0))*100.0/SUM(ISNULL(o.SPT,0)) END,2) AS avgOEE
                       FROM Daily_OEE_Auto o WHERE {DateWhere("o")}{oW} AND o.SPT>0"
        Using cmd As New SqlCommand(sqlOEE, conn)
            AddDateP(cmd, f.DtFrom, f.DtTo) : AddLineP(cmd, f.Line) : AddAreaP(cmd, f.Area)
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

        Dim sqlBest = $"SELECT TOP 1 LineName FROM Daily_OEE_Auto
                        WHERE {DateWhere("Daily_OEE_Auto")}{LineW("Daily_OEE_Auto", f.Line)}{SectorW("Daily_OEE_Auto", f.Area)} AND SPT>0
                        GROUP BY LineName ORDER BY SUM(ISNULL(UT_Good,0))/NULLIF(SUM(ISNULL(SPT,0)),0) DESC"
        Using cmd As New SqlCommand(sqlBest, conn)
            cmd.Parameters.AddWithValue("@dtFrom", f.DtFrom)
            cmd.Parameters.AddWithValue("@dtTo", f.DtTo)
            AddLineP(cmd, f.Line) : AddAreaP(cmd, f.Area)
            Dim r = cmd.ExecuteScalar()
            kpi("bestLine") = If(r IsNot Nothing AndAlso r IsNot DBNull.Value, r.ToString(), "—")
        End Using

        ' Event count & avg BD/event — tetap dari Andon mentah (konsep "jumlah kejadian",
        ' bukan "jam downtime line"), tidak berubah.
        Dim sqlAndonEv = $"SELECT COUNT(*) AS totalEv,
                          ROUND(SUM(a.BD_Hours)/NULLIF(COUNT(*),0),3) AS avgBD
                   FROM Daily_Andon_Auto a WHERE {DateWhere("a")}{aW} AND a.BD_Hours>0"
        Using cmd As New SqlCommand(sqlAndonEv, conn)
            AddDateP(cmd, f.DtFrom, f.DtTo) : AddLineP(cmd, f.Line) : AddAreaP(cmd, f.Area)
            Using dr = cmd.ExecuteReader()
                If dr.Read() Then
                    kpi("totalEv") = ToInt(dr, "totalEv")
                    kpi("avgBD") = ToDbl(dr, "avgBD")
                End If
            End Using
        End Using

        ' Total DT — sekarang dari Daily_OEE_Auto.Downtime (sama persis sumbernya
        ' dengan kolom DT(H) di Line Summary). Ini sudah merged/union per hari untuk
        ' Slice IO Auto Assembly, dan untuk line lain nilainya tetap sama seperti
        ' sebelumnya (karena tidak ada perbedaan merge-logic di line lain).
        Dim sqlDT = $"SELECT ROUND(SUM(ISNULL(o.Downtime,0)),2) AS totalDT
              FROM Daily_OEE_Auto o WHERE {DateWhere("o")}{oW} AND o.SPT>0"
        Using cmd As New SqlCommand(sqlDT, conn)
            AddDateP(cmd, f.DtFrom, f.DtTo) : AddLineP(cmd, f.Line) : AddAreaP(cmd, f.Area)
            Using dr = cmd.ExecuteReader()
                If dr.Read() Then
                    kpi("totalDT") = ToDbl(dr, "totalDT")
                End If
            End Using
        End Using

        Return JS.Serialize(kpi)
    End Function

    ' -- 12. Hours Summary ------------------------------------
    Private Function LoadHoursSummary(conn As SqlConnection, f As FilterSet) As String
        Dim where = DateWhere("o") & LineW("o", f.Line) & StW("o", f.Station) & SectorW("o", f.Area)
        Dim sql = $"SELECT o.TxDate,
                          FORMAT(o.TxDate,'dd MMM yyyy') AS dateLabel,
                          FORMAT(o.TxDate,'dd MMM') AS shortLabel,
                          o.LineName AS line, o.StationDesc AS station,
                          ROUND(SUM(ISNULL(o.SPT,0)),4) AS spt,
                          ROUND(SUM(ISNULL(o.UPT,0)),4) AS upt,
                          ROUND(SUM(ISNULL(o.Downtime,0)),4) AS dt,
                          ROUND(SUM(ISNULL(o.RT,0)),4) AS rt,
                          ROUND(SUM(ISNULL(o.UT_Good,0)),4) AS utGood,
                          ROUND(SUM(ISNULL(o.UT_Bad,0)),4) AS utBad,
                          ROUND(CASE WHEN SUM(ISNULL(o.SPT,0))>0 THEN SUM(ISNULL(o.UPT,0))*100.0/SUM(ISNULL(o.SPT,0)) END,2) AS avail,
                          ROUND(CASE WHEN SUM(ISNULL(o.UPT,0))>0 THEN SUM(ISNULL(o.RT,0))*100.0/SUM(ISNULL(o.UPT,0)) END,2) AS perf,
                          ROUND(CASE WHEN SUM(ISNULL(o.RT,0))>0 THEN SUM(ISNULL(o.UT_Good,0))*100.0/SUM(ISNULL(o.RT,0)) END,2) AS qual,
                          ROUND(CASE WHEN SUM(ISNULL(o.SPT,0))>0 THEN SUM(ISNULL(o.UT_Good,0))*100.0/SUM(ISNULL(o.SPT,0)) END,2) AS oee
                   FROM Daily_OEE_Auto o WHERE {where} AND o.SPT>0
                   GROUP BY o.TxDate, o.LineName, o.StationDesc
                   ORDER BY o.TxDate, o.LineName, o.StationDesc"
        Return QueryJSON(conn, sql,
            Sub(cmd)
                AddDateP(cmd, f.DtFrom, f.DtTo)
                AddLineP(cmd, f.Line)
                AddStP(cmd, f.Station)
                AddAreaP(cmd, f.Area)
            End Sub,
            Function(dr) New Dictionary(Of String, Object) From {
                {"txDate", CDate(dr("TxDate")).ToString("yyyy-MM-dd")},
                {"dateLabel", dr("dateLabel").ToString()}, {"shortLabel", dr("shortLabel").ToString()},
                {"line", dr("line").ToString()}, {"station", dr("station").ToString()},
                {"spt", ToDbl(dr, "spt")}, {"upt", ToDbl(dr, "upt")}, {"dt", ToDbl(dr, "dt")},
                {"rt", ToDbl(dr, "rt")}, {"utGood", ToDbl(dr, "utGood")}, {"utBad", ToDbl(dr, "utBad")},
                {"avail", ToDbl(dr, "avail")}, {"perf", ToDbl(dr, "perf")},
                {"qual", ToDbl(dr, "qual")}, {"oee", ToDbl(dr, "oee")}})
    End Function

    ' -- 13. Workstation State ---------------------------------
    Private Function LoadWorkstationState(conn As SqlConnection, f As FilterSet) As String
        Dim where = DateWhere("a") & NodeW("a", f.Line) & AndonAreaW("a", f.Area)
        Dim sql = $"SELECT TOP 300
                          CONVERT(VARCHAR(10),a.TxDate,120) AS txDate,
                          FORMAT(a.TxDate,'dd MMM') AS dateLabel,
                          a.NodeName AS line, ISNULL(a.Issue,'') AS issue,
                          ROUND(a.BD_Hours,3) AS bdHours,
                          CASE WHEN a.DateTimeAct IS NOT NULL
                               THEN DATEPART(HOUR,a.DateTimeAct)*60+DATEPART(MINUTE,a.DateTimeAct)
                               ELSE -1 END AS startMin,
                          CASE WHEN a.DateTimeNorm IS NOT NULL
                               THEN DATEPART(HOUR,a.DateTimeNorm)*60+DATEPART(MINUTE,a.DateTimeNorm)
                               WHEN a.DateTimeAct IS NOT NULL
                               THEN DATEPART(HOUR,a.DateTimeAct)*60+DATEPART(MINUTE,a.DateTimeAct)+CAST(a.BD_Hours*60 AS INT)
                               ELSE -1 END AS endMin,
                          CASE WHEN a.DateTimeAct IS NOT NULL THEN FORMAT(a.DateTimeAct,'HH:mm') ELSE '' END AS startLabel,
                          CASE WHEN a.DateTimeNorm IS NOT NULL THEN FORMAT(a.DateTimeNorm,'HH:mm')
                               WHEN a.DateTimeAct IS NOT NULL
                               THEN FORMAT(DATEADD(MINUTE,CAST(a.BD_Hours*60 AS INT),a.DateTimeAct),'HH:mm')
                               ELSE '' END AS endLabel
                   FROM Daily_Andon_Auto a
                   WHERE {where} AND a.BD_Hours>0 AND a.DateTimeAct IS NOT NULL
                   ORDER BY a.TxDate, a.DateTimeAct"
        Return QueryJSON(conn, sql,
            Sub(cmd)
                AddDateP(cmd, f.DtFrom, f.DtTo)
                AddLineP(cmd, f.Line)
                AddAreaP(cmd, f.Area)
            End Sub,
            Function(dr) New Dictionary(Of String, Object) From {
                {"txDate", dr("txDate").ToString()}, {"dateLabel", dr("dateLabel").ToString()},
                {"line", dr("line").ToString()}, {"issue", dr("issue").ToString()},
                {"bdHours", ToDbl(dr, "bdHours")}, {"startMin", ToInt(dr, "startMin")},
                {"endMin", ToInt(dr, "endMin")}, {"startLabel", dr("startLabel").ToString()},
                {"endLabel", dr("endLabel").ToString()}})
    End Function

    Private Function QueryJSON(conn As SqlConnection, sql As String,
            paramSetup As Action(Of SqlCommand),
            mapper As Func(Of SqlDataReader, Dictionary(Of String, Object))) As String
        Dim rows As New List(Of Dictionary(Of String, Object))
        Using cmd As New SqlCommand(sql, conn)
            paramSetup(cmd)
            Using dr = cmd.ExecuteReader()
                While dr.Read() : rows.Add(mapper(dr)) : End While
            End Using
        End Using
        Return JS.Serialize(rows)
    End Function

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
    ' Returns Nothing (JSON null) when the column is DBNull, otherwise a
    ' sortable "yyyy-MM-dd HH:mm:ss" string. Used for DateTimeNorm so the
    ' front-end can derive an Open/Closed status (null = still Open).
    Private Shared Function ToNullableDateStr(dr As SqlDataReader, col As String) As Object
        If IsDBNull(dr(col)) Then Return Nothing
        Return CDate(dr(col)).ToString("yyyy-MM-dd HH:mm:ss")
    End Function
    Private Shared Function ISOWeek(d As Date) As Integer
        Dim ci = System.Globalization.CultureInfo.InvariantCulture
        Dim d2 = d
        If d2.DayOfWeek >= DayOfWeek.Monday AndAlso d2.DayOfWeek <= DayOfWeek.Wednesday Then d2 = d2.AddDays(3)
        Return ci.Calendar.GetWeekOfYear(d2,
            System.Globalization.CalendarWeekRule.FirstFourDayWeek, DayOfWeek.Monday)
    End Function

End Class