Imports System.Web.Services
Imports System
Imports System.Data
Imports System.Data.SqlClient

Public Class productline
    Inherits System.Web.UI.Page

    Private ReadOnly connStr As String = "Server=10.155.128.50; Database=DB_FLP; User=DriveFLP; Password=Flpmachine@1433!; TrustServerCertificate=True"
    Private ReadOnly connStr2 As String = "Server=10.155.128.50; Database=DB_Drive1; User=automation; Password=Pass1234; TrustServerCertificate=True"

#Region "HISTORY HELPERS"

    Private Const PAGE_CAT As String = "productline"
    Private Const HISTORY_TABLE As String = "tbl_HistoryWeb"

    Private Function GetUserId() As String
        Dim u = TryCast(Session("Username"), String)
        If String.IsNullOrWhiteSpace(u) Then Return "unknown"
        Return u
    End Function

    Private Sub LogHistory(editId As String, userId As String, productId As String,
                           histCat As String, nameVal As String,
                           oldVal As Object, newVal As Object)
        Using con As New SqlConnection(connStr2)
            con.Open()
            Dim sql = $"INSERT INTO {HISTORY_TABLE} (edit_id,user_id,product_id,dateAt,pageCat,histCat,nameVal,oldVal,newVal)
                        VALUES (@eid,@uid,@pid,GETDATE(),@pcat,@hcat,@nval,@oval,@nval2)"
            Using cmd As New SqlCommand(sql, con)
                cmd.Parameters.AddWithValue("@eid", editId)
                cmd.Parameters.AddWithValue("@uid", userId)
                cmd.Parameters.AddWithValue("@pid", If(productId, CType(DBNull.Value, Object)))
                cmd.Parameters.AddWithValue("@pcat", PAGE_CAT)
                cmd.Parameters.AddWithValue("@hcat", histCat)
                cmd.Parameters.AddWithValue("@nval", nameVal)
                cmd.Parameters.AddWithValue("@oval", If(oldVal Is Nothing, CType(DBNull.Value, Object), oldVal))
                cmd.Parameters.AddWithValue("@nval2", If(newVal Is Nothing, CType(DBNull.Value, Object), newVal))
                cmd.ExecuteNonQuery()
            End Using
        End Using
    End Sub

    Private Function GetRowByProductID(con As SqlConnection, tran As SqlTransaction, productID As Integer) As DataRow
        Dim dt As New DataTable()
        Using cmd As New SqlCommand("SELECT * FROM tbl_ProductLine WHERE ProductID=@ID", con, tran)
            cmd.Parameters.AddWithValue("@ID", productID)
            Using da As New SqlDataAdapter(cmd) : da.Fill(dt) : End Using
        End Using
        If dt.Rows.Count = 0 Then Return Nothing
        Return dt.Rows(0)
    End Function

    Private Function SafeStr(v As Object) As String
        If v Is Nothing OrElse v Is DBNull.Value Then Return Nothing
        Return v.ToString().Trim()
    End Function

#End Region

#Region "PAGE LOAD"

    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load
        If Session("Username") Is Nothing Then
            Response.Redirect("~/Pages/Auth/login.aspx") : Return
        End If

        If Not IsPostBack Then
            LoadFilterLine()
            LoadFilterFamily()
            LoadSearchColumns()
            LoadGrid()
            LoadFamilyOptions()          ' populate datalist options
            LoadAddProductLineCheckbox()
        End If
    End Sub

#End Region

#Region "LOAD GRID"

    Private Sub LoadGrid()
        Dim query As String = "SELECT * FROM tbl_ProductLine WHERE 1=1 "

        If ddlFilterProductLine.SelectedValue <> "" Then
            query &= " AND [" & ddlFilterProductLine.SelectedValue & "] = 1 "
        End If
        If ddlFilterProductFamily.SelectedValue <> "" Then
            query &= " AND Family = @Family "
        End If
        If ddlColumnSearchProduct.SelectedValue <> "" AndAlso txtColumnSearchProduct.Text.Trim() <> "" Then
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

#End Region

