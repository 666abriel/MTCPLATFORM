Imports System.Data
Imports System.Data.SqlClient

Public Class jigmaterial
    Inherits System.Web.UI.Page

    Private ReadOnly connStr As String = "Server=10.155.128.50; Database=DB_Drive1; User=automation; Password=Pass1234; TrustServerCertificate=True"
    Private ReadOnly nowWIB As DateTime = DateTime.UtcNow.AddHours(7)
    Private Const TableName As String = "[dbo].[tbl_JigMaterial]"

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("Username") Is Nothing Then
            Response.Redirect("~/Pages/Auth/login.aspx")
            Return
        End If

        If Not IsPostBack Then
            'ADD FORM
            BindCustom()

            'FILTER
            BindFilterSupplier()

            If modal IsNot Nothing Then modal.Attributes("class") = "modal"
            BindJigCards()

            If detailModal IsNot Nothing Then detailModal.Attributes("class") = "modal"
            If hfDetailOpen IsNot Nothing Then hfDetailOpen.Value = "0"
            If hfDetailEditMode IsNot Nothing Then hfDetailEditMode.Value = "0"
        Else
            If hfModalOpen.Value = "1" Then
                modal.Attributes("class") = "modal open"
            Else
                modal.Attributes("class") = "modal"
            End If

            If hfDetailOpen.Value = "1" Then
                detailModal.Attributes("class") = "modal open"
            Else
                detailModal.Attributes("class") = "modal"
            End If
        End If

        RegisterEnterToSearchScript()

    End Sub

