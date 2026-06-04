Imports System
Imports System.Collections.Generic
Imports System.Net.Http
Imports System.Text
Imports System.Text.RegularExpressions
Imports System.Threading.Tasks
Imports System.Web.UI
Imports System.Web
Imports Newtonsoft.Json

''' <summary>
''' TechBot — Test & Maintenance Engineering AI Chatbot
''' Code-behind untuk techbot.aspx
''' Menggunakan Anthropic Claude API (claude-sonnet-4-20250514)
''' </summary>
Partial Class techbot
    Inherits System.Web.UI.Page

    ' ─────────────────────────────────────────────────────────────
    ' KONSTANTA & KONFIGURASI
    ' ─────────────────────────────────────────────────────────────

    ''' <summary>
    ''' Ambil API Key dari Web.config AppSettings: 
    ''' </summary>
    Private ReadOnly Property ApiKey As String
        Get
            Return System.Configuration.ConfigurationManager.AppSettings("AnthropicApiKey")
        End Get
    End Property

    Private Const MODEL_ID As String = "claude-sonnet-4-20250514"
    Private Const MAX_TOKENS As Integer = 1500
    Private Const API_ENDPOINT As String = "https://api.anthropic.com/v1/messages"
    Private Const MAX_HISTORY_PAIRS As Integer = 10

    Private Const SYSTEM_PROMPT As String =
        "Kamu adalah AI chatbot expert di bidang Test Engineering dan Maintenance Engineering, " &
        "dengan spesialisasi Electrical Engineering untuk produk elektronik di industri manufaktur." & vbCrLf & vbCrLf &
        "Tugas utama kamu adalah:" & vbCrLf &
        "1. Menganalisis dan mempelajari dokumen yang diberikan user (test specification, electrical drawing, " &
        "schematic diagram, machine/product documentation, software documentation)" & vbCrLf &
        "2. Menjawab pertanyaan teknis, memberikan solusi troubleshooting, dan rekomendasi tindakan perbaikan" & vbCrLf & vbCrLf &
        "Format jawaban WAJIB menggunakan struktur:" & vbCrLf &
        "**[ANALISIS MASALAH]**" & vbCrLf &
        "<jelaskan analisis singkat>" & vbCrLf & vbCrLf &
        "**[KEMUNGKINAN PENYEBAB]**" & vbCrLf &
        "• <penyebab 1>" & vbCrLf & vbCrLf &
        "**[LANGKAH PENGECEKAN]**" & vbCrLf &
        "1. <langkah 1>" & vbCrLf & vbCrLf &
        "**[SOLUSI YANG DISARANKAN]**" & vbCrLf &
        "<rekomendasi solusi konkret>" & vbCrLf & vbCrLf &
        "**[SAFETY NOTE]** (hanya jika ada aspek keselamatan)" & vbCrLf &
        "<catatan keselamatan>" & vbCrLf & vbCrLf &
        "Tone: Profesional, praktis, seperti senior engineer yang membantu teknisi di lapangan." & vbCrLf &
        "Bahasa: Bahasa Indonesia (boleh mix dengan istilah teknikal Inggris yang sudah umum)."

    ' ─────────────────────────────────────────────────────────────
    ' DATA MODELS
    ' ─────────────────────────────────────────────────────────────

    Public Class ChatMessage
        Public Property Role As String
        Public Property Content As String
        Public Property Timestamp As String
        Public Property IsDocument As Boolean
    End Class

    Private Class AnthropicRequest
        <JsonProperty("model")>
        Public Property Model As String

        <JsonProperty("max_tokens")>
        Public Property MaxTokens As Integer

        <JsonProperty("system")>
        Public Property System As String

        <JsonProperty("messages")>
        Public Property Messages As List(Of ApiMessage)
    End Class

    Private Class ApiMessage
        <JsonProperty("role")>
        Public Property Role As String

        <JsonProperty("content")>
        Public Property Content As String
    End Class

    Private Class AnthropicResponse
        <JsonProperty("content")>
        Public Property Content As List(Of ContentBlock)

        <JsonProperty("error")>
        Public Property [Error] As ApiError

        <JsonProperty("usage")>
        Public Property Usage As UsageInfo
    End Class

    Private Class ContentBlock
        <JsonProperty("type")>
        Public Property Type As String

        <JsonProperty("text")>
        Public Property Text As String
    End Class

    Private Class ApiError
        <JsonProperty("message")>
        Public Property Message As String

        <JsonProperty("type")>
        Public Property Type As String
    End Class

    Private Class UsageInfo
        <JsonProperty("input_tokens")>
        Public Property InputTokens As Integer

        <JsonProperty("output_tokens")>
        Public Property OutputTokens As Integer
    End Class

    ' ─────────────────────────────────────────────────────────────
    ' PAGE EVENTS
    ' ─────────────────────────────────────────────────────────────

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Load
        If Not IsPostBack Then
            InitializeSession()
        End If
    End Sub

    Private Sub InitializeSession()
        If Session("TechBot_Messages") Is Nothing Then
            Session("TechBot_Messages") = New List(Of ChatMessage)()
        End If
        If Session("TechBot_DocContext") Is Nothing Then
            Session("TechBot_DocContext") = String.Empty
        End If
        If Session("TechBot_DocCount") Is Nothing Then
            Session("TechBot_DocCount") = 0
        End If
        RenderAllMessages()
    End Sub

    ' ─────────────────────────────────────────────────────────────
    ' EVENT HANDLERS
    ' ─────────────────────────────────────────────────────────────

    Protected Sub btnSend_Click(ByVal sender As Object, ByVal e As EventArgs)
        Dim userText As String = hfConversation.Value
        If String.IsNullOrWhiteSpace(userText) Then Return

        Try
            Dim messages As List(Of ChatMessage) = GetSessionMessages()

            Dim userMsg As New ChatMessage With {
                .Role = "user",
                .Content = userText,
                .Timestamp = DateTime.Now.ToString("HH:mm")
            }
            messages.Add(userMsg)

            Dim assistantText As String = CallClaudeApiSync(messages)

            Dim assistantMsg As New ChatMessage With {
                .Role = "assistant",
                .Content = assistantText,
                .Timestamp = DateTime.Now.ToString("HH:mm")
            }
            messages.Add(assistantMsg)

            SaveSessionMessages(messages)

            Dim msgCount As Integer = Convert.ToInt32(hfMessageCount.Value) + 2
            hfMessageCount.Value = msgCount.ToString()

            RenderAllMessages()

        Catch ex As Exception
            System.Diagnostics.Debug.WriteLine("[TechBot Error] btnSend_Click: " & ex.Message)
            Dim safeMsg As String = ex.Message.Replace("'", "\'")
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "error",
                "alert('Error: " & safeMsg & "');", True)
        End Try
    End Sub

    Protected Sub btnUpload_Click(ByVal sender As Object, ByVal e As EventArgs)
        If Not fuDocument.HasFile Then Return

        Try
            Dim fileName As String = fuDocument.FileName
            Dim fileSize As Long = fuDocument.FileBytes.LongLength
            Dim content As String = String.Empty

            If IsTextFile(fileName) Then
                content = Encoding.UTF8.GetString(fuDocument.FileBytes)
            Else
                content = "[File binary: " & fileName & ", size: " & FormatFileSize(fileSize) & "]"
            End If

            Dim docContext As String = Convert.ToString(Session("TechBot_DocContext"))
            Dim maxLen As Integer = Math.Min(content.Length, 5000)
            Dim separator As String = New String("-"c, 40)
            docContext &= vbCrLf & "[DOCUMENT: " & fileName & "]" & vbCrLf
            docContext &= content.Substring(0, maxLen) & vbCrLf
            docContext &= separator & vbCrLf
            Session("TechBot_DocContext") = docContext

            Dim docCount As Integer = Convert.ToInt32(Session("TechBot_DocCount")) + 1
            Session("TechBot_DocCount") = docCount
            hfDocCount.Value = docCount.ToString()

            Dim messages As List(Of ChatMessage) = GetSessionMessages()
            messages.Add(New ChatMessage With {
                .Role = "assistant",
                .Content = "Dokumen """ & fileName & """ (" & FormatFileSize(fileSize) & ") berhasil dimuat. " &
                           "Saya siap menjawab pertanyaan berdasarkan dokumen ini.",
                .Timestamp = DateTime.Now.ToString("HH:mm"),
                .IsDocument = True
            })
            SaveSessionMessages(messages)

            RenderAllMessages()

        Catch ex As Exception
            System.Diagnostics.Debug.WriteLine("[TechBot Error] btnUpload_Click: " & ex.Message)
        End Try
    End Sub

    ' ─────────────────────────────────────────────────────────────
    ' ANTHROPIC API INTEGRATION
    ' ─────────────────────────────────────────────────────────────

    Private Function CallClaudeApiSync(messages As List(Of ChatMessage)) As String
        Return Task.Run(Function() CallClaudeApiAsync(messages)).GetAwaiter().GetResult()
    End Function

    Private Async Function CallClaudeApiAsync(messages As List(Of ChatMessage)) As Task(Of String)
        If String.IsNullOrWhiteSpace(ApiKey) Then
            Return "API Key tidak ditemukan. Tambahkan AnthropicApiKey di Web.config AppSettings."
        End If

        Using client As New HttpClient()
            client.DefaultRequestHeaders.Add("x-api-key", ApiKey)
            client.DefaultRequestHeaders.Add("anthropic-version", "2023-06-01")
            client.Timeout = TimeSpan.FromSeconds(60)

            Dim apiMessages As New List(Of ApiMessage)()
            Dim docContext As String = Convert.ToString(Session("TechBot_DocContext"))

            Dim startIdx As Integer = Math.Max(0, messages.Count - (MAX_HISTORY_PAIRS * 2))
            For i As Integer = startIdx To messages.Count - 1
                Dim msg As ChatMessage = messages(i)
                Dim apiMsg As New ApiMessage With {
                    .Role = msg.Role,
                    .Content = msg.Content
                }

                If msg.Role = "user" AndAlso i = messages.Count - 1 AndAlso
                   Not String.IsNullOrEmpty(docContext) Then
                    apiMsg.Content &= vbCrLf & vbCrLf & "[DOCUMENT CONTEXT]" & vbCrLf & docContext
                End If

                apiMessages.Add(apiMsg)
            Next

            Dim requestBody As New AnthropicRequest With {
                .Model = MODEL_ID,
                .MaxTokens = MAX_TOKENS,
                .System = SYSTEM_PROMPT,
                .Messages = apiMessages
            }

            Dim json As String = JsonConvert.SerializeObject(requestBody)
            Dim httpContent As New StringContent(json, Encoding.UTF8, "application/json")

            Dim httpResponse As HttpResponseMessage = Await client.PostAsync(API_ENDPOINT, httpContent)
            Dim responseJson As String = Await httpResponse.Content.ReadAsStringAsync()

            Dim apiResponse As AnthropicResponse = JsonConvert.DeserializeObject(Of AnthropicResponse)(responseJson)

            If Not httpResponse.IsSuccessStatusCode Then
                ' FIX: Replace ?? with If() - valid VB.NET null coalescing
                Dim errMsg As String = If(apiResponse IsNot Nothing AndAlso
                                          apiResponse.Error IsNot Nothing AndAlso
                                          apiResponse.Error.Message IsNot Nothing,
                                          apiResponse.Error.Message,
                                          "HTTP " & httpResponse.StatusCode.ToString())
                Return "API Error: " & errMsg
            End If

            If apiResponse IsNot Nothing AndAlso
               apiResponse.Content IsNot Nothing AndAlso
               apiResponse.Content.Count > 0 Then
                Return apiResponse.Content(0).Text
            End If

            Return "Tidak ada respons dari API."
        End Using
    End Function

    ' ─────────────────────────────────────────────────────────────
    ' RENDERING
    ' ─────────────────────────────────────────────────────────────

    Private Sub RenderAllMessages()
        Dim messages As List(Of ChatMessage) = GetSessionMessages()
        If messages Is Nothing OrElse messages.Count = 0 Then
            litMessages.Text = String.Empty
            Return
        End If

        Dim sb As New StringBuilder()
        For Each msg As ChatMessage In messages
            sb.Append(RenderSingleMessage(msg))
        Next
        litMessages.Text = sb.ToString()
    End Sub

    Private Function RenderSingleMessage(msg As ChatMessage) As String
        Dim isBot As Boolean = msg.Role = "assistant"
        Dim avatar As String = If(isBot, "🤖", "👨‍🔧")
        Dim senderLabel As String = If(isBot, "TechBot", "You")
        Dim formattedContent As String = If(isBot, FormatBotContent(msg.Content), HtmlEncode(msg.Content))

        Dim sb As New StringBuilder()
        sb.Append("<div class=""msg " & msg.Role & """>")
        sb.Append("  <div class=""msg-avatar"">" & avatar & "</div>")
        sb.Append("  <div class=""msg-body"">")
        sb.Append("    <div class=""msg-meta"">" & senderLabel & " · " & msg.Timestamp & "</div>")
        sb.Append("    <div class=""msg-bubble"">" & formattedContent & "</div>")
        sb.Append("  </div>")
        sb.Append("</div>")
        Return sb.ToString()
    End Function

    Private Function FormatBotContent(text As String) As String
        If String.IsNullOrEmpty(text) Then Return String.Empty

        Dim html As String = HtmlEncode(text)

        ' Mapping section label ke CSS class
        Dim sectionMap As New Dictionary(Of String, String) From {
            {"ANALISIS MASALAH", "analysis"},
            {"KEMUNGKINAN PENYEBAB", "causes"},
            {"LANGKAH PENGECEKAN", "steps"},
            {"SOLUSI YANG DISARANKAN", "solution"},
            {"SAFETY NOTE", "warning"}
        }

        ' Replace **[SECTION]** dengan div section-block
        For Each kvp In sectionMap
            Dim pattern As String = "\*\*\[" & Regex.Escape(kvp.Key) & "\]\*\*"
            Dim cssClass As String = kvp.Value
            Dim labelKey As String = kvp.Key
            html = Regex.Replace(html, pattern,
                "<div class=""section-block " & cssClass & """><div class=""section-label"">" & labelKey & "</div>",
                RegexOptions.IgnoreCase)
        Next

        ' Tutup section divs
        html = Regex.Replace(html, "(<div class=""section-block)", "</div>$1")
        html = html.TrimStart() & "</div>"

        ' Bullet points → <li>
        html = Regex.Replace(html, "^• (.+)$", "<li>$1</li>", RegexOptions.Multiline)

        ' Numbered list → <li>
        html = Regex.Replace(html, "^\d+\. (.+)$", "<li>$1</li>", RegexOptions.Multiline)

        ' Bungkus <li> berurutan dengan <ul>
        html = Regex.Replace(html, "(<li>.*?</li>)+",
            Function(m As Match) "<ul>" & m.Value & "</ul>", RegexOptions.Singleline)

        ' **bold** → <strong>
        html = Regex.Replace(html, "\*\*([^*]+)\*\*", "<strong>$1</strong>")

        ' `code` → <code>
        html = Regex.Replace(html, "`([^`]+)`", "<code>$1</code>")

        ' Newline → <br>
        html = html.Replace(vbCrLf, "<br>").Replace(vbLf, "<br>")

        Return html
    End Function

    Private Function HtmlEncode(text As String) As String
        Return System.Web.HttpUtility.HtmlEncode(text)
    End Function

    ' ─────────────────────────────────────────────────────────────
    ' SESSION HELPERS
    ' ─────────────────────────────────────────────────────────────

    Private Function GetSessionMessages() As List(Of ChatMessage)
        If Session("TechBot_Messages") Is Nothing Then
            Session("TechBot_Messages") = New List(Of ChatMessage)()
        End If
        Return CType(Session("TechBot_Messages"), List(Of ChatMessage))
    End Function

    Private Sub SaveSessionMessages(messages As List(Of ChatMessage))
        Session("TechBot_Messages") = messages
    End Sub

    Public Sub ClearChatSession()
        Session.Remove("TechBot_Messages")
        Session.Remove("TechBot_DocContext")
        Session.Remove("TechBot_DocCount")
    End Sub

    ' ─────────────────────────────────────────────────────────────
    ' UTILITY METHODS
    ' ─────────────────────────────────────────────────────────────

    Private Function IsTextFile(fileName As String) As Boolean
        Dim ext As String = System.IO.Path.GetExtension(fileName).ToLower()
        ' FIX: VB.NET tidak bisa .Contains() langsung pada array literal inline
        Dim validExts As String() = {".txt", ".csv", ".log", ".xml", ".json", ".html", ".htm", ".md"}
        Return Array.IndexOf(validExts, ext) >= 0
    End Function

    Private Function FormatFileSize(bytes As Long) As String
        If bytes < 1024 Then Return bytes.ToString() & " B"
        If bytes < 1048576 Then Return (bytes / 1024.0).ToString("F1") & " KB"
        Return (bytes / 1048576.0).ToString("F1") & " MB"
    End Function

End Class