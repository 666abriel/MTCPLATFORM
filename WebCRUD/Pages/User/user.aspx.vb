Imports System.Data.SqlClient
Imports System.Data

Public Class user
    Inherits System.Web.UI.Page

    Private ReadOnly connStr As String = "Server=10.155.128.50; Database=DB_Drive1; User=automation; Password=Pass1234; TrustServerCertificate=True"

    ' ── Page Load ──────────────────────────────────────────────
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("Username") Is Nothing Then
            Response.Redirect("~/Pages/Auth/login.aspx") : Return
        End If
        If Not IsPostBack Then BindGrid()
    End Sub

    ' ── Toast helper ───────────────────────────────────────────
    Private Sub Toast(type As String, msg As String)
        Dim safe = msg.Replace("'", "\'").Replace(Chr(13), "").Replace(Chr(10), "")
        ScriptManager.RegisterStartupScript(Me, Me.GetType(),
            "toast_" & Guid.NewGuid().ToString("N"),
            $"showToast('{type}','{safe}');", True)
    End Sub

#Region "ADD USER"

    Protected Sub btnAdd_Click(sender As Object, e As EventArgs)
        Dim username As String = txtUsername.Text.Trim()
        Dim password As String = txtPassword.Text.Trim()
        Dim realName As String = txtName.Text.Trim()
        Dim levelStr As String = ddlRole.SelectedValue

        If String.IsNullOrEmpty(username) OrElse String.IsNullOrEmpty(password) OrElse
           String.IsNullOrEmpty(realName) OrElse String.IsNullOrEmpty(levelStr) Then
            Toast("error", "Please fill all fields!")
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "openPanel",
                "toggleAddPanel();", True)
            Return
        End If

        Dim levelId As Integer
        If Not Integer.TryParse(levelStr, levelId) OrElse levelId < 1 OrElse levelId > 7 Then
            Toast("error", "Role not valid!") : Return
        End If

        Try
            Using con As New SqlConnection(connStr)
                con.Open()

                ' Duplicate check
                Using cmdChk As New SqlCommand(
                    "SELECT 1 FROM dbo.tbl_User WHERE Username=@u", con)
                    cmdChk.Parameters.Add("@u", SqlDbType.VarChar, 50).Value = username
                    If cmdChk.ExecuteScalar() IsNot Nothing Then
                        Toast("error", "Username already registered!")
                        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "openPanel2",
                            "document.getElementById('addPanel').classList.add('open');", True)
                        Return
                    End If
                End Using

                ' Insert
                Using cmdIns As New SqlCommand(
                    "INSERT INTO dbo.tbl_User (ID,Username,[Password],[Name],Level_ID,CreatedAt,UpdatedAt) " &
                    "VALUES (@id,@u,@p,@n,@lvl,SYSUTCDATETIME(),SYSUTCDATETIME());", con)
                    cmdIns.Parameters.Add("@id", SqlDbType.NChar, 10).Value = GenerateUserId()
                    cmdIns.Parameters.Add("@u", SqlDbType.VarChar, 50).Value = username
                    cmdIns.Parameters.Add("@p", SqlDbType.VarChar, 50).Value = password
                    cmdIns.Parameters.Add("@n", SqlDbType.VarChar, 50).Value = realName
                    cmdIns.Parameters.Add("@lvl", SqlDbType.Int).Value = levelId
                    cmdIns.ExecuteNonQuery()
                End Using
            End Using

            ClearForm()
            BindGrid()
            Toast("success", "User added successfully!")
            ' Close add panel after success
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "closePanel",
                "closeAddPanel();", True)

        Catch ex As Exception
            Toast("error", "Error: " & ex.Message)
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

#End Region

#Region "FILTER"

    Protected Sub btnFilter_Click(sender As Object, e As EventArgs)
        Dim filterBy As String = ddlFilterBy.SelectedValue        ' name | username | role
        Dim keyword As String = txtFilterKeyword.Text.Trim()
        Dim roleVal As String = ddlFilterRole.SelectedValue
        LoadGridFiltered(filterBy, keyword, roleVal)
    End Sub

    Protected Sub btnFilterClear_Click(sender As Object, e As EventArgs)
        txtFilterKeyword.Text = ""
        ddlFilterRole.SelectedIndex = 0
        ddlFilterBy.SelectedValue = "name"
        BindGrid()
    End Sub

    Private Sub LoadGridFiltered(filterBy As String, keyword As String, roleVal As String)
        Dim sql As String = "SELECT ID, Username, [Name], Level_ID FROM dbo.tbl_User WHERE 1=1"

        Select Case filterBy
            Case "name"
                If Not String.IsNullOrWhiteSpace(keyword) Then sql &= " AND [Name] LIKE '%'+@kw+'%'"
            Case "username"
                If Not String.IsNullOrWhiteSpace(keyword) Then sql &= " AND Username LIKE '%'+@kw+'%'"
            Case "role"
                If Not String.IsNullOrWhiteSpace(roleVal) Then sql &= " AND Level_ID=@role"
        End Select

        sql &= " ORDER BY [Name]"

        Dim dt As New DataTable()
        Using con As New SqlConnection(connStr)
            Using cmd As New SqlCommand(sql, con)
                If filterBy <> "role" AndAlso Not String.IsNullOrWhiteSpace(keyword) Then
                    cmd.Parameters.Add("@kw", SqlDbType.VarChar, 100).Value = keyword
                End If
                If filterBy = "role" AndAlso Not String.IsNullOrWhiteSpace(roleVal) Then
                    Dim rid As Integer
                    If Integer.TryParse(roleVal, rid) Then
                        cmd.Parameters.Add("@role", SqlDbType.Int).Value = rid
                    End If
                End If
                Using da As New SqlDataAdapter(cmd)
                    da.Fill(dt)
                End Using
            End Using
        End Using

        gvUsers.DataSource = dt
        gvUsers.DataBind()
    End Sub

