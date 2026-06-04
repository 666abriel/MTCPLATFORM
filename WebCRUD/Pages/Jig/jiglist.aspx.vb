Imports System.Data
Imports System.Data.SqlClient
Imports System.Configuration

Public Class jiglist
    Inherits System.Web.UI.Page
    Dim connStr As String = "Server=10.155.128.50; Database=DB_Drive1; User=automation; Password=Pass1234; TrustServerCertificate=True"

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("Username") Is Nothing Then
            Response.Redirect("~/Pages/Auth/login.aspx")
            Return
        End If

        If Not IsPostBack Then

            ' --- PAGES ---
            SetStep("list")

            ' --- FILTER JIG LIST ---
            BindFilterFloors()
            BindFilterLines(Nothing)

            ' --- ADD JIG LIST ---
            BindFloors()
            LoadJigCodes()

            ' --- SHOW TABLE JIG LIST ---
            BindGridFilter(Nothing, Nothing)

            ' --- SHOW TABLE JIG LIST ---
            BindGridBOM()

            ' --- ADD JIG BOM ---
            LoadMaterialList1()
            LoadMaterialList2()
            LoadMaterialList3()
            LoadMaterialList4()
            LoadMaterialList5()
            LoadMaterialList6()
            LoadMaterialList7()
            LoadMaterialList8()
            LoadMaterialList9()
            LoadMaterialList10()

            ' ===== MATERIAL =====
            'ADD FORM
            BindCustom()

            'FILTER
            BindFilterSupplier()

            'CARDS
            BindJigCards()

        End If

    End Sub

#Region "SELECTION"

    Private Sub SetStep(stepb As String)
        pnlJigList.Visible = (stepb = "list")
        pnlJigBOM.Visible = (stepb = "bom")
        pnlJigMaterial.Visible = (stepb = "material")

        pnlJigList.Update()
        pnlJigBOM.Update()
        pnlJigMaterial.Update()

        ' reset class
        btnStepJigList.CssClass = "step-btn inactive"
        btnStepJigBOM.CssClass = "step-btn inactive"
        btnStepJigMaterial.CssClass = "step-btn inactive"

        If stepb = "list" Then btnStepJigList.CssClass = "step-btn active"
        If stepb = "bom" Then btnStepJigBOM.CssClass = "step-btn active"
        If stepb = "material" Then btnStepJigMaterial.CssClass = "step-btn active"

        ' Di SetStep(stepb), setelah set panel Visible dan Update():
        hfJigListDetailOpen.Value = "0"
        hfBOMDetailOpen.Value = "0"
        hfDetailOpen.Value = "0"
        hfModalAddJig.Value = "0"
        hfModalAddJigBOM.Value = "0"
        hfModalAddMaterial.Value = "0"

        detailJigList.Attributes("class") = "modal"
        detailBOMModal.Attributes("class") = "modal"
        detailModal.Attributes("class") = "modal"
        modalAddJig.Attributes("class") = "modal"
        modalAddJigBOM.Attributes("class") = "modal"
        modalAddMaterial.Attributes("class") = "modal"
    End Sub

    Protected Sub btnStepJigList_Click(sender As Object, e As EventArgs)
        SetStep("list")
    End Sub

    Protected Sub btnStepJigBOM_Click(sender As Object, e As EventArgs)
        SetStep("bom")
    End Sub

    Protected Sub btnStepJigMaterial_Click(sender As Object, e As EventArgs)
        SetStep("material")
    End Sub

#End Region

    'JIG LIST
