Imports System.Data.SqlClient
Imports System.Text
Imports System.Web
Imports System.Web.Script.Serialization
Imports System.Globalization
Imports System.Linq

Partial Public Class ContactorCounter
    Inherits System.Web.UI.Page

    Private ReadOnly CS As String = "Server=10.155.128.50;Database=DB_IIOT;User=automation;Password=Pass1234;TrustServerCertificate=True;"

    Private Class CRow
        Public Property LocationID As String = ""
        Public Property PSN As String = ""
        Public Property TypeID As String = ""
        Public Property Name As String = ""
        Public Property Counter As Integer = 0
        Public Property AddressPLC As String = ""
        Public Property InstallDate As String = "-"
        Public Property LastPMDate As String = "-"
        Public Property LastPMBy As String = ""
        Public Property PLCWriteValue As String = ""
        Public Property PLCWriteStatus As String = ""
        Public Property PLCWriteBy As String = ""
        Public Property PLCWriteAt As String = "-"
        Public Property Plant As String = ""
        Public Property Floor As String = ""
        Public Property Line As String = ""
        Public Property Station As String = ""
        Public Property CRef As String = ""
        Public Property CSpec As String = ""
        Public Property CGroup As String = ""
        Public Property MaxCount As Integer = 100000
        Public Property IsDuplicate As Boolean = False
        Public Property InHistory As Boolean = False
    End Class

    Private Class LayoutPos
        Public Property LType As String = ""
        Public Property LKey As String = ""
        Public Property Parent As String = ""
        Public Property PX As Integer = 50
        Public Property PY As Integer = 50
        Public Property Sort As Integer = 0
    End Class

    Private Shared Function _CanEdit() As Boolean
        Dim sess = HttpContext.Current.Session
        If sess Is Nothing Then Return False
        Dim role As String = ""
        For Each k As String In {"UserRole", "role", "Role", "Level", "UserLevel"}
            If sess(k) IsNot Nothing Then role = sess(k).ToString().Trim().ToLower() : Exit For
        Next
        Return role = "admin" Or role = "engineer" Or role = "administrator"
    End Function

    Private Shared Function _Who() As String
        Dim sess = HttpContext.Current.Session
        If sess Is Nothing Then Return "unknown"
        For Each k As String In {"Username", "username", "user_id"}
            If sess(k) IsNot Nothing Then Return sess(k).ToString()
        Next
        Return "unknown"
    End Function

    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load
        If Session("Username") Is Nothing AndAlso Session("user_id") Is Nothing Then
            Response.Redirect("~/Pages/Auth/login.aspx") : Return
        End If
        LoadAndRender()
    End Sub

    Private Sub LoadAndRender()
        Try
            Dim all = _LoadData(CS)
            Dim layout = _LoadLayout(CS)
            litTotal.Text = all.Count.ToString()
            litGood.Text = all.Where(Function(r) _St(r) = "good").Count().ToString()
            litWarning.Text = all.Where(Function(r) _St(r) = "warning").Count().ToString()
            litCritical.Text = (all.Where(Function(r) _St(r) = "critical").Count().ToString() + all.Where(Function(r) _St(r) = "overdue").Count().ToString())
            litLines.Text = all.Select(Function(r) r.Line).Distinct().Count().ToString()
            hfData.Value = _BuildJson(all, layout)
            pnlError.Visible = False
        Catch ex As SqlException : ShowError("DB error " & ex.Number & ": " & ex.Message)
        Catch ex As Exception : ShowError("Error: " & ex.ToString())
        End Try
    End Sub

    Private Sub ShowError(msg As String)
        pnlError.Visible = True
        litErrMsg.Text = HttpUtility.HtmlEncode(msg)
        hfData.Value = "{""error"":true}"
    End Sub


    <System.Web.Services.WebMethod(EnableSession:=True)>
    Public Shared Function GetData() As String
        Dim sess = HttpContext.Current.Session
        If sess("Username") Is Nothing AndAlso sess("user_id") Is Nothing Then Return "{""error"":""auth""}"
        Dim cs = "Server=10.155.128.50;Database=DB_IIOT;User=automation;Password=Pass1234;TrustServerCertificate=True;"
        Try
            Return _BuildJson(_LoadData(cs), _LoadLayout(cs))
        Catch ex As Exception : Return "{""error"":1}" : End Try
    End Function

    <System.Web.Services.WebMethod(EnableSession:=True)>
    Public Shared Function GetPMHistory(locationId As String, psn As String) As String
        Dim sess = HttpContext.Current.Session
        If sess("Username") Is Nothing AndAlso sess("user_id") Is Nothing Then Return "[]"
        Dim cs = "Server=10.155.128.50;Database=DB_IIOT;User=automation;Password=Pass1234;TrustServerCertificate=True;"
        Try
            Dim sb As New StringBuilder("[")
            Using cn As New SqlConnection(cs) : cn.Open()
                Dim sql2 = "SELECT TOP 10 ContactorID,ContactorName,ContactorRef,ContactorPSN," &
                    "ISNULL(Counted,0) AS Counted," &
                    "ISNULL(PMDate,'') AS PMDate," &
                    "ISNULL(PMBy,'') AS PMBy,ISNULL(LocationID,'') AS LocationID " &
                    "FROM [dbo].[tbl_ContactorHistory] " &
                    "WHERE LocationID=@lid AND ContactorPSN=@psn ORDER BY HistID DESC"
                Using cmd As New SqlCommand(sql2, cn)
                    cmd.Parameters.AddWithValue("@lid", If(locationId, ""))
                    cmd.Parameters.AddWithValue("@psn", If(psn, ""))
                    cmd.CommandTimeout = 20
                    Using dr = cmd.ExecuteReader()
                        Dim first = True
                        While dr.Read()
                            If Not first Then sb.Append(",")
                            If first Then first = False
                            Dim cntVal As Integer = 0
                            Try : cntVal = CInt(dr("Counted").ToString()) : Catch : End Try
                            sb.AppendFormat("{" & Chr(34) & "id" & Chr(34) & ":{0}," & Chr(34) & "name" & Chr(34) & ":{1}," & Chr(34) & "ref" & Chr(34) & ":{2}," & Chr(34) & "psn" & Chr(34) & ":{3}," & Chr(34) & "counted" & Chr(34) & ":{4}," & Chr(34) & "pmDate" & Chr(34) & ":{5}," & Chr(34) & "pmBy" & Chr(34) & ":{6}}",
                                EJQ(SS(dr, "ContactorID")), EJQ(SS(dr, "ContactorName")),
                                EJQ(SS(dr, "ContactorRef")), EJQ(SS(dr, "ContactorPSN")),
                                cntVal, EJQ(SS(dr, "PMDate")), EJQ(SS(dr, "PMBy")))
                        End While
                    End Using
                End Using
            End Using
            sb.Append("]") : Return sb.ToString()
        Catch : Return "[]" : End Try
    End Function

    <System.Web.Services.WebMethod(EnableSession:=True)>
    Public Shared Function SaveLayoutPositions(layoutJson As String) As String
        Dim sess = HttpContext.Current.Session
        If sess("Username") Is Nothing AndAlso sess("user_id") Is Nothing Then Return "{""error"":""auth""}"
        If Not _CanEdit() Then Return "{""error"":""permission""}"
        Dim cs = "Server=10.155.128.50;Database=DB_IIOT;User=automation;Password=Pass1234;TrustServerCertificate=True;"
        Dim who = _Who()
        Try
            Dim items = _ParseLayout(layoutJson)
            If items.Count = 0 Then Return "{""ok"":true,""count"":0}"
            Using cn As New SqlConnection(cs) : cn.Open()
                For Each item In items
                    Using cmd As New SqlCommand("EXEC [dbo].[usp_UpsertLayout] @Type,@Key,@Parent,@X,@Y,@Sort,@By", cn)
                        cmd.Parameters.AddWithValue("@Type", If(item.LType, "").Substring(0, Math.Min(If(item.LType, "").Length, 20)))
                        cmd.Parameters.AddWithValue("@Key", If(item.LKey, "").Substring(0, Math.Min(If(item.LKey, "").Length, 200)))
                        cmd.Parameters.AddWithValue("@Parent", If(item.Parent, "").Substring(0, Math.Min(If(item.Parent, "").Length, 200)))
                        cmd.Parameters.AddWithValue("@X", item.PX)
                        cmd.Parameters.AddWithValue("@Y", item.PY)
                        cmd.Parameters.AddWithValue("@Sort", item.Sort)
                        cmd.Parameters.AddWithValue("@By", If(who, "").Substring(0, Math.Min(If(who, "").Length, 100)))
                        cmd.CommandTimeout = 15 : cmd.ExecuteNonQuery()
                    End Using
                Next
            End Using
            Return "{""ok"":true,""count"":" & items.Count & "}"
        Catch ex As Exception : Return "{""error"":1}" : End Try
    End Function

    Private Shared Function _ParseLayout(json As String) As List(Of LayoutPos)
        Dim result As New List(Of LayoutPos)()
        Try
            Dim jss = New JavaScriptSerializer()
            Dim arr = jss.Deserialize(Of List(Of Dictionary(Of String, Object)))(json)
            For Each obj In arr
                Dim li As New LayoutPos()
                If obj.ContainsKey("type") AndAlso obj("type") IsNot Nothing Then li.LType = obj("type").ToString()
                If obj.ContainsKey("key") AndAlso obj("key") IsNot Nothing Then li.LKey = obj("key").ToString()
                If obj.ContainsKey("parent") AndAlso obj("parent") IsNot Nothing Then li.Parent = obj("parent").ToString()
                If obj.ContainsKey("x") AndAlso obj("x") IsNot Nothing Then Integer.TryParse(obj("x").ToString(), li.PX)
                If obj.ContainsKey("y") AndAlso obj("y") IsNot Nothing Then Integer.TryParse(obj("y").ToString(), li.PY)
                If obj.ContainsKey("sort") AndAlso obj("sort") IsNot Nothing Then Integer.TryParse(obj("sort").ToString(), li.Sort)
                If li.LType <> "" AndAlso li.LKey <> "" Then result.Add(li)
            Next
        Catch : End Try
        Return result
    End Function

    Private Shared Function _LoadData(cs As String) As List(Of CRow)
        Dim result As New List(Of CRow)
        Using cn As New SqlConnection(cs) : cn.Open()
            Dim sqlStr = "SELECT cc.LocationID,cc.ContactorPSN,cc.ContactorType,cc.ContactorName," &
                "ISNULL(cc.Counter,0) AS Counter,ISNULL(cc.AddressPLC,'') AS AddressPLC," &
                "CONVERT(varchar(20),cc.InstallDate,120) AS InstallDate," &
                "CONVERT(varchar(20),cc.LastPMDate,120) AS LastPMDate," &
                "ISNULL(cc.LastPMBy,'') AS LastPMBy,ISNULL(cc.PLCWriteValue,'') AS PLCWriteValue," &
                "ISNULL(cc.PLCWriteStatus,'') AS PLCWriteStatus," &
                "ISNULL(cc.PLCWriteBy,'') AS PLCWriteBy," &
                "ISNULL(cc.PLCWriteAt,'') AS PLCWriteAt," &
                "ISNULL(cl.Plant,'') AS Plant,ISNULL(cl.Floor,'') AS Floor," &
                "ISNULL(cl.LineName,'') AS LineName,ISNULL(cl.StationName,'') AS StationName," &
                "ISNULL(ct.ContactorRef,'') AS ContactorRef," &
                "ISNULL(ct.ContactorSpec,'') AS ContactorSpec," &
                "ISNULL(cc.ContactorGroup,'') AS ContactorGroup," &
                "ISNULL(ct.MaxCount,100000) AS MaxCount " &
                "FROM [dbo].[tbl_ContactorCounter] cc " &
                "LEFT JOIN [dbo].[tbl_ContactorLocation] cl ON cc.LocationID=cl.LocationID " &
                "LEFT JOIN [dbo].[tbl_ContactorType]  ct ON cc.ContactorType=ct.ContactorID " &
                "ORDER BY cl.LineName,cl.StationName,cc.ContactorName"
            Using cmd As New SqlCommand(sqlStr, cn) : cmd.CommandTimeout = 30
                Using dr = cmd.ExecuteReader()
                    While dr.Read()
                        result.Add(New CRow With {
                            .LocationID = SS(dr, "LocationID"), .PSN = SS(dr, "ContactorPSN"),
                            .TypeID = SS(dr, "ContactorType"), .Name = SS(dr, "ContactorName", "Unknown"),
                            .Counter = SI(dr, "Counter"), .AddressPLC = SS(dr, "AddressPLC"),
                            .InstallDate = SS(dr, "InstallDate", "-"), .LastPMDate = SS(dr, "LastPMDate", "-"),
                            .LastPMBy = SS(dr, "LastPMBy"), .PLCWriteValue = SS(dr, "PLCWriteValue"),
                            .PLCWriteStatus = SS(dr, "PLCWriteStatus"), .PLCWriteBy = SS(dr, "PLCWriteBy"),
                            .PLCWriteAt = SS(dr, "PLCWriteAt", "-"), .Plant = SS(dr, "Plant"),
                            .Floor = SS(dr, "Floor"), .Line = SS(dr, "LineName", "Unknown"),
                            .Station = SS(dr, "StationName", "Unknown"),
                            .CRef = SS(dr, "ContactorRef"), .CSpec = SS(dr, "ContactorSpec"),
                            .CGroup = SS(dr, "ContactorGroup"),
                            .MaxCount = Math.Max(1, SI(dr, "MaxCount", 100000))
                        })
                    End While
                End Using
            End Using
            Dim pMap As New Dictionary(Of String, String)(StringComparer.OrdinalIgnoreCase)
            Dim dupSet As New HashSet(Of String)(StringComparer.OrdinalIgnoreCase)
            For Each r In result
                If String.IsNullOrEmpty(r.PSN) Then Continue For

                If pMap.ContainsKey(r.PSN) Then
                    If pMap(r.PSN) <> r.LocationID Then
                        dupSet.Add(r.PSN)
                    End If
                Else
                    pMap(r.PSN) = r.LocationID
                End If
            Next
            Dim histSet As New HashSet(Of String)(StringComparer.OrdinalIgnoreCase)
            Try
                Using cmd2 As New SqlCommand("SELECT DISTINCT ISNULL(ContactorPSN,'') FROM [dbo].[tbl_ContactorHistory] WHERE LEN(ISNULL(ContactorPSN,''))>0", cn)
                    cmd2.CommandTimeout = 15
                    Using dr2 = cmd2.ExecuteReader()
                        While dr2.Read() : histSet.Add(dr2(0).ToString()) : End While
                    End Using
                End Using
            Catch : End Try
            For Each r In result
                r.IsDuplicate = dupSet.Contains(r.PSN)
                r.InHistory = histSet.Contains(r.PSN)
            Next
        End Using
        Return result
    End Function

    Private Shared Function _LoadLayout(cs As String) As Dictionary(Of String, List(Of LayoutPos))
        Dim d As New Dictionary(Of String, List(Of LayoutPos))
        d("line") = New List(Of LayoutPos)() : d("station") = New List(Of LayoutPos)() : d("panel") = New List(Of LayoutPos)()
        Try
            Using cn As New SqlConnection(cs) : cn.Open()
                Using cmd As New SqlCommand("SELECT LayoutType,LayoutKey,ParentKey,PosX,PosY,SortOrder FROM [dbo].[tbl_ContactorLayout] ORDER BY SortOrder,ID", cn)
                    cmd.CommandTimeout = 15
                    Using dr = cmd.ExecuteReader()
                        While dr.Read()
                            Dim tp = SS(dr, "LayoutType")
                            If Not d.ContainsKey(tp) Then d(tp) = New List(Of LayoutPos)()
                            d(tp).Add(New LayoutPos With {
                                .LType = tp, .LKey = SS(dr, "LayoutKey"), .Parent = SS(dr, "ParentKey"),
                                .PX = SI(dr, "PosX", 50), .PY = SI(dr, "PosY", 50), .Sort = SI(dr, "SortOrder")})
                        End While
                    End Using
                End Using
            End Using
        Catch : End Try
        Return d
    End Function

    Private Shared Function _BuildJson(all As List(Of CRow), layout As Dictionary(Of String, List(Of LayoutPos))) As String
        Dim sb As New StringBuilder("{")
        sb.AppendFormat("""_t"":""{0}"",", DateTime.Now.ToString("HH:mm:ss"))
        sb.AppendFormat("""_s"":{{""total"":{0},""good"":{1},""warning"":{2},""critical"":{3},""overdue"":{4},""lines"":{5}}},",
            all.Count, all.Where(Function(r) _St(r) = "good").Count(), all.Where(Function(r) _St(r) = "warning").Count(),
            all.Where(Function(r) _St(r) = "critical").Count(), all.Where(Function(r) _St(r) = "overdue").Count(),
            all.Select(Function(r) r.Line).Distinct().Count())
        sb.AppendFormat("""canEdit"":{0},", If(_CanEdit(), "true", "false"))
        sb.Append("""layout"":{")
        Dim ft = True
        For Each kv In layout
            If Not ft Then sb.Append(",")
            If ft Then ft = False
            sb.Append("""" & kv.Key & """:[")
            Dim fi = True
            For Each li In kv.Value
                If Not fi Then sb.Append(",")
                If fi Then fi = False
                sb.AppendFormat("{{""k"":{0},""p"":{1},""x"":{2},""y"":{3},""s"":{4}}}",
                    EJQ(li.LKey), EJQ(li.Parent), li.PX, li.PY, li.Sort)
            Next
            sb.Append("]")
        Next
        sb.Append("},""items"":[")
        Dim first2 = True
        For Each r In all
            If Not first2 Then sb.Append(",")
            If first2 Then first2 = False
            Dim fmt = "{" & Chr(34) & "lid" & Chr(34) & ":{0}," & Chr(34) & "psn" & Chr(34) & ":{1}," &
                      Chr(34) & "tid" & Chr(34) & ":{2}," & Chr(34) & "name" & Chr(34) & ":{3}," &
                      Chr(34) & "cnt" & Chr(34) & ":{4}," & Chr(34) & "max" & Chr(34) & ":{5}," &
                      Chr(34) & "addr" & Chr(34) & ":{6}," & Chr(34) & "inst" & Chr(34) & ":{7}," &
                      Chr(34) & "lpm" & Chr(34) & ":{8}," & Chr(34) & "lpmBy" & Chr(34) & ":{9}," &
                      Chr(34) & "plcV" & Chr(34) & ":{10}," & Chr(34) & "plcS" & Chr(34) & ":{11}," &
                      Chr(34) & "plcBy" & Chr(34) & ":{12}," & Chr(34) & "plcAt" & Chr(34) & ":{13}," &
                      Chr(34) & "plant" & Chr(34) & ":{14}," & Chr(34) & "floor" & Chr(34) & ":{15}," &
                      Chr(34) & "line" & Chr(34) & ":{16}," & Chr(34) & "station" & Chr(34) & ":{17}," &
                      Chr(34) & "ref" & Chr(34) & ":{18}," & Chr(34) & "spec" & Chr(34) & ":{19}," &
                      Chr(34) & "grp" & Chr(34) & ":{20}," & Chr(34) & "status" & Chr(34) & ":" & Chr(34) & "{21}" & Chr(34) & "," &
                      Chr(34) & "dup" & Chr(34) & ":{22}," & Chr(34) & "hist" & Chr(34) & ":{23}}"
            sb.Append("{")
            sb.Append("""lid"":" & EJQ(r.LocationID) & ",")
            sb.Append("""psn"":" & EJQ(r.PSN) & ",")
            sb.Append("""tid"":" & EJQ(r.TypeID) & ",")
            sb.Append("""name"":" & EJQ(r.Name) & ",")
            sb.Append("""cnt"":" & r.Counter & ",")
            sb.Append("""max"":" & r.MaxCount & ",")
            sb.Append("""addr"":" & EJQ(r.AddressPLC) & ",")
            sb.Append("""inst"":" & EJQ(r.InstallDate) & ",")
            sb.Append("""lpm"":" & EJQ(r.LastPMDate) & ",")
            sb.Append("""lpmBy"":" & EJQ(r.LastPMBy) & ",")
            sb.Append("""plcV"":" & EJQ(r.PLCWriteValue) & ",")
            sb.Append("""plcS"":" & EJQ(r.PLCWriteStatus) & ",")
            sb.Append("""plcBy"":" & EJQ(r.PLCWriteBy) & ",")
            sb.Append("""plcAt"":" & EJQ(r.PLCWriteAt) & ",")
            sb.Append("""plant"":" & EJQ(r.Plant) & ",")
            sb.Append("""floor"":" & EJQ(r.Floor) & ",")
            sb.Append("""line"":" & EJQ(r.Line) & ",")
            sb.Append("""station"":" & EJQ(r.Station) & ",")
            sb.Append("""ref"":" & EJQ(r.CRef) & ",")
            sb.Append("""spec"":" & EJQ(r.CSpec) & ",")
            sb.Append("""grp"":" & EJQ(r.CGroup) & ",")
            sb.Append("""status"":""" & _St(r) & """,")
            sb.Append("""dup"":" & If(r.IsDuplicate, "true", "false") & ",")
            sb.Append("""hist"":" & If(r.InHistory, "true", "false"))
            sb.Append("}")
        Next
        sb.Append("]}") : Return sb.ToString()
    End Function

    Private Shared Function _St(r As CRow) As String
        If r.MaxCount <= 0 Then Return "good"
        Dim p = (CDbl(r.Counter) / r.MaxCount) * 100
        If p >= 100 Then Return "overdue"
        If p >= 90 Then Return "critical"
        If p >= 75 Then Return "warning"
        Return "good"
    End Function

    Private Shared Function SS(dr As SqlDataReader, col As String, Optional def As String = "") As String
        Try : If IsDBNull(dr(col)) Then Return def
            Dim s = dr(col).ToString().Trim() : Return If(String.IsNullOrEmpty(s), def, s)
        Catch : Return def : End Try
    End Function

    Private Shared Function SI(dr As SqlDataReader, col As String, Optional def As Integer = 0) As Integer
        Try
            If IsDBNull(dr(col)) Then Return def

            Dim s As String = dr(col).ToString().Trim()

            If String.IsNullOrWhiteSpace(s) Then Return def

            Dim result As Integer
            If Integer.TryParse(s, result) Then
                Return result
            End If

            Return def

        Catch
            Return def
        End Try
    End Function

    Private Shared Function EJ(s As String) As String
        If s Is Nothing Then Return ""
        Return s.Replace("\", "\\").Replace(Chr(34), "\" + Chr(34)).Replace(Chr(13), "").Replace(Chr(10), " ")
    End Function
    Private Shared Function EJQ(s As String) As String
        Return Chr(34) & EJ(If(s Is Nothing, "", s)) & Chr(34)
    End Function
End Class