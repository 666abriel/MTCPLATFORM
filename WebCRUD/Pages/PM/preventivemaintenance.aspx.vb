Imports System.Web.Services
Imports System.Data
Imports System.Data.SqlClient
Imports System.Text

Partial Public Class preventivemaintenance
    Inherits System.Web.UI.Page

    Private ReadOnly CS As String =
        "Server=10.155.128.50;Database=DB_Drive1;User=automation;Password=Pass1234;" &
        "TrustServerCertificate=True;Connect Timeout=10;"

    ' ── Helpers ────────────────────────────────────────────────────────────
    Private Function J(o As Object) As String
        If o Is Nothing OrElse o Is DBNull.Value Then Return "null"
        Return """" & o.ToString().Replace("\", "\\").Replace("""", "\""").Replace(Chr(13), " ").Replace(Chr(10), " ") & """"
    End Function
    Private Function JI(o As Object) As String
        If o Is Nothing OrElse o Is DBNull.Value Then Return "0"
        Dim n As Integer = 0 : Integer.TryParse(o.ToString(), n) : Return n.ToString()
    End Function
    Private Function JB(o As Object) As String
        If o Is Nothing OrElse o Is DBNull.Value Then Return "null"
        Dim dt As DateTime
        If DateTime.TryParse(o.ToString(), dt) Then Return """" & dt.ToString("yyyy-MM-dd") & """"
        Return "null"
    End Function
    Private Function Who() As String
        If Session("Username") IsNot Nothing Then Return Session("Username").ToString()
        If Session("user_id") IsNot Nothing Then Return Session("user_id").ToString()
        Return "unknown"
    End Function
    Private Function IsAdmin() As Boolean
        Dim lvl As Integer = 0
        If Session("Level_ID") IsNot Nothing Then Integer.TryParse(Session("Level_ID").ToString(), lvl)
        Return lvl = 1
    End Function

    ' ── PAGE LOAD ──────────────────────────────────────────────────────────
    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load
        If Session("Username") Is Nothing AndAlso Session("user_id") Is Nothing Then
            Response.Redirect("~/Pages/Auth/login.aspx") : Return
        End If
        If IsPostBack Then Return

        hfUser.Value = Who()
        hfIsAdmin.Value = If(IsAdmin(), "1", "0")

        Using cn As New SqlConnection(CS)
            Try
                cn.Open()
                EnsureTables(cn)
                LoadLineStation(cn)
                LoadCategories(cn)
                LoadData(cn)
            Catch ex As Exception
                hfError.Value = ex.Message
            End Try
        End Using
    End Sub

    ' ── ENSURE TABLES ──────────────────────────────────────────────────────
    Private Sub EnsureTables(cn As SqlConnection)
        Dim sqls() As String = {
            "IF OBJECT_ID('tbl_PM_Equipment','U') IS NULL CREATE TABLE tbl_PM_Equipment(" &
            "pm_id INT IDENTITY(1,1) PRIMARY KEY,line NVARCHAR(100) NOT NULL,station NVARCHAR(100) NOT NULL," &
            "equip_name NVARCHAR(200) NOT NULL,equip_tag NVARCHAR(100) NULL,category NVARCHAR(100) NULL," &
            "pm_interval INT NOT NULL DEFAULT 30,date_last_pm DATE NULL,pic_default NVARCHAR(100) NULL," &
            "remarks NVARCHAR(500) NULL,is_active BIT NOT NULL DEFAULT 1,created_by NVARCHAR(100) NULL," &
            "created_at DATETIME NOT NULL DEFAULT GETDATE(),updated_by NVARCHAR(100) NULL,updated_at DATETIME NULL)",
            "IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME='tbl_PM_Equipment' AND COLUMN_NAME='category') " &
            "ALTER TABLE tbl_PM_Equipment ADD category NVARCHAR(100) NULL",
            "IF OBJECT_ID('tbl_PM_Log','U') IS NULL CREATE TABLE tbl_PM_Log(" &
            "log_id INT IDENTITY(1,1) PRIMARY KEY,pm_id INT NOT NULL," &
            "pm_date DATETIME NOT NULL DEFAULT GETDATE(),pic NVARCHAR(100) NOT NULL," &
            "condition_before NVARCHAR(500) NULL,condition_after NVARCHAR(500) NULL," &
            "status NVARCHAR(20) NOT NULL DEFAULT 'DONE',notes NVARCHAR(1000) NULL," &
            "created_by NVARCHAR(100) NULL,created_at DATETIME NOT NULL DEFAULT GETDATE()," &
            "CONSTRAINT FK_PMLog_Equip FOREIGN KEY(pm_id) REFERENCES tbl_PM_Equipment(pm_id) ON DELETE CASCADE)",
            "IF OBJECT_ID('tbl_PM_LogImages','U') IS NULL CREATE TABLE tbl_PM_LogImages(" &
            "img_id INT IDENTITY(1,1) PRIMARY KEY,log_id INT NOT NULL," &
            "img_type NVARCHAR(10) NOT NULL,sort_order INT NOT NULL DEFAULT 0," &
            "img_data NVARCHAR(MAX) NOT NULL,img_size_kb INT NULL," &
            "created_at DATETIME NOT NULL DEFAULT GETDATE()," &
            "CONSTRAINT FK_PMImg_Log FOREIGN KEY(log_id) REFERENCES tbl_PM_Log(log_id) ON DELETE CASCADE)",
            "IF OBJECT_ID('tbl_PM_Audit','U') IS NULL CREATE TABLE tbl_PM_Audit(" &
            "audit_id INT IDENTITY(1,1) PRIMARY KEY,table_name NVARCHAR(50) NOT NULL," &
            "record_id INT NOT NULL,action NVARCHAR(20) NOT NULL,field_name NVARCHAR(100) NULL," &
            "old_value NVARCHAR(MAX) NULL,new_value NVARCHAR(MAX) NULL," &
            "changed_by NVARCHAR(100) NOT NULL,changed_at DATETIME NOT NULL DEFAULT GETDATE()," &
            "ip_address NVARCHAR(50) NULL,notes NVARCHAR(500) NULL)"
        }
        For Each SqlText In sqls
            Using cmd As New SqlCommand(SqlText, cn) : cmd.ExecuteNonQuery() : End Using
        Next
    End Sub

    ' ── LOAD LINE+STATION from tbl_Line ───────────────────────────────────
    Private Sub LoadLineStation(cn As SqlConnection)
        Dim sb As New StringBuilder("[") : Dim first = True
        ' Try tbl_Line first, fallback to tbl_PM_Equipment
        Dim sql As String
        Dim hasLine As Boolean = False
        Using cmd As New SqlCommand("SELECT COUNT(*) FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME='tbl_Line'", cn)
            hasLine = CInt(cmd.ExecuteScalar()) > 0
        End Using

        If hasLine Then
            sql = "SELECT DISTINCT Line, Station_Code AS Station FROM tbl_Line WHERE Line IS NOT NULL AND Station_Code IS NOT NULL ORDER BY Line, Station_Code"
        Else
            sql = "SELECT DISTINCT line AS Line, station AS Station FROM tbl_PM_Equipment WHERE is_active=1 ORDER BY Line, Station"
        End If

        Using cmd As New SqlCommand(sql, cn)
            Using dr = cmd.ExecuteReader()
                While dr.Read()
                    If Not first Then sb.Append(",")
                    first = False
                    sb.Append("{""line"":" & J(dr("Line")) & ",""station"":" & J(dr("Station")) & "}")
                End While
            End Using
        End Using
        sb.Append("]") : hfLineStation.Value = sb.ToString()

        ' Also build distinct lines for filter
        Dim sbL As New StringBuilder("[") : Dim fL = True
        Dim seen As New System.Collections.Generic.HashSet(Of String)
        Dim lsData = safeJsonLines(hfLineStation.Value)
        ' Just parse distinct lines from the JSON we just built
        Using cmd2 As New SqlCommand(If(hasLine, "SELECT DISTINCT Line FROM tbl_Line WHERE Line IS NOT NULL ORDER BY Line",
                                     "SELECT DISTINCT line FROM tbl_PM_Equipment WHERE is_active=1 ORDER BY line"), cn)
            Using dr = cmd2.ExecuteReader()
                While dr.Read()
                    If Not fL Then sbL.Append(",")
                    fL = False : sbL.Append(J(dr(0)))
                End While
            End Using
        End Using
        sbL.Append("]") : hfLines.Value = sbL.ToString()
    End Sub

    Private Function safeJsonLines(json As String) As List(Of String)
        Return New List(Of String)()
    End Function

    ' ── LOAD CATEGORIES — populate DDL and hfCategories ────────────────────
    Private Sub LoadCategories(cn As SqlConnection)
        ddlAddCategory.Items.Clear()
        ddlAddCategory.Items.Add(New System.Web.UI.WebControls.ListItem("-- Select Category --", ""))

        Dim hasTable As Boolean = False
        Using cmd As New SqlCommand("SELECT COUNT(*) FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME='tbl_EquipCategory'", cn)
            hasTable = CInt(cmd.ExecuteScalar()) > 0
        End Using

        Dim sb As New StringBuilder("[") : Dim first = True
        If hasTable Then
            Using cmd As New SqlCommand("SELECT cat_name FROM tbl_EquipCategory ORDER BY cat_name", cn)
                Using dr = cmd.ExecuteReader()
                    While dr.Read()
                        Dim catName = dr(0).ToString()
                        ddlAddCategory.Items.Add(New System.Web.UI.WebControls.ListItem(catName, catName))
                        If Not first Then sb.Append(",")
                        first = False : sb.Append(J(catName))
                    End While
                End Using
            End Using
        End If
        sb.Append("]") : hfCategories.Value = sb.ToString()
    End Sub

    ' ── LOAD EQUIPMENT DATA ───────────────────────────────────────────────
    Private Sub LoadData(cn As SqlConnection)
        Dim sb As New StringBuilder("[") : Dim first = True
        Dim sql =
            "SELECT e.pm_id,e.line,e.station,e.equip_name,e.equip_tag,e.category," &
            "e.pm_interval,e.date_last_pm," &
            "CAST(DATEADD(DAY,e.pm_interval,ISNULL(e.date_last_pm,e.created_at)) AS DATE) AS date_next_pm," &
            "e.pic_default,e.remarks," &
            "DATEDIFF(DAY,GETDATE(),CAST(DATEADD(DAY,e.pm_interval,ISNULL(e.date_last_pm,e.created_at)) AS DATE)) AS days_remain," &
            "(SELECT COUNT(*) FROM tbl_PM_Log WHERE pm_id=e.pm_id) AS total_pm," &
            "l.pm_date AS last_pm_date,l.pic AS last_pic,l.status AS last_status " &
            "FROM tbl_PM_Equipment e " &
            "LEFT JOIN tbl_PM_Log l ON l.log_id=(" &
            "  SELECT TOP 1 log_id FROM tbl_PM_Log WHERE pm_id=e.pm_id ORDER BY pm_date DESC) " &
            "WHERE e.is_active=1 ORDER BY days_remain ASC"
        Using cmd As New SqlCommand(sql, cn)
            Using dr = cmd.ExecuteReader()
                While dr.Read()
                    If Not first Then sb.Append(",")
                    first = False
                    sb.Append("{")
                    sb.Append("""id"":" & JI(dr("pm_id")))
                    sb.Append(",""line"":" & J(dr("line")))
                    sb.Append(",""station"":" & J(dr("station")))
                    sb.Append(",""name"":" & J(dr("equip_name")))
                    sb.Append(",""tag"":" & J(dr("equip_tag")))
                    sb.Append(",""cat"":" & J(dr("category")))
                    sb.Append(",""intv"":" & JI(dr("pm_interval")))
                    sb.Append(",""last"":" & JB(dr("date_last_pm")))
                    sb.Append(",""next"":" & JB(dr("date_next_pm")))
                    sb.Append(",""pic"":" & J(dr("pic_default")))
                    sb.Append(",""remarks"":" & J(dr("remarks")))
                    sb.Append(",""days"":" & JI(dr("days_remain")))
                    sb.Append(",""total"":" & JI(dr("total_pm")))
                    sb.Append(",""lastdate"":" & JB(dr("last_pm_date")))
                    sb.Append(",""lastpic"":" & J(dr("last_pic")))
                    sb.Append(",""laststatus"":" & J(dr("last_status")))
                    sb.Append("}")
                End While
            End Using
        End Using
        sb.Append("]") : hfData.Value = sb.ToString()
    End Sub

    ' ── ADD EQUIPMENT ─────────────────────────────────────────────────────
    Protected Sub btnAddEquip_Click(sender As Object, e As EventArgs) Handles btnAddEquip.Click
        Dim line = hfAddLine.Value.Trim()
        Dim sta = hfAddStation.Value.Trim()
        Dim nm = txtAddName.Text.Trim()
        Dim tag = txtAddTag.Text.Trim()
        Dim cat = ddlAddCategory.SelectedValue.Trim()
        Dim intv As Integer = 30 : Integer.TryParse(txtAddInterval.Text.Trim(), intv)
        Dim lp = txtAddLastPM.Text.Trim()
        Dim pic = txtAddPIC.Text.Trim()
        Dim remm = txtAddRemarks.Text.Trim()

        If String.IsNullOrEmpty(line) OrElse String.IsNullOrEmpty(sta) OrElse String.IsNullOrEmpty(nm) Then
            hfToast.Value = "error|Line, Station, and Equipment Name are required." : Return
        End If

        Using cn As New SqlConnection(CS) : cn.Open()
            Dim newId As Integer = 0
            Using cmd As New SqlCommand(
                "INSERT INTO tbl_PM_Equipment(line,station,equip_name,equip_tag,category,pm_interval," &
                "date_last_pm,pic_default,remarks,created_by) OUTPUT INSERTED.pm_id " &
                "VALUES(@l,@s,@n,@t,@cat,@i,@lp,@p,@r,@u)", cn)
                cmd.Parameters.AddWithValue("@l", line)
                cmd.Parameters.AddWithValue("@s", sta)
                cmd.Parameters.AddWithValue("@n", nm)
                cmd.Parameters.AddWithValue("@t", If(String.IsNullOrEmpty(tag), DBNull.Value, CObj(tag)))
                cmd.Parameters.AddWithValue("@cat", If(String.IsNullOrEmpty(cat), DBNull.Value, CObj(cat)))
                cmd.Parameters.AddWithValue("@i", intv)
                cmd.Parameters.AddWithValue("@lp", If(String.IsNullOrEmpty(lp), DBNull.Value, CObj(CDate(lp))))
                cmd.Parameters.AddWithValue("@p", If(String.IsNullOrEmpty(pic), DBNull.Value, CObj(pic)))
                cmd.Parameters.AddWithValue("@r", If(String.IsNullOrEmpty(remm), DBNull.Value, CObj(remm)))
                cmd.Parameters.AddWithValue("@u", Who())
                newId = CInt(cmd.ExecuteScalar())
            End Using
            Audit(cn, "tbl_PM_Equipment", newId, "INSERT", "equip_name", "", nm, Who(), nm & " @ " & line & "/" & sta)
        End Using
        hfToast.Value = "success|Equipment added successfully."
        Response.Redirect(Request.Url.ToString())
    End Sub

    ' ── DO PM — Save Log + Multiple Images ────────────────────────────────
    Protected Sub btnDoPM_Click(sender As Object, e As EventArgs) Handles btnDoPM.Click
        Dim pmId As Integer = 0 : Integer.TryParse(hfDoPMId.Value, pmId)
        If pmId = 0 Then hfToast.Value = "error|Invalid PM ID." : Return

        Dim pic = txtPMPic.Text.Trim()
        Dim condBef = txtCondBefore.Text.Trim()
        Dim condAft = txtCondAfter.Text.Trim()
        Dim notes = txtPMNotes.Text.Trim()
        Dim status = ddlPMStatus.SelectedValue

        ' Multi-image: comma-separated base64 strings in hidden fields
        Dim imgsBef = hfImgsBefore.Value  ' JSON array of {data,size}
        Dim imgsAft = hfImgsAfter.Value

        If String.IsNullOrEmpty(pic) Then hfToast.Value = "error|PIC name is required." : Return

        Using cn As New SqlConnection(CS) : cn.Open()
            Using tx = cn.BeginTransaction()
                Try
                    ' Insert PM log
                    Dim logId As Integer = 0
                    Using cmd As New SqlCommand(
                        "INSERT INTO tbl_PM_Log(pm_id,pm_date,pic,condition_before,condition_after," &
                        "status,notes,created_by) OUTPUT INSERTED.log_id " &
                        "VALUES(@pid,GETDATE(),@pic,@cb,@ca,@st,@no,@u)", cn, tx)
                        cmd.Parameters.AddWithValue("@pid", pmId)
                        cmd.Parameters.AddWithValue("@pic", pic)
                        cmd.Parameters.AddWithValue("@cb", If(String.IsNullOrEmpty(condBef), DBNull.Value, CObj(condBef)))
                        cmd.Parameters.AddWithValue("@ca", If(String.IsNullOrEmpty(condAft), DBNull.Value, CObj(condAft)))
                        cmd.Parameters.AddWithValue("@st", status)
                        cmd.Parameters.AddWithValue("@no", If(String.IsNullOrEmpty(notes), DBNull.Value, CObj(notes)))
                        cmd.Parameters.AddWithValue("@u", Who())
                        logId = CInt(cmd.ExecuteScalar())
                    End Using

                    ' Save BEFORE images
                    SaveImages(cn, tx, logId, "before", imgsBef)
                    ' Save AFTER images
                    SaveImages(cn, tx, logId, "after", imgsAft)

                    ' Update last PM date
                    Using cmd As New SqlCommand(
                        "UPDATE tbl_PM_Equipment SET date_last_pm=CAST(GETDATE() AS DATE)," &
                        "updated_by=@u,updated_at=GETDATE() WHERE pm_id=@id", cn, tx)
                        cmd.Parameters.AddWithValue("@u", Who())
                        cmd.Parameters.AddWithValue("@id", pmId)
                        cmd.ExecuteNonQuery()
                    End Using

                    tx.Commit()
                    AuditInNewConn("tbl_PM_Log", logId, "DO_PM", "status", "", status, Who(), "PM by " & pic)
                Catch ex As Exception
                    tx.Rollback()
                    hfToast.Value = "error|Failed to save PM: " & ex.Message : Return
                End Try
            End Using
        End Using
        hfToast.Value = "success|PM recorded successfully."
        Response.Redirect(Request.Url.ToString())
    End Sub

    ' Save multiple images from JSON array "[{data:...,size:...},...]"
    Private Sub SaveImages(cn As SqlConnection, tx As SqlClient.SqlTransaction,
                           logId As Integer, imgType As String, jsonArr As String)
        If String.IsNullOrEmpty(jsonArr) OrElse jsonArr = "[]" Then Return
        ' Parse simple JSON array manually
        ' Format: [{"d":"base64...","s":12345},...]
        Dim cleaned = jsonArr.Trim()
        If Not cleaned.StartsWith("[") Then Return
        cleaned = cleaned.Substring(1, cleaned.Length - 2) ' strip [ ]

        ' Split on },{
        Dim parts = System.Text.RegularExpressions.Regex.Split(cleaned, "\}\s*,\s*\{")
        Dim order As Integer = 0
        For Each part In parts
            Dim imgData = ExtractJsonStr(part, "d")
            Dim szStr = ExtractJsonStr(part, "s")
            If String.IsNullOrEmpty(imgData) Then Continue For
            Dim sz As Integer = 0 : Integer.TryParse(szStr, sz)
            Using cmd As New SqlCommand(
                "INSERT INTO tbl_PM_LogImages(log_id,img_type,sort_order,img_data,img_size_kb) " &
                "VALUES(@lid,@t,@o,@d,@s)", cn, tx)
                cmd.Parameters.AddWithValue("@lid", logId)
                cmd.Parameters.AddWithValue("@t", imgType)
                cmd.Parameters.AddWithValue("@o", order)
                cmd.Parameters.AddWithValue("@d", imgData)
                cmd.Parameters.AddWithValue("@s", If(sz = 0, DBNull.Value, CObj(sz)))
                cmd.ExecuteNonQuery()
            End Using
            order += 1
        Next
    End Sub

    Private Shared Function ExtractJsonStr(obj As String, key As String) As String
        Dim pattern = """" & key & """:\s*""((?:[^""\\]|\\.)*)"""
        Dim m = System.Text.RegularExpressions.Regex.Match(obj, pattern)
        If m.Success Then Return m.Groups(1).Value.Replace("\""", """").Replace("\\", "\")
        ' Also try unquoted number
        Dim p2 = """" & key & """:\s*(\d+)"
        Dim m2 = System.Text.RegularExpressions.Regex.Match(obj, p2)
        If m2.Success Then Return m2.Groups(1).Value
        Return ""
    End Function

    ' ── DELETE ────────────────────────────────────────────────────────────
    Protected Sub btnDeleteEquip_Click(sender As Object, e As EventArgs) Handles btnDeleteEquip.Click
        Dim pmId As Integer = 0 : Integer.TryParse(hfDeleteId.Value, pmId)
        If pmId = 0 Then Return
        Using cn As New SqlConnection(CS) : cn.Open()
            Using cmd As New SqlCommand(
                "UPDATE tbl_PM_Equipment SET is_active=0,updated_by=@u,updated_at=GETDATE() WHERE pm_id=@id", cn)
                cmd.Parameters.AddWithValue("@u", Who())
                cmd.Parameters.AddWithValue("@id", pmId)
                cmd.ExecuteNonQuery()
            End Using
            Audit(cn, "tbl_PM_Equipment", pmId, "DELETE", "is_active", "1", "0", Who())
        End Using
        hfToast.Value = "success|Equipment removed."
        Response.Redirect(Request.Url.ToString())
    End Sub

    ' ── LOAD HISTORY (via UpdatePanel async) ──────────────────────────────
    Protected Sub btnLoadHistory_Click(sender As Object, e As EventArgs) Handles btnLoadHistory.Click
        Dim pmId As Integer = 0 : Integer.TryParse(hfHistoryId.Value, pmId)
        If pmId = 0 Then Return
        Using cn As New SqlConnection(CS) : cn.Open()
            Dim sb As New StringBuilder("[") : Dim first = True
            Using cmd As New SqlCommand(
                "SELECT l.log_id,l.pm_date,l.pic,l.condition_before,l.condition_after," &
                "l.status,l.notes," &
                "(SELECT COUNT(*) FROM tbl_PM_LogImages WHERE log_id=l.log_id AND img_type='before') AS cnt_bef," &
                "(SELECT COUNT(*) FROM tbl_PM_LogImages WHERE log_id=l.log_id AND img_type='after')  AS cnt_aft " &
                "FROM tbl_PM_Log l WHERE l.pm_id=@id ORDER BY l.pm_date DESC", cn)
                cmd.Parameters.AddWithValue("@id", pmId)
                Using dr = cmd.ExecuteReader()
                    While dr.Read()
                        If Not first Then sb.Append(",")
                        first = False
                        sb.Append("{")
                        sb.Append("""lid"":" & JI(dr("log_id")))
                        sb.Append(",""dt"":" & J(dr("pm_date")))
                        sb.Append(",""pic"":" & J(dr("pic")))
                        sb.Append(",""cb"":" & J(dr("condition_before")))
                        sb.Append(",""ca"":" & J(dr("condition_after")))
                        sb.Append(",""st"":" & J(dr("status")))
                        sb.Append(",""no"":" & J(dr("notes")))
                        sb.Append(",""nb"":" & JI(dr("cnt_bef")))
                        sb.Append(",""na"":" & JI(dr("cnt_aft")))
                        sb.Append("}")
                    End While
                End Using
            End Using
            sb.Append("]") : hfHistoryData.Value = sb.ToString()
        End Using
    End Sub

    ' ── GET IMAGES for a log entry (via UpdatePanel async) ────────────────
    ' ── GET IMAGES via PageMethod ──────────────────────────────────────────
    <WebMethod()>
    <System.Web.Script.Services.ScriptMethod(ResponseFormat:=System.Web.Script.Services.ResponseFormat.Json)>
    Public Shared Function GetImages(logId As Integer, which As String) As String
        Dim cs As String =
            "Server=10.155.128.50;Database=DB_Drive1;User=automation;" &
            "Password=Pass1234;TrustServerCertificate=True;Connect Timeout=10;"
        Dim sb As New StringBuilder("[")
        Dim first As Boolean = True
        Using cn As New SqlConnection(cs)
            cn.Open()
            Using cmd As New SqlCommand(
                "SELECT img_id,img_data,img_size_kb FROM tbl_PM_LogImages " &
                "WHERE log_id=@id AND img_type=@t ORDER BY sort_order", cn)
                cmd.Parameters.AddWithValue("@id", logId)
                cmd.Parameters.AddWithValue("@t", If(String.IsNullOrEmpty(which), "before", which))
                Using dr = cmd.ExecuteReader()
                    While dr.Read()
                        If Not first Then sb.Append(",")
                        first = False
                        Dim d As String = If(dr("img_data") Is DBNull.Value, "", dr("img_data").ToString())
                        Dim s As Integer = 0
                        If dr("img_size_kb") IsNot DBNull.Value Then Integer.TryParse(dr("img_size_kb").ToString(), s)
                        sb.Append("{""id"":" & dr("img_id").ToString())
                        sb.Append(",""d"":""" & d & """")
                        sb.Append(",""s"":" & s.ToString() & "}")
                    End While
                End Using
            End Using
        End Using
        sb.Append("]")
        Return sb.ToString()
    End Function

    ' ── AUDIT ─────────────────────────────────────────────────────────────
    Private Sub Audit(cn As SqlConnection, tbl As String, recId As Integer,
                      act As String, fld As String, oldV As String,
                      newV As String, usr As String, Optional note As String = "")
        Using cmd As New SqlCommand(
            "INSERT INTO tbl_PM_Audit(table_name,record_id,action,field_name," &
            "old_value,new_value,changed_by,ip_address,notes)" &
            "VALUES(@t,@r,@a,@f,@o,@n,@u,@ip,@no)", cn)
            cmd.Parameters.AddWithValue("@t", tbl)
            cmd.Parameters.AddWithValue("@r", recId)
            cmd.Parameters.AddWithValue("@a", act)
            cmd.Parameters.AddWithValue("@f", If(String.IsNullOrEmpty(fld), DBNull.Value, CObj(fld)))
            cmd.Parameters.AddWithValue("@o", If(String.IsNullOrEmpty(oldV), DBNull.Value, CObj(oldV)))
            cmd.Parameters.AddWithValue("@n", If(String.IsNullOrEmpty(newV), DBNull.Value, CObj(newV)))
            cmd.Parameters.AddWithValue("@u", usr)
            cmd.Parameters.AddWithValue("@ip", If(Request.UserHostAddress, DBNull.Value))
            cmd.Parameters.AddWithValue("@no", If(String.IsNullOrEmpty(note), DBNull.Value, CObj(note)))
            cmd.ExecuteNonQuery()
        End Using
    End Sub

    Private Sub AuditInNewConn(tbl As String, recId As Integer, act As String,
                                fld As String, oldV As String, newV As String,
                                usr As String, Optional note As String = "")
        Try
            Using cn As New SqlConnection(CS) : cn.Open()
                Audit(cn, tbl, recId, act, fld, oldV, newV, usr, note)
            End Using
        Catch : End Try
    End Sub

End Class