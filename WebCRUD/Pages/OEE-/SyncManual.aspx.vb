Imports System.Data.SqlClient

Public Class SyncManual
    Inherits System.Web.UI.Page

    Private Const ConnSrc As String =
        "Server=10.155.129.223;Database=GSCMES_PEL;User Id=semb;Password=Semb@123;TrustServerCertificate=True;Connect Timeout=30;"

    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load
        If Session("Username") Is Nothing Then
            Response.Redirect("~/Pages/Auth/login.aspx")
        End If
        If Not IsPostBack Then LoadAreaList()
    End Sub

    Private Sub LoadAreaList()
        cblArea.Items.Clear()
        Using conn As New SqlConnection(ConnSrc)
            conn.Open()
            Using cmd As New SqlCommand("SELECT DISTINCT AreaName FROM Nodes WHERE AreaName IS NOT NULL AND AreaName <> '' ORDER BY AreaName", conn)
                Using dr = cmd.ExecuteReader()
                    While dr.Read()
                        cblArea.Items.Add(New Web.UI.WebControls.ListItem(dr(0).ToString(), dr(0).ToString()))
                    End While
                End Using
            End Using
        End Using
    End Sub

    Protected Sub btnSync_Click(sender As Object, e As EventArgs)
        If String.IsNullOrWhiteSpace(txtFrom.Text) OrElse String.IsNullOrWhiteSpace(txtTo.Text) Then
            litResult.Text = "<span class='err'>Tanggal From/To wajib diisi.</span>"
            Return
        End If

        Dim areas = (From li As Web.UI.WebControls.ListItem In cblArea.Items Where li.Selected Select li.Value).ToList()
        If areas.Count = 0 Then
            litResult.Text = "<span class='err'>Pilih minimal 1 Area.</span>"
            Return
        End If

        Try
            Dim dtFrom As Date? = If(Date.TryParse(txtFrom.Text, Nothing), CType(Date.Parse(txtFrom.Text), Date?), Nothing)
            Dim dtTo As Date? = If(Date.TryParse(txtTo.Text, Nothing), CType(Date.Parse(txtTo.Text), Date?), Nothing)
            Dim result = SyncService.SyncAll(dtFrom, dtTo, areas)
            litResult.Text = "<span class='ok'>" & Server.HtmlEncode(result).Replace(vbCrLf, "<br/>") &
                              $"<br/>Done at {DateTime.Now:HH:mm:ss}</span>"
        Catch ex As Exception
            Dim cls = If(ex.Message.Contains("sedang berjalan"), "err", "err")
            litResult.Text = $"<span class='{cls}'>{Server.HtmlEncode(ex.Message)}</span>"
        End Try
    End Sub

End Class