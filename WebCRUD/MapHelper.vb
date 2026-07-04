Imports System.Collections.Generic
Imports System.Data
Imports System.Data.SqlClient

' ════════════════════════════════════════════════════════
'  MapHelper.vb  — Place in App_Code/MapHelper.vb
'
'  IMPORTANT for Web Site projects:
'  - No Namespace declaration
'  - Public Class (not Module) with Shared methods
'  - MapLine / MapData as TOP-LEVEL Public Class (not nested)
' ════════════════════════════════════════════════════════

' ── Data models — TOP LEVEL, not nested ──────────────────
Public Class MapLine
    Public Property ID As Integer
    Public Property LineName As String
    Public Property PosX As Double
    Public Property PosY As Double
    Public Property LabelColor As String
End Class

Public Class MapData
    Public Property Plant As String
    Public Property Floor As String
    Public Property HasImage As Boolean
    Public Property ImageUrl As String
    Public Property Lines As List(Of MapLine) = New List(Of MapLine)()
End Class

' ── Helper — Public Class with Shared methods ─────────────
Public Class MapHelper

    ' Connection string — accessible from MapImage.ashx.vb and any page
    Public Shared ReadOnly CS As String =
        "Server=10.155.128.50;Database=DB_IIOT;User=automation;" &
        "Password=Pass1234;TrustServerCertificate=True;"

    ' Plant/Floor catalogue
    Public Shared Function GetPlants() As List(Of String)
        Return New List(Of String) From {"PEL", "PEM"}
    End Function

    Public Shared Function GetFloors(plant As String) As List(Of String)
        Select Case If(plant, "").ToUpper()
            Case "PEL" : Return New List(Of String) From {"Drive", "Auto"}
            Case "PEM" : Return New List(Of String) From {"F1", "F2", "F3"}
            Case Else : Return New List(Of String)()
        End Select
    End Function

    ' ── Get map data (image exists + line positions) ──────
    Public Shared Function GetMapData(plant As String, floor As String) As MapData
        Dim result As New MapData()
        result.Plant = plant
        result.Floor = floor
        result.HasImage = False
        result.ImageUrl = ""
        result.Lines = New List(Of MapLine)()

        If String.IsNullOrWhiteSpace(plant) OrElse String.IsNullOrWhiteSpace(floor) Then
            Return result
        End If

        Try
            Using cn As New SqlConnection(CS)
                cn.Open()

                ' Check image
                Using cmd As New SqlCommand(
                    "SELECT COUNT(1) FROM Map_FloorImage WHERE Plant=@p AND Floor=@f", cn)
                    cmd.Parameters.AddWithValue("@p", plant)
                    cmd.Parameters.AddWithValue("@f", floor)
                    result.HasImage = (CInt(cmd.ExecuteScalar()) > 0)
                End Using

                If result.HasImage Then
                    result.ImageUrl = "~/Handlers/MapImage.ashx" &
                        "?plant=" & Uri.EscapeDataString(plant) &
                        "&floor=" & Uri.EscapeDataString(floor)
                End If

                ' Load positions
                Using cmd As New SqlCommand(
                    "SELECT ID, LineName, PosX, PosY, LabelColor " &
                    "FROM Map_LinePosition " &
                    "WHERE Plant=@p AND Floor=@f " &
                    "ORDER BY LineName", cn)
                    cmd.Parameters.AddWithValue("@p", plant)
                    cmd.Parameters.AddWithValue("@f", floor)
                    Using dr As SqlDataReader = cmd.ExecuteReader()
                        While dr.Read()
                            Dim L As New MapLine()
                            L.ID = CInt(dr("ID"))
                            L.LineName = dr("LineName").ToString()
                            L.PosX = CDbl(dr("PosX"))
                            L.PosY = CDbl(dr("PosY"))
                            L.LabelColor = dr("LabelColor").ToString()
                            result.Lines.Add(L)
                        End While
                    End Using
                End Using
            End Using
        Catch ex As Exception
            ' return partial result
        End Try

        Return result
    End Function

    ' ── Save positions ─────────────────────────────────────
    Public Shared Sub SaveLinePositions(plant As String, floor As String,
                                        lines As List(Of MapLine),
                                        updatedBy As String)
        Using cn As New SqlConnection(CS)
            cn.Open()
            Using tx As SqlTransaction = cn.BeginTransaction()
                Try
                    ' Delete existing
                    Using cmd As New SqlCommand(
                        "DELETE FROM Map_LinePosition WHERE Plant=@p AND Floor=@f", cn, tx)
                        cmd.Parameters.AddWithValue("@p", plant)
                        cmd.Parameters.AddWithValue("@f", floor)
                        cmd.ExecuteNonQuery()
                    End Using

                    ' Insert new
                    For Each L As MapLine In lines
                        Using cmd As New SqlCommand(
                            "INSERT INTO Map_LinePosition" &
                            " (Plant,Floor,LineName,PosX,PosY,LabelColor,UpdatedAt,UpdatedBy)" &
                            " VALUES(@p,@f,@n,@x,@y,@c,GETDATE(),@u)", cn, tx)
                            cmd.Parameters.AddWithValue("@p", plant)
                            cmd.Parameters.AddWithValue("@f", floor)
                            cmd.Parameters.AddWithValue("@n", L.LineName)
                            cmd.Parameters.AddWithValue("@x", L.PosX)
                            cmd.Parameters.AddWithValue("@y", L.PosY)
                            cmd.Parameters.AddWithValue("@c",
                                If(String.IsNullOrEmpty(L.LabelColor), "default", L.LabelColor))
                            cmd.Parameters.AddWithValue("@u",
                                If(String.IsNullOrEmpty(updatedBy), "system", updatedBy))
                            cmd.ExecuteNonQuery()
                        End Using
                    Next
                    tx.Commit()
                Catch
                    tx.Rollback()
                    Throw
                End Try
            End Using
        End Using
    End Sub

    ' ── Save image (upsert) ────────────────────────────────
    Public Shared Sub SaveFloorImage(plant As String, floor As String,
                                     imageData As Byte(), mime As String,
                                     imageName As String, updatedBy As String)
        Using cn As New SqlConnection(CS)
            cn.Open()
            Using cmd As New SqlCommand(
                "IF EXISTS(SELECT 1 FROM Map_FloorImage WHERE Plant=@p AND Floor=@f) " &
                "  UPDATE Map_FloorImage " &
                "  SET ImageData=@d, ImageMime=@m, ImageName=@n, " &
                "      UpdatedAt=GETDATE(), UpdatedBy=@u " &
                "  WHERE Plant=@p AND Floor=@f " &
                "ELSE " &
                "  INSERT INTO Map_FloorImage" &
                "  (Plant,Floor,ImageData,ImageMime,ImageName,UpdatedAt,UpdatedBy)" &
                "  VALUES(@p,@f,@d,@m,@n,GETDATE(),@u)", cn)
                cmd.Parameters.AddWithValue("@p", plant)
                cmd.Parameters.AddWithValue("@f", floor)
                cmd.Parameters.Add("@d", SqlDbType.VarBinary, -1).Value = imageData
                cmd.Parameters.AddWithValue("@m",
                    If(String.IsNullOrEmpty(mime), "image/png", mime))
                cmd.Parameters.AddWithValue("@n",
                    If(String.IsNullOrEmpty(imageName), "map.png", imageName))
                cmd.Parameters.AddWithValue("@u",
                    If(String.IsNullOrEmpty(updatedBy), "system", updatedBy))
                cmd.ExecuteNonQuery()
            End Using
        End Using
    End Sub

    ' ── Delete image ───────────────────────────────────────
    Public Shared Sub DeleteFloorImage(plant As String, floor As String)
        Using cn As New SqlConnection(CS)
            cn.Open()
            Using cmd As New SqlCommand(
                "DELETE FROM Map_FloorImage WHERE Plant=@p AND Floor=@f", cn)
                cmd.Parameters.AddWithValue("@p", plant)
                cmd.Parameters.AddWithValue("@f", floor)
                cmd.ExecuteNonQuery()
            End Using
        End Using
    End Sub

End Class