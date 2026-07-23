Imports System.Web.Services
Imports System.Data
Imports System.Data.SqlClient
Imports System.Text
Imports System.Web.UI

Partial Public Class home1
    Inherits System.Web.UI.Page

    ' Equipment / Activity / External Links — unchanged source.
    Private ReadOnly CS_D As String = "Server=10.155.128.50;Database=DB_Drive1;User=automation;Password=Pass1234;TrustServerCertificate=True;"
    Private ReadOnly connStrr As String = "Server=10.155.128.50; Database=DB_Drive1; User=automation; Password=Pass1234; TrustServerCertificate=True"

    ' OEE / Andon summary — now the same source + "Auto" tables as OEEAutoSync.aspx.vb
    ' (DBRecord.Daily_OEE_Auto / DBRecord.Daily_Andon_Auto) instead of the old
    ' DB_Drive1.Daily_OEE / DB_Drive1.Daily_Andon.
    Private ReadOnly CS_REC As String = "Server=10.155.128.50;Database=DBRecord;User=automation;Password=Pass1234;TrustServerCertificate=True;Connect Timeout=30;"

    ' -- helpers ------------------------------------------------------------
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

    ' -- PAGE LOAD ----------------------------------------------------------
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

        ' Admin flag
        Dim lvl As Integer = 0
        If Session("Level_ID") IsNot Nothing Then
            Integer.TryParse(Session("Level_ID").ToString(), lvl)
        End If
        hfIsAdmin.Value = If(lvl = 1, "1", "0")

        If Not IsPostBack Then
            If Session("Username") IsNot Nothing Then
                Dim username As String = Convert.ToString(Session("Username")).Trim()
                If Not String.IsNullOrEmpty(username) Then
                    userRole.InnerText = GetUserRole(username)
                    userNameName.InnerText = GetName(username)
                End If
            End If
        End If

        ' -- Equipment / Activity (DB_Drive1) ------------------------------
        Using cn As New SqlConnection(CS_D)
            Try
                cn.Open()
                hfConn.Value = "1"

                If TblExists(cn, "tbl_Equipment") Then
                    LoadEquipKPIs(cn)
                Else
                    hfEquipKPI.Value = "{""total"":0,""lines"":0}"
                    hfEquipCats.Value = "[]"
                End If

                If TblExists(cn, "tbl_HistoryWeb") Then
                    LoadActivity(cn)
                    LoadChangeCounts(cn)
                Else
                    hfActivity.Value = "[]"
                    hfChangeCnt.Value = "{""today"":0,""w7"":0}"
                End If
            Catch ex As Exception
                hfConn.Value = "0"
                hfEquipKPI.Value = "{""total"":0,""lines"":0}"
                hfEquipCats.Value = "[]"
                hfActivity.Value = "[]"
                hfChangeCnt.Value = "{""today"":0,""w7"":0}"
                hfErrMsg.Value = ex.Message
            End Try
        End Using

        ' -- OEE / Andon (DBRecord — same "Auto" tables as OEEAutoSync) ----
        Using cn As New SqlConnection(CS_REC)
            Try
                cn.Open()

                If TblExists(cn, "Daily_OEE_Auto") Then
                    LoadOEESummary(cn)
                Else
                    hfOEESummary.Value = "[]"
                    hfOEEKPI.Value = "{""avgOEE"":0,""avgAvail"":0,""avgPerf"":0,""avgQual"":0,""totalDT"":0,""dateCnt"":0,""rangeLabel"":""No data""}"
                End If

                If TblExists(cn, "Daily_Andon_Auto") Then
                    LoadAndonSummary(cn)
                Else
                    hfAndonSummary.Value = "{""bd"":0,""ev"":0,""issues"":[]}"
                    hfAndonKPI.Value = "{""rangeLabel"":""No data"",""worstLine"":""—"",""worstBD"":0}"
                End If

            Catch ex As Exception
                hfOEESummary.Value = "[]"
                hfOEEKPI.Value = "{""avgOEE"":0,""avgAvail"":0,""avgPerf"":0,""avgQual"":0,""totalDT"":0,""dateCnt"":0,""rangeLabel"":""Error""}"
                hfAndonSummary.Value = "{""bd"":0,""ev"":0,""issues"":[]}"
                hfAndonKPI.Value = "{""rangeLabel"":""Error"",""worstLine"":""—"",""worstBD"":0}"
                hfErrMsg.Value = ex.Message
            End Try
        End Using
    End Sub

    Protected Sub btnLogout_Click(sender As Object, e As EventArgs)
        Session.Clear()
        Session.Abandon()
        ' Redirect parent window (main.aspx / frameset) ke halaman login
        Dim script As String = "window.top.location.href = '/main.aspx';"
        ClientScript.RegisterStartupScript(Me.GetType(), "redirectToLogin", script, True)
    End Sub

    Private Function GetUserRole(username As String) As String
        Dim roleName As String = String.Empty
        Try
            Using con As New SqlConnection(connStrr)
                Using cmd As New SqlCommand(
                    "SELECT TOP 1 Level_ID FROM dbo.tbl_User WHERE Username = @Username;", con)
                    cmd.Parameters.Add("@Username", SqlDbType.NVarChar, 100).Value = username
                    con.Open()
                    Dim result As Object = cmd.ExecuteScalar()
                    If result IsNot Nothing AndAlso Not Convert.IsDBNull(result) Then
                        Dim levelId As Integer
                        If Integer.TryParse(Convert.ToString(result), levelId) Then
                            Select Case levelId
                                Case 1 : roleName = "Administrator"
                                Case 2 : roleName = "Engineer"
                                Case 3 : roleName = "Technician"
                                Case 4 : roleName = "Operator"
                                Case 5 : roleName = "Method"
                                Case 6 : roleName = "Quality"
                                Case 7 : roleName = "Engineer"
                                Case Else : roleName = "Unknown"
                            End Select
                        End If
                    End If
                End Using
            End Using
        Catch ex As Exception
            ' Log exception jika diperlukan; return string kosong agar UI tetap jalan
            roleName = String.Empty
        End Try
        Return roleName
    End Function

    Private Function GetName(username As String) As String
        Dim name As String = String.Empty
        Try
            Using con As New SqlConnection(connStrr)
                Using cmd As New SqlCommand(
                    "SELECT TOP 1 Name FROM dbo.tbl_User WHERE Username = @Username;", con)
                    cmd.Parameters.Add("@Username", SqlDbType.NVarChar, 100).Value = username
                    con.Open()
                    Dim result As Object = cmd.ExecuteScalar()
                    If result IsNot Nothing AndAlso Not Convert.IsDBNull(result) Then
                        name = result.ToString()
                    End If
                End Using
            End Using
        Catch ex As Exception
            name = String.Empty
        End Try
        Return name
    End Function

    ' -- EQUIPMENT KPIs -----------------------------------------------------
    Private Sub LoadEquipKPIs(cn As SqlConnection)
        Dim total As Integer = 0, lines As Integer = 0
        Using cmd As New SqlCommand("SELECT COUNT(*) FROM tbl_Equipment", cn)
            total = CInt(cmd.ExecuteScalar())
        End Using
        Using cmd As New SqlCommand("SELECT COUNT(DISTINCT line) FROM tbl_Equipment WHERE line IS NOT NULL", cn)
            lines = CInt(cmd.ExecuteScalar())
        End Using
        hfEquipKPI.Value = "{""total"":" & total & ",""lines"":" & lines & "}"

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

    ' -- ACTIVITY -----------------------------------------------------------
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

    ' -- CHANGE COUNTS ------------------------------------------------------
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

    ' ----------------------------------------------------------------------
    '  OEE SUMMARY — from DBRecord.Daily_OEE_Auto (same table/DB as
    '  OEEAutoSync.aspx.vb). OEE/Avail/Perf/Qual are weighted ratios of
    '  summed hours (SUM(UT_Good)/SUM(SPT) etc.) — NOT an average of a
    '  stored per-row percentage column, since Daily_OEE_Auto doesn't have
    '  one; this matches LoadOEEStations/LoadKPIs in OEEAutoSync.aspx.vb.
    '  Range: last N days that have data (up to 30), or last 7 calendar days
    '  Returns:
    '    hfOEESummary  = [{line, oee, avail, perf, qual, stations, dt}]
    '    hfOEEKPI      = {avgOEE, avgAvail, avgPerf, avgQual, totalDT,
    '                     dateCnt, lineCount, bestLine, worstLine, rangeLabel}
    ' ----------------------------------------------------------------------
    Private Sub LoadOEESummary(cn As SqlConnection)
        ' Find the latest date with data, then go back 6 more days (7-day window)
        Dim dtTo As Date = Date.Today
        Dim dtFrom As Date = dtTo.AddDays(-6)

        Using cmd As New SqlCommand(
            "SELECT MAX(TxDate) FROM Daily_OEE_Auto WHERE SPT>0", cn)
            Dim res = cmd.ExecuteScalar()
            If res IsNot Nothing AndAlso res IsNot DBNull.Value Then
                dtTo = CDate(res)
                dtFrom = dtTo.AddDays(-6)
            End If
        End Using

        Dim rangeLabel As String = dtFrom.ToString("dd MMM") & " – " & dtTo.ToString("dd MMM yyyy")

        ' -- Per-line summary (weighted ratios) ----------------------------
        Dim sbLines As New StringBuilder("[") : Dim first = True
        Dim sqlLines = "
            SELECT
                o.LineName,
                ROUND(CASE WHEN SUM(ISNULL(o.SPT,0))>0
                      THEN SUM(ISNULL(o.UT_Good,0))*100.0/SUM(ISNULL(o.SPT,0)) END,1) AS avgOEE,
                ROUND(CASE WHEN SUM(ISNULL(o.SPT,0))>0
                      THEN SUM(ISNULL(o.UPT,0))*100.0/SUM(ISNULL(o.SPT,0)) END,1) AS avgAvail,
                ROUND(CASE WHEN SUM(ISNULL(o.UPT,0))>0
                      THEN SUM(ISNULL(o.RT,0))*100.0/SUM(ISNULL(o.UPT,0)) END,1) AS avgPerf,
                ROUND(CASE WHEN SUM(ISNULL(o.RT,0))>0
                      THEN SUM(ISNULL(o.UT_Good,0))*100.0/SUM(ISNULL(o.RT,0)) END,1) AS avgQual,
                COUNT(DISTINCT o.StationDesc) AS stations,
                ROUND(SUM(ISNULL(o.Downtime,0)),2) AS totalDT
            FROM Daily_OEE_Auto o
            WHERE o.TxDate BETWEEN @dtFrom AND @dtTo AND o.SPT > 0
            GROUP BY o.LineName
            ORDER BY avgOEE DESC"

        Using cmd As New SqlCommand(sqlLines, cn)
            cmd.Parameters.AddWithValue("@dtFrom", dtFrom)
            cmd.Parameters.AddWithValue("@dtTo", dtTo)
            Using dr = cmd.ExecuteReader()
                While dr.Read()
                    If Not first Then sbLines.Append(",")
                    first = False
                    sbLines.Append("{" &
                        """line"":" & Js(dr("LineName")) & "," &
                        """oee"":" & JsN(dr("avgOEE")) & "," &
                        """avail"":" & JsN(dr("avgAvail")) & "," &
                        """perf"":" & JsN(dr("avgPerf")) & "," &
                        """qual"":" & JsN(dr("avgQual")) & "," &
                        """stations"":" & JsI(dr("stations")) & "," &
                        """dt"":" & JsN(dr("totalDT")) & "}")
                End While
            End Using
        End Using
        sbLines.Append("]")
        hfOEESummary.Value = sbLines.ToString()

        ' -- Overall KPIs (weighted across all lines, not average-of-averages) --
        Dim sqlKPI = "
            SELECT
                ROUND(CASE WHEN SUM(ISNULL(o.SPT,0))>0
                      THEN SUM(ISNULL(o.UT_Good,0))*100.0/SUM(ISNULL(o.SPT,0)) END,1) AS avgOEE,
                ROUND(CASE WHEN SUM(ISNULL(o.SPT,0))>0
                      THEN SUM(ISNULL(o.UPT,0))*100.0/SUM(ISNULL(o.SPT,0)) END,1) AS avgAvail,
                ROUND(CASE WHEN SUM(ISNULL(o.UPT,0))>0
                      THEN SUM(ISNULL(o.RT,0))*100.0/SUM(ISNULL(o.UPT,0)) END,1) AS avgPerf,
                ROUND(CASE WHEN SUM(ISNULL(o.RT,0))>0
                      THEN SUM(ISNULL(o.UT_Good,0))*100.0/SUM(ISNULL(o.RT,0)) END,1) AS avgQual,
                ROUND(SUM(ISNULL(o.Downtime,0)),1) AS totalDT,
                COUNT(DISTINCT o.TxDate) AS dateCnt,
                COUNT(DISTINCT o.LineName) AS lineCount
            FROM Daily_OEE_Auto o
            WHERE o.TxDate BETWEEN @dtFrom AND @dtTo AND o.SPT > 0"

        Dim avgOEE As Double = 0, avgAvail As Double = 0
        Dim avgPerf As Double = 0, avgQual As Double = 0
        Dim totalDT As Double = 0, dateCnt As Integer = 0, lineCount As Integer = 0

        Using cmd As New SqlCommand(sqlKPI, cn)
            cmd.Parameters.AddWithValue("@dtFrom", dtFrom)
            cmd.Parameters.AddWithValue("@dtTo", dtTo)
            Using dr = cmd.ExecuteReader()
                If dr.Read() Then
                    avgOEE = SafeDbl(dr, "avgOEE")
                    avgAvail = SafeDbl(dr, "avgAvail")
                    avgPerf = SafeDbl(dr, "avgPerf")
                    avgQual = SafeDbl(dr, "avgQual")
                    totalDT = SafeDbl(dr, "totalDT")
                    dateCnt = If(IsDBNull(dr("dateCnt")), 0, CInt(dr("dateCnt")))
                    lineCount = If(IsDBNull(dr("lineCount")), 0, CInt(dr("lineCount")))
                End If
            End Using
        End Using

        ' Best line (highest weighted OEE)
        Dim bestLine As String = "—"
        Using cmd As New SqlCommand(
            "SELECT TOP 1 LineName FROM Daily_OEE_Auto " &
            "WHERE TxDate BETWEEN @dtFrom AND @dtTo AND SPT>0 " &
            "GROUP BY LineName ORDER BY SUM(ISNULL(UT_Good,0))/NULLIF(SUM(ISNULL(SPT,0)),0) DESC", cn)
            cmd.Parameters.AddWithValue("@dtFrom", dtFrom)
            cmd.Parameters.AddWithValue("@dtTo", dtTo)
            Dim res = cmd.ExecuteScalar()
            If res IsNot Nothing AndAlso res IsNot DBNull.Value Then bestLine = res.ToString()
        End Using

        ' Worst line (lowest weighted OEE, must have data)
        Dim worstLine As String = "—"
        Using cmd As New SqlCommand(
            "SELECT TOP 1 LineName FROM Daily_OEE_Auto " &
            "WHERE TxDate BETWEEN @dtFrom AND @dtTo AND SPT>0 " &
            "GROUP BY LineName HAVING SUM(ISNULL(UT_Good,0))>0 " &
            "ORDER BY SUM(ISNULL(UT_Good,0))/NULLIF(SUM(ISNULL(SPT,0)),0) ASC", cn)
            cmd.Parameters.AddWithValue("@dtFrom", dtFrom)
            cmd.Parameters.AddWithValue("@dtTo", dtTo)
            Dim res = cmd.ExecuteScalar()
            If res IsNot Nothing AndAlso res IsNot DBNull.Value Then worstLine = res.ToString()
        End Using

        Dim ic = System.Globalization.CultureInfo.InvariantCulture
        hfOEEKPI.Value = "{" &
            """avgOEE"":" & Math.Round(avgOEE, 1).ToString(ic) & "," &
            """avgAvail"":" & Math.Round(avgAvail, 1).ToString(ic) & "," &
            """avgPerf"":" & Math.Round(avgPerf, 1).ToString(ic) & "," &
            """avgQual"":" & Math.Round(avgQual, 1).ToString(ic) & "," &
            """totalDT"":" & Math.Round(totalDT, 1).ToString(ic) & "," &
            """dateCnt"":" & dateCnt & "," &
            """lineCount"":" & lineCount & "," &
            """bestLine"":" & Js(bestLine) & "," &
            """worstLine"":" & Js(worstLine) & "," &
            """rangeLabel"":" & Js(rangeLabel) & "}"
    End Sub

    ' ----------------------------------------------------------------------
    '  ANDON SUMMARY — from DBRecord.Daily_Andon_Auto (same table/DB as
    '  OEEAutoSync.aspx.vb's LoadAndonByLine/LoadAndonByIssue).
    '  Same 7-day window as OEE
    '  Returns:
    '    hfAndonSummary = {bd, ev, avgBD, issues:[{issue,ev,bd}]}
    '    hfAndonKPI     = {rangeLabel, worstLine, worstBD, topIssue}
    ' ----------------------------------------------------------------------
    Private Sub LoadAndonSummary(cn As SqlConnection)
        Dim dtTo As Date = Date.Today
        Dim dtFrom As Date = dtTo.AddDays(-6)

        Using cmd As New SqlCommand(
            "SELECT MAX(TxDate) FROM Daily_Andon_Auto WHERE BD_Hours>0", cn)
            Dim res = cmd.ExecuteScalar()
            If res IsNot Nothing AndAlso res IsNot DBNull.Value Then
                dtTo = CDate(res)
                dtFrom = dtTo.AddDays(-6)
            End If
        End Using

        Dim rangeLabel As String = dtFrom.ToString("dd MMM") & " – " & dtTo.ToString("dd MMM yyyy")

        ' -- Totals --------------------------------------------------------
        Dim totalBD As Double = 0, totalEv As Integer = 0, avgBD As Double = 0
        Using cmd As New SqlCommand(
            "SELECT COUNT(*) AS ev, ISNULL(SUM(BD_Hours),0) AS bd " &
            "FROM Daily_Andon_Auto " &
            "WHERE TxDate BETWEEN @dtFrom AND @dtTo AND BD_Hours>0", cn)
            cmd.Parameters.AddWithValue("@dtFrom", dtFrom)
            cmd.Parameters.AddWithValue("@dtTo", dtTo)
            Using dr = cmd.ExecuteReader()
                If dr.Read() Then
                    totalEv = If(IsDBNull(dr("ev")), 0, CInt(dr("ev")))
                    Double.TryParse(If(IsDBNull(dr("bd")), "0", dr("bd").ToString()), totalBD)
                End If
            End Using
        End Using
        If totalEv > 0 Then avgBD = totalBD / totalEv

        ' -- Top issues ----------------------------------------------------
        Dim sbIssues As New StringBuilder : sbIssues.Append("[")
        Dim first = True
        Using cmd As New SqlCommand(
            "SELECT TOP 8 Issue, COUNT(*) AS ev, ROUND(SUM(BD_Hours),1) AS bd " &
            "FROM Daily_Andon_Auto " &
            "WHERE TxDate BETWEEN @dtFrom AND @dtTo AND Issue IS NOT NULL AND BD_Hours>0 " &
            "GROUP BY Issue ORDER BY bd DESC", cn)
            cmd.Parameters.AddWithValue("@dtFrom", dtFrom)
            cmd.Parameters.AddWithValue("@dtTo", dtTo)
            Using dr = cmd.ExecuteReader()
                While dr.Read()
                    If Not first Then sbIssues.Append(",")
                    first = False
                    sbIssues.Append("{""issue"":" & Js(dr("Issue")) &
                                    ",""ev"":" & JsI(dr("ev")) &
                                    ",""bd"":" & JsN(dr("bd")) & "}")
                End While
            End Using
        End Using
        sbIssues.Append("]")

        ' -- Worst line by BD (NodeName = line, per Daily_Andon_Auto) ------
        Dim worstLine As String = "—"
        Dim worstBD As Double = 0
        Using cmd As New SqlCommand(
            "SELECT TOP 1 NodeName, ROUND(SUM(BD_Hours),1) AS bd " &
            "FROM Daily_Andon_Auto " &
            "WHERE TxDate BETWEEN @dtFrom AND @dtTo AND BD_Hours>0 " &
            "GROUP BY NodeName ORDER BY bd DESC", cn)
            cmd.Parameters.AddWithValue("@dtFrom", dtFrom)
            cmd.Parameters.AddWithValue("@dtTo", dtTo)
            Using dr = cmd.ExecuteReader()
                If dr.Read() Then
                    worstLine = If(IsDBNull(dr("NodeName")), "—", dr("NodeName").ToString())
                    Double.TryParse(If(IsDBNull(dr("bd")), "0", dr("bd").ToString()), worstBD)
                End If
            End Using
        End Using

        ' -- Top issue name -------------------------------------------------
        Dim topIssue As String = "—"
        Using cmd As New SqlCommand(
            "SELECT TOP 1 Issue FROM Daily_Andon_Auto " &
            "WHERE TxDate BETWEEN @dtFrom AND @dtTo AND Issue IS NOT NULL AND BD_Hours>0 " &
            "GROUP BY Issue ORDER BY SUM(BD_Hours) DESC", cn)
            cmd.Parameters.AddWithValue("@dtFrom", dtFrom)
            cmd.Parameters.AddWithValue("@dtTo", dtTo)
            Dim res = cmd.ExecuteScalar()
            If res IsNot Nothing AndAlso res IsNot DBNull.Value Then topIssue = res.ToString()
        End Using

        Dim ic = System.Globalization.CultureInfo.InvariantCulture
        hfAndonSummary.Value = "{" &
            """bd"":" & Math.Round(totalBD, 1).ToString(ic) & "," &
            """ev"":" & totalEv & "," &
            """avgBD"":" & Math.Round(avgBD, 3).ToString(ic) & "," &
            """issues"":" & sbIssues.ToString() & "}"

        hfAndonKPI.Value = "{" &
            """rangeLabel"":" & Js(rangeLabel) & "," &
            """worstLine"":" & Js(worstLine) & "," &
            """worstBD"":" & Math.Round(worstBD, 1).ToString(ic) & "," &
            """topIssue"":" & Js(topIssue) & "}"
    End Sub

    ' -- EXTERNAL LINKS PageMethods -----------------------------------------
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

    Private Shared Function GetCS() As String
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
        If String.IsNullOrWhiteSpace(json) OrElse json.Trim() = "[]" Then Return result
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
                If Not String.IsNullOrWhiteSpace(item.title) Then result.Add(item)
            Next
        Catch ex As Exception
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