Imports System.Data
Imports System.Data.SqlClient

Public Class SyncService

    Private Const ConnSrc As String =
        "Server=10.155.129.223;Database=GSCMES_PEL;User Id=semb;Password=Semb@123;TrustServerCertificate=True;Connect Timeout=30;"
    Private Const ConnTgt As String =
        "Server=10.155.128.50;Database=DBRecord;User Id=automation;Password=Pass1234;TrustServerCertificate=True;Connect Timeout=30;"

    Private Const LookbackDays As Integer = 2

    ' ═══════════════════════════════════════════════
    Public Shared Function SyncAll(Optional dtFrom As Date? = Nothing, Optional dtTo As Date? = Nothing, Optional areaNames As List(Of String) = Nothing) As String
        Dim r1 = SyncAndon(dtFrom, dtTo)
        Dim r2 = SyncSPT(dtFrom, dtTo, areaNames)
        Return r1 & vbCrLf & r2
    End Function

    ' ═══════════════════════════════════════════════
    Public Shared Function SyncAndon(Optional dtFrom As Date? = Nothing, Optional dtTo As Date? = Nothing) As String
        Dim rFrom = If(dtFrom.HasValue, dtFrom.Value, GetLastSync("SELECT ISNULL(MAX(TxDate),'2020-01-01') FROM Daily_Andon_Auto").AddDays(-LookbackDays))
        Dim rTo = If(dtTo.HasValue, dtTo.Value, Date.Today)

        ' lookup Nodes + AndonIssues from source
        Dim nodeMap = LoadLookup("SELECT NodeId, NodeName, Node FROM Nodes", "NodeId", "NodeName|Node")
        Dim issueMap = LoadLookup("SELECT IssueId, Name FROM AndonIssues", "IssueId", "Name")

        Dim dt As New DataTable()
        dt.Columns.Add("SrcAndonID", GetType(Long))
        dt.Columns.Add("TxDate", GetType(Date))
        dt.Columns.Add("YearNum", GetType(Integer))
        dt.Columns.Add("MonthNum", GetType(Integer))
        dt.Columns.Add("WeekNum", GetType(Integer))
        dt.Columns.Add("Shift", GetType(Integer))
        dt.Columns.Add("AndonType", GetType(String))
        dt.Columns.Add("Issue", GetType(String))
        dt.Columns.Add("NodeName", GetType(String))
        dt.Columns.Add("NodePath", GetType(String))
        dt.Columns.Add("EventState", GetType(String))
        dt.Columns.Add("BD_Hours", GetType(Double))
        dt.Columns.Add("PeriodNorm", GetType(String))
        dt.Columns.Add("DateTimeAct", GetType(Date))
        dt.Columns.Add("DateTimeNorm", GetType(Date))
        dt.Columns.Add("CommentAct", GetType(String))
        dt.Columns.Add("UserNameNorm", GetType(String))
        dt.Columns.Add("CommentNorm", GetType(String))

        Dim sql = "SELECT EventId, NodeId, IssueId, EventState, TS, TSNorm, Comment, CommentNorm, " &
                  "UserNameNorm, PeriodNorm, ShiftID, TSDate " &
                  "FROM ANDONHistory " &
                  "WHERE TypeId = 1 AND TSNorm IS NOT NULL AND TSDate >= @dtFrom AND TSDate <= @dtTo"

        Using conn As New SqlConnection(ConnSrc)
            conn.Open()
            Using cmd As New SqlCommand(sql, conn)
                cmd.Parameters.AddWithValue("@dtFrom", rFrom)
                cmd.Parameters.AddWithValue("@dtTo", rTo)
                Using dr = cmd.ExecuteReader()
                    While dr.Read()
                        Dim nodeId = CInt(dr("NodeId"))
                        Dim issueId = CInt(dr("IssueId"))
                        Dim nodeParts = If(nodeMap.ContainsKey(nodeId), nodeMap(nodeId), "|")
                        Dim nodeName = nodeParts.Split("|"c)(0)
                        Dim nodePath = nodeParts.Split("|"c)(1)
                        Dim issueName = If(issueMap.ContainsKey(issueId), issueMap(issueId), "")
                        Dim tsAct = CDate(dr("TS"))
                        Dim tsNorm = CDate(dr("TSNorm"))
                        Dim bd = Math.Round((tsNorm - tsAct).TotalHours, 4)
                        Dim txDate = CDate(dr("TSDate")).Date

                        Dim row = dt.NewRow()
                        row("SrcAndonID") = CLng(dr("EventId"))
                        row("TxDate") = txDate
                        row("YearNum") = txDate.Year
                        row("MonthNum") = txDate.Month
                        row("WeekNum") = IsoWeek(txDate)
                        row("Shift") = ToIntSafe(dr("ShiftID"))
                        row("AndonType") = "Machine - WARNING LOTO!!!"
                        row("Issue") = issueName
                        row("NodeName") = nodeName
                        row("NodePath") = nodePath
                        row("EventState") = dr("EventState").ToString()
                        row("BD_Hours") = bd
                        row("PeriodNorm") = If(IsDBNull(dr("PeriodNorm")), "", dr("PeriodNorm").ToString())
                        row("DateTimeAct") = tsAct
                        row("DateTimeNorm") = tsNorm
                        row("CommentAct") = If(IsDBNull(dr("Comment")), "", dr("Comment").ToString())
                        row("UserNameNorm") = If(IsDBNull(dr("UserNameNorm")), "", dr("UserNameNorm").ToString())
                        row("CommentNorm") = If(IsDBNull(dr("CommentNorm")), "", dr("CommentNorm").ToString())
                        dt.Rows.Add(row)
                    End While
                End Using
            End Using
        End Using

        BulkLoadAndMerge(dt, "Stg_Andon", "sp_Sync_Andon")
        Return $"Andon: {dt.Rows.Count} rows fetched ({rFrom:yyyy-MM-dd} to {rTo:yyyy-MM-dd})"
    End Function

    ' ═══════════════════════════════════════════════
    Public Shared Function SyncSPT(Optional dtFrom As Date? = Nothing, Optional dtTo As Date? = Nothing, Optional areaNames As List(Of String) = Nothing) As String
        Dim rFrom = If(dtFrom.HasValue, dtFrom.Value, GetLastSync("SELECT ISNULL(MAX(ShiftDate),'2020-01-01') FROM Daily_SPT_Auto").AddDays(-LookbackDays))
        Dim rTo = If(dtTo.HasValue, dtTo.Value, Date.Today)

        Dim nodeMap = LoadLookup("SELECT NodeId, NodeName, Node FROM Nodes", "NodeId", "NodeName|Node")
        Dim areaMap = LoadLookup("SELECT NodeId, AreaName FROM Nodes", "NodeId", "AreaName")
        Dim prodMap = LoadLookup("SELECT ProductId, Name FROM Products", "ProductId", "Name")
        Dim prodFamMap = LoadLookup(
            "SELECT p.ProductId, pf.FamilyName FROM Products p LEFT JOIN ProductFamily pf ON p.FamilyID = pf.FamilyID",
            "ProductId", "FamilyName")

        Dim dt As New DataTable()
        dt.Columns.Add("SrcSPTID", GetType(Long))
        dt.Columns.Add("ShiftDate", GetType(Date))
        dt.Columns.Add("YearNum", GetType(Integer))
        dt.Columns.Add("MonthNum", GetType(Integer))
        dt.Columns.Add("WeekNum", GetType(Integer))
        dt.Columns.Add("Shift", GetType(Integer))
        dt.Columns.Add("StartTime", GetType(Date))
        dt.Columns.Add("LineName", GetType(String))
        dt.Columns.Add("NodePath", GetType(String))
        dt.Columns.Add("ProductionOrderNo", GetType(String))
        dt.Columns.Add("ProductID", GetType(String))
        dt.Columns.Add("ProductName", GetType(String))
        dt.Columns.Add("ProductFamily", GetType(String))
        dt.Columns.Add("SPT_Hours", GetType(Double))
        dt.Columns.Add("DT_Hours", GetType(Double))
        dt.Columns.Add("UT_Hours", GetType(Double))
        dt.Columns.Add("GoodParts", GetType(Integer))
        dt.Columns.Add("BadParts", GetType(Integer))
        dt.Columns.Add("Operators", GetType(String))

        Dim seenKeys As New HashSet(Of Long)
        Dim sql = "SELECT TSFrom, TSDate, ShiftID, LineID, WorkstationID, ProductID, OrderID, " &
                  "SPT, DT, UT, GoodParts, BadParts, OperatorLookup " &
                  "FROM ESIMHistory WHERE TSDate >= @dtFrom AND TSDate <= @dtTo"

        Using conn As New SqlConnection(ConnSrc)
            conn.Open()
            Using cmd As New SqlCommand(sql, conn)
                cmd.Parameters.AddWithValue("@dtFrom", rFrom)
                cmd.Parameters.AddWithValue("@dtTo", rTo)
                Using dr = cmd.ExecuteReader()
                    While dr.Read()
                        Dim lineId = CInt(dr("LineID"))
                        If areaNames IsNot Nothing AndAlso areaNames.Count > 0 Then
                            Dim areaOfLine = If(areaMap.ContainsKeyStr(lineId.ToString()), areaMap.GetStr(lineId.ToString()), "")
                            If Not areaNames.Contains(areaOfLine) Then Continue While
                        End If

                        Dim nodeParts = If(nodeMap.ContainsKey(lineId), nodeMap(lineId), "|")
                        Dim lineName = nodeParts.Split("|"c)(0)
                        Dim nodePath = nodeParts.Split("|"c)(1)
                        Dim prodId = If(IsDBNull(dr("ProductID")), "", dr("ProductID").ToString())
                        Dim prodName = If(prodMap.ContainsKeyStr(prodId), prodMap.GetStr(prodId), "")
                        Dim fam = If(prodFamMap.ContainsKeyStr(prodId), prodFamMap.GetStr(prodId), "")
                        Dim shiftDate = CDate(dr("TSDate")).Date

                        Dim wsId = ToIntSafe(dr("WorkstationID"))
                        Dim tsFrom = CDate(dr("TSFrom"))
                        Dim orderId = If(IsDBNull(dr("OrderID")), "", dr("OrderID").ToString())
                        Dim srcKey = MakeSptKey(tsFrom, lineId, wsId, orderId)

                        If seenKeys.Contains(srcKey) Then Continue While
                        seenKeys.Add(srcKey)

                        Dim row = dt.NewRow()
                        row("SrcSPTID") = srcKey
                        row("ShiftDate") = shiftDate
                        row("YearNum") = shiftDate.Year
                        row("MonthNum") = shiftDate.Month
                        row("WeekNum") = IsoWeek(shiftDate)
                        row("Shift") = ToIntSafe(dr("ShiftID"))
                        row("StartTime") = tsFrom
                        row("LineName") = lineName
                        row("NodePath") = nodePath
                        row("ProductionOrderNo") = If(IsDBNull(dr("OrderID")), "", dr("OrderID").ToString())
                        row("ProductID") = prodId
                        row("ProductName") = prodName
                        row("ProductFamily") = fam
                        row("SPT_Hours") = ToDblSafe(dr("SPT"))
                        row("DT_Hours") = ToDblSafe(dr("DT"))
                        row("UT_Hours") = ToDblSafe(dr("UT"))
                        row("GoodParts") = ToIntSafe(dr("GoodParts"))
                        row("BadParts") = ToIntSafe(dr("BadParts"))
                        row("Operators") = If(IsDBNull(dr("OperatorLookup")), "", dr("OperatorLookup").ToString())
                        dt.Rows.Add(row)
                    End While
                End Using
            End Using
        End Using

        BulkLoadAndMerge(dt, "Stg_SPT", "sp_Sync_SPT")
        Return $"SPT: {dt.Rows.Count} rows fetched ({rFrom:yyyy-MM-dd} to {rTo:yyyy-MM-dd})"
    End Function

    ' ═══════════════════════════════════════════════
    '  HELPERS
    ' ═══════════════════════════════════════════════
    Private Shared Function GetLastSync(sql As String) As Date
        Using conn As New SqlConnection(ConnTgt)
            conn.Open()
            Using cmd As New SqlCommand(sql, conn)
                Return CDate(cmd.ExecuteScalar())
            End Using
        End Using
    End Function

    ' loads NodeId/ProductId (int or string key) -> "col1|col2" pipe-joined string
    Private Shared Function LoadLookup(sql As String, keyCol As String, valCols As String) As LookupMap
        Dim map As New LookupMap()
        Dim cols = valCols.Split("|"c)
        Using conn As New SqlConnection(ConnSrc)
            conn.Open()
            Using cmd As New SqlCommand(sql, conn)
                Using dr = cmd.ExecuteReader()
                    While dr.Read()
                        Dim keyStr = dr(keyCol).ToString()
                        Dim vals = cols.Select(Function(c) If(IsDBNull(dr(c)), "", dr(c).ToString()))
                        map.Add(keyStr, String.Join("|", vals))
                    End While
                End Using
            End Using
        End Using
        Return map
    End Function

    Private Shared Sub BulkLoadAndMerge(dt As DataTable, stagingTable As String, mergeSp As String)
        Using conn As New SqlConnection(ConnTgt)
            conn.Open()
            Using tx = conn.BeginTransaction()
                Dim lockResult As Integer
                Using lockCmd As New SqlCommand("sp_getapplock", conn, tx)
                    lockCmd.CommandType = CommandType.StoredProcedure
                    lockCmd.Parameters.AddWithValue("@Resource", "SyncAndonSPT_Lock")
                    lockCmd.Parameters.AddWithValue("@LockMode", "Exclusive")
                    lockCmd.Parameters.AddWithValue("@LockOwner", "Transaction")
                    lockCmd.Parameters.AddWithValue("@LockTimeout", 0)
                    Dim retParam = lockCmd.Parameters.Add("@ReturnValue", SqlDbType.Int)
                    retParam.Direction = ParameterDirection.ReturnValue
                    lockCmd.ExecuteNonQuery()
                    lockResult = CInt(retParam.Value)
                End Using

                If lockResult < 0 Then
                    tx.Rollback()
                    Throw New Exception("Sync sedang berjalan di proses lain, coba lagi nanti.")
                End If

                Using truncCmd As New SqlCommand($"TRUNCATE TABLE {stagingTable}", conn, tx)
                    truncCmd.ExecuteNonQuery()
                End Using

                Using bulk As New SqlBulkCopy(conn, SqlBulkCopyOptions.Default, tx)
                    bulk.DestinationTableName = stagingTable
                    bulk.BulkCopyTimeout = 120
                    For Each col As DataColumn In dt.Columns
                        bulk.ColumnMappings.Add(col.ColumnName, col.ColumnName)
                    Next
                    bulk.WriteToServer(dt)
                End Using

                Using mergeCmd As New SqlCommand(mergeSp, conn, tx)
                    mergeCmd.CommandType = CommandType.StoredProcedure
                    mergeCmd.CommandTimeout = 120
                    mergeCmd.ExecuteNonQuery()
                End Using

                tx.Commit()
            End Using
        End Using
    End Sub

    ' Deterministic composite key: TSFrom+LineID+WorkstationID (no PK in ESIMHistory)
    Private Shared Function MakeSptKey(tsFrom As Date, lineId As Integer, wsId As Integer, orderId As String) As Long
        Dim raw = $"{tsFrom:yyyyMMddHHmmssfff}-{lineId}-{wsId}-{orderId}"
        Using md5 = Security.Cryptography.MD5.Create()
            Dim hash = md5.ComputeHash(Text.Encoding.UTF8.GetBytes(raw))
            Return BitConverter.ToInt64(hash, 0) And Long.MaxValue
        End Using
    End Function

    Private Shared Function IsoWeek(d As Date) As Integer
        Dim ci = Globalization.CultureInfo.InvariantCulture
        Dim d2 = d
        If d2.DayOfWeek >= DayOfWeek.Monday AndAlso d2.DayOfWeek <= DayOfWeek.Wednesday Then
            d2 = d2.AddDays(3)
        End If
        Return ci.Calendar.GetWeekOfYear(d2, Globalization.CalendarWeekRule.FirstFourDayWeek, DayOfWeek.Monday)
    End Function

    Private Shared Function ToIntSafe(v As Object) As Integer
        If IsDBNull(v) Then Return 0
        Dim r As Integer
        Return If(Integer.TryParse(v.ToString(), r), r, 0)
    End Function

    Private Shared Function ToDblSafe(v As Object) As Double
        If IsDBNull(v) Then Return 0
        Dim r As Double
        Return If(Double.TryParse(v.ToString(), r), r, 0)
    End Function

End Class

' Simple string-keyed lookup (ProductID is string in ESIMHistory/Products)
Public Class LookupMap
    Private ReadOnly _map As New Dictionary(Of String, String)
    Private ReadOnly _intMap As New Dictionary(Of Integer, String)

    Public Sub Add(key As String, val As String)
        _map(key) = val
        Dim i As Integer
        If Integer.TryParse(key, i) Then _intMap(i) = val
    End Sub

    Default Public ReadOnly Property Item(key As Integer) As String
        Get
            Return _intMap(key)
        End Get
    End Property

    Public Function ContainsKey(key As Integer) As Boolean
        Return _intMap.ContainsKey(key)
    End Function

    Public Function ContainsKeyStr(key As String) As Boolean
        Return _map.ContainsKey(key)
    End Function

    Public Function GetStr(key As String) As String
        Return _map(key)
    End Function
End Class