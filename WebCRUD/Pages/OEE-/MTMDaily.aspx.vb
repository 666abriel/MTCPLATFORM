Imports System.Data
Imports System.Data.SqlClient
Imports OfficeOpenXml
Imports OfficeOpenXml.Style

Public Class MTMDaily
    Inherits System.Web.UI.Page

    Private ReadOnly ConnStr As String =
        "Server=10.155.128.50;Database=DBRecord;" &
        "User=automation;Password=Pass1234;TrustServerCertificate=True;Connect Timeout=30;"

    ' ══════════════════════════════════════════════════════════
    ' PAGE LOAD
    ' ══════════════════════════════════════════════════════════
    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load
        If Session("Username") Is Nothing Then
            Response.Redirect("~/Pages/Auth/login.aspx")
            Return
        End If
        If Not IsPostBack Then
            LoadFilterDDLs()
            BindGrid()
        End If
        LoadMissingDMH()
    End Sub

    ' ══════════════════════════════════════════════════════════
    ' DOWNLOAD TEMPLATE EXCEL
    ' ══════════════════════════════════════════════════════════
    Protected Sub btnDownloadTemplate_Click(sender As Object, e As EventArgs)
        Using pkg As New ExcelPackage()
            Dim ws = pkg.Workbook.Worksheets.Add("MTM Template")

            ' ── Header row ──────────────────────────────────
            Dim headers() As String = {"Line", "MC", "Station Desc", "Ref", "UT (DMH)", "UT (scd)"}
            For i = 0 To headers.Length - 1
                Dim cell = ws.Cells(1, i + 1)
                cell.Value = headers(i)
                cell.Style.Font.Bold = True
                cell.Style.Font.Color.SetColor(System.Drawing.Color.White)
                cell.Style.Fill.PatternType = ExcelFillStyle.Solid
                cell.Style.Fill.BackgroundColor.SetColor(System.Drawing.Color.FromArgb(0, 80, 60))
                cell.Style.Border.Bottom.Style = ExcelBorderStyle.Medium
                cell.Style.Border.Bottom.Color.SetColor(System.Drawing.Color.FromArgb(0, 200, 150))
            Next

            ' ── Sample rows ─────────────────────────────────
            Dim samples(,) As Object = {
                {"ATV320C 1ST LINE", "HIPOT", "ATV32C_1 Hipot Test", "ATV320U11M2C", 329.93, 118.67},
                {"ATV320C 1ST LINE", "UHT", "ATV32C_1 UHT", "ATV320U11M2C", 129.89, 46.72},
                {"SLIO-101 - Housing & Lever Assy", "SLICE IO", "Slice_IO - Assy 1", "GEX50454", 51.09, 18.37}
            }
            For r = 0 To samples.GetUpperBound(0)
                For c = 0 To 5
                    ws.Cells(r + 2, c + 1).Value = samples(r, c)
                Next
                ' Style sample rows alternating
                If r Mod 2 = 1 Then
                    For c = 1 To 6
                        ws.Cells(r + 2, c).Style.Fill.PatternType = ExcelFillStyle.Solid
                        ws.Cells(r + 2, c).Style.Fill.BackgroundColor.SetColor(
                            System.Drawing.Color.FromArgb(240, 248, 245))
                    Next
                End If
            Next

            ' ── DMH column format (6 decimal) ───────────────
            ws.Column(6).Style.Numberformat.Format = "0.000000"

            ' ── Column widths ───────────────────────────────
            ws.Column(1).Width = 32   ' Line
            ws.Column(2).Width = 14   ' MC
            ws.Column(3).Width = 28   ' Station Desc
            ws.Column(4).Width = 20   ' Ref
            ws.Column(5).Width = 14   ' UT (DMH)
            ws.Column(6).Width = 14   ' UT (s)

            ' ── Notes sheet ─────────────────────────────────
            Dim wsN = pkg.Workbook.Worksheets.Add("Notes")
            Dim notes() As String = {
                "COLUMN GUIDE — MTM Template",
                "",
                "Line       : Line Name as in MasterStation (e.g. ATV320C 1ST LINE)",
                "MC         : Machine Category (e.g. HIPOT, UHT, SLICE IO) — optional",
                "Station Desc: Station description exactly as in Daily_UT.StationDesc",
                "Ref        : Product Reference exactly as in Daily_UT.ProductID",
                "UT (DMH)   : Direct Man Hours in DMH (e.g. 329.931494)",
                "UT (s)     : Direct Man Hours in SECONDS (e.g. DMH/2,78)",
                "",
                "NOTES:",
                "- Upload performs UPSERT (insert new, update existing) by Station Desc + Ref",
                "- Rows with DMH = 0 are skipped",
                "- After upload, Daily_UT and WeeklyUT DMH will be refreshed automatically",
                "- Station Desc and Ref must match exactly (case-insensitive LTRIM/RTRIM)"
            }
            For i = 0 To notes.Length - 1
                Dim cell = wsN.Cells(i + 1, 1)
                cell.Value = notes(i)
                If i = 0 Then
                    cell.Style.Font.Bold = True
                    cell.Style.Font.Size = 12
                    cell.Style.Font.Color.SetColor(System.Drawing.Color.FromArgb(0, 150, 100))
                ElseIf notes(i).StartsWith("-") Then
                    cell.Style.Font.Color.SetColor(System.Drawing.Color.FromArgb(80, 80, 80))
                End If
            Next
            wsN.Column(1).Width = 80

            ' ── Output ──────────────────────────────────────
            Dim fileName = $"MTM_Template.xlsx"
            Response.Clear()
            Response.ContentType = "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
            Response.AddHeader("Content-Disposition", $"attachment;filename={fileName}")
            Response.BinaryWrite(pkg.GetAsByteArray())
            Response.End()
        End Using
    End Sub

    ' ══════════════════════════════════════════════════════════
    ' FILTER DROPDOWNS
    ' ══════════════════════════════════════════════════════════
    Private Sub LoadFilterDDLs()
        Using conn As New SqlConnection(ConnStr)
            Try
                conn.Open()

                Dim prevLine = ddlFilterLine.SelectedValue
                ddlFilterLine.Items.Clear()
                ddlFilterLine.Items.Add(New Web.UI.WebControls.ListItem("— All Lines —", ""))
                Using cmd As New SqlCommand(
                    "SELECT DISTINCT LineName FROM MasterMTM ORDER BY LineName", conn)
                    Using dr = cmd.ExecuteReader()
                        While dr.Read()
                            ddlFilterLine.Items.Add(dr("LineName").ToString())
                        End While
                    End Using
                End Using
                Try : ddlFilterLine.SelectedValue = prevLine : Catch : End Try

                Dim prevSt = ddlFilterStation.SelectedValue
                ddlFilterStation.Items.Clear()
                ddlFilterStation.Items.Add(New Web.UI.WebControls.ListItem("— All Stations —", ""))
                Dim stSQL = "SELECT DISTINCT StationDesc FROM MasterMTM" &
                            If(ddlFilterLine.SelectedValue <> "",
                               " WHERE LineName=@ln", "") &
                            " ORDER BY StationDesc"
                Using cmd As New SqlCommand(stSQL, conn)
                    If ddlFilterLine.SelectedValue <> "" Then
                        cmd.Parameters.AddWithValue("@ln", ddlFilterLine.SelectedValue)
                    End If
                    Using dr = cmd.ExecuteReader()
                        While dr.Read()
                            ddlFilterStation.Items.Add(dr("StationDesc").ToString())
                        End While
                    End Using
                End Using
                Try : ddlFilterStation.SelectedValue = prevSt : Catch : End Try

                Dim prevMC = ddlFilterMC.SelectedValue
                ddlFilterMC.Items.Clear()
                ddlFilterMC.Items.Add(New Web.UI.WebControls.ListItem("— All MC —", ""))
                Using cmd As New SqlCommand(
                    "SELECT DISTINCT ISNULL(MC,'') AS MC FROM MasterMTM " &
                    "WHERE MC IS NOT NULL AND MC <> '' ORDER BY MC", conn)
                    Using dr = cmd.ExecuteReader()
                        While dr.Read()
                            ddlFilterMC.Items.Add(dr("MC").ToString())
                        End While
                    End Using
                End Using
                Try : ddlFilterMC.SelectedValue = prevMC : Catch : End Try

            Catch ex As Exception
                ShowErr("Error loading filters: " & ex.Message)
            End Try
        End Using
    End Sub

    ' ══════════════════════════════════════════════════════════
    ' BIND GRID
    ' ══════════════════════════════════════════════════════════
    Private Sub BindGrid()
        Dim lineF = ddlFilterLine.SelectedValue
        Dim stF = ddlFilterStation.SelectedValue
        Dim mcF = ddlFilterMC.SelectedValue
        Dim search = txtSearch.Text.Trim()

        Dim sql =
            "SELECT MTMID, LineName, ISNULL(MC,'') AS MC, StationDesc, ProductRef, " &
            "       DMH, DMH_Hours, UpdatedDate, ISNULL(UpdatedBy,'') AS UpdatedBy " &
            "FROM MasterMTM WHERE 1=1"
        Dim parms As New List(Of SqlParameter)()

        If lineF <> "" Then sql &= " AND LineName=@ln" : parms.Add(New SqlParameter("@ln", lineF))
        If stF <> "" Then sql &= " AND StationDesc=@st" : parms.Add(New SqlParameter("@st", stF))
        If mcF <> "" Then sql &= " AND MC=@mc" : parms.Add(New SqlParameter("@mc", mcF))
        If search <> "" Then
            sql &= " AND (ProductRef LIKE @s OR StationDesc LIKE @s OR LineName LIKE @s)"
            parms.Add(New SqlParameter("@s", "%" & search & "%"))
        End If
        sql &= " ORDER BY LineName, StationDesc, ProductRef"

        Using conn As New SqlConnection(ConnStr)
            Try
                conn.Open()
                Dim dt As New DataTable()
                Using cmd As New SqlCommand(sql, conn)
                    parms.ForEach(Sub(p) cmd.Parameters.Add(p))
                    dt.Load(cmd.ExecuteReader())
                End Using
                gvMTM.DataSource = dt : gvMTM.DataBind()
                lblCount.Text = $"{dt.Rows.Count:N0} rows"
            Catch ex As Exception
                ShowErr("Error loading data: " & ex.Message)
            End Try
        End Using
    End Sub

    ' ══════════════════════════════════════════════════════════
    ' FILTER EVENTS
    ' ══════════════════════════════════════════════════════════
    Protected Sub ApplyFilter(sender As Object, e As EventArgs)
        LoadFilterDDLs() : BindGrid()
    End Sub

    Protected Sub btnClearFilter_Click(sender As Object, e As EventArgs)
        ddlFilterLine.SelectedIndex = 0
        ddlFilterStation.SelectedIndex = 0
        ddlFilterMC.SelectedIndex = 0
        txtSearch.Text = ""
        LoadFilterDDLs() : BindGrid()
    End Sub

    ' ══════════════════════════════════════════════════════════
    ' GRIDVIEW DELETE
    ' ══════════════════════════════════════════════════════════
    Protected Sub gvMTM_RowCommand(sender As Object,
                                   e As Web.UI.WebControls.GridViewCommandEventArgs)
        If e.CommandName <> "DeleteRow" Then Return
        Dim id = CInt(e.CommandArgument)
        Using conn As New SqlConnection(ConnStr)
            Try
                conn.Open()
                Using cmd As New SqlCommand(
                    "DELETE FROM MasterMTM WHERE MTMID=@id", conn)
                    cmd.Parameters.AddWithValue("@id", id)
                    cmd.ExecuteNonQuery()
                End Using
                SyncMasterStation(conn)
                ShowOK("Row deleted.")
                LoadFilterDDLs() : BindGrid()
            Catch ex As Exception
                ShowErr("Delete failed: " & ex.Message)
            End Try
        End Using
    End Sub

    ' ══════════════════════════════════════════════════════════
    ' MODAL SAVE
    ' ══════════════════════════════════════════════════════════
    Protected Sub btnSaveModal_Click(sender As Object, e As EventArgs)
        Dim action = hfAction.Value
        Dim id = CInt(If(hfEditID.Value = "", "0", hfEditID.Value))
        Dim line = hfEditLine.Value.Trim()
        Dim mc = hfEditMC.Value.Trim()
        Dim station = hfEditStation.Value.Trim()
        Dim ref = hfEditRef.Value.Trim()
        Dim dmhStr = hfEditDMH.Value.Trim().Replace(",", ".")
        Dim dmh As Double

        If Not Double.TryParse(dmhStr, Globalization.NumberStyles.Any,
                               Globalization.CultureInfo.InvariantCulture, dmh) Then
            ShowErr("Invalid DMH value.") : BindGrid() : Return
        End If

        Dim user = If(Session("Username")?.ToString(), "system")

        Using conn As New SqlConnection(ConnStr)
            Try
                conn.Open()
                If action = "add" Then
                    Using cmd As New SqlCommand(
                        "INSERT INTO MasterMTM(LineName,MC,StationDesc,ProductRef,DMH,UpdatedBy) " &
                        "VALUES(@ln,@mc,@st,@ref,@dmh,@by)", conn)
                        cmd.Parameters.AddWithValue("@ln", line)
                        cmd.Parameters.AddWithValue("@mc", If(mc = "", CType(DBNull.Value, Object), mc))
                        cmd.Parameters.AddWithValue("@st", station)
                        cmd.Parameters.AddWithValue("@ref", ref)
                        cmd.Parameters.AddWithValue("@dmh", dmh)
                        cmd.Parameters.AddWithValue("@by", user)
                        cmd.ExecuteNonQuery()
                    End Using
                    Dim newSt = SyncMasterStation(conn)
                    ShowOK($"Row added: {station} / {ref}" &
                           If(newSt > 0, $" · {newSt} new station(s) added to MasterStation.", "."))
                Else
                    Using cmd As New SqlCommand(
                        "UPDATE MasterMTM SET LineName=@ln,MC=@mc,StationDesc=@st," &
                        "ProductRef=@ref,DMH=@dmh,UpdatedDate=GETDATE(),UpdatedBy=@by " &
                        "WHERE MTMID=@id", conn)
                        cmd.Parameters.AddWithValue("@ln", line)
                        cmd.Parameters.AddWithValue("@mc", If(mc = "", CType(DBNull.Value, Object), mc))
                        cmd.Parameters.AddWithValue("@st", station)
                        cmd.Parameters.AddWithValue("@ref", ref)
                        cmd.Parameters.AddWithValue("@dmh", dmh)
                        cmd.Parameters.AddWithValue("@by", user)
                        cmd.Parameters.AddWithValue("@id", id)
                        cmd.ExecuteNonQuery()
                    End Using
                    SyncMasterStation(conn)
                    ShowOK($"Row updated: {station} / {ref}")
                End If
                LoadFilterDDLs() : BindGrid()
            Catch ex As Exception
                ShowErr("Save failed: " & ex.Message) : BindGrid()
            End Try
        End Using
    End Sub

    ' ══════════════════════════════════════════════════════════
    ' UPLOAD MTM FILE
    ' ══════════════════════════════════════════════════════════
    Protected Sub btnUploadMTM_Click(sender As Object, e As EventArgs)
        If Not fuMTM.HasFile Then ShowErr("Select an MTM file first.") : Return
        Dim rows = 0
        Dim user = If(Session("Username")?.ToString(), "system")

        Using conn As New SqlConnection(ConnStr)
            Try
                conn.Open()
                Using pkg As New ExcelPackage(fuMTM.PostedFile.InputStream)
                    Dim ws = pkg.Workbook.Worksheets(1)
                    If ws Is Nothing OrElse ws.Dimension Is Nothing Then
                        ShowErr("Sheet not found or empty.") : Return
                    End If

                    Dim m As New Dictionary(Of String, Integer)(StringComparer.OrdinalIgnoreCase)
                    For c = 1 To ws.Dimension.End.Column
                        Dim h = ws.Cells(1, c).Value?.ToString().Trim()
                        If h IsNot Nothing AndAlso Not m.ContainsKey(h) Then m(h) = c
                    Next

                    Dim CI = Function(names As String()) As Integer
                                 For Each n In names
                                     If m.ContainsKey(n) Then Return m(n)
                                 Next : Return -1
                             End Function

                    Dim cLine = CI({"Line", "LineName", "Line Name"})
                    Dim cMC = CI({"MC", "Machine"})
                    Dim cStation = CI({"Station Desc", "StationDesc", "Station desc.", "Station"})
                    Dim cRef = CI({"Ref", "ProductRef", "Product Ref", "Reference"})
                    Dim cDMH = CI({"UT (DMH)", "DMH", "UT(DMH)"})

                    If cStation < 0 OrElse cRef < 0 Then
                        ShowErr("Columns 'Station Desc' and 'Ref' are required.") : Return
                    End If
                    If cDMH < 0 Then ShowErr("Column 'UT (DMH)' is required.") : Return

                    Dim upsert =
                        "MERGE MasterMTM AS tgt " &
                        "USING (SELECT @st AS StationDesc, @ref AS ProductRef) AS src " &
                        "ON tgt.StationDesc=src.StationDesc AND tgt.ProductRef=src.ProductRef " &
                        "WHEN MATCHED THEN " &
                        "  UPDATE SET LineName=@ln,MC=@mc,DMH=@dmh," &
                        "             UpdatedDate=GETDATE(),UpdatedBy=@by " &
                        "WHEN NOT MATCHED THEN " &
                        "  INSERT (LineName,MC,StationDesc,ProductRef,DMH,UpdatedBy) " &
                        "  VALUES (@ln,@mc,@st,@ref,@dmh,@by);"

                    For r = 2 To ws.Dimension.End.Row
                        Dim stVal = If(cStation > 0, ws.Cells(r, cStation).Value?.ToString().Trim(), "")
                        Dim rfVal = If(cRef > 0, ws.Cells(r, cRef).Value?.ToString().Trim(), "")
                        If String.IsNullOrEmpty(stVal) OrElse String.IsNullOrEmpty(rfVal) Then Continue For

                        Dim dmhVal As Double = 0
                        If cDMH > 0 Then
                            Double.TryParse(
                                ws.Cells(r, cDMH).Value?.ToString().Replace(",", "."),
                                Globalization.NumberStyles.Any,
                                Globalization.CultureInfo.InvariantCulture, dmhVal)
                        End If
                        If dmhVal <= 0 Then Continue For

                        Dim lnVal = If(cLine > 0, ws.Cells(r, cLine).Value?.ToString().Trim(), "")
                        Dim mcVal = If(cMC > 0, ws.Cells(r, cMC).Value?.ToString().Trim(), "")

                        Using cmd As New SqlCommand(upsert, conn)
                            cmd.Parameters.AddWithValue("@st", stVal)
                            cmd.Parameters.AddWithValue("@ref", rfVal)
                            cmd.Parameters.AddWithValue("@ln", If(lnVal = "", CType(DBNull.Value, Object), lnVal))
                            cmd.Parameters.AddWithValue("@mc", If(mcVal = "", CType(DBNull.Value, Object), mcVal))
                            cmd.Parameters.AddWithValue("@dmh", dmhVal)
                            cmd.Parameters.AddWithValue("@by", user)
                            cmd.ExecuteNonQuery()
                            rows += 1
                        End Using
                    Next
                End Using

                Dim newSt = SyncMasterStation(conn)
                Dim stMsg = If(newSt > 0, $" · {newSt} new station(s) in MasterStation.", "")
                Dim unDaily = UpdateDailyUTDMH(conn)
                Dim unWeekly = UpdateWeeklyUTDMH(conn)
                Dim utMsg = If(unDaily + unWeekly > 0,
                                  $" · {unDaily} Daily_UT + {unWeekly} WeeklyUT rows unmatched.",
                                  " · All DMH values updated.")

                ShowOK($"MTM uploaded: {rows:N0} rows upserted.{stMsg}{utMsg}")
                LoadFilterDDLs() : BindGrid()

            Catch ex As Exception
                ShowErr("MTM upload failed: " & ex.Message)
            End Try
        End Using
    End Sub

    ' ══════════════════════════════════════════════════════════
    ' MISSING DMH PANEL
    ' ══════════════════════════════════════════════════════════
    Private Sub LoadMissingDMH()
        Dim sql =
            "SELECT StationDesc, ProductID, SUM(TotalRows) AS TotalRows, " &
            "       MIN(YearNum) AS YearNum, MIN(WeekNum) AS WeekNum " &
            "FROM (" &
            "  SELECT StationDesc, ProductID, COUNT(*) AS TotalRows, " &
            "         YearNum, WeekNum FROM Daily_UT " &
            "  WHERE (DMH IS NULL OR DMH = 0) " &
            "  GROUP BY StationDesc, ProductID, YearNum, WeekNum " &
            "  UNION ALL " &
            "  SELECT StationDesc, ProductID, COUNT(*) AS TotalRows, " &
            "         YearNum, WeekNum FROM WeeklyUT " &
            "  WHERE (DMH IS NULL OR DMH = 0) " &
            "  GROUP BY StationDesc, ProductID, YearNum, WeekNum" &
            ") x " &
            "GROUP BY StationDesc, ProductID " &
            "ORDER BY SUM(TotalRows) DESC"

        Using conn As New SqlConnection(ConnStr)
            Try
                conn.Open()
                Dim dt As New DataTable()
                Using cmd As New SqlCommand(sql, conn)
                    dt.Load(cmd.ExecuteReader())
                End Using
                rptMissing.DataSource = dt : rptMissing.DataBind()
                pnlMissing.Visible = dt.Rows.Count > 0
                lblMissingCount.Text = $"{dt.Rows.Count:N0} product ref(s)"
            Catch ex As Exception
                pnlMissing.Visible = False
            End Try
        End Using
    End Sub

    ' ══════════════════════════════════════════════════════════
    ' HELPERS
    ' ══════════════════════════════════════════════════════════
    Private Function SyncMasterStation(conn As SqlConnection) As Integer
        Using cmd As New SqlCommand("sp_SyncMasterStationFromMTM", conn)
            cmd.CommandType = CommandType.StoredProcedure
            Dim r = cmd.ExecuteScalar()
            Return If(r IsNot Nothing AndAlso r IsNot DBNull.Value, CInt(r), 0)
        End Using
    End Function

    Private Function UpdateDailyUTDMH(conn As SqlConnection) As Integer
        Try
            Using cmd As New SqlCommand("sp_Daily_UpdateUTDMH", conn)
                cmd.CommandType = CommandType.StoredProcedure
                cmd.CommandTimeout = 120
                Using dr = cmd.ExecuteReader()
                    Do
                        If dr.Read() Then
                            Try : Return CInt(dr("UnmatchedRows")) : Catch : End Try
                        End If
                    Loop While dr.NextResult()
                End Using
            End Using
        Catch : End Try
        Return 0
    End Function

    Private Function UpdateWeeklyUTDMH(conn As SqlConnection) As Integer
        Dim updateSQL =
            ";WITH MTM_Clean AS (" &
            "  SELECT LTRIM(RTRIM(StationDesc)) AS StationDesc," &
            "         LTRIM(RTRIM(ProductRef))  AS ProductRef," &
            "         MAX(ISNULL(DMH_Hours,DMH)) AS DMH_Val " &
            "  FROM MasterMTM " &
            "  WHERE ISNULL(DMH_Hours,DMH) > 0 " &
            "  GROUP BY LTRIM(RTRIM(StationDesc)), LTRIM(RTRIM(ProductRef))) " &
            "UPDATE u SET u.DMH = m.DMH_Val " &
            "FROM WeeklyUT u " &
            "INNER JOIN MTM_Clean m " &
            "    ON LTRIM(RTRIM(u.StationDesc))=m.StationDesc " &
            "   AND LTRIM(RTRIM(u.ProductID))  =m.ProductRef " &
            "WHERE u.DMH IS NULL OR u.DMH = 0"
        Try
            Using cmd As New SqlCommand(updateSQL, conn)
                cmd.CommandTimeout = 120 : cmd.ExecuteNonQuery()
            End Using
            Using cmd As New SqlCommand(
                "SELECT COUNT(*) FROM WeeklyUT WHERE DMH IS NULL OR DMH=0", conn)
                Dim r = cmd.ExecuteScalar()
                Return If(r IsNot Nothing, CInt(r), 0)
            End Using
        Catch : End Try
        Return 0
    End Function

    Private Sub ShowOK(msg As String)
        lblMsg.Text = "✓  " & msg : lblMsg.CssClass = "status-bar ok" : lblMsg.Visible = True
    End Sub
    Private Sub ShowErr(msg As String)
        lblMsg.Text = "✗  " & msg : lblMsg.CssClass = "status-bar err" : lblMsg.Visible = True
    End Sub

End Class