<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="trial.aspx.vb" Inherits="WebCRUD.trial" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>ISD List</title>
<link href="../../Assets/css/bootstrap.min.css" rel="stylesheet" />
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" />
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet">    

<script>
    function showToast(type, message) {
        if (document.readyState === 'loading') {
            document.addEventListener('DOMContentLoaded', function () {
                displayToast(type, message);
            });
        } else {
            displayToast(type, message);
        }
    }

    function displayToast(type, message) {
        var toastEl = type === 'success' ? document.getElementById('successToast') : document.getElementById('errorToast');
        var messageEl = type === 'success' ? document.getElementById('successMessage') : document.getElementById('errorMessage');

        if (toastEl && messageEl) {
            messageEl.textContent = message;

            if (typeof bootstrap !== 'undefined') {
                var toast = new bootstrap.Toast(toastEl, {
                    autohide: true,
                    delay: 3000
                });
                toast.show();
            } else {
                setTimeout(function () {
                    if (typeof bootstrap !== 'undefined') {
                        var toast = new bootstrap.Toast(toastEl, {
                            autohide: true,
                            delay: 3000
                        });
                        toast.show();
                    }
                }, 100);
            }
        }
    }

    window.showToast = showToast;
</script>
        <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Poppins', sans-serif;
            background: #f8fafc;
            margin: 0;
            padding: 0;
            min-height: 100vh;
        }

        .header-frame {
            width: 100%;
            height: 70px;
            border: none;
            display: block;
        }

        .content-wrapper {
            padding-top: 16px;
            padding-left: 5px;
            padding-right: 5px;
            max-width: 100%;
            margin: 0 auto;
        }

        .breadcrumb-card {
            background: white;
            border-radius: 12px;
            padding: 12px 16px;
            margin-bottom: 12px;
            box-shadow: rgba(0, 0, 0, 0.05) 0px 1px 2px 0px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 16px;
        }

        .breadcrumb-wrapper {
            flex: 1;
        }

        .breadcrumb {
            margin: 0;
            background: transparent;
            padding: 0;
            font-size: 13px;
        }

        .breadcrumb-item + .breadcrumb-item::before {
            content: "›";
            color: #64748b;
            font-size: 16px;
        }

        .breadcrumb-item a {
            color: #10b981;
            text-decoration: none;
            transition: color 0.2s;
        }

        .breadcrumb-item a:hover {
            color: #059669;
        }

        .breadcrumb-item.active {
            color: #0f172a;
            font-weight: 500;
        }

        .breadcrumb-actions {
            display: flex;
            gap: 8px;
            align-items: center;
            flex-shrink: 0;
        }

        .btn-link-action {
            padding: 7px 14px;
            border-radius: 8px;
            border: none;
            cursor: pointer;
            font-weight: 500;
            font-size: 12px;
            transition: all 0.2s ease;
            display: inline-flex;
            align-items: center;
            gap: 6px;
            text-decoration: none;
            white-space: nowrap;
        }

        .btn-link-action:hover {
            transform: translateY(-1px);
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1);
        }

        .btn-link-action.btn-add {
            background: #10b981;
            color: white;
        }

        .btn-link-action.btn-add:hover {
            background: #059669;
        }

        .btn-link-action.btn-edit-base {
            background: #0f172a;
            color: white;
        }

        .btn-link-action.btn-edit-base:hover {
            background: #1e293b;
        }

        .btn {
            padding: 8px 18px;
            border-radius: 8px;
            border: none;
            cursor: pointer;
            font-weight: 500;
            font-size: 13px;
            transition: all 0.2s ease;
            display: inline-flex;
            align-items: center;
            gap: 6px;
        }

        .btn:hover {
            transform: translateY(-1px);
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1);
        }

        .btn-primary {
            background: #0f172a;
            color: white;
        }

        .btn-primary:hover {
            background: #1e293b;
        }

        .btn-success {
            background: #10b981;
            color: white;
        }

        .btn-success:hover {
            background: #059669;
        }

        .btn-secondary {
            background: #64748b;
            color: white;
        }

        .btn-secondary:hover {
            background: #475569;
        }

        .btn-danger {
            background: #ef4444;
            color: white;
        }

        .btn-danger:hover {
            background: #dc2626;
        }

        .btn-warning {
            background: #f59e0b;
            color: white;
        }

        .btn-warning:hover {
            background: #d97706;
        }

        .accordion-card {
            background: white;
            border-radius: 12px;
            overflow: hidden;
            box-shadow: rgba(0, 0, 0, 0.05) 0px 1px 2px 0px;
            margin-bottom: 16px;
        }

        .accordion-flush .accordion-item {
            border: none;
            background: transparent;
        }

        .accordion-flush .accordion-button {
            background: linear-gradient(135deg, #f0fdf4 0%, #dcfce7 100%);
            color: #0f172a;
            font-weight: 600;
            font-size: 14px;
            padding: 14px 20px;
            border: none;
            border-radius: 0;
            box-shadow: none;
            position: relative;
        }

        .accordion-flush .accordion-button::before {
            content: '';
            position: absolute;
            left: 0;
            top: 0;
            height: 100%;
            width: 4px;
        }

        .accordion-flush .accordion-button:not(.collapsed) {
            background: linear-gradient(135deg, #dcfce7 0%, #bbf7d0 100%);
            color: #0f172a;
        }

        .accordion-flush .accordion-button:focus {
            box-shadow: none;
            border: none;
        }

        .accordion-flush .accordion-button::after {
            background-image: url("data:image/svg+xml,%3csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 16 16' fill='%2310b981'%3e%3cpath fill-rule='evenodd' d='M1.646 4.646a.5.5 0 0 1 .708 0L8 10.293l5.646-5.647a.5.5 0 0 1 .708.708l-6 6a.5.5 0 0 1-.708 0l-6-6a.5.5 0 0 1 0-.708z'/%3e%3c/svg%3e");
            width: 1.25rem;
            height: 1.25rem;
        }

        .accordion-icon {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            width: 28px;
            height: 28px;
            background: #10b981;
            border-radius: 6px;
            color: white;
            font-size: 14px;
            margin-right: 10px;
        }

        .accordion-body {
            padding: 16px 20px;
            font-size: 12px;
            color: #475569;
            line-height: 1.6;
            background: white;
        }

        .instruction-list {
            margin: 8px 0 0 0;
            padding-left: 18px;
        }

        .instruction-list li {
            margin-bottom: 8px;
        }

        .badge-info {
            background: #10b981;
            color: white;
            padding: 2px 8px;
            border-radius: 4px;
            font-size: 11px;
            font-weight: 500;
            margin-right: 6px;
        }

        .timeline-container {
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 12px;
            margin-bottom: 16px;
            background: white;
            border-radius: 12px;
            padding: 16px 24px;
            box-shadow: rgba(0, 0, 0, 0.05) 0px 1px 2px 0px;
        }

        .timeline-step {
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .step-circle {
            width: 36px;
            height: 36px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-weight: 600;
            font-size: 14px;
            transition: all 0.3s ease;
        }

        .step-circle.active {
            background: #0f172a;
            color: white;
        }

        .step-circle.inactive {
            background: #e2e8f0;
            color: #94a3b8;
        }

        .step-line {
            width: 60px;
            height: 2px;
            background: #e2e8f0;
            transition: all 0.3s ease;
        }

        .step-line.active {
            background: #0f172a;
        }

        .step-label {
            font-size: 14px;
            font-weight: 500;
            color: #64748b;
            transition: all 0.3s ease;
        }

        .step-label.active {
            color: #0f172a;
            font-weight: 600;
        }

        .content-wrapper {
            padding-top: 16px;
            padding-left: 5px;
            padding-right: 5px;
            max-width: 100%;
            margin: 0 auto;
        }

        .content-card {
            background: white;
            border-radius: 12px;
            padding: 16px;
            box-shadow: rgba(0, 0, 0, 0.05) 0px 1px 2px 0px;
            margin-bottom: 12px;
        }

        .content-card-title {
            font-size: 15px;
            font-weight: 600;
            color: #0f172a;
            margin-bottom: 12px;
            display: flex;
            align-items: center;
            gap: 8px;
        }

        .content-card-title i {
            color: #10b981;
            font-size: 16px;
        }

        .form-section {
            display: flex;
            gap: 12px;
            align-items: end;
            margin-bottom: 12px;
            flex-wrap: wrap;
        }

        .form-group {
            flex: 1;
            min-width: 180px;
        }

        .form-group label {
            display: block;
            margin-bottom: 6px;
            font-weight: 500;
            color: #475569;
            font-size: 13px;
        }

        .form-control {
            width: 100%;
            padding: 8px 12px;
            border: 1px solid #e2e8f0;
            border-radius: 8px;
            font-size: 13px;
            background: white;
            transition: all 0.2s ease;
            color: #0f172a;
        }

        .form-control:focus {
            outline: none;
            border-color: #10b981;
            box-shadow: 0 0 0 3px rgba(16, 185, 129, 0.1);
        }

        .form-control, .form-select {
            width: 100%;
            padding: 8px 12px;
            border: 1px solid #e2e8f0;
            border-radius: 8px;
            font-size: 13px;
            background: white;
            transition: all 0.2s ease;
            color: #0f172a;
        }

        .form-control:focus, .form-select:focus {
            outline: none;
            border-color: #10b981;
            box-shadow: 0 0 0 3px rgba(16, 185, 129, 0.1);
        }

        .filter-section {
            display: flex;
            gap: 12px;
            align-items: end;
            margin-bottom: 12px;
            flex-wrap: wrap;
        }

        .filter-group {
            flex: 1;
            min-width: 180px;
        }

        .filter-group label {
            display: block;
            margin-bottom: 6px;
            font-weight: 500;
            color: #475569;
            font-size: 13px;
        }

        .gridview-container {
            overflow-x: auto;
            border-radius: 12px;
            border: 1px solid #e2e8f0;
            background: white;
            box-shadow: 0 1px 3px rgba(0, 0, 0, 0.05);
        }

        .gridview-container .table {
            margin-bottom: 0;
            font-size: 12px;
        }

        .gridview-container .table thead th {
            background: linear-gradient(135deg, #f8fafc 0%, #f1f5f9 100%);
            color: #475569;
            font-weight: 600;
            border-bottom: 2px solid #e2e8f0;
            white-space: nowrap;
            font-size: 12px;
            padding: 12px 10px;
            vertical-align: middle;
            position: sticky;
            top: 0;
            z-index: 10;
        }

        .gridview-container .table tbody td {
            padding: 10px;
            vertical-align: middle;
            color: #1e293b;
            border-color: #f1f5f9;
        }

        .gridview-container .table-striped tbody tr:nth-of-type(odd) {
            background-color: #f8fafc;
        }

        .gridview-container .table-hover tbody tr:hover {
            background-color: #f0f9ff;
            transition: background-color 0.2s ease;
        }

        .gridview-container input[type="text"],
        .gridview-container input[type="password"] {
            width: 100%;
            padding: 6px 10px;
            border: 1px solid #e2e8f0;
            border-radius: 6px;
            font-size: 12px;
            transition: all 0.2s;
            background: white;
        }

        .gridview-container input[type="text"]:focus,
        .gridview-container input[type="password"]:focus {
            outline: none;
            border-color: #10b981;
            box-shadow: 0 0 0 3px rgba(16, 185, 129, 0.1);
            background: #f0fdf4;
        }

        .action-buttons {
            display: flex;
            gap: 4px;
            flex-wrap: wrap;
        }

        .toast-container {
            position: fixed;
            top: 90px;
            right: 20px;
            z-index: 9999;
        }

        .toast {
            min-width: 300px;
            border: none;
            border-radius: 10px;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.15);
        }

        .toast-success {
            background: white;
            border-left: 4px solid #10b981;
        }

        .toast-error {
            background: white;
            border-left: 4px solid #ef4444;
        }

        .toast-header {
            border-bottom: 1px solid #f1f5f9;
            padding: 10px 12px;
        }

        .toast-body {
            padding: 10px 12px;
            font-size: 13px;
        }

        .modal{
            background-color:rgba(45, 45, 45, 0.25);
            backdrop-filter: blur(2px);
            -webkit-backdrop-filter: blur(2px);
            opacity:0;
            position:fixed;
            top:0;
            left:0;
            right:0;
            bottom:0;
            transition:all 0.3s ease-in-out;
            z-index:-1;
            display:flex;
            align-items:center;
            justify-content:center;
        }
        .modal.open{
            opacity:1;
            z-index:999;
        }
        .modal-inner{
            background-color:#fff;
            border-radius:15px;
            box-shadow: 0 1px 4px rgba(0,0,0,0.3);
            padding:15px 25px;
            
        }


        @media (max-width: 768px) {
            .content-wrapper {
                padding: 12px;
            }

            .form-section {
                flex-direction: column;
            }

            .form-group {
                width: 100%;
            }
        }
</style>
</head>
<body>
    <form id="form1" runat="server">
        
    <!-- Wajib ada ScriptManager untuk RegisterStartupScript / UpdatePanel -->
    <asp:ScriptManager ID="ScriptManager1" runat="server" />

    <!-- Tombol buka modal (contoh) -->
    <a> javascript:void(0)+ Add New ISD</a>

    <!-- Flag state modal: 1=open, 0=closed -->
    <asp:HiddenField ID="hfModalOpen" runat="server" Value="0" />

    <!-- Modal -->
    <div id="modal" runat="server" class="modal">
        <div class="content-card modal-inner">
            <h2 class="content-card-title"><i class="fas fa-screwdriver"></i> Add New ISD</h2>

            <!-- Bungkus isi modal dengan UpdatePanel agar postback dari DDL tidak menutup modal -->
            <asp:UpdatePanel ID="upModal" runat="server" UpdateMode="Conditional" ChildrenAsTriggers="true">
                <ContentTemplate>

                    <!-- Baris 1: Cascading Floor → Line → Station Code -->
                    <div class="filter-section">

                        <div id="divAddFloor" runat="server" class="filter-group">
                            <label>Floor</label>
                            <asp:DropDownList ID="ddlAddFloor" runat="server"
                                CssClass="form-select"
                                AutoPostBack="true"
                                AppendDataBoundItems="true"
                                OnSelectedIndexChanged="ddlAddFloor_SelectedIndexChanged">
                                <asp:ListItem Value="">-- Select Floor --</asp:ListItem>
                            </asp:DropDownList>
                            <asp:RequiredFieldValidator ID="rfvAddFloor" runat="server"
                                ControlToValidate="ddlAddFloor" InitialValue=""
                                ValidationGroup="AddISD"
                                ErrorMessage="Floor wajib dipilih." CssClass="text-danger" Display="Dynamic" />
                        </div>

                        <div id="divAddLine" runat="server" class="filter-group">
                            <label>Line</label>
                            <asp:DropDownList ID="ddlAddLine" runat="server"
                                CssClass="form-select"
                                Enabled="false"
                                AutoPostBack="true"
                                AppendDataBoundItems="true"
                                OnSelectedIndexChanged="ddlAddLine_SelectedIndexChanged">
                                <asp:ListItem Value="">-- Select Line --</asp:ListItem>
                            </asp:DropDownList>
                            <asp:RequiredFieldValidator ID="rfvAddLine" runat="server"
                                ControlToValidate="ddlAddLine" InitialValue=""
                                ValidationGroup="AddISD"
                                ErrorMessage="Line wajib dipilih." CssClass="text-danger" Display="Dynamic" />
                        </div>

                        <div id="divAddStationCode" runat="server" class="filter-group">
                            <label>Station Code</label>
                            <asp:DropDownList ID="ddlAddStationCode" runat="server"
                                CssClass="form-select"
                                Enabled="false"
                                AppendDataBoundItems="true">
                                <asp:ListItem Value="">-- Select Station Code --</asp:ListItem>
                            </asp:DropDownList>
                            <asp:RequiredFieldValidator ID="rfvAddStationCode" runat="server"
                                ControlToValidate="ddlAddStationCode" InitialValue=""
                                ValidationGroup="AddISD"
                                ErrorMessage="Station Code wajib dipilih." CssClass="text-danger" Display="Dynamic" />
                        </div>

                    </div>

                    <!-- Baris 2: Brand, Model, Controller, Serial Number -->
                    <div class="row">
                        <div class="col">
                            <label>Brand</label>
                            <asp:TextBox ID="txtBrand" runat="server" CssClass="form-control" />
                            <asp:RequiredFieldValidator ID="rfvBrand" runat="server"
                                ControlToValidate="txtBrand" ValidationGroup="AddISD"
                                ErrorMessage="Brand wajib diisi." CssClass="text-danger" Display="Dynamic" />
                        </div>

                        <div class="col">
                            <label>Model</label>
                            <asp:TextBox ID="txtModel" runat="server" CssClass="form-control" />
                            <asp:RequiredFieldValidator ID="rfvModel" runat="server"
                                ControlToValidate="txtModel" ValidationGroup="AddISD"
                                ErrorMessage="Model wajib diisi." CssClass="text-danger" Display="Dynamic" />
                        </div>

                        <div class="col">
                            <label>Controller</label>
                            <asp:TextBox ID="txtController" runat="server" CssClass="form-control" />
                            <asp:RequiredFieldValidator ID="rfvController" runat="server"
                                ControlToValidate="txtController" ValidationGroup="AddISD"
                                ErrorMessage="Controller wajib diisi." CssClass="text-danger" Display="Dynamic" />
                        </div>

                        <div class="col">
                            <label>Serial Number</label>
                            <asp:TextBox ID="txtSerialNumber" runat="server" CssClass="form-control" />
                            <asp:RequiredFieldValidator ID="rfvSerial" runat="server"
                                ControlToValidate="txtSerialNumber" ValidationGroup="AddISD"
                                ErrorMessage="Serial Number wajib diisi." CssClass="text-danger" Display="Dynamic" />
                        </div>
                    </div>

                    <!-- Baris 3: Last Calibration (opsional), Due Calibration (wajib), Status -->
                    <div class="row">
                        <div class="col">
                            <label>Last Calibration (opsional)</label>
                            <asp:TextBox ID="txtLastCalibration" runat="server" CssClass="form-control" placeholder="mm/dd/yyyy" />
                            <asp:CompareValidator ID="cvLastDate" runat="server"
                                ControlToValidate="txtLastCalibration" Operator="DataTypeCheck" Type="Date"
                                ValidationGroup="AddISD"
                                ErrorMessage="Format tanggal Last Calibration tidak valid." CssClass="text-danger" Display="Dynamic" />
                        </div>

                        <div class="col">
                            <label>Due Calibration</label>
                            <asp:TextBox ID="txtDueCalibration" runat="server" CssClass="form-control" placeholder="mm/dd/yyyy" />
                            <asp:RequiredFieldValidator ID="rfvDue" runat="server"
                                ControlToValidate="txtDueCalibration" ValidationGroup="AddISD"
                                ErrorMessage="Due Calibration wajib diisi." CssClass="text-danger" Display="Dynamic" />
                            <asp:CompareValidator ID="cvDueDate" runat="server"
                                ControlToValidate="txtDueCalibration" Operator="DataTypeCheck" Type="Date"
                                ValidationGroup="AddISD"
                                ErrorMessage="Format tanggal Due Calibration tidak valid." CssClass="text-danger" Display="Dynamic" />
                        </div>

                        <div class="col">
                            <label>Status</label>
                            <asp:DropDownList ID="ddlStatus" runat="server" CssClass="form-select">
                                <asp:ListItem Value="">-- Select Status --</asp:ListItem>
                                <asp:ListItem Value="OK">OK</asp:ListItem>
                                <asp:ListItem Value="NG">NG</asp:ListItem>
                            </asp:DropDownList>
                            <asp:RequiredFieldValidator ID="rfvStatus" runat="server"
                                ControlToValidate="ddlStatus" InitialValue=""
                                ValidationGroup="AddISD"
                                ErrorMessage="Status wajib dipilih." CssClass="text-danger" Display="Dynamic" />
                        </div>
                    </div>

                    <!-- Tombol -->
                    <div class="row mt-3">
                        <div class="col">
                            <asp:Button ID="btnAdd" runat="server" Text="Add" CssClass="btn btn-success"
                                ValidationGroup="AddISD"
                                OnClick="btnAdd_Click" UseSubmitBehavior="true" />
                            <!-- Cancel: clear semua input & tutup modal (tanpa postback) -->
                            <button id="closeModal" type="button" class="btn btn-danger">Cancel</button>
                        </div>
                    </div>

                    <!-- Summary validasi -->
                    <asp:ValidationSummary ID="vsSummary" runat="server" ValidationGroup="AddISD"
                        CssClass="text-danger mt-2" HeaderText="Periksa input berikut:" />

                </ContentTemplate>
            </asp:UpdatePanel>

        </div>
    </div>

    <!-- Grid list (opsional): untuk refresh setelah add -->
    <asp:GridView ID="gvISD" runat="server" AutoGenerateColumns="True" CssClass="table table-striped"></asp:GridView>


    </form>

    
    <!-- Open/Close modal + Clear form -->
    <script>
      const modal   = document.getElementById('modal');
      const openBtn = document.getElementById('openModal');
      const closeBtn= document.getElementById('closeModal');
      const hf      = document.getElementById('<%= hfModalOpen.ClientID %>');

      function clearModalForm() {
        // Kosongkan semua input/select di dalam modal
        const inputs = modal.querySelectorAll('input[type="text"], input[type="date"], input[type="number"], textarea');
        inputs.forEach(i => i.value = '');
        const selects = modal.querySelectorAll('select');
        selects.forEach(s => s.selectedIndex = 0);

        // Hapus error text jika ada
        const errs = modal.querySelectorAll('.text-danger');
        errs.forEach(e => e.textContent = '');

        // Disable Line & Station Code sampai Floor dipilih ulang
        const ddlLine = document.getElementById('ddlAddLine');
        const ddlStation = document.getElementById('ddlAddStationCode');
        if (ddlLine) { ddlLine.innerHTML = '<option value="">-- Select Line --</option>'; ddlLine.disabled = true; }
        if (ddlStation) { ddlStation.innerHTML = '<option value="">-- Select Station Code --</option>'; ddlStation.disabled = true; }

        // Flag closed & close modal
        if (hf) hf.value = '0';
        modal.classList.remove('open');
      }

      if (openBtn) {
        openBtn.addEventListener('click', (e) => {
          e.preventDefault();
          modal.classList.add('open');
          hf.value = '1';
        });
      }

      closeBtn.addEventListener('click', (e) => {
        e.preventDefault();
        clearModalForm();   // bersihkan dan tutup
      });
    </script>

    <script>
        const modal = document.getElementById('modal');
        const closeModal = document.getElementById("btnCancel")
        const hf = document.getElementById('<%= hfModalOpen.ClientID %>');
        document.getElementById('openModal').addEventListener('click', () => { modal.classList.add('open'); hf.value = '1'; });
        document.getElementById('closeModal').addEventListener('click', () => { modal.classList.remove('open'); hf.value = '0'; });
    </script>

</body>
</html>