#Region "MODAL ADD MATERIAL"
    Protected Sub btnAdd_Click(sender As Object, e As EventArgs)
        Page.Validate("AddJigMaterial")
        If Not Page.IsValid Then
            hfModalOpen.Value = "1"
            modal.Attributes("class") = "modal open"
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "keepModal", "window.showToast('error','Please complete required fields');", True)
            Exit Sub
        End If

        'input
        Dim pPartCode = txtPartCode.Text.Trim()
        Dim pName = txtName.Text.Trim()
        Dim pBrand = txtBrand.Text.Trim()
        Dim pModel = txtModel.Text.Trim()
        Dim pSupplier = txtSupplier.Text.Trim()
        Dim pCustom = ddlAddCustom.Text.Trim()
        Dim pPrice = txtPrice.Text.Trim()
        Dim picPath = hfPicturePath.Value.Trim()
        Dim drawPath = hfDrawingPath.Value.Trim()

        If String.IsNullOrWhiteSpace(pName) Then
            hfModalOpen.Value = "1" : modal.Attributes("class") = "modal open"
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastNameReq", "window.showToast('error','Name is required');", True)
            Exit Sub
        End If

        'check duplicate part_code &name
        Dim exists As Boolean = False
        Using con As New SqlConnection(connStr)
            Using cmdCheck As New SqlCommand("
                SELECT COUNT(*) FROM " & TableName & "
                WHERE LTRIM(RTRIM(ISNULL([Part_Code],''))) = @Part_Code
                  AND LTRIM(RTRIM(ISNULL([Name],''))) = @Name;", con)
                cmdCheck.Parameters.Add("@Part_Code", SqlDbType.NVarChar).Value = pPartCode
                cmdCheck.Parameters.Add("@Name", SqlDbType.NVarChar).Value = pName
                con.Open()
                exists = Convert.ToInt32(cmdCheck.ExecuteScalar()) > 0
            End Using
        End Using
        If exists Then
            hfModalOpen.Value = "1" : modal.Attributes("class") = "modal open"
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastDup", "window.showToast('error','Material already exists (by Part Code & Name)');", True)
            Exit Sub
        End If

        Try
            Using con As New SqlConnection(connStr)
                Using cmd As New SqlCommand("
                    INSERT INTO " & TableName & " (
                        [Part_Code], [Name], [Brand], [Model], [Supplier],
                        [Custom], [Price], [Picture], [Drawing_File]
                    ) VALUES (
                        @Part_Code, @Name, @Brand, @Model, @Supplier,
                        @Custom, @Price, @Picture, @Drawing_File
                    );", con)

                    cmd.Parameters.Add("@Part_Code", SqlDbType.NVarChar).Value = If(pPartCode = "", CType(DBNull.Value, Object), pPartCode)
                    cmd.Parameters.Add("@Name", SqlDbType.NVarChar).Value = pName
                    cmd.Parameters.Add("@Brand", SqlDbType.NVarChar).Value = If(pBrand = "", CType(DBNull.Value, Object), pBrand)
                    cmd.Parameters.Add("@Model", SqlDbType.NVarChar).Value = If(pModel = "", CType(DBNull.Value, Object), pModel)
                    cmd.Parameters.Add("@Supplier", SqlDbType.NVarChar).Value = If(pSupplier = "", CType(DBNull.Value, Object), pSupplier)
                    cmd.Parameters.Add("@Custom", SqlDbType.NVarChar).Value = If(pCustom = "", CType(DBNull.Value, Object), pCustom)
                    cmd.Parameters.Add("@Price", SqlDbType.NVarChar).Value = If(pPrice = "", CType(DBNull.Value, Object), pPrice)
                    cmd.Parameters.Add("@Picture", SqlDbType.NVarChar).Value = If(hfPicturePath.Value = "", CType(DBNull.Value, Object), hfPicturePath.Value)
                    cmd.Parameters.Add("@Drawing_File", SqlDbType.NVarChar).Value = If(hfDrawingPath.Value = "", CType(DBNull.Value, Object), hfDrawingPath.Value)

                    con.Open()
                    cmd.ExecuteNonQuery()
                End Using
            End Using

            ResetModalForm()
            modal.Attributes("class") = "modal"
            hfModalOpen.Value = "0"

            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastOk", "window.showToast('success','Material saved successfully');", True)
        Catch ex As Exception
            hfModalOpen.Value = "1" : modal.Attributes("class") = "modal open"
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastErr", "window.showToast('error','Error save: " & ex.Message.Replace("'", "\'") & "');", True)
        End Try
    End Sub

    Private Sub ResetModalForm()
        txtPartCode.Text = ""
        txtName.Text = ""
        txtBrand.Text = ""
        txtModel.Text = ""
        txtSupplier.Text = ""
        ddlAddCustom.Text = ""
        txtPrice.Text = ""
        hfPicturePath.Value = ""
        hfDrawingPath.Value = ""
    End Sub

    Private Sub ClearDropDown(ddl As DropDownList, placeholderText As String)
        ddl.Items.Clear()
        ddl.Items.Add(New ListItem(placeholderText, ""))
    End Sub

    Private Sub BindCustom()
        ddlAddCustom.Items.Clear()
        ddlAddCustom.Items.Add(New ListItem("-- Select Customize --", ""))
        ddlAddCustom.Items.Add(New ListItem("YES", "YES"))
        ddlAddCustom.Items.Add(New ListItem("NO", "NO"))
    End Sub

#End Region

#Region "FILTER + SEARCH"
    Private Sub BindFilterSupplier()
        Dim dt As New DataTable()
        Using con As New SqlConnection(connStr)
            Using cmd As New SqlCommand("
            SELECT DISTINCT
                LTRIM(RTRIM([Supplier])) AS [Supplier]
            FROM [dbo].[tbl_JigMaterial]
            WHERE [Supplier] IS NOT NULL
              AND LTRIM(RTRIM([Supplier])) <> ''
            ORDER BY [Supplier];", con)
                Using da As New SqlDataAdapter(cmd)
                    da.Fill(dt)
                End Using
            End Using
        End Using

        ddlFilterSupplier.Items.Clear()
        ddlFilterSupplier.Items.Add(New ListItem("-- Select Supplier --", ""))
        ddlFilterSupplier.DataSource = dt
        ddlFilterSupplier.DataTextField = "Supplier"
        ddlFilterSupplier.DataValueField = "Supplier"
        ddlFilterSupplier.DataBind()
    End Sub

    Private Sub ResetFiltersToDefault()
        BindFilterSupplier()
        ddlFilterSupplier.SelectedIndex = 0
    End Sub

    Protected Sub ddlFilterSupplier_SelectedIndexChanged(sender As Object, e As EventArgs)
        Dim selectedSupplier As String = ddlFilterSupplier.SelectedValue

        If String.IsNullOrWhiteSpace(selectedSupplier) Then
            BindJigCards()
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastFilterReset",
            "window.showToast('success','Filter reset to default');", True)
        Else
            BindJigCards(filterSupplier:=selectedSupplier)
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastFilterApply",
            $"window.showToast('success','Filter Supplier: {selectedSupplier}');", True)
        End If

        If upMain IsNot Nothing Then upMain.Update()
        If UpdatePanel1 IsNot Nothing Then UpdatePanel1.Update()
    End Sub

    Protected Sub btnSearchCode_Click(sender As Object, e As EventArgs)
        Dim keyword As String = txtSearchCode.Text.Trim()

        ResetFiltersToDefault()

        If String.IsNullOrWhiteSpace(keyword) Then
            BindJigCards()
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastSearchEmpty",
                "window.showToast('error','Please input Part Code to search');", True)
        Else
            BindJigCards(searchPartCode:=keyword)
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastSearch",
                $"window.showToast('success','Search by Part Code: {keyword}');", True)
        End If

        If upMain IsNot Nothing Then upMain.Update()
        If UpdatePanel1 IsNot Nothing Then UpdatePanel1.Update()
    End Sub

    Protected Sub btnClearSearch_Click(sender As Object, e As EventArgs)
        txtSearchCode.Text = ""
        ResetFiltersToDefault()
        BindJigCards()

        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastClear",
            "window.showToast('success','Search cleared');", True)

        If upMain IsNot Nothing Then upMain.Update()
        If UpdatePanel1 IsNot Nothing Then UpdatePanel1.Update()
    End Sub

    Private Sub RegisterEnterToSearchScript()
        Dim js As String = $"
            (function() {{
              function bindEnterToSearch() {{
                var tb = document.getElementById('{txtSearchCode.ClientID}');
                var btn = document.getElementById('{btnSearchCode.ClientID}');
                if (!tb || !btn) return;

                // Hindari double-binding setelah partial postback
                if (tb.__enterBound) return;
                tb.__enterBound = true;

                tb.addEventListener('keydown', function(e) {{
                  var key = e.key || e.keyCode;
                  if (key === 'Enter' || key === 13) {{
                    e.preventDefault();           // cegah submit form default
                    e.stopPropagation();
                    btn.click();                  // trigger tombol Search
                  }}
                }}, false);
              }}

              // Initial bind
              if (document.readyState === 'loading') {{
                document.addEventListener('DOMContentLoaded', bindEnterToSearch);
              }} else {{
                bindEnterToSearch();
              }}

              // Re-bind setelah partial postback UpdatePanel
              if (window.Sys && Sys.WebForms && Sys.WebForms.PageRequestManager) {{
                var prm = Sys.WebForms.PageRequestManager.getInstance();
                prm.add_pageLoaded(function () {{
                  bindEnterToSearch();
                }});
              }}
            }})();"

        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "bindEnterSearch", js, True)
    End Sub

