Imports System.Data.SqlClient
Imports System.Linq
Imports System.Web.Script.Serialization

Public Class iTACList
    Inherits System.Web.UI.Page

    Private Const CONN_DB As String = "Server=10.155.128.50;Database=DBRecord;User Id=automation;Password=Pass1234;TrustServerCertificate=True;Connect Timeout=30;"
    Private Const PAGE_SIZE As Integer = 50

    Public Property TfLabelsJson As String = "[]"
    Public Property StatusToastType As String = "inf"
    Public Property TfFPYJson As String = "[]"
    Public Property TfYieldJson As String = "[]"
    Public Property TfHasDataJson As String = "[]"
    Public Property ParetoLabelsJson As String = "[]"
    Public Property ParetoCountsJson As String = "[]"
    Public Property ParetoCumPctJson As String = "[]"
    Public Property ParetoProductBreakdownJson As String = "[]"

    Public Class ParetoRow
        Public Property FailureTypeCode As String
        Public Property FailureTypeDesc As String
        Public Property TotalCount As Integer
        Public Property CumPct As Double
    End Class

    Public Class UnitRow
        Public Property SerialNumber As String
        Public Property StationNo As String
        Public Property StationDesc As String
        Public Property PartNumber As String
        Public Property PartDesc As String
        Public Property CustomerPartNumber As String
        Public Property CreatedOn As String
        Public Property WorkOrder As String
        Public Property State As String
        Public Property CycleTime As String
    End Class

#Region "Page Load"
    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load
        If Session("Username") Is Nothing AndAlso Session("user_id") Is Nothing Then
            Response.Redirect("~/Pages/Auth/login.aspx") : Return
        End If

        TfLabelsJson = If(TryCast(Session("TfLabels"), String), "[]")
        TfFPYJson = If(TryCast(Session("TfFPY"), String), "[]")
        TfYieldJson = If(TryCast(Session("TfYield"), String), "[]")
        TfHasDataJson = If(TryCast(Session("TfHasData"), String), "[]")
        ParetoLabelsJson = If(TryCast(Session("ParetoLabels"), String), "[]")
        ParetoCountsJson = If(TryCast(Session("ParetoCounts"), String), "[]")
        ParetoCumPctJson = If(TryCast(Session("ParetoCumPct"), String), "[]")
        ParetoProductBreakdownJson = If(TryCast(Session("ParetoProductBreakdown"), String), "[]")

        If Not IsPostBack Then
            txtFrom.Value = DateTime.Now.AddDays(-1).ToString("yyyy-MM-dd")
            txtTo.Value = DateTime.Now.ToString("yyyy-MM-dd")
            LoadLines() : LoadStations()
        Else
            Dim cachedPareto As List(Of ParetoRow) = TryCast(Session("ParetoTable"), List(Of ParetoRow))
            If cachedPareto IsNot Nothing AndAlso cachedPareto.Count > 0 Then
                rptTopFailures.DataSource = cachedPareto : rptTopFailures.DataBind()
                lblParetoCount.Text = If(TryCast(Session("ParetoCountText"), String), "")
                pnlParetoSection.Visible = True
            End If
        End If
    End Sub

    Private Sub LoadLines()
        Using c As New SqlConnection(CONN_DB)
            c.Open()
            Dim dr = New SqlCommand("SELECT DISTINCT LineName FROM [dbo].[MasterStation] WHERE IsActive=1 ORDER BY LineName", c).ExecuteReader()
            ddlLine.Items.Clear()
            ddlLine.Items.Add(New Web.UI.WebControls.ListItem("-- Line --", ""))
            While dr.Read() : ddlLine.Items.Add(dr(0).ToString()) : End While
        End Using
    End Sub

    Private Sub LoadStations()
        Using c As New SqlConnection(CONN_DB)
            c.Open()
            Dim sql = "SELECT StationDesc, StationNo FROM [dbo].[MasterStation] WHERE IsActive=1 AND StationNo IS NOT NULL"
            If ddlLine.SelectedValue <> "" Then sql &= " AND LineName=@l"
            sql &= " ORDER BY StationDesc"
            Dim cmd As New SqlCommand(sql, c)
            If ddlLine.SelectedValue <> "" Then cmd.Parameters.AddWithValue("@l", ddlLine.SelectedValue)
            Dim dr = cmd.ExecuteReader()
            ddlStation.Items.Clear()
            ddlStation.Items.Add(New Web.UI.WebControls.ListItem("-- Station --", ""))
            While dr.Read()
                ddlStation.Items.Add(New Web.UI.WebControls.ListItem(dr("StationDesc").ToString(), dr("StationNo").ToString()))
            End While
        End Using
    End Sub

    Protected Sub ddlLine_Changed(sender As Object, e As EventArgs)
        LoadStations() : pnlResult.Visible = False : pnlKPI.Visible = False
    End Sub