#Region "LOAD FILTERS"

    Private Sub LoadFilterLine()
        ddlFilterProductLine.Items.Clear()
        ddlFilterProductLine.Items.Add(New ListItem("-- Select Line --", ""))
        Dim dt As DataTable = GetTable("
            SELECT COLUMN_NAME
            FROM INFORMATION_SCHEMA.COLUMNS
            WHERE TABLE_NAME='tbl_ProductLine' AND COLUMN_NAME LIKE '%LINE%'")
        For Each row As DataRow In dt.Rows
            ddlFilterProductLine.Items.Add(New ListItem(row("COLUMN_NAME").ToString(), row("COLUMN_NAME").ToString()))
        Next
    End Sub

    Private Sub LoadFilterFamily()
        ddlFilterProductFamily.Items.Clear()
        ddlFilterProductFamily.Items.Add(New ListItem("-- Select Family --", ""))
        Dim dt As DataTable = GetTable("SELECT DISTINCT Family FROM tbl_ProductLine ORDER BY Family")
        For Each row As DataRow In dt.Rows
            ddlFilterProductFamily.Items.Add(New ListItem(row("Family").ToString(), row("Family").ToString()))
        Next
    End Sub

    ' Populate hfFamilyOptions with pipe-separated family names for the datalist
    Private Sub LoadFamilyOptions()
        Dim dt As DataTable = GetTable("SELECT DISTINCT Family FROM tbl_ProductLine WHERE Family IS NOT NULL ORDER BY Family")
        Dim list As New System.Collections.Generic.List(Of String)()
        For Each row As DataRow In dt.Rows
            Dim fam As String = row("Family").ToString().Trim()
            If Not String.IsNullOrWhiteSpace(fam) Then list.Add(fam)
        Next
        hfFamilyOptions.Value = String.Join("||", list)
    End Sub

    Private Sub LoadSearchColumns()
        ddlColumnSearchProduct.Items.Clear()
        ddlColumnSearchProduct.Items.Add(New ListItem("-- Select Column --", ""))
        ddlColumnSearchProduct.Items.Add(New ListItem("ProductID", "ProductID"))
        ddlColumnSearchProduct.Items.Add(New ListItem("Ref_Name", "Ref_Name"))
    End Sub

#End Region

#Region "FILTER EVENTS"

    Protected Sub ddlFilterProductLine_SelectedIndexChanged(sender As Object, e As EventArgs)
        LoadGrid()
    End Sub

    Protected Sub ddlFilterProductFamily_SelectedIndexChanged(sender As Object, e As EventArgs)
        LoadGrid()
    End Sub

    Protected Sub ddlColumnSearchProduct_SelectedIndexChanged(sender As Object, e As EventArgs)
    End Sub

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

#End Region

#Region "GRIDVIEW EVENTS"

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

    Protected Sub gvProductLine_RowUpdating(sender As Object, e As GridViewUpdateEventArgs) Handles gvProductLine.RowUpdating
        Dim productID As Integer = gvProductLine.DataKeys(e.RowIndex).Value
        Dim row As GridViewRow = gvProductLine.Rows(e.RowIndex)

        Dim sqlSet As New List(Of String)
        Dim param As New List(Of SqlParameter)
        Dim newValues As New Dictionary(Of String, Object)(StringComparer.OrdinalIgnoreCase)

        For i As Integer = 0 To gvProductLine.HeaderRow.Cells.Count - 1
            Dim colName As String = gvProductLine.HeaderRow.Cells(i).Text.Trim()
            If colName = "ProductID" OrElse colName = "Actions" Then Continue For

            Dim cell = row.Cells(i)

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

        Dim oldRow As DataRow = Nothing
        Using con As New SqlConnection(connStr)
            con.Open()
            Using tran = con.BeginTransaction()
                Try
                    oldRow = GetRowByProductID(con, tran, productID)
                    If oldRow Is Nothing Then Throw New Exception("Data lama tidak ditemukan.")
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

        Try
            Dim editId As String = Guid.NewGuid().ToString("N")
            Dim userId As String = GetUserId()
            For Each kvp In newValues
                Dim col As String = kvp.Key
                Dim newVal As String = SafeStr(kvp.Value)
                Dim oldVal As String = SafeStr(oldRow(col))
                If Not String.Equals(If(oldVal, ""), If(newVal, ""), StringComparison.Ordinal) Then
                    LogHistory(editId, userId, productID.ToString(), "editproduct", col, oldVal, newVal)
                End If
            Next
        Catch
        End Try

        gvProductLine.EditIndex = -1
        LoadGrid()
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "msg",
            "showToast('success','Updated successfully');", True)
    End Sub

    Protected Sub gvProductLine_RowDeleting(sender As Object, e As GridViewDeleteEventArgs) Handles gvProductLine.RowDeleting
        Dim productID As Integer = gvProductLine.DataKeys(e.RowIndex).Value

        Using con As New SqlConnection(connStr)
            con.Open()
            Using tran = con.BeginTransaction()
                Try
                    Using cmd As New SqlCommand("DELETE FROM tbl_ProductLine WHERE ProductID=@ID", con, tran)
                        cmd.Parameters.AddWithValue("@ID", productID)
                        cmd.ExecuteNonQuery()
                    End Using
                    tran.Commit()
                Catch
                    tran.Rollback()
                    ScriptManager.RegisterStartupScript(Me, Me.GetType(), "del",
                        "showToast('error','Gagal menghapus');", True)
                    Exit Sub
                End Try
            End Using
        End Using

        Try
            LogHistory(Guid.NewGuid().ToString("N"), GetUserId(), productID.ToString(),
                       "deleteproduct", "product id", productID.ToString(), Nothing)
        Catch
        End Try

        LoadGrid()
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "del",
            "showToast('success','Deleted successfully');", True)
    End Sub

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
                    chk.Checked = (drv(colName) IsNot DBNull.Value AndAlso Convert.ToInt32(drv(colName)) = 1)
                End If
            Else
                Dim v = drv(colName)
                Dim isChecked = (v IsNot DBNull.Value AndAlso Convert.ToInt32(v) = 1)
                e.Row.Cells(i).Text = If(isChecked,
                    "<i class='fas fa-check text-success'></i>",
                    "<i class='fas fa-times text-danger'></i>")
            End If
        Next
    End Sub

    Protected Sub gvProductLine_PreRender(sender As Object, e As EventArgs) Handles gvProductLine.PreRender
        If gvProductLine.Rows.Count > 0 Then
            gvProductLine.UseAccessibleHeader = True
            gvProductLine.HeaderRow.TableSection = TableRowSection.TableHeader
        End If
    End Sub

