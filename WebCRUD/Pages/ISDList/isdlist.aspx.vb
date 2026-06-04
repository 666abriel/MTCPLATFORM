Imports System.Data
Imports System.Data.SqlClient
Imports System.Reflection
Imports System.Web.Script.Services
Imports System.Web.Services
Imports System.Configuration

Public Class isdlist
    Inherits System.Web.UI.Page
    Dim connStr As String = "Server=10.155.128.50; Database=DB_Drive1; User=automation; Password=Pass1234; TrustServerCertificate=True"
    Dim nowWIB As DateTime = DateTime.UtcNow.AddHours(7)

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("Username") Is Nothing Then
            Response.Redirect("~/Pages/Auth/login.aspx")
            Return
        End If

        If Not IsPostBack Then
            ' --- Add form ---
            BindFloors()
            ddlAddline.Enabled = False
            ddlAddStationCode.Enabled = False

            ' --- Filter ---
            BindFilterFloors()
            BindFilterLines(Nothing)
            BindFilterBrands(Nothing, Nothing)

            ' --- Show Table ---
            BindGridFilter(Nothing, Nothing, Nothing)

            modal.Attributes("class") = "modal"

            ' --- Modal Detail ---
            If detailModal IsNot Nothing Then detailModal.Attributes("class") = "modal"
            If hfDetailOpen IsNot Nothing Then hfDetailOpen.Value = "0"
            If hfDetailEditMode IsNot Nothing Then hfDetailEditMode.Value = "0"
            If hfDetId IsNot Nothing Then hfDetId.Value = ""

        Else
            ' --- Modal Add ISD ---
            If hfModalOpen.Value = "1" Then
                modal.Attributes("class") = "modal open"
            Else
                modal.Attributes("class") = "modal close"
            End If

            ' --- Modal Detail ---
            If hfDetailOpen IsNot Nothing AndAlso hfDetailOpen.Value = "1" Then
                detailModal.Attributes("class") = "modal open"
            Else
                detailModal.Attributes("class") = "modal close"
            End If

        End If

    End Sub

