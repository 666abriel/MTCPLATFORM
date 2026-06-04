Imports System.Data.SqlClient
Imports System.Data
Imports System.Runtime.InteropServices

Public Class home
    Inherits System.Web.UI.Page
    Dim connStr As String = "Server=10.155.128.50; Database=DB_SOLDERING; User=automation; Password=Pass1234; TrustServerCertificate=True"

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("Username") Is Nothing Then
            Response.Redirect("~/Pages/Auth/login.aspx")
            Return
        End If

        If Not IsPostBack Then

            pnlFilter.Visible = True
            pnlGrid.Visible = False

            BindGrid()
        End If


    End Sub

#Region "Filter"
    Protected Sub ddlDatabase_SelectedIndexChanged(sender As Object, e As EventArgs)
        Try

            ClearBelow(DatabaseLevel:=True)

            If ddlDatabase.SelectedValue = "edit_robotsolder" Then
                FillTableRobotSolder()
            Else
                ' Database lain belum di-handle
                ddlTableDatabase.Enabled = False
                ddlLineName.Enabled = False
                ddlCavityID.Enabled = False
            End If
        Catch ex As Exception
        End Try
    End Sub

    Protected Sub ddlTable_SelectedIndexChanged(sender As Object, e As EventArgs)
        Try
            ClearBelow(TableLevel:=True)

            If String.IsNullOrEmpty(ddlTableDatabase.SelectedValue) Then
                ddlLineName.Enabled = False
                ddlCavityID.Enabled = False
                Exit Sub
            End If

            LoadLines()
        Catch ex As Exception

        End Try
    End Sub

    Protected Sub ddlLine_SelectedIndexChanged(sender As Object, e As EventArgs)
        Try
            ClearBelow(LineLevel:=True)

            If String.IsNullOrEmpty(ddlLineName.SelectedValue) Then
                ddlCavityID.Enabled = False
                Exit Sub
            End If

            LoadCavs(ddlLineName.SelectedValue)
        Catch ex As Exception

        End Try
    End Sub

    Private Sub FillTableRobotSolder()
        ddlTableDatabase.Items.Clear()
        ddlTableDatabase.Items.Add(New ListItem("-- Select Table --", ""))
        ddlTableDatabase.Items.Add(New ListItem("Material", "Material"))
        ddlTableDatabase.Items.Add(New ListItem("Reference", "Reference"))
        ddlTableDatabase.Enabled = True

        ddlLineName.Items.Clear()
        ddlLineName.Items.Add(New ListItem("-- Select Line --", ""))
        ddlLineName.Enabled = False

        ddlCavityID.Items.Clear()
        ddlCavityID.Items.Add(New ListItem("-- Select Cav --", ""))
        ddlCavityID.Enabled = False
    End Sub

    Private Function GetSqlTableName() As String
        ' Hanya dua pilihan tetap (aman dari injection karena bukan input bebas)
        Select Case ddlTableDatabase.SelectedValue
            Case "Material" : Return "[DB_SOLDERING].[dbo].[tbl_SubAssy]"
            Case "Reference" : Return "[DB_SOLDERING].[dbo].[tbl_Reference]"
            Case Else
                Throw New InvalidOperationException("Table not valid")
        End Select
    End Function

    Private Sub LoadLines()
        Dim tableName As String = GetSqlTableName()
        Dim sql As String = $"SELECT DISTINCT Line_Name FROM {tableName} ORDER BY Line_Name;"

        Using conn As New SqlConnection(connStr)
            Using cmd As New SqlCommand(sql, conn)
                conn.Open()
                Using rdr As SqlDataReader = cmd.ExecuteReader()
                    ddlLineName.Items.Clear()
                    ddlLineName.Items.Add(New ListItem("-- Select Line --", ""))
                    ddlLineName.Enabled = True

                    While rdr.Read()
                        Dim line As String = rdr("Line_Name").ToString()
                        ddlLineName.Items.Add(New ListItem(line, line))
                    End While
                End Using
            End Using
        End Using

        ddlLineName.Enabled = True
        ddlCavityID.Items.Clear()
        ddlCavityID.Items.Add(New ListItem("-- Select Cav --", ""))
        ddlCavityID.Enabled = False
    End Sub

    Private Sub LoadCavs(selectedLine As String)
        Dim tableName As String = GetSqlTableName()
        Dim sql As String = $"SELECT DISTINCT Robot_ID FROM {tableName} WHERE Line_Name=@Line ORDER BY Robot_ID;"

        Using conn As New SqlConnection(connStr)
            Using cmd As New SqlCommand(sql, conn)
                cmd.Parameters.Add("@Line", SqlDbType.VarChar, 50).Value = selectedLine
                conn.Open()
                Using rdr As SqlDataReader = cmd.ExecuteReader()
                    ddlCavityID.Items.Clear()
                    ddlCavityID.Items.Add(New ListItem("-- Select Cav --", ""))
                    ddlCavityID.Enabled = True

                    While rdr.Read()
                        Dim cav As String = rdr("Robot_ID").ToString()
                        ddlCavityID.Items.Add(New ListItem(cav, cav))
                    End While
                End Using
            End Using
        End Using

        ddlCavityID.Enabled = True
    End Sub

    Private Sub ClearBelow(Optional DatabaseLevel As Boolean = False,
                           Optional TableLevel As Boolean = False,
                           Optional LineLevel As Boolean = False)
        If DatabaseLevel Then
            ddlTableDatabase.Items.Clear()
            ddlTableDatabase.Items.Add(New ListItem("-- Select Table --", ""))
            ddlTableDatabase.Enabled = False
        End If

        If DatabaseLevel OrElse TableLevel Then
            ddlLineName.Items.Clear()
            ddlLineName.Items.Add(New ListItem("-- Select Line --", ""))
            ddlLineName.Enabled = False
        End If

        If DatabaseLevel OrElse TableLevel OrElse LineLevel Then
            ddlCavityID.Items.Clear()
            ddlCavityID.Items.Add(New ListItem("-- Select Cav --", ""))
            ddlCavityID.Enabled = False
        End If

    End Sub

    Protected Sub btnNext_Click(sender As Object, e As EventArgs)
        Dim database As String = ddlDatabase.SelectedValue
        Dim isValid As Boolean = False

        Select Case database
            Case "edit_robotsolder"
                isValid = (ddlLineName.SelectedValue <> "" AndAlso ddlCavityID.SelectedValue <> "")
        End Select

        If isValid Then
            ViewState("Database") = database
            ViewState("Table") = ddlTableDatabase.SelectedValue
            ViewState("Line") = ddlLineName.SelectedValue
            ViewState("Cavity") = ddlCavityID.SelectedValue

            showTable()
            pnlFilter.Visible = False
            pnlGrid.Visible = True
        Else
            ClientScript.RegisterStartupScript(Me.GetType(), "showToast", "showToast('error', 'Please select required filters!');", True)
        End If
    End Sub

