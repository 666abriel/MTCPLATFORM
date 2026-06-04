Imports System.Data.SqlClient
Imports System.Text
Imports System.Web
Imports System.Globalization

' ════════════════════════════════════════════════════════════════
'  pcperformance.aspx.vb
'  PC Performance Monitor — Code-Behind
'
'  Initial load : Page_Load → hfPCData JSON
'  Live polling  : GetPCData() WebMethod → JS calls every 5 s
' ════════════════════════════════════════════════════════════════
Partial Public Class PCPerformance
    Inherits System.Web.UI.Page

    Private ReadOnly CS As String =
        "Server=10.155.128.50;Database=DB_IIOT;User=automation;" &
        "Password=Pass1234;TrustServerCertificate=True;"

    ' ── Data model ────────────────────────────────────────────
    Private Class PCRow
        Public Property Hostname As String = ""
        Public Property Line As String = ""
        Public Property Station As String = ""
        Public Property IPaddress As String = ""
        Public Property CPUusage As Double = 0
        Public Property RAMusage As Double = 0
        Public Property DiskUsage As Double = 0
        Public Property CurrentRAM As Double = 0
        Public Property MaxRAM As Double = 0
        Public Property CurrentDisk As Double = 0
        Public Property MaxDisk As Double = 0
        Public Property Temperature As Double = 0
        Public Property LimitCPU As Double = 90
        Public Property LimitRAM As Double = 90
        Public Property LimitDisk As Double = 90
        Public Property LimitTemperature As Double = 40
        Public Property LastUpdate As String = "-"
    End Class

    ' ══════════════════════════════════════════════════════════
    '  PAGE LOAD
    ' ══════════════════════════════════════════════════════════
    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load
        If Session("Username") Is Nothing AndAlso Session("user_id") Is Nothing Then
            Response.Redirect("~/Pages/Auth/login.aspx")
            Return
        End If
        LoadAndRender()
    End Sub

    Private Sub LoadAndRender()
        Try
            Dim allData = _LoadData(CS)
            Dim total = allData.Count

            Dim healthy = allData.Where(Function(r) _StatusOf(r) = "healthy").Count()
            Dim warning = allData.Where(Function(r) _StatusOf(r) = "warning").Count()
            Dim critical = allData.Where(Function(r) _StatusOf(r) = "critical").Count()


            litTotal.Text = total.ToString()
            litHealthy.Text = healthy.ToString()
            litWarning.Text = warning.ToString()
            litCritical.Text = critical.ToString()

            hfPCData.Value = _BuildJson(allData)
            pnlError.Visible = False

        Catch ex As SqlException
            ShowError("Database error " & ex.Number & ": " & ex.Message)
        Catch ex As Exception
            ShowError("Error: " & ex.Message)
        End Try
    End Sub

    Private Sub ShowError(msg As String)
        pnlError.Visible = True
        litErrMsg.Text = HttpUtility.HtmlEncode(msg)
        hfPCData.Value = "{""_s"":{""total"":0,""healthy"":0,""warning"":0,""critical"":0},""pcs"":[]}"
        litTotal.Text = "—" : litHealthy.Text = "—"
        litWarning.Text = "—" : litCritical.Text = "—"
    End Sub

    ' ══════════════════════════════════════════════════════════
    '  GetPCData WebMethod  (called by JS every 5 seconds)
    ' ══════════════════════════════════════════════════════════
    <System.Web.Services.WebMethod(EnableSession:=True)>
    Public Shared Function GetPCData() As String
        Dim sess = HttpContext.Current.Session
        If sess("Username") Is Nothing AndAlso sess("user_id") Is Nothing Then
            Return "{""error"":""auth""}"
        End If
        Dim cs As String =
            "Server=10.155.128.50;Database=DB_IIOT;User=automation;" &
            "Password=Pass1234;TrustServerCertificate=True;"
        Try
            Return _BuildJson(_LoadData(cs))
        Catch ex As SqlException
            Return "{""error"":""DB " & ex.Number & """}"
        Catch ex As Exception
            Return "{""error"":1}"
        End Try
    End Function

    ' ── Load all rows ─────────────────────────────────────────
    Private Shared Function _LoadData(cs As String) As List(Of PCRow)
        Dim result As New List(Of PCRow)
        Using cn As New SqlConnection(cs)
            cn.Open()
            Const sql As String =
                "SELECT [Hostname],[Line],[Station],[IPaddress],[CPUusage],[RAMusage],[DiskUsage]," &
                "       [CurrentRAM],[MaxRAM],[CurrentDisk],[MaxDisk],[Temperature]," &
                "       [LimitCPU],[LimitRAM],[LimitDisk],[LimitTemperature],[LastUpdate] " &
                "FROM   [DB_IIOT].[dbo].[tbl_PCcheck] " &
                "ORDER  BY [Line],[Station],[Hostname]"
            Using cmd As New SqlCommand(sql, cn)
                cmd.CommandTimeout = 30
                Using dr As SqlDataReader = cmd.ExecuteReader()
                    While dr.Read()
                        Dim cpu = SafeDbl(dr, "CPUusage")
                        Dim ram = SafeDbl(dr, "RAMusage")
                        Dim disk = SafeDbl(dr, "DiskUsage")
                        Dim cRam = SafeDbl(dr, "CurrentRAM")
                        Dim mRam = SafeDbl(dr, "MaxRAM")
                        Dim cDisk = SafeDbl(dr, "CurrentDisk")
                        Dim mDisk = SafeDbl(dr, "MaxDisk")
                        ' Fallback: compute % from GB values if % not available
                        If ram <= 0 AndAlso mRam > 0 Then ram = (cRam / mRam) * 100.0
                        If disk <= 0 AndAlso mDisk > 0 Then disk = (cDisk / mDisk) * 100.0
                        result.Add(New PCRow With {
                            .Hostname = SafeStr(dr, "Hostname", "Unknown"),
                            .Line = SafeStr(dr, "Line", "-"),
                            .Station = SafeStr(dr, "Station", "-"),
                            .IPaddress = SafeStr(dr, "IPaddress", "-"),
                            .CPUusage = cpu, .RAMusage = ram, .DiskUsage = disk,
                            .CurrentRAM = cRam, .MaxRAM = mRam,
                            .CurrentDisk = cDisk, .MaxDisk = mDisk,
                            .Temperature = SafeDbl(dr, "Temperature"),
                            .LimitCPU = _Safe(SafeDbl(dr, "LimitCPU"), 90),
                            .LimitRAM = _Safe(SafeDbl(dr, "LimitRAM"), 90),
                            .LimitDisk = _Safe(SafeDbl(dr, "LimitDisk"), 90),
                            .LimitTemperature = _Safe(SafeDbl(dr, "LimitTemperature"), 40),
                            .LastUpdate = SafeDate(dr, "LastUpdate")
                        })
                    End While
                End Using
            End Using
        End Using
        Return result
    End Function

    ' ── Build JSON ────────────────────────────────────────────
    Private Shared Function _BuildJson(all As List(Of PCRow)) As String

        Dim healthy = all.Where(Function(r) _StatusOf(r) = "healthy").Count()
        Dim warning = all.Where(Function(r) _StatusOf(r) = "warning").Count()
        Dim critical = all.Where(Function(r) _StatusOf(r) = "critical").Count()

        Dim sb As New StringBuilder("{")
        sb.AppendFormat("""_t"":""{0}"",", DateTime.Now.ToString("HH:mm:ss"))
        sb.AppendFormat("""_s"":{{""total"":{0},""healthy"":{1},""warning"":{2},""critical"":{3}}},",
                        all.Count, healthy, warning, critical)
        sb.Append("""pcs"":[")
        Dim first = True
        For Each r In all
            If Not first Then sb.Append(",")
            first = False
            sb.AppendFormat(
                "{{""h"":{0},""ln"":{1},""st"":{2},""ip"":{3}," &
                """cpu"":{4},""ram"":{5},""disk"":{6}," &
                """cram"":{7},""mram"":{8},""cdisk"":{9},""mdisk"":{10}," &
                """temp"":{11},""lcpu"":{12},""lram"":{13},""ldisk"":{14},""ltemp"":{15}," &
                """upd"":{16},""status"":""{17}""}}",
                EJQ(r.Hostname), EJQ(r.Line), EJQ(r.Station), EJQ(r.IPaddress),
                F2(r.CPUusage), F2(r.RAMusage), F2(r.DiskUsage),
                F2(r.CurrentRAM), F2(r.MaxRAM), F2(r.CurrentDisk), F2(r.MaxDisk),
                F1(r.Temperature), F0(r.LimitCPU), F0(r.LimitRAM), F0(r.LimitDisk), F0(r.LimitTemperature),
                EJQ(r.LastUpdate), _StatusOf(r))
        Next
        sb.Append("]}")
        Return sb.ToString()
    End Function

    ' ── Status logic ──────────────────────────────────────────
    '  % of limit: (value / limit) * 100
    '  healthy  = all < 60 %
    '  warning  = any >= 60 % (but < 85 %)
    '  critical = any >= 85 %
    Private Shared Function _StatusOf(r As PCRow) As String
        Dim pcts = New Double() {
            _PctOfLim(r.CPUusage, r.LimitCPU),
            _PctOfLim(r.RAMusage, r.LimitRAM),
            _PctOfLim(r.DiskUsage, r.LimitDisk),
            _PctOfLim(r.Temperature, r.LimitTemperature)
        }
        If pcts.Any(Function(p) p >= 85) Then Return "critical"
        If pcts.Any(Function(p) p >= 60) Then Return "warning"
        Return "healthy"
    End Function

    Private Shared Function _PctOfLim(v As Double, lim As Double) As Double
        If lim <= 0 Then Return v
        Return (v / lim) * 100.0
    End Function

    ' ── Helpers ───────────────────────────────────────────────
    Private Shared Function _Safe(v As Double, fallback As Double) As Double
        Return If(v > 0, v, fallback)
    End Function

    Private Shared Function SafeStr(dr As SqlDataReader, col As String,
                                    Optional def As String = "") As String
        Try
            If IsDBNull(dr(col)) Then Return def
            Dim s = dr(col).ToString().Trim()
            Return If(String.IsNullOrEmpty(s), def, s)
        Catch : Return def : End Try
    End Function

    Private Shared Function SafeDbl(dr As SqlDataReader, col As String,
                                    Optional def As Double = 0) As Double
        Try
            If IsDBNull(dr(col)) Then Return def
            ' Handle both dot and comma as decimal separator
            Dim s = dr(col).ToString().Trim().Replace(",", ".")
            Dim d As Double
            Return If(Double.TryParse(s, NumberStyles.Any,
                                      CultureInfo.InvariantCulture, d), d, def)
        Catch : Return def : End Try
    End Function

    Private Shared Function SafeDate(dr As SqlDataReader, col As String) As String
        Try
            If IsDBNull(dr(col)) Then Return "-"
            Return CDate(dr(col)).ToString("yyyy-MM-dd HH:mm:ss")
        Catch : Return "-" : End Try
    End Function

    Private Shared Function EJ(s As String) As String
        If s Is Nothing Then Return ""
        Return s.Replace("\", "\\").Replace("""", "\""").Replace(Chr(13), "").Replace(Chr(10), " ")
    End Function

    Private Shared Function EJQ(s As String) As String
        Return """" & EJ(If(s Is Nothing, "", s)) & """"
    End Function

    Private Shared Function F2(v As Double) As String
        Return v.ToString("F2", CultureInfo.InvariantCulture)
    End Function
    Private Shared Function F1(v As Double) As String
        Return v.ToString("F1", CultureInfo.InvariantCulture)
    End Function
    Private Shared Function F0(v As Double) As String
        Return v.ToString("F0", CultureInfo.InvariantCulture)
    End Function

End Class