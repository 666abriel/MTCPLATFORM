Imports System.Web.Services
Imports System.Data
Imports System.Data.SqlClient

Public Class BurnInControl
    Inherits System.Web.UI.Page

    Dim connStr As String = "Server=10.155.128.50; Database=DB_Drive1; User=automation; Password=Pass1234; TrustServerCertificate=True"
    Dim connStr2 As String = "Server=10.155.128.50; Database=DB_Drive1; User=automation; Password=Pass1234; TrustServerCertificate=True"

    Private Const PAGE_CAT As String = "BurnInSetting"

    ' ── Page Load ──────────────────────────────────────────────────
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("Username") Is Nothing Then
            Response.Redirect("~/Pages/Auth/login.aspx")
            Return
        End If

        If Not IsPostBack Then
            SetStep("setting")
            BindLineList()
            ddlSearchBy.SelectedValue = "line"
            wrapLine.Visible = True
            wrapProd.Visible = False
            ViewState("SettingSortExpr") = "LineName"
            ViewState("SettingSortDir") = "ASC"
            ViewState("LogSortExpr") = "CreatedOn"
            ViewState("LogSortDir") = "DESC"
            BindGrid()
            BindLogGrid()
        End If
    End Sub

#Region "TAB SELECTION"

    Private Sub SetStep(stepb As String)
        pnlSetting.Visible = (stepb = "setting")
        pnlLog.Visible = (stepb = "log")
        pnlSetting.Update()
        pnlLog.Update()

        btnSettingTab.CssClass = "step-btn inactive"
        btnLogTab.CssClass = "step-btn inactive"

        If stepb = "setting" Then btnSettingTab.CssClass = "step-btn active"
        If stepb = "log" Then btnLogTab.CssClass = "step-btn active"
    End Sub

    Protected Sub btnSettingTab_Click(sender As Object, e As EventArgs)
        SetStep("setting")
    End Sub

    Protected Sub btnLogTab_Click(sender As Object, e As EventArgs)
        SetStep("log")
        BindLogGrid()
    End Sub

#End Region

#Region "SETTING — Grid helpers"

    Private Sub BindLineList()
        Dim dt As New DataTable()
        Using con As New SqlConnection(connStr)
            Using cmd As New SqlCommand(
                "SELECT DISTINCT [LineName] FROM [dbo].[tbl_BurnIn_Setting] " &
                "WHERE ISNULL([LineName],'') <> '' ORDER BY [LineName];", con)
                Using da As New SqlDataAdapter(cmd)
                    da.Fill(dt)
                End Using
            End Using
        End Using

        ddlLine.DataSource = dt
        ddlLine.DataTextField = "LineName"
        ddlLine.DataValueField = "LineName"
        ddlLine.DataBind()
        ddlLine.Items.Insert(0, New ListItem("-- Choose Line --", ""))

        ddlAddLine.DataSource = dt
        ddlAddLine.DataTextField = "LineName"
        ddlAddLine.DataValueField = "LineName"
        ddlAddLine.DataBind()
        ddlAddLine.Items.Insert(0, New ListItem("-- Select Line --", ""))

        ddlLogLine.DataSource = dt
        ddlLogLine.DataTextField = "LineName"
        ddlLogLine.DataValueField = "LineName"
        ddlLogLine.DataBind()
        ddlLogLine.Items.Insert(0, New ListItem("-- All Lines --", ""))
    End Sub

    Private Function GetAllLines() As DataTable
        Dim dt As New DataTable()
        Using con As New SqlConnection(connStr)
            Using cmd As New SqlCommand(
                "SELECT DISTINCT [LineName] FROM [dbo].[tbl_BurnIn_Setting] " &
                "WHERE ISNULL([LineName],'') <> '' ORDER BY [LineName];", con)
                Using da As New SqlDataAdapter(cmd)
                    da.Fill(dt)
                End Using
            End Using
        End Using
        Return dt
    End Function

    Private Sub BindGrid(Optional filterBy As String = "line",
                         Optional filterVal As String = "")
        filterBy = If(String.IsNullOrWhiteSpace(filterBy), "", filterBy.Trim().ToLowerInvariant())
        filterVal = If(String.IsNullOrWhiteSpace(filterVal), "", filterVal.Trim())

        Dim sortExpr As String = TryCast(ViewState("SettingSortExpr"), String)
        Dim sortDir As String = TryCast(ViewState("SettingSortDir"), String)
        If String.IsNullOrWhiteSpace(sortExpr) Then sortExpr = "LineName"
        If String.IsNullOrWhiteSpace(sortDir) Then sortDir = "ASC"

        Dim sql As String =
            "SELECT [SettingID],[LineName],[Cavity],[ProductID],[ProductName],[BI_Percentage] " &
            "FROM [dbo].[tbl_BurnIn_Setting] /**where**/ ORDER BY " & SafeColumn(sortExpr) & " " & sortDir & ";"

        Dim whereClause As String = ""
        If Not String.IsNullOrWhiteSpace(filterVal) Then
            Select Case filterBy
                Case "line" : whereClause = "WHERE [LineName] = @v"
                Case "productid" : whereClause = "WHERE [ProductID] LIKE @v + '%'"
            End Select
        End If
        sql = sql.Replace("/**where**/", whereClause)

        Dim dt As New DataTable()
        Using con As New SqlConnection(connStr)
            Using cmd As New SqlCommand(sql, con)
                If Not String.IsNullOrWhiteSpace(whereClause) Then
                    cmd.Parameters.Add("@v", SqlDbType.VarChar, 100).Value = filterVal
                End If
                Using da As New SqlDataAdapter(cmd)
                    da.Fill(dt)
                End Using
            End Using
        End Using

        gvSetting.DataSource = dt
        gvSetting.DataBind()
        pnlSetting.Update()
    End Sub

    ' Whitelist to prevent SQL injection via ORDER BY
    Private Function SafeColumn(col As String) As String
        Select Case col
            Case "LineName", "Cavity", "ProductID", "ProductName", "BI_Percentage"
                Return "[" & col & "]"
            Case Else
                Return "[LineName]"
        End Select
    End Function

