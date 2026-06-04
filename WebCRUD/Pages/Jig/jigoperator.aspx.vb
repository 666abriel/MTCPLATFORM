Imports System.Data.SqlClient

Public Class jigoperator
    Inherits System.Web.UI.Page
    Dim connStr As String = "Server=10.155.128.50; Database=DB_Drive1; User=automation; Password=Pass1234; TrustServerCertificate=True"

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("Username") Is Nothing Then
            Response.Redirect("~/Pages/Auth/login.aspx")
            Return
        End If
    End Sub

    Protected Sub btnSubmitJig_Click(sender As Object, e As EventArgs)
        Dim jn As String = txtJigInput.Text.Trim()

        If String.IsNullOrWhiteSpace(jn) Then
            ScriptManager.RegisterStartupScript(Me, Me.GetType(),
            "toastErr", "showToast('error','Please input Jig Number');", True)
            Exit Sub
        End If

        Try
            Using con As New SqlConnection("Server=10.155.128.50; Database=DB_Drive1; User=automation; Password=Pass1234; TrustServerCertificate=True")
                con.Open()

                '===== CEK STATUS SEKARANG =====
                Dim currentStatus As String = Nothing
                Using cmdCheck As New SqlCommand("
                SELECT jig_status 
                FROM dbo.tbl_JigList
                WHERE LTRIM(RTRIM(jig_number)) = @jn", con)

                    cmdCheck.Parameters.Add("@jn", SqlDbType.NVarChar).Value = jn

                    Dim result = cmdCheck.ExecuteScalar()
                    If result Is Nothing Then
                        ScriptManager.RegisterStartupScript(Me, Me.GetType(),
                        "toastNF", "showToast('error','Jig not found!');", True)
                        Exit Sub
                    End If

                    currentStatus = result.ToString().Trim()
                End Using

                '===== JIKA SUDAH NG, STOP =====
                If currentStatus = "NG" Then
                    ScriptManager.RegisterStartupScript(Me, Me.GetType(),
                    "toastAlreadyNG", "showToast('error','This jig is already NG and cannot be processed again.');", True)
                    Exit Sub
                End If

                '===== UPDATE KE NG + isi start_ng =====
                Using cmdUpdate As New SqlCommand("
                UPDATE dbo.tbl_JigList
                SET 
                    jig_status = 'NG',
                    start_ng = GETDATE()
                WHERE LTRIM(RTRIM(jig_number)) = @jn", con)

                    cmdUpdate.Parameters.Add("@jn", SqlDbType.NVarChar).Value = jn
                    cmdUpdate.ExecuteNonQuery()
                End Using

            End Using

            txtJigInput.Text = ""
            'ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastAddOk", "window.showToast('error','Please input the Jig Number!');", True)
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastAddOk", "window.showToast('success','Jig updated to NG and start_ng recorded');", True)
            'ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastOK", "showToast('success','Jig updated to NG and start_ng recorded');", True)

        Catch ex As Exception
            ScriptManager.RegisterStartupScript(Me, Me.GetType(),
            "toastErr2", $"showToast('error','Error: {ex.Message.Replace("'", "")}');", True)

        Finally
            ClearAndFocusJigInput()
        End Try
    End Sub

    Private Sub ClearAndFocusJigInput()
        txtJigInput.Text = ""

        Dim js As String = "try{var el=document.getElementById('" & txtJigInput.ClientID & "'); if(el){ el.value=''; el.focus(); }}catch(e){}"
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "clearTxtJig", js, True)
    End Sub

End Class