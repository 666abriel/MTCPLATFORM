Imports System.Data.SqlClient

Public Class tab
    Inherits System.Web.UI.Page
    Dim connStr As String = "Server=10.155.128.50; Database=DB_Drive1; User=automation; Password=Pass1234; TrustServerCertificate=True"

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        ' Hanya user login
        If Session("Username") Is Nothing Then
            Response.Redirect("~/Pages/Auth/login.aspx")
            Return
        End If

        ' Hanya Administrator (Level_ID = 1) yang boleh buka halaman ini
        Dim levelId As Integer = 0
        If Session("Level_ID") IsNot Nothing Then
            Integer.TryParse(Session("Level_ID").ToString(), levelId)
        End If
        If levelId <> 1 Then
            Response.Redirect("~/Pages/Home/home.aspx")
            Return
        End If

        If Not IsPostBack Then
            EnsureAccessTable() ' opsional: buat tabel jika belum ada
            BindRoles()
            ' Default pilih Level 1 (Admin) jika ada
            If ddlRoles.Items.Count > 0 Then
                ddlRoles.SelectedValue = "1"
            End If
            hfSelectedRole.Value = ddlRoles.SelectedValue
            BindPagesForRole(Convert.ToInt32(ddlRoles.SelectedValue))
            UpdateHeaderBadge()
        End If
    End Sub

    ' -------------------- UI BINDINGS --------------------
    Private Sub BindRoles()
        Dim dt As New DataTable()
        dt.Columns.Add("Level_ID", GetType(Integer))
        dt.Columns.Add("RoleName", GetType(String))

        ' Ambil level yang ada di user table (distinct)
        Using conn As New SqlConnection(connStr)
            Using cmd As New SqlCommand("SELECT DISTINCT Level_ID FROM dbo.tbl_User WHERE Level_ID IS NOT NULL ORDER BY Level_ID", conn)
                conn.Open()
                Using rdr = cmd.ExecuteReader()
                    While rdr.Read()
                        Dim lid As Integer = If(IsDBNull(rdr("Level_ID")), 0, Convert.ToInt32(rdr("Level_ID")))
                        Dim rname As String = GetRoleName(lid)
                        Dim row = dt.NewRow()
                        row("Level_ID") = lid
                        row("RoleName") = $"{rname} (Level {lid})"
                        dt.Rows.Add(row)
                    End While
                End Using
            End Using
        End Using

        ddlRoles.DataSource = dt
        ddlRoles.DataTextField = "RoleName"
        ddlRoles.DataValueField = "Level_ID"
        ddlRoles.DataBind()
    End Sub

    Private Sub BindPagesForRole(levelId As Integer)
        ' Build daftar page (harus match "data-page" di sidebar)
        Dim allPages As DataTable = GetAllPagesTable()

        ' Load akses dari DB untuk role
        Dim access As Dictionary(Of String, Boolean) = GetAccessMap(levelId)

        ' Gabungkan
        allPages.Columns.Add("CanAccess", GetType(Boolean))
        allPages.Columns.Add("Locked", GetType(Boolean))

        For Each row As DataRow In allPages.Rows
            Dim key As String = row("PageKey").ToString().ToLower()
            Dim isLocked As Boolean = (key = "tab") ' Tab dikunci: khusus Admin
            row("Locked") = isLocked

            Dim canA As Boolean = False
            If isLocked Then
                canA = (levelId = 1)
            Else
                If access.ContainsKey(key) Then
                    canA = access(key)
                Else
                    canA = False ' default: tidak akses jika belum diset
                End If
            End If
            row("CanAccess") = canA
        Next

        rptPages.DataSource = allPages
        rptPages.DataBind()

        hfSelectedRole.Value = levelId.ToString()
        hfDirty.Value = "0"
    End Sub

    Private Sub UpdateHeaderBadge()
        Dim levelId As Integer = Convert.ToInt32(ddlRoles.SelectedValue)
        lblWho.Text = $"Role: {GetRoleName(levelId)} (Level {levelId})"
    End Sub

    ' -------------------- EVENTS --------------------
    Protected Sub btnLoadRole_Click(sender As Object, e As EventArgs)
        Dim levelId As Integer = Convert.ToInt32(ddlRoles.SelectedValue)
        BindPagesForRole(levelId)
        UpdateHeaderBadge()
    End Sub

    Protected Sub btnReload_Click(sender As Object, e As EventArgs)
        Dim levelId As Integer = Convert.ToInt32(ddlRoles.SelectedValue)
        BindPagesForRole(levelId)
        UpdateHeaderBadge()
    End Sub

    Protected Sub btnSave_Click(sender As Object, e As EventArgs)
        Dim levelId As Integer = Convert.ToInt32(ddlRoles.SelectedValue)

        ' Kumpulkan perubahan dari repeater
        Dim changes As New List(Of Tuple(Of String, Boolean)) ' (PageKey, CanAccess)
        For Each item As RepeaterItem In rptPages.Items
            Dim hf As HiddenField = CType(item.FindControl("hfPageKey"), HiddenField)
            Dim cb As CheckBox = CType(item.FindControl("chkAccess"), CheckBox)
            If hf Is Nothing OrElse cb Is Nothing Then Continue For

            Dim key As String = hf.Value.ToLower()
            Dim canAccess As Boolean = cb.Checked

            ' Enforce lock untuk "tab"
            If key = "tab" Then
                canAccess = (levelId = 1)
            End If

            changes.Add(Tuple.Create(key, canAccess))
        Next

        ' Simpan ke DB (UPSERT per baris)
        Using conn As New SqlConnection(connStr)
            conn.Open()
            Dim tx = conn.BeginTransaction()

            Try
                For Each ch In changes
                    Using cmd As New SqlCommand("
                    MERGE dbo.tbl_TabAccess AS tgt
                    USING (SELECT @PageKey AS PageKey, @Level_ID AS Level_ID) AS src
                    ON (tgt.PageKey = src.PageKey AND tgt.Level_ID = src.Level_ID)
                    WHEN MATCHED THEN 
                        UPDATE SET CanAccess = @CanAccess, UpdatedAt = SYSUTCDATETIME()
                    WHEN NOT MATCHED THEN
                        INSERT (PageKey, Level_ID, CanAccess, UpdatedAt)
                        VALUES (src.PageKey, src.Level_ID, @CanAccess, SYSUTCDATETIME());", conn, tx)

                        cmd.Parameters.Add("@PageKey", SqlDbType.VarChar, 50).Value = ch.Item1
                        cmd.Parameters.Add("@Level_ID", SqlDbType.Int).Value = levelId
                        cmd.Parameters.Add("@CanAccess", SqlDbType.Bit).Value = If(ch.Item2, 1, 0)
                        cmd.ExecuteNonQuery()
                    End Using
                Next

                tx.Commit()
            Catch
                tx.Rollback()
                Throw
            End Try
        End Using

        ' Setelah save, muat ulang dan reset dirty
        BindPagesForRole(levelId)
        UpdateHeaderBadge()
    End Sub

    ' -------------------- DATA HELPERS --------------------
    Private Function GetAllPagesTable() As DataTable
        Dim dt As New DataTable()
        dt.Columns.Add("PageKey", GetType(String))
        dt.Columns.Add("PageName", GetType(String))

        ' Daftar harus sinkron dengan sidebar.aspx
        dt.Rows.Add("home", "Home")
        dt.Rows.Add("pcperformance", "PC Performance")
        dt.Rows.Add("productline", "Product Line")
        dt.Rows.Add("productionprogress", "Production Progress")
        dt.Rows.Add("e2esetting", "E2E Setting")
        dt.Rows.Add("debugtraceability", "Debug Traceability")
        dt.Rows.Add("labelsetting", "Label Setting")
        dt.Rows.Add("burnincontrol", "BurnIn Control")
        dt.Rows.Add("isdlist", "ISD List")
        dt.Rows.Add("equipment", "Equipment")
        dt.Rows.Add("doorlock", "Door Lock")
        dt.Rows.Add("contactorcounter", "Contactor Counter")
        dt.Rows.Add("jiglistddl", "Jig")
        dt.Rows.Add("jiglistmtcddl", "Jig Technician")
        dt.Rows.Add("jiglistopddl", "Jig Operator")
        dt.Rows.Add("preventivemaintenance", "Preventive Maintenance")
        dt.Rows.Add("dbeditor", "Database Editor")
        dt.Rows.Add("oee", "OEE Dashboard")
        dt.Rows.Add("itaclist", "iTAC List")
        dt.Rows.Add("changepassword", "Change Password")
        dt.Rows.Add("users", "Users")
        dt.Rows.Add("tab", "Tab Settings")        ' dikunci: admin only
        dt.Rows.Add("mapsetting", "Map Settings")
        Return dt
    End Function

    Private Function GetAccessMap(levelId As Integer) As Dictionary(Of String, Boolean)
        Dim map As New Dictionary(Of String, Boolean)(StringComparer.OrdinalIgnoreCase)

        Using conn As New SqlConnection(connStr)
            Using cmd As New SqlCommand("
            SELECT PageKey, CanAccess
            FROM dbo.tbl_TabAccess
            WHERE Level_ID = @lvl;", conn)
                cmd.Parameters.Add("@lvl", SqlDbType.Int).Value = levelId
                conn.Open()
                Using rdr = cmd.ExecuteReader()
                    While rdr.Read()
                        Dim key As String = rdr("PageKey").ToString()
                        Dim canA As Boolean = If(IsDBNull(rdr("CanAccess")), False, Convert.ToBoolean(rdr("CanAccess")))
                        If Not map.ContainsKey(key) Then
                            map.Add(key, canA)
                        End If
                    End While
                End Using
            End Using
        End Using

        Return map
    End Function

    Private Function GetRoleName(levelId As Integer) As String
        Select Case levelId
            Case 1 : Return "Administrator"
            Case 2 : Return "Engineer"
            Case 3 : Return "Technician"
            Case 4 : Return "Operator"
            Case 5 : Return "Method"
            Case 6 : Return "Quality"
            Case 7 : Return "MTC Engineer"
            Case Else : Return "NO"
        End Select
    End Function

    ' Opsional: buat tabel akses jika belum ada
    Private Sub EnsureAccessTable()
        Using conn As New SqlConnection(connStr)
            Dim sql As String = "
            IF NOT EXISTS (
                SELECT 1 FROM sys.tables WHERE name = 'tbl_TabAccess' AND schema_id = SCHEMA_ID('dbo')
            )
            BEGIN
                CREATE TABLE dbo.tbl_TabAccess (
                    Id INT IDENTITY(1,1) PRIMARY KEY,
                    PageKey VARCHAR(50) NOT NULL,
                    Level_ID INT NOT NULL,
                    CanAccess BIT NOT NULL DEFAULT(0),
                    UpdatedAt DATETIME2(7) NOT NULL DEFAULT SYSUTCDATETIME(),

                    CONSTRAINT UQ_TabAccess UNIQUE (PageKey, Level_ID)
                );
            END
            "
            Using cmd As New SqlCommand(sql, conn)
                conn.Open()
                cmd.ExecuteNonQuery()
            End Using
        End Using
    End Sub
End Class
