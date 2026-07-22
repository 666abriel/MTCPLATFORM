Imports System.Data.SqlClient
Imports System.Linq

Public Class WOProgress
    Inherits System.Web.UI.Page

    Private Const CONN_DB As String = "Server=10.155.128.50;Database=DBRecord;User Id=automation;Password=Pass1234;TrustServerCertificate=True;Connect Timeout=30;"

    Public Class WORunningRow
        Public Property WONumber As String
        Public Property PartNumber As String
        Public Property QtyTarget As Integer
        Public Property QtyFinished As Integer
        Public Property QtyOnProgress As Integer
        Public Property QtyRemaining As Integer
        Public Property ProgressPct As Integer
        Public Property WOState As String
    End Class

    Public Class FPYStationRow
        Public Property StationNo As String
        Public Property StationDesc As String
        Public Property FPY As String
        Public Property Yield As String
    End Class

    Public Class FailedSNRow
        Public Property SerialNumber As String
        Public Property StationNo As String
        Public Property StationDesc As String
        Public Property WorkOrder As String
        Public Property CycleTime As String
        Public Property PartNumber As String
        Public Property CustomerPartNumber As String
        Public Property BookDateTime As String
    End Class

#Region "Page Load"
    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load

        If Session("Username") Is Nothing AndAlso Session("user_id") Is Nothing Then
            Response.Redirect("~/Pages/Auth/login.aspx") : Return
        End If

        If Not IsPostBack Then
            txtDate.Value = DateTime.Now.ToString("yyyy-MM-dd")
            LoadLines()
        End If
    End Sub

    Private Sub LoadLines()
        Using c As New SqlConnection(CONN_DB)
            c.Open()
            Dim dr = New SqlCommand("SELECT DISTINCT LineName FROM [dbo].[MasterStationPacking] WHERE IsActive=1 ORDER BY LineName", c).ExecuteReader()
            ddlLine.Items.Clear()
            ddlLine.Items.Add(New Web.UI.WebControls.ListItem("-- Line --", ""))
            While dr.Read() : ddlLine.Items.Add(dr(0).ToString()) : End While
        End Using
    End Sub

    Private Function GetStationsForLine(line As String) As List(Of Tuple(Of String, String))
        Dim result As New List(Of Tuple(Of String, String))()
        Using c As New SqlConnection(CONN_DB)
            c.Open()
            Dim cmd As New SqlCommand("SELECT StationNo, StationDesc FROM [dbo].[MasterStation] WHERE LineName=@l AND IsActive=1 AND StationNo IS NOT NULL", c)
            cmd.Parameters.AddWithValue("@l", line)
            Dim dr = cmd.ExecuteReader()
            While dr.Read()
                result.Add(Tuple.Create(dr("StationNo").ToString(), dr("StationDesc").ToString()))
            End While
        End Using
        Return result
    End Function

    Private Function GetPackingStation(line As String) As String
        Using c As New SqlConnection(CONN_DB)
            c.Open()
            Dim cmd As New SqlCommand("SELECT TOP 1 StationNo FROM [dbo].[MasterStationPacking] WHERE LineName=@l AND IsActive=1", c)
            cmd.Parameters.AddWithValue("@l", line)
            Dim res = cmd.ExecuteScalar()
            Return If(res Is Nothing, "", res.ToString())
        End Using
    End Function
#End Region

