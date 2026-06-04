Imports System
Imports System.Web
Imports System.IO
Imports System.Web.Script.Serialization


Public Class UploadHandler
    Implements IHttpHandler

    Public ReadOnly Property IsReusable() As Boolean Implements IHttpHandler.IsReusable
        Get
            Return False
        End Get
    End Property

    Public Sub ProcessRequest(ByVal context As HttpContext) Implements IHttpHandler.ProcessRequest
        context.Response.ContentType = "application/json"
        Dim serializer As New JavaScriptSerializer()

        Try
            Dim postedFile As HttpPostedFile = context.Request.Files("file")
            ' VB.NET null-coalesce
            Dim folderParam As String = If(context.Request("folder"), "").Trim()

            If postedFile Is Nothing OrElse postedFile.ContentLength = 0 Then
                context.Response.Write(serializer.Serialize(New With {.success = False, .error = "No file in request"}))
                Return
            End If

            ' Tentukan subfolder dari parameter
            Dim subFolder As String = If(folderParam.Equals("Pictures", StringComparison.OrdinalIgnoreCase), "Pictures", "Drawings")

            ' Pastikan path sesuai struktur kamu:
            ' ~/Uploads/JigMaterial/Pictures/  atau  ~/Uploads/JigMaterial/Drawings/
            Dim baseRel As String = "~/Uploads/JigMaterial/" & subFolder & "/"
            'Dim baseRel As String = "Y:/MTC/JigMaterial/" & subFolder & "/"
            Dim baseAbs As String = context.Server.MapPath(baseRel)

            ' Buat folder jika belum ada
            If Not Directory.Exists(baseAbs) Then
                Directory.CreateDirectory(baseAbs)
            End If

            ' Sanitasi nama file + buat nama unik
            Dim origName As String = Path.GetFileName(postedFile.FileName)
            Dim nameOnly As String = Path.GetFileNameWithoutExtension(origName)
            Dim ext As String = Path.GetExtension(origName)
            Dim safeNameOnly As String = New String(nameOnly.Select(Function(c) If(Char.IsLetterOrDigit(c) Or c = "_"c Or c = "-"c, c, "_"c)).ToArray())
            Dim uniqueName As String = $"{safeNameOnly}_{DateTime.UtcNow:yyyyMMddHHmmssfff}{ext}"

            Dim savePath As String = Path.Combine(baseAbs, uniqueName)
            postedFile.SaveAs(savePath)

            Dim relPath As String = VirtualPathUtility.ToAbsolute(baseRel & uniqueName)
            Dim isImage As Boolean = False
            Select Case ext.ToLowerInvariant()
                Case ".jpg", ".jpeg", ".png", ".gif", ".webp", ".bmp"
                    isImage = True
            End Select

            context.Response.Write(serializer.Serialize(New With {
                .success = True,
                .name = uniqueName,
                .path = relPath,   ' path disimpan ke DB
                .url = relPath,    ' url untuk preview di client
                .isImage = isImage
            }))
        Catch ex As Exception
            context.Response.Write(serializer.Serialize(New With {.success = False, .error = ex.Message}))
        End Try
    End Sub
End Class
