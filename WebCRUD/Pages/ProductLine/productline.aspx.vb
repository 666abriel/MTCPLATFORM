Imports System.Web.Services
Imports System
Imports System.Data
Imports System.Data.SqlClient

Public Class productline
    Inherits System.Web.UI.Page
    Private ReadOnly connStr As String = "Server=10.155.128.50; Database=DB_FLP; User=DriveFLP; Password=Flpmachine@1433!; TrustServerCertificate=True"
    Private ReadOnly connStr2 As String = "Server=10.155.128.50; Database=DB_Drive1; User=automation; Password=Pass1234; TrustServerCertificate=True"

#Region "HISTORY"

    ' ==== HISTORY CONSTANTS & HELPERS ====
    Private Const PAGE_CAT As String = "productline"
    Private Const HISTORY_TABLE As String = "tbl_HistoryWeb"  ' sesuaikan jika nama tabel berbeda

    Private Function GetUserId() As String
        Dim u = TryCast(Session("Username"), String)
        If String.IsNullOrWhiteSpace(u) Then Return "unknown"
        Return u
    End Function

    ' Log ke DB HISTORY (connStr2), berdiri sendiri (tidak ikut transaksi DB productline)
    Private Sub LogHistorySeparate(ByVal editId As String,
                               ByVal userId As String,
                               ByVal productId As String,
                               ByVal histCat As String,
                               ByVal nameVal As String,
                               ByVal oldVal As Object,
                               ByVal newVal As Object)

        Using conH As New SqlConnection(connStr2)
            conH.Open()
            Dim sql As String =
            $"INSERT INTO {HISTORY_TABLE} (edit_id, user_id, product_id, dateAt, pageCat, histCat, nameVal, oldVal, newVal)
              VALUES (@edit_id, @user_id, @product_id, GETDATE(), @pageCat, @histCat, @nameVal, @oldVal, @newVal)"
            Using cmd As New SqlCommand(sql, conH)
                cmd.Parameters.AddWithValue("@edit_id", editId)
                cmd.Parameters.AddWithValue("@user_id", userId)
                cmd.Parameters.AddWithValue("@product_id", If(productId, CType(DBNull.Value, Object)))
                cmd.Parameters.AddWithValue("@pageCat", PAGE_CAT)
                cmd.Parameters.AddWithValue("@histCat", histCat)
                cmd.Parameters.AddWithValue("@nameVal", nameVal)
                cmd.Parameters.AddWithValue("@oldVal", If(oldVal Is Nothing, CType(DBNull.Value, Object), oldVal))
                cmd.Parameters.AddWithValue("@newVal", If(newVal Is Nothing, CType(DBNull.Value, Object), newVal))
                cmd.ExecuteNonQuery()
            End Using
        End Using
    End Sub

    ' Ambil row lama dari DB productline (pakai connStr)
    Private Function GetRowByProductID(ByVal con As SqlConnection,
                                   ByVal tran As SqlTransaction,
                                   ByVal productID As Integer) As DataRow
        Dim dt As New DataTable()
        Using cmd As New SqlCommand("SELECT * FROM tbl_ProductLine WHERE ProductID=@ID", con, tran)
            cmd.Parameters.AddWithValue("@ID", productID)
            Using da As New SqlDataAdapter(cmd)
                da.Fill(dt)
            End Using
        End Using
        If dt.Rows.Count = 0 Then Return Nothing
        Return dt.Rows(0)
    End Function

    Private Function SafeToString(ByVal v As Object) As String
        If v Is Nothing OrElse v Is DBNull.Value Then Return Nothing
        Return v.ToString().Trim()
    End Function

