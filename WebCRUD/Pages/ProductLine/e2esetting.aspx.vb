Imports System.Web.Services
Imports System.Configuration
Imports System.Data
Imports System.Data.SqlClient
Imports System.Reflection

Public Class e2esetting
    Inherits System.Web.UI.Page

    Dim connStr As String = "Server=10.155.128.50; Database=E2E_Traceability; User=automation; Password=Pass1234; TrustServerCertificate=True"
    Dim connStr2 As String = "Server=10.155.128.50; Database=DB_Drive1; User=automation; Password=Pass1234; TrustServerCertificate=True"

    ' ── Page Load ──────────────────────────────────────────────────
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("Username") Is Nothing Then
            Response.Redirect("~/Pages/Auth/login.aspx")
            Return
        End If

        If Not IsPostBack Then
            SetStep("bomwp")
            BindLineList()
            ddlSearchBy.SelectedValue = "line"
            wrapLine.Visible = True
            wrapRef.Visible = False
            BindGrid()
        End If
    End Sub

#Region "SELECTION"

    Private Sub SetStep(stepb As String)
        pnlBOMWP.Visible = (stepb = "bomwp")
        pnl2.Visible = (stepb = "pnl2")
        pnlBOMWP.Update()
        pnl2.Update()

        btnBOMWPpnl.CssClass = "step-btn inactive"
        btnPnl2.CssClass = "step-btn inactive"

        If stepb = "bomwp" Then btnBOMWPpnl.CssClass = "step-btn active"
        If stepb = "pnl2" Then btnPnl2.CssClass = "step-btn active"
    End Sub

    Protected Sub btnBOMWPpnl_Click(sender As Object, e As EventArgs)
        SetStep("bomwp")
    End Sub

    Protected Sub btnPnl2_Click(sender As Object, e As EventArgs)
        SetStep("pnl2")
    End Sub

#End Region

#Region "BOMWP — Grid helpers"

    ' Load Line DDL (shared by Search + Add)
    Private Sub BindLineList()
        Dim dt As New DataTable()
        Using con As New SqlConnection(connStr)
            Using cmd As New SqlCommand(
                "SELECT DISTINCT [Line] FROM [dbo].[Tbl_BOMWP_Version] " &
                "WHERE ISNULL([Line],'') <> '' ORDER BY [Line];", con)
                Using da As New SqlDataAdapter(cmd)
                    da.Fill(dt)
                End Using
            End Using
        End Using

        ' Search DDL
        ddlLine.DataSource = dt
        ddlLine.DataTextField = "Line"
        ddlLine.DataValueField = "Line"
        ddlLine.DataBind()
        ddlLine.Items.Insert(0, New ListItem("-- Choose Line --", ""))

        ' Add Modal DDL
        ddlAddLine.DataSource = dt
        ddlAddLine.DataTextField = "Line"
        ddlAddLine.DataValueField = "Line"
        ddlAddLine.DataBind()
        ddlAddLine.Items.Insert(0, New ListItem("-- Select Line --", ""))
    End Sub

    Private Sub BindGrid(Optional filterBy As String = "line",
                         Optional filterVal As String = "")
        filterBy = If(String.IsNullOrWhiteSpace(filterBy), "", filterBy.Trim().ToLowerInvariant())
        filterVal = If(String.IsNullOrWhiteSpace(filterVal), "", filterVal.Trim())

        Dim sql As String =
            "SELECT [id],[Line],[Reference],[BOM],[WP] " &
            "FROM [dbo].[Tbl_BOMWP_Version] /**where**/ ORDER BY [Line],[Reference];"

        Dim whereClause As String = ""
        If Not String.IsNullOrWhiteSpace(filterVal) Then
            Select Case filterBy
                Case "line" : whereClause = "WHERE [Line] = @v"
                Case "reference" : whereClause = "WHERE [Reference] LIKE @v + '%'"
            End Select
        End If
        sql = sql.Replace("/**where**/", whereClause)

        Dim dt As New DataTable()
        Using con As New SqlConnection(connStr)
            Using cmd As New SqlCommand(sql, con)
                If Not String.IsNullOrWhiteSpace(whereClause) Then
                    cmd.Parameters.Add("@v", SqlDbType.VarChar, 200).Value = filterVal
                End If
                Using da As New SqlDataAdapter(cmd)
                    da.Fill(dt)
                End Using
            End Using
        End Using

        gvBOMWP.DataSource = dt
        gvBOMWP.DataBind()
        pnlBOMWP.Update()
    End Sub

    ' Helper: get all Lines as DataTable for inline DDL
    Private Function GetAllLines() As DataTable
        Dim dt As New DataTable()
        Using con As New SqlConnection(connStr)
            Using cmd As New SqlCommand(
                "SELECT DISTINCT [Line] FROM [dbo].[Tbl_BOMWP_Version] " &
                "WHERE ISNULL([Line],'') <> '' ORDER BY [Line];", con)
                Using da As New SqlDataAdapter(cmd)
                    da.Fill(dt)
                End Using
            End Using
        End Using
        Return dt
    End Function