#Region "Get Data"
    Protected Sub btnGet_Click(sender As Object, e As EventArgs)
        Server.ScriptTimeout = 300
        pnlWORunning.Visible = False
        pnlFPY.Visible = False
        pnlFailedSN.Visible = False
        pnlDetail.Visible = False

        If ddlLine.SelectedValue = "" Then ShowStatus("Please select a line first.", "er") : Return
        If txtDate.Value = "" Then ShowStatus("Please select a date.", "er") : Return

        Dim line As String = ddlLine.SelectedValue
        Dim selDate As DateTime
        If Not DateTime.TryParse(txtDate.Value, selDate) Then ShowStatus("Invalid date.", "er") : Return
        Dim dtFrom As DateTime = selDate.Date
        Dim dtTo As DateTime = selDate.Date.AddHours(24).AddSeconds(-1)

        Session("WOP_Stations") = Nothing

        Dim stations = GetStationsForLine(line)
        If stations.Count = 0 Then ShowStatus("No active stations found for this line.", "inf") : Return
        Session("WOP_Stations") = stations

        Dim itac As New iTAC()
        If Not itac.ITAC_Init() Then ShowStatus("Init failed: " & itac.LastErrorMessage, "er") : Return
        itac.Station_Number = stations(0).Item1
        If Not itac.ITAC_Station_Login() Then ShowStatus("Login failed: " & itac.LastErrorMessage, "er") : Return

        ShowStatus("Data loaded for line " & line & " (" & selDate.ToString("yyyy-MM-dd") & ").", "ok")

        Dim runningWOs As List(Of iTAC.ProductQtyRecord) = LoadRunningWOSection(line, dtFrom, dtTo)
        LoadFPYSection(itac, stations, line, dtFrom, dtTo)
        LoadFailedSNSection(stations, runningWOs, dtFrom, dtTo)
    End Sub

    ''' trGetProductQuantity requires the session to be logged into the exact station being queried.
    Private Function GetProductQtyForStation(stn As String, dtFrom As DateTime, dtTo As DateTime,
                                              ByRef records As List(Of iTAC.ProductQtyRecord),
                                              ByRef errMsg As String) As Boolean
        records = New List(Of iTAC.ProductQtyRecord)()
        Dim itacLocal As New iTAC()
        Try
            If Not itacLocal.ITAC_Init() Then errMsg = "Init: " & itacLocal.LastErrorMessage : Return False
            itacLocal.Station_Number = stn
            If Not itacLocal.ITAC_Station_Login() Then
                errMsg = "Login [" & itacLocal.LastErrorCode & "]: " & itacLocal.LastErrorMessage
                Return False
            End If
            If Not itacLocal.GET_ProductQuantity(stn, dtFrom, dtTo, records) Then
                errMsg = itacLocal.LastErrorMessage
                Return False
            End If
            Return True
        Finally
            itacLocal.ITAC_Logout()
        End Try
    End Function

    Private Function GetWOStateQtyForStation(stn As String, woNumber As String, dtFrom As DateTime,
                                              ByRef state As String, ByRef qty As Integer) As Boolean
        state = "" : qty = 0
        Dim itacLocal As New iTAC()
        Try
            If Not itacLocal.ITAC_Init() Then Return False
            itacLocal.Station_Number = stn
            If Not itacLocal.ITAC_Station_Login() Then Return False
            Return itacLocal.GetWorkOrderInfo(stn, woNumber, dtFrom, state, qty)
        Finally
            itacLocal.ITAC_Logout()
        End Try
    End Function

    Private Function LoadRunningWOSection(line As String, dtFrom As DateTime, dtTo As DateTime) As List(Of iTAC.ProductQtyRecord)
        Dim packingStn As String = GetPackingStation(line)
        If packingStn = "" Then
            ShowStatus(lblStatus.Text & " | No packing station configured for this line.", "inf")
            Return New List(Of iTAC.ProductQtyRecord)()
        End If

        Dim packingRecords As New List(Of iTAC.ProductQtyRecord)()
        Dim errMsg As String = ""
        If Not GetProductQtyForStation(packingStn, dtFrom, dtTo, packingRecords, errMsg) Then
            ShowStatus(lblStatus.Text & " | Get running WO failed: " & errMsg, "er")
            Return New List(Of iTAC.ProductQtyRecord)()
        End If

        Dim runningList = packingRecords.
            Where(Function(r) r.WorkorderState = "S").
            ToList()

        If runningList.Count = 0 Then
            ShowStatus(lblStatus.Text & " | No running WO found for this date.", "inf")
            Return New List(Of iTAC.ProductQtyRecord)()
        End If

        Dim rows As New List(Of WORunningRow)()
        For Each wo In runningList
            Dim target As Integer = wo.QtyWOTotal
            Dim woState As String = wo.WorkorderState
            Dim confirmedState As String = "", confirmedQty As Integer = 0
            If GetWOStateQtyForStation(packingStn, wo.WorkorderNumber, dtFrom, confirmedState, confirmedQty) Then
                If confirmedQty > 0 Then target = confirmedQty
                If confirmedState <> "" Then woState = confirmedState
            End If

            Dim remaining As Integer = target - wo.QtyWOFinished
            Dim onProgress As Integer = wo.QtyWOStarted - wo.QtyWOFinished
            Dim pct As Integer = 0
            If target > 0 Then pct = CInt(wo.QtyWOFinished * 100.0 / target)
            rows.Add(New WORunningRow With {
                .WONumber = wo.WorkorderNumber, .PartNumber = wo.PartNumber,
                .QtyTarget = target, .QtyFinished = wo.QtyWOFinished,
                .QtyOnProgress = onProgress, .QtyRemaining = remaining, .ProgressPct = pct,
                .WOState = If(remaining <= 0 OrElse woState = "E", "Complete", "Running")})
        Next

        rptWORunning.DataSource = rows : rptWORunning.DataBind()
        pnlWORunning.Visible = True
        Return runningList
    End Function

    Private Sub LoadFPYSection(itac As iTAC, stations As List(Of Tuple(Of String, String)), line As String, dtFrom As DateTime, dtTo As DateTime)
        Dim rows As New List(Of FPYStationRow)()
        Dim lastErr As String = ""
        Dim failCount As Integer = 0
        For Each st In stations
            Dim fpy As String = "", yld As String = "", chunkInfo As String = ""
            If itac.GET_FPY(dtFrom, dtTo, st.Item1, fpy, yld, chunkInfo) Then
                rows.Add(New FPYStationRow With {.StationNo = st.Item1, .StationDesc = st.Item2, .FPY = fpy, .Yield = yld})
            Else
                failCount += 1
                lastErr = "[" & itac.LastErrorCode & "] " & itac.LastErrorMessage
            End If
        Next
        lblLineName.Text = line
        rptFPY.DataSource = rows : rptFPY.DataBind()
        pnlFPY.Visible = rows.Count > 0
        If rows.Count = 0 AndAlso failCount > 0 Then
            ShowStatus(lblStatus.Text & " | FPY failed for all " & failCount & " station(s): " & lastErr, "er")
        End If
    End Sub

    ''' trGetSerialNumberForWorkOrderAndWorkstep also appears station-scoped; use dedicated login per station.
    ''' Also fetches booking detail (cycle time, part number, customer PN, datetime) for each failed SN
    ''' within the same session.
    Private Function GetFailedSNDetailsForStation(stn As String, stnDesc As String, wos As List(Of String),
                                                   ByRef rows As List(Of FailedSNRow)) As Boolean
        rows = New List(Of FailedSNRow)()
        Dim itacLocal As New iTAC()
        Try
            If Not itacLocal.ITAC_Init() Then Return False
            itacLocal.Station_Number = stn
            If Not itacLocal.ITAC_Station_Login() Then Return False

            Dim snList As New List(Of String)()
            Dim snWOs As New List(Of String)()
            If Not itacLocal.GetSNListForWOs(wos, stn, 1, snList, snWOs) Then Return False ' state=1 -> Fail

            For i As Integer = 0 To snList.Count - 1
                Dim sn As String = snList(i)
                Dim bookings As New List(Of iTAC.BookingRow)()
                Dim row As New FailedSNRow With {
                    .SerialNumber = sn, .StationNo = stn, .StationDesc = stnDesc, .WorkOrder = snWOs(i)}

                If itacLocal.GetBookingsForStation(sn, stn, True, bookings) AndAlso bookings.Count > 0 Then
                    ' GetSNListForWOs' state filter appears to reflect the SN's latest/global state,
                    ' not the state specifically at this station — verify against the actual booking.
                    If bookings(0).State = "0" Then Continue For

                    row.CycleTime = bookings(0).CycleTime
                    row.PartNumber = bookings(0).PartNumber
                    row.CustomerPartNumber = bookings(0).CustomerPartNumber
                    row.BookDateTime = bookings(0).LastReportDate
                Else
                    Continue For
                End If
                rows.Add(row)
            Next
            Return True
        Finally
            itacLocal.ITAC_Logout()
        End Try
    End Function

    Private Sub LoadFailedSNSection(stations As List(Of Tuple(Of String, String)), runningWOs As List(Of iTAC.ProductQtyRecord), dtFrom As DateTime, dtTo As DateTime)
        If runningWOs Is Nothing OrElse runningWOs.Count = 0 Then Return

        Dim woNumbers = runningWOs.Select(Function(w) w.WorkorderNumber).Distinct().ToList()
        Dim allRows As New List(Of FailedSNRow)()

        For Each st In stations
            Dim stRows As New List(Of FailedSNRow)()
            If GetFailedSNDetailsForStation(st.Item1, st.Item2, woNumbers, stRows) Then
                allRows.AddRange(stRows)
            End If
        Next

        rptFailedSN.DataSource = allRows : rptFailedSN.DataBind()
        lblFailedCount.Text = allRows.Count & " unit(s)"
        pnlFailedSN.Visible = allRows.Count > 0
    End Sub