#End Region

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        If Session("Username") Is Nothing Then
            Response.Redirect("~/Pages/Auth/login.aspx")
            Return
        End If

        If Not IsPostBack Then
            LoadFilterLine()
            LoadFilterFamily()
            LoadSearchColumns()
            LoadGrid()
            LoadFamilyForAdd()
            LoadAddProductLineCheckbox()

        End If
    End Sub

    '===========================================
    ' LOAD GRID
    '===========================================
    Private Sub LoadGrid()

        Dim query As String = "SELECT * FROM tbl_ProductLine WHERE 1=1 "

        ' FILTER LINE (checkbox column = 1)
        If ddlFilterProductLine.SelectedValue <> "" Then
            query &= " AND [" & ddlFilterProductLine.SelectedValue & "] = 1 "
        End If

        ' FILTER FAMILY
        If ddlFilterProductFamily.SelectedValue <> "" Then
            query &= " AND Family = @Family "
        End If

        ' SEARCH
        If ddlColumnSearchProduct.SelectedValue <> "" And txtColumnSearchProduct.Text.Trim() <> "" Then
            query &= $" AND [{ddlColumnSearchProduct.SelectedValue}] LIKE '%' + @Search + '%' "
        End If

        Using con As New SqlConnection(connStr)
            Using cmd As New SqlCommand(query, con)

                If ddlFilterProductFamily.SelectedValue <> "" Then
                    cmd.Parameters.AddWithValue("@Family", ddlFilterProductFamily.SelectedValue)
                End If

                If txtColumnSearchProduct.Text <> "" Then
                    cmd.Parameters.AddWithValue("@Search", txtColumnSearchProduct.Text.Trim())
                End If

                Using da As New SqlDataAdapter(cmd)
                    Dim dt As New DataTable()
                    da.Fill(dt)
                    gvProductLine.DataSource = dt
                    gvProductLine.DataBind()
                End Using
            End Using
        End Using
    End Sub

    '===========================================
    ' LOAD FILTER LINE (ambil semua column yang ada kata LINE)
    '===========================================
    Private Sub LoadFilterLine()

        ddlFilterProductLine.Items.Clear()
        ddlFilterProductLine.Items.Add(New ListItem("-- Select Line --", ""))

        Dim dt As DataTable =
            GetTable("
                SELECT COLUMN_NAME 
                FROM INFORMATION_SCHEMA.COLUMNS 
                WHERE TABLE_NAME='tbl_ProductLine' 
                  AND COLUMN_NAME LIKE '%LINE%' 
            ")

        For Each row As DataRow In dt.Rows
            ddlFilterProductLine.Items.Add(New ListItem(row("COLUMN_NAME").ToString(), row("COLUMN_NAME").ToString()))
        Next

    End Sub

    '===========================================
    ' LOAD FILTER FAMILY
    '===========================================
    Private Sub LoadFilterFamily()

        ddlFilterProductFamily.Items.Clear()
        ddlFilterProductFamily.Items.Add(New ListItem("-- Select Family --", ""))

        Dim dt As DataTable = GetTable("SELECT DISTINCT Family FROM tbl_ProductLine ORDER BY Family")

        For Each row As DataRow In dt.Rows
            ddlFilterProductFamily.Items.Add(New ListItem(row("Family").ToString(), row("Family").ToString()))
        Next

    End Sub

    Private Sub LoadFamilyForAdd()
        ddlFamilyAdd.Items.Clear()
        ddlFamilyAdd.Items.Add(New ListItem("-- Select or type new --", ""))

        Dim dt As DataTable = GetTable("SELECT DISTINCT Family FROM tbl_ProductLine ORDER BY Family")
        For Each row As DataRow In dt.Rows
            Dim fam As String = row("Family").ToString()
            If Not String.IsNullOrWhiteSpace(fam) Then
                ddlFamilyAdd.Items.Add(New ListItem(fam, fam))
            End If
        Next
    End Sub

    Protected Sub ddlFamilyAdd_SelectedIndexChanged(sender As Object, e As EventArgs)
        Dim family As String = ddlFamilyAdd.SelectedValue.Trim()
    End Sub

    Protected Overrides Sub Render(writer As HtmlTextWriter)
        ' Register ddlFamilyAdd so ASP.NET menerima value baru
        ClientScript.RegisterForEventValidation(ddlFamilyAdd.UniqueID)
        MyBase.Render(writer)
    End Sub


    '===========================================
    ' LOAD SEARCH COLUMNS
    '===========================================
    Private Sub LoadSearchColumns()

        ddlColumnSearchProduct.Items.Clear()
        ddlColumnSearchProduct.Items.Add(New ListItem("-- Select Column --", ""))

        ddlColumnSearchProduct.Items.Add(New ListItem("ProductID", "ProductID"))
        ddlColumnSearchProduct.Items.Add(New ListItem("Ref_Name", "Ref_Name"))

    End Sub

    '===========================================
    ' FILTER EVENTS
    '===========================================
    Protected Sub ddlFilterProductLine_SelectedIndexChanged(sender As Object, e As EventArgs)
        LoadGrid()
    End Sub

    Protected Sub ddlFilterProductFamily_SelectedIndexChanged(sender As Object, e As EventArgs)
        LoadGrid()
    End Sub


    '===========================================
    ' SEARCH EVENTS
    '===========================================
    Protected Sub btnSearchColumnProduct_Click(sender As Object, e As EventArgs)
        LoadGrid()
    End Sub

    Protected Sub btnClearSearchProduct_Click(sender As Object, e As EventArgs) Handles btnClearSearchProduct.Click
        ddlFilterProductLine.SelectedIndex = 0
        ddlFilterProductFamily.SelectedIndex = 0
        ddlColumnSearchProduct.SelectedIndex = 0
        txtColumnSearchProduct.Text = String.Empty
        LoadGrid()
    End Sub


    '===========================================
    ' GRIDVIEW: Edit
    '===========================================
    Protected Sub gvProductLine_RowEditing(sender As Object, e As GridViewEditEventArgs) Handles gvProductLine.RowEditing
        gvProductLine.EditIndex = e.NewEditIndex
        LoadGrid()
    End Sub

    Protected Sub gvProductLine_RowCancelingEdit(sender As Object, e As GridViewCancelEditEventArgs) Handles gvProductLine.RowCancelingEdit
        gvProductLine.EditIndex = -1
        LoadGrid()
    End Sub

    Protected Sub gvProductLine_RowCreated(sender As Object, e As GridViewRowEventArgs)
        If e.Row.RowType = DataControlRowType.DataRow AndAlso gvProductLine.EditIndex = e.Row.RowIndex Then

            For i As Integer = 0 To gvProductLine.HeaderRow.Cells.Count - 1

                Dim colName As String = gvProductLine.HeaderRow.Cells(i).Text.Trim()
                If colName.Contains("LINE") Then

                    Dim chk As New CheckBox()
                    chk.ID = "chkLine_" & colName

                    e.Row.Cells(i).Controls.Clear()
                    e.Row.Cells(i).Controls.Add(chk)

                End If

            Next

        End If
    End Sub


    '===========================================
    ' GRIDVIEW: Update (pakai checkbox untuk LINE columns)
    '===========================================
    Protected Sub gvProductLine_RowUpdating(sender As Object, e As GridViewUpdateEventArgs) Handles gvProductLine.RowUpdating
        Dim productID As Integer = gvProductLine.DataKeys(e.RowIndex).Value
        Dim row As GridViewRow = gvProductLine.Rows(e.RowIndex)

        Dim sqlSet As New List(Of String)
        Dim param As New List(Of SqlParameter)

        ' Siapkan value baru dari UI (untuk perbandingan)
        Dim newValues As New Dictionary(Of String, Object)(StringComparer.OrdinalIgnoreCase)

        For i As Integer = 0 To gvProductLine.HeaderRow.Cells.Count - 1
            Dim colName As String = gvProductLine.HeaderRow.Cells(i).Text.Trim()
            If colName = "ProductID" OrElse colName = "Actions" Then Continue For

            Dim cell = row.Cells(i)

            ' ====== CHECKBOX (LINE COLUMNS) ======
            If colName.Contains("LINE") Then
                Dim chk As CheckBox = TryCast(cell.FindControl("chkLine_" & colName), CheckBox)
                If chk IsNot Nothing Then
                    Dim pname = "@p" & i
                    Dim val As Integer = If(chk.Checked, 1, 0)
                    sqlSet.Add("[" & colName & "] = " & pname)
                    param.Add(New SqlParameter(pname, val))
                    newValues(colName) = val
                End If
                Continue For
            End If

            ' ====== TEXTBOX ======
            Dim tb As TextBox = TryCast(cell.Controls.OfType(Of TextBox)().FirstOrDefault(), TextBox)
            If tb IsNot Nothing Then
                Dim pname = "@p" & i
                Dim val As String = tb.Text.Trim()
                sqlSet.Add("[" & colName & "] = " & pname)
                param.Add(New SqlParameter(pname, val))
                newValues(colName) = val
            End If
        Next

        If sqlSet.Count = 0 Then
            gvProductLine.EditIndex = -1
            LoadGrid()
            Exit Sub
        End If

        Dim sql As String = "UPDATE tbl_ProductLine SET " & String.Join(",", sqlSet) & " WHERE ProductID=@ID"

        ' ==== Operasi utama ke DB productline ====
        Dim oldRow As DataRow = Nothing
        Using con As New SqlConnection(connStr)
            con.Open()
            Using tran = con.BeginTransaction()
                Try
                    ' Ambil row lama untuk perbandingan history
                    oldRow = GetRowByProductID(con, tran, productID)
                    If oldRow Is Nothing Then Throw New Exception("Data lama tidak ditemukan.")

                    ' Eksekusi UPDATE
                    Using cmd As New SqlCommand(sql, con, tran)
                        cmd.Parameters.AddRange(param.ToArray())
                        cmd.Parameters.AddWithValue("@ID", productID)
                        cmd.ExecuteNonQuery()
                    End Using

                    tran.Commit()

                Catch
                    tran.Rollback()
                    ScriptManager.RegisterStartupScript(Me, Me.GetType(), "msg",
                    "showToast('error','Gagal update');", True)
                    Exit Sub
                End Try
            End Using
        End Using

        ' ==== HISTORY ke DB terpisah (connStr2) ====
        Try
            Dim editId As String = Guid.NewGuid().ToString("N")
            Dim userId As String = GetUserId()

            For Each kvp In newValues
                Dim col As String = kvp.Key
                Dim newVal As String = SafeToString(kvp.Value)
                Dim oldVal As String = SafeToString(oldRow(col))

                Dim changed As Boolean =
                Not String.Equals(If(oldVal, ""), If(newVal, ""), StringComparison.Ordinal)

                If changed Then
                    ' pageCat = productline, histCat = editproduct
                    ' nameVal = nama kolom yang diubah
                    LogHistorySeparate(editId, userId, productID.ToString(),
                                   "editproduct", col, oldVal, newVal)
                End If
            Next
        Catch
            ' Abaikan jika logging gagal (tidak mengganggu operasi utama)
        End Try

        gvProductLine.EditIndex = -1
        LoadGrid()
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "msg",
        "showToast('success','Updated successfully');", True)
    End Sub


    '===========================================
    ' GRIDVIEW: Delete
    '===========================================
    Protected Sub gvProductLine_RowDeleting(sender As Object, e As GridViewDeleteEventArgs) Handles gvProductLine.RowDeleting
        Dim productID As Integer = gvProductLine.DataKeys(e.RowIndex).Value

        ' ==== Hapus dari DB productline ====
        Dim deletedOk As Boolean = False
        Using con As New SqlConnection(connStr)
            con.Open()
            Using tran = con.BeginTransaction()
                Try
                    Using cmd As New SqlCommand("DELETE FROM tbl_ProductLine WHERE ProductID=@ID", con, tran)
                        cmd.Parameters.AddWithValue("@ID", productID)
                        cmd.ExecuteNonQuery()
                    End Using
                    tran.Commit()
                    deletedOk = True
                Catch
                    tran.Rollback()
                    ScriptManager.RegisterStartupScript(Me, Me.GetType(), "del",
                    "showToast('error','Gagal menghapus');", True)
                End Try
            End Using
        End Using

        If Not deletedOk Then Exit Sub

        ' ==== HISTORY ke DB terpisah (connStr2) ====
        Try
            Dim editId As String = Guid.NewGuid().ToString("N")
            Dim userId As String = GetUserId()
            ' pageCat = productline, histCat = deleteproduct
            ' nameVal = "product id", oldVal = ProductID, newVal = NULL
            LogHistorySeparate(editId, userId, productID.ToString(), "deleteproduct",
                           "product id", productID.ToString(), Nothing)
        Catch
            ' Abaikan kalau logging gagal
        End Try

        LoadGrid()
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "del",
        "showToast('success','Deleted successfully');", True)
    End Sub


    '===========================================
    ' ROW DATABOUND → ubah angka 0/1 jadi checkbox
    '===========================================
    Protected Sub gvProductLine_RowDataBound(sender As Object, e As GridViewRowEventArgs)

        If e.Row.RowType <> DataControlRowType.DataRow Then Exit Sub

        Dim drv As DataRowView = TryCast(e.Row.DataItem, DataRowView)
        If drv Is Nothing Then Exit Sub

        For i As Integer = 0 To gvProductLine.HeaderRow.Cells.Count - 1

            Dim colName As String = gvProductLine.HeaderRow.Cells(i).Text.Trim()
            If Not colName.Contains("LINE") Then Continue For

            If gvProductLine.EditIndex = e.Row.RowIndex Then
                Dim chk As CheckBox = TryCast(e.Row.Cells(i).FindControl("chkLine_" & colName), CheckBox)
                If chk IsNot Nothing Then
                    chk.Checked =
                    (drv(colName) IsNot DBNull.Value AndAlso Convert.ToInt32(drv(colName)) = 1)
                End If
            Else
                ' TAMPILAN BACA
                Dim v = drv(colName)
                Dim isChecked = (v IsNot DBNull.Value AndAlso Convert.ToInt32(v) = 1)

                e.Row.Cells(i).Text = If(isChecked,
                "<i class='fas fa-check text-success'></i>",
                "<i class='fas fa-times text-danger'></i>")
            End If
        Next
    End Sub



    '===========================================
    ' SQL HELPERS
    '===========================================
    Private Function GetTable(query As String) As DataTable
        Dim dt As New DataTable()
        Using con As New SqlConnection(connStr)
            Using da As New SqlDataAdapter(query, con)
                da.Fill(dt)
            End Using
        End Using
        Return dt
    End Function

    Private Sub ExecuteNonQuery(sql As String)
        Using con As New SqlConnection(connStr)
            con.Open()
            Using cmd As New SqlCommand(sql, con)
                cmd.ExecuteNonQuery()
            End Using
        End Using
    End Sub

    Protected Sub ddlColumnSearchProduct_SelectedIndexChanged(sender As Object, e As EventArgs)

    End Sub

    Protected Sub gvProductLine_RowDataBound(sender As Object, e As EventArgs)

    End Sub

    Protected Sub gvProductLine_PreRender(sender As Object, e As EventArgs) Handles gvProductLine.PreRender
        If gvProductLine.Rows.Count > 0 Then
            ' Wajib agar header dirender sebagai THEAD, bukan TR biasa
            gvProductLine.UseAccessibleHeader = True
            gvProductLine.HeaderRow.TableSection = TableRowSection.TableHeader

            ' (Opsional) pager jadi TFOOT kalau kamu pakai pager
            If gvProductLine.ShowFooter AndAlso gvProductLine.FooterRow IsNot Nothing Then
                gvProductLine.FooterRow.TableSection = TableRowSection.TableFooter
            End If
        End If
    End Sub

