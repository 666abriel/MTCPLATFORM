Imports System.Data.SqlClient
Imports System.Text
Imports System.Web
Imports System.Convert
Imports System.Collections.Generic

Partial Public Class MapSetting
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load
        If Session("Username") Is Nothing AndAlso Session("user_id") Is Nothing Then
            Response.Redirect("~/Pages/Auth/login.aspx")
            Return
        End If

        If IsPostBack Then
            Dim ea As String = Request.Form("__EVENTTARGET")
            Select Case ea
                Case "btnLoadData" : DoLoad()
                Case "btnUploadServer" : DoUpload()
                Case "btnSaveAllServer" : DoSaveAll()
                Case "btnDeleteImageServer" : DoDeleteImage()
            End Select
        End If
    End Sub

    Private Sub DoLoad()
        Dim plant As String = hfPlant.Value.Trim()
        Dim floor As String = hfFloor.Value.Trim()
        If String.IsNullOrEmpty(plant) OrElse String.IsNullOrEmpty(floor) Then Return

        Dim data As MapData = MapHelper.GetMapData(plant, floor)
        Dim imgUrl As String = ""
        If data.HasImage Then
            imgUrl = ResolveUrl("~/Handlers/MapImage.ashx") &
                     "?plant=" & Uri.EscapeDataString(plant) &
                     "&floor=" & Uri.EscapeDataString(floor) &
                     "&t=" & DateTime.Now.Ticks.ToString()
        End If
        Dim linesJson As String = BuildLinesJson(data.Lines)

        litInitScript.Text =
            "<script>msInit(" &
            If(data.HasImage, "true", "false") & "," &
            "'" & HttpUtility.JavaScriptStringEncode(imgUrl) & "'," &
            "'" & HttpUtility.JavaScriptStringEncode(linesJson) & "'," &
            "'" & HttpUtility.JavaScriptStringEncode(plant) & "'," &
            "'" & HttpUtility.JavaScriptStringEncode(floor) & "');</script>"
    End Sub

    Private Sub DoUpload()
        Dim plant As String = hfPlant.Value.Trim()
        Dim floor As String = hfFloor.Value.Trim()
        Dim b64 As String = hfUploadData.Value.Trim()
        Dim mime As String = hfUploadMime.Value.Trim()
        Dim name As String = hfUploadName.Value.Trim()

        If String.IsNullOrEmpty(plant) OrElse String.IsNullOrEmpty(floor) OrElse
           String.IsNullOrEmpty(b64) Then
            InjectJs("showUploadStatus('Missing data.','err');")
            Return
        End If

        Try
            Dim bytes As Byte() = FromBase64String(b64)
            MapHelper.SaveFloorImage(plant, floor, bytes,
                If(String.IsNullOrEmpty(mime), "image/png", mime),
                If(String.IsNullOrEmpty(name), "map.png", name),
                GetUser())

            Dim imgUrl As String = ResolveUrl("~/Handlers/MapImage.ashx") &
                "?plant=" & Uri.EscapeDataString(plant) &
                "&floor=" & Uri.EscapeDataString(floor) &
                "&t=" & DateTime.Now.Ticks.ToString()

            InjectJs("showUploadStatus('Image saved.','ok');" &
                     "loadImageUrl('" & HttpUtility.JavaScriptStringEncode(imgUrl) & "');")
            DoLoad()
        Catch ex As Exception
            InjectJs("showUploadStatus('Upload failed: " &
                HttpUtility.JavaScriptStringEncode(ex.Message) & "','err');")
        End Try
    End Sub

    Private Sub DoSaveAll()
        Dim plant As String = hfPlant.Value.Trim()
        Dim floor As String = hfFloor.Value.Trim()
        Dim posJson As String = hfPositions.Value.Trim()
        If String.IsNullOrEmpty(plant) OrElse String.IsNullOrEmpty(floor) Then Return

        Try
            Dim lines As List(Of MapLine) = ParseLinesJson(posJson)
            MapHelper.SaveLinePositions(plant, floor, lines, GetUser())
            InjectJs("showGlobal('Saved — " & lines.Count & " line(s) updated.','ok');")
            DoLoad()
        Catch ex As Exception
            InjectJs("showGlobal('Save failed: " &
                HttpUtility.JavaScriptStringEncode(ex.Message) & "','err');")
        End Try
    End Sub

    Private Sub DoDeleteImage()
        Dim plant As String = hfPlant.Value.Trim()
        Dim floor As String = hfFloor.Value.Trim()
        Try
            MapHelper.DeleteFloorImage(plant, floor)
            InjectJs("document.getElementById('mapImg').src='';" &
                     "document.getElementById('mapImg').style.display='none';" &
                     "document.getElementById('emptyImgMsg').style.display='flex';" &
                     "document.getElementById('imgChip').className='ms-img-chip none';" &
                     "document.getElementById('imgChip').innerHTML='<i class=""bi bi-image""></i> No image';" &
                     "document.getElementById('btnDelImg').style.display='none';" &
                     "showGlobal('Image deleted.','ok');")
        Catch ex As Exception
            InjectJs("showGlobal('Delete failed: " &
                HttpUtility.JavaScriptStringEncode(ex.Message) & "','err');")
        End Try
    End Sub

    Private Function GetUser() As String
        Dim u As Object = Session("Username")
        Return If(u IsNot Nothing, u.ToString(), "admin")
    End Function

    Private Sub InjectJs(script As String)
        ScriptManager.RegisterStartupScript(Me, Me.GetType(),
            "ms_" & DateTime.Now.Ticks.ToString(), script, True)
    End Sub

    Private Function BuildLinesJson(lines As List(Of MapLine)) As String
        Dim sb As New StringBuilder("[")
        Dim first As Boolean = True
        For Each L As MapLine In lines
            If Not first Then sb.Append(",")
            first = False
            sb.AppendFormat("{{""id"":{0},""name"":""{1}"",""x"":{2},""y"":{3},""color"":""{4}""}}",
                L.ID,
                HttpUtility.JavaScriptStringEncode(L.LineName),
                L.PosX.ToString("F4", System.Globalization.CultureInfo.InvariantCulture),
                L.PosY.ToString("F4", System.Globalization.CultureInfo.InvariantCulture),
                HttpUtility.JavaScriptStringEncode(
                    If(String.IsNullOrEmpty(L.LabelColor), "default", L.LabelColor)))
        Next
        sb.Append("]")
        Return sb.ToString()
    End Function

    Private Function ParseLinesJson(json As String) As List(Of MapLine)
        Dim result As New List(Of MapLine)()
        If String.IsNullOrWhiteSpace(json) OrElse json = "[]" Then Return result
        Try
            Dim ser As New System.Web.Script.Serialization.JavaScriptSerializer()
            Dim arr As List(Of Dictionary(Of String, Object)) =
                ser.Deserialize(Of List(Of Dictionary(Of String, Object)))(json)
            If arr Is Nothing Then Return result
            For Each item As Dictionary(Of String, Object) In arr
                Dim L As New MapLine()
                L.ID = If(item.ContainsKey("id"), CInt(item("id")), 0)
                L.LineName = If(item.ContainsKey("name") AndAlso item("name") IsNot Nothing,
                    item("name").ToString().Trim(), "")
                L.PosX = If(item.ContainsKey("x"), CDbl(item("x")), 0.0)
                L.PosY = If(item.ContainsKey("y"), CDbl(item("y")), 0.0)
                L.LabelColor = If(item.ContainsKey("color") AndAlso item("color") IsNot Nothing,
                    item("color").ToString(), "default")
                If Not String.IsNullOrEmpty(L.LineName) Then result.Add(L)
            Next
        Catch ex As Exception
            Throw New Exception("Failed to parse positions: " & ex.Message)
        End Try
        Return result
    End Function

End Class