#Region "ADD JIG LIST"
    Private Sub BindFloors()
        ddlAddFloor.Items.Clear()
        ddlAddFloor.Items.Add(New ListItem("-- Select Floor --", ""))

        Using con As New SqlConnection(connStr)
            Dim sql As String = "
                    SELECT DISTINCT LTRIM(RTRIM(Floor)) AS Floor
                    FROM dbo.tbl_Line
                    WHERE NULLIF(LTRIM(RTRIM(Floor)),'') IS NOT NULL
                    ORDER BY Floor"
            Using cmd As New SqlCommand(sql, con)
                con.Open()
                Using rd = cmd.ExecuteReader()
                    While rd.Read()
                        ddlAddFloor.Items.Add(New ListItem(rd("Floor").ToString(), rd("Floor").ToString()))
                    End While
                End Using
            End Using
        End Using
    End Sub

    Private Sub BindLines(ByVal floor As String)
        ddlAddLine.Items.Clear()
        ddlAddLine.Items.Add(New ListItem("-- Select Line --", ""))
        ddlAddLine.Enabled = False

        ddlAddStationCode.Items.Clear()
        ddlAddStationCode.Items.Add(New ListItem("-- Select Station Code --", ""))
        ddlAddStationCode.Enabled = False

        If String.IsNullOrWhiteSpace(floor) Then Exit Sub

        Using con As New SqlConnection(connStr)
            Dim sql As String = "
                    SELECT DISTINCT LTRIM(RTRIM(Line)) AS Line
                    FROM dbo.tbl_Line
                    WHERE LTRIM(RTRIM(Floor))=@Floor
                      AND NULLIF(LTRIM(RTRIM(Line)),'') IS NOT NULL
                    ORDER BY Line"
            Using cmd As New SqlCommand(sql, con)
                cmd.Parameters.Add("@Floor", SqlDbType.NVarChar, 50).Value = floor
                con.Open()
                Using rd = cmd.ExecuteReader()
                    Dim hasData As Boolean = False
                    While rd.Read()
                        ddlAddLine.Items.Add(New ListItem(rd("Line").ToString(), rd("Line").ToString()))
                        hasData = True
                    End While
                    ddlAddLine.Enabled = hasData
                End Using
            End Using
        End Using
    End Sub

    Private Sub BindStations(ByVal floor As String, ByVal line As String)
        ddlAddStationCode.Items.Clear()
        ddlAddStationCode.Items.Add(New ListItem("-- Select Station Code --", ""))
        ddlAddStationCode.Enabled = False

        If String.IsNullOrWhiteSpace(floor) OrElse String.IsNullOrWhiteSpace(line) Then Exit Sub

        Using con As New SqlConnection(connStr)
            Dim sql As String = "
                    SELECT DISTINCT LTRIM(RTRIM(Station_Code)) AS Station_Code
                    FROM dbo.tbl_Line
                    WHERE LTRIM(RTRIM(Floor))=@Floor
                      AND LTRIM(RTRIM(Line))=@Line
                      AND NULLIF(LTRIM(RTRIM(Station_Code)),'') IS NOT NULL
                    ORDER BY Station_Code"
            Using cmd As New SqlCommand(sql, con)
                cmd.Parameters.Add("@Floor", SqlDbType.NVarChar, 50).Value = floor
                cmd.Parameters.Add("@Line", SqlDbType.NVarChar, 200).Value = line
                con.Open()
                Using rd = cmd.ExecuteReader()
                    Dim hasData As Boolean = False
                    While rd.Read()
                        Dim st = rd("Station_Code").ToString()
                        ddlAddStationCode.Items.Add(New ListItem(st, st))
                        hasData = True
                    End While
                    ddlAddStationCode.Enabled = hasData
                End Using
            End Using
        End Using
    End Sub

    Protected Sub ddlAddFloor_SelectedIndexChanged(sender As Object, e As EventArgs)
        ClearDropDown(ddlAddLine, "-- Select Line --")
        ClearDropDown(ddlAddStationCode, "-- Select Station Code --")
        ddlAddStationCode.Enabled = False

        Dim valFloor As String = ddlAddFloor.SelectedValue
        If String.IsNullOrWhiteSpace(valFloor) Then
            ddlAddLine.Enabled = False
            ReopenModal() ' [OK] sekarang server-side
            Exit Sub
        End If

        BindLines(ddlAddFloor.SelectedValue)
        ddlAddLine.Enabled = True
        ReopenModal() ' [OK] sekarang server-side
        hfModalAddJig.Value = "1"
    End Sub

    Protected Sub ddlAddLine_SelectedIndexChanged(sender As Object, e As EventArgs)
        ClearDropDown(ddlAddStationCode, "-- Select Station Code --")

        Dim valLine As String = ddlAddLine.SelectedValue
        If String.IsNullOrWhiteSpace(valLine) Then
            ddlAddStationCode.Enabled = False
            ReopenModal() ' [OK] sekarang server-side
            Exit Sub
        End If

        BindStations(ddlAddFloor.SelectedValue, ddlAddLine.SelectedValue)
        ddlAddStationCode.Enabled = True

        ' [FIX] pastikan hidden field tetap "1" agar modal tidak tertutup setelah AutoPostBack
        hfModalAddJig.Value = "1"
        ReopenModal() ' [OK] sekarang server-side
    End Sub

    Private Sub LoadJigCodes()
        ddlAddJigCode.Items.Clear()
        ddlAddJigCode.Items.Add(New ListItem("-- Select Jig Code --", ""))

        Using con As New SqlConnection(connStr)
            Dim sql As String = "
            SELECT DISTINCT LTRIM(RTRIM(jig_code)) AS jig_code
            FROM dbo.tbl_JigComposition
            WHERE jig_code IS NOT NULL AND LTRIM(RTRIM(jig_code)) <> ''
            ORDER BY jig_code;"

            Using cmd As New SqlCommand(sql, con)
                con.Open()
                Using rd = cmd.ExecuteReader()
                    While rd.Read()
                        ddlAddJigCode.Items.Add(
                        New ListItem(rd("jig_code").ToString(), rd("jig_code").ToString())
                    )
                    End While
                End Using
            End Using
        End Using
    End Sub

    Protected Sub btnAdd_Click(sender As Object, e As EventArgs)
        If Not Page.IsValid Then
            ' [FIX] server-side reopen modal (tanpa panggil JS yang tidak ada)
            hfModalAddJig.Value = "1"
            modalAddJig.Attributes("class") = "modal open"
            If pnlJigList IsNot Nothing Then pnlJigList.Update()
            Exit Sub
        End If

        Dim jigFloor As String = ddlAddFloor.SelectedValue?.Trim()
        Dim jigLine As String = ddlAddLine.SelectedValue?.Trim()
        Dim jigStation As String = ddlAddStationCode.SelectedValue?.Trim()
        Dim jigNumber As String = txtAddJigNumber.Text.Trim()
        Dim jigName As String = txtAddJigName.Text.Trim()
        Dim jigCode As String = ddlAddJigCode.SelectedValue?.Trim()
        Dim jigStatus As String = ddlAddJigStatus.SelectedValue?.Trim()

        Try
            Using con As New SqlConnection(connStr)
                con.Open()

                ' cek duplikasi jig_number
                Using chkCmd As New SqlCommand("SELECT COUNT(1) FROM dbo.tbl_JigList WHERE LTRIM(RTRIM(jig_number)) = @jnum", con)
                    chkCmd.Parameters.Add("@jnum", SqlDbType.NVarChar).Value = jigNumber
                    Dim exists As Integer = Convert.ToInt32(chkCmd.ExecuteScalar())
                    If exists > 0 Then
                        ShowToast("error", $"Jig Number '{jigNumber}' already registered!.")
                        ' [FIX] server-side reopen modal setelah gagal (tanpa JS)
                        hfModalAddJig.Value = "1"
                        modalAddJig.Attributes("class") = "modal open"
                        If pnlJigList IsNot Nothing Then pnlJigList.Update()
                        Exit Sub
                    End If
                End Using

                'insert data
                Dim sql As String = "
                        INSERT INTO dbo.tbl_JigList (jig_number, jig_name, jig_floor, jig_line, jig_station, jig_code, jig_status)
                        VALUES (@jnum, @jname, @jfloor, @jline, @jstation, @jcode, @jstatus);"
                Using insCmd As New SqlCommand(sql, con)
                    insCmd.Parameters.Add("@jnum", SqlDbType.NVarChar).Value = jigNumber
                    insCmd.Parameters.Add("@jname", SqlDbType.NVarChar).Value = If(String.IsNullOrWhiteSpace(jigName), DBNull.Value, CType(jigName, Object))
                    insCmd.Parameters.Add("@jfloor", SqlDbType.NVarChar).Value = If(String.IsNullOrWhiteSpace(jigFloor), DBNull.Value, CType(jigFloor, Object))
                    insCmd.Parameters.Add("@jline", SqlDbType.NVarChar).Value = If(String.IsNullOrWhiteSpace(jigLine), DBNull.Value, CType(jigLine, Object))
                    insCmd.Parameters.Add("@jstation", SqlDbType.NVarChar).Value = If(String.IsNullOrWhiteSpace(jigStation), DBNull.Value, CType(jigStation, Object))
                    insCmd.Parameters.Add("@jcode", SqlDbType.NVarChar).Value = If(String.IsNullOrWhiteSpace(jigCode), DBNull.Value, CType(jigCode, Object))
                    insCmd.Parameters.Add("@jstatus", SqlDbType.NVarChar).Value = If(String.IsNullOrWhiteSpace(jigStatus), DBNull.Value, CType(jigStatus, Object))
                    insCmd.ExecuteNonQuery()
                End Using
            End Using

            'sukses
            hfModalAddJig.Value = "0"
            ResetModalForm()
            'modalAddJig.Attributes("class") = "modal"
            If pnlJigList IsNot Nothing Then pnlJigList.Update()
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastAddOk", "window.showToast('success','Jig added successfully');", True)

            ' --- REFRESH GRID SESUAI FILTER AKTIF ---
            Dim floor As String = If(String.IsNullOrEmpty(ddlFilterFloor.SelectedValue), Nothing, ddlFilterFloor.SelectedValue)
            Dim line As String = If(String.IsNullOrEmpty(ddlFilterLine.SelectedValue), Nothing, ddlFilterLine.SelectedValue)
            BindGridFilter(floor, line)
            pnlJigList.Update()

            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "refreshChartsAfterAdd", "window.refreshCharts && window.refreshCharts();", True)

        Catch ex As Exception
            ClientScript.RegisterStartupScript(Me.GetType(), "showToast", "showToast('error', 'Error add new Jig!');", True)
            ' [FIX] server-side reopen modal saat error (tanpa JS)
            hfModalAddJig.Value = "1"
            modalAddJig.Attributes("class") = "modal open"
            If pnlJigList IsNot Nothing Then pnlJigList.Update()
        End Try
    End Sub

    ' -------- UTILS --------
    Private Sub ShowToast(t As String, msg As String)
        Dim js As String = $"showToast('{t}','{msg.Replace("'", "\'")}');"
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), Guid.NewGuid().ToString(), js, True)
    End Sub
    Private Sub ClearDropDown(ddl As DropDownList, placeholderText As String)
        ddl.Items.Clear()
        ddl.Items.Add(New ListItem(placeholderText, ""))
    End Sub

    ' [FIX] Ubah: kelola modal Add Jig via server-side (tanpa panggil JS hilang)
    Private Sub ReopenModal()
        hfModalAddJig.Value = "1"
        modalAddJig.Attributes("class") = "modal open"
        If pnlJigList IsNot Nothing Then pnlJigList.Update()
    End Sub

    Private Sub ResetModalForm()
        ddlAddFloor.SelectedIndex = 0
        ddlAddLine.SelectedIndex = 0
        ddlAddLine.Enabled = False
        ddlAddStationCode.SelectedIndex = 0
        ddlAddStationCode.Enabled = False
        ddlAddJigCode.SelectedIndex = 0
        txtAddJigName.Text = ""
        txtAddJigNumber.Text = ""
        ddlAddJigStatus.SelectedIndex = 0
    End Sub

#End Region