#Region "ADD PRODUCT"
    Private Sub LoadAddProductLineCheckbox()
        Dim dt As DataTable = GetTable("
        SELECT COLUMN_NAME 
        FROM INFORMATION_SCHEMA.COLUMNS 
        WHERE TABLE_NAME='tbl_ProductLine' 
        AND COLUMN_NAME LIKE '%LINE%'
    ")

        cblAddLines.Items.Clear()
        For Each r As DataRow In dt.Rows
            cblAddLines.Items.Add(New ListItem(r("COLUMN_NAME").ToString(), r("COLUMN_NAME").ToString()))
        Next
    End Sub

    Protected Sub btnSaveAddProduct_Click(sender As Object, e As EventArgs)

        Dim productID As String = txtAddProductID.Text.Trim()
        Dim refName As String = txtAddRefName.Text.Trim()

        ' === Ambil Family dari Select2 DDL (tags:true) ===
        Dim postedFamily As String = Request.Form(ddlFamilyAdd.UniqueID)
        If postedFamily Is Nothing Then postedFamily = String.Empty
        postedFamily = postedFamily.Trim()

        If Not String.IsNullOrEmpty(postedFamily) Then
            If ddlFamilyAdd.Items.FindByValue(postedFamily) Is Nothing Then
                ddlFamilyAdd.Items.Add(New ListItem(postedFamily, postedFamily))
            End If
        End If

        Dim family As String = postedFamily

        '=== Validasi dasar
        If String.IsNullOrEmpty(productID) OrElse String.IsNullOrEmpty(refName) OrElse String.IsNullOrEmpty(family) Then
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "msg",
            "showToast('error','Harap isi Product ID, Ref Name, dan Family');", True)
            Exit Sub
        End If

        '=== Cek duplikat
        Dim dupSql As String = "SELECT TOP 1 1 FROM tbl_ProductLine WHERE ProductID = @ProductID OR Ref_Name = @RefName"
        Dim isDuplicate As Boolean = False
        Using con As New SqlConnection(connStr)
            Using cmd As New SqlCommand(dupSql, con)
                cmd.Parameters.AddWithValue("@ProductID", productID)
                cmd.Parameters.AddWithValue("@RefName", refName)
                con.Open()
                Dim obj = cmd.ExecuteScalar()
                isDuplicate = (obj IsNot Nothing)
            End Using
        End Using

        If isDuplicate Then
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "msg",
            "showToast('error','Product ID atau Ref Name sudah terdaftar');", True)
            ' ❌ Modal tetap terbuka, data tetap
            Exit Sub
        End If

        '=== Build INSERT dinamis (kolom LINE)
        '   Gunakan parameter juga untuk nilai
        Dim colNames As New List(Of String) From {"ProductID", "Ref_Name", "Family"}
        Dim paramNames As New List(Of String) From {"@ProductID", "@RefName", "@Family"}

        ' Ambil kolom LINE dari CheckBoxList
        For Each item As ListItem In cblAddLines.Items
            colNames.Add("[" & item.Value & "]")
            paramNames.Add("@L_" & item.Value.Replace(" ", "_")) ' amanin nama param
        Next

        Dim insertSql As String =
        "INSERT INTO tbl_ProductLine (" & String.Join(",", colNames) & ") VALUES (" & String.Join(",", paramNames) & ");"

        '=== Eksekusi
        Try
            Using con As New SqlConnection(connStr)
                con.Open()
                Using tran = con.BeginTransaction()
                    Using cmd As New SqlCommand(insertSql, con, tran)
                        cmd.Parameters.AddWithValue("@ProductID", productID)
                        cmd.Parameters.AddWithValue("@RefName", refName)
                        cmd.Parameters.AddWithValue("@Family", family)

                        For Each item As ListItem In cblAddLines.Items
                            Dim pName = "@L_" & item.Value.Replace(" ", "_")
                            cmd.Parameters.AddWithValue(pName, If(item.Selected, 1, 0))
                        Next

                        cmd.ExecuteNonQuery()
                    End Using

                    ' Commit dulu insert ke DB productline
                    tran.Commit()
                End Using
            End Using

            ' === HISTORY: ADD (DB terpisah / connStr2) ===
            Try
                Dim editId As String = Guid.NewGuid().ToString("N")
                Dim userId As String = GetUserId()
                ' pageCat = productline, histCat = addproduct
                ' nameVal = "product id", oldVal = NULL, newVal = ProductID
                LogHistorySeparate(editId, userId, productID, "addproduct", "product id", Nothing, productID)
            Catch
                ' Jangan gagalkan proses utama kalau logging gagal
            End Try

            ' Refresh grid
            LoadGrid()

            ' ✅ Sukses → Close modal + Reset (via JS)
            ClearAddProductInputs()

            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "msg",
        "showToast('success','Product berhasil ditambahkan'); closeModalAddProduct();", True)

        Catch ex As Exception
            Dim safeMsg As String = "Terjadi kesalahan saat menyimpan."
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "msg",
        "showToast('error','" & safeMsg & "');", True)
        End Try
    End Sub

    Private Sub ClearAddProductInputs()
        txtAddProductID.Text = ""
        txtAddRefName.Text = ""
        'txtAddFamily.Text = ""     ' HAPUS baris ini

        ' Reset DDL Family
        ddlFamilyAdd.ClearSelection()

        For Each item As ListItem In cblAddLines.Items
            item.Selected = False
        Next
    End Sub
