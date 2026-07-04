Imports System.Data.SqlClient
Imports System.Web
Imports OfficeOpenXml.FormulaParsing.Excel.Functions.Math

Public Class MapImage
    Implements IHttpHandler

    Public Sub ProcessRequest(context As HttpContext) Implements IHttpHandler.ProcessRequest
        Dim plant As String = If(context.Request.QueryString("plant"), "").Trim()
        Dim floor As String = If(context.Request.QueryString("floor"), "").Trim()

        If String.IsNullOrEmpty(plant) OrElse String.IsNullOrEmpty(floor) Then
            context.Response.StatusCode = 400
            Return
        End If

        Try
            Using cn As New SqlConnection(MapHelper.CS)
                cn.Open()
                Using cmd As New SqlCommand(
                    "SELECT ImageData, ImageMime FROM Map_FloorImage " &
                    "WHERE Plant=@p AND Floor=@f", cn)
                    cmd.Parameters.AddWithValue("@p", plant)
                    cmd.Parameters.AddWithValue("@f", floor)
                    Using dr As SqlDataReader = cmd.ExecuteReader()
                        If dr.Read() AndAlso Not IsDBNull(dr("ImageData")) Then
                            Dim mime As String = dr("ImageMime").ToString()
                            Dim data As Byte() = CType(dr("ImageData"), Byte())
                            context.Response.ContentType = If(String.IsNullOrEmpty(mime), "image/png", mime)
                            context.Response.Cache.SetCacheability(HttpCacheability.Public)
                            context.Response.Cache.SetMaxAge(TimeSpan.FromMinutes(10))
                            context.Response.BinaryWrite(data)
                        Else
                            context.Response.StatusCode = 404
                        End If
                    End Using
                End Using
            End Using
        Catch ex As Exception
            context.Response.StatusCode = 500
        End Try
    End Sub

    Public ReadOnly Property IsReusable As Boolean Implements IHttpHandler.IsReusable
        Get
            Return True
        End Get
    End Property

End Class