#End Region

#Region "SETTING — Search / Filter / Sort"

    Protected Sub ddlSearchBy_SelectedIndexChanged(sender As Object, e As EventArgs)
        Dim by As String = ddlSearchBy.SelectedValue
        wrapLine.Visible = (by = "line")
        wrapProd.Visible = (by <> "line")
        pnlSetting.Update()
    End Sub

    Protected Sub btnSearch_Click(sender As Object, e As EventArgs)
        Dim by As String = ddlSearchBy.SelectedValue
        Dim val As String = If(by = "line", ddlLine.SelectedValue, txtProductID.Text.Trim())
        gvSetting.PageIndex = 0
        BindGrid(by, val)
    End Sub

    Protected Sub btnClear_Click(sender As Object, e As EventArgs)
        ddlSearchBy.SelectedValue = "line"
        wrapLine.Visible = True
        wrapProd.Visible = False
        txtProductID.Text = ""
        ddlLine.SelectedIndex = 0
        gvSetting.PageIndex = 0
        BindGrid()
    End Sub

    Protected Sub gvSetting_PageIndexChanging(sender As Object, e As GridViewPageEventArgs)
        gvSetting.PageIndex = e.NewPageIndex
        Dim by As String = ddlSearchBy.SelectedValue
        Dim val As String = If(by = "line", ddlLine.SelectedValue, txtProductID.Text.Trim())
        BindGrid(by, val)
    End Sub

    Protected Sub gvSetting_Sorting(sender As Object, e As GridViewSortEventArgs)
        Dim curExpr As String = TryCast(ViewState("SettingSortExpr"), String)
        Dim curDir As String = TryCast(ViewState("SettingSortDir"), String)

        If curExpr = e.SortExpression Then
            ViewState("SettingSortDir") = If(curDir = "ASC", "DESC", "ASC")
        Else
            ViewState("SettingSortExpr") = e.SortExpression
            ViewState("SettingSortDir") = "ASC"
        End If

        Dim by As String = ddlSearchBy.SelectedValue
        Dim val As String = If(by = "line", ddlLine.SelectedValue, txtProductID.Text.Trim())
        BindGrid(by, val)
    End Sub

#End Region

