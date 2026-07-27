Imports System.Data.SqlClient

Public Class sidebar1
    Inherits System.Web.UI.Page

    Private ReadOnly connStr As String = "Server=10.155.128.50; Database=DB_Drive1; User=automation; Password=Pass1234; TrustServerCertificate=True"

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        ' Cek session — jika tidak login, redirect FULL WINDOW ke login
        ' Tidak boleh pakai Response.Redirect biasa karena sidebar jalan di dalam <iframe>
        ' sehingga redirect hanya terjadi di dalam iframe, bukan seluruh window
        If Session("Username") Is Nothing Then
            pnlSidebar.Visible = False

            ' Redirect entire top-level window to login (sidebar runs inside iframe)
            ' Use ResolveUrl to get the correct path regardless of IIS virtual directory
            Dim loginUrl As String = ResolveUrl("~/Pages/Auth/login.aspx")
            Dim script As String = String.Format(
                "try {{ window.top.location.href = '{0}'; }} " &
                "catch(e) {{ window.location.href = '{0}'; }}", loginUrl)
            ClientScript.RegisterStartupScript(Me.GetType(), "redirectToLogin", script, True)
            Return
        End If

        pnlSidebar.Visible = True

        Dim levelId As Integer = 0
        If Session("Level_ID") IsNot Nothing Then
            Integer.TryParse(Session("Level_ID").ToString(), levelId)
        End If

        liHome.Visible = CanAccess("home", levelId)
        liOEE.Visible = CanAccess("oee", levelId)

        liiTACList.Visible = CanAccess("itaclist", levelId)
        liProductionProgress.Visible = CanAccess("productionprogress", levelId)
        liProductionDashboard.Visible = liiTACList.Visible OrElse
                                        liProductionProgress.Visible

        liProductLine.Visible = CanAccess("productline", levelId)
        liLabelSetting.Visible = CanAccess("labelsetting", levelId)
        liBurnInControl.Visible = CanAccess("burnincontrol", levelId)
        liProductSetting.Visible = liProductLine.Visible OrElse
                                    liLabelSetting.Visible OrElse
                                    liBurnInControl.Visible

        liE2ESetting.Visible = CanAccess("e2esetting", levelId)
        liDebugTraceability.Visible = CanAccess("debugtraceability", levelId)

        liISDList.Visible = CanAccess("isdlist", levelId)
        ' ── Equipment children ─────────────────────────────────────────
        liEquipment.Visible = CanAccess("equipment", levelId)
        liDoorLock.Visible = CanAccess("doorlock", levelId)
        liContactorCounter.Visible = CanAccess("contactorcounter", levelId)
        liPCPerformance.Visible = CanAccess("pcperformance", levelId)

        ' Hide Equipment dropdown parent if none of its children are allowed
        liEquipmentStatus.Visible = liEquipment.Visible OrElse
                                    liDoorLock.Visible OrElse
                                    liContactorCounter.Visible OrElse
                                    liPCPerformance.Visible

        ' ── Jig children ────────────────────────────────────────────────────
        liJigListddl.Visible = CanAccess("jiglistddl", levelId)
        liJigListMTCddl.Visible = CanAccess("jiglistmtcddl", levelId)
        liJigListOPddl.Visible = CanAccess("jiglistopddl", levelId)

        ' Hide Jig dropdown parent if none of its children are allowed
        liJigDropdown.Visible = liJigListddl.Visible OrElse
                                liJigListMTCddl.Visible OrElse
                                liJigListOPddl.Visible

        liPreventiveMaintenance.Visible = CanAccess("preventivemaintenance", levelId)
        liDBEditor.Visible = CanAccess("dbeditor", levelId)
        liChangePassword.Visible = CanAccess("changepassword", levelId)
        liUsers.Visible = CanAccess("users", levelId)
        liTabSetting.Visible = CanAccess("tab", levelId)
        liMapSetting.Visible = CanAccess("mapsetting", levelId)
    End Sub

    Private Function CanAccess(pageKey As String, levelId As Integer) As Boolean
        If pageKey.Equals("tab", StringComparison.OrdinalIgnoreCase) Then
            Return (levelId = 1)
        End If

        Try
            Using conn As New SqlConnection(connStr)
                Using cmd As New SqlCommand(
                    "SELECT CanAccess FROM dbo.tbl_TabAccess WHERE PageKey = @k AND Level_ID = @lvl;", conn)
                    cmd.Parameters.Add("@k", SqlDbType.VarChar, 50).Value = pageKey
                    cmd.Parameters.Add("@lvl", SqlDbType.Int).Value = levelId
                    conn.Open()
                    Dim obj As Object = cmd.ExecuteScalar()
                    If obj Is Nothing OrElse IsDBNull(obj) Then Return False
                    Return Convert.ToBoolean(obj)
                End Using
            End Using
        Catch ex As Exception
            Return False
        End Try
    End Function

    Protected Sub btnLogout_Click(sender As Object, e As EventArgs)
        Session.Clear()
        Session.Abandon()
        ' Redirect parent window (main.aspx / frameset) ke halaman login
        Dim script As String = "window.top.location.href = '/main.aspx';"
        ClientScript.RegisterStartupScript(Me.GetType(), "redirectToLogin", script, True)
    End Sub

End Class