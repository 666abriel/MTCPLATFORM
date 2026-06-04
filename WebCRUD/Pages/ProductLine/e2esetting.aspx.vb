Imports System.Web.Services
Imports System.Configuration
Imports System.Data
Imports System.Data.SqlClient
Imports System.Reflection

Public Class e2esetting
    Inherits System.Web.UI.Page
    Dim connStr As String = "Server=10.155.128.50; Database=E2E_Traceability; User=automation; Password=Pass1234; TrustServerCertificate=True"
    Dim connStr2 As String = "Server=10.155.128.50; Database=DB_Drive1; User=automation; Password=Pass1234; TrustServerCertificate=True"

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("Username") Is Nothing Then
            Response.Redirect("~/Pages/Auth/login.aspx")
            Return
        End If

        If Not IsPostBack Then

            ' --- PAGES ---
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

        ' reset class
        btnBOMWPpnl.CssClass = "step-btn inactive"
        btnPnl2.CssClass = "step-btn inactive"

        If stepb = "traceability" Then btnBOMWPpnl.CssClass = "step-btn active"
        If stepb = "station" Then btnPnl2.CssClass = "step-btn active"

    End Sub

    Protected Sub btnBOMWPpnl_Click(sender As Object, e As EventArgs)
        SetStep("bomwp")
    End Sub

    Protected Sub btnPnl2_Click(sender As Object, e As EventArgs)
        SetStep("pnl2")
    End Sub

#End Region

