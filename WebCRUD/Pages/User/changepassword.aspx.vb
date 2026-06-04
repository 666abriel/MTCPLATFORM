Imports System
Imports System.Data
Imports System.Data.SqlClient
Imports System.Linq
Imports System.Text
Imports OfficeOpenXml.Packaging.Ionic.Zlib

Public Class changepassword
    Inherits System.Web.UI.Page
    Private ReadOnly connStr As String = "Server=10.155.128.50; Database=DB_Drive1; User=automation; Password=Pass1234; TrustServerCertificate=True"

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("Username") Is Nothing Then
            Response.Redirect("~/Pages/Auth/login.aspx")
            Return
        End If
    End Sub


    Protected Sub btnChange_Click(sender As Object, e As EventArgs) Handles btnChange.Click

        Dim username As String = Session("Username")
        Dim oldPass As String = tbOld.Text.Trim()
        Dim newPass As String = tbNew.Text.Trim()
        Dim confirmPass As String = tbConfirm.Text.Trim()

        If newPass <> confirmPass Then
            ShowToast("error", "New password and Confirm New Password are not same!")
            Exit Sub
        End If

        If oldPass.ToString() = "" Or newPass.ToString() = "" Or confirmPass.ToString() = "" Then
            ShowToast("error", "Please fill the blank first!")
            Exit Sub
        End If

        Using conn As New SqlConnection(connStr)
            conn.Open()

            ' Check old password
            Dim checkCmd As New SqlCommand("SELECT Password FROM tbl_User WHERE Username=@u", conn)
            checkCmd.Parameters.AddWithValue("@u", username)

            Dim dbOldPass As Object = checkCmd.ExecuteScalar()

            If dbOldPass Is Nothing Then
                ShowToast("error", "User not found!")
                Exit Sub
            End If

            If dbOldPass.ToString() <> oldPass Then
                ShowToast("error", "Old Password wrong!")
                Exit Sub
            End If

            ' Update new password
            Dim updCmd As New SqlCommand("
                UPDATE tbl_User 
                SET Password=@p, UpdatedAt=GETDATE()
                WHERE Username=@u", conn)

            updCmd.Parameters.AddWithValue("@p", newPass)
            updCmd.Parameters.AddWithValue("@u", username)

            updCmd.ExecuteNonQuery()

            ShowToast("success", "Change Password Success")
        End Using

    End Sub

    Private Sub ShowToast(t As String, msg As String)
        Dim safeT As String = If(t, "")
        Dim safeM As String = If(msg, "")
        safeT = safeT.Replace("\", "\\").Replace("'", "\'")
        safeM = safeM.Replace("\", "\\").Replace("'", "\'").Replace(vbCrLf, "\n").Replace(vbLf, "\n")
        Dim js As String = $"showToast('{safeT}','{safeM}');"
        Dim sm = ScriptManager.GetCurrent(Me.Page)
        If sm IsNot Nothing AndAlso sm.IsInAsyncPostBack Then
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), Guid.NewGuid().ToString(), js, True)
        Else
            ClientScript.RegisterStartupScript(Me.GetType(), Guid.NewGuid().ToString(), js, True)
        End If
    End Sub



End Class