Imports System
Imports System.Collections.Generic
Imports System.Configuration
Imports System.Data
Imports System.Data.SqlClient
Imports System.Web.Services


Public Class pc_performance
    Inherits System.Web.UI.Page
    Dim connStr As String = "Server=10.155.128.50; Database=DB_IIOT; User=automation; Password=Pass1234; TrustServerCertificate=True"

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("Username") Is Nothing Then
            Response.Redirect("~/Pages/auth/login.aspx")
            Return
        End If

        If Not IsPostBack Then
            BindDataOnce()
        End If
    End Sub


    Private Sub BindDataOnce()
        Dim dt As DataTable = LoadDataTable()

        ' Kolom turunan untuk binding awal
        AddColumnIfMissing(dt, "CardId", GetType(String))
        AddColumnIfMissing(dt, "CardKey", GetType(String))

        ' Persentase usage dasar (tetap ditampilkan di text)
        AddColumnIfMissing(dt, "CpuUsageText", GetType(String))
        AddColumnIfMissing(dt, "RamCountText", GetType(String))
        AddColumnIfMissing(dt, "RamUsageText", GetType(String))
        AddColumnIfMissing(dt, "DiskCountText", GetType(String))
        AddColumnIfMissing(dt, "DiskUsageText", GetType(String))
        AddColumnIfMissing(dt, "TempText", GetType(String))

        ' Persen terhadap limit + warna untuk semua bar
        AddColumnIfMissing(dt, "CpuLimitPercent", GetType(Integer))
        AddColumnIfMissing(dt, "RamLimitPercent", GetType(Integer))
        AddColumnIfMissing(dt, "DiskLimitPercent", GetType(Integer))
        AddColumnIfMissing(dt, "TempPercent", GetType(Integer))

        AddColumnIfMissing(dt, "CpuColorClass", GetType(String))
        AddColumnIfMissing(dt, "RamColorClass", GetType(String))
        AddColumnIfMissing(dt, "DiskColorClass", GetType(String))
        AddColumnIfMissing(dt, "TempColorClass", GetType(String))

        Dim idx As Integer = 0
        For Each row As DataRow In dt.Rows
            idx += 1
            row("CardId") = "card_" & idx.ToString()
            row("CardKey") = MakeKey(SafeStr(row("Hostname")), SafeStr(row("Line")), SafeStr(row("Station")))

            ' ==== CPU ====
            Dim cpuUsage As Double = SafeDouble(row("CPUUsage"))
            Dim limitCPU As Double = SafeDouble(row("LimitCPU"))
            Dim cpuLimitPercent As Integer = ComputePercentOfLimit(cpuUsage, limitCPU)
            row("CpuLimitPercent") = cpuLimitPercent
            row("CpuColorClass") = PickColorClass(cpuLimitPercent)
            row("CpuUsageText") = $"{CInt(Math.Round(cpuUsage))}%"

            ' ==== RAM ====
            Dim ramUsage As Double = SafeDouble(row("RAMUsage"))
            Dim curR As Double = SafeDouble(row("CurrentRAM"))
            Dim maxR As Double = SafeDouble(row("MaxRAM"))
            If ramUsage <= 0 AndAlso maxR > 0 Then ramUsage = (curR / maxR) * 100.0
            Dim limitRAM As Double = SafeDouble(row("LimitRAM"))
            Dim ramLimitPercent As Integer = ComputePercentOfLimit(ramUsage, limitRAM)
            row("RamLimitPercent") = ramLimitPercent
            row("RamColorClass") = PickColorClass(ramLimitPercent)
            row("RamCountText") = $"{CInt(curR)}/{CInt(maxR)}"
            row("RamUsageText") = $"{CInt(Math.Round(ramUsage))}%"

            ' ==== Disk ====
            Dim diskUsage As Double = SafeDouble(row("DiskUsage"))
            Dim curD As Double = SafeDouble(row("CurrentDisk"))
            Dim maxD As Double = SafeDouble(row("MaxDisk"))
            If diskUsage <= 0 AndAlso maxD > 0 Then diskUsage = (curD / maxD) * 100.0
            Dim limitDisk As Double = SafeDouble(row("LimitDisk"))
            Dim diskLimitPercent As Integer = ComputePercentOfLimit(diskUsage, limitDisk)
            row("DiskLimitPercent") = diskLimitPercent
            row("DiskColorClass") = PickColorClass(diskLimitPercent)
            row("DiskCountText") = $"{CInt(curD)}/{CInt(maxD)}"
            row("DiskUsageText") = $"{CInt(Math.Round(diskUsage))}%"

            ' ==== Temperature ====
            Dim tempVal As Double = SafeDouble(row("Temperature"))
            Dim limitTemp As Double = SafeDouble(row("LimitTemperature"))
            Dim tempPercent As Integer = ComputePercentOfLimit(tempVal, limitTemp)
            row("TempPercent") = tempPercent
            row("TempColorClass") = PickColorClass(tempPercent)
            row("TempText") = $"{tempVal.ToString("0.#")} C"
        Next

        rptCards.DataSource = dt
        rptCards.DataBind()
    End Sub

    Private Shared Function LoadDataTable() As DataTable
        Dim connStr As String = "Server=10.155.128.50; Database=DB_IIOT; User=automation; Password=Pass1234; TrustServerCertificate=True"

        Dim dt As New DataTable()
        Using con As New SqlConnection(connStr)
            Using cmd As New SqlCommand("
                SELECT Hostname, Line, Station, IPAddress,
                       CPUUsage, RAMUsage, DiskUsage,
                       CurrentRAM, MaxRAM, CurrentDisk, MaxDisk,
                       Temperature, LimitCPU, LimitRAM, LimitDisk, LimitTemperature,
                       LastUpdate
                FROM dbo.tbl_PCcheck
                ORDER BY Line, Station;", con)
                Using da As New SqlDataAdapter(cmd)
                    da.Fill(dt)
                End Using
            End Using
        End Using
        Return dt
    End Function

    ' ========= AJAX WebMethod: send data realtime =========
    <WebMethod()>
    Public Shared Function FetchDashboardData() As List(Of CardDto)
        Dim connStr As String = "Server=10.155.128.50; Database=DB_IIOT; User=automation; Password=Pass1234; TrustServerCertificate=True"

        Dim list As New List(Of CardDto)()
        Using con As New SqlConnection(connStr)
            Using cmd As New SqlCommand("
                SELECT Hostname, Line, Station, IPAddress,
                       CPUUsage, RAMUsage, DiskUsage,
                       CurrentRAM, MaxRAM, CurrentDisk, MaxDisk,
                       Temperature, LimitCPU, LimitRAM, LimitDisk, LimitTemperature,
                       LastUpdate
                FROM dbo.tbl_PCcheck
                ORDER BY Line, Station;", con)
                con.Open()
                Using rd As SqlDataReader = cmd.ExecuteReader()
                    Dim idx As Integer = 0
                    While rd.Read()
                        idx += 1
                        Dim dto As New CardDto()
                        dto.Hostname = SafeStr(rd("Hostname"))
                        dto.Line = SafeStr(rd("Line"))
                        dto.Station = SafeStr(rd("Station"))
                        dto.IPAddress = SafeStr(rd("IPAddress"))
                        dto.CardId = "card_" & idx.ToString()
                        dto.Key = MakeKey(dto.Hostname, dto.Line, dto.Station)

                        ' CPU
                        dto.CPUPercent = SafeInt(rd("CPUUsage"))
                        dto.LimitCPU = SafeDouble(rd("LimitCPU"))
                        dto.CpuLimitPercent = ComputePercentOfLimit(dto.CPUPercent, dto.LimitCPU)
                        dto.CpuColorClass = PickColorClass(dto.CpuLimitPercent)

                        ' RAM
                        dto.RAMPercent = SafeInt(rd("RAMUsage"))
                        Dim curR As Double = SafeDouble(rd("CurrentRAM"))
                        Dim maxR As Double = SafeDouble(rd("MaxRAM"))
                        If dto.RAMPercent <= 0 AndAlso maxR > 0 Then
                            dto.RAMPercent = CInt(Math.Round((curR / maxR) * 100.0))
                        End If
                        dto.CurrentRAM = CInt(Math.Truncate(curR))
                        dto.MaxRAM = CInt(Math.Truncate(maxR))
                        dto.LimitRAM = SafeDouble(rd("LimitRAM"))
                        dto.RamLimitPercent = ComputePercentOfLimit(dto.RAMPercent, dto.LimitRAM)
                        dto.RamColorClass = PickColorClass(dto.RamLimitPercent)

                        ' Disk
                        dto.DiskPercent = SafeInt(rd("DiskUsage"))
                        Dim curD As Double = SafeDouble(rd("CurrentDisk"))
                        Dim maxD As Double = SafeDouble(rd("MaxDisk"))
                        If dto.DiskPercent <= 0 AndAlso maxD > 0 Then
                            dto.DiskPercent = CInt(Math.Round((curD / maxD) * 100.0))
                        End If
                        dto.CurrentDisk = CInt(Math.Truncate(curD))
                        dto.MaxDisk = CInt(Math.Truncate(maxD))
                        dto.LimitDisk = SafeDouble(rd("LimitDisk"))
                        dto.DiskLimitPercent = ComputePercentOfLimit(dto.DiskPercent, dto.LimitDisk)
                        dto.DiskColorClass = PickColorClass(dto.DiskLimitPercent)

                        ' Temperature
                        dto.Temperature = SafeDouble(rd("Temperature"))
                        dto.LimitTemperature = SafeDouble(rd("LimitTemperature"))
                        dto.TempPercent = ComputePercentOfLimit(dto.Temperature, dto.LimitTemperature)
                        dto.TempColorClass = PickColorClass(dto.TempPercent)

                        list.Add(dto)
                    End While
                End Using
            End Using
        End Using
        Return list
    End Function

    ' ========= Helpers (Shared) =========
    Private Shared Sub AddColumnIfMissing(ByRef dt As DataTable, name As String, t As Type)
        If Not dt.Columns.Contains(name) Then dt.Columns.Add(name, t)
    End Sub

    Private Shared Function SafeInt(ByVal obj As Object) As Integer
        If obj Is Nothing OrElse Convert.IsDBNull(obj) Then Return 0
        Dim v As Integer
        If Integer.TryParse(Convert.ToString(obj), v) Then Return v
        Dim d As Double
        If Double.TryParse(Convert.ToString(obj), d) Then Return CInt(Math.Truncate(d))
        Return 0
    End Function

    Private Shared Function SafeDouble(ByVal obj As Object) As Double
        If obj Is Nothing OrElse Convert.IsDBNull(obj) Then Return 0.0R
        Dim v As Double
        If Double.TryParse(Convert.ToString(obj), v) Then Return v
        Return 0.0R
    End Function

    Private Shared Function SafeStr(ByVal obj As Object) As String
        If obj Is Nothing OrElse Convert.IsDBNull(obj) Then Return String.Empty
        Return Convert.ToString(obj)
    End Function

    ' Hitung persen terhadap limit (fallback: kalau limit <= 0 → pakai usage langsung)
    Private Shared Function ComputePercentOfLimit(usage As Double, limit As Double) As Integer
        Dim p As Double
        If limit > 0 Then
            p = (usage / limit) * 100.0
        Else
            p = usage ' assume usage sudah dalam %
        End If
        If p < 0 Then p = 0
        If p > 100 Then p = 100
        Return CInt(Math.Round(p, MidpointRounding.AwayFromZero))
    End Function

    ' Color rules for all graph
    Private Shared Function PickColorClass(percent As Integer) As String
        If percent <= 60 Then
            Return "bar-green"
        ElseIf percent <= 85 Then
            Return "bar-yellow"
        Else
            Return "bar-red"
        End If
    End Function

    Private Shared Function MakeKey(host As String, line As String, station As String) As String
        Return (SafeStr(host) & "|" & SafeStr(line) & "|" & SafeStr(station)).Trim()
    End Function

    ' ========= DTO =========
    Public Class CardDto
        Public Property Key As String
        Public Property CardId As String
        Public Property Line As String
        Public Property Station As String
        Public Property IPAddress As String
        Public Property Hostname As String

        ' CPU
        Public Property CPUPercent As Integer
        Public Property LimitCPU As Double
        Public Property CpuLimitPercent As Integer
        Public Property CpuColorClass As String

        ' RAM
        Public Property CurrentRAM As Integer
        Public Property MaxRAM As Integer
        Public Property RAMPercent As Integer
        Public Property LimitRAM As Double
        Public Property RamLimitPercent As Integer
        Public Property RamColorClass As String

        ' Disk
        Public Property CurrentDisk As Integer
        Public Property MaxDisk As Integer
        Public Property DiskPercent As Integer
        Public Property LimitDisk As Double
        Public Property DiskLimitPercent As Integer
        Public Property DiskColorClass As String

        ' Temperature
        Public Property Temperature As Double
        Public Property LimitTemperature As Double
        Public Property TempPercent As Integer
        Public Property TempColorClass As String
    End Class
End Class