#End Region

#Region "Get Data"
    Protected Sub btnGet_Click(sender As Object, e As EventArgs)
        Server.ScriptTimeout = 300
        If ddlStation.SelectedValue = "" Then ShowStatus("Please select a station first.", "er") : Return
        Session("UL_Stn") = ddlStation.SelectedValue
        Session("UL_StnDesc") = ddlStation.SelectedItem.Text
        Session("UL_From") = txtFrom.Value & " " & If(txtFromTime.Value = "", "00:00:00", txtFromTime.Value)
        Session("UL_To") = txtTo.Value & " " & If(txtToTime.Value = "", "23:59:59", txtToTime.Value)
        Session("UL_State") = ddlState.SelectedValue
        Session("UL_First") = chkFirstOnly.Checked
        Session("UL_Offset") = 0
        Session("UL_SNList") = Nothing
        Session("UL_WOList") = Nothing
        pnlTopFailures.Visible = False

        Dim itac As iTAC = GetITAC(ddlStation.SelectedValue)
        If itac Is Nothing Then Return
        LoadData(0, True, itac)
        LoadKPI(itac)
    End Sub

    Protected Sub btnMore_Click(sender As Object, e As EventArgs)
        Server.ScriptTimeout = 300
        pnlTopFailures.Visible = False
        Dim itac As iTAC = GetITAC(Session("UL_Stn").ToString())
        If itac Is Nothing Then Return
        LoadData(CInt(If(Session("UL_Offset"), 0)), False, itac)
    End Sub

    Private Sub LoadData(offset As Integer, freshLoad As Boolean, itac As iTAC)
        Dim stn As String = Session("UL_Stn").ToString()
        Dim firstOnly As Boolean = CBool(Session("UL_First"))

        Dim snList As List(Of String)
        Dim snWOs As List(Of String)

        If freshLoad OrElse Session("UL_SNList") Is Nothing Then
            Dim dtFrom As DateTime = DateTime.Parse(Session("UL_From").ToString())
            Dim dtTo As DateTime = DateTime.Parse(Session("UL_To").ToString())
            Dim state As Integer = CInt(Session("UL_State"))

            Dim wos As New List(Of String)()
            If Not itac.GetWOsForStation(stn, dtFrom, dtTo, wos) Then
                ShowStatus("Failed to get work orders: " & itac.LastErrorMessage, "er") : Return
            End If
            If wos.Count = 0 Then ShowStatus("No work orders found.", "inf") : pnlResult.Visible = False : Return

            snList = New List(Of String)()
            snWOs = New List(Of String)()
            If Not itac.GetSNListForWOs(wos, stn, state, snList, snWOs) Then
                ShowStatus("Failed to get serial numbers: " & itac.LastErrorMessage, "er") : Return
            End If
            If snList.Count = 0 Then ShowStatus("No serial numbers found.", "inf") : pnlResult.Visible = False : Return

            Session("UL_SNList") = snList
            Session("UL_WOList") = snWOs
            ShowStatus(wos.Count & " WO | " & snList.Count & " SN — loading page 1...", "inf")
        Else
            snList = CType(Session("UL_SNList"), List(Of String))
            snWOs = CType(Session("UL_WOList"), List(Of String))
        End If

        Dim pageSN = snList.Skip(offset).Take(PAGE_SIZE).ToList()
        Dim pageWO = snWOs.Skip(offset).Take(PAGE_SIZE).ToList()
        Dim rows As New List(Of UnitRow)()
        Dim failCount As Integer = 0

        For i As Integer = 0 To pageSN.Count - 1
            Dim bookings As New List(Of iTAC.BookingRow)()
            If Not itac.GetBookingsForStation(pageSN(i), stn, firstOnly, bookings) Then
                failCount += 1
                Continue For
            End If
            For Each b In bookings
                rows.Add(New UnitRow With {
                    .SerialNumber = pageSN(i), .WorkOrder = pageWO(i),
                    .StationNo = b.StationNo, .StationDesc = b.StationDesc,
                    .PartNumber = b.PartNumber, .PartDesc = b.PartDesc,
                    .CustomerPartNumber = b.CustomerPartNumber,
                    .CreatedOn = b.LastReportDate,
                    .State = b.State, .CycleTime = b.CycleTime})
            Next
        Next

        Dim cached As List(Of UnitRow) = TryCast(Session("UL_Rows"), List(Of UnitRow))
        If offset = 0 OrElse cached Is Nothing Then cached = New List(Of UnitRow)()
        cached.AddRange(rows)
        Session("UL_Rows") = cached
        rptList.DataSource = cached : rptList.DataBind()

        Session("UL_Offset") = offset + PAGE_SIZE
        lblCount.Text = cached.Count & " records loaded | SN " & (offset + 1) & "–" & (offset + pageSN.Count) & " of " & snList.Count
        btnMore.Visible = (offset + PAGE_SIZE) < snList.Count
        pnlDetail.Visible = False : pnlResult.Visible = True
        If failCount > 0 Then
            ShowStatus("OK — " & snList.Count & " SN total. (" & failCount & " SN failed to fetch, try Load More again)", "er")
        Else
            ShowStatus("OK — " & snList.Count & " SN total.", "ok")
        End If
    End Sub

    ''' Fetch FPY/Yield for the current filter (Station + date range) and show KPI card
    Private Sub LoadKPI(itac As iTAC)
        Dim stn As String = Session("UL_Stn").ToString()
        Dim dtFrom As DateTime = DateTime.Parse(Session("UL_From").ToString())
        Dim dtTo As DateTime = DateTime.Parse(Session("UL_To").ToString())

        Dim fpy As String = "" : Dim yld As String = "" : Dim chunkInfo As String = ""
        If itac.GET_FPY(dtFrom, dtTo, stn, fpy, yld, chunkInfo) Then
            lblFPY.Text = fpy
            lblYield.Text = yld
            pnlKPI.Visible = True
        Else
            pnlKPI.Visible = False
            ShowStatus(lblStatus.Text & " | KPI failed: [" & itac.LastErrorCode & "] " & itac.LastErrorMessage, "er")
        End If
    End Sub
#End Region

#Region "Top Failure"
    Protected Sub btnTopFailure_Click(sender As Object, e As EventArgs)
        Server.ScriptTimeout = 300
        pnlDetail.Visible = False
        If pnlTopFailures.Visible Then
            pnlTopFailures.Visible = False
            Return
        End If

        Dim stn As String = Session("UL_Stn").ToString()
        Dim dtFrom As DateTime = DateTime.Parse(Session("UL_From").ToString())
        Dim dtTo As DateTime = DateTime.Parse(Session("UL_To").ToString())

        Dim itac As iTAC = GetITAC(stn)
        If itac Is Nothing Then Return

        ' Daily trend
        Dim dailyList As List(Of iTAC.DailyFPYData) = Nothing
        Dim chunkInfo As String = ""
        If itac.GET_FPY_Daily(dtFrom, dtTo, stn, dailyList, chunkInfo) Then
            BuildTrendData(dailyList)
        Else
            ShowStatus("FPY trend failed: " & itac.LastErrorMessage, "er")
        End If

        ' Pareto
        Dim topFailures As New List(Of iTAC.TopFailureRecord)()
        If Not itac.GET_TopFailures(stn, dtFrom, dtTo, topFailures) Then
            ShowStatus("Top Failures failed: " & itac.LastErrorMessage, "er") : Return
        End If
        BuildParetoData(topFailures)

        pnlTopFailures.Visible = True
    End Sub

    Private Sub BuildTrendData(dailyList As List(Of iTAC.DailyFPYData))
        Dim ser As New JavaScriptSerializer()
        Dim labels As New List(Of String)()
        Dim fpyArr As New List(Of Object)()
        Dim yldArr As New List(Of Object)()
        Dim hasDataArr As New List(Of Boolean)()
        Dim fpySum As Double = 0, yldSum As Double = 0, cnt As Integer = 0

        For Each d In dailyList
            labels.Add(d.TanggalStr)
            If d.HasData Then
                fpyArr.Add(Math.Round(d.FPY, 2)) : yldArr.Add(Math.Round(d.Yield, 2)) : hasDataArr.Add(True)
                fpySum += d.FPY : yldSum += d.Yield : cnt += 1
            Else
                fpyArr.Add(Nothing) : yldArr.Add(Nothing) : hasDataArr.Add(False)
            End If
        Next

        TfLabelsJson = ser.Serialize(labels)
        TfFPYJson = ser.Serialize(fpyArr)
        TfYieldJson = ser.Serialize(yldArr)
        TfHasDataJson = ser.Serialize(hasDataArr)

        Session("TfLabels") = TfLabelsJson : Session("TfFPY") = TfFPYJson
        Session("TfYield") = TfYieldJson : Session("TfHasData") = TfHasDataJson
    End Sub

    Private Sub BuildParetoData(records As List(Of iTAC.TopFailureRecord))
        If records Is Nothing OrElse records.Count = 0 Then
            ParetoLabelsJson = "[]" : ParetoCountsJson = "[]" : ParetoCumPctJson = "[]"
            ParetoProductBreakdownJson = "[]"
            lblParetoCount.Text = "0 failure types"
            pnlParetoSection.Visible = False
            rptTopFailures.DataSource = Nothing : rptTopFailures.DataBind()
            Return
        End If

        Dim aggDict As New Dictionary(Of String, Tuple(Of String, Integer))()
        For Each r In records
            If Not aggDict.ContainsKey(r.FailureTypeDesc) Then
                aggDict(r.FailureTypeDesc) = Tuple.Create(r.FailureTypeCode, r.FailureCount)
            Else
                Dim ex = aggDict(r.FailureTypeDesc)
                aggDict(r.FailureTypeDesc) = Tuple.Create(ex.Item1, ex.Item2 + r.FailureCount)
            End If
        Next

        Dim sorted = aggDict.OrderByDescending(Function(kv) kv.Value.Item2).ToList()
        Dim total As Integer = sorted.Sum(Function(kv) kv.Value.Item2)

        Dim ser As New JavaScriptSerializer()
        Dim labels As New List(Of String)() : Dim counts As New List(Of Integer)()
        Dim cumPct As New List(Of Double)() : Dim tableData As New List(Of ParetoRow)()
        Dim productBreakdown As New List(Of List(Of Object))()
        Dim cumSum As Integer = 0

        For Each kv In sorted
            Dim pct As Double = Math.Round((cumSum + kv.Value.Item2) * 100.0 / total, 1)
            cumSum += kv.Value.Item2
            labels.Add(kv.Key) : counts.Add(kv.Value.Item2) : cumPct.Add(pct)
            tableData.Add(New ParetoRow With {
                .FailureTypeCode = kv.Value.Item1, .FailureTypeDesc = kv.Key,
                .TotalCount = kv.Value.Item2, .CumPct = pct})

            ' Per-product breakdown for this failure type (for Pareto bar click detail)
            Dim prodDict As New Dictionary(Of String, Integer)()
            For Each r In records.Where(Function(x) x.FailureTypeDesc = kv.Key)
                Dim pn As String = If(String.IsNullOrEmpty(r.ProductNumber), "(unknown)", r.ProductNumber)
                If prodDict.ContainsKey(pn) Then
                    prodDict(pn) += r.FailureCount
                Else
                    prodDict(pn) = r.FailureCount
                End If
            Next
            Dim prodList As New List(Of Object)()
            For Each pkv In prodDict.OrderByDescending(Function(x) x.Value)
                prodList.Add(New With {.product = pkv.Key, .qty = pkv.Value})
            Next
            productBreakdown.Add(prodList)
        Next

        ParetoLabelsJson = ser.Serialize(labels)
        ParetoCountsJson = ser.Serialize(counts)
        ParetoCumPctJson = ser.Serialize(cumPct)
        ParetoProductBreakdownJson = ser.Serialize(productBreakdown)

        rptTopFailures.DataSource = tableData : rptTopFailures.DataBind()
        lblParetoCount.Text = sorted.Count & " failure types | total: " & total & " occurrences"
        pnlParetoSection.Visible = True

        Session("ParetoTable") = tableData
        Session("ParetoCountText") = lblParetoCount.Text
        Session("ParetoLabels") = ParetoLabelsJson
        Session("ParetoCounts") = ParetoCountsJson
        Session("ParetoCumPct") = ParetoCumPctJson
        Session("ParetoProductBreakdown") = ParetoProductBreakdownJson
    End Sub
#End Region

#Region "Detail"
    Protected Sub rptList_ItemCommand(source As Object, e As Web.UI.WebControls.RepeaterCommandEventArgs)
        If e.CommandName <> "Detail" Then Return
        pnlTopFailures.Visible = False
        Dim sn As String = e.CommandArgument.ToString()
        Dim stn As String = Session("UL_Stn").ToString()
        Dim itac As iTAC = GetITAC(stn)
        If itac Is Nothing Then Return

        Dim bookings As New List(Of iTAC.BookingRow)()
        Dim failures As New List(Of iTAC.FailureRow)()
        itac.GetAllBookings(sn, stn, bookings, failures)

        lblDetailSN.Text = sn
        lblDetailPN.Text = If(bookings.Count > 0, bookings(0).PartNumber, "")
        rptDetail.DataSource = bookings : rptDetail.DataBind()
        pnlDetail.Visible = True
    End Sub

    ''' Bind the nested per-row failure repeater (client-side toggle handles show/hide)
    Protected Sub rptDetail_ItemDataBound(sender As Object, e As Web.UI.WebControls.RepeaterItemEventArgs)
        If e.Item.ItemType <> Web.UI.WebControls.ListItemType.Item AndAlso
           e.Item.ItemType <> Web.UI.WebControls.ListItemType.AlternatingItem Then Return

        Dim booking As iTAC.BookingRow = TryCast(e.Item.DataItem, iTAC.BookingRow)
        If booking Is Nothing Then Return

        Dim rptRowFail As Web.UI.WebControls.Repeater = TryCast(e.Item.FindControl("rptRowFailures"), Web.UI.WebControls.Repeater)
        If rptRowFail IsNot Nothing Then
            rptRowFail.DataSource = booking.Failures
            rptRowFail.DataBind()
        End If
    End Sub
