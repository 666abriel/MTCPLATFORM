Imports System
Imports System.ComponentModel
Imports System.Configuration
Imports System.Data
Imports System.Data.SqlClient
Imports System.IO
Imports OfficeOpenXml
Imports OfficeOpenXml.FormulaParsing.Excel.Functions.RefAndLookup
Imports System.Globalization
Imports System.Text.RegularExpressions


Public Class oee
    Inherits System.Web.UI.Page
    Dim connStr As String = "Server=10.155.128.50; Database=DB_Drive1; User=automation; Password=Pass1234; TrustServerCertificate=True"

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Load
        If Session("Username") Is Nothing Then
            Response.Redirect("~/Pages/auth/login.aspx")
            Return
        End If

        If Not IsPostBack Then
            ' --- MTM ---
            BindMTM()
            LoadAddPlantOptions()
            ResetCascade(keepPlant:=True)
            LoadSearchPlantOptions()
            ResetSearchCascade(keepPlant:=True)

            ' --- PAGES ---
            SetStep("andon")

            ' --- ANDON TABLE ---
            BindYearAndon()

            ' --- SPT TABLE ---
            BindSPTYear()

            ' --- UT TABLE ---
            BindUTYear()

        Else
            ' --- MTM ---
            Dim keepOpen = Request.Form(hfModalOpenMTMData.UniqueID)
            If keepOpen = "1" Then
                ShowModalClient()
            End If
        End If
    End Sub