#End Region

#Region "Show Table"
    Private Sub showTable()
        Try

            ' Bangun query sesuai pilihan
            Dim tableName As String = GetSqlTableName()
            ' Ambil kolom yg ingin ditampilkan—sesuaikan dengan kebutuhan UI kamu
            Dim baseSelect As String =
                $"SELECT * FROM {tableName} WHERE 1=1"

            Dim whereParts As New List(Of String)
            Dim parameters As New List(Of SqlParameter)

            ' Filter berdasarkan Line (opsional)
            If Not String.IsNullOrEmpty(ddlLineName.SelectedValue) Then
                whereParts.Add("AND Line_Name = @Line")
                parameters.Add(New SqlParameter("@Line", SqlDbType.VarChar, 50) With {.Value = ddlLineName.SelectedValue})
            End If

            ' Filter berdasarkan Cavity (opsional)
            If Not String.IsNullOrEmpty(ddlCavityID.SelectedValue) Then
                whereParts.Add("AND Robot_ID = @Robot_ID")
                parameters.Add(New SqlParameter("@Robot_ID", SqlDbType.VarChar, 50) With {.Value = ddlCavityID.SelectedValue})
            End If

            Dim sql As String = baseSelect & " " & String.Join(" ", whereParts) & " ORDER BY Line_Name, Robot_ID;"

            Dim dt As New DataTable()
            Using conn As New SqlConnection(connStr)
                Using cmd As New SqlCommand(sql, conn)
                    If parameters.Count > 0 Then
                        cmd.Parameters.AddRange(parameters.ToArray())
                    End If
                    Using da As New SqlDataAdapter(cmd)
                        da.Fill(dt)
                    End Using
                End Using
            End Using

            gvResult.DataSource = dt
            gvResult.DataBind()

        Catch ex As Exception
            ClientScript.RegisterStartupScript(Me.GetType(), "showToast", "showToast('error', 'Error when take the data!');", True)
        End Try
    End Sub

    Protected Sub btnBack_Click(sender As Object, e As EventArgs)
        pnlFilter.Visible = True
        pnlGrid.Visible = False
        pnlInstruction.Visible = True
    End Sub

    Private Sub BindGrid()
        Dim dt As New DataTable()

        ' Ambil state dari ViewState (sudah di-set saat Next)
        Dim database As String = TryCast(ViewState("Database"), String)
        Dim tableName As String = TryCast(ViewState("Table"), String)
        Dim lineVal As String = TryCast(ViewState("Line"), String)
        Dim cavityVal As String = TryCast(ViewState("Cavity"), String)

        If String.IsNullOrEmpty(database) OrElse String.IsNullOrEmpty(tableName) Then
            ' Belum ada pilihan / belum tekan Next
            gvResult.DataSource = Nothing
            gvResult.DataBind()
            Exit Sub
        End If

        ' === Build SELECT sesuai pola showTable() ===
        ' (Jika Anda punya daftar kolom spesifik, ganti SELECT * dengan kolom yang Anda butuhkan)
        Dim baseSelect As String = $"SELECT * FROM [{tableName}] WHERE 1=1 "

        Dim whereParts As New List(Of String)()
        Dim cmdParams As New List(Of SqlParameter)()

        ' Filter Line (opsional)
        If Not String.IsNullOrEmpty(lineVal) Then
            whereParts.Add(" Line_Name = @Line")
            cmdParams.Add(New SqlParameter("@Line", SqlDbType.VarChar, 50) With {.Value = lineVal})
        End If

        ' Filter Cavity/Robot (opsional)
        If Not String.IsNullOrEmpty(cavityVal) Then
            whereParts.Add("AND Robot_ID = @Robot_ID")
            cmdParams.Add(New SqlParameter("@Robot_ID", SqlDbType.VarChar, 50) With {.Value = cavityVal})
        End If

        Dim sql As String = baseSelect & " " & String.Join(" ", whereParts) & " ORDER BY Line_Name, Robot_ID;"

        ' === Eksekusi & bind ===
        Using con As New SqlConnection(connStr)
            Using cmd As New SqlCommand(sql, con)
                If cmdParams.Count > 0 Then cmd.Parameters.AddRange(cmdParams.ToArray())
                Using da As New SqlDataAdapter(cmd)
                    da.Fill(dt)
                End Using
            End Using
        End Using

        gvResult.DataSource = dt
        gvResult.DataBind()
    End Sub