#Region "Add Form"
    ' --- LEVEL 1: FLOOR ---
    Private Sub BindFloors()
        Dim dt As New DataTable()
        Using con As New SqlConnection(connStr)
            Using cmd As New SqlCommand("
                SELECT DISTINCT [Floor]
                FROM [dbo].[tbl_Line]
                WHERE [Floor] IS NOT NULL
                ORDER BY [Floor];", con)
                Using da As New SqlDataAdapter(cmd)
                    da.Fill(dt)
                End Using
            End Using
        End Using

        ddlAddFloor.Items.Clear()
        ddlAddFloor.Items.Add(New ListItem("-- Select Floor --", ""))
        ddlAddFloor.DataSource = dt
        ddlAddFloor.DataTextField = "Floor"
        ddlAddFloor.DataValueField = "Floor"
        ddlAddFloor.DataBind()
    End Sub

    Protected Sub ddlAddFloor_SelectedIndexChanged(sender As Object, e As EventArgs)
        ClearDropDown(ddlAddline, "-- Select Line --")
        ClearDropDown(ddlAddStationCode, "-- Select Station Code --")
        ddlAddStationCode.Enabled = False

        Dim valFloor As String = ddlAddFloor.SelectedValue
        If String.IsNullOrWhiteSpace(valFloor) Then
            ddlAddline.Enabled = False
            ReopenModal()
            Exit Sub
        End If

        BindLines(valFloor.Trim())
        ddlAddline.Enabled = True
        ReopenModal()
        hfModalOpen.Value = "1"
    End Sub

    ' --- LEVEL 2: LINE ---
    Private Sub BindLines(floor As String)
        Dim dt As New DataTable()
        Using con As New SqlConnection(connStr)
            Using cmd As New SqlCommand("
                SELECT DISTINCT [Line]
                FROM [dbo].[tbl_Line]
                WHERE [Floor] = @floor AND [Line] IS NOT NULL
                ORDER BY [Line];", con)
                cmd.Parameters.Add("@floor", SqlDbType.NVarChar, 50).Value = floor
                Using da As New SqlDataAdapter(cmd)
                    da.Fill(dt)
                End Using
            End Using
        End Using

        ddlAddline.Items.Clear()
        ddlAddline.Items.Add(New ListItem("-- Select Line --", ""))
        ddlAddline.DataSource = dt
        ddlAddline.DataTextField = "Line"
        ddlAddline.DataValueField = "Line"
        ddlAddline.DataBind()
    End Sub

    Protected Sub ddlAddLine_SelectedIndexChanged(sender As Object, e As EventArgs)
        ClearDropDown(ddlAddStationCode, "-- Select Station Code --")

        Dim valLine As String = ddlAddline.SelectedValue
        If String.IsNullOrWhiteSpace(valLine) Then
            ddlAddStationCode.Enabled = False
            ReopenModal()
            Exit Sub
        End If

        BindStationCodes(valLine.Trim())
        ddlAddStationCode.Enabled = True

        ReopenModal()
    End Sub

    ' --- LEVEL 3: STATION CODE ---
    Private Sub BindStationCodes(line As String)
        Dim dt As New DataTable()
        Using con As New SqlConnection(connStr)
            Using cmd As New SqlCommand("
                SELECT DISTINCT [Station_Code]
                FROM [dbo].[tbl_Line]
                WHERE [Line] = @line AND [Station_Code] IS NOT NULL
                ORDER BY [Station_Code];", con)
                cmd.Parameters.Add("@line", SqlDbType.NVarChar, 100).Value = line
                Using da As New SqlDataAdapter(cmd)
                    da.Fill(dt)
                End Using
            End Using
        End Using

        ddlAddStationCode.Items.Clear()
        ddlAddStationCode.Items.Add(New ListItem("-- Select Station Code --", ""))
        ddlAddStationCode.DataSource = dt
        ddlAddStationCode.DataTextField = "Station_Code"
        ddlAddStationCode.DataValueField = "Station_Code"
        ddlAddStationCode.DataBind()
    End Sub

    Protected Sub btnAdd_Click(sender As Object, e As EventArgs)
        Page.Validate("AddISD")
        If Not Page.IsValid Then
            hfModalOpen.Value = "1"
            ReopenModal()
            Exit Sub
        End If

        Dim floor As String = ddlAddFloor.SelectedValue.Trim()
        Dim line As String = ddlAddline.SelectedValue.Trim()
        Dim stationCode As String = ddlAddStationCode.SelectedValue.Trim()
        Dim brand As String = ddlAddBrand.SelectedValue 'txtAddBrand.Text.Trim()
        Dim model As String = txtAddModel.Text.Trim()
        Dim controller As String = txtAddController.Text.Trim()
        Dim serialNumber As String = txtAddSN.Text.Trim()
        Dim status As String = ddlAddStatus.SelectedValue

        Dim lastCal As Object = DBNull.Value
        If Not String.IsNullOrWhiteSpace(txtAddLastCalibration.Text) Then
            Dim d As DateTime
            If DateTime.TryParse(txtAddLastCalibration.Text, d) Then
                lastCal = d.Date
            Else
                hfModalOpen.Value = "1" : ReopenModal()
                Exit Sub
            End If
        End If

        Dim dueCal As DateTime
        If Not DateTime.TryParse(txtAddDueCalibration.Text, dueCal) Then
            hfModalOpen.Value = "1" : ReopenModal()
            Exit Sub
        End If

        Dim errs As New List(Of String)
        If floor = "" Then errs.Add("Floor wajib dipilih.")
        If line = "" Then errs.Add("Line wajib dipilih.")
        If stationCode = "" Then errs.Add("Station Code wajib dipilih.")
        If brand = "" Then errs.Add("Brand wajib diisi.")
        If model = "" Then errs.Add("Model wajib diisi.")
        If controller = "" Then errs.Add("Controller wajib diisi.")
        If serialNumber = "" Then errs.Add("Serial Number wajib diisi.")
        If status = "" Then errs.Add("Status wajib dipilih.")
        If errs.Count > 0 Then
            hfModalOpen.Value = "1" : ReopenModal()
            Exit Sub
        End If

        ' Serial Number check
        Dim exists As Boolean = False
        Using con As New SqlConnection(connStr)
            Using cmdCheck As New SqlCommand("
                SELECT COUNT(*) FROM [dbo].[tbl_ISDList]
                WHERE LTRIM(RTRIM([Serial_Number])) = @Serial_Number;", con)
                cmdCheck.Parameters.Add("@Serial_Number", SqlDbType.NVarChar).Value = serialNumber
                con.Open()
                Dim count As Integer = Convert.ToInt32(cmdCheck.ExecuteScalar())
                exists = (count > 0)
            End Using
        End Using

        If exists Then
            ClientScript.RegisterStartupScript(Me.GetType(), "showToast", "showToast('error', 'Serial number already registered!');", True)
            hfModalOpen.Value = "1"
            ReopenModal()
            Exit Sub
        End If

        Dim sql As String = "
            INSERT INTO [dbo].[tbl_ISDList]
                ([ID], [Floor], [Line], [Station_Code], [Brand], [Model],
                 [Serial_Number], [Controller], [Status],
                 [Last_Calibration], [Due_Calibration],
                 [CreatedAt], [UpdatedAt])
            SELECT
                RIGHT(REPLICATE('0', 3) + CAST(ISNULL(MAX(CAST(NULLIF(LTRIM(RTRIM([ID])), '') AS INT)), 0) + 1 AS NCHAR(3)), 3) AS [ID],
                @Floor, @Line, @Station_Code, @Brand, @Model,
                @Serial_Number, @Controller, @Status,
                @Last_Calibration, @Due_Calibration,
                @CreatedAt, @UpdatedAt
            FROM [dbo].[tbl_ISDList] WITH (UPDLOCK, HOLDLOCK);
            "

        Try
            Using con As New SqlConnection(connStr)
                Using cmd As New SqlCommand(sql, con)
                    cmd.Parameters.Add("@Floor", SqlDbType.NVarChar).Value = floor
                    cmd.Parameters.Add("@Line", SqlDbType.NVarChar).Value = line
                    cmd.Parameters.Add("@Station_Code", SqlDbType.NVarChar).Value = stationCode
                    cmd.Parameters.Add("@Brand", SqlDbType.NVarChar).Value = brand
                    cmd.Parameters.Add("@Model", SqlDbType.NVarChar).Value = model
                    cmd.Parameters.Add("@Serial_Number", SqlDbType.NVarChar).Value = serialNumber
                    cmd.Parameters.Add("@Controller", SqlDbType.NVarChar).Value = controller
                    cmd.Parameters.Add("@Status", SqlDbType.NVarChar).Value = status
                    cmd.Parameters.Add("@Last_Calibration", SqlDbType.Date).Value = lastCal
                    cmd.Parameters.Add("@Due_Calibration", SqlDbType.Date).Value = dueCal.Date
                    cmd.Parameters.Add("@CreatedAt", SqlDbType.DateTime).Value = nowWIB
                    cmd.Parameters.Add("@UpdatedAt", SqlDbType.DateTime).Value = nowWIB

                    con.Open()
                    cmd.ExecuteNonQuery()
                End Using
            End Using

            ' Success
            ResetModalForm()
            CloseModalOnClient()

            ' --- REBIND FILTER & GRID SESUAI FILTER AKTIF ---
            RebindFiltersPreservingSelection()
            RebindGridRespectingActiveFilter()

            ' Tutup modal (class)
            modal.Attributes("class") = "modal"
            ' Toast
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastAddOk", "window.showToast('success','ISD added successfully');", True)
            ' Refresh charts
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "refreshChartsAfterAdd", "window.refreshCharts && window.refreshCharts();", True)
            ' Update UpdatePanel utama
            If upMain IsNot Nothing Then upMain.Update()

        Catch ex As Exception
            ClientScript.RegisterStartupScript(Me.GetType(), "showToast", "showToast('error', 'Error add new ISD!');", True)
            hfModalOpen.Value = "1"
            ReopenModal()
        End Try
    End Sub

    Protected Sub btnAddCancel(sender As Object, e As EventArgs)
        hfModalOpen.Value = "0"
        ResetModalForm()
    End Sub

    ' --- UTIL ---
    Private Sub ClearDropDown(ddl As DropDownList, placeholderText As String)
        ddl.Items.Clear()
        ddl.Items.Add(New ListItem(placeholderText, ""))
    End Sub

    Private Sub ReopenModal()
        Dim js As String = "window.reopenModalFromServer && window.reopenModalFromServer();"
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "reopenModal", js, True)
    End Sub

    Private Sub CloseModalOnClient()
        Dim js As String = "window.closeModalFromServer && window.closeModalFromServer();"
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "closeModal", js, True)
    End Sub

    Private Sub ResetModalForm()
        ddlAddFloor.SelectedIndex = 0
        ddlAddline.SelectedIndex = 0
        ddlAddline.Enabled = False
        ddlAddStationCode.SelectedIndex = 0
        ddlAddStationCode.Enabled = False
        ddlAddBrand.Text = ""
        txtAddModel.Text = ""
        txtAddController.Text = ""
        txtAddSN.Text = ""
        txtAddLastCalibration.Text = ""
        txtAddDueCalibration.Text = ""
        ddlAddStatus.SelectedIndex = 0
    End Sub

#End Region

#Region "Filter"

    ' Kembalikan filter aktif (Nothing jika kosong)
    Private Function GetActiveFilters() As (floor As String, line As String, brand As String)
        Dim f = If(String.IsNullOrEmpty(ddlFilterFloor.SelectedValue), Nothing, ddlFilterFloor.SelectedValue)
        Dim l = If(String.IsNullOrEmpty(ddlFilterLine.SelectedValue), Nothing, ddlFilterLine.SelectedValue)
        Dim b = If(String.IsNullOrEmpty(ddlFilterBrand.SelectedValue), Nothing, ddlFilterBrand.SelectedValue)
        Return (f, l, b)
    End Function

    ' Rebind FILTER tapi pertahankan pilihan sebelumnya (agar opsi baru muncul)
    Private Sub RebindFiltersPreservingSelection()
        Dim selFloor = ddlFilterFloor.SelectedValue
        Dim selLine = ddlFilterLine.SelectedValue
        Dim selBrand = ddlFilterBrand.SelectedValue

        BindFilterFloors()
        ReSelectIfExists(ddlFilterFloor, selFloor)

        Dim f = ddlFilterFloor.SelectedValue
        BindFilterLines(If(String.IsNullOrEmpty(f), Nothing, f))
        ReSelectIfExists(ddlFilterLine, selLine)

        Dim l = ddlFilterLine.SelectedValue
        BindFilterBrands(
        If(String.IsNullOrEmpty(f), Nothing, f),
        If(String.IsNullOrEmpty(l), Nothing, l)
    )
        ReSelectIfExists(ddlFilterBrand, selBrand)
    End Sub

    ' Rebind GRID sesuai filter aktif
    Private Sub RebindGridRespectingActiveFilter(Optional keepEditIndex As Boolean = False, Optional editIndex As Integer = -1)
        Dim f = GetActiveFilters()
        BindGridFilter(f.floor, f.line, f.brand)

        If keepEditIndex AndAlso editIndex >= 0 Then
            gvISD.EditIndex = editIndex
            BindGridFilter(f.floor, f.line, f.brand)
        End If

        If upMain IsNot Nothing Then upMain.Update()
    End Sub

    Private Sub BindFilterFloors()
        Dim prev As String = ddlFilterFloor.SelectedValue
        Dim dt As New DataTable()
        Using con As New SqlConnection(connStr)
            Using cmd As New SqlCommand("
            SELECT DISTINCT [Floor]
            FROM [dbo].[tbl_ISDList]
            WHERE [Floor] IS NOT NULL AND LTRIM(RTRIM([Floor])) <> ''
            ORDER BY [Floor];", con)
                Using da As New SqlDataAdapter(cmd)
                    da.Fill(dt)
                End Using
            End Using
        End Using

        ddlFilterFloor.Items.Clear()
        ddlFilterFloor.Items.Add(New ListItem("-- Select Floor --", ""))
        ddlFilterFloor.DataSource = dt
        ddlFilterFloor.DataTextField = "Floor"
        ddlFilterFloor.DataValueField = "Floor"
        ddlFilterFloor.DataBind()

        ReSelectIfExists(ddlFilterFloor, prev)
    End Sub

    Private Sub BindFilterLines(floor As String)
        Dim dt As New DataTable()
        Using con As New SqlConnection(connStr)
            Using cmd As New SqlCommand("
                SELECT DISTINCT [Line]
                FROM [dbo].[tbl_ISDList]
                WHERE [Line] IS NOT NULL AND LTRIM(RTRIM([Line])) <> ''
                  AND (@floor IS NULL OR [Floor] = @floor)
                ORDER BY [Line];", con)
                If String.IsNullOrWhiteSpace(floor) Then
                    cmd.Parameters.Add("@floor", SqlDbType.NVarChar).Value = DBNull.Value
                Else
                    cmd.Parameters.Add("@floor", SqlDbType.NVarChar, 100).Value = floor.Trim()
                End If
                Using da As New SqlDataAdapter(cmd)
                    da.Fill(dt)
                End Using
            End Using
        End Using

        Dim prev As String = ddlFilterLine.SelectedValue
        ddlFilterLine.Items.Clear()
        ddlFilterLine.Items.Add(New ListItem("-- Select Line --", ""))
        ddlFilterLine.DataSource = dt
        ddlFilterLine.DataTextField = "Line"
        ddlFilterLine.DataValueField = "Line"
        ddlFilterLine.DataBind()

        ReSelectIfExists(ddlFilterLine, prev)
    End Sub

    Private Sub BindFilterBrands(floor As String, line As String)
        Dim dt As New DataTable()
        Using con As New SqlConnection(connStr)
            Using cmd As New SqlCommand("
                SELECT DISTINCT [Brand]
                FROM [dbo].[tbl_ISDList]
                WHERE [Brand] IS NOT NULL AND LTRIM(RTRIM([Brand])) <> ''
                  AND (@floor IS NULL OR [Floor] = @floor)
                  AND (@line  IS NULL OR [Line]  = @line )
                ORDER BY [Brand];", con)

                If String.IsNullOrWhiteSpace(floor) Then
                    cmd.Parameters.Add("@floor", SqlDbType.NVarChar).Value = DBNull.Value
                Else
                    cmd.Parameters.Add("@floor", SqlDbType.NVarChar, 100).Value = floor.Trim()
                End If

                If String.IsNullOrWhiteSpace(line) Then
                    cmd.Parameters.Add("@line", SqlDbType.NVarChar).Value = DBNull.Value
                Else
                    cmd.Parameters.Add("@line", SqlDbType.NVarChar, 100).Value = line.Trim()
                End If

                Using da As New SqlDataAdapter(cmd)
                    da.Fill(dt)
                End Using
            End Using
        End Using

        Dim prev As String = ddlFilterBrand.SelectedValue
        ddlFilterBrand.Items.Clear()
        ddlFilterBrand.Items.Add(New ListItem("-- Select Brand --", ""))
        ddlFilterBrand.DataSource = dt
        ddlFilterBrand.DataTextField = "Brand"
        ddlFilterBrand.DataValueField = "Brand"
        ddlFilterBrand.DataBind()
        ReSelectIfExists(ddlFilterBrand, prev)
    End Sub

    Private Sub ReSelectIfExists(ddl As DropDownList, previousValue As String)
        If Not String.IsNullOrEmpty(previousValue) Then
            Dim item = ddl.Items.FindByValue(previousValue)
            If item IsNot Nothing Then ddl.SelectedValue = previousValue
        End If
    End Sub

    Protected Sub ddlFilterFloor_SelectedIndexChanged(sender As Object, e As EventArgs)
        Dim floor = ddlFilterFloor.SelectedValue
        BindFilterLines(floor)
        BindFilterBrands(floor, ddlFilterLine.SelectedValue)

        BindGridFilter(If(String.IsNullOrEmpty(floor), Nothing, floor),
                       If(String.IsNullOrEmpty(ddlFilterLine.SelectedValue), Nothing, ddlFilterLine.SelectedValue),
                       If(String.IsNullOrEmpty(ddlFilterBrand.SelectedValue), Nothing, ddlFilterBrand.SelectedValue))
        txtSearchSerial.Text = ""
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "refreshCharts1", "window.refreshCharts && window.refreshCharts();", True)
    End Sub

    Protected Sub ddlFilterLine_SelectedIndexChanged(sender As Object, e As EventArgs)
        Dim floor = ddlFilterFloor.SelectedValue
        Dim line = ddlFilterLine.SelectedValue
        BindFilterBrands(floor, line)

        BindGridFilter(If(String.IsNullOrEmpty(floor), Nothing, floor),
                       If(String.IsNullOrEmpty(line), Nothing, line),
                       If(String.IsNullOrEmpty(ddlFilterBrand.SelectedValue), Nothing, ddlFilterBrand.SelectedValue))
        txtSearchSerial.Text = ""
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "refreshCharts2", "window.refreshCharts && window.refreshCharts();", True)
    End Sub

    Protected Sub ddlFilterBrand_SelectedIndexChanged(sender As Object, e As EventArgs)
        Dim floor = ddlFilterFloor.SelectedValue
        Dim line = ddlFilterLine.SelectedValue
        Dim brand = ddlFilterBrand.SelectedValue

        BindGridFilter(If(String.IsNullOrEmpty(floor), Nothing, floor),
                       If(String.IsNullOrEmpty(line), Nothing, line),
                       If(String.IsNullOrEmpty(brand), Nothing, brand))
        txtSearchSerial.Text = ""
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "refreshCharts3", "window.refreshCharts && window.refreshCharts();", True)
    End Sub

    Private Sub BindGridFilter(floor As String, line As String, brand As String)
        Dim dt As New DataTable()
        Using con As New SqlConnection(connStr)
            Using cmd As New SqlCommand("
                SELECT [ID], [Floor], [Line], [Brand], [Station_Code], [Model], [Serial_Number], [Controller], [Status]
                FROM [dbo].[tbl_ISDList]
                WHERE 1=1
                  AND (@floor IS NULL OR [Floor] = @floor)
                  AND (@line  IS NULL OR [Line]  = @line )
                  AND (@brand IS NULL OR [Brand] = @brand)
                ORDER BY [Line], [Brand];", con)

                cmd.Parameters.Add("@floor", SqlDbType.NVarChar).Value =
                    If(floor Is Nothing, CType(DBNull.Value, Object), floor)
                cmd.Parameters.Add("@line", SqlDbType.NVarChar).Value =
                    If(line Is Nothing, CType(DBNull.Value, Object), line)
                cmd.Parameters.Add("@brand", SqlDbType.NVarChar).Value =
                    If(brand Is Nothing, CType(DBNull.Value, Object), brand)

                Using da As New SqlDataAdapter(cmd)
                    da.Fill(dt)
                End Using
            End Using
        End Using

        gvISD.DataSource = dt
        gvISD.DataBind()
    End Sub

#End Region

#Region "Show Table"

    Private Sub BindGrid()
        Dim dt As New DataTable()
        Using con As New SqlConnection(connStr)
            Using cmd As New SqlCommand("
            SELECT ID, Floor, Line, Station_Code, Brand, Model, Serial_Number, Controller, Status
            FROM dbo.tbl_ISDList
            ORDER BY ID;", con)
                Using da As New SqlDataAdapter(cmd)
                    da.Fill(dt)
                End Using
            End Using
        End Using
        gvISD.DataSource = dt
        gvISD.DataBind()
    End Sub

    Protected Sub gvISD_RowEditing(sender As Object, e As GridViewEditEventArgs)
        gvISD.EditIndex = e.NewEditIndex
        RebindGridRespectingActiveFilter(keepEditIndex:=True, editIndex:=gvISD.EditIndex)
    End Sub

    Protected Sub gvISD_RowCancelingEdit(sender As Object, e As GridViewCancelEditEventArgs)
        gvISD.EditIndex = -1
        RebindGridRespectingActiveFilter()
    End Sub

    Protected Sub gvISD_RowDataBound(sender As Object, e As GridViewRowEventArgs)
        If e.Row.RowType = DataControlRowType.DataRow AndAlso
            (e.Row.RowState And DataControlRowState.Edit) = DataControlRowState.Edit Then

            Dim ddl = TryCast(e.Row.FindControl("ddlEditStatus"), DropDownList)
            If ddl IsNot Nothing Then
                ddl.Items.Clear()
                ddl.Items.Add(New ListItem("OK"))
                ddl.Items.Add(New ListItem("NG"))
                ddl.Items.Add(New ListItem("Unknown"))

                Dim drv = TryCast(e.Row.DataItem, DataRowView)
                If drv IsNot Nothing Then
                    Dim curVal = Convert.ToString(drv("Status"))
                    Dim li = ddl.Items.FindByValue(curVal)
                    If li IsNot Nothing Then ddl.ClearSelection() : li.Selected = True
                End If
            End If
        End If
    End Sub

    Protected Sub gvISD_RowUpdating(sender As Object, e As GridViewUpdateEventArgs)
        Dim row = gvISD.Rows(e.RowIndex)

        Dim idKey As String = Convert.ToString(gvISD.DataKeys(e.RowIndex).Value)

        Dim txtFloor = TryCast(row.FindControl("txtFloor"), TextBox)
        Dim txtLine = TryCast(row.FindControl("txtLine"), TextBox)
        Dim txtStationCode = TryCast(row.FindControl("txtStationCode"), TextBox)
        Dim txtBrand = TryCast(row.FindControl("txtBrand"), TextBox)
        Dim txtModel = TryCast(row.FindControl("txtModel"), TextBox)
        Dim txtController = TryCast(row.FindControl("txtController"), TextBox)

        Dim newFloor = If(txtFloor IsNot Nothing, txtFloor.Text.Trim(), "")
        Dim newLine = If(txtLine IsNot Nothing, txtLine.Text.Trim(), "")
        Dim newStationCode = If(txtStationCode IsNot Nothing, txtStationCode.Text.Trim(), "")
        Dim newBrand = If(txtBrand IsNot Nothing, txtBrand.Text.Trim(), "")
        Dim newModel = If(txtModel IsNot Nothing, txtModel.Text.Trim(), "")
        Dim newController = If(txtController IsNot Nothing, txtController.Text.Trim(), "")
        Dim ddl = TryCast(row.FindControl("ddlEditStatus"), DropDownList)
        Dim newStatus As String = If(ddl IsNot Nothing, ddl.SelectedValue, "")

        Try
            Using con As New SqlConnection(connStr)
                con.Open()

                Dim sql As String
                sql = "UPDATE dbo.tbl_ISDList
                       SET Floor=@floor, Line=@line, Station_Code=@stationcode, Brand=@brand, Model=@model, Controller=@controller, Status=@status, UpdatedAt=DATEADD(HOUR, 7, SYSUTCDATETIME())
                       WHERE ID=@id;"

                Using cmd As New SqlCommand(sql, con)
                    cmd.Parameters.Add("@id", SqlDbType.NChar, 3).Value = idKey
                    cmd.Parameters.Add("@floor", SqlDbType.NVarChar, 100).Value = newFloor
                    cmd.Parameters.Add("@line", SqlDbType.NVarChar, 100).Value = newLine
                    cmd.Parameters.Add("@stationcode", SqlDbType.NVarChar, 100).Value = newStationCode
                    cmd.Parameters.Add("@brand", SqlDbType.NVarChar, 100).Value = newBrand
                    cmd.Parameters.Add("@model", SqlDbType.NVarChar, 100).Value = newModel
                    cmd.Parameters.Add("@controller", SqlDbType.NVarChar, 100).Value = newController
                    cmd.Parameters.Add("@status", SqlDbType.NVarChar, 100).Value = newStatus

                    cmd.ExecuteNonQuery()
                End Using
            End Using

            gvISD.EditIndex = -1
            'BindGrid()

            RebindFiltersPreservingSelection()
            RebindGridRespectingActiveFilter()

            ClientScript.RegisterStartupScript(Me.GetType(), "showToast", "showToast('success', 'Data ISD updated successfully!');", True)
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "refreshChartsAfterUpdate", "window.refreshCharts && window.refreshCharts();", True)
            If upMain IsNot Nothing Then upMain.Update()
        Catch ex As Exception
            ClientScript.RegisterStartupScript(Me.GetType(), "showToast", "showToast('error', 'Error: " & ex.Message.Replace("'", "\'") & "');", True)
        End Try
    End Sub

    Protected Sub gvISD_RowDeleting(sender As Object, e As GridViewDeleteEventArgs)
        Dim idKey As String = Convert.ToString(gvISD.DataKeys(e.RowIndex).Value)
        Try
            Using con As New SqlConnection(connStr)
                Using cmd As New SqlCommand("DELETE FROM dbo.tbl_ISDList WHERE ID=@id;", con)
                    cmd.Parameters.Add("@id", SqlDbType.NChar, 3).Value = idKey
                    con.Open()
                    cmd.ExecuteNonQuery()
                End Using
            End Using
            'BindGrid()

            RebindFiltersPreservingSelection()
            RebindGridRespectingActiveFilter()

            ClientScript.RegisterStartupScript(Me.GetType(), "showToast", "showToast('success', 'Data ISD deleted successfully!');", True)
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "refreshChartsAfterDelete", "window.refreshCharts && window.refreshCharts();", True)
            If upMain IsNot Nothing Then upMain.Update()
        Catch ex As Exception
            ClientScript.RegisterStartupScript(Me.GetType(), "showToast", "showToast('error', 'Error: " & ex.Message.Replace("'", "\'") & "');", True)
        End Try
    End Sub

    Protected Sub gvISD_RowCommand(sender As Object, e As GridViewCommandEventArgs) Handles gvISD.RowCommand
        If e.CommandName = "Detail" Then
            Dim row = TryCast(TryCast(e.CommandSource, Control)?.NamingContainer, GridViewRow)
            If row IsNot Nothing Then
                Dim id = Convert.ToString(gvISD.DataKeys(row.RowIndex).Value)

                ' [CHANGED] Buka modal detail (tanpa redirect)
                hfDetId.Value = id
                LoadDetailById(id)

                ' default read-only mode
                SetDetailEditMode(False)

                hfDetailOpen.Value = "1"
                detailModal.Attributes("class") = "modal open"
                ScriptManager.RegisterStartupScript(Me, Me.GetType(), "reopenDetail", "window.reopenDetailFromServer && window.reopenDetailFromServer();", True)
                If upMain IsNot Nothing Then upMain.Update()
            End If
            Exit Sub
        End If
    End Sub

    Public Function GetStatusText(levelObj As Object) As String
        Dim v As String = levelObj
        Select Case v
            Case "OK" : Return "OK"
            Case "NG" : Return "NG"
            Case Else : Return "Unknown"
        End Select
    End Function

#End Region

#Region "Modal Detail"
    Private Sub LoadDetailById(id As String)
        If String.IsNullOrWhiteSpace(id) Then
            ClientScript.RegisterStartupScript(Me.GetType(), "toastDetailBadId", "showToast('error','Invalid ID');", True)
            Exit Sub
        End If

        Try
            Using con As New SqlConnection(connStr)
                Using cmd As New SqlCommand("
                SELECT [ID], [Floor], [Line], [Station_Num], [Station_Code],
                       [Brand], [Model], [Serial_Number], [Status],
                       [Controller], [FW_Controller], [No_Asset], [Remark],
                       [Last_Calibration], [Due_Calibration], [CreatedAt], [UpdatedAt]
                FROM [dbo].[tbl_ISDList]
                WHERE [ID] = @id;", con)
                    cmd.Parameters.Add("@id", SqlDbType.NChar, 3).Value = id
                    con.Open()
                    Using rd = cmd.ExecuteReader()
                        If rd.Read() Then
                            Dim floor = Convert.ToString(rd("Floor"))
                            Dim lineVal = Convert.ToString(rd("Line"))
                            Dim stationVal = Convert.ToString(rd("Station_Code"))

                            txtDetFloor.Text = floor
                            txtDetStationNum.Text = Convert.ToString(rd("Station_Num"))
                            txtDetBrand.Text = Convert.ToString(rd("Brand"))
                            txtDetModel.Text = Convert.ToString(rd("Model"))
                            txtDetSerial.Text = Convert.ToString(rd("Serial_Number"))
                            txtDetStatus.Text = Convert.ToString(rd("Status"))
                            txtDetController.Text = Convert.ToString(rd("Controller"))
                            txtDetFWController.Text = Convert.ToString(rd("FW_Controller"))
                            txtDetNoAsset.Text = Convert.ToString(rd("No_Asset"))
                            txtDetRemark.Text = Convert.ToString(rd("Remark"))

                            ' bind DDL Line & Station Code
                            BindDetailLines(floor)
                            Dim li = ddlDetLine.Items.FindByValue(lineVal)
                            If li IsNot Nothing Then ddlDetLine.ClearSelection() : li.Selected = True

                            BindDetailStations(lineVal)
                            Dim si = ddlDetStationCode.Items.FindByValue(stationVal)
                            If si IsNot Nothing Then ddlDetStationCode.ClearSelection() : si.Selected = True

                            ' date input format 'yyyy-MM-dd'
                            txtDetLastCal.Text = If(IsDBNull(rd("Last_Calibration")), "", Convert.ToDateTime(rd("Last_Calibration")).ToString("yyyy-MM-dd"))
                            txtDetDueCal.Text = If(IsDBNull(rd("Due_Calibration")), "", Convert.ToDateTime(rd("Due_Calibration")).ToString("yyyy-MM-dd"))
                            txtDetCreatedAt.Text = If(IsDBNull(rd("CreatedAt")), "", Convert.ToDateTime(rd("CreatedAt")).ToString("yyyy-MM-dd HH:mm:ss"))
                            txtDetUpdatedAt.Text = If(IsDBNull(rd("UpdatedAt")), "", Convert.ToDateTime(rd("UpdatedAt")).ToString("yyyy-MM-dd HH:mm:ss"))
                        Else
                            ClientScript.RegisterStartupScript(Me.GetType(), "toastDetailNotFound", "showToast('error','Data not found');", True)
                        End If
                    End Using
                End Using
            End Using
        Catch ex As Exception
            ClientScript.RegisterStartupScript(Me.GetType(), "toastDetailErr", "showToast('error','Error load detail: " & ex.Message.Replace("'", "\'") & "');", True)
        End Try
    End Sub

    Private Sub SetDetailEditMode(enabled As Boolean)
        hfDetailEditMode.Value = If(enabled, "1", "0")

        txtDetFloor.ReadOnly = Not enabled
        txtDetStationNum.ReadOnly = Not enabled
        txtDetBrand.ReadOnly = Not enabled
        txtDetModel.ReadOnly = Not enabled
        txtDetSerial.ReadOnly = Not enabled   ' kalau mau lock serial → set True
        txtDetStatus.ReadOnly = Not enabled
        txtDetController.ReadOnly = Not enabled
        txtDetFWController.ReadOnly = Not enabled
        txtDetNoAsset.ReadOnly = Not enabled
        txtDetRemark.ReadOnly = Not enabled

        txtDetLastCal.ReadOnly = Not enabled
        txtDetDueCal.ReadOnly = Not enabled

        ddlDetLine.Enabled = enabled
        ddlDetStationCode.Enabled = enabled

        txtDetCreatedAt.ReadOnly = True
        txtDetUpdatedAt.ReadOnly = True

        btnDetEdit.Visible = Not enabled
        btnDetUpdate.Visible = enabled
        btnDetCancel.Visible = enabled
    End Sub

    Protected Sub btnDetEdit_Click(sender As Object, e As EventArgs)
        SetDetailEditMode(True)
        hfDetailOpen.Value = "1"
        detailModal.Attributes("class") = "modal open"
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "reopenDetailEdit", "window.reopenDetailFromServer && window.reopenDetailFromServer();", True)
        If upMain IsNot Nothing Then upMain.Update()
    End Sub

    Protected Sub btnDetCancel_Click(sender As Object, e As EventArgs)
        Dim id = hfDetId.Value
        LoadDetailById(id)
        SetDetailEditMode(False)
        hfDetailOpen.Value = "1"
        detailModal.Attributes("class") = "modal open"
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "reopenDetailCancel", "window.reopenDetailFromServer && window.reopenDetailFromServer();", True)
        If upMain IsNot Nothing Then upMain.Update()
    End Sub

    Protected Sub btnDetUpdate_Click(sender As Object, e As EventArgs)
        Dim id = hfDetId.Value
        If String.IsNullOrWhiteSpace(id) Then
            ClientScript.RegisterStartupScript(Me.GetType(), "toastUpdateNoId", "showToast('error','Missing ID');", True)
            Exit Sub
        End If

        Dim newFloor = txtDetFloor.Text.Trim()
        Dim newLine = ddlDetLine.SelectedValue
        Dim newStationNum = txtDetStationNum.Text.Trim()
        Dim newStationCode = ddlDetStationCode.SelectedValue
        Dim newBrand = txtDetBrand.Text.Trim()
        Dim newModel = txtDetModel.Text.Trim()
        Dim newSerial = txtDetSerial.Text.Trim()
        Dim newStatus = txtDetStatus.Text.Trim()
        Dim newController = txtDetController.Text.Trim()
        Dim newFWController = txtDetFWController.Text.Trim()
        Dim newNoAsset = txtDetNoAsset.Text.Trim()
        Dim newRemark = txtDetRemark.Text.Trim()

        Dim lastCalParam As Object = DBNull.Value
        Dim dueCalParam As Object = DBNull.Value
        Dim tmpDate As DateTime
        If DateTime.TryParse(txtDetLastCal.Text, tmpDate) Then lastCalParam = tmpDate.Date
        If DateTime.TryParse(txtDetDueCal.Text, tmpDate) Then dueCalParam = tmpDate.Date

        Dim errs As New List(Of String)
        If String.IsNullOrWhiteSpace(newLine) Then errs.Add("Line is required.")
        If String.IsNullOrWhiteSpace(newStationCode) Then errs.Add("Station Code is required.")
        If String.IsNullOrWhiteSpace(newSerial) Then errs.Add("Serial Number is required.")
        If String.IsNullOrWhiteSpace(newStatus) Then errs.Add("Status is required.")
        If errs.Count > 0 Then
            ClientScript.RegisterStartupScript(Me.GetType(), "toastUpdateErrVal", "showToast('error','" & String.Join(" ", errs).Replace("'", "\'") & "');", True)
            ' Tetap di edit mode jika ada error
            SetDetailEditMode(True)
            hfDetailOpen.Value = "1" : detailModal.Attributes("class") = "modal open"
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "reopenDetailErr", "window.reopenDetailFromServer && window.reopenDetailFromServer();", True)
            If upMain IsNot Nothing Then upMain.Update()
            Exit Sub
        End If

        Try
            Using con As New SqlConnection(connStr)
                con.Open()
                Using cmd As New SqlCommand("
                UPDATE [dbo].[tbl_ISDList]
                SET [Floor] = @floor,
                    [Line] = @line,
                    [Station_Num] = @stationNum,
                    [Station_Code] = @stationCode,
                    [Brand] = @brand,
                    [Model] = @model,
                    [Serial_Number] = @serial,
                    [Status] = @status,
                    [Controller] = @controller,
                    [FW_Controller] = @fwController,
                    [No_Asset] = @noAsset,
                    [Remark] = @remark,
                    [Last_Calibration] = @lastCal,
                    [Due_Calibration] = @dueCal,
                    [UpdatedAt] = DATEADD(HOUR, 7, SYSUTCDATETIME())
                WHERE [ID] = @id;", con)

                    cmd.Parameters.Add("@id", SqlDbType.NChar, 3).Value = id
                    cmd.Parameters.Add("@floor", SqlDbType.NVarChar).Value = newFloor
                    cmd.Parameters.Add("@line", SqlDbType.NVarChar).Value = newLine
                    cmd.Parameters.Add("@stationNum", SqlDbType.NVarChar).Value = If(String.IsNullOrEmpty(newStationNum), CType(DBNull.Value, Object), newStationNum)
                    cmd.Parameters.Add("@stationCode", SqlDbType.NVarChar).Value = newStationCode
                    cmd.Parameters.Add("@brand", SqlDbType.NVarChar).Value = newBrand
                    cmd.Parameters.Add("@model", SqlDbType.NVarChar).Value = newModel
                    cmd.Parameters.Add("@serial", SqlDbType.NVarChar).Value = newSerial
                    cmd.Parameters.Add("@status", SqlDbType.NVarChar).Value = newStatus
                    cmd.Parameters.Add("@controller", SqlDbType.NVarChar).Value = newController
                    cmd.Parameters.Add("@fwController", SqlDbType.NVarChar).Value = If(String.IsNullOrEmpty(newFWController), CType(DBNull.Value, Object), newFWController)
                    cmd.Parameters.Add("@noAsset", SqlDbType.NVarChar).Value = If(String.IsNullOrEmpty(newNoAsset), CType(DBNull.Value, Object), newNoAsset)
                    cmd.Parameters.Add("@remark", SqlDbType.NVarChar).Value = If(String.IsNullOrEmpty(newRemark), CType(DBNull.Value, Object), newRemark)
                    cmd.Parameters.Add("@lastCal", SqlDbType.Date).Value = lastCalParam
                    cmd.Parameters.Add("@dueCal", SqlDbType.Date).Value = dueCalParam

                    cmd.ExecuteNonQuery()
                End Using
            End Using

            ' reload & kembali read-only
            LoadDetailById(id)
            SetDetailEditMode(False)

            RebindFiltersPreservingSelection()
            RebindGridRespectingActiveFilter()

            ClientScript.RegisterStartupScript(Me.GetType(), "toastUpdateOk", "showToast('success','ISD data updated successfully');", True)
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "refreshChartsAfterUpdateDetail", "window.refreshCharts && window.refreshCharts();", True)

            hfDetailOpen.Value = "1" : detailModal.Attributes("class") = "modal open"
            If upMain IsNot Nothing Then upMain.Update()
        Catch ex As Exception
            ClientScript.RegisterStartupScript(Me.GetType(), "toastUpdateErr", "showToast('error','Error update: " & ex.Message.Replace("'", "\'") & "');", True)
        End Try
    End Sub

    Protected Sub btnSearchSerial_Click(sender As Object, e As EventArgs)
        Dim selFloor As String = ddlFilterFloor.SelectedValue
        Dim selLine As String = ddlFilterLine.SelectedValue
        Dim selBrand As String = ddlFilterBrand.SelectedValue

        Dim serial As String = If(txtSearchSerial IsNot Nothing, txtSearchSerial.Text.Trim(), "")
        If String.IsNullOrWhiteSpace(serial) Then
            ClientScript.RegisterStartupScript(Me.GetType(), "toastSearchEmpty", "showToast('error','Please input the Serial Number');", True)
            Exit Sub
        End If

        Try
            Dim dt As New DataTable()
            Using con As New SqlConnection(connStr)
                Using cmd As New SqlCommand("
                    SELECT [ID], [Floor], [Line], [Brand], [Station_Code], [Model], [Serial_Number], [Controller], [Status]
                    FROM [dbo].[tbl_ISDList]
                    WHERE LTRIM(RTRIM([Serial_Number])) = @sn;", con)
                    cmd.Parameters.Add("@sn", SqlDbType.NVarChar).Value = serial
                    Using da As New SqlDataAdapter(cmd)
                        da.Fill(dt)
                    End Using
                End Using
            End Using

            If dt.Rows.Count = 0 Then
                ClientScript.RegisterStartupScript(Me.GetType(), "showToast", "showToast('error', 'Serial Number not found!');", True)
                ReapplyFilterSelections(selFloor, selLine, selBrand)
                If upMain IsNot Nothing Then upMain.Update()
                Exit Sub
            End If

            gvISD.EditIndex = -1
            gvISD.DataSource = dt
            gvISD.DataBind()

            ReapplyFilterSelections(selFloor, selLine, selBrand)
            If upMain IsNot Nothing Then upMain.Update()

            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "refreshChartsAfterSearch", "window.refreshCharts && window.refreshCharts();", True)
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastAddOk", "window.showToast('success','1 record found for the input Serial Number');", True)
        Catch ex As Exception
            ClientScript.RegisterStartupScript(Me.GetType(), "toastSearchErr", "showToast('error','Error search: " & ex.Message.Replace("'", "\'") & "');", True)
            ReapplyFilterSelections(selFloor, selLine, selBrand)
        End Try
    End Sub

    Protected Sub btnClearSearch_Click(sender As Object, e As EventArgs)
        If txtSearchSerial IsNot Nothing Then txtSearchSerial.Text = ""
        'RebindFiltersPreservingSelection()
        RebindGridRespectingActiveFilter()
        If upMain IsNot Nothing Then upMain.Update()
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "refreshChartsClearSearch", "window.refreshCharts && window.refreshCharts();", True)
    End Sub

    Private Sub BindDetailLines(floor As String)
        Dim dt As New DataTable()
        Using con As New SqlConnection(connStr)
            Using cmd As New SqlCommand("
            SELECT DISTINCT LTRIM(RTRIM([Line])) AS [Line]
            FROM [dbo].[tbl_Line]
            WHERE [Line] IS NOT NULL AND LTRIM(RTRIM([Line])) <> ''
              AND (@floor IS NULL OR [Floor] = @floor)
            ORDER BY [Line];", con)

                If String.IsNullOrWhiteSpace(floor) Then
                    cmd.Parameters.Add("@floor", SqlDbType.NVarChar).Value = DBNull.Value
                Else
                    cmd.Parameters.Add("@floor", SqlDbType.NVarChar, 100).Value = floor.Trim()
                End If

                Using da As New SqlDataAdapter(cmd)
                    da.Fill(dt)
                End Using
            End Using
        End Using

        ddlDetLine.Items.Clear()
        ddlDetLine.Items.Add(New ListItem("-- Select Line --", ""))
        ddlDetLine.DataSource = dt
        ddlDetLine.DataTextField = "Line"
        ddlDetLine.DataValueField = "Line"
        ddlDetLine.DataBind()
    End Sub

    Private Sub BindDetailStations(line As String)
        Dim dt As New DataTable()
        Using con As New SqlConnection(connStr)
            Using cmd As New SqlCommand("
            SELECT DISTINCT LTRIM(RTRIM([Station_Code])) AS [Station_Code]
            FROM [dbo].[tbl_Line]
            WHERE [Station_Code] IS NOT NULL AND LTRIM(RTRIM([Station_Code])) <> ''
              AND (@line IS NULL OR [Line] = @line)
            ORDER BY [Station_Code];", con)

                If String.IsNullOrWhiteSpace(line) Then
                    cmd.Parameters.Add("@line", SqlDbType.NVarChar).Value = DBNull.Value
                Else
                    cmd.Parameters.Add("@line", SqlDbType.NVarChar, 100).Value = line.Trim()
                End If

                Using da As New SqlDataAdapter(cmd)
                    da.Fill(dt)
                End Using
            End Using
        End Using

        ddlDetStationCode.Items.Clear()
        ddlDetStationCode.Items.Add(New ListItem("-- Select Station Code --", ""))
        ddlDetStationCode.DataSource = dt
        ddlDetStationCode.DataTextField = "Station_Code"
        ddlDetStationCode.DataValueField = "Station_Code"
        ddlDetStationCode.DataBind()
    End Sub

    Protected Sub ddlDetLine_SelectedIndexChanged(sender As Object, e As EventArgs)
        Dim selLine As String = ddlDetLine.SelectedValue
        BindDetailStations(selLine)

        ' pastikan modal tetap terbuka setelah partial postback
        hfDetailOpen.Value = "1"
        detailModal.Attributes("class") = "modal open"
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "reopenDetailLineChanged", "window.reopenDetailFromServer && window.reopenDetailFromServer();", True)
        If upMain IsNot Nothing Then upMain.Update()
    End Sub

    ' [ADDED] Helper untuk mengembalikan selection filter
    Private Sub ReapplyFilterSelections(selFloor As String, selLine As String, selBrand As String)
        ' Jangan panggil BindFilterFloors/Lines/Brands di sini agar tidak reset.
        If String.IsNullOrEmpty(selFloor) Then
            Dim fItem = ddlFilterFloor.Items.FindByValue(selFloor)
            If fItem IsNot Nothing Then ddlFilterFloor.SelectedValue = selFloor
        Else
            ddlFilterFloor.SelectedIndex = 0
        End If

        If String.IsNullOrEmpty(selLine) Then
            Dim lItem = ddlFilterLine.Items.FindByValue(selLine)
            If lItem IsNot Nothing Then ddlFilterLine.SelectedValue = selLine
        Else
            ddlFilterLine.SelectedIndex = 0
        End If

        If String.IsNullOrEmpty(selBrand) Then
            Dim bItem = ddlFilterBrand.Items.FindByValue(selBrand)
            If bItem IsNot Nothing Then ddlFilterBrand.SelectedValue = selBrand
        Else
            ddlFilterBrand.SelectedIndex = 0
        End If
    End Sub


#End Region

#Region "Graph (WebMethods)"

    Public Class ChartItem
        Public Property name As String
        Public Property value As Integer
    End Class

    Public Class ChartItemColor
        Public Property name As String
        Public Property value As Integer
        Public Property color As String
    End Class

    Public Class ChartPayloadFiltered
        Public Property brand As List(Of ChartItem)
        Public Property model As List(Of ChartItem)
        Public Property status As List(Of ChartItemColor)
    End Class

    <WebMethod()>
    <ScriptMethod(ResponseFormat:=ResponseFormat.Json)>
    Public Shared Function GetChartsFiltered(floor As String, line As String, brand As String) As ChartPayloadFiltered
        Dim connStr As String = "Server=10.155.128.50; Database=DB_Drive1; User=automation; Password=Pass1234; TrustServerCertificate=True"

        Dim payload As New ChartPayloadFiltered With {
            .brand = New List(Of ChartItem)(),
            .model = New List(Of ChartItem)(),
            .status = New List(Of ChartItemColor)()
        }

        Using cn As New SqlConnection(connStr)
            cn.Open()

            Dim pFloor = If(String.IsNullOrWhiteSpace(floor), CType(DBNull.Value, Object), floor.Trim())
            Dim pLine = If(String.IsNullOrWhiteSpace(line), CType(DBNull.Value, Object), line.Trim())
            Dim pBrand = If(String.IsNullOrWhiteSpace(brand), CType(DBNull.Value, Object), brand.Trim())

            ' BRAND
            Using cmd As New SqlCommand("
                SELECT COALESCE(NULLIF(LTRIM(RTRIM(Brand)), ''), 'Unknown') AS name,
                       COUNT(*) AS value
                FROM dbo.tbl_ISDList
                WHERE (@floor IS NULL OR Floor=@floor)
                  AND (@line  IS NULL OR [Line]=@line)
                  AND (@brand IS NULL OR Brand=@brand)
                GROUP BY COALESCE(NULLIF(LTRIM(RTRIM(Brand)), ''), 'Unknown')
                ORDER BY value DESC;", cn)
                cmd.Parameters.Add("@floor", SqlDbType.NVarChar, 100).Value = pFloor
                cmd.Parameters.Add("@line", SqlDbType.NVarChar, 100).Value = pLine
                cmd.Parameters.Add("@brand", SqlDbType.NVarChar, 100).Value = pBrand
                Using rd = cmd.ExecuteReader()
                    While rd.Read()
                        payload.brand.Add(New ChartItem With {
                            .name = rd("name").ToString(),
                            .value = Convert.ToInt32(rd("value"))
                        })
                    End While
                End Using
            End Using

            ' MODEL
            Using cmd As New SqlCommand("
                SELECT COALESCE(NULLIF(LTRIM(RTRIM(Model)), ''), 'Unknown') AS name,
                       COUNT(*) AS value
                FROM dbo.tbl_ISDList
                WHERE (@floor IS NULL OR Floor=@floor)
                  AND (@line  IS NULL OR [Line]=@line)
                  AND (@brand IS NULL OR Brand=@brand)
                GROUP BY COALESCE(NULLIF(LTRIM(RTRIM(Model)), ''), 'Unknown')
                ORDER BY value DESC;", cn)
                cmd.Parameters.Add("@floor", SqlDbType.NVarChar, 100).Value = pFloor
                cmd.Parameters.Add("@line", SqlDbType.NVarChar, 100).Value = pLine
                cmd.Parameters.Add("@brand", SqlDbType.NVarChar, 100).Value = pBrand
                Using rd = cmd.ExecuteReader()
                    While rd.Read()
                        payload.model.Add(New ChartItem With {
                            .name = rd("name").ToString(),
                            .value = Convert.ToInt32(rd("value"))
                        })
                    End While
                End Using
            End Using

            ' STATUS + warna
            Using cmd As New SqlCommand("
                SELECT COALESCE(NULLIF(LTRIM(RTRIM(Status)), ''), 'Unknown') AS name,
                       COUNT(*) AS value
                FROM dbo.tbl_ISDList
                WHERE (@floor IS NULL OR Floor=@floor)
                  AND (@line  IS NULL OR [Line]=@line)
                  AND (@brand IS NULL OR Brand=@brand)
                GROUP BY COALESCE(NULLIF(LTRIM(RTRIM(Status)), ''), 'Unknown')
                ORDER BY value DESC;", cn)
                cmd.Parameters.Add("@floor", SqlDbType.NVarChar, 100).Value = pFloor
                cmd.Parameters.Add("@line", SqlDbType.NVarChar, 100).Value = pLine
                cmd.Parameters.Add("@brand", SqlDbType.NVarChar, 100).Value = pBrand
                Using rd = cmd.ExecuteReader()
                    While rd.Read()
                        Dim nm = rd("name").ToString().Trim().ToUpperInvariant()
                        Dim clr As String = If(nm = "OK", "#2FA84F", If(nm = "NG", "#E11D48", "#F59F00"))
                        payload.status.Add(New ChartItemColor With {
                            .name = rd("name").ToString(),
                            .value = Convert.ToInt32(rd("value")),
                            .color = clr
                        })
                    End While
                End Using
            End Using
        End Using

        Return payload
    End Function

#End Region

End Class
