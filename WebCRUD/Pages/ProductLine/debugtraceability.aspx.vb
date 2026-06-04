Imports System.Data
Imports System.Data.SqlClient
Imports System.Configuration

Public Class debugtraceability
    Inherits System.Web.UI.Page
    Dim connStr As String = "Server=10.155.128.50; Database=DEBUG_DRIVE; User=automation; Password=Pass1234; TrustServerCertificate=True"

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("Username") Is Nothing Then
            Response.Redirect("~/Pages/Auth/login.aspx")
            Return
        End If

        If Not IsPostBack Then

            ' --- PAGES ---
            SetStep("traceability")

            ' --- TRACEABILITY ---
            pnlTraceabilitySeach.Visible = False

            ' --- ROUTING ---
            LoadRoutingGrid()

        End If

    End Sub

#Region "SELECTION"

    Private Sub SetStep(stepb As String)
        pnlTraceability.Visible = (stepb = "traceability")
        pnlStation.Visible = (stepb = "station")
        pnlRouting.Visible = (stepb = "routing")

        pnlTraceability.Update()
        pnlStation.Update()
        pnlRouting.Update()

        ' reset class
        btnTraceabilityPnl.CssClass = "step-btn inactive"
        btnStationPnl.CssClass = "step-btn inactive"
        btnRoutingPnl.CssClass = "step-btn inactive"

        If stepb = "traceability" Then btnTraceabilityPnl.CssClass = "step-btn active"
        If stepb = "station" Then btnStationPnl.CssClass = "step-btn active"
        If stepb = "routing" Then btnRoutingPnl.CssClass = "step-btn active"

    End Sub

    Protected Sub btnTraceabilityPnl_Click(sender As Object, e As EventArgs)
        SetStep("traceability")
    End Sub

    Protected Sub btnStationPnl_Click(sender As Object, e As EventArgs)
        SetStep("station")

        BindStation()
    End Sub

    Protected Sub btnRoutingPnl_Click(sender As Object, e As EventArgs)
        SetStep("routing")
    End Sub

#End Region