#Region "BOMWP"

    Private Sub BindLineList()
        Using con As New SqlConnection(connStr)
            Using cmd As New SqlCommand("
            SELECT DISTINCT [Line]
            FROM [dbo].[Tbl_BOMWP_Version]
            WHERE ISNULL([Line],'') <> ''
            ORDER BY [Line];
        ", con)
                Dim dt As New DataTable()
                Using da As New SqlDataAdapter(cmd)
                    da.Fill(dt)
                End Using

                ' DDL untuk Search
                ddlLine.DataSource = dt
                ddlLine.DataTextField = "Line"
                ddlLine.DataValueField = "Line"
                ddlLine.DataBind()
                ddlLine.Items.Insert(0, New ListItem("-- Choose Line --", ""))

                ' DDL untuk Add
                ddlAddLine.DataSource = dt
                ddlAddLine.DataTextField = "Line"
                ddlAddLine.DataValueField = "Line"
                ddlAddLine.DataBind()
                ddlAddLine.Items.Insert(0, New ListItem("-- Select Line --", ""))
            End Using
        End Using
    End Sub

    Private Sub BindGrid(Optional filterBy As String = "line", Optional filterVal As String = "")
        Using con As New SqlConnection(connStr)
            Dim sql As String =
            "SELECT [id],[Line],[Reference],[BOM],[WP]
                FROM [dbo].[Tbl_BOMWP_Version]
                /**where**/
                ORDER BY [Line],[Reference];"

            Dim whereSql As String = ""

            filterBy = If(String.IsNullOrWhiteSpace(filterBy), "", filterBy).Trim().ToLowerInvariant()
            filterVal = If(String.IsNullOrWhiteSpace(filterVal), "", filterVal).Trim()

            If Not String.IsNullOrWhiteSpace(filterVal) Then
                Select Case filterBy
                    Case "line"
                        whereSql = "WHERE [Line] = @v"
                    Case "reference"
                        whereSql = "WHERE [Reference] LIKE @v + '%'"
                    Case Else
                        whereSql = ""
                End Select
            End If

            sql = sql.Replace("/**where**/", whereSql)

            Using cmd As New SqlCommand(sql, con)
                If Not String.IsNullOrWhiteSpace(whereSql) Then
                    If filterBy = "reference" Then
                        cmd.Parameters.Add("@v", SqlDbType.VarChar, 200).Value = filterVal
                    Else
                        cmd.Parameters.Add("@v", SqlDbType.VarChar, 100).Value = filterVal
                    End If
                End If

                Dim dt As New DataTable()
                Using da As New SqlDataAdapter(cmd)
                    da.Fill(dt)
                End Using

                gvBOMWP.DataSource = dt
                gvBOMWP.DataBind()

            End Using
        End Using

        pnlBOMWP.Update()
    End Sub

    Protected Sub ddlSearchBy_SelectedIndexChanged(sender As Object, e As EventArgs)
        Dim by As String = ddlSearchBy.SelectedValue
        If by = "line" Then
            wrapLine.Visible = True
            wrapRef.Visible = False
        Else
            wrapLine.Visible = False
            wrapRef.Visible = True
        End If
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
        pnlBOMWP.Update()
    End Sub

    Protected Sub gvBOMWP_PageIndexChanging(sender As Object, e As GridViewPageEventArgs)
        gvBOMWP.PageIndex = e.NewPageIndex
        Dim by As String = ddlSearchBy.SelectedValue
        Dim val As String = If(by = "line", ddlLine.SelectedValue, txtReference.Text.Trim())
        BindGrid(by, val)
    End Sub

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

    Protected Sub gvBOMWP_RowDeleting(sender As Object, e As GridViewDeleteEventArgs)
        If Not IsAdmin Then
            e.Cancel = True
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastNoRoleDel", "showToast('error','Only Administrator can delete the data.');", True)
            Return
        End If

        Dim id As Integer = Convert.ToInt32(gvBOMWP.DataKeys(e.RowIndex).Value)

        ' Ambil Reference untuk history sebelum delete
        Dim refToDelete As String = Nothing
        Using con As New SqlConnection(connStr)
            con.Open()
            Using sel As New SqlCommand("SELECT [Reference] FROM [dbo].[Tbl_BOMWP_Version] WHERE [id]=@Id;", con)
                sel.Parameters.Add("@Id", SqlDbType.Int).Value = id
                Dim o = sel.ExecuteScalar()
                If o IsNot Nothing AndAlso o IsNot DBNull.Value Then refToDelete = CStr(o)
            End Using

            ' Delete
            Using cmd As New SqlCommand("DELETE FROM [dbo].[Tbl_BOMWP_Version] WHERE [id] = @Id;", con)
                cmd.Parameters.Add("@Id", SqlDbType.Int).Value = id
                cmd.ExecuteNonQuery()
            End Using
        End Using

        ' History
        Dim editId As String = GenEditId()
        InsertHistoryRow(editId, GetUserId(), id, "deleteproduct", "Reference", refToDelete, Nothing)

        ' Refresh
        Dim by As String = ddlSearchBy.SelectedValue
        Dim val As String = If(by = "line", ddlLine.SelectedValue, txtReference.Text.Trim())
        BindGrid(by, val)
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastDelOk", "showToast('success','Data deleted.');", True)
    End Sub

    Protected Sub gvBOMWP_RowUpdating(sender As Object, e As GridViewUpdateEventArgs)
        ' Kita tangani manual, jangan pakai mekanisme auto
        e.Cancel = True

        ' 1) Ambil PK & baris edit
        Dim rowIndex As Integer = e.RowIndex
        Dim id As Integer = Convert.ToInt32(gvBOMWP.DataKeys(rowIndex).Value)
        Dim row As GridViewRow = gvBOMWP.Rows(rowIndex)

        ' 2) Ambil kontrol dari EditItemTemplate
        Dim txtLine As TextBox = TryCast(row.FindControl("txtLine"), TextBox)
        Dim txtRef As TextBox = TryCast(row.FindControl("txtRef"), TextBox)
        Dim txtBOM As TextBox = TryCast(row.FindControl("txtBOM"), TextBox)
        Dim txtWP As TextBox = TryCast(row.FindControl("txtWP"), TextBox)

        If txtLine Is Nothing OrElse txtRef Is Nothing OrElse txtBOM Is Nothing OrElse txtWP Is Nothing Then
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "updErrNoCtrl", "showToast('error','Control edit tidak ditemukan.');", True)
            Return
        End If

        ' 3) Nilai baru dari UI (semua sebagai STRING, sesuai tipe kolom NVARCHAR)
        Dim vLine As String = txtLine.Text.Trim()
        Dim vRef As String = txtRef.Text.Trim()
        Dim vBOM As String = txtBOM.Text.Trim()
        Dim vWP As String = txtWP.Text.Trim()

        If String.IsNullOrWhiteSpace(vLine) OrElse String.IsNullOrWhiteSpace(vRef) Then
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "updErrEmpty", "showToast('error','Line dan Reference wajib diisi.');", True)
            Return
        End If

        ' 4) Ambil nilai lama (sebagai STRING juga)
        Dim oldLine As String = Nothing, oldRef As String = Nothing
        Dim oldBOM As String = Nothing, oldWP As String = Nothing

        Try
            Using con As New SqlConnection(connStr)
                con.Open()

                ' 4a. Baca nilai lama
                Using sel As New SqlCommand("
                    SELECT [Line],[Reference],[BOM],[WP]
                    FROM [dbo].[Tbl_BOMWP_Version]
                    WHERE [id] = @Id;", con)
                    sel.Parameters.Add("@Id", SqlDbType.Int).Value = id
                    Using r = sel.ExecuteReader()
                        If r.Read() Then
                            oldLine = If(r.IsDBNull(0), "", Convert.ToString(r.GetValue(0)))
                            oldRef = If(r.IsDBNull(1), "", Convert.ToString(r.GetValue(1)))
                            oldBOM = If(r.IsDBNull(2), "", Convert.ToString(r.GetValue(2)))
                            oldWP = If(r.IsDBNull(3), "", Convert.ToString(r.GetValue(3)))
                        Else
                            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "updErrNoRow", "showToast('error','Data tidak ditemukan.');", True)
                            Return
                        End If
                    End Using
                End Using

                ' 4b. Update (perhatikan tipe parameter: NVARCHAR)
                Using upd As New SqlCommand("
                    UPDATE [dbo].[Tbl_BOMWP_Version]
                       SET [Line]=@Line, [Reference]=@Ref, [BOM]=@BOM, [WP]=@WP
                     WHERE [id]=@Id;", con)

                    upd.Parameters.Add("@Line", SqlDbType.NVarChar, 255).Value = vLine
                    upd.Parameters.Add("@Ref", SqlDbType.NVarChar, 255).Value = vRef
                    upd.Parameters.Add("@BOM", SqlDbType.NVarChar, 255).Value = If(String.IsNullOrEmpty(vBOM), CType(DBNull.Value, Object), vBOM)
                    upd.Parameters.Add("@WP", SqlDbType.NVarChar, 255).Value = If(String.IsNullOrEmpty(vWP), CType(DBNull.Value, Object), vWP)
                    upd.Parameters.Add("@Id", SqlDbType.Int).Value = id

                    Dim rows = upd.ExecuteNonQuery()
                    If rows <> 1 Then
                        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "updErrAffect", "showToast('error','Update gagal: baris tidak terpengaruh.');", True)
                        Return
                    End If
                End Using
            End Using
        Catch ex As Exception
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "updErrEx", "showToast('error','Gagal update: " & Server.HtmlEncode(ex.Message) & "');", True)
            Return
        End Try

        ' 5) HISTORY (connStr2) — satu editId untuk semua perubahan
        Try
            Dim editId As String = Guid.NewGuid().ToString("N")
            Dim uid As String = GetUserId()

            Dim changes As New List(Of Tuple(Of String, String, String))()
            If Not String.Equals(oldLine, vLine, StringComparison.OrdinalIgnoreCase) Then
                changes.Add(Tuple.Create("Line", oldLine, vLine))
            End If
            If Not String.Equals(oldRef, vRef, StringComparison.Ordinal) Then
                changes.Add(Tuple.Create("Reference", oldRef, vRef))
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
                        Using cmdH As New SqlCommand("
                            INSERT INTO [dbo].[tbl_HistoryWeb]
                                ([edit_id],[user_id],[product_id],[dateAt],[pageCat],[histCat],[nameVal],[oldVal],[newVal])
                            VALUES
                                (@edit_id,@user_id,@product_id,GETDATE(),@pageCat,@histCat,@nameVal,@oldVal,@newVal);", con2)

                            cmdH.Parameters.Add("@edit_id", SqlDbType.VarChar, 64).Value = editId
                            cmdH.Parameters.Add("@user_id", SqlDbType.VarChar, 128).Value = uid
                            cmdH.Parameters.Add("@product_id", SqlDbType.Int).Value = txtRef 'id
                            cmdH.Parameters.Add("@pageCat", SqlDbType.VarChar, 64).Value = "e2esetting"
                            cmdH.Parameters.Add("@histCat", SqlDbType.VarChar, 64).Value = "editproduct"
                            cmdH.Parameters.Add("@nameVal", SqlDbType.NVarChar, 200).Value = c.Item1
                            cmdH.Parameters.Add("@oldVal", SqlDbType.NVarChar, 4000).Value = If(String.IsNullOrEmpty(c.Item2), CType(DBNull.Value, Object), c.Item2)
                            cmdH.Parameters.Add("@newVal", SqlDbType.NVarChar, 4000).Value = If(String.IsNullOrEmpty(c.Item3), CType(DBNull.Value, Object), c.Item3)
                            cmdH.ExecuteNonQuery()
                        End Using
                    Next
                End Using
            End If
        Catch
            ' Biarkan kalau logging gagal—tidak mengganggu operasi utama
        End Try

        ' 6) Keluar edit mode + refresh grid
        gvBOMWP.EditIndex = -1
        Dim by As String = ddlSearchBy.SelectedValue
        Dim val As String = If(by = "line", ddlLine.SelectedValue, txtReference.Text.Trim())
        BindGrid(by, val)

        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "updOK", "showToast('success','Update success!.');", True)
    End Sub

    Protected Sub gvBOMWP_RowDataBound(sender As Object, e As GridViewRowEventArgs)
        If e.Row.RowType = DataControlRowType.DataRow Then
            ' Atur visibilitas Delete berdasarkan role
            Dim btnDelete = TryCast(e.Row.FindControl("btnDelete"), LinkButton)
            If btnDelete IsNot Nothing Then btnDelete.Visible = IsAdmin
        End If
    End Sub

    Protected Sub gvBOMWP_PreRender(sender As Object, e As EventArgs)
        If gvBOMWP.HeaderRow IsNot Nothing Then
            gvBOMWP.HeaderRow.TableSection = TableRowSection.TableHeader
        End If
    End Sub

    Private ReadOnly Property IsAdmin As Boolean
        Get
            Dim role As String = If(TryCast(Session("Role"), String), "")
            Return Not String.IsNullOrWhiteSpace(role) AndAlso role.Trim().ToLowerInvariant().Contains("admin")
        End Get
    End Property