#Region "SETTING — Edit / Update / Delete"

    Protected Sub gvSetting_RowEditing(sender As Object, e As GridViewEditEventArgs)
        gvSetting.EditIndex = e.NewEditIndex
        Dim by As String = ddlSearchBy.SelectedValue
        Dim val As String = If(by = "line", ddlLine.SelectedValue, txtProductID.Text.Trim())
        BindGrid(by, val)
    End Sub

    Protected Sub gvSetting_RowCancelingEdit(sender As Object, e As GridViewCancelEditEventArgs)
        gvSetting.EditIndex = -1
        Dim by As String = ddlSearchBy.SelectedValue
        Dim val As String = If(by = "line", ddlLine.SelectedValue, txtProductID.Text.Trim())
        BindGrid(by, val)
    End Sub

    Protected Sub gvSetting_RowDataBound(sender As Object, e As GridViewRowEventArgs)
        If e.Row.RowType = DataControlRowType.Header Then
            ' Evaluate <%# SortIcon(...) %> expressions inside HeaderTemplate LinkButtons
            e.Row.DataBind()
            Return
        End If

        If e.Row.RowType = DataControlRowType.DataRow Then

            If (e.Row.RowState And DataControlRowState.Edit) = DataControlRowState.Edit Then
                Dim ddl As DropDownList = TryCast(e.Row.FindControl("ddlEditLine"), DropDownList)
                If ddl IsNot Nothing Then
                    Dim dt As DataTable = GetAllLines()
                    ddl.DataSource = dt
                    ddl.DataTextField = "LineName"
                    ddl.DataValueField = "LineName"
                    ddl.DataBind()
                    ddl.Items.Insert(0, New ListItem("-- Select Line --", ""))

                    Dim drv As DataRowView = TryCast(e.Row.DataItem, DataRowView)
                    If drv IsNot Nothing Then
                        Dim curLine As String = drv("LineName").ToString()
                        Dim item As ListItem = ddl.Items.FindByValue(curLine)
                        If item IsNot Nothing Then item.Selected = True
                    End If
                End If
            End If

            Dim btnDel As Button = TryCast(e.Row.FindControl("btnDelete"), Button)
            If btnDel IsNot Nothing Then btnDel.Visible = IsAdmin
        End If
    End Sub

    Protected Sub gvSetting_RowUpdating(sender As Object, e As GridViewUpdateEventArgs)
        e.Cancel = True

        Dim rowIndex As Integer = e.RowIndex
        Dim settingId As Integer = Convert.ToInt32(gvSetting.DataKeys(rowIndex).Value)
        Dim row As GridViewRow = gvSetting.Rows(rowIndex)

        Dim ddlLine2 As DropDownList = TryCast(row.FindControl("ddlEditLine"), DropDownList)
        Dim txtCavity2 As TextBox = TryCast(row.FindControl("txtEditCavity"), TextBox)
        Dim txtProductID2 As TextBox = TryCast(row.FindControl("txtEditProductID"), TextBox)
        Dim txtProductName2 As TextBox = TryCast(row.FindControl("txtEditProductName"), TextBox)
        Dim txtPercentage2 As TextBox = TryCast(row.FindControl("txtEditPercentage"), TextBox)

        If ddlLine2 Is Nothing OrElse txtCavity2 Is Nothing OrElse txtProductID2 Is Nothing OrElse
           txtProductName2 Is Nothing OrElse txtPercentage2 Is Nothing Then
            ShowToast("error", "Edit controls not found.")
            Return
        End If

        Dim vLine As String = ddlLine2.SelectedValue.Trim()
        Dim vCavity As String = txtCavity2.Text.Trim()
        Dim vProductID As String = txtProductID2.Text.Trim()
        Dim vProductName As String = txtProductName2.Text.Trim()
        Dim vPercentageRaw As String = txtPercentage2.Text.Trim()
        Dim vPercentage As Integer

        If String.IsNullOrWhiteSpace(vLine) OrElse String.IsNullOrWhiteSpace(vCavity) OrElse
           String.IsNullOrWhiteSpace(vProductID) OrElse String.IsNullOrWhiteSpace(vProductName) Then
            ShowToast("error", "All fields must be filled.")
            Return
        End If
        If Not Integer.TryParse(vPercentageRaw, vPercentage) OrElse vPercentage < 0 OrElse vPercentage > 100 Then
            ShowToast("error", "Percentage must be a whole number between 0-100.")
            Return
        End If

        ' ── Read old values ────────────────────────────────────────
        Dim oldLine As String = "", oldCavity As String = "", oldProductID As String = "",
            oldProductName As String = "", oldPercentage As String = ""
        Try
            Using con As New SqlConnection(connStr)
                con.Open()
                Using sel As New SqlCommand(
                    "SELECT [LineName],[Cavity],[ProductID],[ProductName],[BI_Percentage] " &
                    "FROM [dbo].[tbl_BurnIn_Setting] WHERE [SettingID]=@Id;", con)
                    sel.Parameters.Add("@Id", SqlDbType.Int).Value = settingId
                    Using r = sel.ExecuteReader()
                        If r.Read() Then
                            oldLine = If(r.IsDBNull(0), "", r.GetValue(0).ToString())
                            oldCavity = If(r.IsDBNull(1), "", r.GetValue(1).ToString())
                            oldProductID = If(r.IsDBNull(2), "", r.GetValue(2).ToString())
                            oldProductName = If(r.IsDBNull(3), "", r.GetValue(3).ToString())
                            oldPercentage = If(r.IsDBNull(4), "", r.GetValue(4).ToString())
                        Else
                            ShowToast("error", "Data tidak ditemukan.")
                            Return
                        End If
                    End Using
                End Using
            End Using
        Catch ex As Exception
            ShowToast("error", "Fail read data: " & ex.Message)
            Return
        End Try

        ' ── Duplicate check (exclude current row) ───────────────────
        Try
            Using con As New SqlConnection(connStr)
                con.Open()
                Using chk As New SqlCommand(
                    "SELECT COUNT(1) FROM [dbo].[tbl_BurnIn_Setting] " &
                    "WHERE [LineName]=@Line AND [ProductID]=@Pid AND [Cavity]=@Cav AND [SettingID]<>@Id;", con)
                    chk.Parameters.Add("@Line", SqlDbType.VarChar, 50).Value = vLine
                    chk.Parameters.Add("@Pid", SqlDbType.VarChar, 50).Value = vProductID
                    chk.Parameters.Add("@Cav", SqlDbType.VarChar, 50).Value = vCavity
                    chk.Parameters.Add("@Id", SqlDbType.Int).Value = settingId
                    If Convert.ToInt32(chk.ExecuteScalar()) > 0 Then
                        ShowToast("error", "Combination Line + Product ID + Cavity already exists.")
                        Return
                    End If
                End Using
            End Using
        Catch ex As Exception
            ShowToast("error", "Fail duplicate check: " & ex.Message)
            Return
        End Try

        ' ── Execute UPDATE ─────────────────────────────────────────
        Try
            Using con As New SqlConnection(connStr)
                con.Open()
                Using upd As New SqlCommand(
                    "UPDATE [dbo].[tbl_BurnIn_Setting] " &
                    "SET [LineName]=@Line,[Cavity]=@Cavity,[ProductID]=@Pid,[ProductName]=@Pname,[BI_Percentage]=@Pct " &
                    "WHERE [SettingID]=@Id;", con)
                    upd.Parameters.Add("@Line", SqlDbType.VarChar, 50).Value = vLine
                    upd.Parameters.Add("@Cavity", SqlDbType.VarChar, 50).Value = vCavity
                    upd.Parameters.Add("@Pid", SqlDbType.VarChar, 50).Value = vProductID
                    upd.Parameters.Add("@Pname", SqlDbType.VarChar, 100).Value = vProductName
                    upd.Parameters.Add("@Pct", SqlDbType.Int).Value = vPercentage
                    upd.Parameters.Add("@Id", SqlDbType.Int).Value = settingId
                    Dim affected = upd.ExecuteNonQuery()
                    If affected <> 1 Then
                        ShowToast("error", "Update gagal: tidak ada baris terpengaruh.")
                        Return
                    End If
                End Using
            End Using
        Catch ex As Exception
            ShowToast("error", "Fail to update: " & ex.Message)
            Return
        End Try

        ' ── History logging (per changed column) ────────────────────
        Try
            Dim editId As String = GenEditId()
            Dim uid As String = GetUserId()

            Dim changes As New List(Of Tuple(Of String, String, String))()
            If Not String.Equals(oldLine, vLine, StringComparison.OrdinalIgnoreCase) Then
                changes.Add(Tuple.Create("LineName", oldLine, vLine))
            End If
            If Not String.Equals(oldCavity, vCavity, StringComparison.OrdinalIgnoreCase) Then
                changes.Add(Tuple.Create("Cavity", oldCavity, vCavity))
            End If
            If Not String.Equals(oldProductID, vProductID, StringComparison.OrdinalIgnoreCase) Then
                changes.Add(Tuple.Create("ProductID", oldProductID, vProductID))
            End If
            If Not String.Equals(oldProductName, vProductName, StringComparison.Ordinal) Then
                changes.Add(Tuple.Create("ProductName", oldProductName, vProductName))
            End If
            If Not String.Equals(oldPercentage, vPercentage.ToString(), StringComparison.Ordinal) Then
                changes.Add(Tuple.Create("BI_Percentage", oldPercentage, vPercentage.ToString()))
            End If

            For Each c In changes
                InsertHistoryRow(editId, uid, vProductID, "EDIT", c.Item1, c.Item2, c.Item3)
            Next
        Catch
            ' History failure must not block main operation
        End Try

        gvSetting.EditIndex = -1
        Dim by As String = ddlSearchBy.SelectedValue
        Dim val As String = If(by = "line", ddlLine.SelectedValue, txtProductID.Text.Trim())
        BindGrid(by, val)
        BindLineList()
        ShowToast("success", "Update Success!")
    End Sub

    Protected Sub gvSetting_RowDeleting(sender As Object, e As GridViewDeleteEventArgs)
        If Not IsAdmin Then
            e.Cancel = True
            ShowToast("error", "Only Administrator can delete data.")
            Return
        End If

        Dim settingId As Integer = Convert.ToInt32(gvSetting.DataKeys(e.RowIndex).Value)

        Dim vLine As String = "", vCavity As String = "", vProductID As String = "", vProductName As String = ""
        Using con As New SqlConnection(connStr)
            con.Open()
            Using sel As New SqlCommand(
                "SELECT [LineName],[Cavity],[ProductID],[ProductName] FROM [dbo].[tbl_BurnIn_Setting] WHERE [SettingID]=@Id;", con)
                sel.Parameters.Add("@Id", SqlDbType.Int).Value = settingId
                Using r = sel.ExecuteReader()
                    If r.Read() Then
                        vLine = If(r.IsDBNull(0), "", r.GetValue(0).ToString())
                        vCavity = If(r.IsDBNull(1), "", r.GetValue(1).ToString())
                        vProductID = If(r.IsDBNull(2), "", r.GetValue(2).ToString())
                        vProductName = If(r.IsDBNull(3), "", r.GetValue(3).ToString())
                    End If
                End Using
            End Using
            Using cmd As New SqlCommand(
                "DELETE FROM [dbo].[tbl_BurnIn_Setting] WHERE [SettingID]=@Id;", con)
                cmd.Parameters.Add("@Id", SqlDbType.Int).Value = settingId
                cmd.ExecuteNonQuery()
            End Using
        End Using

        Dim summary As String = vProductName & " - " & vLine & " - " & vCavity
        InsertHistoryRow(GenEditId(), GetUserId(), vProductID, "DELETE", "ALL", summary, Nothing)

        Dim by As String = ddlSearchBy.SelectedValue
        Dim val As String = If(by = "line", ddlLine.SelectedValue, txtProductID.Text.Trim())
        BindGrid(by, val)
        BindLineList()
        ShowToast("success", "Data deleted.")
    End Sub

    Protected Sub gvSetting_PreRender(sender As Object, e As EventArgs)
        If gvSetting.HeaderRow IsNot Nothing Then
            gvSetting.HeaderRow.TableSection = TableRowSection.TableHeader
        End If
    End Sub

    Private ReadOnly Property IsAdmin As Boolean
        Get
            Dim role As String = If(TryCast(Session("Role"), String), "")
            Return Not String.IsNullOrWhiteSpace(role) AndAlso
                   role.Trim().ToLowerInvariant().Contains("admin")
        End Get
    End Property

