Imports System
Imports System.Data
Imports System.Data.SqlClient
Imports System.Linq
Imports System.Text
Imports System.Web.Script.Serialization

Public Class labelsetting
    Inherits System.Web.UI.Page

    Private ReadOnly connStrP As String = "Server=10.155.128.50; Database=DB_FLP; User=DriveFLP; Password=Flpmachine@1433!; TrustServerCertificate=True"
    Private ReadOnly connStrD As String = "Server=10.155.128.50; Database=DB_Drive1; User=automation; Password=Pass1234; TrustServerCertificate=True"

#Region "WEBMETHODS"

    <System.Web.Services.WebMethod(EnableSession:=True)>
    Public Shared Function GetLabelHistory() As Object
        Dim cs As String = "Server=10.155.128.50; Database=DB_FLP; User=DriveFLP; Password=Flpmachine@1433!; TrustServerCertificate=True"
        Dim rows As New List(Of Object)()
        Try
            Using cn As New SqlConnection(cs)
                cn.Open()
                Dim sql As String = "SELECT TOP 500 user_id,product_id,dateAt,label_mode,histCat,nameVal,oldVal,newVal," &
                                   "ISNULL(reason,'') AS reason FROM dbo.tbl_HistoryEdit WITH (NOLOCK) ORDER BY dateAt DESC"
                Using cmd As New SqlCommand(sql, cn)
                    Using rdr As SqlDataReader = cmd.ExecuteReader()
                        While rdr.Read()
                            Dim dtV As String = ""
                            Dim uV As String = ""
                            Dim rV As String = ""
                            Dim aV As String = ""
                            Dim lV As String = ""
                            Dim fV As String = ""
                            Dim oV As String = ""
                            Dim nV As String = ""
                            Dim rsn As String = ""
                            If Not rdr("dateAt") Is DBNull.Value Then dtV = DirectCast(rdr("dateAt"), DateTime).ToString("yyyy-MM-dd HH:mm:ss")
                            If Not rdr("user_id") Is DBNull.Value Then uV = rdr("user_id").ToString()
                            If Not rdr("product_id") Is DBNull.Value Then rV = rdr("product_id").ToString()
                            If Not rdr("histCat") Is DBNull.Value Then aV = rdr("histCat").ToString()
                            If Not rdr("label_mode") Is DBNull.Value Then lV = rdr("label_mode").ToString()
                            If Not rdr("nameVal") Is DBNull.Value Then fV = rdr("nameVal").ToString()
                            If Not rdr("oldVal") Is DBNull.Value Then oV = rdr("oldVal").ToString()
                            If Not rdr("newVal") Is DBNull.Value Then nV = rdr("newVal").ToString()
                            If Not rdr("reason") Is DBNull.Value Then rsn = rdr("reason").ToString()
                            rows.Add(New With {
                                .dt = dtV, .user = uV, .recordId = rV, .action = aV,
                                .label = lV, .field = fV, .oldVal = oV, .newVal = nV, .reason = rsn
                            })
                        End While
                    End Using
                End Using
            End Using
        Catch
        End Try
        Return rows.ToArray()
    End Function

    <System.Web.Services.WebMethod(EnableSession:=True)>
    Public Shared Function GetTableColumns(tableName As String) As String
        Dim cs As String = "Server=10.155.128.50; Database=DB_FLP; User=DriveFLP; Password=Flpmachine@1433!; TrustServerCertificate=True"
        Try
            Dim bare As String = tableName.Replace("dbo.", "").Trim()
            Dim cols As New List(Of String)()
            Using cn As New SqlConnection(cs)
                Using cmd As New SqlCommand("SELECT COLUMN_NAME FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA='dbo' AND TABLE_NAME=@t ORDER BY ORDINAL_POSITION", cn)
                    cmd.Parameters.AddWithValue("@t", bare)
                    cn.Open()
                    Using dr As SqlDataReader = cmd.ExecuteReader()
                        While dr.Read()
                            cols.Add(dr(0).ToString())
                        End While
                    End Using
                End Using
            End Using
            Return (New JavaScriptSerializer()).Serialize(cols)
        Catch
            Return "[]"
        End Try
    End Function

    <System.Web.Services.WebMethod(EnableSession:=True)>
    Public Shared Function GetTableRows(tableName As String) As String
        Dim sess As System.Web.SessionState.HttpSessionState = System.Web.HttpContext.Current.Session
        If sess("Username") Is Nothing Then Return "[]"
        Dim cs As String = "Server=10.155.128.50; Database=DB_FLP; User=DriveFLP; Password=Flpmachine@1433!; TrustServerCertificate=True"
        Try
            If Not IsValidUploadTable(tableName) Then Return "[]"
            Dim dt As New DataTable()
            Using cn As New SqlConnection(cs)
                Using da As New SqlDataAdapter("SELECT * FROM " & tableName & " ORDER BY [Product id]", cn)
                    da.Fill(dt)
                End Using
            End Using
            Dim rowList As New List(Of Dictionary(Of String, Object))()
            For Each r As DataRow In dt.Rows
                Dim d As New Dictionary(Of String, Object)(StringComparer.OrdinalIgnoreCase)
                For Each c As DataColumn In dt.Columns
                    If r(c) Is DBNull.Value Then
                        d(c.ColumnName) = ""
                    Else
                        d(c.ColumnName) = r(c).ToString()
                    End If
                Next
                If Not d.ContainsKey("product_id") Then
                    For Each k As String In d.Keys.ToList()
                        If k.Equals("Product id", StringComparison.OrdinalIgnoreCase) Then
                            d("product_id") = d(k)
                            Exit For
                        End If
                    Next
                End If
                rowList.Add(d)
            Next
            Dim jss As New JavaScriptSerializer()
            jss.MaxJsonLength = Integer.MaxValue
            Return jss.Serialize(rowList)
        Catch
            Return "[]"
        End Try
    End Function

    <System.Web.Services.WebMethod(EnableSession:=True)>
    Public Shared Function ApplyBulkUpsert(jsonPayload As String) As String

        Dim sess As System.Web.SessionState.HttpSessionState = System.Web.HttpContext.Current.Session
        If sess("Username") Is Nothing Then Return "{""ok"":false,""error"":""auth""}"

        Dim cs As String = "Server=10.155.128.50; Database=DB_FLP; User=DriveFLP; Password=Flpmachine@1433!; TrustServerCertificate=True"

        Try
            Dim jss As New JavaScriptSerializer()
            jss.MaxJsonLength = Integer.MaxValue

            Dim payload As Dictionary(Of String, Object) = jss.Deserialize(Of Dictionary(Of String, Object))(jsonPayload)

            Dim tableName As String = payload("table").ToString()
            Dim labelMode As String = If(payload.ContainsKey("label"), payload("label").ToString(), "")

            If Not IsValidUploadTable(tableName) Then
                Return "{""ok"":false,""error"":""Invalid table""}"
            End If

            Dim rowsArr As System.Collections.ArrayList = CType(payload("rows"), System.Collections.ArrayList)
            Dim userId As String = sess("Username").ToString()

            Dim insCount As Integer = 0
            Dim updCount As Integer = 0
            Dim skipCount As Integer = 0

            ' ✅ LIST SKIPPED PRODUCT
            Dim skippedList As New List(Of String)

            Using cn As New SqlConnection(cs)
                cn.Open()
                Dim tr As SqlTransaction = cn.BeginTransaction()

                Try
                    For Each rowObj As Object In rowsArr

                        Dim rowDict As Dictionary(Of String, Object) = CType(rowObj, Dictionary(Of String, Object))
                        Dim action As String = rowDict("_action").ToString()
                        Dim pk As String = rowDict("_pk").ToString()

                        Dim pid As Integer = 0
                        Integer.TryParse(pk, pid)

                        ' ✅ VALIDASI PRODUCT LINE
                        If Not ProductExists(cn, tr, pid) Then
                            skipCount += 1
                            skippedList.Add(pk)
                            Continue For
                        End If

                        Dim dataObj As Dictionary(Of String, Object) = CType(rowDict("data"), Dictionary(Of String, Object))

                        ' ================= INSERT =================
                        If action = "INSERT" Then

                            Dim cols As New List(Of String)
                            Dim prms As New List(Of SqlParameter)

                            For Each kv In dataObj
                                cols.Add("[" & kv.Key & "]")
                                Dim val = If(kv.Value Is Nothing OrElse kv.Value.ToString() = "", DBNull.Value, kv.Value.ToString())
                                prms.Add(New SqlParameter("@p" & prms.Count, val))
                            Next

                            Using cmd As New SqlCommand(
                            "INSERT INTO " & tableName &
                            " (" & String.Join(",", cols) & ") VALUES (" &
                            String.Join(",", prms.Select(Function(p) p.ParameterName)) & ")",
                            cn, tr)

                                cmd.Parameters.AddRange(prms.ToArray())
                                cmd.ExecuteNonQuery()
                            End Using

                            InsertBulkHistory(cn, tr, userId, pk, labelMode, "bulkupload", "__INSERT__", "", pk, "Bulk upload")
                            insCount += 1

                            ' ================= UPDATE =================
                        ElseIf action = "UPDATE" Then

                            Dim changesObj As Dictionary(Of String, Object) = CType(rowDict("_changes"), Dictionary(Of String, Object))

                            Dim setClauses As New List(Of String)
                            Dim prms As New List(Of SqlParameter)

                            For Each kv In changesObj

                                Dim chg As Dictionary(Of String, Object) = CType(kv.Value, Dictionary(Of String, Object))
                                Dim newV As String = If(chg.ContainsKey("nw"), chg("nw").ToString(), "")
                                Dim oldV As String = If(chg.ContainsKey("old"), chg("old").ToString(), "")

                                setClauses.Add("[" & kv.Key & "]=@p" & prms.Count)
                                prms.Add(New SqlParameter("@p" & prms.Count, If(newV = "", DBNull.Value, newV)))

                                InsertBulkHistory(cn, tr, userId, pk, labelMode, "bulkupload", kv.Key, oldV, newV, "Bulk upload")
                            Next

                            If setClauses.Count > 0 Then
                                Using cmd As New SqlCommand(
                                "UPDATE " & tableName &
                                " SET " & String.Join(",", setClauses) &
                                " WHERE [Product id]=@pid",
                                cn, tr)

                                    cmd.Parameters.AddRange(prms.ToArray())
                                    cmd.Parameters.AddWithValue("@pid", pid)
                                    cmd.ExecuteNonQuery()
                                End Using

                                updCount += 1
                            End If
                        End If

                    Next

                    tr.Commit()

                Catch exI As Exception
                    tr.Rollback()
                    Throw exI
                End Try
            End Using

            ' ✅ RETURN DENGAN DETAIL SKIPPED
            Dim skippedJson As String = (New JavaScriptSerializer()).Serialize(skippedList)

            Return "{""ok"":true,""inserted"":" & insCount &
               ",""updated"":" & updCount &
               ",""skipped"":" & skipCount &
               ",""skippedList"":" & skippedJson &
               ",""message"":""Skipped = ProductID not found in tbl_ProductLine""}"

        Catch ex As Exception
            Dim msg As String = ex.Message.Replace(Chr(34), Chr(39))
            Return "{""ok"":false,""error"":""" & msg & """}"
        End Try

    End Function

    <System.Web.Services.WebMethod(EnableSession:=True)>
    Public Shared Function GetValidProductIDs() As String

        Dim cs As String = "Server=10.155.128.50; Database=DB_FLP; User=DriveFLP; Password=Flpmachine@1433!; TrustServerCertificate=True"

        Try
            Dim list As New List(Of Integer)

            Using cn As New SqlConnection(cs)
                Using cmd As New SqlCommand("SELECT ProductID FROM dbo.tbl_ProductLine", cn)
                    cn.Open()

                    Using rdr As SqlDataReader = cmd.ExecuteReader()
                        While rdr.Read()
                            list.Add(Convert.ToInt32(rdr("ProductID")))
                        End While
                    End Using

                End Using
            End Using

            Dim jss As New JavaScriptSerializer()
            Return jss.Serialize(list)

        Catch ex As Exception
            Return "[]"
        End Try

    End Function

    Private Shared Sub InsertBulkHistory(cn As SqlConnection, tr As SqlTransaction,
                                         userId As String, pid As String, lMode As String,
                                         hCat As String, fld As String, oldV As String,
                                         newV As String, rsn As String)
        Dim sql As String = "INSERT INTO dbo.tbl_HistoryEdit(edit_id,user_id,product_id,dateAt,label_mode,histCat,nameVal,oldVal,newVal,reason) " &
                            "VALUES(@id,@uid,@pid,@dt,@lm,@hc,@nv,@ov,@nwv,@rs)"
        Using cmd As New SqlCommand(sql, cn, tr)
            cmd.Parameters.AddWithValue("@id", Guid.NewGuid().ToString())
            cmd.Parameters.AddWithValue("@uid", userId)
            cmd.Parameters.AddWithValue("@pid", pid)
            cmd.Parameters.AddWithValue("@dt", DateTime.Now)
            cmd.Parameters.AddWithValue("@lm", lMode)
            cmd.Parameters.AddWithValue("@hc", hCat)
            cmd.Parameters.AddWithValue("@nv", fld)
            cmd.Parameters.AddWithValue("@ov", If(oldV, ""))
            cmd.Parameters.AddWithValue("@nwv", If(newV, ""))
            cmd.Parameters.AddWithValue("@rs", If(rsn, ""))
            cmd.ExecuteNonQuery()
        End Using
    End Sub

    Private Shared Function ProductExists(cn As SqlConnection, tr As SqlTransaction, pid As Integer) As Boolean
        Using cmd As New SqlCommand("SELECT 1 FROM dbo.tbl_ProductLine WHERE ProductID=@pid", cn, tr)
            cmd.Parameters.Add("@pid", SqlDbType.Int).Value = pid
            Return cmd.ExecuteScalar() IsNot Nothing
        End Using
    End Function

    Private Shared Function IsValidUploadTable(t As String) As Boolean
        Dim ok As New HashSet(Of String)(StringComparer.OrdinalIgnoreCase)
        ok.Add("dbo.tbl_lblNameplateATV") : ok.Add("dbo.tbl_lblNameplateVFS")
        ok.Add("dbo.tbl_lblNameplateVFN") : ok.Add("dbo.tbl_lblNameplateRS3")
        ok.Add("dbo.tbl_lblPackingATV") : ok.Add("dbo.tbl_lblPackingVFS")
        ok.Add("dbo.tbl_lblPackingVFN") : ok.Add("dbo.tbl_lblPackingRS3")
        Return ok.Contains(If(t, ""))
    End Function

#End Region

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Load
        If Session("Username") Is Nothing Then
            Response.Redirect("~/Pages/Auth/login.aspx")
            Return
        End If

        If Not IsPostBack Then
            ResetLabelFilters()
            pnlEditLabel.Visible = True
            pnlGridLabel.Visible = False
            pnlFilter.Visible = True
            pnlAddNewLabel.Visible = False
            btnBackAdd.Visible = False
        End If

        If IsPostBack AndAlso pnlAddLabel.Visible Then
            Dim tbl = ddlAddTable.SelectedValue
            Dim pidText = txtAddProductId.Text.Trim()
            If Not String.IsNullOrWhiteSpace(tbl) AndAlso Not String.IsNullOrWhiteSpace(pidText) Then
                Dim pid As Integer
                If Integer.TryParse(pidText, pid) Then
                    BuildAddDynamicFields(tbl, pid)
                End If
            End If
        End If

    End Sub


#Region "FILTER LABEL (no Reference)"
    Protected Sub ddlTableLabel_SelectedIndexChanged(sender As Object, e As EventArgs)
        LabelMode = Nothing
        HideAllLabelFilterPanels()
        DisableAllLabelFilterDropdowns()
        ClearAllLabelFilterSelections()
        ddlFilterByLabel.Enabled = False
        SelectItem(ddlFilterByLabel, "editlabel_default")
        If ddlTableLabel.SelectedValue IsNot Nothing AndAlso ddlTableLabel.SelectedValue <> "edit_default" Then
            If ddlTableLabel.SelectedValue.Equals("edit_nameplate", StringComparison.OrdinalIgnoreCase) Then
                LabelMode = "nameplate"
            ElseIf ddlTableLabel.SelectedValue.Equals("edit_packing", StringComparison.OrdinalIgnoreCase) Then
                LabelMode = "packing"
            End If
            If Not String.IsNullOrWhiteSpace(LabelMode) Then
                ddlFilterByLabel.Enabled = True
            End If
        End If
    End Sub

    Protected Sub ddlFilterByLabel_SelectedIndexChanged(sender As Object, e As EventArgs)
        HideAllLabelFilterPanels()
        DisableAllLabelFilterDropdowns()
        ClearAllLabelFilterSelections()
        If String.IsNullOrWhiteSpace(LabelMode) OrElse IsSelect(ddlTableLabel) OrElse IsSelect(ddlFilterByLabel, "editlabel_default") Then
            Exit Sub
        End If
        Select Case ddlFilterByLabel.SelectedValue
            Case "labelfilterby_family"
                labelfilterbyfamily.Visible = True
                ddlLabelFamily.Enabled = True
                BindLabelFamily()
            Case "labelfilterby_line"
                labelfilterbyline.Visible = True
                ddlLabelLine.Enabled = True
                BindLabelLines()
        End Select
    End Sub

    Protected Sub ddlLabelLine_SelectedIndexChanged(sender As Object, e As EventArgs)
        Dim lineCol = ddlLabelLine.SelectedValue
        If Not String.IsNullOrEmpty(lineCol) AndAlso Not IsValidProductLineColumn(lineCol) Then
            ShowToast("error", "Invalid line column.")
            SelectItem(ddlLabelLine, "")
        End If
    End Sub

    Protected Sub ddlLabelFamily_SelectedIndexChanged(sender As Object, e As EventArgs)
    End Sub

    Protected Sub btnNextLabel_Click(sender As Object, e As EventArgs)
        Try
            If String.IsNullOrWhiteSpace(LabelMode) Then
                ShowToast("error", "Please select Label type (Nameplate or Packing).")
                Exit Sub
            End If
            If IsSelect(ddlFilterByLabel, "editlabel_default") Then
                ShowToast("error", "Please select Filter by (Family or Line).")
                Exit Sub
            End If

            Dim dt As New DataTable()
            Dim infoText As String = Nothing

            If ddlFilterByLabel.SelectedValue = "labelfilterby_family" Then
                If IsSelect(ddlLabelFamily) Then
                    ShowToast("error", "Please select Family first.")
                    Exit Sub
                End If
                Dim fam As String = ddlLabelFamily.SelectedValue
                Dim tableName As String = GetLabelTableForFamily(fam)
                If String.IsNullOrWhiteSpace(tableName) Then
                    ShowToast("error", "Family prefix not recognized for selected Label mode.")
                    Exit Sub
                End If
                Dim keyCol As String = GetLabelKeyColumnName(tableName)
                Dim sql As String =
                    "SELECT DISTINCT lb.*, '" & tableName & "' AS src_table" &
                    " FROM " & tableName & " lb" &
                    " INNER JOIN dbo.tbl_ProductLine pl ON lb." & keyCol & " = pl.ProductID" &
                    " WHERE pl.Family = @fam" &
                    " ORDER BY lb." & keyCol
                Using cn As New SqlConnection(connStrP)
                    Using cmd As New SqlCommand(sql, cn)
                        cmd.Parameters.Add("@fam", SqlDbType.NVarChar, 100).Value = fam
                        Using da As New SqlDataAdapter(cmd)
                            da.Fill(dt)
                        End Using
                    End Using
                End Using
                NormalizeProductIdColumn(dt)
                infoText = "<b>Label</b>: " & If(LabelMode = "nameplate", "Nameplate", "Packing") &
                           " &nbsp; <b>Filter</b>: Family &nbsp; <b>Family</b>: " & Server.HtmlEncode(fam)

            ElseIf ddlFilterByLabel.SelectedValue = "labelfilterby_line" Then
                If IsSelect(ddlLabelLine) Then
                    ShowToast("error", "Please select Line first.")
                    Exit Sub
                End If
                Dim lineCol As String = ddlLabelLine.SelectedValue
                If Not IsValidProductLineColumn(lineCol) Then
                    ShowToast("error", "Invalid line column.")
                    Exit Sub
                End If
                Dim dtPL As New DataTable()
                Using cn As New SqlConnection(connStrP)
                    Using da As New SqlDataAdapter("SELECT ProductID, Family FROM dbo.tbl_ProductLine WHERE [" & lineCol & "] = 1", cn)
                        da.Fill(dtPL)
                    End Using
                End Using
                If dtPL.Rows.Count = 0 Then
                    gvResult.DataSource = Nothing
                    gvResult.DataBind()
                    ShowToast("success", "No data on selected line.")
                    Exit Sub
                End If
                Dim dtFinal As New DataTable()
                Dim finalSchemaInitialized As Boolean = False
                Dim added As New HashSet(Of String)(StringComparer.OrdinalIgnoreCase)
                For Each r As DataRow In dtPL.Rows
                    Dim pid As Integer = Convert.ToInt32(r("ProductID"))
                    Dim fam As String = Convert.ToString(r("Family"))
                    Dim tbl As String = GetLabelTableForFamily(fam)
                    If String.IsNullOrWhiteSpace(tbl) Then Continue For
                    Dim key As String = pid & "_" & tbl
                    If added.Contains(key) Then Continue For
                    Dim keyCol As String = GetLabelKeyColumnName(tbl)
                    Dim dtTemp As New DataTable()
                    Using cn As New SqlConnection(connStrP)
                        Using cmd As New SqlCommand("SELECT lb.*, '" & tbl & "' AS src_table FROM " & tbl & " AS lb WHERE lb." & keyCol & " = @pid", cn)
                            cmd.Parameters.Add("@pid", SqlDbType.Int).Value = pid
                            Using da As New SqlDataAdapter(cmd)
                                da.Fill(dtTemp)
                            End Using
                        End Using
                    End Using
                    If dtTemp.Rows.Count = 0 Then Continue For
                    If Not finalSchemaInitialized Then
                        For Each col As DataColumn In dtTemp.Columns
                            If Not dtFinal.Columns.Contains(col.ColumnName) Then dtFinal.Columns.Add(col.ColumnName, col.DataType)
                        Next
                        finalSchemaInitialized = True
                    Else
                        For Each col As DataColumn In dtTemp.Columns
                            If Not dtFinal.Columns.Contains(col.ColumnName) Then dtFinal.Columns.Add(col.ColumnName, col.DataType)
                        Next
                    End If
                    For Each rTmp As DataRow In dtTemp.Rows
                        Dim newRow = dtFinal.NewRow()
                        For Each col As DataColumn In dtTemp.Columns
                            newRow(col.ColumnName) = rTmp(col.ColumnName)
                        Next
                        dtFinal.Rows.Add(newRow)
                    Next
                    added.Add(key)
                Next
                NormalizeProductIdColumn(dtFinal)
                dt = dtFinal
                infoText = "<b>Label</b>: " & If(LabelMode = "nameplate", "Nameplate", "Packing") &
                           " &nbsp; <b>Filter</b>: Line &nbsp; <b>Line</b>: " & Server.HtmlEncode(lineCol)
            End If

            SaveGridData(dt)
            OriginalGridTable = dt.Copy()
            CurrentGridTable = dt.Copy()
            IsSearchActive = False
            If CurrentGridTable IsNot Nothing Then CurrentGridTable.CaseSensitive = False
            gvResult.DataSource = dt
            If dt IsNot Nothing AndAlso dt.Columns.Contains("src_table") Then
                gvResult.DataKeyNames = New String() {"product_id", "src_table"}
            Else
                gvResult.DataKeyNames = New String() {"product_id"}
            End If
            gvResult.DataBind()
            pnlGridLabel.Visible = True
            pnlFilter.Visible = False
            If liFilterInfo IsNot Nothing Then liFilterInfo.Text = infoText
            BindSearchColumns()
            ShowToast("success", "Data loaded.")
        Catch ex As Exception
            ShowToast("error", "Failed to load data. " & ex.Message)
        End Try
    End Sub
#End Region

#Region "GRID LABEL"
    Private Sub RebindGrid()
        btnNextLabel_Click(Me, EventArgs.Empty)
    End Sub

    Protected Sub gvResult_RowEditing(sender As Object, e As GridViewEditEventArgs)
        ViewState("PendingDelete_Mode") = Nothing
        ViewState("PendingDelete_ProductId") = Nothing
        ViewState("PendingDelete_Table") = Nothing
        gvResult.EditIndex = e.NewEditIndex
        If IsSearchActive Then
            gvResult.DataSource = CurrentGridTable
            gvResult.DataBind()
            Return
        End If
        RebindGrid()
    End Sub

    Protected Sub gvResult_RowCancelingEdit(sender As Object, e As GridViewCancelEditEventArgs)
        gvResult.EditIndex = -1
        If IsSearchActive Then
            gvResult.DataSource = CurrentGridTable
            gvResult.DataBind()
            Return
        End If
        RebindGrid()
    End Sub

    Protected Sub gvResult_PreRender(sender As Object, e As EventArgs)
        If gvResult.Rows.Count > 0 Then
            gvResult.UseAccessibleHeader = True
            gvResult.HeaderRow.TableSection = TableRowSection.TableHeader
        End If
    End Sub

    Protected Overrides Sub OnInit(e As EventArgs)
        MyBase.OnInit(e)
        AddHandler gvResult.PreRender, AddressOf gvResult_PreRender
    End Sub

    Protected Sub gvResult_RowUpdating(sender As Object, e As GridViewUpdateEventArgs)
        Try
            Dim productId As Integer = Convert.ToInt32(gvResult.DataKeys(e.RowIndex).Values("product_id"))
            Dim tableName As String = Convert.ToString(gvResult.DataKeys(e.RowIndex).Values("src_table"))
            ViewState("PendingUpdate_RowIndex") = e.RowIndex
            ViewState("PendingUpdate_ProductId") = productId
            ViewState("PendingUpdate_Table") = tableName
            ViewState("PendingUpdate_LabelMode") = GetLabelModeFromTable(tableName)
            Dim dict As New Dictionary(Of String, Object)
            For Each key In e.NewValues.Keys
                dict(key) = e.NewValues(key)
            Next
            ViewState("PendingUpdate_NewValues") = dict
            Dim row As GridViewRow = gvResult.Rows(e.RowIndex)
            For Each cell As TableCell In row.Cells
                For Each c As Control In cell.Controls
                    If TypeOf c Is TextBox Then
                        Dim tb As TextBox = CType(c, TextBox)
                        tb.Attributes("readonly") = "readonly"
                        tb.CssClass &= " disabled-textbox"
                    End If
                Next
            Next
            OpenReasonModal()
            e.Cancel = True
        Catch ex As Exception
            ShowToast("error", "Error preparing update: " & ex.Message)
        End Try
    End Sub

    Protected Sub gvResult_RowCreated(sender As Object, e As GridViewRowEventArgs) Handles gvResult.RowCreated
        If e.Row.RowType = DataControlRowType.Header Then
            Dim actionsColIndex As Integer = 0
            Dim productIdColIndex As Integer = -1
            For i As Integer = 0 To e.Row.Cells.Count - 1
                If e.Row.Cells(i).Text.Trim().Equals("product_id", StringComparison.OrdinalIgnoreCase) Then
                    productIdColIndex = i : Exit For
                End If
            Next
            If actionsColIndex >= 0 AndAlso actionsColIndex < e.Row.Cells.Count Then e.Row.Cells(actionsColIndex).CssClass &= " col-actions"
            If productIdColIndex >= 0 AndAlso productIdColIndex < e.Row.Cells.Count Then e.Row.Cells(productIdColIndex).CssClass &= " col-productid"
            ViewState("ActionsColIndex") = actionsColIndex
            ViewState("ProductIdColIndex") = productIdColIndex
        End If
    End Sub

    Protected Sub gvResult_RowDataBound(sender As Object, e As GridViewRowEventArgs)
        If e.Row.RowType = DataControlRowType.DataRow OrElse e.Row.RowType = DataControlRowType.Footer Then
            Dim actionsColIndex As Integer = If(ViewState("ActionsColIndex") IsNot Nothing, CInt(ViewState("ActionsColIndex")), -1)
            Dim productIdColIndex As Integer = If(ViewState("ProductIdColIndex") IsNot Nothing, CInt(ViewState("ProductIdColIndex")), -1)
            If actionsColIndex >= 0 AndAlso actionsColIndex < e.Row.Cells.Count Then e.Row.Cells(actionsColIndex).CssClass &= " col-actions"
            If productIdColIndex >= 0 AndAlso productIdColIndex < e.Row.Cells.Count Then e.Row.Cells(productIdColIndex).CssClass &= " col-productid"
        End If
        If e.Row.RowType = DataControlRowType.DataRow AndAlso (e.Row.RowState And DataControlRowState.Edit) = DataControlRowState.Edit Then
            For i As Integer = 0 To e.Row.Cells.Count - 1
                Dim tb As TextBox = TryCast(e.Row.Cells(i).Controls.OfType(Of Control)().FirstOrDefault(Function(c) TypeOf c Is TextBox), TextBox)
                If tb Is Nothing Then Continue For
                Dim colName As String = String.Empty
                If gvResult.HeaderRow IsNot Nothing AndAlso i < gvResult.HeaderRow.Cells.Count Then colName = gvResult.HeaderRow.Cells(i).Text.Trim()
                If colName.Equals("product_id", StringComparison.OrdinalIgnoreCase) OrElse colName.Equals("Product id", StringComparison.OrdinalIgnoreCase) OrElse colName.Equals("Product ID", StringComparison.OrdinalIgnoreCase) Then
                    tb.ReadOnly = True
                    tb.CssClass &= " form-control-plaintext"
                Else
                    tb.CssClass &= " form-control gv-edit-textbox"
                End If
            Next
        End If
    End Sub

    Protected Sub gvResult_RowDeleting(sender As Object, e As GridViewDeleteEventArgs) Handles gvResult.RowDeleting
        Try
            Dim productId As Integer = Convert.ToInt32(gvResult.DataKeys(e.RowIndex).Values("product_id"))
            Dim tableName As String = Convert.ToString(gvResult.DataKeys(e.RowIndex).Values("src_table"))
            ViewState("PendingDelete_ProductId") = productId
            ViewState("PendingDelete_Table") = tableName
            ViewState("PendingDelete_Mode") = "1"
            OpenReasonModal()
            e.Cancel = True
        Catch ex As Exception
            ShowToast("error", "Delete preparation failed: " & ex.Message)
        End Try
    End Sub
#End Region

#Region "TABLE LABEL FILTER"
    Private Sub BindSearchColumns()
        ddlColumnFilterLabel.Items.Clear()
        ddlColumnFilterLabel.Items.Add(New ListItem("-- Select Column --", ""))
        Dim dt = CurrentGridTable
        If dt Is Nothing OrElse dt.Columns Is Nothing Then Exit Sub
        For Each c As DataColumn In dt.Columns
            If c.ColumnName.Equals("src_table", StringComparison.OrdinalIgnoreCase) Then Continue For
            ddlColumnFilterLabel.Items.Add(New ListItem(c.ColumnName, c.ColumnName))
        Next
    End Sub

    Protected Sub btnSearchColumnLabel_Click(sender As Object, e As EventArgs)
        Try
            Dim col = ddlColumnFilterLabel.SelectedValue
            Dim keyword = txtColumnSearch.Text.Trim()
            If String.IsNullOrEmpty(col) Then ShowToast("error", "Please select a column.") : Exit Sub
            Dim baseDt = CurrentGridTable
            If baseDt Is Nothing Then ShowToast("error", "No data loaded.") : Exit Sub
            Dim dt = baseDt.Copy()
            dt.CaseSensitive = False
            Dim dv As New DataView(dt)
            Dim safe = keyword.Replace("'", "''")
            dv.RowFilter = "CONVERT([" & col & "], 'System.String') LIKE '%" & safe & "%'"
            Dim dtFiltered = dv.ToTable()
            If dtFiltered.Columns.Contains("product_id") Then
                For Each r As DataRow In dtFiltered.Rows
                    r("product_id") = Convert.ToInt32(r("product_id"))
                Next
            End If
            If Not dtFiltered.Columns.Contains("src_table") Then dtFiltered.Columns.Add("src_table", GetType(String))
            For Each r As DataRow In dtFiltered.Rows
                Dim pid = r("product_id")
                Dim rows = baseDt.Select("product_id = " & pid)
                If rows.Length > 0 Then r("src_table") = rows(0)("src_table")
            Next
            gvResult.DataKeyNames = New String() {"product_id", "src_table"}
            gvResult.DataSource = dtFiltered
            gvResult.DataBind()
            CurrentGridTable = dtFiltered.Copy()
            IsSearchActive = True
            ShowToast("success", dtFiltered.Rows.Count & " row(s) found.")
        Catch ex As Exception
            ShowToast("error", ex.Message)
        End Try
    End Sub

    Protected Sub btnClearSearch_Click(sender As Object, e As EventArgs)
        Try
            txtColumnSearch.Text = ""
            ddlColumnFilterLabel.SelectedIndex = 0
            If OriginalGridTable Is Nothing Then ShowToast("error", "No original data available.") : Return
            gvResult.DataKeyNames = New String() {"product_id", "src_table"}
            gvResult.DataSource = OriginalGridTable
            gvResult.DataBind()
            CurrentGridTable = OriginalGridTable.Copy()
            IsSearchActive = False
            ShowToast("success", "Search cleared.")
        Catch ex As Exception
            ShowToast("error", "Clear error: " & ex.Message)
        End Try
    End Sub

    Protected Sub ddlColumnFilterLabel_SelectedIndexChanged(sender As Object, e As EventArgs)
    End Sub

    Private Property IsSearchActive As Boolean
        Get
            Return If(ViewState("IsSearchActive"), False) : End Get
        Set(value As Boolean)
            ViewState("IsSearchActive") = value : End Set
    End Property

    Private Property OriginalGridTable As DataTable
        Get
            Return TryCast(ViewState("OriginalGridTable"), DataTable) : End Get
        Set(value As DataTable)
            ViewState("OriginalGridTable") = value : End Set
    End Property
#End Region

#Region "NAV"
    Protected Sub btnBack_Click(sender As Object, e As EventArgs)
        gvResult.EditIndex = -1
        pnlGridLabel.Visible = False
        pnlFilter.Visible = True
        pnlAddNewLabel.Visible = False
    End Sub

    Protected Sub btnBackAdd_Click(sender As Object, e As EventArgs)
        gvResult.EditIndex = -1
        ResetAddPanel()
        pnlEditLabel.Visible = True
        pnlFilter.Visible = True
        pnlGridLabel.Visible = False
        pnlAddNewLabel.Visible = False
        btnAddNewLabel.Visible = True
        btnBackAdd.Visible = False
    End Sub
#End Region

#Region "MODAL HISTORY"
    Private Sub EnsureHistoryCatsLoaded()
        Using con As New SqlConnection(connStrP)
            Dim dt As New DataTable()
            Using cmd As New SqlCommand("SELECT DISTINCT histCat FROM tbl_HistoryEdit WITH (NOLOCK)", con)
                Using da As New SqlDataAdapter(cmd)
                    da.Fill(dt)
                End Using
            End Using
            ddlHistCat.Items.Clear()
            ddlHistCat.Items.Add(New ListItem("-- All --", ""))
            For Each r As DataRow In dt.Rows
                Dim v = Convert.ToString(r("histCat"))
                If Not String.IsNullOrWhiteSpace(v) Then ddlHistCat.Items.Add(New ListItem(v, v))
            Next
        End Using
    End Sub

    Private Sub LoadHistory(Optional forceShowModal As Boolean = False)
        Dim cond As New List(Of String)
        Dim p As New List(Of SqlParameter)
        If Not String.IsNullOrWhiteSpace(txtHistUserId.Text) Then
            cond.Add("user_id LIKE '%' + @uid + '%'")
            p.Add(New SqlParameter("@uid", txtHistUserId.Text.Trim()))
        End If
        If Not String.IsNullOrWhiteSpace(txtHistProductId.Text) Then
            cond.Add("product_id LIKE '%' + @pid + '%'")
            p.Add(New SqlParameter("@pid", txtHistProductId.Text.Trim()))
        End If
        If Not String.IsNullOrWhiteSpace(ddlHistCat.SelectedValue) Then
            cond.Add("histCat = @hcat")
            p.Add(New SqlParameter("@hcat", ddlHistCat.SelectedValue))
        End If
        Dim dtFrom As DateTime, dtTo As DateTime
        If DateTime.TryParse(txtDateFrom.Text, dtFrom) Then cond.Add("dateAt >= @from") : p.Add(New SqlParameter("@from", dtFrom))
        If DateTime.TryParse(txtDateTo.Text, dtTo) Then cond.Add("dateAt < @to") : p.Add(New SqlParameter("@to", dtTo.AddDays(1)))
        Dim whereSql As String = If(cond.Count > 0, "WHERE " & String.Join(" AND ", cond), "")
        Dim sql As String = "SELECT user_id,product_id,dateAt,label_mode,histCat,nameVal,oldVal,newVal,reason FROM tbl_HistoryEdit WITH (NOLOCK) " & whereSql & " ORDER BY dateAt DESC"
        Using con As New SqlConnection(connStrP)
            Using cmd As New SqlCommand(sql, con)
                cmd.Parameters.AddRange(p.ToArray())
                Using da As New SqlDataAdapter(cmd)
                    Dim dt As New DataTable()
                    da.Fill(dt)
                    gvHistory.DataSource = dt
                    gvHistory.DataBind()
                End Using
            End Using
        End Using
        If forceShowModal Then
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "showHist", "showModalHistory();", True)
        End If
    End Sub

    Protected Sub btnOpenHistory_Click(sender As Object, e As EventArgs)
        LoadHistory(forceShowModal:=True)
        EnsureHistoryCatsLoaded()
    End Sub

    Protected Sub btnSearchHistory_Click(sender As Object, e As EventArgs)
        LoadHistory(forceShowModal:=True)
    End Sub

    Protected Sub btnClearHistory_Click(sender As Object, e As EventArgs)
        txtHistUserId.Text = String.Empty
        txtHistProductId.Text = String.Empty
        ddlHistCat.SelectedIndex = 0
        txtDateFrom.Text = String.Empty
        txtDateTo.Text = String.Empty
        EnsureHistoryCatsLoaded()
        LoadHistory(forceShowModal:=True)
    End Sub

    Protected Sub gvHistory_PageIndexChanging(sender As Object, e As GridViewPageEventArgs)
        gvHistory.PageIndex = e.NewPageIndex
        LoadHistory(forceShowModal:=True)
    End Sub

    Protected Sub gvHistory_PreRender(sender As Object, e As EventArgs)
        If gvResult.Rows.Count > 0 Then
            gvResult.UseAccessibleHeader = True
            gvResult.HeaderRow.TableSection = TableRowSection.TableHeader
        End If
    End Sub

    Protected Sub gvHistory_RowDataBound(sender As Object, e As GridViewRowEventArgs)
        If e.Row.RowType = DataControlRowType.DataRow OrElse e.Row.RowType = DataControlRowType.Footer Then
            Dim actionsColIndex As Integer = If(ViewState("ActionsColIndex") IsNot Nothing, CInt(ViewState("ActionsColIndex")), -1)
            Dim productIdColIndex As Integer = If(ViewState("ProductIdColIndex") IsNot Nothing, CInt(ViewState("ProductIdColIndex")), -1)
            If actionsColIndex >= 0 AndAlso actionsColIndex < e.Row.Cells.Count Then e.Row.Cells(actionsColIndex).CssClass &= " col-actions"
            If productIdColIndex >= 0 AndAlso productIdColIndex < e.Row.Cells.Count Then e.Row.Cells(productIdColIndex).CssClass &= " col-productid"
        End If
    End Sub
#End Region

#Region "MODAL STATUS DATA"
    Private Sub BindStatusGrid()
        Dim dt As New DataTable()
        Dim sql As String = "SELECT product_id,ref_name,product_line,status_nameplate,status_packing FROM dbo.vw_lblDataStatus WHERE (@pid='' OR product_id=TRY_CONVERT(int,@pid)) ORDER BY product_id"
        Using cn As New SqlConnection(connStrP)
            Using cmd As New SqlCommand(sql, cn)
                cmd.Parameters.Add("@pid", SqlDbType.NVarChar, 50).Value = txtStatusProductId.Text.Trim()
                Using da As New SqlDataAdapter(cmd)
                    da.Fill(dt)
                End Using
            End Using
        End Using
        gvStatus.DataSource = dt
        gvStatus.DataBind()
    End Sub

    Protected Sub btnOpenStatus_Click(sender As Object, e As EventArgs)
        hfModalStatusOpen.Value = "1"
        BindStatusGrid()
        OpenStatusModal()
    End Sub

    Protected Sub btnSearchStatus_Click(sender As Object, e As EventArgs)
        hfModalStatusOpen.Value = "1"
        BindStatusGrid()
        OpenStatusModal()
    End Sub

    Private Sub OpenStatusModal()
        Dim js = "document.getElementById('modalStatus').classList.add('open');"
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), Guid.NewGuid().ToString(), js, True)
    End Sub

    Protected Sub gvStatus_RowUpdating(sender As Object, e As GridViewUpdateEventArgs)
        gvStatus.EditIndex = -1
        BindStatusGrid()
        ShowToast("success", "Status updated!")
    End Sub
#End Region

#Region "MODAL REASON"
    Private Sub OpenReasonModal()
        Dim js As String = "document.getElementById('modalReason').classList.add('open');"
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "openReason", js, True)
    End Sub

    Private Sub CloseReasonModal()
        Dim js As String = "document.getElementById('modalReason').classList.remove('open');"
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "closeReason", js, True)
    End Sub

    Protected Sub btnReasonSubmit_Click(sender As Object, e As EventArgs)
        Try
            Dim reason As String = txtReason.Text.Trim()
            If reason = "" Then
                ShowToast("error", "Reason must be filled!")
                OpenReasonModal()
                Exit Sub
            End If

            If Convert.ToString(ViewState("PendingDelete_Mode")) = "1" Then
                PerformFinalDelete(reason)
                txtReason.Text = ""
                CloseReasonModal()
                RebindGrid()
                ShowToast("success", "Deleted successfully.")
                Exit Sub
            End If

            If ViewState("PendingUpdate_ProductId") Is Nothing OrElse ViewState("PendingUpdate_NewValues") Is Nothing Then
                ShowToast("error", "Session expired, please edit the row again.")
                CloseReasonModal()
                Exit Sub
            End If

            Dim productId As Integer = Convert.ToInt32(ViewState("PendingUpdate_ProductId"))
            Dim tableName As String = Convert.ToString(ViewState("PendingUpdate_Table"))
            Dim newValues As Dictionary(Of String, Object) = CType(ViewState("PendingUpdate_NewValues"), Dictionary(Of String, Object))

            PerformFinalUpdate(productId, tableName, newValues, reason)
            txtReason.Text = ""
            CloseReasonModal()
            gvResult.EditIndex = -1
            RebindGrid()
            ShowToast("success", "Updated successfully.")
        Catch ex As Exception
            ShowToast("error", "Submit failed: " & ex.Message)
        End Try
        Response.Write("CLICKED SUBMIT")
    End Sub

    Protected Sub btnReasonCancel_Click(sender As Object, e As EventArgs)
        Try
            CloseReasonModal()
            txtReason.Text = ""
            ViewState("PendingDelete_Mode") = Nothing
            ViewState("PendingDelete_ProductId") = Nothing
            ViewState("PendingDelete_Table") = Nothing
            ViewState("PendingUpdate_ProductId") = Nothing
            ViewState("PendingUpdate_Table") = Nothing
            ViewState("PendingUpdate_NewValues") = Nothing
            gvResult.EditIndex = -1
            RebindGrid()
            ShowToast("error", "Action cancelled.")
        Catch ex As Exception
            ShowToast("error", "Cancel failed: " & ex.Message)
        End Try
    End Sub

    Private Sub PerformFinalUpdate(productId As Integer, tableName As String, newValues As Dictionary(Of String, Object), reason As String)
        Dim keyCol As String = GetLabelKeyColumnName(tableName)
        Dim labelMode As String = If(ViewState("PendingUpdate_LabelMode") IsNot Nothing, ViewState("PendingUpdate_LabelMode").ToString(), "")
        Try
            Dim oldDt As New DataTable()
            Using cn As New SqlConnection(connStrP)
                Using cmd As New SqlCommand("SELECT * FROM " & tableName & " WHERE " & keyCol & "=@pid", cn)
                    cmd.Parameters.Add("@pid", SqlDbType.Int).Value = productId
                    Using da As New SqlDataAdapter(cmd) : da.Fill(oldDt) : End Using
                End Using
            End Using
            If oldDt.Rows.Count = 0 Then ShowToast("error", "Original data not found.") : Exit Sub
            Dim oldRow As DataRow = oldDt.Rows(0)
            Dim setClauses As New List(Of String)
            Dim updateParams As New List(Of SqlParameter)
            Dim changedList As New List(Of (Col As String, OldV As String, NewV As String))
            Dim pIndex As Integer = 0
            For Each col As String In newValues.Keys
                If col.Equals("product_id", StringComparison.OrdinalIgnoreCase) OrElse col.Equals("src_table", StringComparison.OrdinalIgnoreCase) Then Continue For
                If Not oldDt.Columns.Contains(col) Then Continue For
                Dim oldVal As String = If(oldRow(col) Is DBNull.Value, Nothing, oldRow(col).ToString())
                Dim newVal As String = If(newValues(col), Nothing)
                If Not String.Equals(oldVal, newVal) AndAlso Not (String.IsNullOrEmpty(oldVal) AndAlso String.IsNullOrEmpty(newVal)) Then
                    Dim pName As String = "@p" & pIndex
                    setClauses.Add("[" & col & "] = " & pName)
                    updateParams.Add(New SqlParameter(pName, If(newVal Is Nothing, DBNull.Value, newVal)))
                    changedList.Add((col, oldVal, newVal))
                    pIndex += 1
                End If
            Next
            If setClauses.Count = 0 Then ShowToast("success", "No changes detected.") : Exit Sub
            Using cn As New SqlConnection(connStrP)
                cn.Open()
                Dim tr = cn.BeginTransaction()
                Try
                    Using cmdU As New SqlCommand("UPDATE " & tableName & " SET " & String.Join(", ", setClauses) & " WHERE " & keyCol & "=@pid", cn, tr)
                        cmdU.Parameters.AddRange(updateParams.ToArray())
                        cmdU.Parameters.Add("@pid", SqlDbType.Int).Value = productId
                        cmdU.ExecuteNonQuery()
                    End Using

                    Dim userId As String = TryCast(Session("Username"), String)
                    Dim dateNow As DateTime = DateTime.Now
                    Dim sqlH As String = "INSERT INTO dbo.tbl_HistoryEdit(edit_id,user_id,product_id,dateAt,label_mode,histCat,nameVal,oldVal,newVal,reason) VALUES(@edit_id,@user_id,@product_id,@dateAt,@label_mode,@histCat,@nameVal,@oldVal,@newVal,@reason)"
                    For Each ch In changedList
                        Dim editId As String = Guid.NewGuid().ToString()
                        Using cmdH As New SqlCommand(sqlH, cn, tr)
                            cmdH.Parameters.Add("@edit_id", SqlDbType.NVarChar).Value = editId
                            cmdH.Parameters.Add("@user_id", SqlDbType.NVarChar).Value = userId
                            cmdH.Parameters.Add("@product_id", SqlDbType.Int).Value = productId
                            cmdH.Parameters.Add("@dateAt", SqlDbType.DateTime).Value = dateNow
                            cmdH.Parameters.Add("@label_mode", SqlDbType.NVarChar).Value = labelMode
                            cmdH.Parameters.Add("@histCat", SqlDbType.NVarChar).Value = "editlabel"
                            cmdH.Parameters.Add("@nameVal", SqlDbType.NVarChar).Value = ch.Col
                            cmdH.Parameters.Add("@oldVal", SqlDbType.NVarChar).Value = If(ch.OldV, "")
                            cmdH.Parameters.Add("@newVal", SqlDbType.NVarChar).Value = If(ch.NewV, "")
                            cmdH.Parameters.Add("@reason", SqlDbType.NVarChar).Value = reason
                            cmdH.ExecuteNonQuery()
                        End Using
                    Next
                    tr.Commit()
                Catch ex As Exception
                    tr.Rollback()
                    Throw
                End Try
            End Using
        Catch ex As Exception
            ShowToast("error", "Update failed: " & ex.Message)
        End Try
    End Sub

    Private Sub PerformFinalDelete(reason As String)
        Try
            Dim productId As Integer = ViewState("PendingDelete_ProductId")
            Dim tableName As String = ViewState("PendingDelete_Table")
            Dim keyCol As String = GetLabelKeyColumnName(tableName)
            Dim labelMode As String = GetLabelModeFromTable(tableName)
            Using cn As New SqlConnection(connStrP)
                cn.Open()
                Dim tr = cn.BeginTransaction()
                Try
                    Using cmd As New SqlCommand("DELETE FROM " & tableName & " WHERE " & keyCol & " = @pid", cn, tr)
                        cmd.Parameters.Add("@pid", SqlDbType.Int).Value = productId
                        cmd.ExecuteNonQuery()
                    End Using
                    Dim sqlH As String = "INSERT INTO dbo.tbl_HistoryEdit(edit_id,user_id,product_id,dateAt,label_mode,histCat,nameVal,oldVal,newVal,reason) VALUES(@edit_id,@user_id,@product_id,@dateAt,@label_mode,@histCat,@nameVal,@oldVal,@newVal,@reason)"
                    Using cmdH As New SqlCommand(sqlH, cn, tr)
                        cmdH.Parameters.Add("@edit_id", SqlDbType.NVarChar).Value = Guid.NewGuid().ToString()
                        cmdH.Parameters.Add("@user_id", SqlDbType.NVarChar).Value = Session("Username").ToString()
                        cmdH.Parameters.Add("@product_id", SqlDbType.Int).Value = productId
                        cmdH.Parameters.Add("@dateAt", SqlDbType.DateTime).Value = DateTime.Now
                        cmdH.Parameters.Add("@label_mode", SqlDbType.NVarChar).Value = labelMode
                        cmdH.Parameters.Add("@histCat", SqlDbType.NVarChar).Value = "deletelabel"
                        cmdH.Parameters.Add("@nameVal", SqlDbType.NVarChar).Value = "__DELETE__"
                        cmdH.Parameters.Add("@oldVal", SqlDbType.NVarChar).Value = productId
                        cmdH.Parameters.Add("@newVal", SqlDbType.NVarChar).Value = "-"
                        cmdH.Parameters.Add("@reason", SqlDbType.NVarChar).Value = reason
                        cmdH.ExecuteNonQuery()
                    End Using
                    tr.Commit()
                Catch ex As Exception
                    tr.Rollback()
                    Throw
                End Try
            End Using
        Catch ex As Exception
            ShowToast("error", "Delete failed: " & ex.Message)
        End Try
    End Sub
#End Region

#Region "ADD DATA LABEL"
    Protected Sub btnAddNewLabel_Click(sender As Object, e As EventArgs)
        pnlEditLabel.Visible = False
        pnlGridLabel.Visible = False
        pnlFilter.Visible = False
        pnlAddNewLabel.Visible = True
        ddlAddLabelMode.ClearSelection()
        ddlAddLabelMode.SelectedIndex = 0
        ddlAddTable.Items.Clear()
        ddlAddTable.Items.Add(New ListItem("-- Select Table --", ""))
        ddlAddTable.Enabled = False
        txtAddProductId.Text = ""
        pnlAddFields.Controls.Clear()
        pnlAddLabel.Visible = False
        ViewState("PendingDelete_Mode") = Nothing
        btnAddNewLabel.Visible = False
        btnBackAdd.Visible = True
    End Sub

    Protected Sub btnCheckAdd_Click(sender As Object, e As EventArgs)
        If String.IsNullOrWhiteSpace(ddlAddLabelMode.SelectedValue) Then ShowToast("error", "Please select Label.") : Exit Sub
        If String.IsNullOrWhiteSpace(ddlAddTable.SelectedValue) Then ShowToast("error", "Please select Table Database.") : Exit Sub
        If String.IsNullOrWhiteSpace(txtAddProductId.Text) Then ShowToast("error", "Please enter Product ID.") : Exit Sub
        Dim pid As Integer
        If Not Integer.TryParse(txtAddProductId.Text.Trim(), pid) Then ShowToast("error", "Product ID must be a number.") : Exit Sub
        Dim tbl = ddlAddTable.SelectedValue
        Dim keyCol = GetLabelKeyColumnName(tbl)
        Dim famDb As String = Nothing
        Using cn As New SqlConnection(connStrP)
            Using cmd As New SqlCommand("SELECT Family FROM dbo.tbl_ProductLine WHERE ProductID=@pid", cn)
                cmd.Parameters.Add("@pid", SqlDbType.Int).Value = pid
                cn.Open()
                Dim o = cmd.ExecuteScalar()
                If o Is Nothing Then ShowToast("error", "ProductID " & pid & " not found in ProductLine.") : Exit Sub
                famDb = o.ToString()
            End Using
        End Using
        Using cn As New SqlConnection(connStrP)
            Using cmd As New SqlCommand("SELECT 1 FROM " & tbl & " WHERE " & keyCol & "=@pid", cn)
                cmd.Parameters.Add("@pid", SqlDbType.Int).Value = pid
                cn.Open()
                If cmd.ExecuteScalar() IsNot Nothing Then ShowToast("error", "ProductID " & pid & " already exists in " & tbl & ".") : Exit Sub
            End Using
        End Using
        pnlAddLabel.Visible = True
        pnlAddFields.Visible = True
        btnAddSave.Visible = True
        lblAddWarning.Visible = False
        BuildAddDynamicFields(tbl, pid)
        ShowToast("success", "Validation OK. Please fill label fields.")
    End Sub

    Private Sub BuildAddDynamicFields(tbl As String, pid As Integer)
        pnlAddFields.Controls.Clear()
        Dim schema = GetTableSchema(tbl)
        For Each col In schema
            If col.IsIdentity Or col.IsComputed Then Continue For
            Dim wrap As New Panel() : wrap.CssClass = "form-group"
            Dim lbl As New Label() : lbl.Text = col.ColumnName : wrap.Controls.Add(lbl)
            Dim tb As New TextBox()
            tb.ID = "add_" & col.ColumnName.Replace(" ", "")
            tb.CssClass = "form-control"
            If col.ColumnName.ToLower() = "product id" Then tb.Text = pid.ToString()
            wrap.Controls.Add(tb)
            pnlAddFields.Controls.Add(wrap)
        Next
    End Sub

    Protected Sub ddlAddLabelMode_SelectedIndexChanged(sender As Object, e As EventArgs)
        ddlAddTable.Items.Clear()
        ddlAddTable.Items.Add(New ListItem("-- Select Table --", ""))
        ddlAddTable.Enabled = True
        Select Case ddlAddLabelMode.SelectedValue
            Case "packing"
                ddlAddTable.Items.Add(New ListItem("tbl_lblPackingATV", "dbo.tbl_lblPackingATV"))
                ddlAddTable.Items.Add(New ListItem("tbl_lblPackingVFS", "dbo.tbl_lblPackingVFS"))
                ddlAddTable.Items.Add(New ListItem("tbl_lblPackingVFN", "dbo.tbl_lblPackingVFN"))
                ddlAddTable.Items.Add(New ListItem("tbl_lblPackingRS3", "dbo.tbl_lblPackingRS3"))
            Case "nameplate"
                ddlAddTable.Items.Add(New ListItem("tbl_lblNameplateATV", "dbo.tbl_lblNameplateATV"))
                ddlAddTable.Items.Add(New ListItem("tbl_lblNameplateVFS", "dbo.tbl_lblNameplateVFS"))
                ddlAddTable.Items.Add(New ListItem("tbl_lblNameplateVFN", "dbo.tbl_lblNameplateVFN"))
                ddlAddTable.Items.Add(New ListItem("tbl_lblNameplateRS3", "dbo.tbl_lblNameplateRS3"))
        End Select
        pnlAddFields.Visible = False
        pnlAddLabel.Visible = False
        btnAddSave.Visible = False
        lblAddWarning.Visible = False
    End Sub

    Private Class ColumnMeta
        Public Property ColumnName As String
        Public Property DataType As String
        Public Property MaxLen As Integer
        Public Property IsNullable As Boolean
        Public Property IsIdentity As Boolean
        Public Property IsComputed As Boolean
    End Class

    Private Function GetTableSchema(tableName As String) As List(Of ColumnMeta)
        Dim list As New List(Of ColumnMeta)
        Dim bare = tableName.Replace("dbo.", "").Trim()
        Dim sql As String = "SELECT c.COLUMN_NAME,c.DATA_TYPE,ISNULL(c.CHARACTER_MAXIMUM_LENGTH,-1) AS MaxLen," &
                            "CASE WHEN c.IS_NULLABLE='YES' THEN 1 ELSE 0 END AS IsNullable," &
                            "COLUMNPROPERTY(OBJECT_ID(QUOTENAME(TABLE_SCHEMA)+'.'+QUOTENAME(TABLE_NAME)),c.COLUMN_NAME,'IsIdentity') AS IsIdentity," &
                            "COLUMNPROPERTY(OBJECT_ID(QUOTENAME(TABLE_SCHEMA)+'.'+QUOTENAME(TABLE_NAME)),c.COLUMN_NAME,'IsComputed') AS IsComputed " &
                            "FROM INFORMATION_SCHEMA.COLUMNS c WHERE c.TABLE_SCHEMA='dbo' AND c.TABLE_NAME=@tbl ORDER BY c.ORDINAL_POSITION"
        Using cn As New SqlConnection(connStrP)
            Using cmd As New SqlCommand(sql, cn)
                cmd.Parameters.Add("@tbl", SqlDbType.NVarChar, 200).Value = bare
                cn.Open()
                Using rd = cmd.ExecuteReader()
                    While rd.Read()
                        list.Add(New ColumnMeta With {
                            .ColumnName = rd("COLUMN_NAME").ToString(), .DataType = rd("DATA_TYPE").ToString(),
                            .MaxLen = Convert.ToInt32(rd("MaxLen")), .IsNullable = Convert.ToInt32(rd("IsNullable")) = 1,
                            .IsIdentity = Convert.ToInt32(rd("IsIdentity")) = 1, .IsComputed = Convert.ToInt32(rd("IsComputed")) = 1
                        })
                    End While
                End Using
            End Using
        End Using
        Return list
    End Function

    Protected Sub btnAddSave_Click(sender As Object, e As EventArgs)
        Try
            Dim mode = ddlAddLabelMode.SelectedValue
            Dim tableName = ddlAddTable.SelectedValue
            If String.IsNullOrWhiteSpace(mode) Then ShowToast("error", "Please select Label.") : Exit Sub
            If String.IsNullOrWhiteSpace(tableName) Then ShowToast("error", "Please select Table Database.") : Exit Sub
            Dim pid As Integer
            If Not Integer.TryParse(txtAddProductId.Text.Trim(), pid) Then ShowToast("error", "Product ID must be numeric.") : Exit Sub
            Dim existsPL As Boolean = False
            Using cn As New SqlConnection(connStrP)
                Using cmd As New SqlCommand("SELECT 1 FROM dbo.tbl_ProductLine WHERE ProductID=@pid", cn)
                    cmd.Parameters.Add("@pid", SqlDbType.Int).Value = pid
                    cn.Open()
                    existsPL = (cmd.ExecuteScalar() IsNot Nothing)
                End Using
            End Using
            If Not existsPL Then ShowToast("error", "ProductID " & pid & " not found in ProductLine.") : Exit Sub
            Dim keyCol As String = GetLabelKeyColumnName(tableName)
            Using cn As New SqlConnection(connStrP)
                Using cmd As New SqlCommand("SELECT 1 FROM " & tableName & " WHERE " & keyCol & "=@pid", cn)
                    cmd.Parameters.Add("@pid", SqlDbType.Int).Value = pid
                    cn.Open()
                    If cmd.ExecuteScalar() IsNot Nothing Then ShowToast("error", "ProductID " & pid & " already exists in " & tableName & ".") : Exit Sub
                End Using
            End Using
            Dim schema = GetTableSchema(tableName)
            Dim cols As New List(Of String), vals As New List(Of String), prms As New List(Of SqlParameter)
            For Each col In schema
                If col.IsIdentity Or col.IsComputed Then Continue For
                Dim ctrlId = "add_" & col.ColumnName.Replace(" ", "")
                Dim tb As TextBox = TryCast(pnlAddFields.FindControl(ctrlId), TextBox)
                Dim valueStr As String = If(tb Is Nothing, "", tb.Text.Trim())
                If col.ColumnName.Equals("Product id", StringComparison.OrdinalIgnoreCase) Then valueStr = pid.ToString()
                If col.IsNullable AndAlso valueStr = "" AndAlso Not col.ColumnName.Equals("Product id", StringComparison.OrdinalIgnoreCase) Then Continue For
                cols.Add("[" & col.ColumnName & "]")
                Dim pName = "@p" & prms.Count
                vals.Add(pName)
                prms.Add(BuildSqlParameter(pName, col, valueStr))
            Next
            If cols.Count = 0 Then ShowToast("error", "No valid data to insert.") : Exit Sub
            Using cn As New SqlConnection(connStrP)
                cn.Open()
                Dim tr = cn.BeginTransaction()
                Try
                    Using cmd As New SqlCommand("INSERT INTO " & tableName & " (" & String.Join(",", cols) & ") VALUES (" & String.Join(",", vals) & ")", cn, tr)
                        cmd.Parameters.AddRange(prms.ToArray())
                        cmd.ExecuteNonQuery()
                    End Using
                    tr.Commit()
                Catch ex As Exception
                    tr.Rollback()
                    ShowToast("error", "INSERT FAILED: " & ex.Message)
                    Exit Sub
                End Try
                Dim sqlHi As String = "INSERT INTO dbo.tbl_HistoryEdit(edit_id,user_id,product_id,dateAt,label_mode,histCat,nameVal,oldVal,newVal,reason) VALUES(@edit_id,@user_id,@product_id,@dateAt,@label_mode,@histCat,@nameVal,@oldVal,@newVal,@reason)"
                Using cmdH As New SqlCommand(sqlHi, cn)
                    cmdH.Parameters.AddWithValue("@edit_id", Guid.NewGuid().ToString())
                    cmdH.Parameters.AddWithValue("@user_id", Session("Username").ToString())
                    cmdH.Parameters.AddWithValue("@product_id", pid)
                    cmdH.Parameters.AddWithValue("@dateAt", DateTime.Now)
                    cmdH.Parameters.AddWithValue("@label_mode", mode)
                    cmdH.Parameters.AddWithValue("@histCat", "addlabel")
                    cmdH.Parameters.AddWithValue("@nameVal", "__ADD__")
                    cmdH.Parameters.AddWithValue("@oldVal", "-")
                    cmdH.Parameters.AddWithValue("@newVal", pid)
                    cmdH.Parameters.AddWithValue("@reason", "New Ref")
                    cmdH.ExecuteNonQuery()
                End Using
            End Using
            ResetAddPanel()
            ShowToast("success", "Data inserted successfully.")
        Catch ex As Exception
            ShowToast("error", "Add failed: " & ex.Message)
        End Try
    End Sub

    Private Function BuildSqlParameter(pName As String, meta As ColumnMeta, val As String) As SqlParameter
        Dim p As SqlParameter
        Select Case meta.DataType.ToLowerInvariant()
            Case "int" : p = New SqlParameter(pName, SqlDbType.Int) : Dim iv As Integer : p.Value = If(Integer.TryParse(val, iv), CType(iv, Object), If(meta.IsNullable, DBNull.Value, 0))
            Case "bigint" : p = New SqlParameter(pName, SqlDbType.BigInt) : Dim lv As Long : p.Value = If(Long.TryParse(val, lv), CType(lv, Object), If(meta.IsNullable, DBNull.Value, 0L))
            Case "bit"
                p = New SqlParameter(pName, SqlDbType.Bit)
                If val IsNot Nothing AndAlso (val = "1" OrElse val.Equals("true", StringComparison.OrdinalIgnoreCase)) Then
                    p.Value = True
                ElseIf val IsNot Nothing AndAlso (val = "0" OrElse val.Equals("false", StringComparison.OrdinalIgnoreCase)) Then
                    p.Value = False
                Else p.Value = If(meta.IsNullable, DBNull.Value, False)
                End If
            Case "decimal", "numeric" : p = New SqlParameter(pName, SqlDbType.Decimal) : Dim dv As Decimal : p.Value = If(Decimal.TryParse(val, dv), CType(dv, Object), If(meta.IsNullable, DBNull.Value, 0D))
            Case "float" : p = New SqlParameter(pName, SqlDbType.Float) : Dim fv As Double : p.Value = If(Double.TryParse(val, fv), CType(fv, Object), If(meta.IsNullable, DBNull.Value, 0R))
            Case "datetime", "smalldatetime", "datetime2", "date" : p = New SqlParameter(pName, SqlDbType.DateTime) : Dim dtV As DateTime : p.Value = If(DateTime.TryParse(val, dtV), CType(dtV, Object), If(meta.IsNullable, DBNull.Value, DateTime.MinValue))
            Case Else : p = New SqlParameter(pName, SqlDbType.NVarChar) : p.Value = If(String.IsNullOrEmpty(val), If(meta.IsNullable, DBNull.Value, ""), val)
        End Select
        Return p
    End Function

    Protected Sub btnAddCancel_Click(sender As Object, e As EventArgs)
        ResetAddPanel()
        If gvResult.Rows.Count > 0 Then
            pnlGridLabel.Visible = True
        Else pnlEditLabel.Visible = True : pnlFilter.Visible = True : pnlAddNewLabel.Visible = False
        End If
    End Sub

    Private Sub ResetAddPanel()
        pnlAddNewLabel.Visible = True
        ddlAddLabelMode.ClearSelection() : ddlAddLabelMode.SelectedIndex = 0
        ddlAddTable.Items.Clear() : ddlAddTable.Items.Add(New ListItem("-- Select Table --", "")) : ddlAddTable.Enabled = False
        txtAddProductId.Text = "" : pnlAddFields.Controls.Clear() : pnlAddLabel.Visible = False
    End Sub

#End Region

#Region "HELPERS - LABEL"
    Private Sub ResetLabelFilters()
        ddlFilterByLabel.Enabled = False
        HideAllLabelFilterPanels()
        DisableAllLabelFilterDropdowns()
        EnsureDefault(ddlTableLabel, "-- Select Label --", "edit_default") : SelectItem(ddlTableLabel, "edit_default")
        EnsureDefault(ddlFilterByLabel, "-- Select Filter --", "editlabel_default") : SelectItem(ddlFilterByLabel, "editlabel_default")
        ClearAllLabelFilterSelections()
        LabelMode = Nothing
    End Sub

    Private Sub HideAllLabelFilterPanels()
        labelfilterbyline.Visible = False
        labelfilterbyfamily.Visible = False
    End Sub

    Private Sub DisableAllLabelFilterDropdowns()
        ddlLabelLine.Enabled = False
        ddlLabelFamily.Enabled = False
    End Sub

    Private Sub ClearAllLabelFilterSelections()
        EnsureDefault(ddlLabelLine, "-- Select Line --", "") : EnsureDefault(ddlLabelFamily, "-- Select Family --", "")
        SelectItem(ddlLabelLine, "") : SelectItem(ddlLabelFamily, "")
    End Sub

    Private Sub BindLabelLines()
        ddlLabelLine.Items.Clear()
        ddlLabelLine.Items.Add(New ListItem("-- Select Line --", ""))
        For Each col In GetProductLineColumns()
            If Not col.Name.Equals("Ref_Name", StringComparison.OrdinalIgnoreCase) AndAlso Not col.Name.Equals("ProductID", StringComparison.OrdinalIgnoreCase) Then
                ddlLabelLine.Items.Add(New ListItem(col.Name, col.Name))
            End If
        Next
    End Sub

    Private Function GetProductLineColumns() As List(Of (Name As String, Ord As Integer))
        Dim result As New List(Of (Name As String, Ord As Integer))()
        Using cn As New SqlConnection(connStrP)
            Using cmd As New SqlCommand("SELECT COLUMN_NAME,ORDINAL_POSITION FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME='tbl_ProductLine' AND TABLE_SCHEMA='dbo' ORDER BY ORDINAL_POSITION", cn)
                cn.Open()
                Using rd = cmd.ExecuteReader()
                    While rd.Read()
                        result.Add((rd("COLUMN_NAME").ToString(), Convert.ToInt32(rd("ORDINAL_POSITION"))))
                    End While
                End Using
            End Using
        End Using
        Return result
    End Function

    Private Function IsValidProductLineColumn(columnName As String) As Boolean
        Return GetProductLineColumns().Select(Function(c) c.Name).ToHashSet(StringComparer.OrdinalIgnoreCase).Contains(columnName)
    End Function

    Private Sub BindLabelFamily()
        ddlLabelFamily.Items.Clear()
        ddlLabelFamily.Items.Add(New ListItem("-- Select Family --", ""))
        Using cn As New SqlConnection(connStrP)
            Using cmd As New SqlCommand("SELECT DISTINCT Family FROM dbo.tbl_ProductLine WHERE Family IS NOT NULL AND LTRIM(RTRIM(Family))<>'' ORDER BY Family", cn)
                cn.Open()
                Using rd = cmd.ExecuteReader()
                    While rd.Read()
                        Dim fam = rd("Family").ToString()
                        ddlLabelFamily.Items.Add(New ListItem(fam, fam))
                    End While
                End Using
            End Using
        End Using
    End Sub

    Private Function GetLabelTableForFamily(family As String) As String
        If String.IsNullOrWhiteSpace(family) OrElse String.IsNullOrWhiteSpace(LabelMode) Then Return Nothing
        Dim fam = family.Trim()
        Dim isC = fam.StartsWith("C-", StringComparison.OrdinalIgnoreCase)
        Dim isVFS = fam.StartsWith("VFS", StringComparison.OrdinalIgnoreCase)
        Dim isVFN = fam.StartsWith("VFN", StringComparison.OrdinalIgnoreCase)
        Dim isB = fam.StartsWith("B-", StringComparison.OrdinalIgnoreCase)
        If LabelMode.Equals("packing", StringComparison.OrdinalIgnoreCase) Then
            If isC Then Return "dbo.tbl_lblPackingATV"
            If isVFS Then Return "dbo.tbl_lblPackingVFS"
            If isVFN Then Return "dbo.tbl_lblPackingVFN"
            If isB Then Return "dbo.tbl_lblPackingRS3"
        ElseIf LabelMode.Equals("nameplate", StringComparison.OrdinalIgnoreCase) Then
            If isC Then Return "dbo.tbl_lblNameplateATV"
            If isVFS Then Return "dbo.tbl_lblNameplateVFS"
            If isVFN Then Return "dbo.tbl_lblNameplateVFN"
            If isB Then Return "dbo.tbl_lblNameplateRS3"
        End If
        Return Nothing
    End Function

    Private Function GetLabelKeyColumnName(tableName As String) As String
        Return "[Product id]"
    End Function

    Private Sub NormalizeProductIdColumn(dt As DataTable)
        If dt Is Nothing OrElse dt.Columns Is Nothing Then Exit Sub
        Dim found As DataColumn = Nothing
        For Each name In New String() {"product_id", "Product id", "Product ID", "ProductId", "ProductID"}
            For Each c As DataColumn In dt.Columns
                If c.ColumnName.Equals(name, StringComparison.OrdinalIgnoreCase) Then found = c : Exit For
            Next
            If found IsNot Nothing Then Exit For
        Next
        If found Is Nothing Then Exit Sub
        If Not found.ColumnName.Equals("product_id", StringComparison.OrdinalIgnoreCase) Then
            If dt.Columns.Contains("product_id") Then
                For Each r As DataRow In dt.Rows : r("product_id") = r(found) : Next
                dt.Columns.Remove(found)
            Else
                found.ColumnName = "product_id"
            End If
        End If
    End Sub

    Private Property CurrentGridTable As DataTable
        Get
            Return TryCast(ViewState("CurrentGridTable"), DataTable) : End Get
        Set(value As DataTable)
            ViewState("CurrentGridTable") = value : End Set
    End Property

    Private Sub SaveGridData(dt As DataTable)
        If dt Is Nothing Then CurrentGridTable = Nothing Else CurrentGridTable = dt.Copy()
    End Sub

    Private Function GetLabelModeFromTable(srcTable As String) As String
        If String.IsNullOrEmpty(srcTable) Then Return ""
        srcTable = srcTable.ToLower()
        If srcTable.Contains("packing") Then Return "Packing"
        If srcTable.Contains("nameplate") Then Return "Nameplate"
        Return ""
    End Function

    Private Property LabelMode As String
        Get
            Return TryCast(ViewState("LabelMode"), String) : End Get
        Set(value As String)
            ViewState("LabelMode") = value : End Set
    End Property
#End Region

#Region "TOAST"
    Private Sub ShowToast(t As String, msg As String)
        Dim safeT As String = If(t, "").Replace("\", "\\").Replace("'", "\'")
        Dim safeM As String = If(msg, "").Replace("\", "\\").Replace("'", "\'").Replace(vbCrLf, "\n").Replace(vbLf, "\n")
        Dim js As String = "showToast('" & safeT & "','" & safeM & "');"
        Dim sm = ScriptManager.GetCurrent(Me.Page)
        If sm IsNot Nothing AndAlso sm.IsInAsyncPostBack Then
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), Guid.NewGuid().ToString(), js, True)
        Else
            ClientScript.RegisterStartupScript(Me.GetType(), Guid.NewGuid().ToString(), js, True)
        End If
    End Sub
#End Region

#Region "GENERIC UI HELPERS"
    Private Shared Function IsSelect(ddl As DropDownList, Optional defaultValue As String = "") As Boolean
        If ddl Is Nothing Then Return True
        Dim v = If(ddl.SelectedValue, "").Trim()
        Return String.Equals(v, defaultValue, StringComparison.OrdinalIgnoreCase) OrElse String.IsNullOrEmpty(v)
    End Function

    Private Shared Sub EnsureDefault(ddl As DropDownList, text As String, value As String)
        If ddl Is Nothing Then Exit Sub
        If ddl.Items.FindByValue(value) Is Nothing Then ddl.Items.Insert(0, New ListItem(text, value))
    End Sub

    Private Shared Sub SelectItem(ddl As DropDownList, value As String)
        If ddl Is Nothing Then Exit Sub
        Dim it = ddl.Items.FindByValue(value)
        ddl.ClearSelection()
        If it IsNot Nothing Then it.Selected = True
    End Sub
#End Region

End Class