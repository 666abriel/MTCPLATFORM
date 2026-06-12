Imports System.Data.SqlClient

Public Class main
    Inherits System.Web.UI.Page

    Private ReadOnly connStr As String = "Server=10.155.128.50; Database=DB_Drive1; User=automation; Password=Pass1234; TrustServerCertificate=True"

    ' PageKey ? relative URL mapping (same order as sidebar)
    Private Shared ReadOnly PageUrlMap As String(,) = {
        {"home", "Pages/Home/home.aspx"},
        {"oee", "Pages/OEE-/OEEDailyDash.aspx"},
        {"productline", "Pages/ProductLine/productline.aspx"},
        {"e2esetting", "Pages/E2ESetting/e2esetting.aspx"},
        {"debugtraceability", "Pages/DebugTraceability/debugtraceability.aspx"},
        {"labelsetting", "Pages/LabelSetting/labelsetting.aspx"},
        {"isdlist", "Pages/ISDList/isdlist.aspx"},
        {"equipment", "Pages/Equipment/equipment.aspx"},
        {"doorlock", "Pages/Equipment/DoorLockDashboard.aspx"},
        {"contactorcounter", "Pages/Equipment/contactorcounter.aspx"},
        {"jiglistddl", "Pages/Jig/jiglistddl.aspx"},
        {"jiglistmtcddl", "Pages/Jig/jiglistmtcddl.aspx"},
        {"jiglistopddl", "Pages/Jig/jiglistopddl.aspx"},
        {"preventivemaintenance", "Pages/PreventiveMaintenance/preventivemaintenance.aspx"},
        {"dbeditor", "Pages/DBEditor/dbeditor.aspx"},
        {"pcperformance", "Pages/PCPerformance/pcperformance.aspx"},
        {"changepassword", "Pages/User/changepassword.aspx"},
        {"users", "Pages/User/user.aspx"},
        {"tab", "Pages/Tab/tab.aspx"}
    }

    ' Backing field — populated in Page_Load, read by <%=InitialPage%> in ASPX
    Public InitialPage As String = "Pages/Home/home.aspx"

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        If Session("Username") Is Nothing Then
            Session.Clear()
            Session.Abandon()
            Response.Redirect("~/Pages/Auth/login.aspx")
            Return
        End If

        InitialPage = ResolveLandingPage()
    End Sub

    Private Function ResolveLandingPage() As String

        Dim levelId As Integer = 0
        If Session("Level_ID") IsNot Nothing Then
            Integer.TryParse(Session("Level_ID").ToString(), levelId)
        End If

        ' Admin (Level 1) always gets home
        If levelId = 1 Then Return "Pages/Home/home.aspx"

        ' Load access map from DB
        Dim accessMap As New Dictionary(Of String, Boolean)(StringComparer.OrdinalIgnoreCase)

        Try
            Using con As New SqlConnection(connStr)
                con.Open()
                Using cmd As New SqlCommand(
                    "SELECT PageKey, CanAccess FROM dbo.tbl_TabAccess WHERE Level_ID=@lvl;", con)
                    cmd.Parameters.Add("@lvl", SqlDbType.Int).Value = levelId
                    Using rdr = cmd.ExecuteReader()
                        While rdr.Read()
                            Dim key As String = rdr("PageKey").ToString()
                            Dim canA As Boolean = (Not IsDBNull(rdr("CanAccess"))) AndAlso
                                                   Convert.ToBoolean(rdr("CanAccess"))
                            If Not accessMap.ContainsKey(key) Then
                                accessMap.Add(key, canA)
                            End If
                        End While
                    End Using
                End Using
            End Using
        Catch
            ' DB error ? fall back to home to not block login
            Return "Pages/Home/home.aspx"
        End Try

        ' Return first allowed page in sidebar order
        Dim rows As Integer = PageUrlMap.GetLength(0)
        For i As Integer = 0 To rows - 1
            Dim pageKey As String = PageUrlMap(i, 0)
            Dim pageUrl As String = PageUrlMap(i, 1)
            Dim allowed As Boolean = False
            If accessMap.ContainsKey(pageKey) Then
                allowed = accessMap(pageKey)
            End If
            If allowed Then Return pageUrl
        Next

        ' No page allowed at all
        Return "Pages/Auth/noaccess.aspx"

    End Function

End Class