#End Region

#Region "ADD SETTING"

    Protected Sub btnAdd_Click(sender As Object, e As EventArgs)
        Dim vLine As String = ddlAddLine.SelectedValue.Trim()
        Dim vCavity As String = txtAddCavity.Text.Trim()
        Dim vProductID As String = txtAddProductID.Text.Trim()
        Dim vProductName As String = txtAddProductName.Text.Trim()
        Dim vPercentage As Integer = 0

        If String.IsNullOrWhiteSpace(vLine) OrElse String.IsNullOrWhiteSpace(vCavity) OrElse
           String.IsNullOrWhiteSpace(vProductID) OrElse String.IsNullOrWhiteSpace(vProductName) Then
            ShowToast("error", "All fields must be filled.") : Return
        End If
        If Not Integer.TryParse(txtAddPercentage.Text.Trim(), vPercentage) Then
            ShowToast("error", "Percentage must numeric.") : Return
        End If
        If vPercentage < 0 OrElse vPercentage > 100 Then
            ShowToast("error", "Percentage must be between 0-100.") : Return
        End If

        ' ── Duplicate check ─────────────────────────────────────────
        Dim isDuplicate As Boolean = False
        Using con As New SqlConnection(connStr)
            con.Open()
            Using chk As New SqlCommand(
                "SELECT COUNT(1) FROM [dbo].[tbl_BurnIn_Setting] " &
                "WHERE [LineName]=@Line AND [ProductID]=@Pid AND [Cavity]=@Cav;", con)
                chk.Parameters.Add("@Line", SqlDbType.VarChar, 50).Value = vLine
                chk.Parameters.Add("@Pid", SqlDbType.VarChar, 50).Value = vProductID
                chk.Parameters.Add("@Cav", SqlDbType.VarChar, 50).Value = vCavity
                isDuplicate = (Convert.ToInt32(chk.ExecuteScalar()) > 0)
            End Using
        End Using

        If isDuplicate Then
            ShowToast("error", "Setting with this Line + Product ID + Cavity already registered.")
            Return
        End If

        ' ── INSERT ─────────────────────────────────────────────────
        Try
            Using con As New SqlConnection(connStr)
                con.Open()
                Using ins As New SqlCommand(
                    "INSERT INTO [dbo].[tbl_BurnIn_Setting] ([LineName],[Cavity],[ProductID],[ProductName],[BI_Percentage],[BI_Counter]) " &
                    "VALUES (@Line,@Cavity,@Pid,@Pname,@Pct,0);", con)
                    ins.Parameters.Add("@Line", SqlDbType.VarChar, 50).Value = vLine
                    ins.Parameters.Add("@Cavity", SqlDbType.VarChar, 50).Value = vCavity
                    ins.Parameters.Add("@Pid", SqlDbType.VarChar, 50).Value = vProductID
                    ins.Parameters.Add("@Pname", SqlDbType.VarChar, 100).Value = vProductName
                    ins.Parameters.Add("@Pct", SqlDbType.Int).Value = vPercentage
                    ins.ExecuteNonQuery()
                End Using
            End Using

            Dim summary As String = vProductName & " - " & vLine & " - " & vCavity
            InsertHistoryRow(GenEditId(), GetUserId(), vProductID, "ADD", "ALL", Nothing, summary)

            Dim by As String = ddlSearchBy.SelectedValue
            Dim val As String = If(by = "line", ddlLine.SelectedValue, txtProductID.Text.Trim())
            BindGrid(by, val)
            BindLineList()

            ClearAddForm()

            ScriptManager.RegisterStartupScript(
                Me, Me.GetType(), "closeAdd",
                "closeAddModal();", True)
            ShowToast("success", "Setting added!")

        Catch ex As Exception
            ShowToast("error", "Fail to save: " & ex.Message.Replace("'", "").Replace(Chr(13), "").Replace(Chr(10), ""))
        End Try
    End Sub

    Private Sub ClearAddForm()
        ddlAddLine.SelectedIndex = 0
        txtAddCavity.Text = ""
        txtAddProductID.Text = ""
        txtAddProductName.Text = ""
        txtAddPercentage.Text = ""
    End Sub

