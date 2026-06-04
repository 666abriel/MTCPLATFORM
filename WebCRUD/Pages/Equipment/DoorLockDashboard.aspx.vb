Imports System.Data.SqlClient
Imports System.Text
Imports System.Web

' ════════════════════════════════════════════════════════════════
'  DoorLockDashboard.aspx.vb  (v2)
'  Door Lock Panel Monitor — Code-Behind
'  Database : DB_IIOT
'  Table    : dbo.Panel_Position
'  Status   : 0 = CLOSED  |  1 = OPEN
' ════════════════════════════════════════════════════════════════
Partial Public Class DoorLockDashboard
    Inherits System.Web.UI.Page

    ' ── Connection String ─────────────────────────────────────────
    '    Best practice: store this in Web.config <connectionStrings>
    '    and read via ConfigurationManager.ConnectionStrings("DB_IIOT")
    Private ReadOnly CS As String =
        "Server=10.155.128.50;Database=DB_IIOT;User=automation;" &
        "Password=Pass1234;TrustServerCertificate=True;"

    ' ── Data Model ────────────────────────────────────────────────
    Private Class PanelRow
        Public Property No As Integer
        Public Property Line As String
        Public Property Station As String
        Public Property Panel_ID As String
        Public Property Status As Integer   ' 0 = CLOSED, 1 = OPEN
        Public Property Last_Opened As String   ' formatted dd/MM/yyyy HH:mm:ss or "-"
        Public Property Last_Closed As String
    End Class

    ' ═════════════════════════════════════════════════════════════
    '  PAGE LOAD
    ' ═════════════════════════════════════════════════════════════
    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load
        ' Auth check — adjust session keys to your app
        If Session("Username") Is Nothing AndAlso Session("user_id") Is Nothing Then
            Response.Redirect("~/Pages/Auth/login.aspx")
            Return
        End If
        LoadAndRender()
    End Sub

    ' ═════════════════════════════════════════════════════════════
    '  TIMER TICK — fired by UpdatePanel Timer every 15 s
    ' ═════════════════════════════════════════════════════════════
    Protected Sub tmrRefresh_Tick(sender As Object, e As EventArgs) Handles tmrRefresh.Tick
        LoadAndRender()
    End Sub

    ' ═════════════════════════════════════════════════════════════
    '  LoadAndRender — main orchestrator
    '  Calls DB exactly once per request, then drives all renders.
    ' ═════════════════════════════════════════════════════════════
    Private Sub LoadAndRender()
        Try
            Dim allData As List(Of PanelRow) = GetAllData()
            Dim grouped As Dictionary(Of String, List(Of PanelRow)) = GetGroupedByLine(allData)
            Dim openPanels As List(Of PanelRow) = GetOpenPanels(allData)

            RenderStats(allData, openPanels)
            RenderLineCards(grouped)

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
        ' Clear stale content
        litStatLines.Text = "—"
        litStatPanels.Text = "—"
        litStatOpen.Text = "—"
        litStatClosed.Text = "—"
        litLineCards.Text = ""
        hfLineData.Value = "{}"
    End Sub

    ' ═════════════════════════════════════════════════════════════
    '  GetAllData()
    '  Single SQL query; returns all rows ordered Line → Station.
    '  Throws on DB failure (caller handles).
    ' ═════════════════════════════════════════════════════════════
    Private Function GetAllData() As List(Of PanelRow)
        Dim result As New List(Of PanelRow)

        Using cn As New SqlConnection(CS)
            cn.Open()
            Dim sql As String =
                "SELECT [No],[Line],[Station],[Panel_ID],[Status],[Last_Opened],[Last_Closed] " &
                "FROM [DB_IIOT].[dbo].[Panel_Position] " &
                "ORDER BY [Line],[Station],[Panel_ID]"

            Using cmd As New SqlCommand(sql, cn)
                cmd.CommandTimeout = 30
                Using dr As SqlDataReader = cmd.ExecuteReader()
                    While dr.Read()
                        result.Add(New PanelRow With {
                            .No = SafeInt(dr, "No"),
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

    ' ═════════════════════════════════════════════════════════════
    '  GetGroupedByLine()
    '  Groups flat list into Dictionary keyed by Line name.
    ' ═════════════════════════════════════════════════════════════
    Private Function GetGroupedByLine(allData As List(Of PanelRow)) _
        As Dictionary(Of String, List(Of PanelRow))

        Dim grouped As New Dictionary(Of String, List(Of PanelRow))(StringComparer.OrdinalIgnoreCase)
        For Each row As PanelRow In allData
            Dim key As String = If(String.IsNullOrWhiteSpace(row.Line), "Unknown", row.Line)
            If Not grouped.ContainsKey(key) Then grouped(key) = New List(Of PanelRow)()
            grouped(key).Add(row)
        Next
        Return grouped
    End Function

    ' ═════════════════════════════════════════════════════════════
    '  GetOpenPanels()
    '  Returns only panels with Status = 1 (OPEN).
    ' ═════════════════════════════════════════════════════════════
    Private Function GetOpenPanels(allData As List(Of PanelRow)) As List(Of PanelRow)
        Dim result As New List(Of PanelRow)
        For Each row As PanelRow In allData
            If row.Status = 1 Then result.Add(row)
        Next
        Return result
    End Function

    ' ═════════════════════════════════════════════════════════════
    '  RenderStats() — hero pills: Lines / Panels / Closed / Open
    ' ═════════════════════════════════════════════════════════════
    Private Sub RenderStats(allData As List(Of PanelRow), openPanels As List(Of PanelRow))
        Dim lines As New HashSet(Of String)(StringComparer.OrdinalIgnoreCase)
        For Each r As PanelRow In allData
            lines.Add(r.Line)
        Next

        Dim total As Integer = allData.Count
        Dim openCnt As Integer = openPanels.Count

        litStatLines.Text = lines.Count.ToString()
        litStatPanels.Text = total.ToString()
        litStatOpen.Text = openCnt.ToString()
        litStatClosed.Text = (total - openCnt).ToString()
    End Sub

    ' ═════════════════════════════════════════════════════════════
    '  RenderLineCards()
    '  Builds:
    '   (a) HTML for the responsive card grid → litLineCards
    '   (b) JSON payload for JS modals        → hfLineData
    '
    '  Each card carries data-* attributes used by the client-side
    '  filter engine:
    '    data-line    = raw line name (for display filter)
    '    data-safeid  = JS-safe ID (matches hfLineData key)
    '    data-hasopen = "1" | "0"
    '    data-search  = concatenated searchable text (line + stations + panel IDs)
    ' ═════════════════════════════════════════════════════════════
    Private Sub RenderLineCards(grouped As Dictionary(Of String, List(Of PanelRow)))
        If grouped.Count = 0 Then
            litLineCards.Text = "<div class=""dlm-no-data"">" &
                                "<i class=""bi bi-database-slash""></i>" &
                                "<p>Tidak ada data panel di database.</p></div>"
            hfLineData.Value = "{}"
            Return
        End If

        Dim cardSb As New StringBuilder()   ' HTML for the grid
        Dim jsonSb As New StringBuilder("{") ' JSON for JS modals
        Dim firstLine As Boolean = True

        ' Sort alphabetically
        Dim sortedKeys As New List(Of String)(grouped.Keys)
        sortedKeys.Sort(StringComparer.OrdinalIgnoreCase)

        For Each lineName As String In sortedKeys
            Dim panels As List(Of PanelRow) = grouped(lineName)

            ' Count open panels in this line
            Dim openCnt As Integer = 0
            For Each p As PanelRow In panels
                If p.Status = 1 Then openCnt += 1
            Next
            Dim hasOpen As Boolean = (openCnt > 0)
            Dim totalInLine As Integer = panels.Count
            Dim closedInLine As Integer = totalInLine - openCnt

            ' CSS / label helpers
            Dim cardClass As String = If(hasOpen, "dlm-line-card dlm-line-danger", "dlm-line-card dlm-line-ok")
            Dim badgeClass As String = If(hasOpen, "dlm-badge dlm-badge-danger", "dlm-badge dlm-badge-ok")
            Dim statusIcon As String = If(hasOpen, "bi-unlock-fill", "bi-lock-fill")
            Dim statusText As String = If(hasOpen, "OPEN", "ALL CLOSED")

            ' Safe JS key: alphanumeric + underscore only
            Dim safeId As String =
                System.Text.RegularExpressions.Regex.Replace(lineName, "[^a-zA-Z0-9]", "_")

            ' Build searchable text (used by data-search attribute)
            Dim searchParts As New List(Of String)()
            searchParts.Add(lineName)
            For Each p As PanelRow In panels
                searchParts.Add(p.Station)
                searchParts.Add(p.Panel_ID)
            Next
            Dim searchText As String = String.Join(" ", searchParts)

            ' ────────────────────────────────
            '  Card HTML
            ' ────────────────────────────────
            cardSb.AppendFormat(
                "<div class=""{0}"" " &
                    "onclick=""showDetail('{1}')"" tabindex=""0"" " &
                    "onkeypress=""if(event.key==='Enter')showDetail('{1}')"" " &
                    "data-line=""{2}"" data-safeid=""{1}"" " &
                    "data-hasopen=""{3}"" data-search=""{4}"">",
                cardClass, safeId,
                H(lineName),
                If(hasOpen, "1", "0"),
                H(searchText))

            ' Card header
            cardSb.AppendFormat(
                "<div class=""dlm-lc-hdr"">" &
                "  <div class=""dlm-lc-name""><i class=""bi bi-grid-3x3-gap-fill""></i>{0}</div>" &
                "  <span class=""{1}""><i class=""bi {2}""></i>&nbsp;{3}</span>" &
                "</div>",
                H(lineName), badgeClass, statusIcon, statusText)

            ' Card body
            cardSb.Append("<div class=""dlm-lc-body"">")

            ' Stat row
            cardSb.AppendFormat(
                "<div class=""dlm-lc-stats"">" &
                "  <div class=""dlm-ls"">" &
                "    <div class=""dlm-ls-v"">{0}</div>" &
                "    <div class=""dlm-ls-l"">Panels</div></div>" &
                "  <div class=""dlm-ls dlm-ls-ok"">" &
                "    <div class=""dlm-ls-v"">{1}</div>" &
                "    <div class=""dlm-ls-l"">Closed</div></div>" &
                "  <div class=""dlm-ls dlm-ls-ng"">" &
                "    <div class=""dlm-ls-v"">{2}</div>" &
                "    <div class=""dlm-ls-l"">Open</div></div>" &
                "</div>",
                totalInLine, closedInLine, openCnt)

            ' Station pills (max 10 + overflow)
            cardSb.Append("<div class=""dlm-pills"">")
            Dim shown As Integer = 0
            For Each p As PanelRow In panels
                If shown >= 10 Then Exit For
                Dim pillCls As String = If(p.Status = 1, "dlm-pill dlm-pill-open", "dlm-pill dlm-pill-closed")
                cardSb.AppendFormat(
                    "<span class=""{0}"" title=""{1}: {2}"">{1}</span>",
                    pillCls,
                    H(p.Station),
                    If(p.Status = 1, "OPEN", "CLOSED"))
                shown += 1
            Next
            If panels.Count > 10 Then
                cardSb.AppendFormat("<span class=""dlm-pill dlm-pill-more"">+{0}</span>", panels.Count - 10)
            End If
            cardSb.Append("</div>") ' /dlm-pills

            ' Footer hint
            cardSb.Append(
                "<div class=""dlm-lc-footer"">" &
                "<i class=""bi bi-arrow-right-circle""></i> View Detail</div>")

            cardSb.Append("</div>") ' /dlm-lc-body
            cardSb.Append("</div>") ' /dlm-line-card

            ' ────────────────────────────────
            '  JSON entry for modal engine
            ' ────────────────────────────────
            If Not firstLine Then jsonSb.Append(",")
            firstLine = False

            jsonSb.AppendFormat("""{0}"":{{""line"":{1},""panels"":[",
                EJ(safeId), EJQ(lineName))

            Dim firstPanel As Boolean = True
            For Each p As PanelRow In panels
                If Not firstPanel Then jsonSb.Append(",")
                firstPanel = False
                jsonSb.AppendFormat(
                    "{{""station"":{0},""panel_id"":{1},""status"":{2}," &
                     """opened"":{3},""closed"":{4}}}",
                    EJQ(p.Station), EJQ(p.Panel_ID),
                    p.Status,
                    EJQ(p.Last_Opened), EJQ(p.Last_Closed))
            Next

            jsonSb.Append("]}") ' close panels array + line object
        Next

        jsonSb.Append("}") ' close root object

        litLineCards.Text = cardSb.ToString()
        hfLineData.Value = jsonSb.ToString()
    End Sub

    ' ═════════════════════════════════════════════════════════════
    '  Safe DB readers
    ' ═════════════════════════════════════════════════════════════

    ''' <summary>Read string column; returns def when NULL / missing.</summary>
    Private Shared Function SafeStr(dr As SqlDataReader,
                                    col As String,
                                    Optional def As String = "") As String
        Try
            If IsDBNull(dr(col)) Then Return def
            Dim s As String = dr(col).ToString().Trim()
            Return If(String.IsNullOrEmpty(s), def, s)
        Catch
            Return def
        End Try
    End Function

    ''' <summary>Read integer column; returns def when NULL / not parseable.</summary>
    Private Shared Function SafeInt(dr As SqlDataReader,
                                    col As String,
                                    Optional def As Integer = 0) As Integer
        Try
            If IsDBNull(dr(col)) Then Return def
            Dim n As Integer
            Return If(Integer.TryParse(dr(col).ToString(), n), n, def)
        Catch
            Return def
        End Try
    End Function

    ''' <summary>Read datetime column; returns "-" when NULL / invalid.</summary>
    Private Shared Function SafeDate(dr As SqlDataReader, col As String) As String
        Try
            If IsDBNull(dr(col)) Then Return "-"
            Return CDate(dr(col)).ToString("dd/MM/yyyy HH:mm:ss")
        Catch
            Return "-"
        End Try
    End Function

    ' ═════════════════════════════════════════════════════════════
    '  Encoding helpers
    ' ═════════════════════════════════════════════════════════════

    ''' <summary>HTML-encode for safe markup output.</summary>
    Private Shared Function H(s As String) As String
        If s Is Nothing Then Return ""
        Return HttpUtility.HtmlEncode(s)
    End Function

    ''' <summary>Escape for JSON value (no quotes).</summary>
    Private Shared Function EJ(s As String) As String
        If s Is Nothing Then Return ""
        Return s.Replace("\", "\\") _
                .Replace("""", "\""") _
                .Replace(Chr(13), "") _
                .Replace(Chr(10), " ")
    End Function

    ''' <summary>Escape for JSON and wrap in double-quotes.</summary>
    Private Shared Function EJQ(s As String) As String
        Return """" & EJ(If(s Is Nothing, "", s)) & """"
    End Function

End Class