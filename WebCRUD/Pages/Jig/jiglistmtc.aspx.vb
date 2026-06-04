Imports System.Data
Imports System.Data.SqlClient
Imports System.Configuration

Public Class jiglistmtc
    Inherits System.Web.UI.Page
    Dim connStr As String = "Server=10.155.128.50; Database=DB_Drive1; User=automation; Password=Pass1234; TrustServerCertificate=True"
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("Username") Is Nothing Then
            Response.Redirect("~/Pages/Auth/login.aspx")
            Return
        End If

        If Not IsPostBack Then

            ' --- PAGES ---
            SetStep("")

            ' --- STATUS ---
            ' --- FILTER JIG LIST 
            BindFilterFloors()
            BindFilterLines(Nothing)
            ' --- SHOW TABLE JIG LIST 
            BindGridFilter(Nothing, Nothing)

            ' --- HISTORY GRID ---
            InitHistoryGrid()

        End If
    End Sub

#Region "HISTORY"

    ' --- Bind data ke GridView History ---
    Private Sub BindHistoryGrid(Optional jigNo As String = Nothing,
                            Optional sortExpression As String = "history_id",
                            Optional sortDirection As String = "DESC")

        Dim dt As New DataTable()

        Dim sql As String = "
        SELECT 
            history_id,
            jig_number,
            checkout_op,
            checkout_opname,
            checkin_mtc,
            checkin_mtcname,
            aging_op_to_mtc,
            checkout_mtc,
            checkout_mtcname,
            checkin_op,
            checkin_opname,
            aging_mtc_to_op
        FROM dbo.tbl_JigHistory
        WHERE (@jn IS NULL OR LTRIM(RTRIM(jig_number)) = @jn)
        ORDER BY " & sortExpression & " " & sortDirection

        Using con As New SqlConnection(connStr)
            Using cmd As New SqlCommand(sql, con)
                If String.IsNullOrWhiteSpace(jigNo) Then
                    cmd.Parameters.Add("@jn", SqlDbType.NVarChar).Value = DBNull.Value
                Else
                    cmd.Parameters.Add("@jn", SqlDbType.NVarChar, 100).Value = jigNo.Trim()
                End If

                Using da As New SqlDataAdapter(cmd)
                    da.Fill(dt)
                End Using
            End Using
        End Using

        gvHistory.DataSource = dt
        gvHistory.DataBind()
    End Sub

    ' --- Inisialisasi default saat pertama kali halaman dibuka ---
    Private Sub InitHistoryGrid()
        ViewState("HistorySortExpression") = "history_id"
        ViewState("HistorySortDirection") = "DESC"
        BindHistoryGrid(Nothing, "history_id", "DESC")
    End Sub

    ' --- Tombol Search (Filter per Jig Number) ---
    Protected Sub btnFilterHistory_Click(sender As Object, e As EventArgs)
        Dim jn As String = If(txtFilterJigNumber IsNot Nothing, txtFilterJigNumber.Text.Trim(), Nothing)
        Dim sortExpr = If(ViewState("HistorySortExpression"), "history_id").ToString()
        Dim sortDir = If(ViewState("HistorySortDirection"), "DESC").ToString()
        BindHistoryGrid(If(String.IsNullOrWhiteSpace(jn), Nothing, jn), sortExpr, sortDir)
    End Sub

    ' --- Tombol Clear Filter ---
    Protected Sub btnClearFilterHistory_Click(sender As Object, e As EventArgs)
        If txtFilterJigNumber IsNot Nothing Then txtFilterJigNumber.Text = ""
        InitHistoryGrid()
    End Sub

    ' --- Paging GridView ---
    Protected Sub gvHistory_PageIndexChanging(sender As Object, e As GridViewPageEventArgs)
        gvHistory.PageIndex = e.NewPageIndex
        Dim jn As String = If(txtFilterJigNumber IsNot Nothing, txtFilterJigNumber.Text.Trim(), Nothing)
        Dim sortExpr = If(ViewState("HistorySortExpression"), "history_id").ToString()
        Dim sortDir = If(ViewState("HistorySortDirection"), "DESC").ToString()
        BindHistoryGrid(If(String.IsNullOrWhiteSpace(jn), Nothing, jn), sortExpr, sortDir)
    End Sub

    ' --- Sorting GridView ---
    Protected Sub gvHistory_Sorting(sender As Object, e As GridViewSortEventArgs)
        Dim currentExpr = If(ViewState("HistorySortExpression"), "history_id").ToString()
        Dim currentDir = If(ViewState("HistorySortDirection"), "DESC").ToString()

        Dim newExpr = e.SortExpression
        Dim newDir As String = "ASC"
        If currentExpr = newExpr AndAlso currentDir = "ASC" Then
            newDir = "DESC"
        End If

        ViewState("HistorySortExpression") = newExpr
        ViewState("HistorySortDirection") = newDir

        Dim jn As String = If(txtFilterJigNumber IsNot Nothing, txtFilterJigNumber.Text.Trim(), Nothing)
        BindHistoryGrid(If(String.IsNullOrWhiteSpace(jn), Nothing, jn), newExpr, newDir)
    End Sub