#Region "MTM"

    Private Function CreateConnection() As SqlConnection
        Return New SqlConnection(connStr)
    End Function

    Private Sub AddParam(Of T)(cmd As SqlCommand, name As String, type As SqlDbType, value As T, Optional size As Integer = 0, Optional precision As Byte = 0, Optional scale As Byte = 0)
        Dim p = cmd.Parameters.Add(name, type)
        If size > 0 Then p.Size = size
        If precision > 0 Then p.Precision = precision
        If scale > 0 Then p.Scale = scale
        p.Value = If(value Is Nothing, DBNull.Value, CType(value, Object))
    End Sub

    Private Sub BindMTM()
        Dim sql As New Text.StringBuilder("SELECT ID, Plant, Floor, [Line], Station, [Reference], UT_dmh, UT_second FROM dbo.tbl_MTM WHERE 1=1")
        Using cn = CreateConnection()
            Using cmd As New SqlCommand() With {.Connection = cn}
                Dim plant = If(ddlSearchPlant IsNot Nothing, ddlSearchPlant.SelectedValue.Trim(), "")
                Dim floorVal = If(ddlSearchFloor IsNot Nothing, ddlSearchFloor.SelectedValue.Trim(), "")
                Dim lineVal = If(ddlSearchLine IsNot Nothing, ddlSearchLine.SelectedValue.Trim(), "")
                Dim station = If(ddlSearchStation IsNot Nothing, ddlSearchStation.SelectedValue.Trim(), "")

                If plant <> "" Then sql.Append(" AND Plant = @Plant") : AddParam(cmd, "@Plant", SqlDbType.NVarChar, plant, 100)
                If floorVal <> "" Then sql.Append(" AND Floor = @Floor") : AddParam(cmd, "@Floor", SqlDbType.NVarChar, floorVal, 100)
                If lineVal <> "" Then sql.Append(" AND [Line] = @Line") : AddParam(cmd, "@Line", SqlDbType.NVarChar, lineVal, 100)
                If station <> "" Then sql.Append(" AND Station = @Station") : AddParam(cmd, "@Station", SqlDbType.NVarChar, station, 100)

                sql.Append(" ORDER BY ID DESC;")
                cmd.CommandText = sql.ToString()

                Using da As New SqlDataAdapter(cmd)
                    Dim dt As New DataTable()
                    da.Fill(dt)
                    gvMTMData.DataSource = dt
                    gvMTMData.DataBind()
                End Using
            End Using
        End Using
    End Sub

    ' TOAST & MODAL
    Private Sub ShowToast(kind As String, message As String)
        Dim kindVal As String = If(kind, String.Empty)
        Dim msgVal As String = If(message, String.Empty)

        Dim kindJs As String = HttpUtility.JavaScriptStringEncode(kindVal)
        Dim msgJs As String = HttpUtility.JavaScriptStringEncode(msgVal)

        Dim script As String = String.Format("showToast('{0}','{1}');", kindJs, msgJs)

        ScriptManager.RegisterStartupScript(Me, Me.GetType(), Guid.NewGuid().ToString(), script, True)
    End Sub

    Private Sub ShowModalClient()
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "showMTMModal", "window.showMTMModal && window.showMTMModal();", True)
        hfModalOpenMTMData.Value = "1"
    End Sub

    ' ADD NEW MTM =============
    Private Sub ClearAddForm()
        txtAddReference.Text = ""
        txtAddUTdmh.Text = ""
        txtAddUTsecond.Text = ""
        ddlAddStation.Items.Clear()
        ddlAddStation.Items.Insert(0, New ListItem("-- Select Station --", ""))
        ddlAddStation.Enabled = False
    End Sub

    Protected Sub btnAddMTM_Click(sender As Object, e As EventArgs)
        Try
            Dim plant = ddlAddPlant.SelectedValue.Trim()
            Dim floorVal = ddlAddFloor.SelectedValue.Trim()
            Dim lineVal = ddlAddLine.SelectedValue.Trim()
            Dim stationCode = ddlAddStation.SelectedValue.Trim()
            Dim reference = txtAddReference.Text.Trim()
            Dim utDmhRaw = txtAddUTdmh.Text.Trim()
            Dim utSecondRaw = txtAddUTsecond.Text.Trim()

            ' Validasi wajib
            If String.IsNullOrEmpty(plant) Then ShowToast("error", "Pilih Plant terlebih dahulu.") : ShowModalClient() : upMTMForm.Update() : Return
            If String.IsNullOrEmpty(floorVal) Then ShowToast("error", "Pilih Floor terlebih dahulu.") : ShowModalClient() : upMTMForm.Update() : Return
            If String.IsNullOrEmpty(lineVal) Then ShowToast("error", "Pilih Line terlebih dahulu.") : ShowModalClient() : upMTMForm.Update() : Return
            If String.IsNullOrEmpty(stationCode) Then ShowToast("error", "Pilih Station terlebih dahulu.") : ShowModalClient() : upMTMForm.Update() : Return

            Dim utDmhDec As Decimal
            Dim utSecDec As Decimal
            If Not Decimal.TryParse(utDmhRaw, Globalization.NumberStyles.Any, Globalization.CultureInfo.InvariantCulture, utDmhDec) Then
                ShowToast("error", "UT (dmh) harus angka.") : ShowModalClient() : upMTMForm.Update() : Return
            End If
            If Not Decimal.TryParse(utSecondRaw, Globalization.NumberStyles.Any, Globalization.CultureInfo.InvariantCulture, utSecDec) Then
                ShowToast("error", "UT (second) harus angka.") : ShowModalClient() : upMTMForm.Update() : Return
            End If

            Using cn = CreateConnection()
                cn.Open()

                Using cmdCheck As New SqlCommand("
                    IF EXISTS (
                        SELECT 1 FROM dbo.tbl_MTM
                        WHERE UPPER(LTRIM(RTRIM(Station))) = UPPER(@Station)
                          AND UPPER(LTRIM(RTRIM([Reference]))) = UPPER(@Reference)
                    ) SELECT 1 ELSE SELECT 0;", cn)
                    AddParam(cmdCheck, "@Station", SqlDbType.NVarChar, stationCode, 100)
                    AddParam(cmdCheck, "@Reference", SqlDbType.NVarChar, reference, 200)
                    Dim exists As Integer = Convert.ToInt32(cmdCheck.ExecuteScalar())
                    If exists = 1 Then
                        ShowToast("error", "Tidak bisa Add: kombinasi Station + Reference sudah terdaftar.")
                        ShowModalClient() : upMTMForm.Update()
                        Return
                    End If
                End Using

                ' Insert data
                Using cmd As New SqlCommand("
                    INSERT INTO dbo.tbl_MTM (Plant, Floor, [Line], Station, [Reference], UT_dmh, UT_second)
                    VALUES (@Plant, @Floor, @Line, @Station, @Reference, @UT_dmh, @UT_second);", cn)

                    AddParam(cmd, "@Plant", SqlDbType.NVarChar, plant, 100)
                    AddParam(cmd, "@Floor", SqlDbType.NVarChar, floorVal, 100)
                    AddParam(cmd, "@Line", SqlDbType.NVarChar, lineVal, 100)
                    AddParam(cmd, "@Station", SqlDbType.NVarChar, stationCode, 100)
                    AddParam(cmd, "@Reference", SqlDbType.NVarChar, reference, 200)
                    ' simpan sebagai Decimal → DB akan convert jika kolom NVARCHAR
                    Dim p1 = cmd.Parameters.Add("@UT_dmh", SqlDbType.Decimal) : p1.Precision = 18 : p1.Scale = 4 : p1.Value = utDmhDec
                    Dim p2 = cmd.Parameters.Add("@UT_second", SqlDbType.Decimal) : p2.Precision = 18 : p2.Scale = 4 : p2.Value = utSecDec

                    cmd.ExecuteNonQuery()
                End Using
            End Using

            BindMTM()
            ShowToast("success", "Data baru berhasil ditambahkan.")

            ClearAddForm()
            LoadAddStationOptions(ddlAddPlant.SelectedValue, ddlAddFloor.SelectedValue, ddlAddLine.SelectedValue)

        Catch ex As Exception
            ShowToast("error", "Gagal tambah data: " & ex.Message)
        Finally
            ShowModalClient()
            upMTMGrid.Update()
            upMTMForm.Update()
        End Try
    End Sub

    Protected Sub btnClearAdd_Click(sender As Object, e As EventArgs)
        Try
            txtAddReference.Text = ""
            txtAddUTdmh.Text = ""
            txtAddUTsecond.Text = ""
            ResetCascade(False)
            LoadAddPlantOptions()
        Catch ex As Exception
            ShowToast("error", "Gagal clear form: " & ex.Message)
        Finally
            ShowModalClient()
            upMTMForm.Update()
        End Try
    End Sub

    ' GRID EVENTS ==============
    Protected Sub gvMTMData_PageIndexChanging(sender As Object, e As GridViewPageEventArgs)
        gvMTMData.PageIndex = e.NewPageIndex
        BindMTM()
        ShowModalClient()
        upMTMGrid.Update()
    End Sub

    Protected Sub gvMTMData_RowEditing(sender As Object, e As GridViewEditEventArgs)
        gvMTMData.EditIndex = e.NewEditIndex
        BindMTM()
        ShowModalClient()
        upMTMGrid.Update()
    End Sub

    Protected Sub gvMTMData_RowCancelingEdit(sender As Object, e As GridViewCancelEditEventArgs)
        gvMTMData.EditIndex = -1
        BindMTM()
        ShowModalClient()
        upMTMGrid.Update()
    End Sub

    Protected Sub gvMTMData_RowUpdating(sender As Object, e As GridViewUpdateEventArgs)
        Try
            Dim row As GridViewRow = gvMTMData.Rows(e.RowIndex)
            Dim id As Integer = Convert.ToInt32(gvMTMData.DataKeys(e.RowIndex).Value)
            Dim plant = CType(row.FindControl("txtPlant"), TextBox).Text.Trim()
            Dim floorVal = CType(row.FindControl("txtFloor"), TextBox).Text.Trim()
            Dim lineVal = CType(row.FindControl("txtLine"), TextBox).Text.Trim()
            Dim station = CType(row.FindControl("txtStation"), TextBox).Text.Trim()
            Dim reference = CType(row.FindControl("txtReference"), TextBox).Text.Trim()
            Dim utDmhRaw = CType(row.FindControl("txtUTdmh"), TextBox).Text.Trim()
            Dim utSecondRaw = CType(row.FindControl("txtUTsecond"), TextBox).Text.Trim()

            Dim utDmhDec As Decimal, utSecDec As Decimal
            If Not Decimal.TryParse(utDmhRaw, Globalization.NumberStyles.Any, Globalization.CultureInfo.InvariantCulture, utDmhDec) Then
                ShowToast("error", "UT (dmh) harus angka.") : ShowModalClient() : upMTMGrid.Update() : Return
            End If
            If Not Decimal.TryParse(utSecondRaw, Globalization.NumberStyles.Any, Globalization.CultureInfo.InvariantCulture, utSecDec) Then
                ShowToast("error", "UT (second) harus angka.") : ShowModalClient() : upMTMGrid.Update() : Return
            End If

            Using cn = CreateConnection()
                cn.Open()
                Using cmd As New SqlCommand("
                    UPDATE dbo.tbl_MTM
                       SET Plant=@Plant, Floor=@Floor, [Line]=@Line, Station=@Station, [Reference]=@Reference,
                           UT_dmh=@UT_dmh, UT_second=@UT_second
                     WHERE ID=@ID;", cn)

                    AddParam(cmd, "@Plant", SqlDbType.NVarChar, plant, 100)
                    AddParam(cmd, "@Floor", SqlDbType.NVarChar, floorVal, 100)
                    AddParam(cmd, "@Line", SqlDbType.NVarChar, lineVal, 100)
                    AddParam(cmd, "@Station", SqlDbType.NVarChar, station, 100)
                    AddParam(cmd, "@Reference", SqlDbType.NVarChar, reference, 200)
                    Dim p1 = cmd.Parameters.Add("@UT_dmh", SqlDbType.Decimal) : p1.Precision = 18 : p1.Scale = 4 : p1.Value = utDmhDec
                    Dim p2 = cmd.Parameters.Add("@UT_second", SqlDbType.Decimal) : p2.Precision = 18 : p2.Scale = 4 : p2.Value = utSecDec
                    AddParam(cmd, "@ID", SqlDbType.Int, id)

                    cmd.ExecuteNonQuery()
                End Using
            End Using

            gvMTMData.EditIndex = -1
            BindMTM()
            ShowToast("success", "Data berhasil diupdate.")
        Catch ex As Exception
            ShowToast("error", "Gagal update: " & ex.Message)
        Finally
            ShowModalClient()
            upMTMGrid.Update()
        End Try
    End Sub

    Protected Sub gvMTMData_RowDeleting(sender As Object, e As GridViewDeleteEventArgs)
        Try
            Dim id As Integer = Convert.ToInt32(gvMTMData.DataKeys(e.RowIndex).Value)
            Using cn = CreateConnection()
                cn.Open()
                Using cmd As New SqlCommand("DELETE FROM dbo.tbl_MTM WHERE ID=@ID;", cn)
                    AddParam(cmd, "@ID", SqlDbType.Int, id)
                    cmd.ExecuteNonQuery()
                End Using
            End Using
            BindMTM()
            ShowToast("success", "Data berhasil dihapus.")
        Catch ex As Exception
            ShowToast("error", "Gagal hapus: " & ex.Message)
        Finally
            ShowModalClient()
            upMTMGrid.Update()
        End Try
    End Sub

    ' CASCADING DDL (ADD) ===========
    Private Sub LoadAddPlantOptions()
        Using cn = CreateConnection()
            Using cmd As New SqlCommand("
                SELECT DISTINCT LTRIM(RTRIM(Plant)) AS Plant
                FROM dbo.tbl_Line
                WHERE Plant IS NOT NULL AND LTRIM(RTRIM(Plant)) <> ''
                ORDER BY Plant;", cn)
                Using da As New SqlDataAdapter(cmd)
                    Dim dt As New DataTable()
                    da.Fill(dt)
                    ddlAddPlant.DataSource = dt
                    ddlAddPlant.DataTextField = "Plant"
                    ddlAddPlant.DataValueField = "Plant"
                    ddlAddPlant.DataBind()
                End Using
            End Using
        End Using
        ddlAddPlant.Items.Insert(0, New ListItem("-- Select Plant --", ""))
    End Sub

    Private Sub LoadAddFloorOptions(plant As String)
        ddlAddFloor.Items.Clear() : ddlAddFloor.Items.Insert(0, New ListItem("-- Select Floor --", ""))
        ddlAddLine.Items.Clear() : ddlAddLine.Items.Insert(0, New ListItem("-- Select Line --", ""))
        ddlAddStation.Items.Clear() : ddlAddStation.Items.Insert(0, New ListItem("-- Select Station --", ""))
        ddlAddLine.Enabled = False : ddlAddStation.Enabled = False

        If String.IsNullOrEmpty(plant) Then ddlAddFloor.Enabled = False : Exit Sub

        Using cn = CreateConnection()
            Using cmd As New SqlCommand("
                SELECT DISTINCT LTRIM(RTRIM(Floor)) AS Floor
                FROM dbo.tbl_Line
                WHERE LTRIM(RTRIM(Plant)) = @Plant
                  AND Floor IS NOT NULL AND LTRIM(RTRIM(Floor)) <> ''
                ORDER BY Floor;", cn)
                AddParam(cmd, "@Plant", SqlDbType.NVarChar, plant, 100)
                Using da As New SqlDataAdapter(cmd)
                    Dim dt As New DataTable()
                    da.Fill(dt)
                    ddlAddFloor.DataSource = dt
                    ddlAddFloor.DataTextField = "Floor"
                    ddlAddFloor.DataValueField = "Floor"
                    ddlAddFloor.DataBind()
                End Using
            End Using
        End Using

        ddlAddFloor.Enabled = True
        ddlAddFloor.Items.Insert(0, New ListItem("-- Select Floor --", ""))
    End Sub

    Private Sub LoadAddLineOptions(plant As String, floorVal As String)
        ddlAddLine.Items.Clear() : ddlAddLine.Items.Insert(0, New ListItem("-- Select Line --", ""))
        ddlAddStation.Items.Clear() : ddlAddStation.Items.Insert(0, New ListItem("-- Select Station --", ""))
        ddlAddStation.Enabled = False

        If String.IsNullOrEmpty(plant) OrElse String.IsNullOrEmpty(floorVal) Then ddlAddLine.Enabled = False : Exit Sub

        Using cn = CreateConnection()
            Using cmd As New SqlCommand("
                SELECT DISTINCT LTRIM(RTRIM([Line])) AS [Line]
                FROM dbo.tbl_Line
                WHERE LTRIM(RTRIM(Plant)) = @Plant
                  AND LTRIM(RTRIM(Floor)) = @Floor
                  AND [Line] IS NOT NULL AND LTRIM(RTRIM([Line])) <> ''
                ORDER BY [Line];", cn)
                AddParam(cmd, "@Plant", SqlDbType.NVarChar, plant, 100)
                AddParam(cmd, "@Floor", SqlDbType.NVarChar, floorVal, 100)
                Using da As New SqlDataAdapter(cmd)
                    Dim dt As New DataTable()
                    da.Fill(dt)
                    ddlAddLine.DataSource = dt
                    ddlAddLine.DataTextField = "Line"
                    ddlAddLine.DataValueField = "Line"
                    ddlAddLine.DataBind()
                End Using
            End Using
        End Using

        ddlAddLine.Enabled = True
        ddlAddLine.Items.Insert(0, New ListItem("-- Select Line --", ""))
    End Sub

    Private Sub LoadAddStationOptions(plant As String, floorVal As String, lineVal As String)
        ddlAddStation.Items.Clear()
        ddlAddStation.Items.Insert(0, New ListItem("-- Select Station --", ""))

        If String.IsNullOrEmpty(plant) OrElse String.IsNullOrEmpty(floorVal) OrElse String.IsNullOrEmpty(lineVal) Then
            ddlAddStation.Enabled = False : Exit Sub
        End If

        Using cn = CreateConnection()
            Using cmd As New SqlCommand("
                SELECT DISTINCT LTRIM(RTRIM(Station_Code)) AS Station_Code
                FROM dbo.tbl_Line
                WHERE LTRIM(RTRIM(Plant)) = @Plant
                  AND LTRIM(RTRIM(Floor)) = @Floor
                  AND LTRIM(RTRIM([Line])) = @Line
                  AND Station_Code IS NOT NULL AND LTRIM(RTRIM(Station_Code)) <> ''
                ORDER BY Station_Code;", cn)
                AddParam(cmd, "@Plant", SqlDbType.NVarChar, plant, 100)
                AddParam(cmd, "@Floor", SqlDbType.NVarChar, floorVal, 100)
                AddParam(cmd, "@Line", SqlDbType.NVarChar, lineVal, 100)
                Using da As New SqlDataAdapter(cmd)
                    Dim dt As New DataTable()
                    da.Fill(dt)
                    ddlAddStation.DataSource = dt
                    ddlAddStation.DataTextField = "Station_Code"
                    ddlAddStation.DataValueField = "Station_Code"
                    ddlAddStation.DataBind()
                End Using
            End Using
        End Using

        ddlAddStation.Enabled = True
        ddlAddStation.Items.Insert(0, New ListItem("-- Select Station --", ""))
    End Sub

    Private Sub ResetCascade(keepPlant As Boolean)
        ddlAddFloor.Items.Clear() : ddlAddFloor.Items.Insert(0, New ListItem("-- Select Floor --", "")) : ddlAddFloor.SelectedIndex = 0 : ddlAddFloor.Enabled = False
        ddlAddLine.Items.Clear() : ddlAddLine.Items.Insert(0, New ListItem("-- Select Line --", "")) : ddlAddLine.SelectedIndex = 0 : ddlAddLine.Enabled = False
        ddlAddStation.Items.Clear() : ddlAddStation.Items.Insert(0, New ListItem("-- Select Station --", "")) : ddlAddStation.SelectedIndex = 0 : ddlAddStation.Enabled = False
    End Sub

    Protected Sub ddlAddPlant_SelectedIndexChanged(sender As Object, e As EventArgs)
        Try
            LoadAddFloorOptions(ddlAddPlant.SelectedValue)
        Catch ex As Exception
            ShowToast("error", "Gagal load Floor: " & ex.Message)
        Finally
            ShowModalClient()
            upMTMForm.Update()
        End Try
    End Sub

    Protected Sub ddlAddFloor_SelectedIndexChanged(sender As Object, e As EventArgs)
        Try
            LoadAddLineOptions(ddlAddPlant.SelectedValue, ddlAddFloor.SelectedValue)
        Catch ex As Exception
            ShowToast("error", "Gagal load Line: " & ex.Message)
        Finally
            ShowModalClient()
            upMTMForm.Update()
        End Try
    End Sub

    Protected Sub ddlAddLine_SelectedIndexChanged(sender As Object, e As EventArgs)
        Try
            LoadAddStationOptions(ddlAddPlant.SelectedValue, ddlAddFloor.SelectedValue, ddlAddLine.SelectedValue)
        Catch ex As Exception
            ShowToast("error", "Gagal load Station: " & ex.Message)
        Finally
            ShowModalClient()
            upMTMForm.Update()
        End Try
    End Sub

    ' CASCADING DDL (SEARCH) ===========
    Private Sub LoadSearchPlantOptions()
        Using cn = CreateConnection()
            Using cmd As New SqlCommand("
                SELECT DISTINCT LTRIM(RTRIM(Plant)) AS Plant
                FROM dbo.tbl_Line
                WHERE Plant IS NOT NULL AND LTRIM(RTRIM(Plant)) <> ''
                ORDER BY Plant;", cn)
                Using da As New SqlDataAdapter(cmd)
                    Dim dt As New DataTable()
                    da.Fill(dt)
                    ddlSearchPlant.DataSource = dt
                    ddlSearchPlant.DataTextField = "Plant"
                    ddlSearchPlant.DataValueField = "Plant"
                    ddlSearchPlant.DataBind()
                End Using
            End Using
        End Using
        ddlSearchPlant.Items.Insert(0, New ListItem("-- All Plant --", ""))
    End Sub

    Private Sub LoadSearchFloorOptions(plant As String)
        ddlSearchFloor.Items.Clear() : ddlSearchFloor.Items.Insert(0, New ListItem("-- All Floor --", ""))
        ddlSearchLine.Items.Clear() : ddlSearchLine.Items.Insert(0, New ListItem("-- All Line --", ""))
        ddlSearchStation.Items.Clear() : ddlSearchStation.Items.Insert(0, New ListItem("-- All Station --", ""))
        ddlSearchLine.Enabled = False : ddlSearchStation.Enabled = False

        If String.IsNullOrEmpty(plant) Then ddlSearchFloor.Enabled = False : Exit Sub

        Using cn = CreateConnection()
            Using cmd As New SqlCommand("
                SELECT DISTINCT LTRIM(RTRIM(Floor)) AS Floor
                FROM dbo.tbl_Line
                WHERE LTRIM(RTRIM(Plant)) = @Plant
                  AND Floor IS NOT NULL AND LTRIM(RTRIM(Floor)) <> ''
                ORDER BY Floor;", cn)
                AddParam(cmd, "@Plant", SqlDbType.NVarChar, plant, 100)
                Using da As New SqlDataAdapter(cmd)
                    Dim dt As New DataTable()
                    da.Fill(dt)
                    ddlSearchFloor.DataSource = dt
                    ddlSearchFloor.DataTextField = "Floor"
                    ddlSearchFloor.DataValueField = "Floor"
                    ddlSearchFloor.DataBind()
                End Using
            End Using
        End Using

        ddlSearchFloor.Enabled = True
        ddlSearchFloor.Items.Insert(0, New ListItem("-- All Floor --", ""))
    End Sub

    Private Sub LoadSearchLineOptions(plant As String, floorVal As String)
        ddlSearchLine.Items.Clear() : ddlSearchLine.Items.Insert(0, New ListItem("-- All Line --", ""))
        ddlSearchStation.Items.Clear() : ddlSearchStation.Items.Insert(0, New ListItem("-- All Station --", ""))
        ddlSearchStation.Enabled = False

        If String.IsNullOrEmpty(plant) OrElse String.IsNullOrEmpty(floorVal) Then ddlSearchLine.Enabled = False : Exit Sub

        Using cn = CreateConnection()
            Using cmd As New SqlCommand("
                SELECT DISTINCT LTRIM(RTRIM([Line])) AS [Line]
                FROM dbo.tbl_Line
                WHERE LTRIM(RTRIM(Plant)) = @Plant
                  AND LTRIM(RTRIM(Floor)) = @Floor
                  AND [Line] IS NOT NULL AND LTRIM(RTRIM([Line])) <> ''
                ORDER BY [Line];", cn)
                AddParam(cmd, "@Plant", SqlDbType.NVarChar, plant, 100)
                AddParam(cmd, "@Floor", SqlDbType.NVarChar, floorVal, 100)
                Using da As New SqlDataAdapter(cmd)
                    Dim dt As New DataTable()
                    da.Fill(dt)
                    ddlSearchLine.DataSource = dt
                    ddlSearchLine.DataTextField = "Line"
                    ddlSearchLine.DataValueField = "Line"
                    ddlSearchLine.DataBind()
                End Using
            End Using
        End Using

        ddlSearchLine.Enabled = True
        ddlSearchLine.Items.Insert(0, New ListItem("-- All Line --", ""))
    End Sub

    Private Sub LoadSearchStationOptions(plant As String, floorVal As String, lineVal As String)
        ddlSearchStation.Items.Clear()
        ddlSearchStation.Items.Insert(0, New ListItem("-- All Station --", ""))

        If String.IsNullOrEmpty(plant) OrElse String.IsNullOrEmpty(floorVal) OrElse String.IsNullOrEmpty(lineVal) Then
            ddlSearchStation.Enabled = False : Exit Sub
        End If

        Using cn = CreateConnection()
            Using cmd As New SqlCommand("
                SELECT DISTINCT LTRIM(RTRIM(Station_Code)) AS Station_Code
                FROM dbo.tbl_Line
                WHERE LTRIM(RTRIM(Plant)) = @Plant
                  AND LTRIM(RTRIM(Floor)) = @Floor
                  AND LTRIM(RTRIM([Line])) = @Line
                  AND Station_Code IS NOT NULL AND LTRIM(RTRIM(Station_Code)) <> ''
                ORDER BY Station_Code;", cn)
                AddParam(cmd, "@Plant", SqlDbType.NVarChar, plant, 100)
                AddParam(cmd, "@Floor", SqlDbType.NVarChar, floorVal, 100)
                AddParam(cmd, "@Line", SqlDbType.NVarChar, lineVal, 100)
                Using da As New SqlDataAdapter(cmd)
                    Dim dt As New DataTable()
                    da.Fill(dt)
                    ddlSearchStation.DataSource = dt
                    ddlSearchStation.DataTextField = "Station_Code"
                    ddlSearchStation.DataValueField = "Station_Code"
                    ddlSearchStation.DataBind()
                End Using
            End Using
        End Using

        ddlSearchStation.Enabled = True
        ddlSearchStation.Items.Insert(0, New ListItem("-- All Station --", ""))
    End Sub

    Private Sub ResetSearchCascade(keepPlant As Boolean)
        ddlSearchFloor.Items.Clear() : ddlSearchFloor.Items.Insert(0, New ListItem("-- All Floor --", "")) : ddlSearchFloor.SelectedIndex = 0 : ddlSearchFloor.Enabled = False
        ddlSearchLine.Items.Clear() : ddlSearchLine.Items.Insert(0, New ListItem("-- All Line --", "")) : ddlSearchLine.SelectedIndex = 0 : ddlSearchLine.Enabled = False
        ddlSearchStation.Items.Clear() : ddlSearchStation.Items.Insert(0, New ListItem("-- All Station --", "")) : ddlSearchStation.SelectedIndex = 0 : ddlSearchStation.Enabled = False
    End Sub

    Protected Sub ddlSearchPlant_SelectedIndexChanged(sender As Object, e As EventArgs)
        Try
            LoadSearchFloorOptions(ddlSearchPlant.SelectedValue)
        Catch ex As Exception
            ShowToast("error", "Gagal load Floor (search): " & ex.Message)
        Finally
            ShowModalClient()
            upMTMGrid.Update()
        End Try
    End Sub

    Protected Sub ddlSearchFloor_SelectedIndexChanged(sender As Object, e As EventArgs)
        Try
            LoadSearchLineOptions(ddlSearchPlant.SelectedValue, ddlSearchFloor.SelectedValue)
        Catch ex As Exception
            ShowToast("error", "Gagal load Line (search): " & ex.Message)
        Finally
            ShowModalClient()
            upMTMGrid.Update()
        End Try
    End Sub

    Protected Sub ddlSearchLine_SelectedIndexChanged(sender As Object, e As EventArgs)
        Try
            LoadSearchStationOptions(ddlSearchPlant.SelectedValue, ddlSearchFloor.SelectedValue, ddlSearchLine.SelectedValue)
        Catch ex As Exception
            ShowToast("error", "Gagal load Station (search): " & ex.Message)
        Finally
            ShowModalClient()
            upMTMGrid.Update()
        End Try
    End Sub

    Protected Sub btnSearch_Click(sender As Object, e As EventArgs)
        Try
            gvMTMData.PageIndex = 0
            BindMTM()
        Catch ex As Exception
            ShowToast("error", "Gagal melakukan pencarian: " & ex.Message)
        Finally
            ShowModalClient()
            upMTMGrid.Update()
        End Try
    End Sub

    Protected Sub btnSearchClear_Click(sender As Object, e As EventArgs)
        Try
            gvMTMData.PageIndex = 0
            ResetSearchCascade(False)
            LoadSearchPlantOptions()
            BindMTM()
        Catch ex As Exception
            ShowToast("error", "Gagal clear pencarian: " & ex.Message)
        Finally
            ShowModalClient()
            upMTMGrid.Update()
        End Try
    End Sub

    ' MODAL CLOSED: RESET SERVER STATE ==========
    Protected Sub btnModalClosedReset_Click(sender As Object, e As EventArgs)
        Try
            ' Reset ADD
            ResetCascade(False)
            LoadAddPlantOptions()
            ClearAddForm()

            ' Reset SEARCH
            ResetSearchCascade(False)
            LoadSearchPlantOptions()

            ' Reset grid
            gvMTMData.PageIndex = 0
            BindMTM()

            hfModalOpenMTMData.Value = "0"
        Catch ex As Exception
            ShowToast("error", "Gagal reset isi modal: " & ex.Message)
        Finally
            upMTMForm.Update()
            upMTMGrid.Update()
        End Try
    End Sub

#End Region

#Region "ADD ANDON"
    Protected Sub btnUploadAndon_Click(sender As Object, e As EventArgs)
        Try
            ' ====== VALIDASI FILE ======
            If Not fuAndon.HasFile Then
                ShowToast("error", "Please choose an Excel file.")
                Return
            End If

            Dim ext = Path.GetExtension(fuAndon.FileName).ToLower()
            If ext <> ".xlsx" Then
                ShowToast("error", "Only .xlsx files are allowed.")
                Return
            End If

            ' ====== SIMPAN FILE SEMENTARA ======
            Dim tempFolder = Server.MapPath("~/Temp/")
            If Not Directory.Exists(tempFolder) Then
                Directory.CreateDirectory(tempFolder)
            End If

            Dim filePath = Path.Combine(tempFolder, Guid.NewGuid().ToString() & ".xlsx")
            fuAndon.SaveAs(filePath)

            ' ====== LOAD EXCEL ======
            Dim dt As New DataTable()

            dt.Columns.Add("year")
            dt.Columns.Add("month")
            dt.Columns.Add("week")
            dt.Columns.Add("cav")
            dt.Columns.Add("tsdate")
            dt.Columns.Add("andon_type")
            dt.Columns.Add("issue")
            dt.Columns.Add("node")
            dt.Columns.Add("bd")

            Using pkg As New OfficeOpenXml.ExcelPackage(New FileInfo(filePath))

                ' Cek sheet
                If pkg.Workbook.Worksheets.Count = 0 Then
                    ShowToast("error", "Excel file has no worksheets.")
                    Return
                End If

                Dim ws = pkg.Workbook.Worksheets.First()

                Dim row As Integer = 2 ' mulai setelah header

                While ws.Cells(row, 1).Value IsNot Nothing

                    Dim dr = dt.NewRow()

                    dr("year") = ws.Cells(row, 1).Text.Trim()
                    dr("month") = ws.Cells(row, 2).Text.Trim()
                    dr("week") = ws.Cells(row, 3).Text.Trim()
                    dr("cav") = ws.Cells(row, 5).Text.Trim()
                    dr("tsdate") = ws.Cells(row, 9).Text.Trim()
                    dr("andon_type") = ws.Cells(row, 10).Text.Trim()
                    dr("issue") = ws.Cells(row, 11).Text.Trim()
                    dr("node") = ws.Cells(row, 12).Text.Trim()

                    ' ==== KOLOM BD (DESIMAL) ====
                    Dim bdRaw As String = ws.Cells(row, 20).Text.Trim()
                    bdRaw = bdRaw.Replace(",", ".") ' ubah koma ke titik

                    Dim bdVal As Decimal = 0
                    Decimal.TryParse(bdRaw,
                                     Globalization.NumberStyles.Any,
                                     Globalization.CultureInfo.InvariantCulture,
                                     bdVal)

                    dr("bd") = bdVal

                    dt.Rows.Add(dr)
                    row += 1
                End While
            End Using

            ' ====== SIMPAN KE SQL ======
            Using cn As New SqlConnection(connStr)
                cn.Open()

                For Each r As DataRow In dt.Rows
                    Using cmd As New SqlCommand("
                    INSERT INTO dbo.tbl_Andon
                    (year_andon, month_andon, week_andon, cav_andon, date_andon, type_andon, issue_andon, node_andon, bd_andon)
                    VALUES
                    (@y, @m, @w, @c, @dt, @tp, @iss, @nd, @bd)", cn)

                        cmd.Parameters.AddWithValue("@y", r("year"))
                        cmd.Parameters.AddWithValue("@m", r("month"))
                        cmd.Parameters.AddWithValue("@w", r("week"))
                        cmd.Parameters.AddWithValue("@c", r("cav"))
                        cmd.Parameters.AddWithValue("@dt", r("tsdate"))
                        cmd.Parameters.AddWithValue("@tp", r("andon_type"))
                        cmd.Parameters.AddWithValue("@iss", r("issue"))
                        cmd.Parameters.AddWithValue("@nd", r("node"))

                        ' BD decimal
                        cmd.Parameters.Add("@bd", SqlDbType.Decimal).Value = Convert.ToDecimal(r("bd"))

                        cmd.ExecuteNonQuery()
                    End Using
                Next
            End Using

            ShowToast("success", "Andon Excel successfully uploaded.")

        Catch ex As Exception
            ShowToast("error", "Upload failed: " & ex.Message)
        End Try
    End Sub

#End Region

#Region "ADD SPT"
    Protected Sub btnUploadSPTno_Click(sender As Object, e As EventArgs)
        Try
            ' ====== VALIDASI FILE ======
            If Not fuSPT.HasFile Then
                ShowToast("error", "Please choose an Excel file.")
                Return
            End If

            Dim ext = Path.GetExtension(fuSPT.FileName).ToLower()
            If ext <> ".xlsx" Then
                ShowToast("error", "Only .xlsx files are allowed.")
                Return
            End If

            ' ====== SIMPAN FILE SEMENTARA ======
            Dim tempFolder = Server.MapPath("~/Assets/temp/")
            If Not Directory.Exists(tempFolder) Then
                Directory.CreateDirectory(tempFolder)
            End If

            Dim filePath = Path.Combine(tempFolder, Guid.NewGuid().ToString() & ".xlsx")
            fuSPT.SaveAs(filePath)

            ' ====== LOAD EXCEL ======
            Dim dt As New DataTable()

            dt.Columns.Add("month")
            dt.Columns.Add("week")
            dt.Columns.Add("date")
            dt.Columns.Add("spt")
            dt.Columns.Add("line")
            dt.Columns.Add("product_name")


            Using pkg As New OfficeOpenXml.ExcelPackage(New FileInfo(filePath))

                ' Cek sheet
                If pkg.Workbook.Worksheets.Count = 0 Then
                    ShowToast("error", "Excel file has no worksheets.")
                    Return
                End If

                Dim ws = pkg.Workbook.Worksheets.First()

                Dim row As Integer = 2 ' mulai setelah header

                While ws.Cells(row, 1).Value IsNot Nothing

                    Dim dr = dt.NewRow()

                    dr("month") = ws.Cells(row, 1).Text.Trim()
                    dr("week") = ws.Cells(row, 2).Text.Trim()
                    dr("date") = ws.Cells(row, 4).Text.Trim()

                    Dim sptRaw As String = ws.Cells(row, 7).Text.Trim()
                    sptRaw = sptRaw.Replace(",", ".") ' ubah koma ke titik
                    Dim sptVal As Decimal = 0
                    Decimal.TryParse(sptRaw, Globalization.NumberStyles.Any, Globalization.CultureInfo.InvariantCulture, sptVal)
                    dr("spt") = sptVal

                    dr("line") = ws.Cells(row, 10).Text.Trim()
                    dr("product_name") = ws.Cells(row, 14).Text.Trim()
                    dt.Rows.Add(dr)
                    row += 1
                End While
            End Using

            ' ====== SIMPAN KE SQL ======
            Using cn As New SqlConnection(connStr)
                cn.Open()

                For Each r As DataRow In dt.Rows
                    Using cmd As New SqlCommand("
                    INSERT INTO dbo.tbl_SPT
                    (month_spt, week_spt, date_spt, spt, line_spt, productname_spt)
                    VALUES
                    (@m, @w, @dt, @spt, @ln, @pn)", cn)

                        cmd.Parameters.AddWithValue("@m", r("month"))
                        cmd.Parameters.AddWithValue("@w", r("week"))
                        cmd.Parameters.AddWithValue("@dt", r("date"))
                        cmd.Parameters.Add("@spt", SqlDbType.Decimal).Value = Convert.ToDecimal(r("spt"))
                        cmd.Parameters.AddWithValue("@ln", r("line"))
                        cmd.Parameters.AddWithValue("@pn", r("product_name"))

                        cmd.ExecuteNonQuery()
                    End Using
                Next
            End Using

            ShowToast("success", "SPT Excel successfully uploaded.")

        Catch ex As Exception
            ShowToast("error", "Upload failed: " & ex.Message)
        End Try
    End Sub

    Protected Sub btnUploadSPT_Click(sender As Object, e As EventArgs)
        Try
            ' ====== VALIDASI FILE ======
            If Not fuSPT.HasFile Then
                ShowToast("error", "Please choose an Excel file.")
                Return
            End If

            Dim ext = Path.GetExtension(fuSPT.FileName).ToLowerInvariant()
            If ext <> ".xlsx" Then
                ShowToast("error", "Only .xlsx files are allowed.")
                Return
            End If

            ' ====== SIMPAN FILE SEMENTARA ======
            Dim tempFolder = Server.MapPath("~/Temp/")
            If Not Directory.Exists(tempFolder) Then
                Directory.CreateDirectory(tempFolder)
            End If

            Dim filePath = Path.Combine(tempFolder, Guid.NewGuid().ToString() & ".xlsx")
            fuSPT.SaveAs(filePath)

            ' ====== LOAD EXCEL ======
            Dim dt As New DataTable()
            dt.Columns.Add("year")
            dt.Columns.Add("month")
            dt.Columns.Add("week")
            dt.Columns.Add("date")
            dt.Columns.Add("spt")
            dt.Columns.Add("line")
            dt.Columns.Add("product_name")

            Using pkg As New OfficeOpenXml.ExcelPackage(New FileInfo(filePath))
                If pkg.Workbook.Worksheets.Count = 0 Then
                    ShowToast("error", "Excel file has no worksheets.")
                    Return
                End If

                Dim ws = pkg.Workbook.Worksheets.First()
                Dim row As Integer = 2

                While ws.Cells(row, 1).Value IsNot Nothing
                    Dim dr = dt.NewRow()

                    dr("year") = ws.Cells(row, 1).Text.Trim()
                    dr("month") = ws.Cells(row, 2).Text.Trim()
                    dr("week") = ws.Cells(row, 3).Text.Trim()
                    dr("date") = ws.Cells(row, 5).Text.Trim()

                    Dim sptRaw As String = ws.Cells(row, 8).Text.Trim()
                    sptRaw = sptRaw.Replace(",", ".")
                    Dim sptVal As Decimal
                    If Not Decimal.TryParse(sptRaw, Globalization.NumberStyles.Any, Globalization.CultureInfo.InvariantCulture, sptVal) Then
                        sptVal = 0D
                    End If
                    dr("spt") = sptVal

                    dr("line") = ws.Cells(row, 11).Text.Trim()
                    dr("product_name") = ws.Cells(row, 15).Text.Trim()

                    dt.Rows.Add(dr)
                    row += 1
                End While
            End Using

            ' ====== SIMPAN KE SQL ======
            Using cn As New SqlConnection(connStr)
                cn.Open()

                For Each r As DataRow In dt.Rows
                    Using cmd As New SqlCommand("
                    INSERT INTO dbo.tbl_SPT
                      (year_spt, month_spt, week_spt, date_spt, spt, line_spt, productname_spt)
                    VALUES
                      (@y, @m, @w, @dt, @spt, @ln, @pn);
                ", cn)

                        ' --- String fields ---
                        cmd.Parameters.Add("@y", SqlDbType.NVarChar).Value = r("year").ToString()
                        cmd.Parameters.Add("@m", SqlDbType.NVarChar).Value = r("month").ToString()
                        cmd.Parameters.Add("@w", SqlDbType.NVarChar).Value = r("week").ToString()
                        cmd.Parameters.Add("@ln", SqlDbType.NVarChar).Value = r("line").ToString()
                        cmd.Parameters.Add("@pn", SqlDbType.NVarChar).Value = r("product_name").ToString()

                        Dim dateVal As Object = ParseDateOnlyFromExcel(r("date").ToString())
                        cmd.Parameters.Add("@dt", SqlDbType.Date).Value = dateVal

                        Dim p = cmd.Parameters.Add("@spt", SqlDbType.Decimal)
                        p.Precision = 18 : p.Scale = 6
                        p.Value = Convert.ToDecimal(r("spt"))

                        cmd.ExecuteNonQuery()
                    End Using
                Next
            End Using

            ShowToast("success", "SPT Excel successfully uploaded.")
        Catch ex As Exception
            ShowToast("error", "Upload failed: " & ex.Message)
        End Try
    End Sub
#End Region

#Region "ADD UT"

    Private Function ParseDateOnlyFromExcel(raw As String) As Object
        If String.IsNullOrWhiteSpace(raw) Then
            Return DBNull.Value
        End If

        Dim s As String = raw.Replace(ChrW(160), " ").Trim()
        s = Regex.Replace(s, "\s+", " ") ' jadikan spasi tunggal

        Dim spaceIdx As Integer = s.IndexOf(" "c)
        Dim dateOnlyStr As String = If(spaceIdx > 0, s.Substring(0, spaceIdx), s)

        dateOnlyStr = dateOnlyStr.Replace("-", "/")

        Dim formats() As String = {
            "dd/MM/yyyy", "d/M/yyyy",
            "yyyy/MM/dd", "yyyy/M/d",
            "yyyy-MM-dd"
        }

        Dim dt As DateTime
        If DateTime.TryParseExact(
            dateOnlyStr,
            formats,
            CultureInfo.InvariantCulture,
            DateTimeStyles.None,
            dt) Then
            Return dt.Date
        End If

        If DateTime.TryParse(dateOnlyStr, CultureInfo.GetCultureInfo("id-ID"), DateTimeStyles.None, dt) _
       OrElse DateTime.TryParse(dateOnlyStr, CultureInfo.InvariantCulture, DateTimeStyles.None, dt) Then
            Return dt.Date
        End If

        Return DBNull.Value
    End Function

    Private Function BuildUtMap(cn As SqlClient.SqlConnection) As Dictionary(Of String, Decimal)
        Dim utMap As New Dictionary(Of String, Decimal)(StringComparer.OrdinalIgnoreCase)

        Using cmdMap As New SqlClient.SqlCommand("
            SELECT 
                UPPER(LTRIM(RTRIM(L.Station_iTAC))) AS StationITAC,
                MAX(ISNULL(MTM.UT_dmh, 0) / 10000.0) AS UT_Final
            FROM dbo.tbl_Line L
            LEFT JOIN dbo.tbl_MTM MTM
                ON UPPER(LTRIM(RTRIM(L.Station_Code))) = UPPER(LTRIM(RTRIM(MTM.Station)))
            GROUP BY UPPER(LTRIM(RTRIM(L.Station_iTAC)));
        ", cn)

            Using rd = cmdMap.ExecuteReader()
                While rd.Read()
                    If Not rd.IsDBNull(0) Then
                        Dim key As String = rd.GetString(0)
                        Dim utFinal As Decimal = If(rd.IsDBNull(1), 0D, Convert.ToDecimal(rd.GetValue(1)))
                        If Not String.IsNullOrEmpty(key) Then
                            utMap(key) = utFinal
                        End If
                    End If
                End While
            End Using
        End Using

        Return utMap
    End Function

    Protected Sub btnUploadUT_Click(sender As Object, e As EventArgs)
        Try
            If Not fuUT.HasFile Then
                ShowToast("error", "Please choose an Excel file.")
                Return
            End If

            Dim ext = Path.GetExtension(fuUT.FileName).ToLowerInvariant()
            If ext <> ".xlsx" Then
                ShowToast("error", "Only .xlsx files are allowed.")
                Return
            End If

            Dim tempFolder = Server.MapPath("~/Temp/")
            If Not Directory.Exists(tempFolder) Then
                Directory.CreateDirectory(tempFolder)
            End If

            Dim filePath = Path.Combine(tempFolder, Guid.NewGuid().ToString() & ".xlsx")
            fuUT.SaveAs(filePath)

            Dim dt As New DataTable()
            dt.Columns.Add("year")
            dt.Columns.Add("month")
            dt.Columns.Add("week")
            dt.Columns.Add("serial_number")
            dt.Columns.Add("station_desc")
            dt.Columns.Add("state")
            dt.Columns.Add("created_on")
            dt.Columns.Add("part_no")
            dt.Columns.Add("cycle_time")

            Using pkg As New OfficeOpenXml.ExcelPackage(New FileInfo(filePath))
                If pkg.Workbook.Worksheets.Count = 0 Then
                    ShowToast("error", "Excel file has no worksheets.")
                    Return
                End If

                Dim ws = pkg.Workbook.Worksheets.First()
                Dim row As Integer = 2
                While ws.Cells(row, 1).Value IsNot Nothing
                    Dim dr = dt.NewRow()
                    dr("year") = ws.Cells(row, 1).Text.Trim()
                    dr("month") = ws.Cells(row, 2).Text.Trim()
                    dr("week") = ws.Cells(row, 3).Text.Trim()
                    dr("serial_number") = ws.Cells(row, 4).Text.Trim()
                    dr("station_desc") = ws.Cells(row, 7).Text.Trim()
                    dr("state") = ws.Cells(row, 9).Text.Trim()
                    dr("created_on") = ws.Cells(row, 10).Text.Trim()
                    dr("part_no") = ws.Cells(row, 12).Text.Trim()
                    dr("cycle_time") = ws.Cells(row, 15).Text.Trim()
                    dt.Rows.Add(dr)
                    row += 1
                End While
            End Using

            Using cn As New SqlClient.SqlConnection(connStr)
                cn.Open()

                Dim utMap = BuildUtMap(cn)
                Dim notFound As Integer = 0
                Dim inserted As Integer = 0

                For Each r As DataRow In dt.Rows

                    Dim key As String = r("station_desc").ToString().Trim().ToUpperInvariant()
                    Dim utFinal As Decimal = 0D
                    If Not utMap.TryGetValue(key, utFinal) Then
                        utFinal = 0D
                        notFound += 1
                    End If

                    Using cmdIns As New SqlClient.SqlCommand("
                        INSERT INTO dbo.tbl_UT
                          (year_ut, month_ut, week_ut, sn_ut, station_ut, state_ut, createdon_ut, partno_ut, cycletime_ut, ut)
                        VALUES
                          (@y,@m, @w, @sn,  @std,       @st,      @co,         @pn,       @ct,           @ut);
                    ", cn)

                        cmdIns.Parameters.Add("@y", SqlDbType.NVarChar).Value = r("year").ToString()
                        cmdIns.Parameters.Add("@m", SqlDbType.NVarChar).Value = r("month").ToString()
                        cmdIns.Parameters.Add("@w", SqlDbType.NVarChar).Value = r("week").ToString()
                        cmdIns.Parameters.Add("@sn", SqlDbType.NVarChar).Value = r("serial_number").ToString()
                        cmdIns.Parameters.Add("@std", SqlDbType.NVarChar).Value = r("station_desc").ToString()
                        cmdIns.Parameters.Add("@st", SqlDbType.NVarChar).Value = r("state").ToString()
                        cmdIns.Parameters.Add("@pn", SqlDbType.NVarChar).Value = r("part_no").ToString()

                        Dim coValue As Object = ParseDateOnlyFromExcel(r("created_on").ToString())

                        cmdIns.Parameters.Add("@co", SqlDbType.Date).Value = coValue

                        Dim ctRaw As String = r("cycle_time").ToString().Trim()
                        Dim ctVal As Decimal
                        If Not Decimal.TryParse(ctRaw.Replace(",", "."),
                                                NumberStyles.Any,
                                                CultureInfo.InvariantCulture,
                                                ctVal) Then
                            ctVal = 0D
                        End If
                        Dim pCt = cmdIns.Parameters.Add("@ct", SqlDbType.Decimal)
                        pCt.Precision = 18 : pCt.Scale = 6
                        pCt.Value = ctVal

                        Dim pUt = cmdIns.Parameters.Add("@ut", SqlDbType.Decimal)
                        pUt.Precision = 18 : pUt.Scale = 6
                        pUt.Value = utFinal

                        cmdIns.ExecuteNonQuery()
                        inserted += 1
                    End Using
                Next

                ShowToast("success", $"Upload UT completed. Inserted: {inserted}. Station not mapped (UT=0): {notFound}.")
            End Using

        Catch ex As Exception
            ShowToast("error", "Upload failed: " & ex.Message)
        End Try
    End Sub

#End Region

#Region "ADD MTM EXCEL"
    Protected Sub btnUploadMTMexcel_Click(sender As Object, e As EventArgs)
        Try
            If Not fuMTM.HasFile Then
                ShowToast("error", "Please choose an Excel file.")
                Return
            End If

            Dim ext = Path.GetExtension(fuMTM.FileName).ToLowerInvariant()
            If ext <> ".xlsx" Then
                ShowToast("error", "Only .xlsx files are allowed.")
                Return
            End If

            Dim tempFolder = Server.MapPath("~/Temp/")
            If Not Directory.Exists(tempFolder) Then
                Directory.CreateDirectory(tempFolder)
            End If

            Dim filePath = Path.Combine(tempFolder, Guid.NewGuid().ToString() & ".xlsx")
            fuMTM.SaveAs(filePath)

            Dim dt As New DataTable()
            dt.Columns.Add("Plant")
            dt.Columns.Add("Floor")
            dt.Columns.Add("Line")
            dt.Columns.Add("Station")
            dt.Columns.Add("Reference")
            dt.Columns.Add("UT_dmh")
            dt.Columns.Add("UT_second")

            Using pkg As New OfficeOpenXml.ExcelPackage(New FileInfo(filePath))
                If pkg.Workbook.Worksheets.Count = 0 Then
                    ShowToast("error", "Excel file has no worksheets.")
                    Return
                End If

                Dim ws = pkg.Workbook.Worksheets.First()
                Dim row As Integer = 2

                While ws.Cells(row, 1).Value IsNot Nothing
                    Dim dr = dt.NewRow()
                    dr("Plant") = ws.Cells(row, 1).Text.Trim()
                    dr("Floor") = ws.Cells(row, 2).Text.Trim()
                    dr("Line") = ws.Cells(row, 3).Text.Trim()
                    dr("Station") = ws.Cells(row, 4).Text.Trim()
                    dr("Reference") = ws.Cells(row, 5).Text.Trim()

                    ' --- UT_dmh ---
                    Dim utDmhRaw As String = ws.Cells(row, 6).Text.Trim().Replace(",", ".")
                    Dim utDmhVal As Decimal
                    If Not Decimal.TryParse(utDmhRaw, Globalization.NumberStyles.Any, Globalization.CultureInfo.InvariantCulture, utDmhVal) Then
                        utDmhVal = 0D
                    End If
                    dr("UT_dmh") = utDmhVal

                    ' --- UT_second ---
                    Dim utSecondRaw As String = ws.Cells(row, 7).Text.Trim().Replace(",", ".")
                    Dim utSecondVal As Decimal
                    If Not Decimal.TryParse(utSecondRaw, Globalization.NumberStyles.Any, Globalization.CultureInfo.InvariantCulture, utSecondVal) Then
                        utSecondVal = 0D
                    End If
                    dr("UT_second") = utSecondVal

                    dt.Rows.Add(dr)
                    row += 1
                End While
            End Using

            ' ====== SIMPAN KE SQL ======
            Using cn As New SqlConnection(connStr)
                cn.Open()
                For Each r As DataRow In dt.Rows
                    Using cmd As New SqlCommand("
                    INSERT INTO dbo.tbl_MTM
                        (Plant, Floor, [Line], Station, [Reference], UT_dmh, UT_second)
                    VALUES
                        (@Plant, @Floor, @Line, @Station, @Reference, @UT_dmh, @UT_second)
                ", cn)
                        cmd.Parameters.AddWithValue("@Plant", r("Plant"))
                        cmd.Parameters.AddWithValue("@Floor", r("Floor"))
                        cmd.Parameters.AddWithValue("@Line", r("Line"))
                        cmd.Parameters.AddWithValue("@Station", r("Station"))
                        cmd.Parameters.AddWithValue("@Reference", r("Reference"))
                        cmd.Parameters.Add("@UT_dmh", SqlDbType.Decimal).Value = Convert.ToDecimal(r("UT_dmh"))
                        cmd.Parameters.Add("@UT_second", SqlDbType.Decimal).Value = Convert.ToDecimal(r("UT_second"))
                        cmd.ExecuteNonQuery()
                    End Using
                Next
            End Using

            BindMTM()
            ShowToast("success", "MTM Excel successfully uploaded.")
        Catch ex As Exception
            ShowToast("error", "Upload failed: " & ex.Message)
        End Try
    End Sub

#End Region

#Region "SELECTION"
    Private Sub SetStep(stepb As String)
        pnlAndon.Visible = (stepb = "andon")
        pnlSPT.Visible = (stepb = "spt")
        pnlUT.Visible = (stepb = "ut")

        pnlAndon.Update()
        pnlSPT.Update()
        pnlUT.Update()

        btnStepAndon.CssClass = "step-btn inactive"
        btnStepSPT.CssClass = "step-btn inactive"
        btnStepUT.CssClass = "step-btn inactive"

        If stepb = "andon" Then btnStepAndon.CssClass = "step-btn active"
        If stepb = "spt" Then btnStepSPT.CssClass = "step-btn active"
        If stepb = "ut" Then btnStepUT.CssClass = "step-btn active"

    End Sub

    Protected Sub btnStepAndon_Click(sender As Object, e As EventArgs)
        SetStep("andon")
        BindYearAndon()
        pnlAndon.Update()
    End Sub

    Protected Sub btnStepSPT_Click(sender As Object, e As EventArgs)
        SetStep("spt")
        BindSPTYear()
        pnlSPT.Update()
    End Sub

    Protected Sub btnStepUT_Click(sender As Object, e As EventArgs)
        SetStep("ut")
        BindUTYear()
        pnlUT.Update()
    End Sub

#End Region


#Region "ANDON TABLE"
    Private Sub BindYearAndon()
        Dim dt As New DataTable()
        Using conn As New SqlConnection(connStr)
            Using cmd As New SqlCommand("SELECT DISTINCT YearNo FROM vw_Andon ORDER BY YearNo DESC", conn)
                Using da As New SqlDataAdapter(cmd)
                    da.Fill(dt)
                End Using
            End Using
        End Using
        ddlYearAndon.DataSource = dt
        ddlYearAndon.DataTextField = "YearNo"
        ddlYearAndon.DataValueField = "YearNo"
        ddlYearAndon.DataBind()
        ddlYearAndon.Items.Insert(0, New ListItem("-- Select Year --", ""))
    End Sub

    Protected Sub ddlYearAndon_SelectedIndexChanged(sender As Object, e As EventArgs)
        BindAndonWeeklyGrid()
        pnlAndon.Update()
    End Sub

    Private Sub BindAndonWeeklyGrid()
        If String.IsNullOrEmpty(ddlYearAndon.SelectedValue) Then
            gvAndonWeekly.DataSource = Nothing
            gvAndonWeekly.DataBind()
            Return
        End If

        Dim dt As New DataTable()
        Using conn As New SqlConnection(connStr)
            Using cmd As New SqlCommand("SELECT [Line], [Station], [YearNo], [WeekNo], [TotalBD] FROM vw_Andon WHERE YearNo = @YearNo", conn)
                cmd.Parameters.AddWithValue("@YearNo", ddlYearAndon.SelectedValue)
                Using da As New SqlDataAdapter(cmd)
                    da.Fill(dt)
                End Using
            End Using
        End Using

        If dt.Rows.Count = 0 Then
            ShowToast("error", "No data found for the selected year.")
            gvAndonWeekly.DataSource = Nothing
            gvAndonWeekly.DataBind()
            Return
        End If

        Dim pivoted As DataTable = PivotAndonWeekly(dt)

        ' ==== REMOVE DUPLICATES ====
        Dim dv As New DataView(pivoted)
        dv.Sort = "Line, Bench"
        pivoted = dv.ToTable(True)
        ' ===========================

        gvAndonWeekly.DataSource = pivoted
        gvAndonWeekly.DataBind()

    End Sub

    Private Function PivotAndonWeekly(dt As DataTable) As DataTable

        ' === NORMALISASI ===
        Dim cleaned = dt.AsEnumerable().
        Select(Function(r) New With {
            .Line = Normalize(r.Field(Of String)("Line")),
            .Bench = Normalize(r.Field(Of String)("Station")),
            .Year = Convert.ToInt32(r("YearNo")),
            .Week = Convert.ToInt32(r("WeekNo")),
            .BD = Convert.ToDecimal(r("TotalBD"))
        }).ToList()

        ' === GROUP BY LENGKAP ===
        Dim grouped = cleaned.
        GroupBy(Function(x) New With {x.Line, x.Bench, x.Year, x.Week}).
        Select(Function(g) New With {
            g.Key.Line,
            g.Key.Bench,
            g.Key.Year,
            g.Key.Week,
            .BD = g.Sum(Function(x) x.BD)
        }).ToList()

        ' === Ambil minggu ===
        Dim weeks = grouped.Select(Function(x) x.Week).Distinct().OrderBy(Function(w) w).ToList()

        ' === Setup hasil pivot ===
        Dim result As New DataTable()
        result.Columns.Add("Line")
        result.Columns.Add("Bench")

        For Each w In weeks
            result.Columns.Add(w.ToString(), GetType(String))
        Next

        ' === Kombinasi unik hanya Line + Bench + Year ===
        Dim combos = grouped.
        GroupBy(Function(x) New With {x.Line, x.Bench, x.Year}).
        Select(Function(g) New With {
            g.Key.Line,
            g.Key.Bench,
            g.Key.Year
        }).ToList()

        ' === Buat 1 row saja ===
        For Each c In combos
            Dim row = result.NewRow()
            row("Line") = c.Line
            row("Bench") = c.Bench

            For Each w In weeks
                Dim val = grouped.
                Where(Function(x) x.Line = c.Line AndAlso
                                 x.Bench = c.Bench AndAlso
                                 x.Year = c.Year AndAlso
                                 x.Week = w).
                Select(Function(x) x.BD).
                FirstOrDefault()

                row(w.ToString()) = val.ToString("0.00").Replace(".", ",")
            Next

            result.Rows.Add(row)
        Next

        Return result
    End Function

    Private Function Normalize(input As String) As String
        If input Is Nothing Then Return ""

        Dim s = input.Trim()

        ' hilangkan non-breaking space
        s = s.Replace(ChrW(160), " ")

        ' ubah multiple spaces ? single
        s = System.Text.RegularExpressions.Regex.Replace(s, "\s+", " ")

        ' uppercase biar konsisten
        s = s.ToUpperInvariant()

        Return s
    End Function

    Protected Sub gvAndonWeekly_RowDataBound(sender As Object, e As GridViewRowEventArgs)
        If e.Row.RowType = DataControlRowType.DataRow Then
            ' Example: Add custom logic for each row here
            ' Dim dataItem As DataRowView = CType(e.Row.DataItem, DataRowView)
            ' e.Row.Cells(0).Text = dataItem("ColumnName").ToString()
        End If
    End Sub

#End Region

#Region "SPT TABLE"
    Private Sub BindSPTYear()
        Dim dt As New DataTable()

        Using con As New SqlConnection(connStr)
            Using cmd As New SqlCommand("
            SELECT DISTINCT [year] AS YearNo
            FROM vw_SPT_Total_ByLine_Year_Week
            ORDER BY [year] DESC
        ", con)
                Using da As New SqlDataAdapter(cmd)
                    da.Fill(dt)
                End Using
            End Using
        End Using

        ddlYearSPT.Items.Clear()
        ddlYearSPT.Items.Add(New ListItem("-- Select Year --", ""))

        ddlYearSPT.DataSource = dt
        ddlYearSPT.DataTextField = "YearNo"
        ddlYearSPT.DataValueField = "YearNo"
        ddlYearSPT.DataBind()
        ddlYearSPT.Items.Insert(0, New ListItem("-- Select Year --", ""))
    End Sub

    Protected Sub ddlYearSPT_SelectedIndexChanged(sender As Object, e As EventArgs)
        BindSPTWeeklyGrid()
        pnlSPT.Update()
    End Sub

    Private Sub BindSPTWeeklyGrid()
        If String.IsNullOrEmpty(ddlYearSPT.SelectedValue) Then
            gvSPT.DataSource = Nothing
            gvSPT.DataBind()
            Return
        End If

        Dim dt As New DataTable()
        Using conn As New SqlConnection(connStr)
            Using cmd As New SqlCommand("
            SELECT [line], [week], [TotalSPT]
            FROM vw_SPT_Total_ByLine_Year_Week
            WHERE [year] = @year
        ", conn)
                cmd.Parameters.AddWithValue("@year", ddlYearSPT.SelectedValue)
                Using da As New SqlDataAdapter(cmd)
                    da.Fill(dt)
                End Using
            End Using
        End Using

        If dt.Rows.Count = 0 Then
            ShowToast("error", "No data found for the selected year.")
            gvSPT.DataSource = Nothing
            gvSPT.DataBind()
            Return
        End If

        Dim pivoted As DataTable = PivotSPTWeekly(dt)
        gvSPT.DataSource = pivoted
        gvSPT.DataBind()
    End Sub

    Private Function PivotSPTWeekly(dt As DataTable) As DataTable
        Dim weeks = dt.AsEnumerable().Select(Function(r) r.Field(Of Integer)("week")).Distinct().OrderBy(Function(w) w).ToList()
        Dim result As New DataTable()
        result.Columns.Add("Line")
        For Each w In weeks
            result.Columns.Add(w.ToString(), GetType(String))
        Next

        Dim lines = dt.AsEnumerable().Select(Function(r) r.Field(Of String)("line")).Distinct().ToList()

        For Each line In lines
            Dim row = result.NewRow()
            row("Line") = line
            For Each week In weeks
                Dim value = dt.AsEnumerable().
                        Where(Function(r) r.Field(Of String)("line") = line AndAlso r.Field(Of Integer)("week") = week).
                        Select(Function(r) r.Field(Of Decimal)("TotalSPT")).
                        FirstOrDefault()
                row(week.ToString()) = If(value = 0, "0,00", value.ToString("0.00").Replace(".", ","))
            Next
            result.Rows.Add(row)
        Next

        ShowToast("success", $"Pivoted data contains {result.Rows.Count} rows.")
        Return result
    End Function

    Protected Sub gvSPT_RowDataBound(sender As Object, e As GridViewRowEventArgs)
        If e.Row.RowType = DataControlRowType.DataRow Then
            ' Example: Add custom logic for each row here
            ' Dim dataItem As DataRowView = CType(e.Row.DataItem, DataRowView)
            ' e.Row.Cells(0).Text = dataItem("ColumnName").ToString()
        End If
    End Sub


#End Region

#Region "UT TABLE"
    Private Sub BindUTYear()
        Dim dt As New DataTable()

        Using con As New SqlConnection(connStr)
            Using cmd As New SqlCommand("
                SELECT DISTINCT [year]
                FROM vw_UT_Total_ByLine
                ORDER BY [year] DESC
            ", con)

                Using da As New SqlDataAdapter(cmd)
                    da.Fill(dt)
                End Using
            End Using
        End Using

        ddlYearUT.Items.Clear()

        ddlYearUT.DataSource = dt
        ddlYearUT.DataTextField = "year"
        ddlYearUT.DataValueField = "year"
        ddlYearUT.DataBind()
        ddlYearUT.Items.Insert(0, New ListItem("-- Select Year --", ""))
    End Sub

    Protected Sub ddlYearUT_SelectedIndexChanged(sender As Object, e As EventArgs)
        BindUTWeeklyGrid()
        pnlUT.Update()
    End Sub

    Private Sub BindUTWeeklyGrid()
        If String.IsNullOrEmpty(ddlYearUT.SelectedValue) Then
            gvUT.DataSource = Nothing
            gvUT.DataBind()
            Return
        End If

        Dim dt As New DataTable()
        Using conn As New SqlConnection(connStr)
            Using cmd As New SqlCommand("
            SELECT [Line], [station], [state], [year], [week], [TotalUT]
            FROM vw_UT_Total_ByLine
            WHERE [year] = @year
        ", conn)
                cmd.Parameters.AddWithValue("@year", ddlYearUT.SelectedValue)
                Using da As New SqlDataAdapter(cmd)
                    da.Fill(dt)
                End Using
            End Using
        End Using

        If dt.Rows.Count = 0 Then
            ShowToast("error", "No data found for the selected year.")
            gvUT.DataSource = Nothing
            gvUT.DataBind()
            Return
        End If

        Dim pivoted As DataTable = PivotUTWeekly(dt)
        gvUT.DataSource = pivoted
        gvUT.DataBind()
    End Sub

    Private Function PivotUTWeekly(dt As DataTable) As DataTable

        ' === 1) Normalisasi + key tunggal yang benar-benar unik ===
        Dim clean = dt.AsEnumerable().
        Select(Function(r) New With {
            .Line = r.Field(Of String)("Line").Trim(),
            .Station = r.Field(Of String)("station").Trim(),
            .State = r.Field(Of String)("state").Trim(),
            .Week = Convert.ToInt32(r("week")),
            .TotalUT = Convert.ToDecimal(r("TotalUT")),
            .Key = (r.Field(Of String)("Line").Trim().ToUpper() & "|" &
                    r.Field(Of String)("station").Trim().ToUpper() & "|" &
                    r.Field(Of String)("state").Trim().ToUpper())
        }).ToList()

        ' === 2) Ambil week unik ===
        Dim weeks = clean.Select(Function(x) x.Week).Distinct().OrderBy(Function(w) w).ToList()

        ' === 3) Buat tabel pivot ===
        Dim result As New DataTable()
        result.Columns.Add("Line")
        result.Columns.Add("Station")
        result.Columns.Add("State")
        result.Columns.Add("TotalUT")

        For Each w In weeks
            result.Columns.Add(w.ToString(), GetType(String))
        Next

        ' === 4) Ambil kombinasi unik hanya dari KEY ===
        Dim combos = clean.
        GroupBy(Function(x) x.Key).
        Select(Function(g) New With {
            g.First().Key,
            g.First().Line,
            g.First().Station,
            g.First().State
        }).ToList()

        ' === 5) Generate pivot row — sekarang hanya 1 row per key ===
        For Each c In combos

            Dim row = result.NewRow()
            row("Line") = c.Line
            row("Station") = c.Station
            row("State") = c.State

            ' SUM semua minggu
            Dim totalUT = clean.
            Where(Function(x) x.Key = c.Key).
            Sum(Function(x) x.TotalUT)

            row("TotalUT") = totalUT.ToString("0.00").Replace(".", ",")

            For Each w In weeks

                Dim utWeek = clean.
                Where(Function(x) x.Key = c.Key AndAlso x.Week = w).
                Sum(Function(x) x.TotalUT)

                row(w.ToString()) = If(utWeek = 0D, "0,00", utWeek.ToString("0.00").Replace(".", ","))
            Next

            result.Rows.Add(row)
        Next

        ShowToast("success", $"Pivoted data contains {result.Rows.Count} rows.")
        Return result
    End Function

    Protected Sub gvUT_RowDataBound(sender As Object, e As GridViewRowEventArgs)
        If e.Row.RowType = DataControlRowType.DataRow Then
            ' Example: Add custom logic for each row here
            ' Dim dataItem As DataRowView = CType(e.Row.DataItem, DataRowView)
            ' e.Row.Cells(0).Text = dataItem("ColumnName").ToString()
        End If
    End Sub

#End Region

End Class