#End Region

#Region "ADD PRODUCT BOMWP"
    Protected Sub btnAdd_Click(sender As Object, e As EventArgs)
        Dim vLine As String = ddlAddLine.SelectedValue.Trim()
        Dim vRef As String = txtAddReference.Text.Trim()
        Dim vBOM As Integer
        Dim vWP As Integer

        If String.IsNullOrWhiteSpace(vLine) OrElse String.IsNullOrWhiteSpace(vRef) Then
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastAddEmpty",
                "showToast('error','Line dan Reference wajib diisi.'); openAddModal();", True)
            Exit Sub
        End If
        If Not Integer.TryParse(txtAddBOM.Text.Trim(), vBOM) Then
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastAddBOM",
                "showToast('error','BOM harus numerik.'); openAddModal();", True)
            Exit Sub
        End If
        If Not Integer.TryParse(txtAddWP.Text.Trim(), vWP) Then
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastAddWP",
                "showToast('error','WP harus numerik.'); openAddModal();", True)
            Exit Sub
        End If

        Try
            Using con As New SqlConnection(connStr)
                con.Open()

                ' Cek duplikat (Line + Reference) — tetap
                Using chk As New SqlCommand("
            SELECT COUNT(1)
            FROM [dbo].[Tbl_BOMWP_Version]
            WHERE [Line] = @Line AND [Reference] = @Ref;
        ", con)
                    chk.Parameters.Add("@Line", SqlDbType.VarChar, 100).Value = vLine
                    chk.Parameters.Add("@Ref", SqlDbType.VarChar, 200).Value = vRef
                    Dim exists As Integer = Convert.ToInt32(chk.ExecuteScalar())
                    If exists > 0 Then
                        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastDup",
                    "showToast('error','Produk dengan Line & Reference tersebut sudah ada.'); openAddModal();", True)
                        Exit Sub
                    End If
                End Using

                ' === INSERT + ambil ID baru ===
                Dim newId As Integer
                Using ins As New SqlCommand("
                    INSERT INTO [dbo].[Tbl_BOMWP_Version] ([Line],[Reference],[BOM],[WP])
                    VALUES (@Line,@Ref,@BOM,@WP);
                    SELECT CAST(SCOPE_IDENTITY() AS INT);
                ", con)
                    ins.Parameters.Add("@Line", SqlDbType.VarChar, 100).Value = vLine
                    ins.Parameters.Add("@Ref", SqlDbType.VarChar, 200).Value = vRef
                    ins.Parameters.Add("@BOM", SqlDbType.Int).Value = vBOM
                    ins.Parameters.Add("@WP", SqlDbType.Int).Value = vWP
                    newId = Convert.ToInt32(ins.ExecuteScalar())
                End Using

                ' === HISTORY: ADD (pakai Reference) ===
                Dim editId As String = GenEditId()
                InsertHistoryRow(editId,
                                 GetUserId(),
                                 newId,            ' product_id tetap ID baris
                                 "addproduct",
                                 "reference",      ' sesuai permintaan
                                 Nothing,          ' oldVal = NULL
                                 vRef)             ' newVal = Reference yang didaftarkan
            End Using

            Dim by As String = ddlSearchBy.SelectedValue
            Dim val As String = If(by = "line", ddlLine.SelectedValue, txtReference.Text.Trim())
            BindGrid(by, val)

            ClearAddForm()

        Catch ex As Exception
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastAddErr",
        "showToast('error','Gagal menambah product: " & ex.Message.Replace("'", "\'") & "'); openAddModal();", True)
        End Try
    End Sub

    Private Sub ClearAddForm()
        ddlAddLine.SelectedIndex = 0
        txtAddReference.Text = ""
        txtAddBOM.Text = ""
        txtAddWP.Text = ""
    End Sub