#End Region

#Region "BOMWP — Search / Filter"

    Protected Sub ddlSearchBy_SelectedIndexChanged(sender As Object, e As EventArgs)
        Dim by As String = ddlSearchBy.SelectedValue
        wrapLine.Visible = (by = "line")
        wrapRef.Visible = (by <> "line")
        pnlBOMWP.Update()
    End Sub

    Protected Sub btnSearch_Click(sender As Object, e As EventArgs)
        Dim by As String = ddlSearchBy.SelectedValue
        Dim val As String = If(by = "line", ddlLine.SelectedValue, txtReference.Text.Trim())
        gvBOMWP.PageIndex = 0
        BindGrid(by, val)
    End Sub

    Protected Sub btnClear_Click(sender As Object, e As EventArgs)
        ddlSearchBy.SelectedValue = "line"
        wrapLine.Visible = True
        wrapRef.Visible = False
        txtReference.Text = ""
        ddlLine.SelectedIndex = 0
        gvBOMWP.PageIndex = 0
        BindGrid()
    End Sub

    Protected Sub gvBOMWP_PageIndexChanging(sender As Object, e As GridViewPageEventArgs)
        gvBOMWP.PageIndex = e.NewPageIndex
        Dim by As String = ddlSearchBy.SelectedValue
        Dim val As String = If(by = "line", ddlLine.SelectedValue, txtReference.Text.Trim())
        BindGrid(by, val)
    End Sub

#End Region