#End Region

#Region "ADD PRODUCT"

    Private Sub LoadAddProductLineCheckbox()
        Dim dt As DataTable = GetTable("
            SELECT COLUMN_NAME
            FROM INFORMATION_SCHEMA.COLUMNS
            WHERE TABLE_NAME='tbl_ProductLine' AND COLUMN_NAME LIKE '%LINE%'")
        cblAddLines.Items.Clear()
        For Each r As DataRow In dt.Rows
            cblAddLines.Items.Add(New ListItem(r("COLUMN_NAME").ToString(), r("COLUMN_NAME").ToString()))
        Next
    End Sub

    Protected Sub btnSaveAddProduct_Click(sender As Object, e As EventArgs)
        Dim productID As String = txtAddProductID.Text.Trim()
        Dim refName As String = txtAddRefName.Text.Trim()

        ' Read family from the text input (inpFamilyAdd) via hidden field synced by JS
        ' hfFamilyOptions.Value holds the selected/typed family (set by syncFamilyHidden JS)
        ' We read it via ddlFamilyAdd (now HiddenField) which JS keeps in sync
        Dim family As String = If(ddlFamilyAdd.Value, "").Trim()

        ' Fallback: try Request.Form for the plain text input
        If String.IsNullOrEmpty(family) Then
            Dim formVal = Request.Form("inpFamilyAdd")
            If Not String.IsNullOrWhiteSpace(formVal) Then family = formVal.Trim()
        End If

        If String.IsNullOrEmpty(productID) OrElse String.IsNullOrEmpty(refName) OrElse String.IsNullOrEmpty(family) Then
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "msg",
                "showToast('error','Harap isi Product ID, Ref Name, dan Family');", True)
            Exit Sub
        End If

        ' Duplicate check
        Dim dupSql As String = "SELECT TOP 1 1 FROM tbl_ProductLine WHERE ProductID=@ProductID OR Ref_Name=@RefName"
        Using con As New SqlConnection(connStr)
            Using cmd As New SqlCommand(dupSql, con)
                cmd.Parameters.AddWithValue("@ProductID", productID)
                cmd.Parameters.AddWithValue("@RefName", refName)
                con.Open()
                If cmd.ExecuteScalar() IsNot Nothing Then
                    ScriptManager.RegisterStartupScript(Me, Me.GetType(), "msg",
                        "showToast('error','Product ID atau Ref Name sudah terdaftar'); openModalAddProduct();", True)
                    Exit Sub
                End If
            End Using
        End Using

        ' Build INSERT
        Dim colNames As New List(Of String) From {"ProductID", "Ref_Name", "Family"}
        Dim paramNames As New List(Of String) From {"@ProductID", "@RefName", "@Family"}

        For Each item As ListItem In cblAddLines.Items
            colNames.Add("[" & item.Value & "]")
            paramNames.Add("@L_" & item.Value.Replace(" ", "_"))
        Next

        Dim insertSql As String =
            "INSERT INTO tbl_ProductLine (" & String.Join(",", colNames) & ") " &
            "VALUES (" & String.Join(",", paramNames) & ");"

        Try
            Using con As New SqlConnection(connStr)
                con.Open()
                Using tran = con.BeginTransaction()
                    Using cmd As New SqlCommand(insertSql, con, tran)
                        cmd.Parameters.AddWithValue("@ProductID", productID)
                        cmd.Parameters.AddWithValue("@RefName", refName)
                        cmd.Parameters.AddWithValue("@Family", family)
                        For Each item As ListItem In cblAddLines.Items
                            cmd.Parameters.AddWithValue("@L_" & item.Value.Replace(" ", "_"),
                                                        If(item.Selected, 1, 0))
                        Next
                        cmd.ExecuteNonQuery()
                    End Using
                    tran.Commit()
                End Using
            End Using

            Try
                LogHistory(Guid.NewGuid().ToString("N"), GetUserId(), productID,
                           "addproduct", "product id", Nothing, productID)
            Catch
            End Try

            LoadGrid()
            ClearAddProductInputs()
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "msg",
                "showToast('success','Product berhasil ditambahkan'); closeModalAddProduct();", True)

        Catch ex As Exception
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "msg",
                "showToast('error','Terjadi kesalahan saat menyimpan.');", True)
        End Try
    End Sub

    Private Sub ClearAddProductInputs()
        txtAddProductID.Text = ""
        txtAddRefName.Text = ""
        ddlFamilyAdd.Value = ""    ' HiddenField reset
        For Each item As ListItem In cblAddLines.Items
            item.Selected = False
        Next
    End Sub

#End Region

#Region "SQL HELPERS"

    Private Function GetTable(query As String) As DataTable
        Dim dt As New DataTable()
        Using con As New SqlConnection(connStr)
            Using da As New SqlDataAdapter(query, con)
                da.Fill(dt)
            End Using
        End Using
        Return dt
    End Function

#End Region

#Region "HISTORY PAGEMETHOD"

    <WebMethod()>
    Public Shared Function GetProductHistory() As Object
        Dim CS2 As String = "Server=10.155.128.50; Database=DB_Drive1; User=automation; Password=Pass1234; TrustServerCertificate=True"
        Dim rows As New System.Collections.Generic.List(Of Object)
        Using cn As New SqlConnection(CS2)
            cn.Open()
            Using cmd As New SqlCommand(
                "SELECT TOP 500 dateAt,user_id,product_id,histCat,nameVal,oldVal,newVal " &
                "FROM tbl_HistoryWeb WITH (NOLOCK) " &
                "WHERE pageCat='productline' ORDER BY dateAt DESC", cn)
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