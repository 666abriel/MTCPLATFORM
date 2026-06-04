Imports System.Data.SqlClient

Public Class sidebar1
    Inherits System.Web.UI.Page

    ' Connection string – ambil dari web.config di production agar password tidak ter-hardcode
    Private ReadOnly connStr As String = "Server=10.155.128.50; Database=DB_Drive1; User=automation; Password=Pass1234; TrustServerCertificate=True"

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        ' Cek session – redirect ke login jika belum login
        If Session("Username") Is Nothing Then
            pnlSidebar.Visible = False
            Response.Redirect("~/Pages/Auth/login.aspx", False)
            Context.ApplicationInstance.CompleteRequest()
            Return
        End If

        pnlSidebar.Visible = True

        ' Ambil Level_ID dari session
        Dim levelId As Integer = 0
        If Session("Level_ID") IsNot Nothing Then
            Integer.TryParse(Session("Level_ID").ToString(), levelId)
        End If

        ' Terapkan visibilitas menu berdasarkan hak akses
        liHome.Visible = CanAccess("home", levelId)
        liOEE.Visible = CanAccess("oee", levelId)
        liProductLine.Visible = CanAccess("productline", levelId)
        liE2ESetting.Visible = CanAccess("e2esetting", levelId)
        liDebugTraceability.Visible = CanAccess("debugtraceability", levelId)
        liLabelSetting.Visible = CanAccess("labelsetting", levelId)
        liISDList.Visible = CanAccess("isdlist", levelId)
        liEquipment.Visible = CanAccess("equipment", levelId)
        liDoorLock.Visible = CanAccess("doorlock", levelId)
        liContactorCounter.Visible = CanAccess("contactorcounter", levelId)
        liJigListddl.Visible = CanAccess("jiglistddl", levelId)
        liJigListMTCddl.Visible = CanAccess("jiglistmtcddl", levelId)
        liJigListOPddl.Visible = CanAccess("jiglistopddl", levelId)
        liPreventiveMaintenance.Visible = CanAccess("preventivemaintenance", levelId)
        liDBEditor.Visible = CanAccess("dbeditor", levelId)
        liPCPerformance.Visible = CanAccess("pcperformance", levelId)
        liChangePassword.Visible = CanAccess("changepassword", levelId)
        liUsers.Visible = CanAccess("users", levelId)
        liTabSetting.Visible = CanAccess("tab", levelId) ' Admin only

    End Sub

    ' ── Helpers ──────────────────────────────────────────────────────────────

    Private Function CanAccess(pageKey As String, levelId As Integer) As Boolean
        ' Tab Settings hanya untuk Administrator (Level_ID = 1)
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
            ' Gagal ambil dari DB → deny access sebagai fallback aman
            Return False
        End Try
    End Function

End Class