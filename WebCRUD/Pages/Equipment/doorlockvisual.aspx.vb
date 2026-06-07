Imports System.Data.SqlClient
Imports System.Text
Imports System.Web
Imports System.Text.RegularExpressions

' ════════════════════════════════════════════════════════════════
'  DoorLockVisual.aspx.vb
'  Door Lock Visual Monitor — Code-Behind  (v3 Canvas Layout)
'
'  Initial load : Page_Load → renders hfLineData JSON (server-side)
'  Live polling  : GetPanelData() WebMethod → JS calls every 5 s
'  No UpdatePanel / Timer required.
' ════════════════════════════════════════════════════════════════
Partial Public Class DoorLockVisual
    Inherits System.Web.UI.Page

    ' ── Connection string ─────────────────────────────────────
    Private ReadOnly CS As String =
        "Server=10.155.128.50;Database=DB_IIOT;User=automation;" &
        "Password=Pass1234;TrustServerCertificate=True;"

    ' ── Data model ────────────────────────────────────────────
    Private Class PanelRow
        'Public Property No As Integer
        Public Property Line As String
        Public Property Station As String
        Public Property Panel_ID As String
        Public Property Status As Integer   ' 0=CLOSED  1=OPEN
        Public Property Last_Opened As String
        Public Property Last_Closed As String
    End Class

    ' ════════════════════════════════════════════════════════════
    '  PAGE LOAD — initial server render, runs once
    ' ════════════════════════════════════════════════════════════
    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load
        If Session("Username") Is Nothing AndAlso Session("user_id") Is Nothing Then
            Response.Redirect("~/Pages/Auth/login.aspx")
            Return
        End If
        LoadAndRender()
    End Sub

    Private Sub LoadAndRender()
        Try
            Dim allData = GetAllData()
            Dim grouped = GetGroupedByLine(allData)
            Dim openPanels = allData.Where(Function(r) r.Status = 1).ToList()

            RenderStats(allData, openPanels)
            RenderLineData(grouped)

            litLastRefresh.Text = DateTime.Now.ToString("HH:mm:ss")
            pnlError.Visible = False

        Catch ex As SqlException
            ShowError("Database error " & ex.Number & ": " & ex.Message)
        Catch ex As Exception
            ShowError("Error: " & ex.Message)
        End Try
    End Sub

    Private Sub ShowError(msg As String)
        pnlError.Visible = True
        litErrMsg.Text = H(msg)
        litLastRefresh.Text = DateTime.Now.ToString("HH:mm:ss")
        litStatLines.Text = "—" : litStatPanels.Text = "—"
        litStatOpen.Text = "—" : litStatClosed.Text = "—"
        litLineCards.Text = "" : hfLineData.Value = "{}"
    End Sub

    ' ════════════════════════════════════════════════════════════
    '  GetPanelData WebMethod
    '  Called by JS (PageMethods.GetPanelData) every 5 seconds.
    '
    '  Returns JSON string:
    '  {
    '    "_t": "HH:mm:ss",
    '    "_s": { "l": lineCount, "p": panelTotal,
    '            "o": openCount, "c": closedCount },
    '    "SAFE_ID": { "line": "...", "panels": [ ... ] },
    '    ...
    '  }
    ' ════════════════════════════════════════════════════════════
    <System.Web.Services.WebMethod(EnableSession:=True)>
    Public Shared Function GetPanelData() As String
        Dim sess = HttpContext.Current.Session
        If sess("Username") Is Nothing AndAlso sess("user_id") Is Nothing Then
            Return "{""error"":""auth""}"
        End If

        Dim cs As String =
            "Server=10.155.128.50;Database=DB_IIOT;User=automation;" &
            "Password=Pass1234;TrustServerCertificate=True;"

        Try
            Dim allData = _LoadData(cs)
            Return _BuildJson(allData)
        Catch ex As SqlException
            Return "{""error"":""DB " & ex.Number & """}"
        Catch ex As Exception
            Return "{""error"":1}"
        End Try
    End Function

    ' ─────────────────────────────────────────────────────────
    '  Shared: load all panel rows
    ' ─────────────────────────────────────────────────────────
    Private Shared Function _LoadData(cs As String) As List(Of PanelRow)
        Dim result As New List(Of PanelRow)
        Using cn As New SqlConnection(cs)
            cn.Open()
            Const sql As String =
                "SELECT [Line],[Station],[Panel_ID],[Status]," &
                "       [Last_Opened],[Last_Closed] " &
                "FROM   [DB_IIOT].[dbo].[Panel_Position] " &
                "ORDER  BY [Line],[Station],[Panel_ID]"
            Using cmd As New SqlCommand(sql, cn)
                cmd.CommandTimeout = 30
                Using dr As SqlDataReader = cmd.ExecuteReader()
                    While dr.Read()
                        result.Add(New PanelRow With {
                            .Line = SafeStr(dr, "Line", "Unknown"),
                            .Station = SafeStr(dr, "Station", "-"),
                            .Panel_ID = SafeStr(dr, "Panel_ID", "-"),
                            .Status = SafeInt(dr, "Status"),
                            .Last_Opened = SafeDate(dr, "Last_Opened"),
                            .Last_Closed = SafeDate(dr, "Last_Closed")
                        })
                    End While
                End Using
            End Using
        End Using
        Return result
    End Function

    ' ─────────────────────────────────────────────────────────
    '  Shared: build polling JSON response
    ' ─────────────────────────────────────────────────────────
    Private Shared Function _BuildJson(allData As List(Of PanelRow)) As String
        Dim sb As New StringBuilder("{")

        ' — aggregate stats
        Dim lineSet As New HashSet(Of String)(StringComparer.OrdinalIgnoreCase)
        For Each r In allData : lineSet.Add(r.Line) : Next
        Dim openCnt As Integer = allData.Where(Function(r) r.Status = 1).Count()

        sb.AppendFormat("""_t"":""{0}"",", DateTime.Now.ToString("HH:mm:ss"))
        sb.AppendFormat("""_s"":{{""l"":{0},""p"":{1},""o"":{2},""c"":{3}}},",
            lineSet.Count, allData.Count, openCnt, allData.Count - openCnt)

        ' — group by line
        Dim grouped As New Dictionary(Of String, List(Of PanelRow))(StringComparer.OrdinalIgnoreCase)
        For Each r In allData
            Dim k = If(String.IsNullOrWhiteSpace(r.Line), "Unknown", r.Line)
            If Not grouped.ContainsKey(k) Then grouped(k) = New List(Of PanelRow)()
            grouped(k).Add(r)
        Next

        Dim sortedKeys As New List(Of String)(grouped.Keys)
        sortedKeys.Sort(StringComparer.OrdinalIgnoreCase)

        Dim firstLine = True
        For Each lineName In sortedKeys
            Dim panels = grouped(lineName)
            Dim safeId = Regex.Replace(lineName, "[^a-zA-Z0-9]", "_")

            If Not firstLine Then sb.Append(",")
            firstLine = False

            sb.AppendFormat("""{0}"":{{""line"":{1},""panels"":[", EJ(safeId), EJQ(lineName))
            Dim firstPanel = True
            For Each p In panels
                If Not firstPanel Then sb.Append(",")
                firstPanel = False
                sb.AppendFormat(
                    "{{""station"":{0},""id"":{1},""status"":{2}," &
                    """opened"":{3},""closed"":{4}}}",
                    EJQ(p.Station), EJQ(p.Panel_ID), p.Status,
                    EJQ(p.Last_Opened), EJQ(p.Last_Closed))
            Next
            sb.Append("]}")
        Next

        sb.Append("}")
        Return sb.ToString()
    End Function

    ' ════════════════════════════════════════════════════════════
    '  Instance helpers (Page_Load pipeline)
    ' ════════════════════════════════════════════════════════════
    Private Function GetAllData() As List(Of PanelRow)
        Return _LoadData(CS)
    End Function

    Private Function GetGroupedByLine(allData As List(Of PanelRow)) _
            As Dictionary(Of String, List(Of PanelRow))
        Dim d As New Dictionary(Of String, List(Of PanelRow))(StringComparer.OrdinalIgnoreCase)
        For Each r In allData
            Dim k = If(String.IsNullOrWhiteSpace(r.Line), "Unknown", r.Line)
            If Not d.ContainsKey(k) Then d(k) = New List(Of PanelRow)()
            d(k).Add(r)
        Next
        Return d
    End Function

    Private Sub RenderStats(allData As List(Of PanelRow), openPanels As List(Of PanelRow))
        Dim lines As New HashSet(Of String)(StringComparer.OrdinalIgnoreCase)
        For Each r In allData : lines.Add(r.Line) : Next
        Dim total = allData.Count
        litStatLines.Text = lines.Count.ToString()
        litStatPanels.Text = total.ToString()
        litStatOpen.Text = openPanels.Count.ToString()
        litStatClosed.Text = (total - openPanels.Count).ToString()
    End Sub

    ''' <summary>
    ''' Serialises all panel data into hfLineData (same shape as _BuildJson
    ''' minus the _t/_s meta keys). litLineCards is intentionally empty —
    ''' the canvas UI renders entirely via JavaScript.
    ''' </summary>
    Private Sub RenderLineData(grouped As Dictionary(Of String, List(Of PanelRow)))
        If grouped.Count = 0 Then
            hfLineData.Value = "{}"
            litLineCards.Text = ""
            Return
        End If

        Dim sb As New StringBuilder("{")
        Dim firstLine = True

        Dim sortedKeys As New List(Of String)(grouped.Keys)
        sortedKeys.Sort(StringComparer.OrdinalIgnoreCase)

        For Each lineName In sortedKeys
            Dim panels = grouped(lineName)
            Dim safeId = Regex.Replace(lineName, "[^a-zA-Z0-9]", "_")

            If Not firstLine Then sb.Append(",")
            firstLine = False

            sb.AppendFormat("""{0}"":{{""line"":{1},""panels"":[", EJ(safeId), EJQ(lineName))
            Dim firstPanel = True
            For Each p In panels
                If Not firstPanel Then sb.Append(",")
                firstPanel = False
                sb.AppendFormat(
                    "{{""station"":{0},""id"":{1},""status"":{2}," &
                    """opened"":{3},""closed"":{4}}}",
                    EJQ(p.Station), EJQ(p.Panel_ID), p.Status,
                    EJQ(p.Last_Opened), EJQ(p.Last_Closed))
            Next
            sb.Append("]}")
        Next

        sb.Append("}")
        hfLineData.Value = sb.ToString()
        litLineCards.Text = ""   ' UI is canvas-based; this literal is unused
    End Sub

    ' ════════════════════════════════════════════════════════════
    '  Safe DB readers  (Shared → usable from WebMethod)
    ' ════════════════════════════════════════════════════════════
    Private Shared Function SafeStr(dr As SqlDataReader, col As String,
                                    Optional def As String = "") As String
        Try
            If IsDBNull(dr(col)) Then Return def
            Dim s = dr(col).ToString().Trim()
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

    ' ════════════════════════════════════════════════════════════
    '  Encoding helpers  (Shared → usable from WebMethod)
    ' ════════════════════════════════════════════════════════════
    Private Shared Function H(s As String) As String
        Return If(s Is Nothing, "", HttpUtility.HtmlEncode(s))
    End Function

    Private Shared Function EJ(s As String) As String
        If s Is Nothing Then Return ""
        Return s.Replace("\", "\\").Replace("""", "\""").Replace(Chr(13), "").Replace(Chr(10), " ")
    End Function

    Private Shared Function EJQ(s As String) As String
        Return """" & EJ(If(s Is Nothing, "", s)) & """"
    End Function

End Class