#Region "BOMWP — Edit / Update / Delete"

    Protected Sub gvBOMWP_RowEditing(sender As Object, e As GridViewEditEventArgs)
        gvBOMWP.EditIndex = e.NewEditIndex
        Dim by As String = ddlSearchBy.SelectedValue
        Dim val As String = If(by = "line", ddlLine.SelectedValue, txtReference.Text.Trim())
        BindGrid(by, val)
    End Sub

    Protected Sub gvBOMWP_RowCancelingEdit(sender As Object, e As GridViewCancelEditEventArgs)
        gvBOMWP.EditIndex = -1
        Dim by As String = ddlSearchBy.SelectedValue
        Dim val As String = If(by = "line", ddlLine.SelectedValue, txtReference.Text.Trim())
        BindGrid(by, val)
    End Sub

    ' ── RowDataBound: populate ddlEditLine when row is in edit mode ──
    Protected Sub gvBOMWP_RowDataBound(sender As Object, e As GridViewRowEventArgs)
        If e.Row.RowType = DataControlRowType.DataRow Then

            ' Populate inline Line DDL in edit mode
            If (e.Row.RowState And DataControlRowState.Edit) = DataControlRowState.Edit Then
                Dim ddl As DropDownList = TryCast(e.Row.FindControl("ddlEditLine"), DropDownList)
                If ddl IsNot Nothing Then
                    Dim dt As DataTable = GetAllLines()
                    ddl.DataSource = dt
                    ddl.DataTextField = "Line"
                    ddl.DataValueField = "Line"
                    ddl.DataBind()
                    ddl.Items.Insert(0, New ListItem("-- Select Line --", ""))

                    ' Pre-select current value
                    Dim drv As DataRowView = TryCast(e.Row.DataItem, DataRowView)
                    If drv IsNot Nothing Then
                        Dim curLine As String = drv("Line").ToString()
                        Dim item As ListItem = ddl.Items.FindByValue(curLine)
                        If item IsNot Nothing Then item.Selected = True
                    End If
                End If
            End If

            ' Hide Delete for non-admin
            Dim btnDel As Button = TryCast(e.Row.FindControl("btnDelete"), Button)
            If btnDel IsNot Nothing Then btnDel.Visible = IsAdmin
        End If
    End Sub

    ' ── RowUpdating ────────────────────────────────────────────────
    Protected Sub gvBOMWP_RowUpdating(sender As Object, e As GridViewUpdateEventArgs)
        e.Cancel = True   ' manual handling

        Dim rowIndex As Integer = e.RowIndex
        Dim id As Integer = Convert.ToInt32(gvBOMWP.DataKeys(rowIndex).Value)
        Dim row As GridViewRow = gvBOMWP.Rows(rowIndex)

        ' Get controls
        Dim ddlLine2 As DropDownList = TryCast(row.FindControl("ddlEditLine"), DropDownList)
        Dim hfRef As HiddenField = TryCast(row.FindControl("hfEditRef"), HiddenField)
        Dim txtBOM2 As TextBox = TryCast(row.FindControl("txtBOM"), TextBox)
        Dim txtWP2 As TextBox = TryCast(row.FindControl("txtWP"), TextBox)

        If ddlLine2 Is Nothing OrElse txtBOM2 Is Nothing OrElse txtWP2 Is Nothing Then
            ShowToast("error", "Edit controls not found.")
            Return
        End If

        Dim vLine As String = ddlLine2.SelectedValue.Trim()
        Dim vRef As String = If(hfRef IsNot Nothing, hfRef.Value.Trim(), "")
        Dim vBOM As String = txtBOM2.Text.Trim()
        Dim vWP As String = txtWP2.Text.Trim()

        If String.IsNullOrWhiteSpace(vLine) Then
            ShowToast("error", "Line must be filled.")
            Return
        End If

        ' ── Read old values ────────────────────────────────────────
        Dim oldLine As String = "", oldBOM As String = "", oldWP As String = ""
        Try
            Using con As New SqlConnection(connStr)
                con.Open()
                Using sel As New SqlCommand(
                    "SELECT [Line],[BOM],[WP] FROM [dbo].[Tbl_BOMWP_Version] WHERE [id]=@Id;", con)
                    sel.Parameters.Add("@Id", SqlDbType.Int).Value = id
                    Using r = sel.ExecuteReader()
                        If r.Read() Then
                            oldLine = If(r.IsDBNull(0), "", r.GetValue(0).ToString())
                            oldBOM = If(r.IsDBNull(1), "", r.GetValue(1).ToString())
                            oldWP = If(r.IsDBNull(2), "", r.GetValue(2).ToString())
                        Else
                            ShowToast("error", "Data tidak ditemukan.")
                            Return
                        End If
                    End Using
                End Using
            End Using
        Catch ex As Exception
            ShowToast("error", "Fail read data: " & ex.Message)
            Return
        End Try

        ' ── Execute UPDATE ─────────────────────────────────────────
        Try
            Using con As New SqlConnection(connStr)
                con.Open()
                Using upd As New SqlCommand(
                    "UPDATE [dbo].[Tbl_BOMWP_Version] " &
                    "SET [Line]=@Line,[BOM]=@BOM,[WP]=@WP " &
                    "WHERE [id]=@Id;", con)
                    upd.Parameters.Add("@Line", SqlDbType.NVarChar, 255).Value = vLine
                    upd.Parameters.Add("@BOM", SqlDbType.NVarChar, 255).Value = If(String.IsNullOrEmpty(vBOM), CType(DBNull.Value, Object), vBOM)
                    upd.Parameters.Add("@WP", SqlDbType.NVarChar, 255).Value = If(String.IsNullOrEmpty(vWP), CType(DBNull.Value, Object), vWP)
                    upd.Parameters.Add("@Id", SqlDbType.Int).Value = id
                    Dim affected = upd.ExecuteNonQuery()
                    If affected <> 1 Then
                        ShowToast("error", "Update gagal: tidak ada baris terpengaruh.")
                        Return
                    End If
                End Using
            End Using
        Catch ex As Exception
            ShowToast("error", "Fail to update: " & ex.Message)
            Return
        End Try

        ' ── History logging ────────────────────────────────────────
        Try
            Dim editId As String = GenEditId()
            Dim uid As String = GetUserId()

            Dim changes As New List(Of Tuple(Of String, String, String))()
            If Not String.Equals(oldLine, vLine, StringComparison.OrdinalIgnoreCase) Then
                changes.Add(Tuple.Create("Line", oldLine, vLine))
            End If
            If Not String.Equals(If(oldBOM, ""), If(vBOM, ""), StringComparison.Ordinal) Then
                changes.Add(Tuple.Create("BOM", oldBOM, vBOM))
            End If
            If Not String.Equals(If(oldWP, ""), If(vWP, ""), StringComparison.Ordinal) Then
                changes.Add(Tuple.Create("WP", oldWP, vWP))
            End If

            If changes.Count > 0 Then
                Using con2 As New SqlConnection(connStr2)
                    con2.Open()
                    For Each c In changes
                        Using cmdH As New SqlCommand(
                            "INSERT INTO [dbo].[tbl_HistoryWeb] " &
                            "([edit_id],[user_id],[product_id],[dateAt],[pageCat],[histCat],[nameVal],[oldVal],[newVal]) " &
                            "VALUES (@eid,@uid,@pid,GETDATE(),@pcat,@hcat,@nval,@oval,@nval2);", con2)
                            cmdH.Parameters.Add("@eid", SqlDbType.VarChar, 64).Value = editId
                            cmdH.Parameters.Add("@uid", SqlDbType.VarChar, 128).Value = uid
                            cmdH.Parameters.Add("@pid", SqlDbType.Int).Value = id        ' ← fixed: was txtRef object
                            cmdH.Parameters.Add("@pcat", SqlDbType.VarChar, 64).Value = PAGE_CAT
                            cmdH.Parameters.Add("@hcat", SqlDbType.VarChar, 64).Value = "editproduct"
                            cmdH.Parameters.Add("@nval", SqlDbType.NVarChar, 200).Value = c.Item1   ' field name
                            cmdH.Parameters.Add("@oval", SqlDbType.NVarChar, 4000).Value = If(String.IsNullOrEmpty(c.Item2), CType(DBNull.Value, Object), c.Item2)
                            cmdH.Parameters.Add("@nval2", SqlDbType.NVarChar, 4000).Value = If(String.IsNullOrEmpty(c.Item3), CType(DBNull.Value, Object), c.Item3)
                            cmdH.ExecuteNonQuery()
                        End Using
                    Next
                End Using
            End If
        Catch
            ' History failure must not block main operation
        End Try

        gvBOMWP.EditIndex = -1
        Dim by As String = ddlSearchBy.SelectedValue
        Dim val As String = If(by = "line", ddlLine.SelectedValue, txtReference.Text.Trim())
        BindGrid(by, val)
        ShowToast("success", "Update Success!")
    End Sub

    ' ── RowDeleting ────────────────────────────────────────────────
    Protected Sub gvBOMWP_RowDeleting(sender As Object, e As GridViewDeleteEventArgs)
        If Not IsAdmin Then
            e.Cancel = True
            ShowToast("error", "Only Administrator can delete data.")
            Return
        End If

        Dim id As Integer = Convert.ToInt32(gvBOMWP.DataKeys(e.RowIndex).Value)

        Dim refToDelete As String = Nothing
        Using con As New SqlConnection(connStr)
            con.Open()
            Using sel As New SqlCommand(
                "SELECT [Reference] FROM [dbo].[Tbl_BOMWP_Version] WHERE [id]=@Id;", con)
                sel.Parameters.Add("@Id", SqlDbType.Int).Value = id
                Dim o = sel.ExecuteScalar()
                If o IsNot Nothing AndAlso o IsNot DBNull.Value Then refToDelete = CStr(o)
            End Using
            Using cmd As New SqlCommand(
                "DELETE FROM [dbo].[Tbl_BOMWP_Version] WHERE [id]=@Id;", con)
                cmd.Parameters.Add("@Id", SqlDbType.Int).Value = id
                cmd.ExecuteNonQuery()
            End Using
        End Using

        InsertHistoryRow(GenEditId(), GetUserId(), id, "deleteproduct", "Reference", refToDelete, Nothing)

        Dim by As String = ddlSearchBy.SelectedValue
        Dim val As String = If(by = "line", ddlLine.SelectedValue, txtReference.Text.Trim())
        BindGrid(by, val)
        ShowToast("success", "Data deleted.")
    End Sub

    Protected Sub gvBOMWP_PreRender(sender As Object, e As EventArgs)
        If gvBOMWP.HeaderRow IsNot Nothing Then
            gvBOMWP.HeaderRow.TableSection = TableRowSection.TableHeader
        End If
    End Sub

    Private ReadOnly Property IsAdmin As Boolean
        Get
            Dim role As String = If(TryCast(Session("Role"), String), "")
            Return Not String.IsNullOrWhiteSpace(role) AndAlso
                   role.Trim().ToLowerInvariant().Contains("admin")
        End Get
    End Property