#End Region

#Region "Failure Detail"
    Protected Sub rptFailedSN_ItemCommand(source As Object, e As Web.UI.WebControls.RepeaterCommandEventArgs)
        If e.CommandName <> "Detail" Then Return
        Dim parts = e.CommandArgument.ToString().Split("|"c)
        Dim sn As String = parts(0)
        Dim stn As String = parts(1)

        Dim itacLocal As New iTAC()
        Try
            If Not itacLocal.ITAC_Init() Then ShowStatus("Init failed: " & itacLocal.LastErrorMessage, "er") : Return
            itacLocal.Station_Number = stn
            If Not itacLocal.ITAC_Station_Login() Then ShowStatus("Login failed: " & itacLocal.LastErrorMessage, "er") : Return

            Dim bookings As New List(Of iTAC.BookingRow)()
            Dim failures As New List(Of iTAC.FailureRow)()
            itacLocal.GetAllBookings(sn, stn, bookings, failures)

            Dim matchedFailures = bookings.
                Where(Function(b) b.StationNo = stn AndAlso b.State <> "0").
                SelectMany(Function(b) b.Failures).
                ToList()
            If matchedFailures.Count = 0 Then matchedFailures = failures

            lblDetailSN.Text = sn
            rptFailDetail.DataSource = matchedFailures : rptFailDetail.DataBind()
            pnlDetail.Visible = True
        Finally
            itacLocal.ITAC_Logout()
        End Try

        ' Re-render previous sections so the page doesn't collapse on postback
        RebindPreviousState()
    End Sub

    Private Sub RebindPreviousState()
        Dim stations As List(Of Tuple(Of String, String)) = TryCast(Session("WOP_Stations"), List(Of Tuple(Of String, String)))
        If stations Is Nothing OrElse ddlLine.SelectedValue = "" OrElse txtDate.Value = "" Then Return
        Dim selDate As DateTime
        If Not DateTime.TryParse(txtDate.Value, selDate) Then Return
        Dim dtFrom As DateTime = selDate.Date
        Dim dtTo As DateTime = selDate.Date.AddHours(24).AddSeconds(-1)

        Dim itac As New iTAC()
        If Not itac.ITAC_Init() Then Return
        itac.Station_Number = stations(0).Item1
        If Not itac.ITAC_Station_Login() Then Return

        Dim runningWOs = LoadRunningWOSection(ddlLine.SelectedValue, dtFrom, dtTo)
        LoadFPYSection(itac, stations, ddlLine.SelectedValue, dtFrom, dtTo)
        LoadFailedSNSection(stations, runningWOs, dtFrom, dtTo)
    End Sub
#End Region

#Region "Helpers"
    Protected Function GetThresholdClass(val As Object) As String
        Dim v As Double
        If Not Double.TryParse(val.ToString(), v) Then Return "fpy-bad"
        If v >= 97 Then Return "fpy-good"
        If v >= 95 Then Return "fpy-warn"
        Return "fpy-bad"
    End Function

    Protected Function GetThresholdBarClass(val As Object) As String
        Dim v As Double
        If Not Double.TryParse(val.ToString(), v) Then Return "fpy-bar-bad"
        If v >= 97 Then Return "fpy-bar-good"
        If v >= 95 Then Return "fpy-bar-warn"
        Return "fpy-bar-bad"
    End Function

    Private Sub ShowStatus(msg As String, css As String)
        lblStatus.Text = msg
        Dim cls As String = If(css = "er", "err", css)
        divStatus.Attributes("class") = "status-banner status-" & cls & "-banner"
        pnlStatus.Visible = True
    End Sub
#End Region

End Class