#Region "FILTER JIG LIST"
    Private Sub BindFilterFloors()
        Dim prev As String = ddlFilterFloor.SelectedValue
        Dim dt As New DataTable()
        Using con As New SqlConnection(connStr)
            Using cmd As New SqlCommand("
            SELECT DISTINCT [jig_floor]
            FROM [dbo].[tbl_JigList]
            WHERE [jig_floor] IS NOT NULL AND LTRIM(RTRIM([jig_floor])) <> ''
            ORDER BY [jig_floor];", con)
                Using da As New SqlDataAdapter(cmd)
                    da.Fill(dt)
                End Using
            End Using
        End Using

        ddlFilterFloor.Items.Clear()
        ddlFilterFloor.Items.Add(New ListItem("-- Select Floor --", ""))
        ddlFilterFloor.DataSource = dt
        ddlFilterFloor.DataTextField = "jig_floor"
        ddlFilterFloor.DataValueField = "jig_floor"
        ddlFilterFloor.DataBind()

        ReSelectIfExists(ddlFilterFloor, prev)
    End Sub

    Private Sub BindFilterLines(floor As String)
        Dim dt As New DataTable()
        Using con As New SqlConnection(connStr)
            Using cmd As New SqlCommand("
                SELECT DISTINCT [jig_line]
                FROM [dbo].[tbl_JigList]
                WHERE [jig_line] IS NOT NULL AND LTRIM(RTRIM([jig_line])) <> ''
                  AND (@floor IS NULL OR [jig_floor] = @floor)
                ORDER BY [jig_line];", con)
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
        ddlFilterLine.DataTextField = "jig_line"
        ddlFilterLine.DataValueField = "jig_line"
        ddlFilterLine.DataBind()

        ReSelectIfExists(ddlFilterLine, prev)
    End Sub

    Protected Sub ddlFilterFloor_SelectedIndexChanged(sender As Object, e As EventArgs)
        Dim floor = ddlFilterFloor.SelectedValue
        BindFilterLines(floor)

        BindGridFilter(If(String.IsNullOrEmpty(floor), Nothing, floor),
                       If(String.IsNullOrEmpty(ddlFilterLine.SelectedValue), Nothing, ddlFilterLine.SelectedValue))
        txtSearchJigNumber.Text = ""
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "refreshCharts1", "window.refreshCharts && window.refreshCharts();", True)
    End Sub

    Protected Sub ddlFilterLine_SelectedIndexChanged(sender As Object, e As EventArgs)
        Dim floor = ddlFilterFloor.SelectedValue
        Dim line = ddlFilterLine.SelectedValue

        BindGridFilter(If(String.IsNullOrEmpty(floor), Nothing, floor),
                       If(String.IsNullOrEmpty(line), Nothing, line))
        txtSearchJigNumber.Text = ""
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "refreshCharts2", "window.refreshCharts && window.refreshCharts();", True)
    End Sub

    ' --- SHOW TABLE ---
    Private Sub BindGridFilter(floor As String, line As String)
        Dim dt As New DataTable()
        Using con As New SqlConnection(connStr)
            Using cmd As New SqlCommand("
                SELECT 
                    j.jig_number,
                    j.jig_name,
                    j.jig_station,
                    j.jig_code,
                    j.jig_status,
                    j.last_repair,
                    j.last_mtc,
                    j.jig_floor AS Floor,
                    j.jig_line AS Line_Name,
                    j.jig_station AS Station
                FROM tbl_JigList j
                WHERE 1=1
                    AND (@floor IS NULL OR [jig_floor] = @floor)
                    AND (@line  IS NULL OR [jig_line]  = @line )
                ORDER BY j.jig_number", con)

                cmd.Parameters.Add("@floor", SqlDbType.NVarChar).Value =
                    If(floor Is Nothing, CType(DBNull.Value, Object), floor)
                cmd.Parameters.Add("@line", SqlDbType.NVarChar).Value =
                    If(line Is Nothing, CType(DBNull.Value, Object), line)

                Using da As New SqlDataAdapter(cmd)
                    da.Fill(dt)
                End Using
            End Using
        End Using

        gvJigList.DataSource = dt
        gvJigList.DataBind()
    End Sub

    '--UTILS--
    Private Sub ReSelectIfExists(ddl As DropDownList, previousValue As String)
        If Not String.IsNullOrEmpty(previousValue) Then
            Dim item = ddl.Items.FindByValue(previousValue)
            If item IsNot Nothing Then ddl.SelectedValue = previousValue
        End If
    End Sub

    Private Function GetActiveFilters() As (floor As String, line As String)
        Dim f = If(String.IsNullOrEmpty(ddlFilterFloor.SelectedValue), Nothing, ddlFilterFloor.SelectedValue)
        Dim l = If(String.IsNullOrEmpty(ddlFilterLine.SelectedValue), Nothing, ddlFilterLine.SelectedValue)
        Return (f, l)
    End Function

    Private Sub RebindFiltersPreservingSelection()
        Dim selFloor = ddlFilterFloor.SelectedValue
        Dim selLine = ddlFilterLine.SelectedValue

        BindFilterFloors()
        ReSelectIfExists(ddlFilterFloor, selFloor)

        Dim f = ddlFilterFloor.SelectedValue
        BindFilterLines(If(String.IsNullOrEmpty(f), Nothing, f))
        ReSelectIfExists(ddlFilterLine, selLine)

        Dim l = ddlFilterLine.SelectedValue

        'ReSelectIfExists(ddlFilterBrand, selBrand)
    End Sub

    Private Sub RebindGridRespectingActiveFilter(Optional keepEditIndex As Boolean = False, Optional editIndex As Integer = -1)
        Dim f = GetActiveFilters()
        BindGridFilter(f.floor, f.line)

        If keepEditIndex AndAlso editIndex >= 0 Then
            gvJigList.EditIndex = editIndex
            BindGridFilter(f.floor, f.line)
        End If

        'If upMain IsNot Nothing Then upMain.Update()
    End Sub

#End Region

#Region "SEARCH JIG LIST"
    Protected Sub btnSearchJigNumber_Click(sender As Object, e As EventArgs)
        Dim selFloor As String = ddlFilterFloor.SelectedValue
        Dim selLine As String = ddlFilterLine.SelectedValue

        Dim jignumber As String = If(txtSearchJigNumber IsNot Nothing, txtSearchJigNumber.Text.Trim(), "")
        If String.IsNullOrWhiteSpace(jignumber) Then
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastAddOk", "window.showToast('error','Please input the Jig Number!');", True)
            Exit Sub
        End If

        Try
            Dim dt As New DataTable()
            Using con As New SqlConnection(connStr)
                Using cmd As New SqlCommand("
                    SELECT [jig_number], [jig_name], [jig_floor] AS Floor, [jig_line] AS Line_Name, [jig_station] AS Station, [jig_code], [jig_status]
                    FROM [dbo].[tbl_JigList]
                    WHERE LTRIM(RTRIM([jig_number])) = @jn;", con)
                    cmd.Parameters.Add("@jn", SqlDbType.NVarChar).Value = jignumber
                    Using da As New SqlDataAdapter(cmd)
                        da.Fill(dt)
                    End Using
                End Using
            End Using

            If dt.Rows.Count = 0 Then
                ClientScript.RegisterStartupScript(Me.GetType(), "showToast", "showToast('error', 'Jig Number not found!');", True)
                ReapplyFilterSelections(selFloor, selLine)
                'If upMain IsNot Nothing Then upMain.Update()
                Exit Sub
            End If

            gvJigList.EditIndex = -1
            gvJigList.DataSource = dt
            gvJigList.DataBind()

            ReapplyFilterSelections(selFloor, selLine)
            'If upMain IsNot Nothing Then upMain.Update()

            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "refreshChartsAfterSearch", "window.refreshCharts && window.refreshCharts();", True)
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastAddOk", "window.showToast('success','1 record found for the input Jig Number');", True)
        Catch ex As Exception
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastAddOk", "window.showToast('error','Jig Number not found!');", True)
            'ClientScript.RegisterStartupScript(Me.GetType(), "toastSearchErr", "showToast('error','Error search: " & ex.Message.Replace("'", "\'") & "');", True)
            ReapplyFilterSelections(selFloor, selLine)
        End Try
    End Sub

    Protected Sub btnClearSearchJigNumber_Click(sender As Object, e As EventArgs)
        If txtSearchJigNumber IsNot Nothing Then txtSearchJigNumber.Text = ""
        'RebindFiltersPreservingSelection()
        RebindGridRespectingActiveFilter()
        'If upMain IsNot Nothing Then upMain.Update()
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "refreshChartsClearSearch", "window.refreshCharts && window.refreshCharts();", True)
    End Sub

    Private Sub ReapplyFilterSelections(selFloor As String, selLine As String)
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
    End Sub
#End Region

#Region "SHOW TABLE"
    Protected Sub gvJigList_RowDeleting(sender As Object, e As GridViewDeleteEventArgs)
        Dim jigNumber As String = gvJigList.DataKeys(e.RowIndex).Value.ToString()

        Try
            Using con As New SqlConnection(connStr)
                con.Open()

                Dim sql As String = "DELETE FROM dbo.tbl_JigList WHERE LTRIM(RTRIM(jig_number))=@jn"
                Using cmd As New SqlCommand(sql, con)
                    cmd.Parameters.Add("@jn", SqlDbType.NVarChar).Value = jigNumber
                    cmd.ExecuteNonQuery()
                End Using
            End Using

            ' Refresh grid sesuai filter aktif
            Dim f = If(String.IsNullOrEmpty(ddlFilterFloor.SelectedValue), Nothing, ddlFilterFloor.SelectedValue)
            Dim l = If(String.IsNullOrEmpty(ddlFilterLine.SelectedValue), Nothing, ddlFilterLine.SelectedValue)
            BindGridFilter(f, l)

            ScriptManager.RegisterStartupScript(Me, Me.GetType(),
            "toastDelSuccess",
            "window.showToast('success','Jig deleted successfully');",
            True)

        Catch ex As Exception
            ScriptManager.RegisterStartupScript(Me, Me.GetType(),
            "toastDelFail",
            $"window.showToast('error','Failed to delete jig: {ex.Message.Replace("'", "")}');",
            True)
        End Try
    End Sub

#End Region

