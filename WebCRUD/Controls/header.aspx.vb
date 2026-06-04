Imports System.Data.SqlClient

Public Class header1
    Inherits System.Web.UI.Page

    ' Connection string – ambil dari web.config di production agar password tidak ter-hardcode
    Private ReadOnly connStr As String = "Server=10.155.128.50; Database=DB_Drive1; User=automation; Password=Pass1234; TrustServerCertificate=True"

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Not IsPostBack Then
            If Session("Username") IsNot Nothing Then
                Dim username As String = Convert.ToString(Session("Username")).Trim()
                If Not String.IsNullOrEmpty(username) Then
                    userRole.InnerText = GetUserRole(username)
                    userNameName.InnerText = GetName(username)
                End If
            End If
        End If
    End Sub

    Protected Sub btnLogout_Click(sender As Object, e As EventArgs)
        Session.Clear()
        Session.Abandon()
        ' Redirect parent window (main.aspx / frameset) ke halaman login
        Dim script As String = "window.top.location.href = '/main.aspx';"
        ClientScript.RegisterStartupScript(Me.GetType(), "redirectToLogin", script, True)
    End Sub

    ' ── Helpers ──────────────────────────────────────────────────────────────

    Private Function GetUserRole(username As String) As String
        Dim roleName As String = String.Empty
        Try
            Using con As New SqlConnection(connStr)
                Using cmd As New SqlCommand(
                    "SELECT TOP 1 Level_ID FROM dbo.tbl_User WHERE Username = @Username;", con)
                    cmd.Parameters.Add("@Username", SqlDbType.NVarChar, 100).Value = username
                    con.Open()
                    Dim result As Object = cmd.ExecuteScalar()
                    If result IsNot Nothing AndAlso Not Convert.IsDBNull(result) Then
                        Dim levelId As Integer
                        If Integer.TryParse(Convert.ToString(result), levelId) Then
                            Select Case levelId
                                Case 1 : roleName = "Administrator"
                                Case 2 : roleName = "Engineer"
                                Case 3 : roleName = "Technician"
                                Case 4 : roleName = "Operator"
                                Case 5 : roleName = "Method"
                                Case 6 : roleName = "Quality"
                                Case 7 : roleName = "Engineer"
                                Case Else : roleName = "Unknown"
                            End Select
                        End If
                    End If
                End Using
            End Using
        Catch ex As Exception
            ' Log exception jika diperlukan; return string kosong agar UI tetap jalan
            roleName = String.Empty
        End Try
        Return roleName
    End Function

    Private Function GetName(username As String) As String
        Dim name As String = String.Empty
        Try
            Using con As New SqlConnection(connStr)
                Using cmd As New SqlCommand(
                    "SELECT TOP 1 Name FROM dbo.tbl_User WHERE Username = @Username;", con)
                    cmd.Parameters.Add("@Username", SqlDbType.NVarChar, 100).Value = username
                    con.Open()
                    Dim result As Object = cmd.ExecuteScalar()
                    If result IsNot Nothing AndAlso Not Convert.IsDBNull(result) Then
                        name = result.ToString()
                    End If
                End Using
            End Using
        Catch ex As Exception
            name = String.Empty
        End Try
        Return name
    End Function

End Class