#End Region

#Region "SELECTION"

    Private Sub SetStep(stepb As String)
        pnlCheckIn.Visible = (stepb = "checkin")
        pnlCheckOut.Visible = (stepb = "checkout")
        pnlHistory.Visible = (stepb = "history")
        pnlStatus.Visible = (stepb = "status")

        'pnlCheckIn.Update()
        'pnlCheckOut.Update()

        ' reset class
        btnStepCheckIn.CssClass = "step-btn inactive"
        btnStepCheckOut.CssClass = "step-btn inactive"
        btnStepHistory.CssClass = "step-btn inactive"
        btnStepStatus.CssClass = "step-btn inactive"

        If stepb = "checkin" Then btnStepCheckIn.CssClass = "step-btn active"
        If stepb = "checkout" Then btnStepCheckIn.CssClass = "step-btn active"
        If stepb = "history" Then btnStepHistory.CssClass = "step-btn active"
        If stepb = "status" Then btnStepStatus.CssClass = "step-btn active"

    End Sub

    Protected Sub btnStepCheckIn_Click(sender As Object, e As EventArgs)
        SetStep("checkin")
    End Sub

    Protected Sub btnStepCheckOut_Click(sender As Object, e As EventArgs)
        SetStep("checkout")
    End Sub

    Protected Sub btnStepStatus_Click(sender As Object, e As EventArgs)
        SetStep("status")
        ' --- FILTER JIG LIST 
        BindFilterFloors()
        BindFilterLines(Nothing)
        ' --- SHOW TABLE JIG LIST 
        BindGridFilter(Nothing, Nothing)
    End Sub

    Protected Sub btnStepHistory_Click(sender As Object, e As EventArgs)
        SetStep("history")
        InitHistoryGrid()
    End Sub

#End Region

