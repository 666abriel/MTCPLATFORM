Imports System.Web.Services
Imports System.Data
Imports System.Data.SqlClient
Imports System.Text
Imports System.Web.UI

Partial Public Class home1
    Inherits System.Web.UI.Page

    Private ReadOnly CS_D As String = "Server=10.155.128.50;Database=DB_Drive1;User=automation;Password=Pass1234;TrustServerCertificate=True;"

    ' ── helpers ────────────────────────────────────────────────────────────
    Private Shared Function Js(o As Object) As String
        If o Is Nothing OrElse o Is DBNull.Value Then Return "null"

        Return """" & o.ToString().
        Replace("\", "\\").
        Replace("""", "\""").
        Replace(Chr(13), " ").
        Replace(Chr(10), " ") & """"
    End Function
    Private Shared Function JsN(o As Object) As String
        If o Is Nothing OrElse o Is DBNull.Value Then Return "0"
        Dim d As Double
        If Double.TryParse(o.ToString(), d) Then Return Math.Round(d, 1).ToString(System.Globalization.CultureInfo.InvariantCulture)
        Return "0"
    End Function
    Private Shared Function JsI(o As Object) As String
        If o Is Nothing OrElse o Is DBNull.Value Then Return "0"
        Dim n As Integer
        If Integer.TryParse(o.ToString(), n) Then Return n.ToString()
        Return "0"
    End Function
    Private Shared Function SafeDbl(dr As SqlDataReader, col As String) As Double
        Try : If IsDBNull(dr(col)) Then Return 0.0
            Dim d As Double : If Double.TryParse(dr(col).ToString(), d) Then Return d
        Catch : End Try : Return 0.0
    End Function
    Private Shared Function TblExists(cn As SqlConnection, name As String) As Boolean
        Using cmd As New SqlCommand("SELECT COUNT(*) FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME=@n", cn)
            cmd.Parameters.AddWithValue("@n", name)
            Return CInt(cmd.ExecuteScalar()) > 0
        End Using
    End Function

    ' ── PAGE LOAD ──────────────────────────────────────────────────────────
    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load
        If Session("Username") Is Nothing AndAlso Session("user_id") Is Nothing Then
            Response.Redirect("~/Pages/Auth/login.aspx") : Return
        End If
        If IsPostBack Then Return

        ' Session info
        If Session("Username") IsNot Nothing Then
            hfUser.Value = Session("Username").ToString()
        ElseIf Session("user_id") IsNot Nothing Then
            hfUser.Value = Session("user_id").ToString()
        Else
            hfUser.Value = "User"
        End If

        ' Admin flag — Level_ID = 1 is Administrator
        Dim lvl As Integer = 0
        If Session("Level_ID") IsNot Nothing Then
            Integer.TryParse(Session("Level_ID").ToString(), lvl)
        End If
        hfIsAdmin.Value = If(lvl = 1, "1", "0")

        Using cn As New SqlConnection(CS_D)
            Try
                cn.Open()
                hfConn.Value = "1"

                ' ── Equip KPIs ─────────────────────────────────────────────
                If TblExists(cn, "tbl_Equipment") Then
                    LoadEquipKPIs(cn)
                Else
                    hfEquipKPI.Value = "{""total"":0,""lines"":0}"
                    hfEquipCats.Value = "[]"
                End If

                ' ── Change log ─────────────────────────────────────────────
                If TblExists(cn, "tbl_HistoryWeb") Then
                    LoadActivity(cn)
                    LoadChangeCounts(cn)
                Else
                    hfActivity.Value = "[]"
                    hfChangeCnt.Value = "{""today"":0,""w7"":0}"
                End If

                ' ── OEE data ───────────────────────────────────────────────
                If TblExists(cn, "OEE_Weekly") Then
                    LoadOEESummary(cn)
                Else
                    hfOEESummary.Value = "[]"
                End If

                ' ── Andon top issues ────────────────────────────────────────
                If TblExists(cn, "WeeklyAndon") Then
                    LoadAndonSummary(cn)
                Else
                    hfAndonSummary.Value = "{""bd"":0,""ev"":0,""issues"":[]}"
                End If

            Catch ex As Exception
                hfConn.Value = "0"
                hfEquipKPI.Value = "{""total"":0,""lines"":0}"
                hfEquipCats.Value = "[]"
                hfActivity.Value = "[]"
                hfChangeCnt.Value = "{""today"":0,""w7"":0}"
                hfOEESummary.Value = "[]"
                hfAndonSummary.Value = "{""bd"":0,""ev"":0,""issues"":[]}"
                hfErrMsg.Value = ex.Message
            End Try
        End Using
    End Sub

    ' ── EQUIPMENT KPIs ─────────────────────────────────────────────────────
    Private Sub LoadEquipKPIs(cn As SqlConnection)
        Dim total As Integer = 0, lines As Integer = 0
        Using cmd As New SqlCommand("SELECT COUNT(*) FROM tbl_Equipment", cn)
            total = CInt(cmd.ExecuteScalar())
        End Using
        Using cmd As New SqlCommand("SELECT COUNT(DISTINCT line) FROM tbl_Equipment WHERE line IS NOT NULL", cn)
            lines = CInt(cmd.ExecuteScalar())
        End Using
        hfEquipKPI.Value = "{""total"":" & total & ",""lines"":" & lines & "}"

        ' Breakdown by category
        Dim sb As New StringBuilder("[") : Dim first = True
        Using cmd As New SqlCommand(
            "SELECT category, COUNT(*) AS cnt FROM tbl_Equipment WHERE category IS NOT NULL GROUP BY category ORDER BY cnt DESC", cn)
            Using dr = cmd.ExecuteReader()
                While dr.Read()
                    If Not first Then sb.Append(",")
                    first = False
                    sb.Append("{""cat"":" & Js(dr(0)) & ",""cnt"":" & JsI(dr(1)) & "}")
                End While
            End Using
        End Using
        sb.Append("]") : hfEquipCats.Value = sb.ToString()
    End Sub

    ' ── ACTIVITY (last 15) ─────────────────────────────────────────────────
    Private Sub LoadActivity(cn As SqlConnection)
        Dim sb As New StringBuilder("[") : Dim first = True
        Dim sql = "SELECT TOP 15 h.dateAt,h.user_id,h.histCat,h.nameVal," &
                  "ISNULL(eq.name,h.product_id) AS nm " &
                  "FROM tbl_HistoryWeb h " &
                  "LEFT JOIN tbl_Equipment eq ON eq.equip_id=h.product_id " &
                  "ORDER BY h.dateAt DESC"
        Using cmd As New SqlCommand(sql, cn)
            Using dr = cmd.ExecuteReader()
                While dr.Read()
                    If Not first Then sb.Append(",")
                    first = False
                    Dim dt As String = If(IsDBNull(dr(0)), "", CDate(dr(0)).ToString("o"))
                    sb.Append("{""dt"":" & Js(dt) & ",""user"":" & Js(dr(1)) &
                              ",""act"":" & Js(dr(2)) & ",""field"":" & Js(dr(3)) &
                              ",""nm"":" & Js(dr(4)) & "}")
                End While
            End Using
        End Using
        sb.Append("]") : hfActivity.Value = sb.ToString()
    End Sub

    ' ── CHANGE COUNTS ──────────────────────────────────────────────────────
    Private Sub LoadChangeCounts(cn As SqlConnection)
        Dim today As Integer = 0, w7 As Integer = 0
        Using cmd As New SqlCommand(
            "SELECT COUNT(*) FROM tbl_HistoryWeb WHERE CAST(dateAt AS DATE)=CAST(GETDATE() AS DATE)", cn)
            today = CInt(cmd.ExecuteScalar())
        End Using
        Using cmd As New SqlCommand(
            "SELECT COUNT(*) FROM tbl_HistoryWeb WHERE dateAt>=DATEADD(DAY,-7,GETDATE())", cn)
            w7 = CInt(cmd.ExecuteScalar())
        End Using
        hfChangeCnt.Value = "{""today"":" & today & ",""w7"":" & w7 & "}"
    End Sub

    ' ── OEE SUMMARY — fetch latest week available in DB ────────────────────
    Private Sub LoadOEESummary(cn As SqlConnection)
        Dim yr As Integer = 0 : Dim wk As Integer = 0
        Using cmd As New SqlCommand(
            "SELECT TOP 1 YearNum, WeekNum FROM OEE_Weekly ORDER BY YearNum DESC, WeekNum DESC", cn)
            Using dr = cmd.ExecuteReader()
                If dr.Read() Then
                    yr = CInt(dr(0)) : wk = CInt(dr(1))
                End If
            End Using
        End Using

        If yr = 0 Then hfOEESummary.Value = "[]" : hfOEEWeek.Value = "0" : Return

        Dim sb As New StringBuilder("[") : Dim first = True
        Dim sql = "SELECT LineName, ROUND(AVG(NULLIF(OEE,0)*100),1) AS avg_oee," &
                  " ROUND(AVG(NULLIF(Availability,0)*100),1) AS avg_avail," &
                  " ROUND(AVG(NULLIF(Performance,0)*100),1) AS avg_perf," &
                  " ROUND(AVG(NULLIF(Quality,0)*100),1) AS avg_qual," &
                  " COUNT(*) AS stations" &
                  " FROM OEE_Weekly WHERE YearNum=@yr AND WeekNum=@wk" &
                  " GROUP BY LineName ORDER BY avg_oee DESC"
        Using cmd As New SqlCommand(sql, cn)
            cmd.Parameters.AddWithValue("@yr", yr)
            cmd.Parameters.AddWithValue("@wk", wk)
            Using dr = cmd.ExecuteReader()
                While dr.Read()
                    If Not first Then sb.Append(",")
                    first = False
                    sb.Append("{""line"":" & Js(dr(0)) & ",""oee"":" & JsN(dr(1)) &
                              ",""avail"":" & JsN(dr(2)) & ",""perf"":" & JsN(dr(3)) &
                              ",""qual"":" & JsN(dr(4)) & ",""stations"":" & JsI(dr(5)) & "}")
                End While
            End Using
        End Using

        sb.Append("]") : hfOEESummary.Value = sb.ToString()
        hfOEEWeek.Value = wk.ToString()
    End Sub

    ' ── ANDON SUMMARY — latest week available in DB ────────────────────────
    Private Sub LoadAndonSummary(cn As SqlConnection)
        Dim yr As Integer = DateTime.Now.Year : Dim wk As Integer = 1
        Using cmd As New SqlCommand(
            "SELECT TOP 1 YearNum, WeekNum FROM WeeklyAndon ORDER BY YearNum DESC, WeekNum DESC", cn)
            Using dr = cmd.ExecuteReader()
                If dr.Read() Then yr = CInt(dr(0)) : wk = CInt(dr(1))
            End Using
        End Using

        Dim totalBD As Double = 0, totalEv As Integer = 0
        Using cmd As New SqlCommand(
            "SELECT COUNT(*) AS ev, ISNULL(SUM(BD_Hours),0) AS bd FROM WeeklyAndon WHERE YearNum=@yr AND WeekNum=@wk", cn)
            cmd.Parameters.AddWithValue("@yr", yr)
            cmd.Parameters.AddWithValue("@wk", wk)
            Using dr = cmd.ExecuteReader()
                If dr.Read() Then
                    totalEv = CInt(If(IsDBNull(dr("ev")), 0, dr("ev")))
                    Double.TryParse(If(IsDBNull(dr("bd")), "0", dr("bd").ToString()), totalBD)
                End If
            End Using
        End Using

        Dim sb As New StringBuilder
        sb.Append("{""bd"":" & Math.Round(totalBD, 1).ToString(System.Globalization.CultureInfo.InvariantCulture))
        sb.Append(",""ev"":" & totalEv & ",""issues"":[")
        Dim first = True
        Using cmd As New SqlCommand(
            "SELECT TOP 5 Issue,COUNT(*) AS ev,ROUND(SUM(BD_Hours),1) AS bd " &
            "FROM WeeklyAndon WHERE YearNum=@yr AND WeekNum=@wk AND Issue IS NOT NULL " &
            "GROUP BY Issue ORDER BY bd DESC", cn)
            cmd.Parameters.AddWithValue("@yr", yr)
            cmd.Parameters.AddWithValue("@wk", wk)
            Using dr = cmd.ExecuteReader()
                While dr.Read()
                    If Not first Then sb.Append(",")
                    first = False
                    sb.Append("{""issue"":" & Js(dr(0)) & ",""ev"":" & JsI(dr(1)) & ",""bd"":" & JsN(dr(2)) & "}")
                End While
            End Using
        End Using
        sb.Append("]}") : hfAndonSummary.Value = sb.ToString()
        hfAndonWeek.Value = wk.ToString()
    End Sub

    ' ── EXTERNAL LINKS PageMethods ─────────────────────────────────────────
    Private Sub EnsureExtLinksTable(cn As SqlConnection)
        Dim sql As String =
    "IF OBJECT_ID('tbl_HomeExtLinks','U') IS NULL " &
    "BEGIN " &
    "CREATE TABLE tbl_HomeExtLinks (" &
    "id INT IDENTITY(1,1) PRIMARY KEY, " &
    "sort_order INT DEFAULT 0, " &
    "title NVARCHAR(200), " &
    "url NVARCHAR(1000), " &
    "icon NVARCHAR(100) DEFAULT 'bi-globe', " &
    "created_by NVARCHAR(100) " &
    "); END"


        Using cmd As New SqlCommand(sql, cn)
            cmd.ExecuteNonQuery()
        End Using
    End Sub

    ' ── Helper: get connection string safely for Shared methods ───────────────
    Private Shared Function GetCS() As String
        ' Try named connection string first; fall back to hardcoded value
        Try
            Dim entry = System.Configuration.ConfigurationManager.ConnectionStrings("DB_Drive1")
            If entry IsNot Nothing AndAlso Not String.IsNullOrWhiteSpace(entry.ConnectionString) Then
                Return entry.ConnectionString
            End If
        Catch
        End Try
        Return "Server=10.155.128.50;Database=DB_Drive1;User=automation;Password=Pass1234;TrustServerCertificate=True;"
    End Function

    <WebMethod()>
    Public Shared Function GetExtLinks() As Object
        Dim list As New System.Collections.Generic.List(Of Object)
        Dim cs As String = GetCS()
        Try
            Using cn As New SqlConnection(cs)
                cn.Open()
                Using cmd As New SqlCommand(
                    "IF OBJECT_ID('tbl_HomeExtLinks','U') IS NOT NULL " &
                    "SELECT id,title,url,icon FROM tbl_HomeExtLinks ORDER BY sort_order,id", cn)
                    Dim rdr = cmd.ExecuteReader()
                    While rdr.Read()
                        list.Add(New With {
                            .id = CInt(rdr("id")),
                            .title = If(IsDBNull(rdr("title")), "", rdr("title").ToString()),
                            .url = If(IsDBNull(rdr("url")), "", rdr("url").ToString()),
                            .icon = If(IsDBNull(rdr("icon")), "bi-globe", rdr("icon").ToString())
                        })
                    End While
                End Using
            End Using
        Catch ex As Exception
            ' Return empty on error — JS falls back to localStorage
        End Try
        Return list
    End Function

    <WebMethod()>
    Public Shared Function SaveExtLinks(jsonLinks As String) As String
        Dim cs As String = GetCS()

        Try
            Dim items As List(Of ExtLinkItem) = ParseExtLinksJson(jsonLinks)

            Using cn As New SqlConnection(cs)
                cn.Open()

                Dim ensureSql As String =
                "IF OBJECT_ID('tbl_HomeExtLinks','U') IS NULL " &
                "BEGIN " &
                "CREATE TABLE tbl_HomeExtLinks (" &
                "id INT IDENTITY(1,1) PRIMARY KEY, " &
                "sort_order INT DEFAULT 0, " &
                "title NVARCHAR(200), " &
                "url NVARCHAR(1000), " &
                "icon NVARCHAR(100) DEFAULT 'bi-globe', " &
                "created_by NVARCHAR(100) " &
                "); END"


                Using cmdEnsure As New SqlCommand(ensureSql, cn)
                    cmdEnsure.ExecuteNonQuery()
                End Using

                Using cmdClear As New SqlCommand("DELETE FROM tbl_HomeExtLinks", cn)
                    cmdClear.ExecuteNonQuery()
                End Using

                Dim orderIdx As Integer = 0

                For Each it In items
                    Using cmd As New SqlCommand(
                    "INSERT INTO tbl_HomeExtLinks (sort_order, title, url, icon, created_by) " &
                    "VALUES (@o, @t, @u, @i, 'home')", cn)

                        cmd.Parameters.AddWithValue("@o", orderIdx)
                        cmd.Parameters.AddWithValue("@t", If(it.title, ""))
                        cmd.Parameters.AddWithValue("@u", If(it.url, ""))
                        cmd.Parameters.AddWithValue("@i", If(it.icon, "bi-globe"))
                        cmd.ExecuteNonQuery()
                    End Using

                    orderIdx += 1
                Next
            End Using

            Return "OK"

        Catch ex As Exception
            Return "ERR:" & ex.Message
        End Try
    End Function


    Private Shared Function ParseExtLinksJson(json As String) As List(Of ExtLinkItem)
        Dim result As New List(Of ExtLinkItem)

        If String.IsNullOrWhiteSpace(json) OrElse json.Trim() = "[]" Then
            Return result
        End If

        Try
            Dim ser As New System.Web.Script.Serialization.JavaScriptSerializer()
            Dim arr = ser.Deserialize(Of Object())(json)

            For Each o As Object In arr
                Dim dict = TryCast(o, Dictionary(Of String, Object))
                If dict Is Nothing Then Continue For

                Dim item As New ExtLinkItem With {
                .title = If(dict.ContainsKey("title"), dict("title")?.ToString(), ""),
                .url = If(dict.ContainsKey("url"), dict("url")?.ToString(), ""),
                .icon = If(dict.ContainsKey("icon"), dict("icon")?.ToString(), "bi-globe2")
            }

                If Not String.IsNullOrWhiteSpace(item.title) Then
                    result.Add(item)
                End If
            Next

        Catch ex As Exception
            'Throw New Exception("JSON_PARSE_FAILED: " & ex.Message)
            Return result
        End Try

        Return result
    End Function

    Private Class ExtLinkItem
        Public Property title As String
        Public Property url As String
        Public Property icon As String
    End Class


End Class