#Region "DETAIL JIG LIST"

    Protected Sub gvJigList_RowCommand(sender As Object, e As GridViewCommandEventArgs) Handles gvJigList.RowCommand
        If String.Equals(e.CommandName, "Detail", StringComparison.OrdinalIgnoreCase) Then
            Dim row As GridViewRow = TryCast(TryCast(e.CommandSource, Control).NamingContainer, GridViewRow)
            If row Is Nothing Then Exit Sub

            Dim key As String = Convert.ToString(gvJigList.DataKeys(row.RowIndex).Value) ' jig_number
            LoadJigListDetail(key)
            SetJigListDetailEditMode(False)

            hfJigListDetailOpen.Value = "1"
            detailJigList.Attributes("class") = "modal open"

            If pnlJigList IsNot Nothing Then pnlJigList.Update()
        End If
    End Sub

    Private Sub LoadJigListDetail(jigNumber As String)
        If String.IsNullOrWhiteSpace(jigNumber) Then
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastBadKeyJ", "window.showToast('error','Invalid Jig Number');", True)
            Exit Sub
        End If

        Try
            Using con As New SqlConnection(connStr)
                Using cmd As New SqlCommand("
                SELECT TOP 1
                    jig_number, jig_name, jig_floor, jig_line, jig_station, jig_code, jig_status
                FROM dbo.tbl_JigList
                WHERE LTRIM(RTRIM(jig_number))=@jn;", con)
                    cmd.Parameters.Add("@jn", SqlDbType.NVarChar).Value = jigNumber
                    con.Open()
                    Using rd = cmd.ExecuteReader()
                        If rd.Read() Then
                            ' Bind Jig Number & Name
                            txtJigDetNumber.Text = Convert.ToString(rd("jig_number"))
                            txtJigDetName.Text = Convert.ToString(rd("jig_name"))

                            ' Floor/Line/Station
                            BindFloorsTo(ddlJigDetFloor)
                            SelectIfExists(ddlJigDetFloor, Convert.ToString(rd("jig_floor")))
                            BindLinesTo(ddlJigDetLine, Convert.ToString(rd("jig_floor")))
                            SelectIfExists(ddlJigDetLine, Convert.ToString(rd("jig_line")))
                            BindStationsTo(ddlJigDetStation, Convert.ToString(rd("jig_floor")), Convert.ToString(rd("jig_line")))
                            SelectIfExists(ddlJigDetStation, Convert.ToString(rd("jig_station")))

                            ' Jig Code list
                            BindJigCodesTo(ddlJigDetCode)
                            SelectIfExists(ddlJigDetCode, Convert.ToString(rd("jig_code")))

                            ' Status
                            SelectIfExists(ddlJigDetStatus, Convert.ToString(rd("jig_status")))
                        Else
                            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastNotFoundJ", "window.showToast('error','Jig not found');", True)
                        End If
                    End Using
                End Using
            End Using
        Catch ex As Exception
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastLoadErrJ", "window.showToast('error','Error load detail: " & ex.Message.Replace("'", "\'") & "');", True)
        End Try
    End Sub

    Private Sub SetJigListDetailEditMode(enabled As Boolean)
        ' Simulasi seperti Material Detail
        txtJigDetName.ReadOnly = Not enabled
        ddlJigDetFloor.Enabled = enabled
        ddlJigDetLine.Enabled = enabled
        ddlJigDetStation.Enabled = enabled
        ddlJigDetCode.Enabled = enabled
        ddlJigDetStatus.Enabled = enabled

        btnJigDetEdit.Visible = Not enabled
        btnJigDetUpdate.Visible = enabled
    End Sub

    Protected Sub btnJigDetEdit_Click(sender As Object, e As EventArgs)
        SetJigListDetailEditMode(True)
        hfJigListDetailOpen.Value = "1" : detailJigList.Attributes("class") = "modal open"
        If pnlJigList IsNot Nothing Then pnlJigList.Update()
    End Sub

    Protected Sub btnJigDetUpdate_Click(sender As Object, e As EventArgs)
        Dim jn As String = txtJigDetNumber.Text.Trim()
        If String.IsNullOrWhiteSpace(jn) Then
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastUpdNoKeyJ", "window.showToast('error','Missing Jig Number');", True)
            Exit Sub
        End If

        Try
            Using con As New SqlConnection(connStr)
                Using cmd As New SqlCommand("
                UPDATE dbo.tbl_JigList
                SET jig_name=@nm, jig_floor=@fl, jig_line=@ln, jig_station=@st, jig_code=@jc, jig_status=@js
                WHERE LTRIM(RTRIM(jig_number))=@jn;", con)
                    cmd.Parameters.Add("@nm", SqlDbType.NVarChar).Value = If(String.IsNullOrWhiteSpace(txtJigDetName.Text), CType(DBNull.Value, Object), txtJigDetName.Text.Trim())
                    cmd.Parameters.Add("@fl", SqlDbType.NVarChar).Value = If(String.IsNullOrWhiteSpace(ddlJigDetFloor.SelectedValue), CType(DBNull.Value, Object), ddlJigDetFloor.SelectedValue.Trim())
                    cmd.Parameters.Add("@ln", SqlDbType.NVarChar).Value = If(String.IsNullOrWhiteSpace(ddlJigDetLine.SelectedValue), CType(DBNull.Value, Object), ddlJigDetLine.SelectedValue.Trim())
                    cmd.Parameters.Add("@st", SqlDbType.NVarChar).Value = If(String.IsNullOrWhiteSpace(ddlJigDetStation.SelectedValue), CType(DBNull.Value, Object), ddlJigDetStation.SelectedValue.Trim())
                    cmd.Parameters.Add("@jc", SqlDbType.NVarChar).Value = If(String.IsNullOrWhiteSpace(ddlJigDetCode.SelectedValue), CType(DBNull.Value, Object), ddlJigDetCode.SelectedValue.Trim())
                    cmd.Parameters.Add("@js", SqlDbType.NVarChar).Value = If(String.IsNullOrWhiteSpace(ddlJigDetStatus.SelectedValue), CType(DBNull.Value, Object), ddlJigDetStatus.SelectedValue.Trim())
                    cmd.Parameters.Add("@jn", SqlDbType.NVarChar).Value = jn

                    con.Open()
                    cmd.ExecuteNonQuery()
                End Using
            End Using

            ' Auto refresh grid sesuai filter aktif
            Dim f = If(String.IsNullOrEmpty(ddlFilterFloor.SelectedValue), Nothing, ddlFilterFloor.SelectedValue)
            Dim l = If(String.IsNullOrEmpty(ddlFilterLine.SelectedValue), Nothing, ddlFilterLine.SelectedValue)
            BindGridFilter(f, l)

            SetJigListDetailEditMode(False)
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastUpdJOk", "window.showToast('success','Jig updated');", True)

            ' Keep modal open & no flicker
            hfJigListDetailOpen.Value = "1" : detailJigList.Attributes("class") = "modal open"
            If pnlJigList IsNot Nothing Then pnlJigList.Update()

        Catch ex As Exception
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastUpdJErr", "window.showToast('error','Update error: " & ex.Message.Replace("'", "\'") & "');", True)
            hfJigListDetailOpen.Value = "1" : detailJigList.Attributes("class") = "modal open"
        End Try
    End Sub

    Protected Sub btnJigDetClose_Click(sender As Object, e As EventArgs)
        hfJigListDetailOpen.Value = "0"
        detailJigList.Attributes("class") = "modal"
        SetJigListDetailEditMode(False)
        If pnlJigList IsNot Nothing Then pnlJigList.Update()
    End Sub

    ' ---------- Helpers (reusable untuk dropdown detail) ----------
    Private Sub BindFloorsTo(ddl As DropDownList)
        ddl.Items.Clear()
        ddl.Items.Add(New ListItem("-- Select Floor --", ""))
        Using con As New SqlConnection(connStr)
            Using cmd As New SqlCommand("
            SELECT DISTINCT LTRIM(RTRIM(Floor)) AS Floor
            FROM dbo.tbl_Line
            WHERE NULLIF(LTRIM(RTRIM(Floor)),'') IS NOT NULL
            ORDER BY Floor;", con)
                con.Open()
                Using rd = cmd.ExecuteReader()
                    While rd.Read()
                        ddl.Items.Add(New ListItem(rd("Floor").ToString(), rd("Floor").ToString()))
                    End While
                End Using
            End Using
        End Using
    End Sub

    Private Sub BindLinesTo(ddl As DropDownList, floor As String)
        ddl.Items.Clear()
        ddl.Items.Add(New ListItem("-- Select Line --", ""))
        If String.IsNullOrWhiteSpace(floor) Then Exit Sub

        Using con As New SqlConnection(connStr)
            Using cmd As New SqlCommand("
            SELECT DISTINCT LTRIM(RTRIM(Line)) AS Line
            FROM dbo.tbl_Line
            WHERE LTRIM(RTRIM(Floor))=@Floor
              AND NULLIF(LTRIM(RTRIM(Line)),'') IS NOT NULL
            ORDER BY Line;", con)
                cmd.Parameters.Add("@Floor", SqlDbType.NVarChar, 50).Value = floor
                con.Open()
                Using rd = cmd.ExecuteReader()
                    While rd.Read()
                        ddl.Items.Add(New ListItem(rd("Line").ToString(), rd("Line").ToString()))
                    End While
                End Using
            End Using
        End Using
    End Sub

    Private Sub BindStationsTo(ddl As DropDownList, floor As String, line As String)
        ddl.Items.Clear()
        ddl.Items.Add(New ListItem("-- Select Station Code --", ""))
        If String.IsNullOrWhiteSpace(floor) OrElse String.IsNullOrWhiteSpace(line) Then Exit Sub

        Using con As New SqlConnection(connStr)
            Using cmd As New SqlCommand("
            SELECT DISTINCT LTRIM(RTRIM(Station_Code)) AS Station_Code
            FROM dbo.tbl_Line
            WHERE LTRIM(RTRIM(Floor))=@Floor
              AND LTRIM(RTRIM(Line))=@Line
              AND NULLIF(LTRIM(RTRIM(Station_Code)),'') IS NOT NULL
            ORDER BY Station_Code;", con)
                cmd.Parameters.Add("@Floor", SqlDbType.NVarChar, 50).Value = floor
                cmd.Parameters.Add("@Line", SqlDbType.NVarChar, 200).Value = line
                con.Open()
                Using rd = cmd.ExecuteReader()
                    While rd.Read()
                        Dim st = rd("Station_Code").ToString()
                        ddl.Items.Add(New ListItem(st, st))
                    End While
                End Using
            End Using
        End Using
    End Sub

    Private Sub BindJigCodesTo(ddl As DropDownList)
        ddl.Items.Clear()
        ddl.Items.Add(New ListItem("-- Select Jig Code --", ""))
        Using con As New SqlConnection(connStr)
            Using cmd As New SqlCommand("
            SELECT DISTINCT LTRIM(RTRIM(jig_code)) AS jig_code
            FROM dbo.tbl_JigComposition
            WHERE jig_code IS NOT NULL AND LTRIM(RTRIM(jig_code)) <> ''
            ORDER BY jig_code;", con)
                con.Open()
                Using rd = cmd.ExecuteReader()
                    While rd.Read()
                        ddl.Items.Add(New ListItem(rd("jig_code").ToString(), rd("jig_code").ToString()))
                    End While
                End Using
            End Using
        End Using
    End Sub

#End Region



    'JIG BOM
#Region "ADD MATERIAL BOM"
    Private Sub LoadMaterialList1()
        Try
            Using con As New SqlConnection(connStr)
                Dim query As String = "
                 SELECT DISTINCT Part_Code
                 FROM dbo.tbl_jigMaterial
                 WHERE Part_Code IS NOT NULL AND LTRIM(RTRIM(Part_Code)) <> ''
                 ORDER BY Part_Code"

                Using cmd As New SqlCommand(query, con)
                    con.Open()
                    Using dr As SqlDataReader = cmd.ExecuteReader()
                        ddlAddJigMaterialBOM1.DataSource = dr
                        ddlAddJigMaterialBOM1.DataTextField = "Part_Code"
                        ddlAddJigMaterialBOM1.DataValueField = "Part_Code"
                        ddlAddJigMaterialBOM1.DataBind()
                    End Using
                End Using
            End Using

            ddlAddJigMaterialBOM1.Items.Insert(0, New ListItem("", ""))
        Catch ex As Exception
            ddlAddJigMaterialBOM1.Items.Clear()
            ddlAddJigMaterialBOM1.Items.Add(New ListItem("Error loading data", ""))
        End Try
    End Sub
    Private Sub LoadMaterialList2()
        Try
            Using con As New SqlConnection(connStr)
                Dim query As String = "
                 SELECT DISTINCT Part_Code
                 FROM dbo.tbl_jigMaterial
                 WHERE Part_Code IS NOT NULL AND LTRIM(RTRIM(Part_Code)) <> ''
                 ORDER BY Part_Code"

                Using cmd As New SqlCommand(query, con)
                    con.Open()
                    Using dr As SqlDataReader = cmd.ExecuteReader()
                        ddlAddJigMaterialBOM2.DataSource = dr
                        ddlAddJigMaterialBOM2.DataTextField = "Part_Code"
                        ddlAddJigMaterialBOM2.DataValueField = "Part_Code"
                        ddlAddJigMaterialBOM2.DataBind()
                    End Using
                End Using
            End Using

            ddlAddJigMaterialBOM2.Items.Insert(0, New ListItem("", ""))
        Catch ex As Exception
            ddlAddJigMaterialBOM2.Items.Clear()
            ddlAddJigMaterialBOM2.Items.Add(New ListItem("Error loading data", ""))
        End Try
    End Sub
    Private Sub LoadMaterialList3()
        Try
            Using con As New SqlConnection(connStr)
                Dim query As String = "
                 SELECT DISTINCT Part_Code
                 FROM dbo.tbl_jigMaterial
                 WHERE Part_Code IS NOT NULL AND LTRIM(RTRIM(Part_Code)) <> ''
                 ORDER BY Part_Code"

                Using cmd As New SqlCommand(query, con)
                    con.Open()
                    Using dr As SqlDataReader = cmd.ExecuteReader()
                        ddlAddJigMaterialBOM3.DataSource = dr
                        ddlAddJigMaterialBOM3.DataTextField = "Part_Code"
                        ddlAddJigMaterialBOM3.DataValueField = "Part_Code"
                        ddlAddJigMaterialBOM3.DataBind()
                    End Using
                End Using
            End Using

            ddlAddJigMaterialBOM3.Items.Insert(0, New ListItem("", ""))
        Catch ex As Exception
            ddlAddJigMaterialBOM3.Items.Clear()
            ddlAddJigMaterialBOM3.Items.Add(New ListItem("Error loading data", ""))
        End Try
    End Sub
    Private Sub LoadMaterialList4()
        Try
            Using con As New SqlConnection(connStr)
                Dim query As String = "
                 SELECT DISTINCT Part_Code
                 FROM dbo.tbl_jigMaterial
                 WHERE Part_Code IS NOT NULL AND LTRIM(RTRIM(Part_Code)) <> ''
                 ORDER BY Part_Code"

                Using cmd As New SqlCommand(query, con)
                    con.Open()
                    Using dr As SqlDataReader = cmd.ExecuteReader()
                        ddlAddJigMaterialBOM4.DataSource = dr
                        ddlAddJigMaterialBOM4.DataTextField = "Part_Code"
                        ddlAddJigMaterialBOM4.DataValueField = "Part_Code"
                        ddlAddJigMaterialBOM4.DataBind()
                    End Using
                End Using
            End Using

            ddlAddJigMaterialBOM4.Items.Insert(0, New ListItem("", ""))
        Catch ex As Exception
            ddlAddJigMaterialBOM4.Items.Clear()
            ddlAddJigMaterialBOM4.Items.Add(New ListItem("Error loading data", ""))
        End Try
    End Sub
    Private Sub LoadMaterialList5()
        Try
            Using con As New SqlConnection(connStr)
                Dim query As String = "
                 SELECT DISTINCT Part_Code
                 FROM dbo.tbl_jigMaterial
                 WHERE Part_Code IS NOT NULL AND LTRIM(RTRIM(Part_Code)) <> ''
                 ORDER BY Part_Code"

                Using cmd As New SqlCommand(query, con)
                    con.Open()
                    Using dr As SqlDataReader = cmd.ExecuteReader()
                        ddlAddJigMaterialBOM5.DataSource = dr
                        ddlAddJigMaterialBOM5.DataTextField = "Part_Code"
                        ddlAddJigMaterialBOM5.DataValueField = "Part_Code"
                        ddlAddJigMaterialBOM5.DataBind()
                    End Using
                End Using
            End Using

            ddlAddJigMaterialBOM5.Items.Insert(0, New ListItem("", ""))
        Catch ex As Exception
            ddlAddJigMaterialBOM5.Items.Clear()
            ddlAddJigMaterialBOM5.Items.Add(New ListItem("Error loading data", ""))
        End Try
    End Sub
    Private Sub LoadMaterialList6()
        Try
            Using con As New SqlConnection(connStr)
                Dim query As String = "
                 SELECT DISTINCT Part_Code
                 FROM dbo.tbl_jigMaterial
                 WHERE Part_Code IS NOT NULL AND LTRIM(RTRIM(Part_Code)) <> ''
                 ORDER BY Part_Code"

                Using cmd As New SqlCommand(query, con)
                    con.Open()
                    Using dr As SqlDataReader = cmd.ExecuteReader()
                        ddlAddJigMaterialBOM6.DataSource = dr
                        ddlAddJigMaterialBOM6.DataTextField = "Part_Code"
                        ddlAddJigMaterialBOM6.DataValueField = "Part_Code"
                        ddlAddJigMaterialBOM6.DataBind()
                    End Using
                End Using
            End Using

            ddlAddJigMaterialBOM6.Items.Insert(0, New ListItem("", ""))
        Catch ex As Exception
            ddlAddJigMaterialBOM6.Items.Clear()
            ddlAddJigMaterialBOM6.Items.Add(New ListItem("Error loading data", ""))
        End Try
    End Sub
    Private Sub LoadMaterialList7()
        Try
            Using con As New SqlConnection(connStr)
                Dim query As String = "
                 SELECT DISTINCT Part_Code
                 FROM dbo.tbl_jigMaterial
                 WHERE Part_Code IS NOT NULL AND LTRIM(RTRIM(Part_Code)) <> ''
                 ORDER BY Part_Code"

                Using cmd As New SqlCommand(query, con)
                    con.Open()
                    Using dr As SqlDataReader = cmd.ExecuteReader()
                        ddlAddJigMaterialBOM7.DataSource = dr
                        ddlAddJigMaterialBOM7.DataTextField = "Part_Code"
                        ddlAddJigMaterialBOM7.DataValueField = "Part_Code"
                        ddlAddJigMaterialBOM7.DataBind()
                    End Using
                End Using
            End Using

            ddlAddJigMaterialBOM7.Items.Insert(0, New ListItem("", ""))
        Catch ex As Exception
            ddlAddJigMaterialBOM7.Items.Clear()
            ddlAddJigMaterialBOM7.Items.Add(New ListItem("Error loading data", ""))
        End Try
    End Sub
    Private Sub LoadMaterialList8()
        Try
            Using con As New SqlConnection(connStr)
                Dim query As String = "
                 SELECT DISTINCT Part_Code
                 FROM dbo.tbl_jigMaterial
                 WHERE Part_Code IS NOT NULL AND LTRIM(RTRIM(Part_Code)) <> ''
                 ORDER BY Part_Code"

                Using cmd As New SqlCommand(query, con)
                    con.Open()
                    Using dr As SqlDataReader = cmd.ExecuteReader()
                        ddlAddJigMaterialBOM8.DataSource = dr
                        ddlAddJigMaterialBOM8.DataTextField = "Part_Code"
                        ddlAddJigMaterialBOM8.DataValueField = "Part_Code"
                        ddlAddJigMaterialBOM8.DataBind()
                    End Using
                End Using
            End Using

            ddlAddJigMaterialBOM8.Items.Insert(0, New ListItem("", ""))
        Catch ex As Exception
            ddlAddJigMaterialBOM8.Items.Clear()
            ddlAddJigMaterialBOM8.Items.Add(New ListItem("Error loading data", ""))
        End Try
    End Sub
    Private Sub LoadMaterialList9()
        Try
            Using con As New SqlConnection(connStr)
                Dim query As String = "
                 SELECT DISTINCT Part_Code
                 FROM dbo.tbl_jigMaterial
                 WHERE Part_Code IS NOT NULL AND LTRIM(RTRIM(Part_Code)) <> ''
                 ORDER BY Part_Code"

                Using cmd As New SqlCommand(query, con)
                    con.Open()
                    Using dr As SqlDataReader = cmd.ExecuteReader()
                        ddlAddJigMaterialBOM9.DataSource = dr
                        ddlAddJigMaterialBOM9.DataTextField = "Part_Code"
                        ddlAddJigMaterialBOM9.DataValueField = "Part_Code"
                        ddlAddJigMaterialBOM9.DataBind()
                    End Using
                End Using
            End Using

            ddlAddJigMaterialBOM9.Items.Insert(0, New ListItem("", ""))
        Catch ex As Exception
            ddlAddJigMaterialBOM9.Items.Clear()
            ddlAddJigMaterialBOM9.Items.Add(New ListItem("Error loading data", ""))
        End Try
    End Sub
    Private Sub LoadMaterialList10()
        Try
            Using con As New SqlConnection(connStr)
                Dim query As String = "
                 SELECT DISTINCT Part_Code
                 FROM dbo.tbl_jigMaterial
                 WHERE Part_Code IS NOT NULL AND LTRIM(RTRIM(Part_Code)) <> ''
                 ORDER BY Part_Code"

                Using cmd As New SqlCommand(query, con)
                    con.Open()
                    Using dr As SqlDataReader = cmd.ExecuteReader()
                        ddlAddJigMaterialBOM10.DataSource = dr
                        ddlAddJigMaterialBOM10.DataTextField = "Part_Code"
                        ddlAddJigMaterialBOM10.DataValueField = "Part_Code"
                        ddlAddJigMaterialBOM10.DataBind()
                    End Using
                End Using
            End Using

            ddlAddJigMaterialBOM10.Items.Insert(0, New ListItem("", ""))
        Catch ex As Exception
            ddlAddJigMaterialBOM10.Items.Clear()
            ddlAddJigMaterialBOM10.Items.Add(New ListItem("Error loading data", ""))
        End Try
    End Sub

    Protected Sub btnAddJigBOM_Click(sender As Object, e As EventArgs)

        ' === VALIDASI SERVER: MINIMAL 1 PART TERISI ===
        Dim parts As New List(Of String) From {
        ddlAddJigMaterialBOM1.SelectedValue.Trim(),
        ddlAddJigMaterialBOM2.SelectedValue.Trim(),
        ddlAddJigMaterialBOM3.SelectedValue.Trim(),
        ddlAddJigMaterialBOM4.SelectedValue.Trim(),
        ddlAddJigMaterialBOM5.SelectedValue.Trim(),
        ddlAddJigMaterialBOM6.SelectedValue.Trim(),
        ddlAddJigMaterialBOM7.SelectedValue.Trim(),
        ddlAddJigMaterialBOM8.SelectedValue.Trim(),
        ddlAddJigMaterialBOM9.SelectedValue.Trim(),
        ddlAddJigMaterialBOM10.SelectedValue.Trim()
    }

        Dim qtys As New List(Of String) From {
        txtAddJigMatQty1.Text.Trim(),
        txtAddJigMatQty2.Text.Trim(),
        txtAddJigMatQty3.Text.Trim(),
        txtAddJigMatQty4.Text.Trim(),
        txtAddJigMatQty5.Text.Trim(),
        txtAddJigMatQty6.Text.Trim(),
        txtAddJigMatQty7.Text.Trim(),
        txtAddJigMatQty8.Text.Trim(),
        txtAddJigMatQty9.Text.Trim(),
        txtAddJigMatQty10.Text.Trim()
    }

        ' Minimal 1 pasang (part + qty) terisi
        Dim minimalTerisi As Boolean = False
        For i = 0 To 9
            If parts(i) <> "" AndAlso qtys(i) <> "" Then
                minimalTerisi = True
                Exit For
            End If
        Next

        If Not minimalTerisi Then
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "errMin1",
            "window.showToast('error','At least 1 Part Code and Qty must be filled.'); reopenModalFromServer();", True)
            Exit Sub
        End If

        ' === VALIDASI: TIDAK BOLEH DOBEL DALAM INPUT ===
        Dim seen As New HashSet(Of String)(StringComparer.OrdinalIgnoreCase)
        Dim dupInInput As New List(Of String)
        For i = 0 To 9
            Dim p = parts(i)
            If p <> "" Then
                If Not seen.Add(p) Then
                    If Not dupInInput.Contains(p, StringComparer.OrdinalIgnoreCase) Then dupInInput.Add(p)
                End If
            End If
        Next

        If dupInInput.Count > 0 Then
            Dim msg = "Duplicate Part Code in input: " & String.Join(", ", dupInInput)
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "errDupInput",
            $"window.showToast('error','{msg.Replace("'", "")}'); reopenModalFromServer();", True)
            Exit Sub
        End If

        ' === AMBIL JIG CODE ===
        Dim jigCode As String = txtAddJigCodeBOM.Text.Trim()
        If jigCode = "" Then
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "errJigCode",
            "window.showToast('error','Jig Code cannot be empty.'); reopenModalFromServer();", True)
            Exit Sub
        End If

        Try
            Using con As New SqlConnection(connStr)
                con.Open()

                ' === OPSI DEFAULT: 1 jig_code = 1 baris BOM. Blok jika sudah ada. ===
                Using chk As New SqlCommand("SELECT COUNT(1) FROM dbo.tbl_JigComposition WHERE LTRIM(RTRIM(jig_code))=@j", con)
                    chk.Parameters.Add("@j", SqlDbType.NVarChar, 50).Value = jigCode
                    Dim exists As Integer = CInt(chk.ExecuteScalar())
                    If exists > 0 Then
                        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "dupJig",
                        "window.showToast('error','This Jig Code already has a BOM. Please edit the existing BOM.'); reopenModalFromServer();", True)
                        Exit Sub
                    End If
                End Using

                ' === INSERT ===
                Dim sql As String = "
                INSERT INTO dbo.tbl_JigComposition
                (jig_code, part_01, part_02, part_03, part_04, part_05, 
                 part_06, part_07, part_08, part_09, part_10,
                 qty_1, qty_2, qty_3, qty_4, qty_5,
                 qty_6, qty_7, qty_8, qty_9, qty_10)
                VALUES
                (@jig, @p1, @p2, @p3, @p4, @p5,
                 @p6, @p7, @p8, @p9, @p10,
                 @q1, @q2, @q3, @q4, @q5,
                 @q6, @q7, @q8, @q9, @q10);"

                Using cmd As New SqlCommand(sql, con)
                    cmd.Parameters.AddWithValue("@jig", jigCode)

                    For i = 0 To 9
                        cmd.Parameters.AddWithValue("@p" & (i + 1), If(parts(i) = "", DBNull.Value, parts(i)))
                        cmd.Parameters.AddWithValue("@q" & (i + 1), If(qtys(i) = "", DBNull.Value, qtys(i)))
                    Next

                    cmd.ExecuteNonQuery()
                End Using
            End Using

            ' SUCCESS
            BindGridBOM()
            ResetModalBOM()
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "okAddBOM",
            "window.showToast('success','Jig BOM added successfully'); window.closeModalFromServer(); resetSelect2();", True)

        Catch ex As Exception
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "errAddBOM",
            $"window.showToast('error','Error adding Jig BOM: {ex.Message.Replace("'", "")}'); reopenModalFromServer();", True)
        End Try
    End Sub

    Private Sub ResetModalBOM()
        txtAddJigCodeBOM.Text = ""

        Dim dropdowns = {
        ddlAddJigMaterialBOM1, ddlAddJigMaterialBOM2, ddlAddJigMaterialBOM3,
        ddlAddJigMaterialBOM4, ddlAddJigMaterialBOM5, ddlAddJigMaterialBOM6,
        ddlAddJigMaterialBOM7, ddlAddJigMaterialBOM8, ddlAddJigMaterialBOM9,
        ddlAddJigMaterialBOM10
    }

        Dim qtys = {
        txtAddJigMatQty1, txtAddJigMatQty2, txtAddJigMatQty3, txtAddJigMatQty4, txtAddJigMatQty5,
        txtAddJigMatQty6, txtAddJigMatQty7, txtAddJigMatQty8, txtAddJigMatQty9, txtAddJigMatQty10
    }

        For Each ddl As DropDownList In dropdowns
            ddl.SelectedIndex = 0
        Next

        For Each t As TextBox In qtys
            t.Text = ""
        Next
    End Sub