#Region "TRACEABILITY"

    Private Sub BindTraceability(psn As String)
        ' Aman jika psn kosong
        psn = psn.Trim()
        If String.IsNullOrWhiteSpace(psn) Then
            gvTraceability.DataSource = Nothing
            gvTraceability.DataBind()
            pnlTraceabilitySeach.Visible = False
            lblResultInfo.Text = ""
            pnlTraceability.Update()
            Return
        End If

        Try
            Using con As New SqlConnection(connStr)
                Using cmd As New SqlCommand("
                SELECT TOP 1000
                    s.serial_number,
                    s.[reference],
                    s.station_number,
                    ISNULL(st1.station_description, '-') AS station_description,
                    s.[next_to],
                    s.[stat],
                    s.[failure],
                    s.[created],
                    COALESCE(rn1.routing_number, st1.st_routing_number) AS routing_number
                FROM [DEBUG_DRIVE].[dbo].[tbl_station_strans] AS s
                -- Ambil 1 routing_number pasti untuk reference (hindari duplikasi)
                OUTER APPLY (
                    SELECT TOP 1 rn.routing_number
                    FROM [DEBUG_DRIVE].[dbo].[tbl_routing_number] rn
                    WHERE RTRIM(LTRIM(rn.ref_name)) = RTRIM(LTRIM(s.[reference]))
                    ORDER BY rn.routing_number DESC
                ) rn1
                -- Ambil 1 deskripsi station yang paling relevan (prioritaskan routing yg sama)
                OUTER APPLY (
                    SELECT TOP 1 
                           st.station_description,
                           st.routing_number AS st_routing_number
                    FROM [DEBUG_DRIVE].[dbo].[tbl_station] st
                    WHERE st.station_number = s.station_number
                    ORDER BY 
                        CASE 
                            WHEN rn1.routing_number IS NOT NULL 
                                 AND st.routing_number = rn1.routing_number THEN 0 
                            ELSE 1 
                        END,
                        st.station_description ASC
                ) st1
                WHERE s.serial_number = @psn
                ORDER BY s.[created] DESC;
            ", con)
                    cmd.Parameters.Add("@psn", SqlDbType.VarChar, 100).Value = psn

                    Dim dt As New DataTable()
                    Using da As New SqlDataAdapter(cmd)
                        da.Fill(dt)
                    End Using

                    gvTraceability.DataSource = dt
                    gvTraceability.DataBind()

                    ' Panel hasil hanya tampil jika ada data
                    pnlTraceabilitySeach.Visible = (dt.Rows.Count > 0)

                    If dt.Rows.Count > 0 Then
                        lblResultInfo.Text = $"Show {dt.Rows.Count} record for PSN: <b>{Server.HtmlEncode(psn)}</b>"
                        ' Optional toast
                        'ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastOk", "showToast('success','PSN found!.');", True)
                    Else
                        lblResultInfo.Text = $"Tidak ada data untuk PSN: <b>{Server.HtmlEncode(psn)}</b>"
                        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastNo", "showToast('error','PSN not found!');", True)
                    End If
                End Using
            End Using
        Catch ex As Exception
            gvTraceability.DataSource = Nothing
            gvTraceability.DataBind()
            pnlTraceabilitySeach.Visible = False
            lblResultInfo.Text = ""
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastErr", $"showToast('error','Fail to load data: {ex.Message.Replace("'", "\'")}');", True)
        Finally
            ' Pastikan UpdatePanel refresh
            pnlTraceability.Update()
        End Try
    End Sub

    Protected Sub btnSearchPSN_Click(sender As Object, e As EventArgs)
        Dim psn As String = txtSearchPSN.Text.Trim()

        If String.IsNullOrWhiteSpace(psn) Then
            ' Belum mengisi PSN -> sembunyikan panel
            gvTraceability.DataSource = Nothing
            gvTraceability.DataBind()
            pnlTraceabilitySeach.Visible = False
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastInfo", "showToast('error','Please fill the PSN first.');", True)
            pnlTraceability.Update()
            Return
        End If

        Try
            BindTraceability(psn)
        Catch ex As Exception
            pnlTraceabilitySeach.Visible = False
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastErr", $"showToast('error','Fail to load data: {ex.Message.Replace("'", "\'")}');", True)
        Finally
            pnlTraceability.Update()
        End Try
    End Sub

    Protected Sub btnClearPSN_Click(sender As Object, e As EventArgs)
        txtSearchPSN.Text = ""
        gvTraceability.DataSource = Nothing
        gvTraceability.DataBind()
        pnlTraceabilitySeach.Visible = False
        lblResultInfo.Text = ""
        pnlTraceability.Update()
    End Sub

    Protected Sub gvTraceability_RowDataBound(sender As Object, e As GridViewRowEventArgs)
        If e.Row.RowType = DataControlRowType.DataRow Then
            Dim isEdit As Boolean = (e.Row.RowState And DataControlRowState.Edit) <> 0

            Dim btnEdit = TryCast(e.Row.FindControl("btnEdit"), Button)
            Dim btnUpdate = TryCast(e.Row.FindControl("btnUpdate"), LinkButton)
            Dim btnCancel = TryCast(e.Row.FindControl("btnCancel"), LinkButton)

            If btnEdit IsNot Nothing Then btnEdit.Visible = IsAdmin Or IsEng
            If btnUpdate IsNot Nothing Then btnUpdate.Visible = IsAdmin Or IsEng
            If btnCancel IsNot Nothing Then btnCancel.Visible = IsAdmin Or IsEng
        End If
    End Sub

    Protected Sub gvTraceability_RowEditing(sender As Object, e As GridViewEditEventArgs)
        If Not IsAdmin Or Not IsEng Then
            e.Cancel = True
            Exit Sub
        End If

        gvTraceability.EditIndex = e.NewEditIndex
        BindTraceability(txtSearchPSN.Text.Trim())
    End Sub

    Protected Sub gvTraceability_RowCancelingEdit(sender As Object, e As GridViewCancelEditEventArgs)
        gvTraceability.EditIndex = -1
        BindTraceability(txtSearchPSN.Text.Trim())
    End Sub

    Protected Sub gvTraceability_RowUpdating(sender As Object, e As GridViewUpdateEventArgs)
        If Not IsAdmin Or Not IsEng Then
            e.Cancel = True
            Exit Sub
        End If

        Dim row As GridViewRow = gvTraceability.Rows(e.RowIndex)

        ' Key lama
        Dim keySerial As String = gvTraceability.DataKeys(e.RowIndex)("serial_number").ToString()
        Dim keyStation As String = gvTraceability.DataKeys(e.RowIndex)("station_number").ToString()
        Dim keyCreated As DateTime = gvTraceability.DataKeys(e.RowIndex)("created")

        ' Nilai baru
        'Dim newSerial = CType(row.FindControl("txtSerial"), TextBox).Text.Trim()
        Dim newRef = CType(row.FindControl("txtRef"), TextBox).Text.Trim()
        Dim newStation = CType(row.FindControl("txtStation"), TextBox).Text.Trim()
        Dim newNextTo = CType(row.FindControl("txtNextTo"), TextBox).Text.Trim()
        Dim newStat = CType(row.FindControl("ddlStat"), DropDownList).SelectedValue
        Dim newFailure = CType(row.FindControl("txtFailure"), TextBox).Text.Trim()

        Dim newCreated As DateTime
        DateTime.TryParse(CType(row.FindControl("txtCreated"), TextBox).Text.Trim(), newCreated)

        If newStat = "PASS" Then newFailure = ""

        Using con As New SqlConnection(connStr)
            Using cmd As New SqlCommand("
            UPDATE TOP (1) tbl_station_strans
               SET reference     = @r,
                   station_number = @st,
                   next_to = @n,
                   stat = @stat,
                   failure = NULLIF(@fail,''),
                   created = @c
             WHERE serial_number = @ks
               AND station_number = @kst
               AND created = @kc
        ", con)

                'cmd.Parameters.AddWithValue("@s", newSerial)
                cmd.Parameters.AddWithValue("@r", newRef)
                cmd.Parameters.AddWithValue("@st", newStation)
                cmd.Parameters.AddWithValue("@n", newNextTo)
                cmd.Parameters.AddWithValue("@stat", newStat)
                cmd.Parameters.AddWithValue("@fail", newFailure)
                cmd.Parameters.AddWithValue("@c", newCreated)

                cmd.Parameters.AddWithValue("@ks", keySerial)
                cmd.Parameters.AddWithValue("@kst", keyStation)
                cmd.Parameters.AddWithValue("@kc", keyCreated)

                con.Open()
                cmd.ExecuteNonQuery()
            End Using
        End Using

        gvTraceability.EditIndex = -1
        BindTraceability(txtSearchPSN.Text.Trim())
    End Sub

    Protected Sub gvTraceability_RowCommand(sender As Object, e As GridViewCommandEventArgs)
        If e.CommandName = "DeleteRow" Then
            Dim data = e.CommandArgument.ToString().Split("|"c)
            Dim serial = data(0)
            Dim station = data(1)
            Dim created = DateTime.Parse(data(2))

            Using con As New SqlConnection(connStr)
                Using cmd As New SqlCommand("
                DELETE TOP (1)
                FROM tbl_station_strans
                WHERE serial_number=@s AND station_number=@st AND created=@c
            ", con)
                    cmd.Parameters.AddWithValue("@s", serial)
                    cmd.Parameters.AddWithValue("@st", station)
                    cmd.Parameters.AddWithValue("@c", created)

                    con.Open()
                    cmd.ExecuteNonQuery()
                End Using
            End Using

            BindTraceability(txtSearchPSN.Text.Trim())
        End If
    End Sub

    Protected Sub gvTraceability_PreRender(sender As Object, e As EventArgs)
        If gvTraceability.HeaderRow IsNot Nothing Then
            gvTraceability.HeaderRow.TableSection = TableRowSection.TableHeader
        End If
    End Sub

    Private Sub DeleteRow(serial As String, station As String, created As DateTime)
        Using con As New SqlConnection(connStr)
            Using cmd As New SqlCommand("
            DELETE TOP (1)
            FROM tbl_station_strans
            WHERE serial_number = @s
              AND station_number = @st
              AND created = @c
        ", con)

                cmd.Parameters.AddWithValue("@s", serial)
                cmd.Parameters.AddWithValue("@st", station)
                cmd.Parameters.AddWithValue("@c", created)

                con.Open()
                cmd.ExecuteNonQuery()
            End Using
        End Using
    End Sub

    Private ReadOnly Property IsAdmin As Boolean
        Get
            Return Session("Role") IsNot Nothing AndAlso
               Session("Role").ToString().ToLower().Contains("admin")
        End Get
    End Property

    Private ReadOnly Property IsEng As Boolean
        Get
            Return Session("Role") IsNot Nothing AndAlso
               Session("Role").ToString().ToLower().Contains("engineer")
        End Get
    End Property
#End Region

#Region "STATION"

    Private Sub BindStation(Optional filterBy As String = "", Optional filterValue As String = "")
        Using con As New SqlConnection(connStr)
            Dim sql As String = "
                ;WITH r1 AS (
                    SELECT
                        station_group,
                        routing_number,
                        pass_group = MIN(pass_group)   -- pilih salah satu secara deterministik
                    FROM [DEBUG_DRIVE].[dbo].[tbl_routing]
                    GROUP BY station_group, routing_number
                )
                SELECT
                    s.station_number,
                    s.station_description,
                    s.station_group,
                    r1.pass_group,                                        -- dari hasil agregasi
                    ISNULL(ps.pass_station, '-') AS pass_station,         -- representatif pass station
                    s.group_description,
                    s.routing_number,
                    s.debug_routing
                FROM [DEBUG_DRIVE].[dbo].[tbl_station] s
                LEFT JOIN r1
                  ON r1.station_group  = s.station_group
                 AND r1.routing_number = s.routing_number

                OUTER APPLY (
                    SELECT TOP 1 
                           CAST(st2.station_number AS varchar(50)) + ' - ' + st2.station_description AS pass_station
                    FROM [DEBUG_DRIVE].[dbo].[tbl_station] st2
                    WHERE st2.station_group  = r1.pass_group
                      AND st2.routing_number = s.routing_number
                    ORDER BY st2.station_number
                ) ps

                /**where**/
                ORDER BY s.station_number;"

            Dim whereSql As String = ""
            filterBy = filterBy.Trim().ToLowerInvariant()
            filterValue = filterValue.Trim()

            If Not String.IsNullOrWhiteSpace(filterValue) Then
                Select Case filterBy
                    Case "station_number"
                        whereSql = "WHERE CAST(s.station_number AS varchar(50)) LIKE @v + '%'"
                    Case "station_group"
                        whereSql = "WHERE CAST(s.station_group AS varchar(50)) LIKE @v + '%'"
                    Case "routing_number"
                        whereSql = "WHERE CAST(s.routing_number AS varchar(50)) LIKE @v + '%'"
                    Case Else
                        whereSql = "WHERE CAST(s.station_number AS varchar(50)) LIKE @v + '%'"
                End Select
            End If

            sql = sql.Replace("/**where**/", whereSql)

            Using cmd As New SqlCommand(sql, con)
                If Not String.IsNullOrWhiteSpace(filterValue) Then
                    cmd.Parameters.Add("@v", SqlDbType.VarChar, 50).Value = filterValue
                End If

                Dim dt As New DataTable()
                Using da As New SqlDataAdapter(cmd)
                    da.Fill(dt)
                End Using

                gvStation.DataSource = dt
                gvStation.DataBind()

            End Using
        End Using

        pnlStation.Update()
    End Sub

    Protected Sub btnSearchStation_Click(sender As Object, e As EventArgs)
        Dim by As String = If(ddlStationFilterBy.SelectedValue, "station_number")
        Dim val As String = txtSearchStation.Text.Trim()
        gvStation.PageIndex = 0
        BindStation(by, val)
    End Sub

    Protected Sub btnClearStation_Click(sender As Object, e As EventArgs)
        'ddlStationFilterBy.SelectedValue = "station_number"
        txtSearchStation.Text = ""
        gvStation.PageIndex = 0
        BindStation()
    End Sub

    Protected Sub gvStation_PageIndexChanging(sender As Object, e As GridViewPageEventArgs)
        gvStation.PageIndex = e.NewPageIndex
        Dim by As String = If(ddlStationFilterBy.SelectedValue, "station_number")
        Dim val As String = txtSearchStation.Text.Trim()
        BindStation(by, val)
    End Sub

    Protected Sub gvStation_PreRender(sender As Object, e As EventArgs)
        If gvStation.HeaderRow IsNot Nothing Then
            gvStation.HeaderRow.TableSection = TableRowSection.TableHeader
        End If
    End Sub

#End Region

#Region "ROUTING"

    Private Sub LoadRoutingGrid()
        Dim sql As String = "
            SELECT product_id, ref_name, routing_number
            FROM tbl_routing_number
            ORDER BY product_id
        "

        Using conn As New SqlConnection(connStr)
            Using cmd As New SqlCommand(sql, conn)
                Dim dt As New DataTable()
                Dim da As New SqlDataAdapter(cmd)
                da.Fill(dt)

                gvRouting.DataSource = dt
                gvRouting.DataBind()
            End Using
        End Using
    End Sub

    Protected Sub btnSearchRouting_Click(sender As Object, e As EventArgs)

        Dim sql As String = "
            SELECT product_id, ref_name, routing_number
            FROM tbl_routing_number
            WHERE 1 = 1
        "

        Using conn As New SqlConnection(connStr)
            Using cmd As New SqlCommand()

                cmd.Connection = conn

                If ddlSearchBy.SelectedValue = "productid" AndAlso txtProductID.Text.Trim <> "" Then
                    sql &= " AND product_id LIKE @pid"
                    cmd.Parameters.AddWithValue("@pid", "%" & txtProductID.Text.Trim & "%")
                End If

                If ddlSearchBy.SelectedValue = "reference" AndAlso txtReference.Text.Trim <> "" Then
                    sql &= " AND ref_name LIKE @ref"
                    cmd.Parameters.AddWithValue("@ref", "%" & txtReference.Text.Trim & "%")
                End If

                cmd.CommandText = sql

                Dim dt As New DataTable()
                Dim da As New SqlDataAdapter(cmd)
                da.Fill(dt)

                gvRouting.DataSource = dt
                gvRouting.DataBind()
            End Using
        End Using

    End Sub

    Protected Sub btnClearRouting_Click(sender As Object, e As EventArgs)
        txtProductID.Text = ""
        txtReference.Text = ""
        wrapPID.Visible = False
        wrapRef.Visible = True
        ddlSearchBy.SelectedValue = "reference"
        LoadRoutingGrid()
    End Sub

    Protected Sub btnAdd_Click(sender As Object, e As EventArgs)
        If Not Page.IsValid Then Exit Sub

        Using conn As New SqlConnection(connStr)
            Using cmd As New SqlCommand("
                INSERT INTO tbl_routing_number (product_id, ref_name, routing_number)
                VALUES (@pid, @ref, @rout)
            ", conn)

                cmd.Parameters.AddWithValue("@pid", txtAddProductID.Text.Trim)
                cmd.Parameters.AddWithValue("@ref", txtAddReference.Text.Trim)
                cmd.Parameters.AddWithValue("@rout", txtAddRouting.Text.Trim)

                conn.Open()
                cmd.ExecuteNonQuery()
            End Using
        End Using

        ' Clear input
        txtAddProductID.Text = ""
        txtAddReference.Text = ""
        txtAddRouting.Text = ""

        LoadRoutingGrid()

        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "closeModal", "closeAddModal(); showToast('success','Routing added.');", True)
    End Sub

    Protected Sub ddlSearchBy_SelectedIndexChanged(sender As Object, e As EventArgs)

        If ddlSearchBy.SelectedValue = "productid" Then
            wrapPID.Visible = True
            wrapRef.Visible = False
        Else
            wrapPID.Visible = False
            wrapRef.Visible = True
        End If

    End Sub

    Protected Sub gvRouting_PageIndexChanging(sender As Object, e As GridViewPageEventArgs)
        gvRouting.PageIndex = e.NewPageIndex
        LoadRoutingGrid()
    End Sub

    Protected Sub gvRouting_RowEditing(sender As Object, e As GridViewEditEventArgs)
        gvRouting.EditIndex = e.NewEditIndex
        LoadRoutingGrid()
    End Sub

    Protected Sub gvRouting_RowCancelingEdit(sender As Object, e As GridViewCancelEditEventArgs)
        gvRouting.EditIndex = -1
        LoadRoutingGrid()
    End Sub

    Protected Sub gvRouting_RowUpdating(sender As Object, e As GridViewUpdateEventArgs)

        Dim originalPID As String = gvRouting.DataKeys(e.RowIndex).Value.ToString()

        Dim txtPID As TextBox = CType(gvRouting.Rows(e.RowIndex).FindControl("txtProductID"), TextBox)
        Dim txtRef As TextBox = CType(gvRouting.Rows(e.RowIndex).FindControl("txtReference"), TextBox)
        Dim txtRouting As TextBox = CType(gvRouting.Rows(e.RowIndex).FindControl("txtRouting"), TextBox)

        Dim sql As String = "
            UPDATE tbl_routing_number
            SET product_id = @newPID,
                ref_name = @ref,
                routing_number = @rout
            WHERE id = @oldPID
        "

        Using conn As New SqlConnection(connStr)
            Using cmd As New SqlCommand(sql, conn)
                cmd.Parameters.AddWithValue("@newPID", txtPID.Text.Trim)
                cmd.Parameters.AddWithValue("@ref", txtRef.Text.Trim)
                cmd.Parameters.AddWithValue("@rout", txtRouting.Text.Trim)
                cmd.Parameters.AddWithValue("@oldPID", originalPID)

                conn.Open()
                cmd.ExecuteNonQuery()
            End Using
        End Using

        gvRouting.EditIndex = -1
        LoadRoutingGrid()

    End Sub

    Protected Sub gvRouting_RowDeleting(sender As Object, e As GridViewDeleteEventArgs)

        Dim pid As String = gvRouting.DataKeys(e.RowIndex).Value.ToString()

        Dim sql As String = "
            DELETE FROM tbl_routing_number WHERE product_id = @pid
        "

        Using conn As New SqlConnection(connStr)
            Using cmd As New SqlCommand(sql, conn)
                cmd.Parameters.AddWithValue("@pid", pid)
                conn.Open()
                cmd.ExecuteNonQuery()
            End Using
        End Using

        LoadRoutingGrid()

    End Sub

    Protected Sub gvRouting_RowDataBound(sender As Object, e As GridViewRowEventArgs)
        If e.Row.RowType = DataControlRowType.DataRow Then
            Dim btnDel As Button = TryCast(e.Row.FindControl("btnDeleteRouting"), Button)
            If btnDel IsNot Nothing Then
                btnDel.Visible = IsAdmin()
            End If
        End If
    End Sub

    Protected Sub gvRouting_PreRender(sender As Object, e As EventArgs)
        If gvRouting.HeaderRow IsNot Nothing Then
            gvRouting.HeaderRow.TableSection = TableRowSection.TableHeader
        End If
    End Sub


#End Region


End Class