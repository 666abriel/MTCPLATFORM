Imports System
Imports System.Data
Imports System.Data.SqlClient
Imports System.Configuration
Imports System.Web.UI
Imports System.Web.UI.HtmlControls

Public Class trial
    Inherits System.Web.UI.Page


    Dim connStr As String = "Server=10.155.128.50; Database=DB_Drive1; User=automation; Password=Pass1234; TrustServerCertificate=True"


    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        If Not IsPostBack Then
            ' Bind daftar Floor di awal
            BindFloors()

            ' Kunci Line & Station Code
            ddlAddLine.Enabled = False
            ddlAddStationCode.Enabled = False
        Else
            ' Jika modal sebelumnya open (mis. setelah postback DDL / validasi),
            ' pulihkan class agar modal tetap terbuka.
            If hfModalOpen.Value = "1" Then
                modal.Attributes("class") = "modal open"
            End If
        End If

        ' Opsional: load grid di awal (atau panggil BindGrid dari tempat lain)
        If Not IsPostBack Then
            BindGrid()
        End If

    End Sub


    ' =================== LEVEL 1: FLOOR ===================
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
        ' Reset level bawah
        ClearDropDown(ddlAddLine, "-- Select Line --")
        ClearDropDown(ddlAddStationCode, "-- Select Station Code --")
        ddlAddStationCode.Enabled = False

        Dim valFloor As String = ddlAddFloor.SelectedValue
        If String.IsNullOrWhiteSpace(valFloor) Then
            ddlAddLine.Enabled = False
            Exit Sub
        End If

        ' Floor di DB bertipe NVARCHAR (sesuai screenshot), jadi gunakan NVARCHAR
        BindLines(valFloor.Trim())
        ddlAddLine.Enabled = True

        ' Pastikan modal open setelah postback
        ReopenModal()
    End Sub

    ' =================== LEVEL 2: LINE ===================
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

        ddlAddLine.Items.Clear()
        ddlAddLine.Items.Add(New ListItem("-- Select Line --", ""))
        ddlAddLine.DataSource = dt
        ddlAddLine.DataTextField = "Line"
        ddlAddLine.DataValueField = "Line"
        ddlAddLine.DataBind()
    End Sub

    Protected Sub ddlAddLine_SelectedIndexChanged(sender As Object, e As EventArgs)
        ' Reset station
        ClearDropDown(ddlAddStationCode, "-- Select Station Code --")

        Dim valLine As String = ddlAddLine.SelectedValue
        If String.IsNullOrWhiteSpace(valLine) Then
            ddlAddStationCode.Enabled = False
            Exit Sub
        End If

        BindStationCodes(valLine.Trim())
        ddlAddStationCode.Enabled = True

        ' Pastikan modal open setelah postback
        ReopenModal()
    End Sub

    ' =================== LEVEL 3: STATION CODE ===================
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

    ' =================== ADD: INSERT KE tbl_ISDList ===================
    Protected Sub btnAdd_Click(sender As Object, e As EventArgs)
        ' Validasi ASP.NET validator
        If Not Page.IsValid Then
            hfModalOpen.Value = "1"
            ReopenModal()
            Exit Sub
        End If

        ' Ambil nilai
        Dim floor As String = ddlAddFloor.SelectedValue.Trim()
        Dim line As String = ddlAddLine.SelectedValue.Trim()
        Dim stationCode As String = ddlAddStationCode.SelectedValue.Trim()
        Dim brand As String = txtBrand.Text.Trim()
        Dim model As String = txtModel.Text.Trim()
        Dim controller As String = txtController.Text.Trim()
        Dim serialNumber As String = txtSerialNumber.Text.Trim()
        Dim status As String = ddlStatus.SelectedValue

        ' Parse tanggal
        Dim lastCal As Object = DBNull.Value
        If Not String.IsNullOrWhiteSpace(txtLastCalibration.Text) Then
            Dim d As DateTime
            If DateTime.TryParse(txtLastCalibration.Text, d) Then
                lastCal = d.Date
            Else
                vsSummary.HeaderText = "Format tanggal Last Calibration tidak valid."
                hfModalOpen.Value = "1" : ReopenModal()
                Exit Sub
            End If
        End If

        Dim dueCal As DateTime
        If Not DateTime.TryParse(txtDueCalibration.Text, dueCal) Then
            vsSummary.HeaderText = "Format tanggal Due Calibration tidak valid."
            hfModalOpen.Value = "1" : ReopenModal()
            Exit Sub
        End If

        ' Guard tambahan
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
            vsSummary.HeaderText = "Periksa input berikut:"
            hfModalOpen.Value = "1" : ReopenModal()
            Exit Sub
        End If

        ' Insert
        Dim sql As String = "
            INSERT INTO [dbo].[tbl_ISDList]
                ([Floor], [Line], [Station_Code], [Brand], [Model],
                 [Serial_Number], [Controller], [Status],
                 [Last_Calibration], [Due_Calibration],
                 [CreatedAt], [UpdatedAt])
            VALUES
                (@Floor, @Line, @Station_Code, @Brand, @Model,
                 @Serial_Number, @Controller, @Status,
                 @Last_Calibration, @Due_Calibration,
                 @CreatedAt, @UpdatedAt);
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
                    cmd.Parameters.Add("@CreatedAt", SqlDbType.DateTime).Value = DateTime.Now
                    cmd.Parameters.Add("@UpdatedAt", SqlDbType.DateTime).Value = DateTime.Now

                    con.Open()
                    cmd.ExecuteNonQuery()
                End Using
            End Using

            ' Sukses: tutup modal, clear form, refresh grid
            hfModalOpen.Value = "0"
            CloseModalOnClient()
            ResetModalForm()
            BindGrid()

        Catch ex As Exception
            vsSummary.HeaderText = "Gagal menyimpan data: " & ex.Message
            hfModalOpen.Value = "1"
            ReopenModal()
        End Try
    End Sub

    ' =================== UTIL ===================
    Private Sub ClearDropDown(ddl As DropDownList, placeholderText As String)
        ddl.Items.Clear()
        ddl.Items.Add(New ListItem(placeholderText, ""))
    End Sub

    Private Sub ReopenModal()
        Dim js As String = "var m=document.getElementById('modal'); if(m){ m.classList.add('open'); }"
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "reopenModal", js, True)
    End Sub

    Private Sub CloseModalOnClient()
        Dim js As String = "var m=document.getElementById('modal'); if(m){ m.classList.remove('open'); }"
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "closeModal", js, True)
    End Sub

    Private Sub ResetModalForm()
        ' Kosongkan semua kontrol server
        ddlAddFloor.SelectedIndex = 0
        ddlAddLine.SelectedIndex = 0
        ddlAddLine.Enabled = False
        ddlAddStationCode.SelectedIndex = 0
        ddlAddStationCode.Enabled = False
        txtBrand.Text = ""
        txtModel.Text = ""
        txtController.Text = ""
        txtSerialNumber.Text = ""
        txtLastCalibration.Text = ""
        txtDueCalibration.Text = ""
        ddlStatus.SelectedIndex = 0
    End Sub

    Private Sub BindGrid()
        Dim dt As New DataTable()
        Using con As New SqlConnection(connStr)
            Using cmd As New SqlCommand("
                SELECT [ID], [Floor], [Line], [Station_Code], [Brand], [Model],
                       [Serial_Number], [Controller], [Status],
                       [Last_Calibration], [Due_Calibration], [CreatedAt], [UpdatedAt]
                FROM [dbo].[tbl_ISDList]
                ORDER BY [Line], [Serial_Number];", con)
                Using da As New SqlDataAdapter(cmd)
                    da.Fill(dt)
                End Using
            End Using
        End Using
        gvISD.DataSource = dt
        gvISD.DataBind()
    End Sub

End Class