#End Region

#Region "SEARCH JIG BOM"
    Protected Sub btnSearchJigCode_Click(sender As Object, e As EventArgs)

        Dim jigcode As String = If(txtSearchJigCode IsNot Nothing, txtSearchJigCode.Text.Trim(), "")
        If String.IsNullOrWhiteSpace(jigcode) Then
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastAddOk", "window.showToast('error','Please input the Jig Code!');", True)
            Exit Sub
        End If

        Try
            Dim dt As New DataTable()
            Using con As New SqlConnection(connStr)
                Using cmd As New SqlCommand("
                    SELECT jig_code, part_01, part_02, part_03, part_04, part_05, part_06, part_07, part_08, part_09, part_10, qty_1, qty_2, qty_3, qty_4, qty_5, qty_6, qty_7, qty_8, qty_9, qty_10
                    FROM [dbo].[tbl_JigComposition]
                    WHERE LTRIM(RTRIM([jig_code])) = @jn;", con)
                    cmd.Parameters.Add("@jn", SqlDbType.NVarChar).Value = jigcode
                    Using da As New SqlDataAdapter(cmd)
                        da.Fill(dt)
                    End Using
                End Using
            End Using

            If dt.Rows.Count = 0 Then
                ClientScript.RegisterStartupScript(Me.GetType(), "showToast", "showToast('error', 'Jig Code not found!');", True)
                BindGridBOM()
                'If upMain Is Not Nothing Then upMain.Update()
                Exit Sub
            End If

            gvJigBOM.EditIndex = -1
            gvJigBOM.DataSource = dt
            gvJigBOM.DataBind()

            'ReapplyFilterSelections(selFloor, selLine)
            'If upMain Is Not Nothing Then upMain.Update()
            'BindGridBOM()

            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "refreshChartsAfterSearch", "window.refreshCharts && window.refreshCharts();", True)
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastAddOk", "window.showToast('success','1 record found for the input Jig Code');", True)
        Catch ex As Exception
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastAddOk", "window.showToast('error','Jig Code not found!');", True)
            'ClientScript.RegisterStartupScript(Me.GetType(), "toastSearchErr", "showToast('error','Error search: " & ex.Message.Replace("'", "\'") & "');", True)
            'ReapplyFilterSelections(selFloor, selLine)
        End Try
    End Sub

    Protected Sub btnClearSearchJigCode_Click(sender As Object, e As EventArgs)
        If txtSearchJigCode IsNot Nothing Then txtSearchJigCode.Text = ""
        BindGridBOM()
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "refreshChartsClearSearch", "window.refreshCharts && window.refreshCharts();", True)
    End Sub

