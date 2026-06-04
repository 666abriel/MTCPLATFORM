Imports System
Imports System.Data
Imports System.Data.SqlClient
Imports System.Configuration
Imports System.Web
Imports System.Web.UI
Imports System.Web.UI.WebControls
Imports System.Web.Services

Partial Public Class equipmentlist
    Inherits System.Web.UI.Page

    ' ──────────────────────────────────────────────────
    ' DB + SESSION
    ' ──────────────────────────────────────────────────
    Private Shared ReadOnly CS As String = "Server=10.155.128.50; Database=DB_Drive1; User=automation; Password=Pass1234; TrustServerCertificate=True"

    Private ReadOnly Property UserId As String
        Get
            Return If(HttpContext.Current.Session("user_id") IsNot Nothing,
                      HttpContext.Current.Session("user_id").ToString(), "system")
        End Get
    End Property

    Private ReadOnly DefaultCats As String() = {"Equipment", "PC", "Robot Solder", "ISD", "Printer"}

    ' ──────────────────────────────────────────────────
    ' ASPX HELPERS  (called from data-binding)
    ' ──────────────────────────────────────────────────
    Public Function HtmlEnc(o As Object) As String
        If o Is Nothing OrElse o Is DBNull.Value Then Return ""
        Return HttpUtility.HtmlEncode(o.ToString())
    End Function

    Public Function HtmlAttr(o As Object) As String
        If o Is Nothing OrElse o Is DBNull.Value Then Return ""
        Return HttpUtility.HtmlAttributeEncode(o.ToString())
    End Function

    Public Function CatBadge(cat As String) As String
        Return "<span class='cbadge " & CatCss(cat) & "'><i class='bi " & CatIcon(cat) & "'></i>" & HttpUtility.HtmlEncode(cat) & "</span>"
    End Function

    Public Function CatBadgeSmall(cat As String) As String
        Return "<span class='cbadge " & CatCss(cat) & "' style='padding:2px 5px;font-size:10px;'><i class='bi " & CatIcon(cat) & "'></i></span>"
    End Function

    Public Function CatCss(cat As String) As String
        Select Case cat
            Case "PC" : Return "cb-pc"
            Case "Robot Solder" : Return "cb-rob"
            Case "ISD" : Return "cb-isd"
            Case "Printer" : Return "cb-pr"
            Case "Equipment" : Return "cb-eq"
            Case Else : Return "cb-oth"
        End Select
    End Function

    Public Function CatIcon(cat As String) As String
        Select Case cat
            Case "PC" : Return "bi-pc-display"
            Case "Robot Solder" : Return "bi-robot"
            Case "ISD" : Return "bi-camera"
            Case "Printer" : Return "bi-printer"
            Case "Equipment" : Return "bi-tools"
            Case Else : Return "bi-box"
        End Select
    End Function

    Private Function S(o As Object) As String
        Return If(o Is Nothing OrElse o Is DBNull.Value, "", o.ToString())
    End Function

    Private Function DbV(s As String) As Object
        Return If(String.IsNullOrWhiteSpace(s), DBNull.Value, CObj(s.Trim()))
    End Function

    ' ──────────────────────────────────────────────────
    ' PAGE LOAD
    ' ──────────────────────────────────────────────────
    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load
        If Session("Username") Is Nothing Then
            Response.Redirect("~/Pages/Auth/login.aspx")
            Return
        End If

        EnsureTables()
        If Not IsPostBack Then
            PopulateLineDDLs()
            PopulateCatDDLs()
            LoadEquipment()
            LoadSummary()

            ' ADD
            Dim stAdd = Request.Form(ddlAddStation.UniqueID)
            If Not String.IsNullOrEmpty(stAdd) Then
                ddlAddStation.Items.Clear()
                ddlAddStation.Items.Add(New ListItem("-- Select Station --", ""))
                ddlAddStation.Items.Add(New ListItem(stAdd, stAdd))
                ddlAddStation.SelectedValue = stAdd
            End If

            ' EDIT
            Dim stEdit = Request.Form(ddlEditStation.UniqueID)
            If Not String.IsNullOrEmpty(stEdit) Then
                ddlEditStation.Items.Clear()
                ddlEditStation.Items.Add(New ListItem("-- Select Station --", ""))
                ddlEditStation.Items.Add(New ListItem(stEdit, stEdit))
                ddlEditStation.SelectedValue = stEdit
            End If

        End If
    End Sub

    ' ──────────────────────────────────────────────────
    ' ENSURE TABLES
    ' ──────────────────────────────────────────────────
    Private Sub EnsureTables()
        Using cn As New SqlConnection(CS)
            cn.Open()
            ' Category table
            Using cmdE1 As New SqlCommand(
                "IF OBJECT_ID('tbl_EquipCategory','U') IS NULL CREATE TABLE tbl_EquipCategory(cat_id INT IDENTITY(1,1) PRIMARY KEY, cat_name NVARCHAR(100) NOT NULL UNIQUE)", cn)
                cmdE1.ExecuteNonQuery()
            End Using

            ' Seed defaults
            Dim cntSeed = CInt(New SqlCommand("SELECT COUNT(*) FROM tbl_EquipCategory", cn).ExecuteScalar())
            Dim cnt = cntSeed
            If cnt = 0 Then
                For Each c As String In DefaultCats
                    Using cmd As New SqlCommand(
                        "INSERT INTO tbl_EquipCategory(cat_name)
                         SELECT @n WHERE NOT EXISTS(
                             SELECT 1 FROM tbl_EquipCategory WHERE cat_name=@n)", cn)
                        cmd.Parameters.AddWithValue("@n", c)
                        cmd.ExecuteNonQuery()
                    End Using
                Next
            End If

            ' HistoryWeb table
            Using cmdE2 As New SqlCommand(
                "IF OBJECT_ID('tbl_HistoryWeb','U') IS NULL CREATE TABLE tbl_HistoryWeb(edit_id NVARCHAR(MAX),user_id NVARCHAR(MAX),product_id NVARCHAR(MAX),dateAt DATETIME DEFAULT GETDATE(),pageCat NVARCHAR(MAX),histCat NVARCHAR(MAX),nameVal NVARCHAR(MAX),oldVal NVARCHAR(MAX),newVal NVARCHAR(MAX))", cn)
                cmdE2.ExecuteNonQuery()
            End Using

            ' Equipment table
            Using cmdE3 As New SqlCommand(
                "IF OBJECT_ID('tbl_Equipment','U') IS NULL CREATE TABLE tbl_Equipment(equip_id NVARCHAR(MAX),line NVARCHAR(MAX),station NVARCHAR(MAX),category NVARCHAR(MAX),name NVARCHAR(MAX),brand NVARCHAR(MAX),model NVARCHAR(MAX),asset_no NVARCHAR(MAX),amount INT DEFAULT 1,remark NVARCHAR(MAX),note NVARCHAR(MAX),created_by NVARCHAR(MAX),created_at DATETIME DEFAULT GETDATE(),updated_by NVARCHAR(MAX),updated_at DATETIME)", cn)
                cmdE3.ExecuteNonQuery()
            End Using
        End Using
    End Sub

    ' ──────────────────────────────────────────────────
    ' LINE / STATION DDL POPULATION
    ' ──────────────────────────────────────────────────
    Private Function GetLinesTable() As DataTable
        Dim dt As New DataTable()
        Using cn As New SqlConnection(CS)
            cn.Open()
            Try
                Dim daLine As New SqlDataAdapter(
                "SELECT DISTINCT Line FROM tbl_Line WHERE Line IS NOT NULL ORDER BY Line", cn)
                daLine.Fill(dt)
            Catch
                dt.Clear()
                Dim daEquip As New SqlDataAdapter(
                    "SELECT DISTINCT line FROM tbl_Equipment WHERE line IS NOT NULL ORDER BY line", cn)
                daEquip.Fill(dt)
            End Try
        End Using
        Return dt
    End Function

    Private Sub PopulateLineDDLs()
        Dim dt As DataTable = GetLinesTable()
        Dim _lineDdls() As DropDownList = {ddlAddLine, ddlEditLine, ddlFltLine}
        For Each ddl As DropDownList In _lineDdls
            Dim saved = ddl.SelectedValue
            ddl.Items.Clear()
            ddl.Items.Add(New ListItem(
                If(ddl.ID = "ddlFltLine", "All Lines", "-- Select Line --"), ""))
            For Each r As DataRow In dt.Rows
                ddl.Items.Add(New ListItem(r(0).ToString(), r(0).ToString()))
            Next
            If ddl.Items.FindByValue(saved) IsNot Nothing Then ddl.SelectedValue = saved
        Next
        ' Disable station DDLs until line chosen
        ddlAddStation.Enabled = False
        ddlEditStation.Enabled = False
    End Sub

    Private Sub PopulateCatDDLs()
        Dim _catDdls() As DropDownList = {ddlAddCategory, ddlEditCategory}
        For Each ddl As DropDownList In _catDdls
            Dim saved = ddl.SelectedValue
            ddl.Items.Clear()
            ddl.Items.Add(New ListItem("-- Select --", ""))
            Using cn As New SqlConnection(CS)
                cn.Open()
                Dim rdr = New SqlCommand(
                    "SELECT cat_name FROM tbl_EquipCategory ORDER BY cat_name", cn).ExecuteReader()
                While rdr.Read()
                    ddl.Items.Add(New ListItem(rdr(0).ToString(), rdr(0).ToString()))
                End While
            End Using
            If ddl.Items.FindByValue(saved) IsNot Nothing Then ddl.SelectedValue = saved
        Next
    End Sub

    ' ──────────────────────────────────────────────────
    ' PAGE METHOD — Get stations for a line  (AJAX, zero postback)
    ' Called from JS: PageMethods.GetStations(line, onSuccess, onError)
    ' ──────────────────────────────────────────────────
    <WebMethod()>
    Public Shared Function GetStations(line As String) As String()
        Dim list As New System.Collections.Generic.List(Of String)
        Using cn As New SqlConnection(CS)
            cn.Open()
            Try
                Using cmd As New SqlCommand(
                    "SELECT DISTINCT Station_Code FROM tbl_Line
                     WHERE Line=@l AND Station_Code IS NOT NULL
                     ORDER BY Station_Code", cn)
                    cmd.Parameters.AddWithValue("@l", line)
                    Dim rdr = cmd.ExecuteReader()
                    While rdr.Read() : list.Add(rdr(0).ToString()) : End While
                End Using
            Catch
                Using cmd As New SqlCommand(
                    "SELECT DISTINCT station FROM tbl_Equipment
                     WHERE line=@l AND station IS NOT NULL
                     ORDER BY station", cn)
                    cmd.Parameters.AddWithValue("@l", line)
                    Dim rdr = cmd.ExecuteReader()
                    While rdr.Read() : list.Add(rdr(0).ToString()) : End While
                End Using
            End Try
        End Using
        Return list.ToArray()
    End Function

    ' ──────────────────────────────────────────────────
    ' PAGE METHOD — Get change log as JSON  (AJAX)
    ' ──────────────────────────────────────────────────
    <WebMethod()>
    Public Shared Function GetHistory() As Object
        Dim rows As New System.Collections.Generic.List(Of Object)
        Using cn As New SqlConnection(CS)
            cn.Open()
            Using cmd As New SqlCommand(
                "SELECT TOP 500 " &
                "    h.dateAt, h.user_id, h.histCat, h.nameVal, h.oldVal, h.newVal, " &
                "    ISNULL(eq.name, h.product_id) AS equip_name " &
                "FROM tbl_HistoryWeb h " &
                "LEFT JOIN tbl_Equipment eq ON eq.equip_id = h.product_id " &
                "WHERE h.pageCat='Equipment' " &
                "ORDER BY h.dateAt DESC", cn)
                Dim rdr = cmd.ExecuteReader()
                While rdr.Read()
                    ' FIX: format dateAt as ISO string so JS new Date() works in all browsers
                    Dim dtVal As String = ""
                    If rdr("dateAt") IsNot DBNull.Value Then
                        dtVal = DirectCast(rdr("dateAt"), DateTime).ToString("yyyy-MM-dd HH:mm:ss")
                    End If
                    rows.Add(New With {
                        .dt = dtVal,
                        .user = S2(rdr("user_id")),
                        .action = S2(rdr("histCat")),
                        .equip = S2(rdr("equip_name")),
                        .field = S2(rdr("nameVal")),
                        .oldVal = S2(rdr("oldVal")),
                        .newVal = S2(rdr("newVal"))
                    })
                End While
            End Using
        End Using
        Return rows
    End Function

    Private Shared Function S2(o As Object) As String
        Return If(o Is DBNull.Value, "", o.ToString())
    End Function

    ' ──────────────────────────────────────────────────
    ' PAGE METHOD — Get categories  (AJAX)
    ' ──────────────────────────────────────────────────
    <WebMethod()>
    Public Shared Function GetCategories() As String()
        Dim list As New System.Collections.Generic.List(Of String)
        Using cn As New SqlConnection(CS)
            cn.Open()
            Dim rdr = New SqlCommand(
                "SELECT cat_name FROM tbl_EquipCategory ORDER BY cat_name", cn).ExecuteReader()
            While rdr.Read() : list.Add(rdr(0).ToString()) : End While
        End Using
        Return list.ToArray()
    End Function

    ' ──────────────────────────────────────────────────
    ' PAGE METHOD — Add category  (AJAX)
    ' Returns: "OK:CatName" or "ERR:message"
    ' ──────────────────────────────────────────────────
    <WebMethod()>
    Public Shared Function AddCategory(catName As String) As String
        catName = If(catName, "").Trim()
        If String.IsNullOrEmpty(catName) Then Return "ERR:Category name cannot be empty."
        Using cn As New SqlConnection(CS)
            cn.Open()
            Dim cmdChk1 As New SqlCommand(
                "SELECT COUNT(*) FROM tbl_EquipCategory WHERE LOWER(cat_name)=LOWER(@n)", cn)
            cmdChk1.Parameters.AddWithValue("@n", catName)
            Dim cnt = CInt(cmdChk1.ExecuteScalar())
            If cnt > 0 Then Return "ERR:Category '" & catName & "' already exists."
            Using cmd As New SqlCommand(
                "INSERT INTO tbl_EquipCategory(cat_name) VALUES(@n)", cn)
                cmd.Parameters.AddWithValue("@n", catName)
                cmd.ExecuteNonQuery()
            End Using
        End Using
        Return "OK:" & catName
    End Function

    ' ──────────────────────────────────────────────────
    ' PAGE METHOD — Delete category  (AJAX)
    ' ──────────────────────────────────────────────────
    <WebMethod()>
    Public Shared Function DeleteCategory(catName As String) As String
        Using cn As New SqlConnection(CS)
            cn.Open()
            Dim cmdChk2 As New SqlCommand(
                "SELECT COUNT(*) FROM tbl_Equipment WHERE category=@n", cn)
            cmdChk2.Parameters.AddWithValue("@n", catName)
            Dim cnt = CInt(cmdChk2.ExecuteScalar())
            If cnt > 0 Then Return "ERR:Cannot delete - " & cnt.ToString() & " equipment record(s) use this category."
            Using cmd As New SqlCommand(
                "DELETE FROM tbl_EquipCategory WHERE cat_name=@n", cn)
                cmd.Parameters.AddWithValue("@n", catName)
                cmd.ExecuteNonQuery()
            End Using
        End Using
        Return "OK:" & catName
    End Function

    ' ──────────────────────────────────────────────────
    ' FILTER EVENTS  (server-side only for grid refresh)
    ' ──────────────────────────────────────────────────
    Protected Sub ddlFltLine_Changed(sender As Object, e As EventArgs)
        ' Repopulate station filter
        Dim line = ddlFltLine.SelectedValue
        ddlFltStation.Items.Clear()
        ddlFltStation.Items.Add(New ListItem("All Stations", ""))
        If Not String.IsNullOrEmpty(line) Then
            Using cn As New SqlConnection(CS)
                cn.Open()
                Try
                    Using cmd As New SqlCommand(
                        "SELECT DISTINCT Station_Code FROM tbl_Line
                         WHERE Line=@l AND Station_Code IS NOT NULL ORDER BY Station_Code", cn)
                        cmd.Parameters.AddWithValue("@l", line)
                        Dim rdr = cmd.ExecuteReader()
                        While rdr.Read()
                            ddlFltStation.Items.Add(New ListItem(rdr(0).ToString(), rdr(0).ToString()))
                        End While
                    End Using
                Catch
                    Using cmd As New SqlCommand(
                        "SELECT DISTINCT station FROM tbl_Equipment
                         WHERE line=@l AND station IS NOT NULL ORDER BY station", cn)
                        cmd.Parameters.AddWithValue("@l", line)
                        Dim rdr = cmd.ExecuteReader()
                        While rdr.Read()
                            ddlFltStation.Items.Add(New ListItem(rdr(0).ToString(), rdr(0).ToString()))
                        End While
                    End Using
                End Try
            End Using
        End If
        LoadEquipment()
        LoadSummary()
        upFilter.Update()
        upGrid.Update()
        upSummary.Update()
    End Sub

    ' ──────────────────────────────────────────────────
    ' OPEN ADD MODAL
    ' ──────────────────────────────────────────────────
    Protected Sub btnOpenAdd_Click(sender As Object, e As EventArgs)
        ClearAddForm()
        PopulateCatDDLs()
        hfModalTarget.Value = "modalAdd"
        upGrid.Update()
    End Sub

    ' ──────────────────────────────────────────────────
    ' REPEATER ITEM COMMAND (EDIT / DELETE)
    ' ──────────────────────────────────────────────────
    Protected Sub rptEquip_Command(source As Object, e As RepeaterCommandEventArgs)
        Dim id = e.CommandArgument.ToString()

        If e.CommandName = "EDIT" Then
            Dim row = GetRow(id)
            If row Is Nothing Then Return

            ' Populate Edit line DDL
            Dim savedLine = S(row("line"))
            Dim savedSt = S(row("station"))
            For Each ddl As DropDownList In {ddlEditLine}
                Dim dt = GetLinesTable()
                ddl.Items.Clear()
                ddl.Items.Add(New ListItem("-- Select Line --", ""))
                For Each r As DataRow In dt.Rows
                    ddl.Items.Add(New ListItem(r(0).ToString(), r(0).ToString()))
                Next
                If ddl.Items.FindByValue(savedLine) IsNot Nothing Then
                    ddl.SelectedValue = savedLine
                End If
            Next

            ' Populate Edit station DDL using GetStations logic
            ddlEditStation.Items.Clear()
            ddlEditStation.Items.Add(New ListItem("-- Select Station --", ""))
            ddlEditStation.Enabled = True
            If Not String.IsNullOrEmpty(savedLine) Then
                Dim stations = GetStations(savedLine)
                For Each st In stations
                    ddlEditStation.Items.Add(New ListItem(st, st))
                Next
                If ddlEditStation.Items.FindByValue(savedSt) IsNot Nothing Then
                    ddlEditStation.SelectedValue = savedSt
                End If
            End If

            PopulateCatDDLs()
            Dim savedCat = S(row("category"))
            If ddlEditCategory.Items.FindByValue(savedCat) IsNot Nothing Then
                ddlEditCategory.SelectedValue = savedCat
            End If

            txtEditName.Text = S(row("name"))
            txtEditBrand.Text = S(row("brand"))
            txtEditModel.Text = S(row("model"))
            txtEditAssetNo.Text = S(row("asset_no"))
            txtEditAmount.Text = S(row("amount"))
            txtEditRemark.Text = S(row("remark"))
            txtEditNote.Text = S(row("note"))
            hfEditId.Value = id
            hfEditName.Value = S(row("name"))

            hfModalTarget.Value = "modalEdit"
            upGrid.Update()

        ElseIf e.CommandName = "DELETE" Then
            Dim row = GetRow(id)
            If row IsNot Nothing Then
                WriteLog(id, S(row("name")), "DELETE", "record", S(row("name")), "DELETED")
            End If
            Using cn As New SqlConnection(CS)
                cn.Open()
                Using cmd As New SqlCommand(
                    "DELETE FROM tbl_Equipment WHERE equip_id=@id", cn)
                    cmd.Parameters.AddWithValue("@id", id)
                    cmd.ExecuteNonQuery()
                End Using
            End Using
            Toast("success", "Equipment deleted.")
            LoadEquipment()
            LoadSummary()
            upGrid.Update()
            upSummary.Update()
        End If
    End Sub

    ' 🔥 Ambil value dropdown dari Request (ANTI BUG WebForms AJAX)
    Private Function GetPostedValue(ctrl As Control) As String
        Dim val = Request.Form(ctrl.UniqueID)
        Return If(String.IsNullOrEmpty(val), "", val)
    End Function

    ' ──────────────────────────────────────────────────
    ' ADD EQUIPMENT
    ' ──────────────────────────────────────────────────
    Protected Sub btnAdd_Click(sender As Object, e As EventArgs)

        If Not ValidAdd() Then Return

        Dim amt As Integer = 1
        Integer.TryParse(txtAddAmount.Text.Trim(), amt)

        Dim newId = Guid.NewGuid().ToString()

        ' 🔥 FIX: ambil station dari Request
        'Dim stationVal = GetPostedValue(ddlAddStation)
        Dim stationVal = Request.Form(ddlAddStation.UniqueID)

        Using cn As New SqlConnection(CS)
            cn.Open()
            Using cmd As New SqlCommand("
            INSERT INTO tbl_Equipment
            (equip_id,line,station,category,name,brand,model,
             asset_no,amount,remark,note,created_by,created_at)
            VALUES(@id,@li,@st,@cat,@nm,@br,@mo,@as,@am,@re,@no,@us,GETDATE())", cn)

                cmd.Parameters.AddWithValue("@id", newId)
                cmd.Parameters.AddWithValue("@li", ddlAddLine.SelectedValue)
                'cmd.Parameters.AddWithValue("@st", If(stationVal = "", DBNull.Value, stationVal))
                cmd.Parameters.AddWithValue("@st", stationVal)
                cmd.Parameters.AddWithValue("@cat", ddlAddCategory.SelectedValue)
                cmd.Parameters.AddWithValue("@nm", txtAddName.Text.Trim())
                cmd.Parameters.AddWithValue("@br", DbV(txtAddBrand.Text))
                cmd.Parameters.AddWithValue("@mo", DbV(txtAddModel.Text))
                cmd.Parameters.AddWithValue("@as", DbV(txtAddAssetNo.Text))
                cmd.Parameters.AddWithValue("@am", amt)
                cmd.Parameters.AddWithValue("@re", DbV(txtAddRemark.Text))
                cmd.Parameters.AddWithValue("@no", DbV(txtAddNote.Text))
                cmd.Parameters.AddWithValue("@us", UserId)

                cmd.ExecuteNonQuery()
            End Using
        End Using

        WriteLog(newId, txtAddName.Text.Trim(), "ADD", "record", "", txtAddName.Text.Trim())

        ClearAddForm()

        Toast("success", "Equipment added successfully.")

        LoadEquipment()
        LoadSummary()

        upGrid.Update()
        upSummary.Update()

    End Sub

    ' ──────────────────────────────────────────────────
    ' EDIT EQUIPMENT
    ' ──────────────────────────────────────────────────
    Protected Sub btnEdit_Click(sender As Object, e As EventArgs)

        If Not ValidEdit() Then Return

        Dim id = hfEditId.Value
        Dim old = GetRow(id)

        If old Is Nothing Then
            Toast("error", "Record not found.")
            Return
        End If

        Dim amt As Integer = 1
        Integer.TryParse(txtEditAmount.Text.Trim(), amt)

        ' 🔥 FIX: ambil station dari Request
        'Dim stationVal = GetPostedValue(ddlEditStation)
        Dim stationVal = Request.Form(ddlEditStation.UniqueID)

        Using cn As New SqlConnection(CS)
            cn.Open()
            Using cmd As New SqlCommand("
            UPDATE tbl_Equipment SET
            line=@li,
            station=@st,
            category=@cat,
            name=@nm,
            brand=@br,
            model=@mo,
            asset_no=@as,
            amount=@am,
            remark=@re,
            note=@no,
            updated_by=@us,
            updated_at=GETDATE()
            WHERE equip_id=@id", cn)

                cmd.Parameters.AddWithValue("@li", ddlEditLine.SelectedValue)
                'cmd.Parameters.AddWithValue("@st", If(stationVal = "", DBNull.Value, stationVal))
                cmd.Parameters.AddWithValue("@st", stationVal)
                cmd.Parameters.AddWithValue("@cat", ddlEditCategory.SelectedValue)
                cmd.Parameters.AddWithValue("@nm", txtEditName.Text.Trim())
                cmd.Parameters.AddWithValue("@br", DbV(txtEditBrand.Text))
                cmd.Parameters.AddWithValue("@mo", DbV(txtEditModel.Text))
                cmd.Parameters.AddWithValue("@as", DbV(txtEditAssetNo.Text))
                cmd.Parameters.AddWithValue("@am", amt)
                cmd.Parameters.AddWithValue("@re", DbV(txtEditRemark.Text))
                cmd.Parameters.AddWithValue("@no", DbV(txtEditNote.Text))
                cmd.Parameters.AddWithValue("@us", UserId)
                cmd.Parameters.AddWithValue("@id", id)

                cmd.ExecuteNonQuery()
            End Using
        End Using

        Toast("success", "Equipment updated.")

        LoadEquipment()
        LoadSummary()

        upGrid.Update()
        upSummary.Update()

    End Sub

    ' ──────────────────────────────────────────────────
    ' FILTER EVENTS
    ' ──────────────────────────────────────────────────
    Protected Sub ApplyFilter(sender As Object, e As EventArgs)
        hfActiveTab.Value = "All"
        LoadEquipment() : LoadSummary()
    End Sub

    Protected Sub ClearFilter(sender As Object, e As EventArgs)
        txtSearch.Text = "" : ddlFltLine.SelectedIndex = 0
        ddlFltStation.Items.Clear()
        ddlFltStation.Items.Add(New ListItem("All Stations", ""))
        hfActiveTab.Value = "All"
        LoadEquipment() : LoadSummary()
    End Sub

    ' ──────────────────────────────────────────────────
    ' LOAD EQUIPMENT GRID
    ' ──────────────────────────────────────────────────
    Private Sub LoadEquipment()
        Dim kw = txtSearch.Text.Trim()
        Dim li = ddlFltLine.SelectedValue
        Dim st = ddlFltStation.SelectedValue
        Dim dt As New DataTable()
        Using cn As New SqlConnection(CS)
            cn.Open()
            Using cmd As New SqlCommand(
                "SELECT equip_id,line,station,category,name,brand,model,
                        asset_no,amount,remark,note
                 FROM   tbl_Equipment
                 WHERE  (@kw='' OR name LIKE @kw2 OR brand LIKE @kw2
                                OR model LIKE @kw2 OR asset_no LIKE @kw2)
                 AND    (@li='' OR line=@li)
                 AND    (@st='' OR station=@st)
                 ORDER  BY line,station,category,name", cn)
                cmd.Parameters.AddWithValue("@kw", kw)
                cmd.Parameters.AddWithValue("@kw2", "%" & kw & "%")
                cmd.Parameters.AddWithValue("@li", li)
                cmd.Parameters.AddWithValue("@st", st)
                dt.Load(cmd.ExecuteReader())
            End Using
        End Using
        rptEquip.DataSource = dt
        rptEquip.DataBind()
        BuildCatTabs()
    End Sub

    ' ──────────────────────────────────────────────────
    ' BUILD CATEGORY TABS  (dynamic from DB)
    ' ──────────────────────────────────────────────────
    Private Sub BuildCatTabs()
        phTabs.Controls.Clear()
        Dim cats As New System.Collections.Generic.List(Of String)
        Using cn As New SqlConnection(CS)
            cn.Open()
            Dim rdr = New SqlCommand(
                "SELECT cat_name FROM tbl_EquipCategory ORDER BY cat_name", cn).ExecuteReader()
            While rdr.Read() : cats.Add(rdr(0).ToString()) : End While
        End Using

        Dim sb As New System.Text.StringBuilder()
        sb.Append("<div class='cat-tabs'>")
        Dim allAct = If(hfActiveTab.Value = "All" OrElse hfActiveTab.Value = "", " active", "")
        sb.Append("<button type='button' class='cat-tab" & allAct & "' data-cat='All' onclick='switchTab(""All"",this)'>")
        sb.Append("<i class='bi bi-grid-fill'></i> All <span class='tab-cnt' id='tc-All'>—</span></button>")
        For Each cat In cats
            Dim ico = CatIcon(cat) : Dim enc = HttpUtility.HtmlEncode(cat)
            Dim js = cat.Replace("'", "\\'")
            Dim slug = cat.Replace(" ", "_")
            Dim active = If(hfActiveTab.Value = cat, " active", "")
            sb.Append("<button type='button' class='cat-tab" & active & "' data-cat='" & enc & "' onclick='switchTab(""" & js & """,this)'>")
            sb.Append("<i class='bi " & ico & "'></i> " & enc & " <span class='tab-cnt' id='tc-" & HttpUtility.HtmlEncode(slug) & "'>—</span></button>")
        Next
        sb.Append("</div>")
        phTabs.Controls.Add(New Literal() With {.Text = sb.ToString()})
    End Sub

    ' ──────────────────────────────────────────────────
    ' LOAD SUMMARY
    ' ──────────────────────────────────────────────────
    Private Sub LoadSummary()
        Dim dt As New DataTable()
        Using cn As New SqlConnection(CS)
            cn.Open()
            Dim daSumm As New SqlDataAdapter(
                "SELECT category, COUNT(*) AS cnt FROM tbl_Equipment GROUP BY category ORDER BY category", cn)
            daSumm.Fill(dt)
        End Using
        Dim total = 0
        For Each row As DataRow In dt.Rows : total += CInt(row("cnt")) : Next
        litTotal.Text = total.ToString()
        rptChips.DataSource = dt : rptChips.DataBind()
        upSummary.Update()
    End Sub

    ' ──────────────────────────────────────────────────
    ' HELPERS
    ' ──────────────────────────────────────────────────
    Private Function GetRow(id As String) As DataRow
        Dim dt As New DataTable()
        Using cn As New SqlConnection(CS)
            cn.Open()
            Using cmd As New SqlCommand(
                "SELECT * FROM tbl_Equipment WHERE equip_id=@id", cn)
                cmd.Parameters.AddWithValue("@id", id)
                dt.Load(cmd.ExecuteReader())
            End Using
        End Using
        Return If(dt.Rows.Count > 0, dt.Rows(0), Nothing)
    End Function

    Private Sub ClearAddForm()

        ddlAddLine.SelectedIndex = 0
        ddlAddStation.Items.Clear()
        ddlAddStation.Items.Add(New ListItem("-- Select Station --", ""))
        ddlAddCategory.SelectedIndex = 0
        txtAddName.Text = ""
        txtAddBrand.Text = ""
        txtAddModel.Text = ""
        txtAddAssetNo.Text = ""
        txtAddAmount.Text = ""
        txtAddRemark.Text = ""
        txtAddNote.Text = ""

    End Sub

    Private Sub Toast(t As String, msg As String)
        hfToast.Value = t : hfToastMsg.Value = msg
    End Sub

    Private Function ValidAdd() As Boolean

        Dim stationVal = Request.Form(ddlAddStation.UniqueID)

        If String.IsNullOrEmpty(ddlAddLine.SelectedValue) _
       OrElse String.IsNullOrEmpty(ddlAddCategory.SelectedValue) _
       OrElse String.IsNullOrEmpty(txtAddName.Text.Trim()) _
       OrElse String.IsNullOrEmpty(stationVal) Then

            Toast("error", "Line, Station, Category and Name are required.")
            Return False
        End If

        Return True

    End Function

    Private Function ValidEdit() As Boolean

        Dim stationVal = Request.Form(ddlEditStation.UniqueID)

        If String.IsNullOrEmpty(ddlEditLine.SelectedValue) _
       OrElse String.IsNullOrEmpty(ddlEditCategory.SelectedValue) _
       OrElse String.IsNullOrEmpty(txtEditName.Text.Trim()) _
       OrElse String.IsNullOrEmpty(stationVal) Then

            Toast("error", "Line, Station, Category and Name are required.")
            Return False
        End If

        Return True

    End Function

    Private Sub WriteLog(id As String, nm As String, act As String,
                         field As String, oldv As String, newv As String)
        Using cn As New SqlConnection(CS)
            cn.Open()
            Using cmd As New SqlCommand(
                "INSERT INTO tbl_HistoryWeb
                 (edit_id,user_id,product_id,dateAt,pageCat,histCat,nameVal,oldVal,newVal)
                 VALUES(NEWID(),@u,@p,GETDATE(),'Equipment',@a,@f,@ov,@nv)", cn)
                cmd.Parameters.AddWithValue("@u", UserId)
                cmd.Parameters.AddWithValue("@p", id)
                cmd.Parameters.AddWithValue("@a", act)
                cmd.Parameters.AddWithValue("@f", field)
                cmd.Parameters.AddWithValue("@ov", DbV(oldv))
                cmd.Parameters.AddWithValue("@nv", DbV(newv))
                cmd.ExecuteNonQuery()
            End Using
        End Using
    End Sub

    Private Sub DiffLog(id As String, nm As String, oldRow As DataRow,
                        field As String, newVal As String)
        Dim oldVal = S(oldRow(field))
        If String.Compare(oldVal.Trim(), newVal.Trim(), True) <> 0 Then
            WriteLog(id, nm, "EDIT", field, oldVal, newVal.Trim())
        End If
    End Sub

End Class