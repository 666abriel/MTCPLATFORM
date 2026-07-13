Imports System.Data
Imports System.Data.SqlClient
Imports OfficeOpenXml

Public Class MTM
    Inherits System.Web.UI.Page

    Private ReadOnly ConnStr As String =
        "Server=10.155.128.50; Database=DB_Drive1; User=automation; Password=Pass1234; TrustServerCertificate=True"

    ' ─────────────────────────────────────────────
    ' PAGE LOAD
    ' ─────────────────────────────────────────────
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

    ' ─────────────────────────────────────────────
    ' LOAD FILTER DROPDOWNS
    ' ─────────────────────────────────────────────
    Private Sub LoadFilterDDLs()
        Using conn As New SqlConnection(ConnStr)
            Try
                conn.Open()

                Dim prevLine = ddlFilterLine.SelectedValue
                ddlFilterLine.Items.Clear()
                ddlFilterLine.Items.Add(New Web.UI.WebControls.ListItem("— All Lines —", ""))
                Using cmd As New SqlCommand("SELECT DISTINCT LineName FROM MasterMTM ORDER BY LineName", conn)
                    Using dr = cmd.ExecuteReader()
                        While dr.Read()
                            ddlFilterLine.Items.Add(dr("LineName").ToString())
                        End While
                    End Using
                End Using
                Try : ddlFilterLine.SelectedValue = prevLine : Catch : End Try

                Dim prevStation = ddlFilterStation.SelectedValue
                ddlFilterStation.Items.Clear()
                ddlFilterStation.Items.Add(New Web.UI.WebControls.ListItem("— All Stations —", ""))
                Dim sqlSt = "SELECT DISTINCT StationDesc FROM MasterMTM" &
                            If(ddlFilterLine.SelectedValue <> "", " WHERE LineName=@ln", "") &
                            " ORDER BY StationDesc"
                Using cmd As New SqlCommand(sqlSt, conn)
                    If ddlFilterLine.SelectedValue <> "" Then cmd.Parameters.AddWithValue("@ln", ddlFilterLine.SelectedValue)
                    Using dr = cmd.ExecuteReader()
                        While dr.Read()
                            ddlFilterStation.Items.Add(dr("StationDesc").ToString())
                        End While
                    End Using
                End Using
                Try : ddlFilterStation.SelectedValue = prevStation : Catch : End Try

                Dim prevMC = ddlFilterMC.SelectedValue
                ddlFilterMC.Items.Clear()
                ddlFilterMC.Items.Add(New Web.UI.WebControls.ListItem("— All MC —", ""))
                Using cmd As New SqlCommand("SELECT DISTINCT ISNULL(MC,'') AS MC FROM MasterMTM WHERE MC IS NOT NULL ORDER BY MC", conn)
                    Using dr = cmd.ExecuteReader()
                        While dr.Read()
                            Dim mc = dr("MC").ToString()
                            If mc <> "" Then ddlFilterMC.Items.Add(mc)
                        End While
                    End Using
                End Using
                Try : ddlFilterMC.SelectedValue = prevMC : Catch : End Try

            Catch ex As Exception
                ShowErr("Error loading filters: " & ex.Message)
            End Try
        End Using
    End Sub

    ' ─────────────────────────────────────────────
    ' BIND GRID
    ' ─────────────────────────────────────────────
    Private Sub BindGrid()
        Dim lineF = ddlFilterLine.SelectedValue
        Dim stationF = ddlFilterStation.SelectedValue
        Dim mcF = ddlFilterMC.SelectedValue
        Dim search = txtSearch.Text.Trim()

        Dim sql = "SELECT MTMID, LineName, ISNULL(MC,'') AS MC, StationDesc, ProductRef,
                          DMH, DMH_Hours,
                          UpdatedDate, ISNULL(UpdatedBy,'') AS UpdatedBy
                   FROM MasterMTM WHERE 1=1"
        Dim parms As New List(Of SqlParameter)()

        If lineF <> "" Then
            sql &= " AND LineName = @ln"
            parms.Add(New SqlParameter("@ln", lineF))
        End If
        If stationF <> "" Then
            sql &= " AND StationDesc = @st"
            parms.Add(New SqlParameter("@st", stationF))
        End If
        If mcF <> "" Then
            sql &= " AND MC = @mc"
            parms.Add(New SqlParameter("@mc", mcF))
        End If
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
                gvMTM.DataSource = dt
                gvMTM.DataBind()
                lblCount.Text = $"{dt.Rows.Count:N0} rows"
            Catch ex As Exception
                ShowErr("Error loading data: " & ex.Message)
            End Try
        End Using
    End Sub

    ' ─────────────────────────────────────────────
    ' FILTER EVENTS
    ' ─────────────────────────────────────────────
    Protected Sub ApplyFilter(sender As Object, e As EventArgs)
        LoadFilterDDLs()
        BindGrid()
    End Sub

    Protected Sub btnClearFilter_Click(sender As Object, e As EventArgs)
        ddlFilterLine.SelectedIndex = 0
        ddlFilterStation.SelectedIndex = 0
        ddlFilterMC.SelectedIndex = 0
        txtSearch.Text = ""
        LoadFilterDDLs()
        BindGrid()
    End Sub

    ' ─────────────────────────────────────────────
    ' GRIDVIEW ROW COMMAND (Delete)
    ' ─────────────────────────────────────────────
    Protected Sub gvMTM_RowCommand(sender As Object, e As Web.UI.WebControls.GridViewCommandEventArgs)
        If e.CommandName = "DeleteRow" Then
            Dim id = CInt(e.CommandArgument)
            Using conn As New SqlConnection(ConnStr)
                Try
                    conn.Open()
                    Using cmd As New SqlCommand("DELETE FROM MasterMTM WHERE MTMID=@id", conn)
                        cmd.Parameters.AddWithValue("@id", id)
                        cmd.ExecuteNonQuery()
                    End Using
                    SyncMasterStation(conn)
                    ShowOK("Row deleted.")
                    LoadFilterDDLs()
                    BindGrid()
                Catch ex As Exception
                    ShowErr("Delete failed: " & ex.Message)
                End Try
            End Using
        End If
    End Sub

    ' ─────────────────────────────────────────────
    ' MODAL SAVE (Add / Edit)
    ' ─────────────────────────────────────────────
    Protected Sub btnSaveModal_Click(sender As Object, e As EventArgs)
        Dim action = hfAction.Value
        Dim id = CInt(If(hfEditID.Value = "", "0", hfEditID.Value))
        Dim line = hfEditLine.Value.Trim()
        Dim mc = hfEditMC.Value.Trim()
        Dim station = hfEditStation.Value.Trim()
        Dim ref = hfEditRef.Value.Trim()
        Dim dmhStr = hfEditDMH.Value.Trim().Replace(",", ".")
        Dim dmh As Double

        If Not Double.TryParse(dmhStr, System.Globalization.NumberStyles.Any,
                               System.Globalization.CultureInfo.InvariantCulture, dmh) Then
            ShowErr("Invalid DMH value.")
            BindGrid()
            Return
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
                           If(newSt > 0, $" · {newSt} station baru ditambahkan ke MasterStation.", "."))
                Else
                    Using cmd As New SqlCommand(
                        "UPDATE MasterMTM SET LineName=@ln,MC=@mc,StationDesc=@st,ProductRef=@ref," &
                        "DMH=@dmh,UpdatedDate=GETDATE(),UpdatedBy=@by WHERE MTMID=@id", conn)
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
                LoadFilterDDLs()
                BindGrid()
            Catch ex As Exception
                ShowErr("Save failed: " & ex.Message)
                BindGrid()
            End Try
        End Using
    End Sub

    ' ─────────────────────────────────────────────
    ' UPLOAD MTM FILE — UPSERT
    ' Setelah upload:
    '   1. SyncMasterStation  — tambah station baru ke MasterStation
    '   2. UpdateWeeklyUTDMH  — update DMH di WeeklyUT yang masih 0/NULL
    '   3. LoadMissingDMH     — refresh panel indikator (via Page_Load)
    ' ─────────────────────────────────────────────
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

                    Dim ColIdx = Function(names As String()) As Integer
                                     For Each n In names
                                         If m.ContainsKey(n) Then Return m(n)
                                     Next
                                     Return -1
                                 End Function

                    Dim cLine = ColIdx({"Line", "LineName", "Line Name"})
                    Dim cMC = ColIdx({"MC", "Machine", "mc"})
                    Dim cStation = ColIdx({"Station Desc", "StationDesc", "Station desc.", "Station"})
                    Dim cRef = ColIdx({"Ref", "ProductRef", "Product Ref", "Reference"})
                    Dim cDMH = ColIdx({"UT (DMH)", "DMH", "UT(DMH)"})
                    Dim cDMHScd = ColIdx({"UT (scd)", "scd", "Second", "UT(scd)"})

                    If cStation < 0 OrElse cRef < 0 Then
                        ShowErr("Column 'Station Desc' and 'Ref' are required.") : Return
                    End If
                    If cDMH < 0 AndAlso cDMHScd < 0 Then
                        ShowErr("Column 'UT (DMH)' or 'UT (scd)' is required.") : Return
                    End If

                    Dim upsertSql =
                        "MERGE MasterMTM AS tgt " &
                        "USING (SELECT @st AS StationDesc, @ref AS ProductRef) AS src " &
                        "ON tgt.StationDesc = src.StationDesc AND tgt.ProductRef = src.ProductRef " &
                        "WHEN MATCHED THEN " &
                        "    UPDATE SET LineName=@ln, MC=@mc, DMH=@dmh, " &
                        "               UpdatedDate=GETDATE(), UpdatedBy=@by " &
                        "WHEN NOT MATCHED THEN " &
                        "    INSERT (LineName,MC,StationDesc,ProductRef,DMH,UpdatedBy) " &
                        "    VALUES (@ln,@mc,@st,@ref,@dmh,@by);"

                    For r = 2 To ws.Dimension.End.Row
                        Dim stVal = If(cStation > 0, ws.Cells(r, cStation).Value?.ToString().Trim(), "")
                        Dim rfVal = If(cRef > 0, ws.Cells(r, cRef).Value?.ToString().Trim(), "")
                        If String.IsNullOrEmpty(stVal) OrElse String.IsNullOrEmpty(rfVal) Then Continue For

                        Dim dmhVal As Double = 0
                        If cDMH > 0 Then
                            Dim rawDMH = ws.Cells(r, cDMH).Value?.ToString().Replace(",", ".")
                            Double.TryParse(rawDMH,
                                           System.Globalization.NumberStyles.Any,
                                           System.Globalization.CultureInfo.InvariantCulture, dmhVal)
                        End If
                        If dmhVal <= 0 Then Continue For

                        Dim lnVal = If(cLine > 0, ws.Cells(r, cLine).Value?.ToString().Trim(), "")
                        Dim mcVal = If(cMC > 0, ws.Cells(r, cMC).Value?.ToString().Trim(), "")

                        Using cmd As New SqlCommand(upsertSql, conn)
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

                ' 1. Sync MasterStation
                Dim newSt = SyncMasterStation(conn)
                Dim stMsg = If(newSt > 0, $" · {newSt} station baru di MasterStation.", "")

                ' 2. Update WeeklyUT DMH yang masih 0/NULL
                Dim unmatched = UpdateWeeklyUTDMH(conn)
                Dim utMsg = If(unmatched > 0,
                               $" · {unmatched:N0} UT row masih belum match di MTM.",
                               " · Semua WeeklyUT DMH berhasil diupdate.")

                ShowOK($"MTM uploaded: {rows:N0} rows upserted.{stMsg}{utMsg}")
                LoadFilterDDLs()
                BindGrid()

            Catch ex As Exception
                ShowErr("MTM upload failed: " & ex.Message)
            End Try
        End Using
    End Sub

    ' ─────────────────────────────────────────────
    ' MISSING DMH INDICATOR
    ' WeeklyUT rows yang DMH = 0 / NULL,
    ' digroup per StationDesc + ProductID.
    ' ─────────────────────────────────────────────
    Private Sub LoadMissingDMH()
        Dim sql =
            "SELECT u.StationDesc, u.ProductID, " &
            "       COUNT(*)       AS TotalRows, " &
            "       MIN(u.YearNum) AS YearNum, " &
            "       MIN(u.WeekNum) AS WeekNum " &
            "FROM WeeklyUT u " &
            "WHERE (u.DMH IS NULL OR u.DMH = 0) " &
            "GROUP BY u.StationDesc, u.ProductID " &
            "ORDER BY u.StationDesc, u.ProductID"

        Using conn As New SqlConnection(ConnStr)
            Try
                conn.Open()
                Dim dt As New DataTable()
                Using cmd As New SqlCommand(sql, conn)
                    dt.Load(cmd.ExecuteReader())
                End Using
                rptMissing.DataSource = dt
                rptMissing.DataBind()
                pnlMissing.Visible = dt.Rows.Count > 0
                lblMissingCount.Text = $"{dt.Rows.Count:N0} product ref"
            Catch ex As Exception
                pnlMissing.Visible = False
            End Try
        End Using
    End Sub

    ' ─────────────────────────────────────────────
    ' SYNC MASTERSTATION FROM MASTERMTM
    ' ─────────────────────────────────────────────
    Private Function SyncMasterStation(conn As SqlConnection) As Integer
        Using cmd As New SqlCommand("sp_SyncMasterStationFromMTM", conn)
            cmd.CommandType = CommandType.StoredProcedure
            Dim result = cmd.ExecuteScalar()
            Return If(result IsNot Nothing AndAlso result IsNot DBNull.Value, CInt(result), 0)
        End Using
    End Function

    ' ─────────────────────────────────────────────
    ' UPDATE WEEKLYUT DMH FROM MASTERMTM
    ' Update baris WeeklyUT yang DMH = 0 / NULL
    ' menggunakan DMH_Hours dari MasterMTM.
    ' Returns jumlah baris yang masih belum match.
    ' ─────────────────────────────────────────────
    Private Function UpdateWeeklyUTDMH(conn As SqlConnection) As Integer
        Dim updateSql =
            ";WITH MTM_Clean AS (" &
            "  SELECT LTRIM(RTRIM(StationDesc)) AS StationDesc," &
            "         LTRIM(RTRIM(ProductRef))  AS ProductRef," &
            "         MAX(DMH_Hours)            AS DMH_Hours" &
            "  FROM MasterMTM" &
            "  WHERE DMH_Hours IS NOT NULL AND DMH_Hours > 0" &
            "  GROUP BY LTRIM(RTRIM(StationDesc)), LTRIM(RTRIM(ProductRef))" &
            ") " &
            "UPDATE u SET u.DMH = m.DMH_Hours " &
            "FROM WeeklyUT u " &
            "INNER JOIN MTM_Clean m" &
            "    ON LTRIM(RTRIM(u.StationDesc)) = m.StationDesc" &
            "   AND LTRIM(RTRIM(u.ProductID))   = m.ProductRef " &
            "WHERE u.DMH IS NULL OR u.DMH = 0"

        Using cmd As New SqlCommand(updateSql, conn)
            cmd.CommandTimeout = 120
            cmd.ExecuteNonQuery()
        End Using

        Using cmd As New SqlCommand(
            "SELECT COUNT(*) FROM WeeklyUT WHERE DMH IS NULL OR DMH = 0", conn)
            Dim result = cmd.ExecuteScalar()
            Return If(result IsNot Nothing, CInt(result), 0)
        End Using
    End Function

    ' ─────────────────────────────────────────────
    ' HELPERS
    ' ─────────────────────────────────────────────
    Private Sub ShowOK(msg As String)
        lblMsg.Text = "✓  " & msg : lblMsg.CssClass = "status-bar ok" : lblMsg.Visible = True
    End Sub
    Private Sub ShowErr(msg As String)
        lblMsg.Text = "✗  " & msg : lblMsg.CssClass = "status-bar err" : lblMsg.Visible = True
    End Sub

End Class