#End Region

#Region "GRID"

    Private Sub BindGrid()
        Dim dt As New DataTable()
        Using con As New SqlConnection(connStr)
            Using cmd As New SqlCommand(
                "SELECT ID, Username, [Name], Level_ID FROM dbo.tbl_User ORDER BY [Name];", con)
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
                    Dim li = ddl.Items.FindByValue(Convert.ToString(drv("Level_ID")))
                    If li IsNot Nothing Then ddl.ClearSelection() : li.Selected = True
                End If
            End If
        End If
    End Sub

    Protected Sub gvUsers_RowUpdating(sender As Object, e As GridViewUpdateEventArgs)
        Dim row As GridViewRow = gvUsers.Rows(e.RowIndex)
        Dim idKey As String = Convert.ToString(gvUsers.DataKeys(e.RowIndex).Value)

        Dim txtNm = TryCast(row.FindControl("txtEditName"), TextBox)
        Dim txtPass = TryCast(row.FindControl("txtEditPassword"), TextBox)
        Dim ddl = TryCast(row.FindControl("ddlEditRole"), DropDownList)

        Dim newName As String = If(txtNm IsNot Nothing, txtNm.Text.Trim(), "")
        Dim newRole As Integer = 0
        If ddl IsNot Nothing Then Integer.TryParse(ddl.SelectedValue, newRole)

        Dim changePassword As Boolean = (txtPass IsNot Nothing AndAlso
                                         Not String.IsNullOrWhiteSpace(txtPass.Text))

        Dim sql As String = If(changePassword,
            "UPDATE dbo.tbl_User SET [Password]=@p,[Name]=@n,Level_ID=@lvl,UpdatedAt=SYSUTCDATETIME() WHERE ID=@id;",
            "UPDATE dbo.tbl_User SET [Name]=@n,Level_ID=@lvl,UpdatedAt=SYSUTCDATETIME() WHERE ID=@id;")

        Try
            Using con As New SqlConnection(connStr)
                con.Open()
                Using cmd As New SqlCommand(sql, con)
                    cmd.Parameters.Add("@id", SqlDbType.NChar, 10).Value = idKey
                    cmd.Parameters.Add("@n", SqlDbType.VarChar, 50).Value = newName
                    cmd.Parameters.Add("@lvl", SqlDbType.Int).Value = newRole
                    If changePassword Then
                        cmd.Parameters.Add("@p", SqlDbType.VarChar, 50).Value = txtPass.Text.Trim()
                    End If
                    cmd.ExecuteNonQuery()
                End Using
            End Using

            gvUsers.EditIndex = -1
            BindGrid()
            Toast("success", "User updated successfully!")

        Catch ex As Exception
            Toast("error", "Error: " & ex.Message)
        End Try
    End Sub

    Protected Sub gvUsers_RowDeleting(sender As Object, e As GridViewDeleteEventArgs)
        Dim idKey As String = Convert.ToString(gvUsers.DataKeys(e.RowIndex).Value)
        Try
            Using con As New SqlConnection(connStr)
                con.Open()
                Using cmd As New SqlCommand("DELETE FROM dbo.tbl_User WHERE ID=@id;", con)
                    cmd.Parameters.Add("@id", SqlDbType.NChar, 10).Value = idKey
                    cmd.ExecuteNonQuery()
                End Using
            End Using
            BindGrid()
            Toast("success", "User deleted successfully!")
        Catch ex As Exception
            Toast("error", "Error: " & ex.Message)
        End Try
    End Sub

    Protected Sub gvUsers_PreRender(sender As Object, e As EventArgs)
        If gvUsers.HeaderRow IsNot Nothing Then
            gvUsers.HeaderRow.TableSection = TableRowSection.TableHeader
        End If
    End Sub

#End Region

#Region "HELPERS"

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
        Dim newId As String = ""
        Try
            Using con As New SqlConnection(connStr)
                con.Open()
                Using cmd As New SqlCommand(
                    ";WITH T AS (
                        SELECT ID FROM dbo.tbl_User
                        WHERE LEFT(ID,3)='USR' AND ISNUMERIC(SUBSTRING(ID,4,7))=1
                     )
                     SELECT TOP 1 CAST(SUBSTRING(ID,4,7) AS INT)
                     FROM T ORDER BY CAST(SUBSTRING(ID,4,7) AS INT) DESC;", con)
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

#End Region

End Class