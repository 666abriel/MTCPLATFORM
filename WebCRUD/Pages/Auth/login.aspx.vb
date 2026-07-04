Imports System.Data.SqlClient
Imports System.Data
Imports System.Web

Public Class login
    Inherits System.Web.UI.Page

    ' ===== Connection strings =====
    Private ReadOnly connStr1 As String = "Server=10.155.128.50; Database=DB_Drive1; User=automation; Password=Pass1234; TrustServerCertificate=True"
    Private ReadOnly connStr2 As String = "Server=10.155.128.50; Database=DB_SOLDERING; User=automation; Password=Pass1234; TrustServerCertificate=True"

    ' ============================================================
    '  PAGE LOAD
    ' ============================================================
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Not IsPostBack Then
            ' Already logged in -> go straight to main
            If Session("UserID") IsNot Nothing OrElse Session("Username") IsNot Nothing Then
                Response.Redirect("~/main.aspx")
            End If

            CheckRememberMeCookie()
        End If
    End Sub

    ' ============================================================
    '  REMEMBER ME - restore saved credentials
    ' ============================================================
    Private Sub CheckRememberMeCookie()
        Dim userIDCookie As HttpCookie = Request.Cookies("RememberUserID")
        Dim passwordCookie As HttpCookie = Request.Cookies("RememberPassword")

        If userIDCookie IsNot Nothing AndAlso Not String.IsNullOrEmpty(userIDCookie.Value) Then
            txtUsername.Text = Server.UrlDecode(userIDCookie.Value)

            If passwordCookie IsNot Nothing AndAlso Not String.IsNullOrEmpty(passwordCookie.Value) Then
                txtPassword.Attributes("value") = DecodePassword(passwordCookie.Value)
            End If

            chkRememberMe.Checked = True
        End If
    End Sub

    ' ============================================================
    '  PASSWORD ENCODE / DECODE (cookie storage only)
    ' ============================================================
    Private Function EncodePassword(ByVal password As String) As String
        Dim plainTextBytes As Byte() = System.Text.Encoding.UTF8.GetBytes(password)
        Return Convert.ToBase64String(plainTextBytes)
    End Function

    Private Function DecodePassword(ByVal encodedPassword As String) As String
        Try
            Dim base64EncodedBytes As Byte() = Convert.FromBase64String(encodedPassword)
            Return System.Text.Encoding.UTF8.GetString(base64EncodedBytes)
        Catch ex As Exception
            Return ""
        End Try
    End Function

    ' ============================================================
    '  LOGIN
    ' ============================================================
    Protected Sub btnLogin_Click(ByVal sender As Object, ByVal e As EventArgs)
        ' Basic validation
        If String.IsNullOrWhiteSpace(txtUsername.Text) OrElse String.IsNullOrWhiteSpace(txtPassword.Text) Then
            ShowError("Please enter both User ID and Password!")
            Return
        End If

        Try
            Using conn As New SqlConnection(connStr1)
                Dim query As String =
                    "SELECT TOP 1 Username, Password, Level_ID, Name " &
                    "FROM [DB_Drive1].[dbo].[tbl_User] " &
                    "WHERE Username = @username AND Password = @password"

                Using cmd As New SqlCommand(query, conn)
                    cmd.Parameters.AddWithValue("@username", txtUsername.Text.Trim())
                    cmd.Parameters.AddWithValue("@password", txtPassword.Text.Trim())

                    conn.Open()
                    Using rdr As SqlDataReader = cmd.ExecuteReader()
                        If rdr.Read() Then
                            Dim uname As String = Convert.ToString(rdr("Username"))
                            Dim levelId As Integer = 0
                            Dim fullName As String = ""

                            If Not Convert.IsDBNull(rdr("Level_ID")) Then
                                levelId = Convert.ToInt32(rdr("Level_ID"))
                            End If
                            If Not Convert.IsDBNull(rdr("Name")) Then
                                fullName = Convert.ToString(rdr("Name"))
                            End If

                            ' Map numeric level to a role string
                            Dim role As String = MapRole(levelId)

                            ' Block accounts with an unknown / unassigned role
                            If role = "NO" Then
                                ShowError("Your account has no access level assigned. Please contact the administrator.")
                                Return
                            End If

                            ' ===== Set session =====
                            Session("UserID") = uname
                            Session("Username") = uname
                            Session("Name") = fullName
                            Session("Role") = role          ' e.g. "Administrator"
                            Session("Level_ID") = levelId   ' raw numeric level
                            Session("LoginTime") = DateTime.Now

                            HandleRememberMe()
                            Response.Redirect("~/main.aspx")
                        Else
                            ShowError("Invalid User ID or Password!")
                        End If
                    End Using
                End Using
            End Using
        Catch ex As Exception
            ShowError("An error occurred: " & ex.Message)
        End Try
    End Sub

    ' ============================================================
    '  ROLE MAPPING
    ' ============================================================
    Private Function MapRole(ByVal levelId As Integer) As String
        Select Case levelId
            Case 1 : Return "Administrator"
            Case 2 : Return "Engineer"
            Case 3 : Return "Technician"
            Case 4 : Return "Operator"
            Case 5 : Return "Method"
            Case 6 : Return "Quality"
            Case 7 : Return "MTC Engineer"
            Case Else : Return "NO"
        End Select
    End Function

    ' ============================================================
    '  REMEMBER ME - persist / clear cookies
    ' ============================================================
    Private Sub HandleRememberMe()
        If chkRememberMe.Checked Then
            Dim userIDCookie As New HttpCookie("RememberUserID")
            userIDCookie.Value = Server.UrlEncode(txtUsername.Text.Trim())
            userIDCookie.Expires = DateTime.Now.AddDays(30)
            userIDCookie.HttpOnly = True
            Response.Cookies.Add(userIDCookie)

            Dim passwordCookie As New HttpCookie("RememberPassword")
            passwordCookie.Value = EncodePassword(txtPassword.Text.Trim())
            passwordCookie.Expires = DateTime.Now.AddDays(30)
            passwordCookie.HttpOnly = True
            Response.Cookies.Add(passwordCookie)
        Else
            ClearCookie("RememberUserID")
            ClearCookie("RememberPassword")
        End If
    End Sub

    Private Sub ClearCookie(ByVal name As String)
        If Request.Cookies(name) IsNot Nothing Then
            Dim c As New HttpCookie(name)
            c.Expires = DateTime.Now.AddDays(-1)
            Response.Cookies.Add(c)
        End If
    End Sub

    ' ============================================================
    '  ERROR DISPLAY
    ' ============================================================
    Private Sub ShowError(ByVal message As String)
        pnlError.Visible = True
        litError.Text = Server.HtmlEncode(message)
    End Sub

End Class