#End Region

#Region "HISTORY UPLOAD"

    Private Const PAGE_CAT As String = "e2esetting"

    Private Function GetUserId() As String
        Dim u As String = TryCast(Session("Username"), String)
        If String.IsNullOrWhiteSpace(u) Then u = "unknown"
        Return u
    End Function

    Private Function GenEditId() As String
        Return Guid.NewGuid().ToString("N")
    End Function

    Private Sub InsertHistoryRow(editId As String,
                             userId As String,
                             productId As Integer,      ' tetap isi PK produk
                             histCat As String,         ' addproduct | editproduct | deleteproduct
                             nameVal As String,         ' "reference" atau nama kolom
                             oldVal As Object,          ' Nothing -> NULL
                             newVal As Object)
        Try
            Using con2 As New SqlClient.SqlConnection(connStr2)
                Using cmd2 As New SqlClient.SqlCommand("
                INSERT INTO [dbo].[tbl_HistoryWeb]
                    ([edit_id],[user_id],[product_id],[dateAt],[pageCat],[histCat],[nameVal],[oldVal],[newVal])
                VALUES
                    (@edit_id,@user_id,@product_id,GETDATE(),@pageCat,@histCat,@nameVal,@oldVal,@newVal);
            ", con2)
                    cmd2.Parameters.Add("@edit_id", SqlDbType.VarChar, 64).Value = editId
                    cmd2.Parameters.Add("@user_id", SqlDbType.VarChar, 128).Value = userId
                    cmd2.Parameters.Add("@product_id", SqlDbType.Int).Value = productId
                    cmd2.Parameters.Add("@pageCat", SqlDbType.VarChar, 64).Value = PAGE_CAT
                    cmd2.Parameters.Add("@histCat", SqlDbType.VarChar, 64).Value = histCat
                    cmd2.Parameters.Add("@nameVal", SqlDbType.NVarChar, 200).Value = nameVal
                    cmd2.Parameters.Add("@oldVal", SqlDbType.NVarChar, 4000).Value = If(oldVal Is Nothing, DBNull.Value, oldVal)
                    cmd2.Parameters.Add("@newVal", SqlDbType.NVarChar, 4000).Value = If(newVal Is Nothing, DBNull.Value, newVal)
                    con2.Open()
                    cmd2.ExecuteNonQuery()
                End Using
            End Using
        Catch
            ' Jangan gagalkan operasi utama kalau logging gagal.
        End Try
    End Sub

#End Region

#Region "HISTORY LOG"

    ' GetE2eHistory — called by PageMethods.GetE2eHistory() from JS
    <WebMethod()>
    Public Shared Function GetE2eHistory() As Object
        Dim CS2 As String = "Server=10.155.128.50; Database=DB_Drive1; User=automation; Password=Pass1234; TrustServerCertificate=True"
        Dim rows As New System.Collections.Generic.List(Of Object)
        Using cn As New SqlConnection(CS2)
            cn.Open()
            Using cmd As New SqlCommand(
                "SELECT TOP 500 " &
                "  dateAt, user_id, product_id, histCat, nameVal, oldVal, newVal " &
                "FROM [dbo].[tbl_HistoryWeb] WITH (NOLOCK) " &
                "WHERE pageCat = 'e2esetting' " &
                "ORDER BY dateAt DESC", cn)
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

    ' Stub handlers (old server-side modal removed, now client-side)
    Protected Sub btnOpenHistory_Click(sender As Object, e As EventArgs) : End Sub
    Protected Sub btnSearchHistory_Click(sender As Object, e As EventArgs) : End Sub
    Protected Sub btnClearHistory_Click(sender As Object, e As EventArgs) : End Sub

#End Region

End Class