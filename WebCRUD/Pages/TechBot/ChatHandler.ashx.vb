Imports System
Imports System.Collections.Generic
Imports System.Net.Http
Imports System.Text
Imports System.Threading.Tasks
Imports System.Web
Imports Newtonsoft.Json

''' <summary>
''' HTTP Handler sebagai proxy antara browser dan Anthropic API.
''' Letakkan file ini di: Pages/TechBot/ChatHandler.ashx
''' </summary>
Public Class ChatHandler
    Implements IHttpHandler, System.Web.SessionState.IRequiresSessionState

    Public ReadOnly Property IsReusable As Boolean Implements IHttpHandler.IsReusable
        Get
            Return False
        End Get
    End Property

    Public Sub ProcessRequest(context As HttpContext) Implements IHttpHandler.ProcessRequest
        context.Response.ContentType = "application/json"
        context.Response.Charset = "utf-8"

        ' Hanya terima POST
        If context.Request.HttpMethod <> "POST" Then
            context.Response.StatusCode = 405
            context.Response.Write(JsonConvert.SerializeObject(New With {.error = "Method not allowed"}))
            Return
        End If

        Try
            ' Baca body request dari browser
            Dim body As String = New System.IO.StreamReader(context.Request.InputStream).ReadToEnd()
            Dim requestData As RequestPayload = JsonConvert.DeserializeObject(Of RequestPayload)(body)

            If requestData Is Nothing OrElse requestData.Messages Is Nothing Then
                context.Response.StatusCode = 400
                context.Response.Write(JsonConvert.SerializeObject(New With {.error = "Invalid request body"}))
                Return
            End If

            ' Ambil document context dari session jika ada
            Dim docContext As String = Convert.ToString(context.Session("TechBot_DocContext"))
            If Not String.IsNullOrEmpty(docContext) AndAlso requestData.Messages.Count > 0 Then
                ' Inject document context ke pesan user terakhir
                Dim lastMsg = requestData.Messages(requestData.Messages.Count - 1)
                If lastMsg.Role = "user" Then
                    lastMsg.Content &= vbCrLf & vbCrLf & "[DOCUMENT CONTEXT]" & vbCrLf & docContext
                End If
            End If

            ' Panggil Anthropic API dari server
            Dim result As String = Task.Run(Function() CallAnthropicAsync(context, requestData)).GetAwaiter().GetResult()
            context.Response.Write(result)

        Catch ex As Exception
            context.Response.StatusCode = 500
            context.Response.Write(JsonConvert.SerializeObject(New With {.error = ex.Message}))
        End Try
    End Sub

    Private Async Function CallAnthropicAsync(context As HttpContext, payload As RequestPayload) As Task(Of String)
        Dim apiKey As String = System.Configuration.ConfigurationManager.AppSettings("AnthropicApiKey")

        If String.IsNullOrWhiteSpace(apiKey) Then
            Return JsonConvert.SerializeObject(New With {
                .error = "AnthropicApiKey tidak ditemukan di Web.config"
            })
        End If

        Using client As New System.Net.Http.HttpClient()
            client.DefaultRequestHeaders.Add("x-api-key", apiKey)
            client.DefaultRequestHeaders.Add("anthropic-version", "2023-06-01")
            client.Timeout = TimeSpan.FromSeconds(90)

            Dim anthropicBody As New AnthropicRequest With {
                .Model = "claude-sonnet-4-20250514",
                .MaxTokens = 1500,
                .System = payload.SystemPrompt,
                .Messages = payload.Messages
            }

            Dim json As String = JsonConvert.SerializeObject(anthropicBody)
            Dim httpContent As New System.Net.Http.StringContent(json, Encoding.UTF8, "application/json")

            Dim httpResponse As System.Net.Http.HttpResponseMessage =
                Await client.PostAsync("https://api.anthropic.com/v1/messages", httpContent)

            Dim responseJson As String = Await httpResponse.Content.ReadAsStringAsync()

            If Not httpResponse.IsSuccessStatusCode Then
                ' Teruskan error dari Anthropic ke client
                Return JsonConvert.SerializeObject(New With {
                    .error = "Anthropic API Error: " & httpResponse.StatusCode.ToString() & " - " & responseJson
                })
            End If

            ' Kembalikan response Anthropic langsung ke browser
            Return responseJson
        End Using
    End Function

    ' ─── Data Models ───────────────────────────────────────────────

    Public Class RequestPayload
        <JsonProperty("messages")>
        Public Property Messages As List(Of ApiMessage)

        <JsonProperty("system")>
        Public Property SystemPrompt As String
    End Class

    Public Class ApiMessage
        <JsonProperty("role")>
        Public Property Role As String

        <JsonProperty("content")>
        Public Property Content As String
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

End Class