#End Region

#Region "BURN IN LOG — read-only"

    Private Sub BindLogGrid()
        Dim sortExpr As String = TryCast(ViewState("LogSortExpr"), String)
        Dim sortDir As String = TryCast(ViewState("LogSortDir"), String)
        If String.IsNullOrWhiteSpace(sortExpr) Then sortExpr = "CreatedOn"
        If String.IsNullOrWhiteSpace(sortDir) Then sortDir = "DESC"

        Dim sql As String =
            "SELECT [LogID],[SerialNumber],[LineName],[Cavity],[ProductID],[ProductName],[Result],[ActualPercent],[CreatedOn] " &
            "FROM [dbo].[tbl_BurnIn_Log] WHERE 1=1 "

        Dim serial As String = txtLogSerial.Text.Trim()
        Dim line As String = ddlLogLine.SelectedValue
        Dim prodId As String = txtLogProductID.Text.Trim()
        Dim dFrom As String = txtLogDateFrom.Text.Trim()
        Dim dTo As String = txtLogDateTo.Text.Trim()

        If Not String.IsNullOrWhiteSpace(serial) Then sql &= "AND [SerialNumber] LIKE @Serial + '%' "
        If Not String.IsNullOrWhiteSpace(line) Then sql &= "AND [LineName] = @Line "
        If Not String.IsNullOrWhiteSpace(prodId) Then sql &= "AND [ProductID] LIKE @Pid + '%' "
        If Not String.IsNullOrWhiteSpace(dFrom) Then sql &= "AND [CreatedOn] >= @DFrom "
        If Not String.IsNullOrWhiteSpace(dTo) Then sql &= "AND [CreatedOn] < DATEADD(DAY,1,@DTo) "

        sql &= "ORDER BY " & SafeLogColumn(sortExpr) & " " & sortDir & ";"

        Dim dt As New DataTable()
        Using con As New SqlConnection(connStr2)
            Using cmd As New SqlCommand(sql, con)
                If Not String.IsNullOrWhiteSpace(serial) Then cmd.Parameters.Add("@Serial", SqlDbType.VarChar, 50).Value = serial
                If Not String.IsNullOrWhiteSpace(line) Then cmd.Parameters.Add("@Line", SqlDbType.VarChar, 50).Value = line
                If Not String.IsNullOrWhiteSpace(prodId) Then cmd.Parameters.Add("@Pid", SqlDbType.VarChar, 50).Value = prodId
                If Not String.IsNullOrWhiteSpace(dFrom) Then cmd.Parameters.Add("@DFrom", SqlDbType.DateTime).Value = Convert.ToDateTime(dFrom)
                If Not String.IsNullOrWhiteSpace(dTo) Then cmd.Parameters.Add("@DTo", SqlDbType.DateTime).Value = Convert.ToDateTime(dTo)
                Using da As New SqlDataAdapter(cmd)
                    da.Fill(dt)
                End Using
            End Using
        End Using

        gvLog.DataSource = dt
        gvLog.DataBind()
        pnlLog.Update()
    End Sub

    Private Function SafeLogColumn(col As String) As String
        Select Case col
            Case "SerialNumber", "LineName", "Cavity", "ProductID", "ProductName", "Result", "ActualPercent", "CreatedOn"
                Return "[" & col & "]"
            Case Else
                Return "[CreatedOn]"
        End Select
    End Function

    Protected Sub btnLogSearch_Click(sender As Object, e As EventArgs)
        gvLog.PageIndex = 0
        BindLogGrid()
    End Sub

    Protected Sub btnLogClear_Click(sender As Object, e As EventArgs)
        txtLogSerial.Text = ""
        ddlLogLine.SelectedIndex = 0
        txtLogProductID.Text = ""
        txtLogDateFrom.Text = ""
        txtLogDateTo.Text = ""
        gvLog.PageIndex = 0
        BindLogGrid()
    End Sub

    Protected Sub gvLog_PageIndexChanging(sender As Object, e As GridViewPageEventArgs)
        gvLog.PageIndex = e.NewPageIndex
        BindLogGrid()
    End Sub

    Protected Sub gvLog_RowDataBound(sender As Object, e As GridViewRowEventArgs)
        If e.Row.RowType = DataControlRowType.Header Then
            ' Evaluate <%# SortIcon(...) %> expressions inside HeaderTemplate LinkButtons
            e.Row.DataBind()
        End If
    End Sub

    Protected Sub gvLog_Sorting(sender As Object, e As GridViewSortEventArgs)
        Dim curExpr As String = TryCast(ViewState("LogSortExpr"), String)
        Dim curDir As String = TryCast(ViewState("LogSortDir"), String)

        If curExpr = e.SortExpression Then
            ViewState("LogSortDir") = If(curDir = "ASC", "DESC", "ASC")
        Else
            ViewState("LogSortExpr") = e.SortExpression
            ViewState("LogSortDir") = "ASC"
        End If

        BindLogGrid()
    End Sub