#End Region

#Region "ADD PRODUCT"

    Protected Sub btnAdd_Click(sender As Object, e As EventArgs)
        ' Client-side validateAddForm() handles empty/numeric checks before postback
        ' Server handles only duplicate check + INSERT

        Dim vLine As String = ddlAddLine.SelectedValue.Trim()
        Dim vRef As String = txtAddReference.Text.Trim()
        Dim vBOM As Integer = 0
        Dim vWP As Integer = 0

        ' Server-side safeguard
        If String.IsNullOrWhiteSpace(vLine) OrElse String.IsNullOrWhiteSpace(vRef) Then
            ShowToast("error", "Line and Reference must be filled.") : Return
        End If
        If Not Integer.TryParse(txtAddBOM.Text.Trim(), vBOM) Then
            ShowToast("error", "BOM must numeric.") : Return
        End If
        If Not Integer.TryParse(txtAddWP.Text.Trim(), vWP) Then
            ShowToast("error", "Work Plan must numeric.") : Return
        End If

        ' ── Duplicate check (modal stays open via UpdatePanel partial postback) ─
        Dim isDuplicate As Boolean = False
        Using con As New SqlConnection(connStr)
            con.Open()
            Using chk As New SqlCommand(
                "SELECT COUNT(1) FROM [dbo].[Tbl_BOMWP_Version] " &
                "WHERE [Line]=@Line AND [Reference]=@Ref;", con)
                chk.Parameters.Add("@Line", SqlDbType.VarChar, 100).Value = vLine
                chk.Parameters.Add("@Ref", SqlDbType.VarChar, 200).Value = vRef
                isDuplicate = (Convert.ToInt32(chk.ExecuteScalar()) > 0)
            End Using
        End Using

        If isDuplicate Then
            ShowToast("error", "Product with Line and Reference already registered.")
            Return   ' UpdatePanel keeps modal open automatically
        End If

        ' ── INSERT ─────────────────────────────────────────────────
        Try
            Dim newId As Integer
            Using con As New SqlConnection(connStr)
                con.Open()
                Using ins As New SqlCommand(
                    "INSERT INTO [dbo].[Tbl_BOMWP_Version] ([Line],[Reference],[BOM],[WP]) " &
                    "VALUES (@Line,@Ref,@BOM,@WP); " &
                    "SELECT CAST(SCOPE_IDENTITY() AS INT);", con)
                    ins.Parameters.Add("@Line", SqlDbType.VarChar, 100).Value = vLine
                    ins.Parameters.Add("@Ref", SqlDbType.VarChar, 200).Value = vRef
                    ins.Parameters.Add("@BOM", SqlDbType.Int).Value = vBOM
                    ins.Parameters.Add("@WP", SqlDbType.Int).Value = vWP
                    newId = Convert.ToInt32(ins.ExecuteScalar())
                End Using
            End Using

            InsertHistoryRow(GenEditId(), GetUserId(), newId,
                             "addproduct", "reference", Nothing, vRef)

            Dim by As String = ddlSearchBy.SelectedValue
            Dim val As String = If(by = "line", ddlLine.SelectedValue, txtReference.Text.Trim())
            BindGrid(by, val)

            ClearAddForm()

            ' Toast success + close modal (partial postback → script runs)
            ScriptManager.RegisterStartupScript(
                Me, Me.GetType(), "closeAdd",
                "closeAddModal();", True)
            ShowToast("success", "Product added!")

        Catch ex As Exception
            ShowToast("error", "Fail to save: " & ex.Message.Replace("'", "").Replace(Chr(13), "").Replace(Chr(10), ""))
        End Try
    End Sub

    Private Sub ClearAddForm()
        ddlAddLine.SelectedIndex = 0
        txtAddReference.Text = ""
        txtAddBOM.Text = ""
        txtAddWP.Text = ""
    End Sub

