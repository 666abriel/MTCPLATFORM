Imports System.Data.SqlClient

Partial Public Class ProductionDash
    Inherits System.Web.UI.Page

    Private ReadOnly connStr As String = "Server=10.155.128.50;Database=DBRecord;User=automation;Password=Pass1234;TrustServerCertificate=True;"

    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load
        If Not IsPostBack Then
            txtDateFrom.Text = DateTime.Today.ToString("yyyy-MM-dd")
            txtDateTo.Text = DateTime.Today.ToString("yyyy-MM-dd")
        End If
    End Sub

    Protected Sub btnLoad_Click(sender As Object, e As EventArgs)
        Dim dtFrom As DateTime, dtTo As DateTime
        If Not DateTime.TryParse(txtDateFrom.Text, dtFrom) OrElse Not DateTime.TryParse(txtDateTo.Text, dtTo) Then
            ShowError("Format tanggal tidak valid.")
            Exit Sub
        End If
        dtTo = dtTo.Date.AddDays(1).AddSeconds(-1) ' inklusif akhir hari

        Dim stations = GetStationList(ddlLine.SelectedValue) ' List(Of (StationNumber As String, StationDesc As String))

        Dim itac As New iTAC()
        If Not itac.ITAC_Init() Then
            ShowError("iTAC init gagal: " & itac.LastErrorMessage)
            Exit Sub
        End If

        Dim allRows As New List(Of iTAC.ProductQtyRecord)()
        Dim errors As New List(Of String)()

        SyncLock ItacLock
            For Each st In stations
                itac.Station_Number = st.StationNumber
                If Not itac.ITAC_Station_Login() Then
                    errors.Add(st.StationNumber & ": login gagal - " & itac.LastErrorMessage)
                    Continue For
                End If

                Dim recs As List(Of iTAC.ProductQtyRecord) = Nothing
                If itac.GET_ProductQuantity(st.StationNumber, dtFrom, dtTo, recs) Then
                    allRows.AddRange(recs)
                Else
                    errors.Add(st.StationNumber & ": " & itac.LastErrorMessage)
                End If

                itac.ITAC_Logout()
            Next
        End SyncLock

        itac.ITAC_Shutdown()

        BindResult(allRows, errors)
    End Sub

    Private Shared ReadOnly ItacLock As New Object()

    Private Function GetStationList(lineFilter As String) As List(Of (StationNumber As String, StationDesc As String))
        Dim list As New List(Of (String, String))()
        Using conn As New SqlConnection(connStr)
            conn.Open()
            Dim sql = "SELECT StationNumber, StationDesc FROM MasterStation WHERE (@ln = '' OR LineName = @ln)"
            Using cmd As New SqlCommand(sql, conn)
                cmd.Parameters.AddWithValue("@ln", If(lineFilter, ""))
                Using dr = cmd.ExecuteReader()
                    While dr.Read()
                        list.Add((dr("StationNumber").ToString(), dr("StationDesc").ToString()))
                    End While
                End Using
            End Using
        End Using
        Return list
    End Function

    Private Sub BindResult(rows As List(Of iTAC.ProductQtyRecord), errors As List(Of String))
        Dim totalPass = rows.Sum(Function(r) r.QtyPass)
        Dim totalFail = rows.Sum(Function(r) r.QtyFail)
        Dim totalProduced = totalPass + totalFail
        Dim fpy = If(totalProduced > 0, totalPass / totalProduced * 100, 0)

        litTotalProduced.Text = totalProduced.ToString("N0")
        litFPY.Text = fpy.ToString("F1") & "%"
        litTotalPass.Text = totalPass.ToString("N0")
        litTotalFail.Text = totalFail.ToString("N0")

        gvStation.DataSource = rows
        gvStation.DataBind()

        pnlError.Visible = errors.Count > 0
        litErrors.Text = String.Join("<br/>", errors)
    End Sub

    Private Sub ShowError(msg As String)
        pnlError.Visible = True
        litErrors.Text = msg
    End Sub

End Class