#End Region





    Private Sub InsertReport(userID As String, parameterName As String, cavity As String, oldValue As String, newValue As String)
        Try
            Using conn As New SqlConnection(connStr)
                Dim nextID As Integer = 1
                Dim getIDQuery As String = "SELECT ISNULL(MAX(ID), 0) + 1 FROM [DB_SAKALA].[dbo].[tbl_report]"
                Dim getIDCmd As New SqlCommand(getIDQuery, conn)
                conn.Open()
                nextID = Convert.ToInt32(getIDCmd.ExecuteScalar())

                Dim query As String = "INSERT INTO [DB_SAKALA].[dbo].[tbl_report] " &
                                      "(ID, idUser, dateAt, Parametername, cavity, oldValue, newValue) " &
                                      "VALUES (@ID, @idUser, @dateAt, @Parametername, @cavity, @oldValue, @newValue)"

                Dim cmd As New SqlCommand(query, conn)
                cmd.Parameters.AddWithValue("@ID", nextID)
                cmd.Parameters.AddWithValue("@idUser", If(String.IsNullOrEmpty(userID), "unknown", userID))
                cmd.Parameters.AddWithValue("@dateAt", DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss.fff"))
                cmd.Parameters.AddWithValue("@Parametername", If(String.IsNullOrEmpty(parameterName), "", parameterName))
                cmd.Parameters.AddWithValue("@cavity", If(String.IsNullOrEmpty(cavity), "N/A", cavity))
                cmd.Parameters.AddWithValue("@oldValue", If(String.IsNullOrEmpty(oldValue), "", oldValue))
                cmd.Parameters.AddWithValue("@newValue", If(String.IsNullOrEmpty(newValue), "", newValue))

                cmd.ExecuteNonQuery()
            End Using
        Catch ex As Exception
        End Try
    End Sub


End Class