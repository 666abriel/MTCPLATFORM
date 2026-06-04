Imports System.Data.SqlClient
Imports System.Data
Public Class user
    Inherits System.Web.UI.Page
    Dim connStr As String = "Server=10.155.128.50; Database=DB_Drive1; User=automation; Password=Pass1234; TrustServerCertificate=True"


    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("Username") Is Nothing Then
            Response.Redirect("~/Pages/Auth/login.aspx")
            Return
        End If

        If Not IsPostBack Then
            BindGrid()
        End If
    End Sub


    ' ===================== Add User =====================
    Protected Sub btnAdd_Click(sender As Object, e As EventArgs)
        If Not Page.IsValid Then Exit Sub

        Dim username = txtUsername.Text.Trim()
        Dim password = txtPassword.Text.Trim()
        Dim realName = txtName.Text.Trim()
        Dim levelStr = ddlRole.SelectedValue

        If String.IsNullOrEmpty(username) OrElse String.IsNullOrEmpty(password) _
           OrElse String.IsNullOrEmpty(realName) OrElse String.IsNullOrEmpty(levelStr) Then
            ClientScript.RegisterStartupScript(Me.GetType(), "showToast", "showToast('error', 'Please fill all field!');", True)
            Exit Sub
        End If

        Dim levelId As Integer
        If Not Integer.TryParse(levelStr, levelId) OrElse levelId < 1 OrElse levelId > 7 Then
            ClientScript.RegisterStartupScript(Me.GetType(), "showToast", "showToast('error', 'Role not valid!');", True)
            Exit Sub
        End If

        Try
            Using con As New SqlConnection(connStr)
                con.Open()

                ' 1) Cek apakah username sudah ada
                Using cmdCheck As New SqlCommand("SELECT 1 FROM dbo.tbl_User WHERE Username = @u", con)
                    cmdCheck.Parameters.Add("@u", SqlDbType.VarChar, 50).Value = username
                    Dim exists = cmdCheck.ExecuteScalar()
                    If exists IsNot Nothing Then
                        ClientScript.RegisterStartupScript(Me.GetType(), "showToast", "showToast('error', 'User already registered!');", True)
                        Exit Sub
                    End If
                End Using

                ' 2) Insert user baru
                Using cmdIns As New SqlCommand("
                    INSERT INTO dbo.tbl_User (ID, Username, [Password], [Name], Level_ID, CreatedAt, UpdatedAt)
                    VALUES (@id, @u, @p, @n, @lvl, SYSUTCDATETIME(), SYSUTCDATETIME());", con)

                    ' Generate ID nchar(10)
                    Dim newId As String = GenerateUserId()

                    cmdIns.Parameters.Add("@id", SqlDbType.NChar, 10).Value = newId
                    cmdIns.Parameters.Add("@u", SqlDbType.VarChar, 50).Value = username

                    ' PRODUKSI: hash password → gunakan HashPassword(password)
                    cmdIns.Parameters.Add("@p", SqlDbType.VarChar, 50).Value = password

                    cmdIns.Parameters.Add("@n", SqlDbType.VarChar, 50).Value = realName
                    cmdIns.Parameters.Add("@lvl", SqlDbType.Int).Value = levelId

                    Dim rows = cmdIns.ExecuteNonQuery()
                    If rows > 0 Then
                        ClientScript.RegisterStartupScript(Me.GetType(), "showToast", "showToast('success', 'User added successfully!');", True)
                        ClearForm()
                        BindGrid()
                    Else
                        ClientScript.RegisterStartupScript(Me.GetType(), "showToast", "showToast('error', 'Fail to add new User!');", True)
                    End If
                End Using
            End Using
        Catch ex As Exception
            ClientScript.RegisterStartupScript(Me.GetType(), "showToast", "showToast('error', 'Error: " & ex.Message.Replace("'", "\'") & "');", True)
        End Try
    End Sub

    Protected Sub btnClear_Click(sender As Object, e As EventArgs)
        ClearForm()
    End Sub

    Private Sub ClearForm()
        txtUsername.Text = ""
        txtPassword.Text = ""
        txtName.Text = ""
        ddlRole.SelectedIndex = 0
    End Sub

    ' ===================== Grid: Bind / Edit / Update / Delete =====================
    Private Sub BindGrid()
        Dim dt As New DataTable()
        Using con As New SqlConnection(connStr)
            Using cmd As New SqlCommand("
            SELECT ID, Username, [Name], Level_ID
            FROM dbo.tbl_User
            ORDER BY Username;", con)
                Using da As New SqlDataAdapter(cmd)
                    da.Fill(dt)
                End Using
            End Using
        End Using
        gvUsers.DataSource = dt
        gvUsers.DataBind()

    End Sub

    Protected Sub gvUsers_RowEditing(sender As Object, e As GridViewEditEventArgs)
        gvUsers.EditIndex = e.NewEditIndex
        BindGrid()
    End Sub

    Protected Sub gvUsers_RowCancelingEdit(sender As Object, e As GridViewCancelEditEventArgs)
        gvUsers.EditIndex = -1
        BindGrid()
    End Sub

    Protected Sub gvUsers_RowDataBound(sender As Object, e As GridViewRowEventArgs)

        If e.Row.RowType = DataControlRowType.DataRow AndAlso
               (e.Row.RowState And DataControlRowState.Edit) = DataControlRowState.Edit Then

            Dim ddl = TryCast(e.Row.FindControl("ddlEditRole"), DropDownList)
            If ddl IsNot Nothing Then
                ddl.Items.Clear()
                ddl.Items.Add(New ListItem("Admin", "1"))
                ddl.Items.Add(New ListItem("Engineer", "2"))
                ddl.Items.Add(New ListItem("Technician", "3"))
                ddl.Items.Add(New ListItem("Operator", "4"))
                ddl.Items.Add(New ListItem("Method", "5"))
                ddl.Items.Add(New ListItem("Quality", "6"))
                ddl.Items.Add(New ListItem("MTC Engineer", "7"))

                Dim drv = TryCast(e.Row.DataItem, DataRowView)
                If drv IsNot Nothing Then
                    Dim curVal = Convert.ToString(drv("Level_ID"))
                    Dim li = ddl.Items.FindByValue(curVal)
                    If li IsNot Nothing Then ddl.ClearSelection() : li.Selected = True
                End If
            End If
        End If

    End Sub

    Protected Sub gvUsers_RowUpdating(sender As Object, e As GridViewUpdateEventArgs)
        Dim row = gvUsers.Rows(e.RowIndex)

        Dim idKey As String = Convert.ToString(gvUsers.DataKeys(e.RowIndex).Value) ' ID nchar(10)

        Dim txtPass = TryCast(row.FindControl("txtEditPassword"), TextBox)
        Dim txtNm = TryCast(row.FindControl("txtEditName"), TextBox)
        Dim ddl = TryCast(row.FindControl("ddlEditRole"), DropDownList)

        Dim newName = If(txtNm IsNot Nothing, txtNm.Text.Trim(), "")
        Dim newRole As Integer = 0
        If ddl IsNot Nothing Then Integer.TryParse(ddl.SelectedValue, newRole)

        Try
            Using con As New SqlConnection(connStr)
                con.Open()

                ' Jika password diisi → update password juga
                Dim sql As String
                If txtPass IsNot Nothing AndAlso Not String.IsNullOrWhiteSpace(txtPass.Text) Then
                    sql = "UPDATE dbo.tbl_User
                           SET [Password]=@p, [Name]=@n, Level_ID=@lvl, UpdatedAt=SYSUTCDATETIME()
                           WHERE ID=@id;"
                Else
                    sql = "UPDATE dbo.tbl_User
                           SET [Name]=@n, Level_ID=@lvl, UpdatedAt=SYSUTCDATETIME()
                           WHERE ID=@id;"
                End If

                Using cmd As New SqlCommand(sql, con)
                    cmd.Parameters.Add("@id", SqlDbType.NChar, 10).Value = idKey
                    cmd.Parameters.Add("@n", SqlDbType.VarChar, 50).Value = newName
                    cmd.Parameters.Add("@lvl", SqlDbType.Int).Value = newRole
                    If sql.Contains("@p") Then
                        ' PRODUKSI: hash password → HashPassword(txtPass.Text.Trim())
                        cmd.Parameters.Add("@p", SqlDbType.VarChar, 50).Value = txtPass.Text.Trim()
                    End If

                    cmd.ExecuteNonQuery()
                End Using
            End Using

            gvUsers.EditIndex = -1
            BindGrid()
            ClientScript.RegisterStartupScript(Me.GetType(), "showToast", "showToast('success', 'User updated successfully!');", True)
        Catch ex As Exception
            ClientScript.RegisterStartupScript(Me.GetType(), "showToast", "showToast('error', 'Error: " & ex.Message.Replace("'", "\'") & "');", True)
        End Try
    End Sub

    Protected Sub gvUsers_RowDeleting(sender As Object, e As GridViewDeleteEventArgs)
        Dim idKey As String = Convert.ToString(gvUsers.DataKeys(e.RowIndex).Value) ' ID nchar(10)
        Try
            Using con As New SqlConnection(connStr)
                Using cmd As New SqlCommand("DELETE FROM dbo.tbl_User WHERE ID=@id;", con)
                    cmd.Parameters.Add("@id", SqlDbType.NChar, 10).Value = idKey
                    con.Open()
                    cmd.ExecuteNonQuery()
                End Using
            End Using
            BindGrid()
            ClientScript.RegisterStartupScript(Me.GetType(), "showToast", "showToast('success', 'User deleted successfully!');", True)
        Catch ex As Exception
            ClientScript.RegisterStartupScript(Me.GetType(), "showToast", "showToast('error', 'Error: " & ex.Message.Replace("'", "\'") & "');", True)
        End Try
    End Sub

    Protected Sub gvUsers_PreRender(sender As Object, e As EventArgs)
        If gvUsers.HeaderRow IsNot Nothing Then
            gvUsers.HeaderRow.TableSection = TableRowSection.TableHeader
        End If
    End Sub

    ' ===================== Helpers =====================
    Public Function GetRoleText(levelObj As Object) As String
        Dim v As Integer = 0
        Integer.TryParse(Convert.ToString(levelObj), v)
        Select Case v
            Case 1 : Return "Admin"
            Case 2 : Return "Engineer"
            Case 3 : Return "Technician"
            Case 4 : Return "Operator"
            Case 5 : Return "Method"
            Case 6 : Return "Quality"
            Case 7 : Return "MTC Engineer"
            Case Else : Return "Unknown"
        End Select
    End Function

    Private Function GenerateUserId() As String
        ' Format ID: USR + 7 digit (total 10 char)
        Dim newId As String = ""
        Try
            Using con As New SqlConnection(connStr)
                Using cmd As New SqlCommand("
                    ;WITH T AS (
                       SELECT ID
                       FROM dbo.tbl_User
                       WHERE ISNUMERIC(SUBSTRING(ID, 4, 7)) = 1 AND LEFT(ID,3)='USR'
                    )
                    SELECT TOP 1 CAST(SUBSTRING(ID,4,7) AS INT) AS NoUrut
                    FROM T
                    ORDER BY CAST(SUBSTRING(ID,4,7) AS INT) DESC;", con)
                    con.Open()
                    Dim o = cmd.ExecuteScalar()
                    Dim nextNum As Integer = 1
                    If o IsNot Nothing AndAlso Not Convert.IsDBNull(o) Then
                        Integer.TryParse(o.ToString(), nextNum)
                        nextNum += 1
                    End If
                    newId = "USR" & nextNum.ToString("0000000")
                End Using
            End Using
        Catch
            newId = "USR" & (New Random().Next(1, 9999999)).ToString("0000000")
        End Try
        Return newId
    End Function

    ' ==== OPSIONAL: hashing password (aktifkan di insert/update bila perlu) ====
    'Private Function HashPassword(plain As String) As String
    '    ' Kolom varchar(50) → gunakan Base64 SHA256 (~44 char)
    '    Using sha As Security.Cryptography.SHA256 = Security.Cryptography.SHA256.Create()
    '        Dim bytes = Text.Encoding.UTF8.GetBytes(plain)
    '        Dim hash = sha.ComputeHash(bytes)
    '        Return Convert.ToBase64String(hash)
    '    End Using
    'End Function

End Class