#End Region

#Region "SORT ICON (shared helper for HeaderTemplate markup)"

    ' Called from aspx markup: <%# SortIcon("Setting","LineName") %> / <%# SortIcon("Log","CreatedOn") %>
    ' Returns the full CSS class for the <i> caret icon next to each sortable column header.
    Protected Function SortIcon(gridKey As String, col As String) As String
        Dim curExpr As String = TryCast(ViewState(gridKey & "SortExpr"), String)
        Dim curDir As String = TryCast(ViewState(gridKey & "SortDir"), String)

        If String.Equals(curExpr, col, StringComparison.OrdinalIgnoreCase) Then
            Dim caret As String = If(curDir = "ASC", "bi-caret-up-fill", "bi-caret-down-fill")
            Return "bi " & caret & " sort-ic active"
        Else
            Return "bi bi-caret-up-fill sort-ic"
        End If
    End Function

#End Region

#Region "HELPERS"

    Private Function GetUserId() As String
        Dim u As String = TryCast(Session("Username"), String)
        Return If(String.IsNullOrWhiteSpace(u), "unknown", u)
    End Function

    Private Function GenEditId() As String
        Return Guid.NewGuid().ToString("N")
    End Function

    Private Sub ShowToast(type As String, msg As String)
        Dim safe = msg.Replace("'", "\'").Replace(Chr(13), "").Replace(Chr(10), "")
        ScriptManager.RegisterStartupScript(
            Me, Me.GetType(), "toast_" & Guid.NewGuid().ToString("N"),
            $"showToast('{type}','{safe}');", True)
    End Sub

    ' Insert one row into tbl_HistoryWeb (connStr2). productId is parsed to INT (ProductID currently full numeric).
    Private Sub InsertHistoryRow(editId As String,
                                 userId As String,
                                 productId As String,
                                 histCat As String,
                                 nameVal As String,
                                 oldVal As Object,
                                 newVal As Object)
        Try
            Dim pidInt As Integer
            If Not Integer.TryParse(productId, pidInt) Then
                ' ProductID bukan angka murni — skip history insert (main CRUD tetap jalan)
                Return
            End If

            Using con2 As New SqlConnection(connStr2)
                con2.Open()
                Using cmd2 As New SqlCommand(
                    "INSERT INTO [dbo].[tbl_HistoryWeb] " &
                    "([edit_id],[user_id],[product_id],[dateAt],[pageCat],[histCat],[nameVal],[oldVal],[newVal]) " &
                    "VALUES (@eid,@uid,@pid,GETDATE(),@pcat,@hcat,@nval,@oval,@nval2);", con2)
                    cmd2.Parameters.Add("@eid", SqlDbType.VarChar, 64).Value = editId
                    cmd2.Parameters.Add("@uid", SqlDbType.VarChar, 128).Value = userId
                    cmd2.Parameters.Add("@pid", SqlDbType.Int).Value = pidInt
                    cmd2.Parameters.Add("@pcat", SqlDbType.VarChar, 64).Value = PAGE_CAT
                    cmd2.Parameters.Add("@hcat", SqlDbType.VarChar, 64).Value = histCat
                    cmd2.Parameters.Add("@nval", SqlDbType.NVarChar, 200).Value = nameVal
                    cmd2.Parameters.Add("@oval", SqlDbType.NVarChar, 4000).Value = If(oldVal Is Nothing, DBNull.Value, oldVal)
                    cmd2.Parameters.Add("@nval2", SqlDbType.NVarChar, 4000).Value = If(newVal Is Nothing, DBNull.Value, newVal)
                    cmd2.ExecuteNonQuery()
                End Using
            End Using
        Catch
            ' History failure must not block main operation
        End Try
    End Sub