#End Region

#Region "SHOW TABLE"
    Private Sub BindGridBOM()
        Dim dt As New DataTable()
        Using con As New SqlConnection(connStr)
            Using cmd As New SqlCommand("
                SELECT jig_code, part_01, part_02, part_03, part_04, part_05, 
                 part_06, part_07, part_08, part_09, part_10,
                 qty_1, qty_2, qty_3, qty_4, qty_5,
                 qty_6, qty_7, qty_8, qty_9, qty_10
                FROM tbl_JigComposition
                WHERE 1=1
                ORDER BY jig_code", con)

                Using da As New SqlDataAdapter(cmd)
                    da.Fill(dt)
                End Using
            End Using
        End Using

        gvJigBOM.DataSource = dt
        gvJigBOM.DataBind()
    End Sub

    Protected Sub gvJigBOM_RowDeleting(sender As Object, e As GridViewDeleteEventArgs)
        Dim jigCode As String = gvJigBOM.DataKeys(e.RowIndex).Value.ToString()

        Try
            Using con As New SqlConnection(connStr)
                con.Open()

                Dim sql As String = "DELETE FROM dbo.tbl_JigComposition WHERE LTRIM(RTRIM(jig_code))=@jc"
                Using cmd As New SqlCommand(sql, con)
                    cmd.Parameters.Add("@jc", SqlDbType.NVarChar).Value = jigCode
                    cmd.ExecuteNonQuery()
                End Using
            End Using

            ' Refresh grid sesuai filter aktif
            BindGridBOM()

            ScriptManager.RegisterStartupScript(Me, Me.GetType(),
            "toastDelSuccess",
            "window.showToast('success','Jig BOM deleted successfully');",
            True)

        Catch ex As Exception
            ScriptManager.RegisterStartupScript(Me, Me.GetType(),
            "toastDelFail",
            $"window.showToast('error','Failed to delete jig BOM: {ex.Message.Replace("'", "")}');",
            True)
        End Try
    End Sub

