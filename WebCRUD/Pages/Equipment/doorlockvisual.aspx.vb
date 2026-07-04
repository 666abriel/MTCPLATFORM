Imports System.Data.SqlClient
Imports System.Text
Imports System.Web
Imports System.Collections.Generic

Partial Public Class DoorLockVisual
    Inherits System.Web.UI.Page

    Private ReadOnly CS As String =
        "Server=10.155.128.50;Database=DB_IIOT;User=automation;" &
        "Password=Pass1234;TrustServerCertificate=True;"

    Private Class PanelRow
        Public Property Line As String
        Public Property Station As String
        Public Property Panel_ID As String
        Public Property Status As Integer
        Public Property Last_Opened As String
        Public Property Last_Closed As String
        Public Property Plant As String
        Public Property Floor As String
    End Class

    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load
        If Session("Username") Is Nothing AndAlso Session("user_id") Is Nothing Then
            Response.Redirect("~/Pages/Auth/login.aspx")
            Return
        End If
        If IsPostBack Then
            If Request.Form("__EVENTTARGET") = "btnApplyServer" Then DoApply()
        Else
            Dim lastPlant As String = TryCast(Session("DLV_Plant"), String)
            Dim lastFloor As String = TryCast(Session("DLV_Floor"), String)
            ' Default to PEL/Drive if no prior session
            If String.IsNullOrEmpty(lastPlant) Then lastPlant = "PEL"
            If String.IsNullOrEmpty(lastFloor) Then lastFloor = "Drive"
            hfPlant.Value = lastPlant
            hfFloor.Value = lastFloor
            DoApply()
        End If
    End Sub

    Private Sub DoApply()
        Dim plant As String = hfPlant.Value.Trim()
        Dim floor As String = hfFloor.Value.Trim()
        If String.IsNullOrEmpty(plant) OrElse String.IsNullOrEmpty(floor) Then Return

        Session("DLV_Plant") = plant
        Session("DLV_Floor") = floor

        Try
            Dim allData As List(Of PanelRow) = GetAllData(plant, floor)
            Dim grouped As Dictionary(Of String, List(Of PanelRow)) = GroupByLine(allData)

            Dim lineSet As New HashSet(Of String)(StringComparer.OrdinalIgnoreCase)
            For Each r As PanelRow In allData : lineSet.Add(r.Line) : Next
            Dim openCnt As Integer = 0
            For Each r As PanelRow In allData
                If r.Status = 1 Then openCnt += 1
            Next

            litStatLines.Text = lineSet.Count.ToString()
                litStatPanels.Text = allData.Count.ToString()
                litStatOpen.Text = openCnt.ToString()
                litStatClosed.Text = (allData.Count - openCnt).ToString()

                hfLineData.Value = BuildPanelJson(grouped)

                Dim mapData As MapData = MapHelper.GetMapData(plant, floor)
                Dim imgUrl As String = ""
                If mapData.HasImage Then
                    imgUrl = ResolveUrl("~/Handlers/MapImage.ashx") &
                        "?plant=" & Uri.EscapeDataString(plant) &
                        "&floor=" & Uri.EscapeDataString(floor) &
                        "&t=" & DateTime.Now.Ticks.ToString()
                End If
                Dim mapLinesJson As String = BuildMapLinesJson(mapData.Lines)

                litInitScript.Text =
                    "<script>dlvInit(" &
                    If(mapData.HasImage, "true", "false") & "," &
                    "'" & HttpUtility.JavaScriptStringEncode(imgUrl) & "'," &
                    "'" & HttpUtility.JavaScriptStringEncode(mapLinesJson) & "'," &
                    "'" & HttpUtility.JavaScriptStringEncode(plant) & "'," &
                    "'" & HttpUtility.JavaScriptStringEncode(floor) & "');</script>"

                pnlError.Visible = False

        Catch ex As SqlException
            ShowError("Database error " & ex.Number & ": " & ex.Message)
        Catch ex As Exception
            ShowError("Error: " & ex.Message)
        End Try
    End Sub

    <System.Web.Services.WebMethod(EnableSession:=True)>
    Public Shared Function GetPanelData(plant As String, floor As String) As String
        Dim sess As System.Web.SessionState.HttpSessionState = HttpContext.Current.Session
        If sess("Username") Is Nothing AndAlso sess("user_id") Is Nothing Then
            Return "{""error"":""auth""}"
        End If
        Dim cs As String =
            "Server=10.155.128.50;Database=DB_IIOT;User=automation;" &
            "Password=Pass1234;TrustServerCertificate=True;"
        Try
            Dim rows As List(Of PanelRow) = LoadData(cs, plant, floor)
            Return BuildPollingJson(rows)
        Catch ex As SqlException
            Return "{""error"":""DB " & ex.Number & """}"
        Catch ex As Exception
            Return "{""error"":1}"
        End Try
    End Function

    Private Function GetAllData(plant As String, floor As String) As List(Of PanelRow)
        Return LoadData(CS, plant, floor)
    End Function

    Private Shared Function LoadData(cs As String, plant As String, floor As String) As List(Of PanelRow)
        Dim result As New List(Of PanelRow)()
        Using cn As New SqlConnection(cs)
            cn.Open()
            Dim sql As String =
                "SELECT [Line],[Station],[Panel_ID],[Status],[Last_Opened],[Last_Closed],[Plant],[Floor] " &
                "FROM [DB_IIOT].[dbo].[Panel_Position] "
            If Not String.IsNullOrEmpty(plant) AndAlso Not String.IsNullOrEmpty(floor) Then
                sql &= "WHERE [Plant]=@p AND [Floor]=@f "
            End If
            sql &= "ORDER BY [Line],[Station],[Panel_ID]"
            Using cmd As New SqlCommand(sql, cn)
                cmd.CommandTimeout = 30
                If Not String.IsNullOrEmpty(plant) AndAlso Not String.IsNullOrEmpty(floor) Then
                    cmd.Parameters.AddWithValue("@p", plant)
                    cmd.Parameters.AddWithValue("@f", floor)
                End If
                Using dr As SqlDataReader = cmd.ExecuteReader()
                    While dr.Read()
                        Dim row As New PanelRow()
                        row.Line = SafeStr(dr, "Line", "Unknown")
                        row.Station = SafeStr(dr, "Station", "-")
                        row.Panel_ID = SafeStr(dr, "Panel_ID", "-")
                        row.Status = SafeInt(dr, "Status")
                        row.Last_Opened = SafeDate(dr, "Last_Opened")
                        row.Last_Closed = SafeDate(dr, "Last_Closed")
                        row.Plant = SafeStr(dr, "Plant", "")
                        row.Floor = SafeStr(dr, "Floor", "")
                        result.Add(row)
                    End While
                End Using
            End Using
        End Using
        Return result
    End Function

    Private Function GroupByLine(allData As List(Of PanelRow)) As Dictionary(Of String, List(Of PanelRow))
        Dim d As New Dictionary(Of String, List(Of PanelRow))(StringComparer.OrdinalIgnoreCase)
        For Each r As PanelRow In allData
            Dim k As String = If(String.IsNullOrWhiteSpace(r.Line), "Unknown", r.Line)
            If Not d.ContainsKey(k) Then d(k) = New List(Of PanelRow)()
            d(k).Add(r)
        Next
        Return d
    End Function

    Private Function BuildPanelJson(grouped As Dictionary(Of String, List(Of PanelRow))) As String
        Dim sb As New StringBuilder("{")
        Dim keys As New List(Of String)(grouped.Keys)
        keys.Sort(StringComparer.OrdinalIgnoreCase)
        Dim first As Boolean = True
        For Each k As String In keys
            If Not first Then sb.Append(",")
            first = False
            sb.AppendFormat("""{0}"":{{""line"":{1},""panels"":[", EJ(k), EJQ(k))
            Dim fp As Boolean = True
            For Each p As PanelRow In grouped(k)
                If Not fp Then sb.Append(",")
                fp = False
                sb.AppendFormat("{{""station"":{0},""panel_id"":{1},""status"":{2},""opened"":{3},""closed"":{4}}}",
                    EJQ(p.Station), EJQ(p.Panel_ID), p.Status,
                    EJQ(p.Last_Opened), EJQ(p.Last_Closed))
            Next
            sb.Append("]}")
        Next
        sb.Append("}")
        Return sb.ToString()
    End Function

    Private Shared Function BuildPollingJson(rows As List(Of PanelRow)) As String
        Dim grouped As New Dictionary(Of String, List(Of PanelRow))(StringComparer.OrdinalIgnoreCase)
        For Each r As PanelRow In rows
            Dim k As String = If(String.IsNullOrWhiteSpace(r.Line), "Unknown", r.Line)
            If Not grouped.ContainsKey(k) Then grouped(k) = New List(Of PanelRow)()
            grouped(k).Add(r)
        Next
        Dim lineSet As New HashSet(Of String)(StringComparer.OrdinalIgnoreCase)
        For Each r As PanelRow In rows : lineSet.Add(r.Line) : Next
        Dim openCnt As Integer = 0
        For Each r As PanelRow In rows
            If r.Status = 1 Then openCnt += 1
        Next

        Dim sb As New StringBuilder("{")
            sb.AppendFormat("""_t"":""{0}"",""_s"":{{""l"":{1},""p"":{2},""o"":{3},""c"":{4}}},",
                DateTime.Now.ToString("HH:mm:ss"), lineSet.Count, rows.Count, openCnt, rows.Count - openCnt)

            Dim keys As New List(Of String)(grouped.Keys)
            keys.Sort(StringComparer.OrdinalIgnoreCase)
            Dim first As Boolean = True
            For Each k As String In keys
                If Not first Then sb.Append(",")
                first = False
                sb.AppendFormat("""{0}"":{{""line"":{1},""panels"":[", EJ(k), EJQ(k))
                Dim fp As Boolean = True
                For Each p As PanelRow In grouped(k)
                    If Not fp Then sb.Append(",")
                    fp = False
                    sb.AppendFormat("{{""station"":{0},""panel_id"":{1},""status"":{2},""opened"":{3},""closed"":{4}}}",
                        EJQ(p.Station), EJQ(p.Panel_ID), p.Status,
                        EJQ(p.Last_Opened), EJQ(p.Last_Closed))
                Next
                sb.Append("]}")
            Next
            sb.Append("}")
            Return sb.ToString()
    End Function

    Private Function BuildMapLinesJson(lines As List(Of MapLine)) As String
        Dim sb As New StringBuilder("[")
        Dim first As Boolean = True
        For Each L As MapLine In lines
            If Not first Then sb.Append(",")
            first = False
            sb.AppendFormat("{{""id"":{0},""name"":""{1}"",""x"":{2},""y"":{3},""color"":""{4}""}}",
                L.ID,
                HttpUtility.JavaScriptStringEncode(L.LineName),
                L.PosX.ToString("F4", System.Globalization.CultureInfo.InvariantCulture),
                L.PosY.ToString("F4", System.Globalization.CultureInfo.InvariantCulture),
                HttpUtility.JavaScriptStringEncode(
                    If(String.IsNullOrEmpty(L.LabelColor), "default", L.LabelColor)))
        Next
        sb.Append("]")
        Return sb.ToString()
    End Function

    Private Sub ShowError(msg As String)
        pnlError.Visible = True
        litErrMsg.Text = HttpUtility.HtmlEncode(msg)
    End Sub

    Private Shared Function SafeStr(dr As SqlDataReader, col As String,
                                    Optional def As String = "") As String
        Try
            If IsDBNull(dr(col)) Then Return def
            Dim s As String = dr(col).ToString().Trim()
            Return If(String.IsNullOrEmpty(s), def, s)
        Catch : Return def : End Try
    End Function

    Private Shared Function SafeInt(dr As SqlDataReader, col As String,
                                    Optional def As Integer = 0) As Integer
        Try
            If IsDBNull(dr(col)) Then Return def
            Dim n As Integer
            Return If(Integer.TryParse(dr(col).ToString(), n), n, def)
        Catch : Return def : End Try
    End Function

    Private Shared Function SafeDate(dr As SqlDataReader, col As String) As String
        Try
            If IsDBNull(dr(col)) Then Return "-"
            Return CDate(dr(col)).ToString("dd/MM/yyyy HH:mm:ss")
        Catch : Return "-" : End Try
    End Function

    Private Shared Function EJ(s As String) As String
        If s Is Nothing Then Return ""
        Return s.Replace("\", "\\").Replace("""", "\""").
               Replace(Chr(13), "").Replace(Chr(10), " ")
    End Function

    Private Shared Function EJQ(s As String) As String
        Return """" & EJ(If(s Is Nothing, "", s)) & """"
    End Function

End Class