#End Region

#Region "HISTORY"

    Protected Sub ddlSearchBy_SelectedIndexChanged(sender As Object, e As EventArgs)

    End Sub

    Protected Sub btnCloseHistory_Click(sender As Object, e As EventArgs)

    End Sub

    Protected Sub gvHistory_PageIndexChanging(sender As Object, e As EventArgs)

    End Sub

#End Region

#Region "MODAL HISTORY"
    ' NOTE: History is now handled client-side via PageMethods.GetProductHistory()
    ' Old server-side handlers kept as stubs to avoid compile errors if referenced

    Protected Sub btnSearchHistory_Click(sender As Object, e As EventArgs)
        ' No-op: history now handled client-side
    End Sub

    Protected Sub btnClearHistory_Click(sender As Object, e As EventArgs)
        ' No-op: history now handled client-side
    End Sub

    Protected Sub btnOpenHistory_Click(sender As Object, e As EventArgs)
        ' No-op: history now handled client-side
    End Sub

#End Region
#Region "PAGEMETHOD HISTORY"

    ' GetProductHistory — called by JS PageMethods.GetProductHistory(callback, errback)
    ''' Returns last 500 productline history records as anonymous object array
    <WebMethod()>
    Public Shared Function GetProductHistory() As Object
        Dim CS2 As String = "Server=10.155.128.50; Database=DB_Drive1; User=automation; Password=Pass1234; TrustServerCertificate=True"
        Dim rows As New System.Collections.Generic.List(Of Object)
        Using cn As New SqlConnection(CS2)
            cn.Open()
            Using cmd As New SqlCommand(
                "SELECT TOP 500 " &
                "  dateAt, user_id, product_id, histCat, nameVal, oldVal, newVal " &
                "FROM tbl_HistoryWeb WITH (NOLOCK) " &
                "WHERE pageCat = 'productline' " &
                "ORDER BY dateAt DESC", cn)
                Using rdr = cmd.ExecuteReader()
                    While rdr.Read()
                        rows.Add(New With {
                            .dt = If(rdr("dateAt") Is DBNull.Value, "", DirectCast(rdr("dateAt"), DateTime).ToString("yyyy-MM-dd HH:mm:ss")),
                            .user = If(rdr("user_id") Is DBNull.Value, "", rdr("user_id").ToString()),
                            .productId = If(rdr("product_id") Is DBNull.Value, "", rdr("product_id").ToString()),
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

#End Region

End Class