#Region "CHECK IN MTC"
    Protected Sub btnSubmitJigCheckIn_Click(sender As Object, e As EventArgs)
        Dim jn As String = txtJigCheckIn.Text.Trim()
        Dim mtcName As String = TryCast(Session("Username"), String)
        If String.IsNullOrWhiteSpace(mtcName) Then mtcName = "MTC-USER"

        If String.IsNullOrWhiteSpace(jn) Then
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastErr",
        "showToast('error','Please input Jig Number');", True)
            Exit Sub
        End If

        Try
            Using con As New SqlConnection(connStr)
                con.Open()
                Using tr As SqlTransaction = con.BeginTransaction()

                    '=== 1) AMBIL ROW TERAKHIR UNTUK CEK STATUS FLOW ===
                    Dim lastFlowId As Guid = Nothing
                    Dim lastCheckoutOP As DateTime? = Nothing
                    Dim lastCheckinMTC As DateTime? = Nothing

                    Using cmd As New SqlCommand("
                    SELECT TOP 1 flow_id, checkout_op, checkin_mtc
                    FROM tbl_JigHistory
                    WHERE jig_number = @jn
                    ORDER BY history_id DESC
                ", con, tr)
                        cmd.Parameters.Add("@jn", SqlDbType.NVarChar).Value = jn

                        Using rd = cmd.ExecuteReader()
                            If rd.Read() Then
                                lastFlowId = Guid.Parse(rd("flow_id").ToString())
                                If Not IsDBNull(rd("checkout_op")) Then lastCheckoutOP = Convert.ToDateTime(rd("checkout_op"))
                                If Not IsDBNull(rd("checkin_mtc")) Then lastCheckinMTC = Convert.ToDateTime(rd("checkin_mtc"))
                            Else
                                ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastNoFlow",
                            "showToast('error','No Checkout OP found. Start flow first!');", True)
                                tr.Rollback()
                                Exit Sub
                            End If
                        End Using
                    End Using

                    '=== 2) INTERLOCK ===
                    If lastCheckoutOP Is Nothing Then
                        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastInvalidStep",
                    "showToast('error','Please do Checkout OP first!');", True)
                        tr.Rollback()
                        Exit Sub
                    End If

                    If lastCheckinMTC IsNot Nothing Then
                        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastAlreadyDone",
                    "showToast('error','Already checked in to MTC!');", True)
                        tr.Rollback()
                        Exit Sub
                    End If

                    '=== 3) Hitung Aging OP → MTC ===
                    Dim ts As TimeSpan = DateTime.Now - lastCheckoutOP.Value
                    Dim agingText As String = FormatAging(ts)

                    '=== 4) UPDATE HISTORY ===
                    Using cmdUpd As New SqlCommand("
                    UPDATE tbl_JigHistory
                    SET 
                        checkin_mtc = GETDATE(),
                        checkin_mtcname = @mtcname,
                        aging_op_to_mtc = @aging
                    WHERE flow_id = @flow_id
                ", con, tr)
                        cmdUpd.Parameters.Add("@mtcname", SqlDbType.NVarChar).Value = mtcName
                        cmdUpd.Parameters.Add("@aging", SqlDbType.NVarChar).Value = agingText
                        cmdUpd.Parameters.Add("@flow_id", SqlDbType.UniqueIdentifier).Value = lastFlowId
                        cmdUpd.ExecuteNonQuery()
                    End Using

                    '=== 5) UPDATE STATUS JIG ===
                    Using cmdStat As New SqlCommand("
                    UPDATE tbl_JigList
                    SET current_location = 'Maintenance Area'
                    WHERE jig_number = @jn
                ", con, tr)
                        cmdStat.Parameters.Add("@jn", SqlDbType.NVarChar).Value = jn
                        cmdStat.ExecuteNonQuery()
                    End Using

                    tr.Commit()
                End Using
            End Using

            ScriptManager.RegisterStartupScript(Me, Me.GetType(),
        "toastOK", "showToast('success','Checkin MTC recorded & aging saved');", True)
            txtJigCheckIn.Text = ""

        Catch ex As Exception
            ScriptManager.RegisterStartupScript(Me, Me.GetType(),
        "toastErr2", $"showToast('error','{ex.Message.Replace("'", "")}');", True)
        End Try
    End Sub
#End Region

#Region "CHECK OUT MTC"
    Protected Sub btnSubmitJigCheckOut_Click(sender As Object, e As EventArgs)
        Dim jn As String = txtJigCheckOut.Text.Trim()
        Dim mtcName As String = TryCast(Session("Username"), String)
        If String.IsNullOrWhiteSpace(mtcName) Then mtcName = "MTC-USER"

        If String.IsNullOrWhiteSpace(jn) Then
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastErr",
            "showToast('error','Please input Jig Number');", True)
            Exit Sub
        End If

        Try
            Using con As New SqlConnection(connStr)
                con.Open()
                Using tr As SqlTransaction = con.BeginTransaction()

                    '=== 1) AMBIL ROW TERAKHIR UNTUK JIG TERSEBUT ===
                    Dim lastFlowId As Guid = Nothing
                    Dim hasCheckoutOP As Boolean = False
                    Dim hasCheckinMTC As Boolean = False
                    Dim hasCheckoutMTC As Boolean = False

                    Using cmd As New SqlCommand("
                    SELECT TOP 1 flow_id, 
                           CASE WHEN checkout_op IS NULL THEN 0 ELSE 1 END AS has_checkout_op,
                           CASE WHEN checkin_mtc IS NULL THEN 0 ELSE 1 END AS has_checkin_mtc,
                           CASE WHEN checkout_mtc IS NULL THEN 0 ELSE 1 END AS has_checkout_mtc
                    FROM dbo.tbl_JigHistory
                    WHERE LTRIM(RTRIM(jig_number)) = @jn
                    ORDER BY history_id DESC
                ", con, tr)
                        cmd.Parameters.Add("@jn", SqlDbType.NVarChar).Value = jn

                        Using rd = cmd.ExecuteReader()
                            If rd.Read() Then
                                lastFlowId = Guid.Parse(rd("flow_id").ToString())
                                hasCheckoutOP = (Convert.ToInt32(rd("has_checkout_op")) = 1)
                                hasCheckinMTC = (Convert.ToInt32(rd("has_checkin_mtc")) = 1)
                                hasCheckoutMTC = (Convert.ToInt32(rd("has_checkout_mtc")) = 1)
                            Else
                                ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastNoRow",
                                "showToast('error','No flow found. Do Checkout OP first.');", True)
                                tr.Rollback()
                                Exit Sub
                            End If
                        End Using
                    End Using

                    '=== 2) INTERLOCK ===
                    If Not hasCheckoutOP Then
                        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastNoCoOP",
                        "showToast('error','Invalid step. Do Checkout OP first.');", True)
                        tr.Rollback()
                        Exit Sub
                    End If

                    If Not hasCheckinMTC Then
                        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastNoCiMTC",
                        "showToast('error','Invalid step. Do Checkin MTC first.');", True)
                        tr.Rollback()
                        Exit Sub
                    End If

                    If hasCheckoutMTC Then
                        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastAlreadyCoMTC",
                        "showToast('success','Already Checkout MTC for current flow.');", True)
                        tr.Rollback()
                        Exit Sub
                    End If

                    '=== 3) UPDATE checkout_mtc & checkout_mtcname ===
                    Using cmdUpd As New SqlCommand("
                    UPDATE dbo.tbl_JigHistory
                    SET checkout_mtc = GETDATE(),
                        checkout_mtcname = @mtcname
                    WHERE flow_id = @flow_id
                ", con, tr)
                        cmdUpd.Parameters.Add("@mtcname", SqlDbType.NVarChar).Value = mtcName
                        cmdUpd.Parameters.Add("@flow_id", SqlDbType.UniqueIdentifier).Value = lastFlowId
                        cmdUpd.ExecuteNonQuery()
                    End Using

                    '=== 4) UPDATE STATUS JIG ===
                    Using cmdStat As New SqlCommand("
                        UPDATE dbo.tbl_JigList
                        SET current_location = 'Transit MTC to PRD', jig_status = 'OK'
                        WHERE LTRIM(RTRIM(jig_number)) = @jn
                    ", con, tr)
                        cmdStat.Parameters.Add("@jn", SqlDbType.NVarChar).Value = jn
                        cmdStat.ExecuteNonQuery()
                    End Using

                    tr.Commit()
                End Using
            End Using

            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastOK",
            "showToast('success','Checkout MTC recorded (flow still active)');", True)
            txtJigCheckOut.Text = ""

        Catch ex As Exception
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastErr2",
            $"showToast('error','{ex.Message.Replace("'", "")}');", True)
        End Try
    End Sub
