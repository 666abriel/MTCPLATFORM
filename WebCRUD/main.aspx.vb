Public Class main
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("Username") Is Nothing Then
            Session.Clear()
            Session.Abandon()

            ' Script untuk redirect parent window (main.aspx)
            Dim script As String = "window.top.location.href = '/main.aspx';"
            ClientScript.RegisterStartupScript(Me.GetType(), "redirectToLogin", script, True)

            Response.Redirect("~/Pages/auth/login.aspx")
            Return
        End If
    End Sub

End Class