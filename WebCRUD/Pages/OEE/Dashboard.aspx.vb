Imports System.Data
Imports System.Data.SqlClient
Imports System.Text
Imports System.Web.Script.Serialization

' Combined OEE + Andon Dashboard code-behind.
' Loads all data from DB_Drive1 SQL Server and serialises to JSON
' for the embedded JavaScript data layer.

Partial Public Class Dashboard
    Inherits System.Web.UI.Page

    Private ReadOnly ConnStr As String =
        "Server=10.155.128.50; Database=DB_Drive1; User=automation; Password=Pass1234; TrustServerCertificate=True"

    Private ReadOnly JS As New JavaScriptSerializer()

    ' =====================================================================
    ' PAGE LOAD
    ' =====================================================================
    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load
        If Not IsPostBack Then
            Dim yearNum As Integer = GetQSInt("year", DateTime.Now.Year)
            Dim weekNum1 As Integer = GetQSInt("wk1", 1)
            Dim weekNum2 As Integer = GetQSInt("wk2", 2)

            Try
                Using conn As New SqlConnection(ConnStr)
                    conn.Open()

                    ' OEE station data
                    hfOEEData.Value = LoadOEEData(conn, yearNum, weekNum1)

                    ' Andon aggregations
                    Dim andonResult = LoadAndonData(conn, yearNum, weekNum1, weekNum2)
                    hfAndonData.Value = andonResult.Item1
                    hfAndonIssue.Value = andonResult.Item2
                    hfAndonLineWk.Value = andonResult.Item3
                    hfAndonDaily.Value = andonResult.Item4
                    hfAndonILW.Value = andonResult.Item5

                    hfIncidents.Value = LoadIncidents(conn, yearNum, weekNum1, weekNum2)
                End Using

            Catch ex As Exception
                lblMsg.Text = "DB unavailable — showing embedded sample data. (" & ex.Message & ")"
                lblMsg.CssClass = "db-warn"
                lblMsg.Visible = True
            End Try
        End If
    End Sub

    ' =====================================================================
    ' OEE DATA
    ' =====================================================================
    Private Function LoadOEEData(conn As SqlConnection, yr As Integer, wk As Integer) As String

        Dim sql =
        "SELECT LineName,StationDesc,
                ROUND(SPT,2) AS spt,
                ROUND(POT,2) AS pot,
                ROUND(Downtime,2) AS dt,
                ROUND(UPT,2) AS upt,
                ROUND(RT,2) AS rt,
                ROUND(UT_Good,2) AS utGood,
                ROUND(UT_Bad,2) AS utBad,
                ROUND(ISNULL(Availability,0)*100,1) AS avail,
                ROUND(ISNULL(Performance,0)*100,1) AS perf,
                ROUND(ISNULL(Quality,0)*100,1) AS qual,
                ROUND(ISNULL(OEE,0)*100,1) AS oee
         FROM OEE_Weekly
         WHERE YearNum=@yr AND WeekNum=@wk
         ORDER BY LineName, StationDesc"

        Dim rows As New List(Of Dictionary(Of String, Object))()
        Using cmd As New SqlCommand(sql, conn)
            cmd.Parameters.AddWithValue("@yr", yr)
            cmd.Parameters.AddWithValue("@wk", wk)
            Using dr = cmd.ExecuteReader()
                While dr.Read()
                    rows.Add(New Dictionary(Of String, Object) From {
                        {"line", dr("LineName").ToString()},
                        {"station", dr("StationDesc").ToString()},
                        {"spt", SafeDbl(dr, "spt")},
                        {"pot", SafeDbl(dr, "pot")},
                        {"dt", SafeDbl(dr, "dt")},
                        {"upt", SafeDbl(dr, "upt")},
                        {"rt", SafeDbl(dr, "rt")},
                        {"utGood", SafeDbl(dr, "utGood")},
                        {"utBad", SafeDbl(dr, "utBad")},
                        {"avail", SafeDbl(dr, "avail")},
                        {"perf", SafeDbl(dr, "perf")},
                        {"qual", SafeDbl(dr, "qual")},
                        {"oee", SafeDbl(dr, "oee")}
                    })
                End While
            End Using
        End Using
        Return JS.Serialize(rows)
    End Function

    ' =====================================================================
    ' ANDON AGGREGATION
    ' =====================================================================
    Private Function LoadAndonData(conn As SqlConnection, yr As Integer,
                                   wk1 As Integer, wk2 As Integer) _
                                   As Tuple(Of String, String, String, String, String)

        Dim sqlLW =
        "SELECT WeekNum AS wk, NodeName AS line,
                COUNT(*) AS ev, ROUND(SUM(BD_Hours),2) AS bd
         FROM WeeklyAndon
         WHERE YearNum=@yr AND WeekNum BETWEEN @w1 AND @w2
         GROUP BY WeekNum, NodeName
         ORDER BY wk, bd DESC"

        Dim sqlIssue =
        "SELECT Issue AS issue, COUNT(*) AS ev,
                ROUND(SUM(BD_Hours),2) AS bd
         FROM WeeklyAndon
         WHERE YearNum=@yr AND WeekNum BETWEEN @w1 AND @w2
           AND Issue IS NOT NULL
         GROUP BY Issue
         ORDER BY bd DESC"

        Dim sqlILW =
        "SELECT WeekNum AS wk, NodeName AS line, Issue AS issue,
                COUNT(*) AS ev, ROUND(SUM(BD_Hours),2) AS bd
         FROM WeeklyAndon
         WHERE YearNum=@yr AND WeekNum BETWEEN @w1 AND @w2
           AND Issue IS NOT NULL
         GROUP BY WeekNum, NodeName, Issue
         ORDER BY wk, NodeName, bd DESC"

        Dim sqlDaily =
        "SELECT CAST(TSDate AS DATE) AS d,
                COUNT(*) AS ev, ROUND(SUM(BD_Hours),2) AS bd
         FROM WeeklyAndon
         WHERE YearNum=@yr AND WeekNum BETWEEN @w1 AND @w2
           AND TSDate IS NOT NULL
         GROUP BY CAST(TSDate AS DATE)
         ORDER BY d"

        Dim parms As New Dictionary(Of String, Object) From {{"@yr", yr}, {"@w1", wk1}, {"@w2", wk2}}

        Return New Tuple(Of String, String, String, String, String)(
            RunQuery(conn, sqlLW, parms, Function(dr) New Dictionary(Of String, Object) From {
                {"wk", dr("wk")},
                {"line", dr("line").ToString()},
                {"ev", CInt(dr("ev"))},
                {"bd", SafeDbl(dr, "bd")}
            }),

            RunQuery(conn, sqlIssue, parms, Function(dr) New Dictionary(Of String, Object) From {
                {"issue", dr("issue").ToString()},
                {"ev", CInt(dr("ev"))},
                {"bd", SafeDbl(dr, "bd")}
            })

            RunQuery(conn, sqlILW, parms, Function(dr) New Dictionary(Of String, Object) From {
                {"wk", dr("wk")},
                {"line", dr("line").ToString()},
                {"issue", dr("issue").ToString()},
                {"ev", CInt(dr("ev"))},
                {"bd", SafeDbl(dr, "bd")}
            })

            RunQuery(conn, sqlDaily, parms, Function(dr) New Dictionary(Of String, Object) From {
                {"d", CDate(dr("d")).ToString("dd MMM")},
                {"ev", CInt(dr("ev"))},
                {"bd", SafeDbl(dr, "bd")}
            })

            RunQuery(conn, sqlILW, parms, Function(dr) New Dictionary(Of String, Object) From {
                {"line", dr("line").ToString()},
                {"issue", dr("issue").ToString()},
                {"wk", dr("wk")},
                {"ev", CInt(dr("ev"))},
                {"bd", SafeDbl(dr, "bd")}
            })
        )
    End Function

    ' =====================================================================
    ' INCIDENTS
    ' =====================================================================
    Private Function LoadIncidents(conn As SqlConnection, yr As Integer,
                                   wk1 As Integer, wk2 As Integer) As String

        Dim sql =
        "SELECT TOP 30
                WeekNum AS wk,
                CONVERT(VARCHAR,TSDate,106) AS d,
                NodeName AS line,
                Issue AS issue,
                ISNULL(Shift,1) AS sh,
                ROUND(BD_Hours,2) AS bd,
                LEFT(ISNULL(CommentAct,''),120) AS c
         FROM WeeklyAndon
         WHERE YearNum=@yr AND WeekNum BETWEEN @w1 AND @w2
           AND BD_Hours IS NOT NULL AND BD_Hours > 0
         ORDER BY BD_Hours DESC"

        Dim parms As New Dictionary(Of String, Object) From {{"@yr", yr}, {"@w1", wk1}, {"@w2", wk2}}

        Return RunQuery(conn, sql, parms, Function(dr) New Dictionary(Of String, Object) From {
            {"wk", dr("wk")},
            {"d", dr("d").ToString()},
            {"line", dr("line").ToString()},
            {"issue", If(IsDBNull(dr("issue")), "", dr("issue").ToString())},
            {"sh", CInt(dr("sh"))},
            {"bd", SafeDbl(dr, "bd")},
            {"c", dr("c").ToString()}
        })
    End Function

    ' =====================================================================
    ' HELPERS
    ' =====================================================================
    Private Function RunQuery(conn As SqlConnection, sql As String,
                              parms As Dictionary(Of String, Object),
                              mapper As Func(Of SqlDataReader, Dictionary(Of String, Object))) As String

        Dim rows As New List(Of Dictionary(Of String, Object))()

        Using cmd As New SqlCommand(sql, conn)
            For Each kv In parms
                cmd.Parameters.AddWithValue(kv.Key, kv.Value)
            Next

            Using dr = cmd.ExecuteReader()
                While dr.Read()
                    rows.Add(mapper(dr))
                End While
            End Using
        End Using

        Return JS.Serialize(rows)
    End Function

    Private Shared Function SafeDbl(dr As SqlDataReader, col As String) As Double
        If IsDBNull(dr(col)) Then Return 0.0
        Dim d As Double
        If Double.TryParse(dr(col).ToString(), d) Then Return d
        Return 0.0
    End Function

    Private Shared Function GetQSInt(key As String, defaultVal As Integer) As Integer
        Dim s = HttpContext.Current.Request.QueryString(key)
        Dim v As Integer
        If Integer.TryParse(s, v) Then Return v
        Return defaultVal
    End Function

End Class