#End Region

#Region "HISTORY PAGEMETHOD"

    <WebMethod()>
    Public Shared Function GetBurnInHistory() As Object
        Dim CS2 As String = "Server=10.155.128.50; Database=DB_Drive1; User=automation; Password=Pass1234; TrustServerCertificate=True"
        Dim rows As New System.Collections.Generic.List(Of Object)
        Using cn As New SqlConnection(CS2)
            cn.Open()
            Using cmd As New SqlCommand(
                "SELECT TOP 500 dateAt, user_id, product_id, histCat, nameVal, oldVal, newVal " &
                "FROM [dbo].[tbl_HistoryWeb] WITH (NOLOCK) " &
                "WHERE pageCat = 'BurnInSetting' " &
                "ORDER BY dateAt DESC;", cn)
                Using rdr = cmd.ExecuteReader()
                    While rdr.Read()
                        rows.Add(New With {
                            .dt = If(rdr("dateAt") Is DBNull.Value, "", DirectCast(rdr("dateAt"), DateTime).ToString("yyyy-MM-dd HH:mm:ss")),
                            .user = If(rdr("user_id") Is DBNull.Value, "", rdr("user_id").ToString()),
                            .recordId = If(rdr("product_id") Is DBNull.Value, "", rdr("product_id").ToString()),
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