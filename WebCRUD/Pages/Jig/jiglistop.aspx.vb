Imports System.Data
Imports System.Data.SqlClient
Imports System.Configuration

Public Class jiglistop
    Inherits System.Web.UI.Page
    Dim connStr As String = "Server=10.155.128.50; Database=DB_Drive1; User=automation; Password=Pass1234; TrustServerCertificate=True"

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("Username") Is Nothing Then
            Response.Redirect("~/Pages/Auth/login.aspx")
            Return
        End If

        If Not IsPostBack Then

            ' --- PAGES ---
            SetStep("")

        End If

    End Sub


#Region "SELECTION"

    Private Sub SetStep(stepb As String)
        pnlCheckIn.Visible = (stepb = "checkin")
        pnlCheckOut.Visible = (stepb = "checkout")

        'pnlCheckIn.Update()
        'pnlCheckOut.Update()

        ' reset class
        btnStepCheckIn.CssClass = "step-btn inactive"
        btnStepCheckOut.CssClass = "step-btn inactive"

        If stepb = "checkin" Then btnStepCheckIn.CssClass = "step-btn active"
        If stepb = "checkout" Then btnStepCheckIn.CssClass = "step-btn active"

    End Sub

    Protected Sub btnStepCheckIn_Click(sender As Object, e As EventArgs)
        SetStep("checkin")
    End Sub

    Protected Sub btnStepCheckOut_Click(sender As Object, e As EventArgs)
        SetStep("checkout")
    End Sub

#End Region