#End Region

#Region "DETAIL JIG BOM"

    Protected Sub gvJigBOM_RowCommand(sender As Object, e As GridViewCommandEventArgs) Handles gvJigBOM.RowCommand
        If String.Equals(e.CommandName, "Detail", StringComparison.OrdinalIgnoreCase) Then
            Dim row As GridViewRow = TryCast(TryCast(e.CommandSource, Control).NamingContainer, GridViewRow)
            If row Is Nothing Then Exit Sub

            Dim key As String = Convert.ToString(gvJigBOM.DataKeys(row.RowIndex).Value) ' jig_code
            LoadBOMDetail(key)
            SetBOMDetailEditMode(False)

            hfBOMDetailOpen.Value = "1"
            detailBOMModal.Attributes("class") = "modal open"

            If pnlJigBOM IsNot Nothing Then pnlJigBOM.Update()
        End If
    End Sub

    Private Sub LoadBOMDetail(jigCode As String)
        If String.IsNullOrWhiteSpace(jigCode) Then
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastBadKeyB", "window.showToast('error','Invalid Jig Code');", True)
            Exit Sub
        End If

        ' Ambil list Part_Code satu kali untuk bind ke semua dropdown
        Dim partsDt As DataTable = GetAllPartCodes()

        Dim ddls As DropDownList() = {
        ddlBOMDetPart1, ddlBOMDetPart2, ddlBOMDetPart3, ddlBOMDetPart4, ddlBOMDetPart5,
        ddlBOMDetPart6, ddlBOMDetPart7, ddlBOMDetPart8, ddlBOMDetPart9, ddlBOMDetPart10
    }

        For Each d In ddls
            BindPartCodesTo(d, partsDt)
        Next

        Try
            Using con As New SqlConnection(connStr)
                Using cmd As New SqlCommand("
                SELECT TOP 1
                    jig_code,
                    part_01, part_02, part_03, part_04, part_05,
                    part_06, part_07, part_08, part_09, part_10,
                    qty_1, qty_2, qty_3, qty_4, qty_5,
                    qty_6, qty_7, qty_8, qty_9, qty_10
                FROM dbo.tbl_JigComposition
                WHERE LTRIM(RTRIM(jig_code))=@jc;", con)
                    cmd.Parameters.Add("@jc", SqlDbType.NVarChar).Value = jigCode
                    con.Open()
                    Using rd = cmd.ExecuteReader()
                        If rd.Read() Then
                            txtBOMDetJigCode.Text = Convert.ToString(rd("jig_code"))

                            ' Set selections
                            SelectIfExists(ddlBOMDetPart1, Convert.ToString(rd("part_01"))) : txtBOMDetQty1.Text = SafeToStr(rd("qty_1"))
                            SelectIfExists(ddlBOMDetPart2, Convert.ToString(rd("part_02"))) : txtBOMDetQty2.Text = SafeToStr(rd("qty_2"))
                            SelectIfExists(ddlBOMDetPart3, Convert.ToString(rd("part_03"))) : txtBOMDetQty3.Text = SafeToStr(rd("qty_3"))
                            SelectIfExists(ddlBOMDetPart4, Convert.ToString(rd("part_04"))) : txtBOMDetQty4.Text = SafeToStr(rd("qty_4"))
                            SelectIfExists(ddlBOMDetPart5, Convert.ToString(rd("part_05"))) : txtBOMDetQty5.Text = SafeToStr(rd("qty_5"))
                            SelectIfExists(ddlBOMDetPart6, Convert.ToString(rd("part_06"))) : txtBOMDetQty6.Text = SafeToStr(rd("qty_6"))
                            SelectIfExists(ddlBOMDetPart7, Convert.ToString(rd("part_07"))) : txtBOMDetQty7.Text = SafeToStr(rd("qty_7"))
                            SelectIfExists(ddlBOMDetPart8, Convert.ToString(rd("part_08"))) : txtBOMDetQty8.Text = SafeToStr(rd("qty_8"))
                            SelectIfExists(ddlBOMDetPart9, Convert.ToString(rd("part_09"))) : txtBOMDetQty9.Text = SafeToStr(rd("qty_9"))
                            SelectIfExists(ddlBOMDetPart10, Convert.ToString(rd("part_10"))) : txtBOMDetQty10.Text = SafeToStr(rd("qty_10"))
                        Else
                            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastNotFoundB", "window.showToast('error','BOM not found');", True)
                        End If
                    End Using
                End Using
            End Using
        Catch ex As Exception
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastLoadErrB", "window.showToast('error','Error load BOM: " & ex.Message.Replace("'", "\'") & "');", True)
        End Try
    End Sub

    Private Function SafeToStr(obj As Object) As String
        If obj Is Nothing OrElse obj Is DBNull.Value Then Return ""
        Return Convert.ToString(obj)
    End Function

    Private Sub SelectIfExists(ddl As DropDownList, value As String)
        If ddl Is Nothing Then Exit Sub
        If String.IsNullOrEmpty(value) Then
            ddl.SelectedIndex = 0 ' placeholder
        Else
            Dim it = ddl.Items.FindByValue(value)
            If it IsNot Nothing Then ddl.SelectedValue = value Else ddl.SelectedIndex = 0
        End If
    End Sub

    Private Sub SetBOMDetailEditMode(enabled As Boolean)
        Dim ddls As DropDownList() = {
        ddlBOMDetPart1, ddlBOMDetPart2, ddlBOMDetPart3, ddlBOMDetPart4, ddlBOMDetPart5,
        ddlBOMDetPart6, ddlBOMDetPart7, ddlBOMDetPart8, ddlBOMDetPart9, ddlBOMDetPart10
    }
        Dim qtys As TextBox() = {
        txtBOMDetQty1, txtBOMDetQty2, txtBOMDetQty3, txtBOMDetQty4, txtBOMDetQty5,
        txtBOMDetQty6, txtBOMDetQty7, txtBOMDetQty8, txtBOMDetQty9, txtBOMDetQty10
    }

        For Each d In ddls : d.Enabled = enabled : Next
        For Each t In qtys : t.ReadOnly = Not enabled : Next

        btnBOMDetEdit.Visible = Not enabled
        btnBOMDetUpdate.Visible = enabled
    End Sub

    Protected Sub btnBOMDetEdit_Click(sender As Object, e As EventArgs)
        SetBOMDetailEditMode(True)
        hfBOMDetailOpen.Value = "1" : detailBOMModal.Attributes("class") = "modal open"
        If pnlJigBOM IsNot Nothing Then pnlJigBOM.Update()
    End Sub

    Protected Sub btnBOMDetUpdate_Click(sender As Object, e As EventArgs)
        Dim jc As String = txtBOMDetJigCode.Text.Trim()
        If String.IsNullOrWhiteSpace(jc) Then
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastUpdNoKeyB", "window.showToast('error','Missing Jig Code');", True)
            Exit Sub
        End If

        ' Ambil nilai part & qty
        Dim parts As String() = {
        ddlBOMDetPart1.SelectedValue, ddlBOMDetPart2.SelectedValue, ddlBOMDetPart3.SelectedValue, ddlBOMDetPart4.SelectedValue, ddlBOMDetPart5.SelectedValue,
        ddlBOMDetPart6.SelectedValue, ddlBOMDetPart7.SelectedValue, ddlBOMDetPart8.SelectedValue, ddlBOMDetPart9.SelectedValue, ddlBOMDetPart10.SelectedValue
    }
        Dim qtysStr As String() = {
        txtBOMDetQty1.Text, txtBOMDetQty2.Text, txtBOMDetQty3.Text, txtBOMDetQty4.Text, txtBOMDetQty5.Text,
        txtBOMDetQty6.Text, txtBOMDetQty7.Text, txtBOMDetQty8.Text, txtBOMDetQty9.Text, txtBOMDetQty10.Text
    }

        Try
            Using con As New SqlConnection(connStr)
                Using cmd As New SqlCommand("
                UPDATE dbo.tbl_JigComposition
                SET
                    part_01=@p1, part_02=@p2, part_03=@p3, part_04=@p4, part_05=@p5,
                    part_06=@p6, part_07=@p7, part_08=@p8, part_09=@p9, part_10=@p10,
                    qty_1=@q1, qty_2=@q2, qty_3=@q3, qty_4=@q4, qty_5=@q5,
                    qty_6=@q6, qty_7=@q7, qty_8=@q8, qty_9=@q9, qty_10=@q10
                WHERE LTRIM(RTRIM(jig_code))=@jc;", con)

                    cmd.Parameters.Add("@jc", SqlDbType.NVarChar).Value = jc

                    For i = 0 To 9
                        cmd.Parameters.Add("@p" & (i + 1), SqlDbType.NVarChar).Value = If(String.IsNullOrWhiteSpace(parts(i)), CType(DBNull.Value, Object), parts(i).Trim())

                        Dim qVal As Object = DBNull.Value
                        If Not String.IsNullOrWhiteSpace(qtysStr(i)) Then
                            Dim q As Integer
                            If Integer.TryParse(qtysStr(i), q) Then qVal = q
                        End If
                        cmd.Parameters.Add("@q" & (i + 1), SqlDbType.Int).Value = qVal
                    Next

                    con.Open()
                    cmd.ExecuteNonQuery()
                End Using
            End Using

            ' Auto refresh grid BOM
            BindGridBOM()

            SetBOMDetailEditMode(False)
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastUpdBOk", "window.showToast('success','BOM updated');", True)

            hfBOMDetailOpen.Value = "1" : detailBOMModal.Attributes("class") = "modal open"
            If pnlJigBOM IsNot Nothing Then pnlJigBOM.Update()

        Catch ex As Exception
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastUpdBErr", "window.showToast('error','Update error: " & ex.Message.Replace("'", "\'") & "');", True)
            hfBOMDetailOpen.Value = "1" : detailBOMModal.Attributes("class") = "modal open"
        End Try
    End Sub

    Protected Sub btnBOMDetClose_Click(sender As Object, e As EventArgs)
        hfBOMDetailOpen.Value = "0"
        detailBOMModal.Attributes("class") = "modal"
        SetBOMDetailEditMode(False)
        If pnlJigBOM IsNot Nothing Then pnlJigBOM.Update()
    End Sub

    ' Helpers
    Private Function GetAllPartCodes() As DataTable
        Dim dt As New DataTable()
        Using con As New SqlConnection(connStr)
            Using cmd As New SqlCommand("
            SELECT DISTINCT Part_Code
            FROM dbo.tbl_JigMaterial
            WHERE Part_Code IS NOT NULL AND LTRIM(RTRIM(Part_Code)) <> ''
            ORDER BY Part_Code;", con)
                Using da As New SqlDataAdapter(cmd)
                    da.Fill(dt)
                End Using
            End Using
        End Using
        Return dt
    End Function

    Private Sub BindPartCodesTo(ddl As DropDownList, dt As DataTable)

        If ddl Is Nothing Then Exit Sub

        ddl.Items.Clear()
        ddl.DataSource = dt
        ddl.DataTextField = "Part_Code"
        ddl.DataValueField = "Part_Code"
        ddl.DataBind()

        ' Penting: sisipkan placeholder SETELAH DataBind, jadi item paling atas
        ddl.Items.Insert(0, New ListItem("-- Select Material --", ""))

        ' Opsional: buat placeholder non-selectable saat diperlukan
        ' ddl.Items(0).Attributes.Add("disabled", "disabled") ' (jika ingin tak bisa dipilih)

    End Sub

#End Region



    'JIG MATERIAL
#Region "MODAL ADD MATERIAL"
    Protected Sub btnAddMaterial_Click(sender As Object, e As EventArgs)
        Page.Validate("AddJigMaterial")
        If Not Page.IsValid Then
            hfModalAddMaterial.Value = "1"
            modalAddMaterial.Attributes("class") = "modal open"
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "keepModal", "window.showToast('error','Please complete required fields');", True)
            Exit Sub
        End If

        'input
        Dim pPartCode = txtPartCodeMaterial.Text.Trim()
        Dim pName = txtNameMaterial.Text.Trim()
        Dim pBrand = txtBrand.Text.Trim()
        Dim pModel = txtModel.Text.Trim()
        Dim pSupplier = txtSupplier.Text.Trim()
        Dim pCustom = ddlAddCustom.Text.Trim()
        Dim pPrice = txtPrice.Text.Trim()
        Dim picPath = hfPicturePath.Value.Trim()
        Dim drawPath = hfDrawingPath.Value.Trim()

        If String.IsNullOrWhiteSpace(pName) Then
            hfModalAddMaterial.Value = "1" : modalAddMaterial.Attributes("class") = "modal open"
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastNameReq", "window.showToast('error','Name is required');", True)
            Exit Sub
        End If

        'check duplicate part_code &name
        Dim exists As Boolean = False
        Using con As New SqlConnection(connStr)
            Using cmdCheck As New SqlCommand("
                SELECT COUNT(*) FROM [dbo].[tbl_JigMaterial]
                WHERE LTRIM(RTRIM(ISNULL([Part_Code],''))) = @Part_Code
                  AND LTRIM(RTRIM(ISNULL([Name],''))) = @Name;", con)
                cmdCheck.Parameters.Add("@Part_Code", SqlDbType.NVarChar).Value = pPartCode
                cmdCheck.Parameters.Add("@Name", SqlDbType.NVarChar).Value = pName
                con.Open()
                exists = Convert.ToInt32(cmdCheck.ExecuteScalar()) > 0
            End Using
        End Using
        If exists Then
            hfModalAddMaterial.Value = "1" : modalAddMaterial.Attributes("class") = "modal open"
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastDup", "window.showToast('error','Material already exists (by Part Code & Name)');", True)
            Exit Sub
        End If

        Try
            Using con As New SqlConnection(connStr)
                Using cmd As New SqlCommand("
                    INSERT INTO [dbo].[tbl_JigMaterial] (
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

            modalAddMaterial.Attributes("class") = "modal"
            hfModalAddMaterial.Value = "0"
            ResetModalFormMaterial()
            BindJigCards()
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastOk", "window.showToast('success','Material saved successfully');", True)
        Catch ex As Exception
            hfModalAddMaterial.Value = "1" : modalAddMaterial.Attributes("class") = "modal open"
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastErr", "window.showToast('error','Error save: " & ex.Message.Replace("'", "\'") & "');", True)
        End Try
    End Sub

    Private Sub ResetModalFormMaterial()
        txtPartCodeMaterial.Text = ""
        txtNameMaterial.Text = ""
        txtBrand.Text = ""
        txtModel.Text = ""
        txtSupplier.Text = ""
        ddlAddCustom.Text = ""
        txtPrice.Text = ""
        hfPicturePath.Value = ""
        hfDrawingPath.Value = ""
    End Sub

    Private Sub ClearDropDownMaterial(ddl As DropDownList, placeholderText As String)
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

#Region "CARDS MATERIAL"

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

        ' Detect tombol Delete
        If e.CommandName = "Delete" Then

            ' CommandArgument format:  PartCode|Name
            Dim args() As String = e.CommandArgument.ToString().Split("|"c)
            Dim partCodee As String = args(0).Trim()
            Dim materialName As String = args(1).Trim()

            Dim query As String = "DELETE FROM tbl_JigMaterial WHERE Part_Code = @Part_Code"

            Using conn As New SqlConnection(connStr)
                Using cmd As New SqlCommand(query, conn)
                    cmd.Parameters.AddWithValue("@Part_Code", partCodee)
                    conn.Open()

                    Dim rows As Integer = cmd.ExecuteNonQuery()

                    If rows > 0 Then
                        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "succ",
                            "showToast('success', 'Material """ & materialName & """ deleted successfully');", True)
                    Else
                        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "err",
                            "showToast('error', 'Material not found');", True)
                    End If
                End Using
            End Using

            ' REFRESH GRID
            BindJigCards() ' <-- Pastikan function ini sudah ada untuk refresh repeater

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


    Protected Sub btnAddJig_Click(sender As Object, e As EventArgs)

    End Sub
    Protected Sub ddlEditLine_SelectedIndexChanged(sender As Object, e As EventArgs)

    End Sub
    Protected Sub ddlEditFloor_SelectedIndexChanged(sender As Object, e As EventArgs)

    End Sub
End Class