#End Region

#Region "HELPERS"

    Private Const PAGE_CAT As String = "e2esetting"

    Private Function GetUserId() As String
        Dim u As String = TryCast(Session("Username"), String)
        Return If(String.IsNullOrWhiteSpace(u), "unknown", u)
    End Function

    Private Function GenEditId() As String
        Return Guid.NewGuid().ToString("N")
    End Function

    ' Shortcut: ScriptManager toast
    Private Sub ShowToast(type As String, msg As String)
        Dim safe = msg.Replace("'", "\'").Replace(Chr(13), "").Replace(Chr(10), "")
        ScriptManager.RegisterStartupScript(
            Me, Me.GetType(), "toast_" & Guid.NewGuid().ToString("N"),
            $"showToast('{type}','{safe}');", True)
    End Sub

    ' Shortcut: keep modal open after postback
    Private Sub ShowModal(fnName As String)
        ScriptManager.RegisterStartupScript(
            Me, Me.GetType(), "modal_" & Guid.NewGuid().ToString("N"),
            $"{fnName}();", True)
    End Sub

    ' Insert one row into tbl_HistoryWeb (connStr2)
    Private Sub InsertHistoryRow(editId As String,
                                 userId As String,
                                 productId As Integer,
                                 histCat As String,
                                 nameVal As String,
                                 oldVal As Object,
                                 newVal As Object)
        Try
            Using con2 As New SqlConnection(connStr2)
                con2.Open()
                Using cmd2 As New SqlCommand(
                    "INSERT INTO [dbo].[tbl_HistoryWeb] " &
                    "([edit_id],[user_id],[product_id],[dateAt],[pageCat],[histCat],[nameVal],[oldVal],[newVal]) " &
                    "VALUES (@eid,@uid,@pid,GETDATE(),@pcat,@hcat,@nval,@oval,@nval2);", con2)
                    cmd2.Parameters.Add("@eid", SqlDbType.VarChar, 64).Value = editId
                    cmd2.Parameters.Add("@uid", SqlDbType.VarChar, 128).Value = userId
                    cmd2.Parameters.Add("@pid", SqlDbType.Int).Value = productId
                    cmd2.Parameters.Add("@pcat", SqlDbType.VarChar, 64).Value = PAGE_CAT
                    cmd2.Parameters.Add("@hcat", SqlDbType.VarChar, 64).Value = histCat
                    cmd2.Parameters.Add("@nval", SqlDbType.NVarChar, 200).Value = nameVal
                    cmd2.Parameters.Add("@oval", SqlDbType.NVarChar, 4000).Value = If(oldVal Is Nothing, DBNull.Value, oldVal)
                    cmd2.Parameters.Add("@nval2", SqlDbType.NVarChar, 4000).Value = If(newVal Is Nothing, DBNull.Value, newVal)
                    cmd2.ExecuteNonQuery()
                End Using
            End Using
        Catch
            ' History failure must not block main operation
        End Try
    End Sub