#End Region

#Region "CARDS"
    Private Sub BindJigCards(Optional filterSupplier As String = Nothing,
                        Optional searchPartCode As String = Nothing)

        Dim dt As New DataTable()
        Using con As New SqlConnection(connStr)
            Using cmd As New SqlCommand("
            SELECT
                [Part_Code],[Name],[Brand],[Model],
                [Supplier],[Custom],[Price],[Picture],[Drawing_File]
            FROM [dbo].[tbl_JigMaterial]
            WHERE
                (@pc IS NULL OR LTRIM(RTRIM(ISNULL([Part_Code],''))) LIKE '%' + @pc + '%')
                AND (@fl IS NULL OR ISNULL([Supplier],'') = @fl)
            ORDER BY ISNULL([Name],'') ASC;", con)

                If String.IsNullOrWhiteSpace(searchPartCode) Then
                    cmd.Parameters.Add("@pc", SqlDbType.NVarChar).Value = DBNull.Value
                Else
                    cmd.Parameters.Add("@pc", SqlDbType.NVarChar).Value = searchPartCode.Trim()
                End If

                If String.IsNullOrWhiteSpace(filterSupplier) Then
                    cmd.Parameters.Add("@fl", SqlDbType.NVarChar).Value = DBNull.Value
                Else
                    cmd.Parameters.Add("@fl", SqlDbType.NVarChar).Value = filterSupplier.Trim()
                End If

                Using da As New SqlDataAdapter(cmd)
                    da.Fill(dt)
                End Using
            End Using
        End Using

        rptJigCards.DataSource = dt
        rptJigCards.DataBind()

        If UpdatePanel1 IsNot Nothing Then UpdatePanel1.Update()

        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastBind",
        $"window.showToast('success','Loaded {dt.Rows.Count} item(s)');", True)
    End Sub

    Protected Sub rptJigCards_ItemDataBound(sender As Object, e As RepeaterItemEventArgs) Handles rptJigCards.ItemDataBound
        If e.Item.ItemType = ListItemType.Item OrElse e.Item.ItemType = ListItemType.AlternatingItem Then
            Dim drv = TryCast(e.Item.DataItem, DataRowView)
            Dim pic As String = If(drv IsNot Nothing, Convert.ToString(drv("Picture")), "")
            Dim img As Image = TryCast(e.Item.FindControl("imgCard"), Image)
            If img IsNot Nothing Then
                img.ImageUrl = If(String.IsNullOrWhiteSpace(pic), ResolveUrl("~/Assets/img/placeholder.png"), ResolveUrl(pic))
            End If
        End If
    End Sub

    Protected Sub rptJigCards_ItemCommand(source As Object, e As RepeaterCommandEventArgs)
        Dim arg As String = Convert.ToString(e.CommandArgument)
        Dim parts = arg.Split("|"c)
        Dim partCode As String = If(parts.Length > 0, parts(0), "")
        Dim name As String = If(parts.Length > 1, parts(1), "")

        If e.CommandName = "Detail" Then
            hfDetPartCode.Value = partCode
            hfDetName.Value = name
            LoadDetail(partCode, name)
            SetDetailEditMode(False)

            hfDetailOpen.Value = "1"
            detailModal.Attributes("class") = "modal open"
            If upMain IsNot Nothing Then upMain.Update()
            Exit Sub
        End If

        If e.CommandName = "Request" Then
            'for request logic
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastReq", "window.showToast('success','Request action will be implemented later');", True)
            Exit Sub
        End If
    End Sub

    Private Sub LoadDetail(partCode As String, name As String)
        If String.IsNullOrWhiteSpace(partCode) AndAlso String.IsNullOrWhiteSpace(name) Then
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastBadKey", "window.showToast('error','Invalid key');", True)
            Exit Sub
        End If

        Try
            Using con As New SqlConnection(connStr)
                Using cmd As New SqlCommand("
                    SELECT TOP 1
                        [Part_Code],[Name],[Brand],[Model],
                        [Supplier],[Custom],[Price],[Picture],[Drawing_File]
                    FROM [dbo].[tbl_JigMaterial]
                    WHERE ISNULL([Part_Code],'') = @pc AND ISNULL([Name],'') = @nm;", con)
                    cmd.Parameters.Add("@pc", SqlDbType.NVarChar).Value = If(partCode, "")
                    cmd.Parameters.Add("@nm", SqlDbType.NVarChar).Value = If(name, "")
                    con.Open()
                    Using rd = cmd.ExecuteReader()
                        If rd.Read() Then
                            txtDetPartCode.Text = Convert.ToString(rd("Part_Code"))
                            txtDetName.Text = Convert.ToString(rd("Name"))
                            txtDetBrand.Text = Convert.ToString(rd("Brand"))
                            txtDetModel.Text = Convert.ToString(rd("Model"))
                            txtDetSupplier.Text = Convert.ToString(rd("Supplier"))
                            txtDetCustom.Text = Convert.ToString(rd("Custom"))
                            txtDetPrice.Text = Convert.ToString(rd("Price"))

                            Dim pic As String = Convert.ToString(rd("Picture"))
                            imgDetPicture.ImageUrl = If(String.IsNullOrWhiteSpace(pic), ResolveUrl("~/Assets/img/placeholder.png"), ResolveUrl(pic))

                            Dim drw As String = Convert.ToString(rd("Drawing_File"))
                            If String.IsNullOrWhiteSpace(drw) Then
                                lnkDetDrawing.Text = "No File"
                                lnkDetDrawing.NavigateUrl = ""
                                lnkDetDrawing.Enabled = False
                                lnkDetDrawing.CssClass = "btn btn-secondary btn-sm disabled"
                            Else
                                lnkDetDrawing.Text = "Download"
                                lnkDetDrawing.NavigateUrl = ResolveUrl(drw)
                                lnkDetDrawing.Enabled = True
                                lnkDetDrawing.CssClass = "btn btn-secondary btn-sm"
                            End If
                        Else
                            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastNotFound", "window.showToast('error','Data not found');", True)
                        End If
                    End Using
                End Using
            End Using
        Catch ex As Exception
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastLoadErr", "window.showToast('error','Error load detail: " & ex.Message.Replace("'", "\'") & "');", True)
        End Try
    End Sub

    Private Sub SetDetailEditMode(enabled As Boolean)
        hfDetailEditMode.Value = If(enabled, "1", "0")

        txtDetPartCode.ReadOnly = Not enabled
        txtDetName.ReadOnly = Not enabled
        txtDetBrand.ReadOnly = Not enabled
        txtDetModel.ReadOnly = Not enabled
        txtDetSupplier.ReadOnly = Not enabled
        txtDetCustom.ReadOnly = Not enabled
        txtDetPrice.ReadOnly = Not enabled

        btnDetEdit.Visible = Not enabled
        btnDetUpdate.Visible = enabled
    End Sub

    Protected Sub btnDetEdit_Click(sender As Object, e As EventArgs)
        SetDetailEditMode(True)
        hfDetailOpen.Value = "1" : detailModal.Attributes("class") = "modal open"
        If upMain IsNot Nothing Then upMain.Update()
    End Sub

    Protected Sub btnDetUpdate_Click(sender As Object, e As EventArgs)
        Dim keyPC As String = hfDetPartCode.Value
        Dim keyNM As String = hfDetName.Value
        If String.IsNullOrWhiteSpace(keyPC) AndAlso String.IsNullOrWhiteSpace(keyNM) Then
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastNoKey", "window.showToast('error','Missing key');", True)
            Exit Sub
        End If

        Try
            Using con As New SqlConnection(connStr)
                con.Open()
                Using cmd As New SqlCommand("
                    UPDATE [dbo].[tbl_JigMaterial]
                    SET [Part_Code]=@Part_Code,[Name]=@Name,[Brand]=@Brand,[Model]=@Model,[Supplier]=@Supplier,
                        [Custom]=@Custom,[Price]=@Price
                    WHERE ISNULL([Part_Code],'')=@KeyPC AND ISNULL([Name],'')=@KeyNM;", con)

                    cmd.Parameters.Add("@Part_Code", SqlDbType.NVarChar).Value = If(String.IsNullOrEmpty(txtDetPartCode.Text), CType(DBNull.Value, Object), txtDetPartCode.Text)
                    cmd.Parameters.Add("@Name", SqlDbType.NVarChar).Value = If(String.IsNullOrEmpty(txtDetName.Text), CType(DBNull.Value, Object), txtDetName.Text)
                    cmd.Parameters.Add("@Brand", SqlDbType.NVarChar).Value = If(String.IsNullOrEmpty(txtDetBrand.Text), CType(DBNull.Value, Object), txtDetBrand.Text)
                    cmd.Parameters.Add("@Model", SqlDbType.NVarChar).Value = If(String.IsNullOrEmpty(txtDetModel.Text), CType(DBNull.Value, Object), txtDetModel.Text)
                    cmd.Parameters.Add("@Supplier", SqlDbType.NVarChar).Value = If(String.IsNullOrEmpty(txtDetSupplier.Text), CType(DBNull.Value, Object), txtDetSupplier.Text)
                    cmd.Parameters.Add("@Custom", SqlDbType.NVarChar).Value = If(String.IsNullOrEmpty(txtDetCustom.Text), CType(DBNull.Value, Object), txtDetCustom.Text)
                    cmd.Parameters.Add("@Price", SqlDbType.NVarChar).Value = If(String.IsNullOrEmpty(txtDetPrice.Text), CType(DBNull.Value, Object), txtDetPrice.Text)

                    cmd.Parameters.Add("@KeyPC", SqlDbType.NVarChar).Value = If(String.IsNullOrEmpty(keyPC), "", keyPC)
                    cmd.Parameters.Add("@KeyNM", SqlDbType.NVarChar).Value = If(String.IsNullOrEmpty(keyNM), "", keyNM)

                    cmd.ExecuteNonQuery()
                End Using
            End Using

            hfDetPartCode.Value = txtDetPartCode.Text.Trim()
            hfDetName.Value = txtDetName.Text.Trim()
            LoadDetail(hfDetPartCode.Value, hfDetName.Value)
            SetDetailEditMode(False)
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastUpdOk", "window.showToast('success','Material updated');", True)

            BindJigCards()

            hfDetailOpen.Value = "1" : detailModal.Attributes("class") = "modal open"
            If upMain IsNot Nothing Then upMain.Update()

        Catch ex As Exception
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastUpdErr", "window.showToast('error','Update error: " & ex.Message.Replace("'", "\'") & "');", True)
        End Try
    End Sub

    Protected Sub btnDetClose_Click(sender As Object, e As EventArgs)
        hfDetailOpen.Value = "0"
        detailModal.Attributes("class") = "modal"
        SetDetailEditMode(False)
        If upMain IsNot Nothing Then upMain.Update()
    End Sub

    Protected Sub btnDetRequest_Click(sender As Object, e As EventArgs)
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastReqSoon", "window.showToast('success','Request action will be implemented later');", True)
    End Sub

#End Region

End Class