#End Region

#Region "Export"
    Protected Sub btnExportExcel_Click(sender As Object, e As EventArgs)
        Server.ScriptTimeout = 600
        Dim stn As String = Session("UL_Stn").ToString()
        Dim firstOnly As Boolean = CBool(Session("UL_First"))
        Dim snList As List(Of String) = TryCast(Session("UL_SNList"), List(Of String))
        Dim snWOs As List(Of String) = TryCast(Session("UL_WOList"), List(Of String))
        If snList Is Nothing OrElse snList.Count = 0 Then ShowStatus("No data to export.", "er") : Return

        Dim itac As iTAC = GetITAC(stn)
        If itac Is Nothing Then Return

        Dim sb As New Text.StringBuilder()
        sb.AppendLine("Serial Number,Station No,Station,Product ID,Customer PN,Work Order,State,Cycle Time,Created On")

        For i As Integer = 0 To snList.Count - 1
            Dim bookings As New List(Of iTAC.BookingRow)()
            itac.GetBookingsForStation(snList(i), stn, firstOnly, bookings)
            For Each b In bookings
                sb.AppendLine(String.Join(",", {
                    Csv(snList(i)), Csv(b.StationNo), Csv(b.StationDesc), Csv(b.PartNumber),
                    Csv(b.CustomerPartNumber), Csv(snWOs(i)), Csv(If(b.State = "0", "Pass", "Fail")),
                    Csv(b.CycleTime), Csv(b.LastReportDate)}))
            Next
        Next

        Response.Clear()
        Response.ContentType = "text/csv"
        Response.AddHeader("Content-Disposition", "attachment; filename=UnitList_" & stn & "_" & DateTime.Now.ToString("yyyyMMddHHmmss") & ".csv")
        Response.Write(sb.ToString())
        Response.Flush()
        Response.End()
    End Sub

    Private Function Csv(val As String) As String
        If val Is Nothing Then Return ""
        If val.Contains(",") OrElse val.Contains("""") Then
            Return """" & val.Replace("""", """""") & """"
        End If
        Return val
    End Function
#End Region

#Region "Helpers"
    Private Function GetITAC(stn As String) As iTAC
        Dim itac As New iTAC()
        If Not itac.ITAC_Init() Then ShowStatus("Init failed: " & itac.LastErrorMessage, "er") : Return Nothing
        itac.Station_Number = stn
        If Not itac.ITAC_Station_Login() Then ShowStatus("Login failed: " & itac.LastErrorMessage, "er") : Return Nothing
        Return itac
    End Function

    Private Sub ShowStatus(msg As String, css As String)
        lblStatus.Text = msg
        divStatus.Attributes("class") = "sts " & css
        pnlStatus.Visible = True
        StatusToastType = css
    End Sub
#End Region

End Class