#End Region

#Region "HISTORY PAGEMETHOD"

    <WebMethod()>
    Public Shared Function GetE2eHistory() As Object
        Dim CS2 As String = "Server=10.155.128.50; Database=DB_Drive1; User=automation; Password=Pass1234; TrustServerCertificate=True"
        Dim rows As New System.Collections.Generic.List(Of Object)
        Using cn As New SqlConnection(CS2)
            cn.Open()
            Using cmd As New SqlCommand(
                "SELECT TOP 500 dateAt, user_id, product_id, histCat, nameVal, oldVal, newVal " &
                "FROM [dbo].[tbl_HistoryWeb] WITH (NOLOCK) " &
                "WHERE pageCat = 'e2esetting' " &
                "ORDER BY dateAt DESC;", cn)
                Using rdr = cmd.ExecuteReader()
                    While rdr.Read()
                        rows.Add(New With {
                            .dt = If(rdr("dateAt") Is DBNull.Value, "", DirectCast(rdr("dateAt"), DateTime).ToString("yyyy-MM-dd HH:mm:ss")),
                            .user = If(rdr("user_id") Is DBNull.Value, "", rdr("user_id").ToString()),
                            .recordId = If(rdr("product_id") Is DBNull.Value, "", rdr("product_id").ToString()),
                            .action = If(rdr("histCat") Is DBNull.Value, "", rdr("histCat").ToString()),
                            .field = If(rdr("nameVal") Is DBNull.Value, "", rdr("nameVal").ToString()),
                            .oldVal = If(rdr("oldVal") Is DBNull.Value, "", rdr("oldVal").ToString()),
                            .newVal = If(rdr("newVal") Is DBNull.Value, "", rdr("newVal").ToString())
                        })
                    End While
                End Using
            End Using
        End Using
        Return rows
    End Function

    ' Stub handlers (kept to avoid compile errors if referenced from old markup)
    Protected Sub btnOpenHistory_Click(sender As Object, e As EventArgs) : End Sub
    Protected Sub btnSearchHistory_Click(sender As Object, e As EventArgs) : End Sub
    Protected Sub btnClearHistory_Click(sender As Object, e As EventArgs) : End Sub

#End Region

End Class