#Region "CHECK IN OP"
    Protected Sub btnSubmitJigCheckIn_Click(sender As Object, e As EventArgs)
        Dim jn As String = txtJigCheckIn.Text.Trim()
        Dim opName As String = TryCast(Session("Username"), String)
        If String.IsNullOrWhiteSpace(opName) Then opName = "OP-USER"

        If String.IsNullOrWhiteSpace(jn) Then
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastErr",
        "showToast('error','Please input Jig Number');", True)
            Exit Sub
        End If

        Try
            Using con As New SqlConnection(connStr)
                con.Open()
                Using tr As SqlTransaction = con.BeginTransaction()

                    '=== 1) AMBIL ROW TERAKHIR UNTUK JIG TERSEBUT ===
                    Dim lastFlowId As Guid = Nothing
                    Dim checkoutOP As DateTime? = Nothing
                    Dim checkinMTC As DateTime? = Nothing
                    Dim checkoutMTC As DateTime? = Nothing
                    Dim checkinOP As DateTime? = Nothing

                    Using cmd As New SqlCommand("
                SELECT TOP 1 flow_id,
                       checkout_op,
                       checkin_mtc,
                       checkout_mtc,
                       checkin_op
                FROM dbo.tbl_JigHistory
                WHERE LTRIM(RTRIM(jig_number)) = @jn
                ORDER BY history_id DESC
            ", con, tr)
                        cmd.Parameters.Add("@jn", SqlDbType.NVarChar).Value = jn

                        Using rd = cmd.ExecuteReader()
                            If rd.Read() Then
                                lastFlowId = Guid.Parse(rd("flow_id").ToString())
                                If Not IsDBNull(rd("checkout_op")) Then checkoutOP = Convert.ToDateTime(rd("checkout_op"))
                                If Not IsDBNull(rd("checkin_mtc")) Then checkinMTC = Convert.ToDateTime(rd("checkin_mtc"))
                                If Not IsDBNull(rd("checkout_mtc")) Then checkoutMTC = Convert.ToDateTime(rd("checkout_mtc"))
                                If Not IsDBNull(rd("checkin_op")) Then checkinOP = Convert.ToDateTime(rd("checkin_op"))
                            Else
                                ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastNoFlow",
                            "showToast('error','No active flow. Start with Checkout OP.');", True)
                                tr.Rollback()
                                Exit Sub
                            End If
                        End Using
                    End Using

                    '=== 2) INTERLOCK WAJIB (ANTI LANGKAH LONCAT) ===
                    If checkoutOP Is Nothing Then
                        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastErr1",
                    "showToast('error','Flow not started. Do Checkout OP first.');", True)
                        tr.Rollback()
                        Exit Sub
                    End If

                    If checkinMTC Is Nothing Then
                        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastErr2",
                    "showToast('error','Please do Checkin MTC first.');", True)
                        tr.Rollback()
                        Exit Sub
                    End If

                    If checkoutMTC Is Nothing Then
                        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastErr3",
                    "showToast('error','Please do Checkout MTC first.');", True)
                        tr.Rollback()
                        Exit Sub
                    End If

                    If checkinOP IsNot Nothing Then
                        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastAlready",
                    "showToast('error','Already Checkin OP. Flow already closed.');", True)
                        tr.Rollback()
                        Exit Sub
                    End If

                    '=== 3) Hitung Aging MTC → OP ===
                    Dim ts As TimeSpan = DateTime.Now - checkoutMTC.Value
                    Dim agingText As String = FormatAging(ts)

                    '=== 4) UPDATE ROW HISTORY (FLOW CLOSE) ===
                    Using cmdUpd As New SqlCommand("
                UPDATE dbo.tbl_JigHistory
                SET 
                    checkin_op = GETDATE(),
                    checkin_opname = @opname,
                    aging_mtc_to_op = @aging
                WHERE flow_id = @flow_id
            ", con, tr)
                        cmdUpd.Parameters.Add("@opname", SqlDbType.NVarChar).Value = opName
                        cmdUpd.Parameters.Add("@aging", SqlDbType.NVarChar).Value = agingText
                        cmdUpd.Parameters.Add("@flow_id", SqlDbType.UniqueIdentifier).Value = lastFlowId
                        cmdUpd.ExecuteNonQuery()
                    End Using

                    '=== 5) UPDATE STATUS JIG (SELESAI → OK) ===
                    Using cmdStat As New SqlCommand("
                        UPDATE dbo.tbl_JigList
                        SET jig_status = 'OK',
                            current_location = 'Production Line'
                        WHERE LTRIM(RTRIM(jig_number)) = @jn
                    ", con, tr)
                        cmdStat.Parameters.Add("@jn", SqlDbType.NVarChar).Value = jn
                        cmdStat.ExecuteNonQuery()
                    End Using

                    tr.Commit()
                End Using
            End Using

            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastOK",
        "showToast('success','Checkin OP done. Flow completed.');", True)
            txtJigCheckIn.Text = ""

        Catch ex As Exception
            ScriptManager.RegisterStartupScript(Me, Me.GetType(),
        "toastErr2", $"showToast('error','{ex.Message.Replace("'", "")}');", True)
        End Try
    End Sub

#End Region

#Region "CHECK OUT OP"
    Protected Sub btnSubmitJigCheckOut_Click(sender As Object, e As EventArgs)
        Dim jn As String = txtJigCheckOut.Text.Trim()
        Dim opName As String = TryCast(Session("Username"), String)
        If String.IsNullOrWhiteSpace(opName) Then opName = "OP-USER"

        If String.IsNullOrWhiteSpace(jn) Then
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastErr",
        "showToast('error','Please input Jig Number');", True)
            Exit Sub
        End If

        Try
            Using con As New SqlConnection(connStr)
                con.Open()
                Using tr As SqlTransaction = con.BeginTransaction()

                    '=== 1) CEK APAKAH ADA FLOW YANG BELUM SELESAI ===
                    Dim lastId As Object = Nothing
                    Using cmdCheck As New SqlCommand("
                    SELECT TOP 1 history_id, checkin_op
                    FROM tbl_JigHistory
                    WHERE jig_number = @jn
                    ORDER BY history_id DESC
                ", con, tr)
                        cmdCheck.Parameters.Add("@jn", SqlDbType.NVarChar).Value = jn

                        Using rd = cmdCheck.ExecuteReader()
                            If rd.Read() Then
                                Dim isFinished As Boolean = Not IsDBNull(rd("checkin_op"))
                                If Not isFinished Then
                                    ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastFlow",
                                "showToast('error','Previous flow is not finished. Please complete Checkin OP first!');", True)
                                    tr.Rollback()
                                    Exit Sub
                                End If
                            End If
                        End Using
                    End Using

                    '=== 2) INSERT ROW BARU (MULAI FLOW BARU) ===
                    Using cmdIns As New SqlCommand("
                    INSERT INTO tbl_JigHistory (jig_number, checkout_op, checkout_opname)
                    VALUES (@jn, GETDATE(), @opname)
                ", con, tr)
                        cmdIns.Parameters.Add("@jn", SqlDbType.NVarChar).Value = jn
                        cmdIns.Parameters.Add("@opname", SqlDbType.NVarChar).Value = opName
                        cmdIns.ExecuteNonQuery()
                    End Using

                    '=== 3) UPDATE tbl_JigList → STATUS NG ===
                    Using cmdUpd As New SqlCommand("
                    UPDATE tbl_JigList
                    SET jig_status = 'NG',
                        current_location = 'Transit PRD to MTC'
                    WHERE jig_number = @jn
                ", con, tr)
                        cmdUpd.Parameters.Add("@jn", SqlDbType.NVarChar).Value = jn
                        cmdUpd.ExecuteNonQuery()
                    End Using

                    tr.Commit()
                End Using
            End Using

            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastOK",
        "showToast('success','Checkout OP OK & Flow Started');", True)
            txtJigCheckOut.Text = ""

        Catch ex As Exception
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "toastErr2",
        $"showToast('error','{ex.Message.Replace("'", "")}');", True)
        End Try
    End Sub

#End Region

#Region "HELPER CHECKIN CHECKOUT"

    Private Function FormatAging(ts As TimeSpan) As String
        Return $"{ts.Days}d {ts.Hours}h {ts.Minutes}m {ts.Seconds}s"
    End Function

    Private Sub ClearAndFocusJigInput()
        txtJigCheckOut.Text = ""
        txtJigCheckIn.Text = ""

        Dim js As String = "try{var el=document.getElementById('" & txtJigCheckOut.ClientID & "'); if(el){ el.value=''; el.focus(); }}catch(e){}"
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "clearTxtJig", js, True)
    End Sub

#End Region

End Class