#End Region

#Region "STATUS"

    ' == FILTER --
    Private Sub BindFilterFloors()
        Dim prev As String = ddlFilterStatusFloor.SelectedValue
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

        ddlFilterStatusFloor.Items.Clear()
        ddlFilterStatusFloor.Items.Add(New ListItem("-- Select Floor --", ""))
        ddlFilterStatusFloor.DataSource = dt
        ddlFilterStatusFloor.DataTextField = "jig_floor"
        ddlFilterStatusFloor.DataValueField = "jig_floor"
        ddlFilterStatusFloor.DataBind()

        ReSelectIfExists(ddlFilterStatusFloor, prev)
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

        Dim prev As String = ddlFilterStatusLine.SelectedValue
        ddlFilterStatusLine.Items.Clear()
        ddlFilterStatusLine.Items.Add(New ListItem("-- Select Line --", ""))
        ddlFilterStatusLine.DataSource = dt
        ddlFilterStatusLine.DataTextField = "jig_line"
        ddlFilterStatusLine.DataValueField = "jig_line"
        ddlFilterStatusLine.DataBind()

        ReSelectIfExists(ddlFilterStatusLine, prev)
    End Sub

    Protected Sub ddlFilterStatusFloor_SelectedIndexChanged(sender As Object, e As EventArgs)
        Dim floor = ddlFilterStatusFloor.SelectedValue
        Dim line = ddlFilterStatusLine.SelectedValue
        Dim status = ddlFilterStatus.SelectedValue

        BindGridFilterWithStatus(If(String.IsNullOrEmpty(floor), Nothing, floor),
                             If(String.IsNullOrEmpty(line), Nothing, line),
                             If(String.IsNullOrEmpty(status), Nothing, status))
    End Sub

    Protected Sub ddlFilterStatusLine_SelectedIndexChanged(sender As Object, e As EventArgs)
        Dim floor = ddlFilterStatusFloor.SelectedValue
        Dim line = ddlFilterStatusLine.SelectedValue
        Dim status = ddlFilterStatus.SelectedValue

        BindGridFilterWithStatus(If(String.IsNullOrEmpty(floor), Nothing, floor),
                             If(String.IsNullOrEmpty(line), Nothing, line),
                             If(String.IsNullOrEmpty(status), Nothing, status))
    End Sub

    Protected Sub ddlFilterStatus_SelectedIndexChanged(sender As Object, e As EventArgs)
        Dim floor = ddlFilterStatusFloor.SelectedValue
        Dim line = ddlFilterStatusLine.SelectedValue
        Dim status = ddlFilterStatus.SelectedValue

        BindGridFilterWithStatus(If(String.IsNullOrEmpty(floor), Nothing, floor),
                             If(String.IsNullOrEmpty(line), Nothing, line),
                             If(String.IsNullOrEmpty(status), Nothing, status))
    End Sub

    Private Sub BindGridFilterWithStatus(floor As String, line As String, status As String)
        BindGridFilter(floor, line, status)
    End Sub

    Private Sub BindGridFilter(floor As String, line As String, Optional status As String = Nothing)
        Dim dt As New DataTable()
        Using con As New SqlConnection(connStr)
            Using cmd As New SqlCommand("
            SELECT 
                j.jig_number,
                j.jig_line AS jig_line, 
                j.jig_status,
                j.current_location
            FROM tbl_JigList j
            WHERE 1=1
                AND (@floor IS NULL OR [jig_floor] = @floor)
                AND (@line IS NULL OR [jig_line] = @line)
                AND (@status IS NULL OR [jig_status] = @status)
            ORDER BY j.jig_number", con)

                cmd.Parameters.Add("@floor", SqlDbType.NVarChar).Value =
                If(floor Is Nothing, CType(DBNull.Value, Object), floor)
                cmd.Parameters.Add("@line", SqlDbType.NVarChar).Value =
                If(line Is Nothing, CType(DBNull.Value, Object), line)
                cmd.Parameters.Add("@status", SqlDbType.NVarChar).Value =
                If(status Is Nothing, CType(DBNull.Value, Object), status)

                Using da As New SqlDataAdapter(cmd)
                    da.Fill(dt)
                End Using
            End Using
        End Using

        gvStatus.DataSource = dt
        gvStatus.DataBind()
    End Sub

    Private Sub ReSelectIfExists(ddl As DropDownList, previousValue As String)
        If Not String.IsNullOrEmpty(previousValue) Then
            Dim item = ddl.Items.FindByValue(previousValue)
            If item IsNot Nothing Then ddl.SelectedValue = previousValue
        End If
    End Sub

    Private Function GetActiveFilters() As (floor As String, line As String)
        Dim f = If(String.IsNullOrEmpty(ddlFilterStatusFloor.SelectedValue), Nothing, ddlFilterStatusFloor.SelectedValue)
        Dim l = If(String.IsNullOrEmpty(ddlFilterStatusLine.SelectedValue), Nothing, ddlFilterStatusLine.SelectedValue)
        Return (f, l)
    End Function

    Private Sub RebindFiltersPreservingSelection()
        Dim selFloor = ddlFilterStatusFloor.SelectedValue
        Dim selLine = ddlFilterStatusLine.SelectedValue

        BindFilterFloors()
        ReSelectIfExists(ddlFilterStatusFloor, selFloor)

        Dim f = ddlFilterStatusFloor.SelectedValue
        BindFilterLines(If(String.IsNullOrEmpty(f), Nothing, f))
        ReSelectIfExists(ddlFilterStatusLine, selLine)

        Dim l = ddlFilterStatusLine.SelectedValue
    End Sub

    Private Sub RebindGridRespectingActiveFilter(Optional keepEditIndex As Boolean = False, Optional editIndex As Integer = -1)
        Dim f = GetActiveFilters()
        BindGridFilter(f.floor, f.line)

        If keepEditIndex AndAlso editIndex >= 0 Then
            gvStatus.EditIndex = editIndex
            BindGridFilter(f.floor, f.line)
        End If
    End Sub

    Protected Sub btnSearchStatusJigNumber_Click(sender As Object, e As EventArgs)
        Dim floor As String = ddlFilterStatusFloor.SelectedValue
        Dim line As String = ddlFilterStatusLine.SelectedValue
        Dim status As String = ddlFilterStatus.SelectedValue
        Dim jigNumber As String = If(txtSearchStatusJigNumber IsNot Nothing, txtSearchStatusJigNumber.Text.Trim(), "")

        If String.IsNullOrWhiteSpace(jigNumber) Then
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastError", "window.showToast('error','Please input the Jig Number!');", True)
            Exit Sub
        End If

        Try
            Dim dt As New DataTable()
            Using con As New SqlConnection(connStr)
                Using cmd As New SqlCommand("
                SELECT 
                    j.jig_number,
                    j.jig_line AS jig_line, 
                    j.jig_status,
                    j.current_location
                FROM tbl_JigList j
                WHERE LTRIM(RTRIM(j.jig_number)) = @jigNumber
                  AND (@floor IS NULL OR j.jig_floor = @floor)
                  AND (@line IS NULL OR j.jig_line = @line)
                  AND (@status IS NULL OR j.jig_status = @status)
                ORDER BY j.jig_number", con)

                    cmd.Parameters.Add("@jigNumber", SqlDbType.NVarChar).Value = jigNumber
                    cmd.Parameters.Add("@floor", SqlDbType.NVarChar).Value = If(String.IsNullOrEmpty(floor), DBNull.Value, floor)
                    cmd.Parameters.Add("@line", SqlDbType.NVarChar).Value = If(String.IsNullOrEmpty(line), DBNull.Value, line)
                    cmd.Parameters.Add("@status", SqlDbType.NVarChar).Value = If(String.IsNullOrEmpty(status), DBNull.Value, status)

                    Using da As New SqlDataAdapter(cmd)
                        da.Fill(dt)
                    End Using
                End Using
            End Using

            If dt.Rows.Count = 0 Then
                ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastError", "window.showToast('error','No data found for the given Jig Number!');", True)
            End If

            gvStatus.DataSource = dt
            gvStatus.DataBind()
        Catch ex As Exception
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastError", $"window.showToast('error','Error: {ex.Message.Replace("'", "")}');", True)
        End Try
    End Sub

    Protected Sub btnClearSearchStatusJigNumber_Click(sender As Object, e As EventArgs)
        ' Reset all filters and search inputs
        ddlFilterStatusFloor.SelectedIndex = 0
        ddlFilterStatusLine.Items.Clear()
        ddlFilterStatusLine.Items.Add(New ListItem("-- Select Line --", ""))
        ddlFilterStatus.SelectedIndex = 0
        txtSearchStatusJigNumber.Text = ""

        ' Reload the grid without any filters
        BindGridFilter(Nothing, Nothing, Nothing)

        ' Optional: Show a toast message
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastClear", "window.showToast('success','Filters and search reset successfully!');", True)
    End Sub

    Protected Sub gvStatus_PageIndexChanging(sender As Object, e As GridViewPageEventArgs)
        gvStatus.PageIndex = e.NewPageIndex

        ' Get the current filters
        Dim floor As String = If(String.IsNullOrEmpty(ddlFilterStatusFloor.SelectedValue), Nothing, ddlFilterStatusFloor.SelectedValue)
        Dim line As String = If(String.IsNullOrEmpty(ddlFilterStatusLine.SelectedValue), Nothing, ddlFilterStatusLine.SelectedValue)

        ' Rebind the grid with the current filters
        BindGridFilter(floor, line)
    End Sub

    Protected Sub gvStatus_Sorting(sender As Object, e As GridViewSortEventArgs)
        Dim sortExpression As String = e.SortExpression
        Dim sortDirection As String = If(ViewState("SortDirection")?.ToString() = "ASC", "DESC", "ASC")

        ' Save the sort expression and direction in ViewState
        ViewState("SortExpression") = sortExpression
        ViewState("SortDirection") = sortDirection

        ' Get the current filters
        Dim floor As String = If(String.IsNullOrEmpty(ddlFilterStatusFloor.SelectedValue), Nothing, ddlFilterStatusFloor.SelectedValue)
        Dim line As String = If(String.IsNullOrEmpty(ddlFilterStatusLine.SelectedValue), Nothing, ddlFilterStatusLine.SelectedValue)

        ' Rebind the grid with sorting
        BindGridFilter(floor, line)
    End Sub

    Protected Sub gvStatus_RowDataBound(sender As Object, e As GridViewRowEventArgs)
        If e.Row.RowType = DataControlRowType.DataRow Then
            ' Find the Label control in the Jig Status column
            Dim lblStatus As Label = TryCast(e.Row.FindControl("lblJigStatus"), Label)
            If lblStatus IsNot Nothing Then
                ' Apply color and CSS class based on the status value
                Select Case lblStatus.Text.Trim().ToUpper()
                    Case "OK"
                        lblStatus.ForeColor = System.Drawing.Color.Black
                        lblStatus.CssClass = "jig-status-box jig-status-ok"
                    Case "NG"
                        lblStatus.ForeColor = System.Drawing.Color.Black
                        lblStatus.CssClass = "jig-status-box jig-status-ng"
                    Case "UNKNOWN"
                        lblStatus.ForeColor = System.Drawing.Color.Black
                        lblStatus.CssClass = "jig-status-box jig-status-unknown"
                    Case Else
                        lblStatus.ForeColor = System.Drawing.Color.Black
                        lblStatus.CssClass = "jig-status-box"
                End Select
            End If
        End If
    End Sub

#End Region

#Region "HELPER CHECKIN CHECKOUT"
    Private Function FormatAging(ts As TimeSpan) As String
        Return $"{ts.Days}d {ts.Hours}h {ts.Minutes}m {ts.Seconds}s"
    End Function

    Private Sub ClearAndFocusJigInput()
        txtJigCheckOut.Text = ""

        Dim js As String = "try{var el=document.getElementById('" & txtJigCheckOut.ClientID & "'); if(el){ el.value=''; el.focus(); }}catch(e){}"
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "clearTxtJig", js, True)
    End Sub

#End Region



End Class

