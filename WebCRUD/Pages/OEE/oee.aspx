<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="oee.aspx.vb" Inherits="WebCRUD.oee" %>
<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>OEE Dashboard</title>

    <!-- Bootstrap & Fonts -->
    <link href="../../Assets/css/bootstrap.min.css" rel="stylesheet" />
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" />
    <link rel="preconnect" href="https://fonts.googleapis.com" />
    <link rel="preconnect" href="https://fonts.gstatic.com" />
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&amp;display=swap" rel="stylesheet" />
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons/font/bootstrap-icons.css"/>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js" />

    <style>
        * {margin: 0; padding: 0; box-sizing: border-box;}
        body {font-family: 'Poppins', sans-serif; background: #f8fafc; margin: 0; padding: 0; min-height: 100vh;}
        form {margin: 0 !important; padding: 0 !important; border: none !important;}
        .header-frame {width: 100%; border: none; display: block; margin: 0; padding: 0; vertical-align: top; line-height: 0; height: 140px;}
        .container {margin: 0 !important; padding: 0 !important;}
        .content-wrapper { padding: 16px 5px 0; max-width: 100%; margin: 0 auto; }
        .breadcrumb-card { background: #fff; border-radius: 12px; padding: 12px 16px; margin-bottom: 12px; box-shadow: rgba(0,0,0,.05) 0 1px 2px; display: flex; align-items: center; justify-content: space-between; gap: 16px; }
        .breadcrumb { margin: 0; background: transparent; padding: 0; font-size: 13px; }
        .breadcrumb-item + .breadcrumb-item::before { content: "›"; color: #64748b; font-size: 16px; }
        .breadcrumb-item a { color: #10b981; text-decoration: none; }
        .breadcrumb-item a:hover { color: #059669; }
        .breadcrumb-item.active { color: #0f172a; font-weight: 500; }
        .breadcrumb-actions { display: flex; gap: 8px; align-items: center; flex-shrink: 0; }
        .btn-link-action { padding: 7px 14px; border-radius: 8px; border: none; cursor: pointer; font-weight: 500; font-size: 12px; display: inline-flex; align-items: center; gap: 6px; text-decoration: none; white-space: nowrap; }
        .btn-link-action:hover { transform: translateY(-1px); box-shadow: 0 4px 12px rgba(0,0,0,.1); }
        .btn-link-action.btn-add { background: #10b981; color: #fff; }
        .btn-link-action.btn-add:hover { background: #059669; }
        .accordion-card { background: #fff; border-radius: 12px; overflow: hidden; box-shadow: rgba(0,0,0,.05) 0 1px 2px; margin-bottom: 16px; }

        .accordion-flush .accordion-item { border: none; background: transparent; }
        .accordion-flush .accordion-button { background: linear-gradient(135deg, #f0fdf4 0%, #dcfce7 100%); color: #0f172a; font-weight: 600; font-size: 14px; padding: 14px 20px; border: none; border-radius: 0; box-shadow: none; position: relative; }
        .accordion-flush .accordion-button:not(.collapsed) { background: linear-gradient(135deg, #dcfce7 0%, #bbf7d0 100%); color: #0f172a; }
        .accordion-flush .accordion-button:focus { box-shadow: none; border: none; }
        .accordion-icon { display: inline-flex; align-items: center; justify-content: center; width: 28px; height: 28px; background: #10b981; border-radius: 6px; color: white; font-size: 14px; margin-right: 10px; }
        .accordion-body { padding: 16px 20px; font-size: 12px; color: #475569; line-height: 1.6; background: white; }
        .instruction-list { margin: 8px 0 0 0; padding-left: 18px; }
        .instruction-list li { margin-bottom: 8px; }
        .badge-info { background: #10b981; color: white; padding: 2px 8px; border-radius: 4px; font-size: 11px; font-weight: 500; margin-right: 6px; }
        
        .content-card { background: #fff; border-radius: 12px; padding: 16px; box-shadow: rgba(0,0,0,.05) 0 1px 2px; margin-bottom: 12px; }
        .content-card-title { font-size: 15px; font-weight: 600; color: #0f172a; margin-bottom: 12px; display: flex; align-items: center; gap: 8px; }
        .content-card-title i { color: #10b981; font-size: 16px; }
        .filter-section { display: flex; gap: 12px; align-items: end; margin-bottom: 12px; flex-wrap: wrap; }
        .filter-group { flex: 1; min-width: 180px; }
        .filter-group label { display: block; margin-bottom: 6px; font-weight: 500; color: #475569; font-size: 13px; }
        .form-control, .form-select { width: 100%; padding: 8px 12px; border: 1px solid #e2e8f0; border-radius: 8px; font-size: 13px; background: #fff; color: #0f172a; }
        .form-control:focus, .form-select:focus { outline: none; border-color: #10b981; box-shadow: 0 0 0 3px rgba(16,185,129,.1); }
        .btn { padding: 8px 18px; border-radius: 8px; border: none; cursor: pointer; font-weight: 500; font-size: 13px; display: inline-flex; align-items: center; gap: 6px; }
        .btn-primary { background: #0f172a; color: #fff; }
        .btn-primary:hover { background: #1e293b; }
        .btn-success { background: #10b981; color: #fff; }
        .btn-success:hover { background: #059669; }
        .btn-secondary { background: #64748b; color: #fff; }
        .btn-secondary:hover { background: #475569; }
        .btn-danger { background: #ef4444; color: #fff; }
        .btn-danger:hover { background: #dc2626; }
        .btn-warning { background: #f59e0b; color: #fff; }
        .btn-warning:hover { background: #d97706; }
        .gridview-container { overflow-x: auto; border-radius: 12px; border: 1px solid #e2e8f0; background: #fff; box-shadow: 0 1px 3px rgba(0,0,0,.05); }
        .gridview-container .table { margin-bottom: 0; font-size: 10px; }
        .gridview-container .table thead th { background: linear-gradient(135deg, #f8fafc 0%, #f1f5f9 100%); color: #475569; font-weight: 400 !important; border-bottom: 2px solid #e2e8f0; white-space: nowrap; font-size: 10px; padding: 12px 10px; position: sticky; top: 0; z-index: 10; }
        .gridview-container .table tbody td { padding: 10px; vertical-align: middle; color: #1e293b; border-color: #f1f5f9; }
        .gridview-container .table-striped tbody tr:nth-of-type(odd) { background-color: #f8fafc; }
        .gridview-container .table-hover tbody tr:hover { background-color: #f0f9ff; transition: background-color .2s ease; }
        .gridview-container input[type="text"] { width: 85px; padding: 6px 10px; border: 1px solid #e2e8f0; border-radius: 6px; font-size: 12px; }
        .action-buttons { display: flex; gap: 4px; flex-wrap: wrap; }
        .btn-sm { padding: 5px 10px; font-size: 11px; }
        .toast-container { position: fixed; top: 90px; right: 20px; z-index: 9999; }
        .toast { min-width: 300px; border: none; border-radius: 10px; box-shadow: 0 4px 12px rgba(0,0,0,.15); }
        .toast-success { background: #fff; border-left: 4px solid #10b981; }
        .toast-error { background: #fff; border-left: 4px solid #ef4444; }
        .toast-header { border-bottom: 1px solid #f1f5f9; padding: 10px 12px; }
        .toast-body { padding: 10px 12px; font-size: 13px; }

        .steps-bar {display: flex; align-items: center; justify-content: center; gap: 16px; margin-bottom: 16px; }
        .step-btn {border: none; border-radius: 12px; padding: 16px 48px 16px 48px; font-weight: 600; font-size: 14px;display: inline-flex; align-items: center; gap: 10px; cursor: pointer;background: #0f172a; color: #fff; transition: transform .2s ease, box-shadow .2s ease, background .2s ease, color .2s ease;text-decoration: none;}
        .step-btn { transition: background 150ms ease, color 150ms ease, box-shadow 150ms ease, transform 150ms ease; }
        .step-btn .badge-round {width: 28px; height: 28px; border-radius: 50%; display:flex; align-items:center; justify-content:center; font-size: 13px;font-weight: 700; background: #03f0a1; color:#0f172a;}
        .step-btn.active { color: #03f0a1; }
        .step-btn.inactive { background: #0b1220; color: #cbd5e1; }
        .step-btn:hover { transform: translateY(-1px); box-shadow: 0 8px 18px rgba(0,0,0,.12); }
        .step-divider { width: 40px; height: 2px; background: #e2e8f0; }
        
        .smooth-panel {opacity: 0;transform: translateY(5px);transition: opacity 0.25s ease, transform 0.25s ease;display: none;}
        .smooth-panel.show {display: block;opacity: 1;transform: translateY(0);}

        @media (max-width:768px){
            .content-wrapper{ padding:12px; }
            .filter-section{ flex-direction:column; }
            .filter-group{ width:100%; }
            .toast-container{ top:80px; right:10px; left:10px; }
            .toast{ width:100%; }
            .breadcrumb-card{ flex-direction:column; align-items:flex-start; }
            .breadcrumb-actions{ width:100%; justify-content:flex-start; }
            .btn-link-action{ font-size:11px; padding:6px 12px; }
        }
    </style>

    <!-- SPINNER -->
    <style>
        /* Overlay gelap */
        #loadingOverlay {
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: rgba(0,0,0,0.6);
            z-index: 9999;
            display: none;
            pointer-events: all;
        }

        /* Spinner */
        .loader {
            border: 8px solid #f3f3f3;
            border-top: 8px solid #3498db;
            border-radius: 50%;
            width: 60px;
            height: 60px;
            animation: spin 1s linear infinite;
            position: absolute;
            top: 50%;
            left: 50%;
            transform: translate(-50%, -50%);
        }

        @keyframes spin {
            0% { transform: translate(-50%, -50%) rotate(0deg); }
            100% { transform: translate(-50%, -50%) rotate(360deg); }
        }
    </style>

    <!-- TOAST -->
    <script>
        function showToast(type, message) {
            function displayToast() {
                var toastEl = (type === 'success') ? document.getElementById('successToast') : document.getElementById('errorToast');
                var messageEl = (type === 'success') ? document.getElementById('successMessage') : document.getElementById('errorMessage');
                if (!toastEl || !messageEl) return;
                messageEl.textContent = message || '';
                if (typeof bootstrap !== 'undefined') {
                    var toast = bootstrap.Toast.getOrCreateInstance(toastEl, { autohide: true, delay: 3000 });
                    toast.show();
                }
            }
            if (document.readyState === 'loading') {
                document.addEventListener('DOMContentLoaded', displayToast);
            } else {
                displayToast();
            }
        }
        window.showToast = showToast;
    </script>
</head>

<body>
<form id="form1" runat="server">
    <asp:ScriptManager ID="ScriptManager1" runat="server" EnablePageMethods="true"></asp:ScriptManager>
    <iframe src="../../Controls/header.aspx" class="header-frame" id="headerFrame"></iframe>

    <!-- TOAST -->
    <div class="toast-container">
        <div id="successToast" class="toast toast-success" role="alert" aria-live="assertive" aria-atomic="true">
            <div class="toast-header">
                <i class="fas fa-check-circle text-success me-2"></i>
                <strong class="me-auto">Success</strong>
                <button type="button" class="btn-close" data-bs-dismiss="toast" aria-label="Close"></button>
            </div>
            <div class="toast-body" id="successMessage">Operation completed successfully!</div>
        </div>
        <div id="errorToast" class="toast toast-error" role="alert" aria-live="assertive" aria-atomic="true">
            <div class="toast-header">
                <i class="fas fa-exclamation-circle text-danger me-2"></i>
                <strong class="me-auto">Error</strong>
                <button type="button" class="btn-close" data-bs-dismiss="toast" aria-label="Close"></button>
            </div>
            <div class="toast-body" id="errorMessage">An error occurred!</div>
        </div>
    </div>

    <!-- Hidden flag: state modal -->
    <asp:HiddenField ID="hfModalOpenMTMData" runat="server" Value="0" />
    <!-- Button server untuk reset state saat modal ditutup -->
    <asp:Button ID="btnModalClosedReset" runat="server" Style="display:none" UseSubmitBehavior="false" OnClick="btnModalClosedReset_Click" />

    <div class="content-wrapper">
        <div class="container-fluid">

            <!-- UPPER -->
            <div class="breadcrumb-card">
                <div class="breadcrumb-wrapper">
                    <nav aria-label="breadcrumb">
                        <ol class="breadcrumb">
                            <li class="breadcrumb-item"><a href="#">Home</a></li>
                            <li class="breadcrumb-item active" aria-current="page">OEE Dashboard</li>
                        </ol>
                    </nav>
                </div>

                <div class="breadcrumb-actions">
                    <a id="openModalAndon" href="#" class="btn-link-action btn-add">
                        <i class="fas fa-file-excel"></i> Add Andon
                    </a>
                    <a id="openModalUT" href="#" class="btn-link-action btn-add">
                        <i class="fas fa-file-excel"></i> Add UT
                    </a>
                    <a id="openModalSPT" href="#" class="btn-link-action btn-add">
                        <i class="fas fa-file-excel"></i> Add SPT
                    </a>
                    <a id="openModalMTMData" href="#" class="btn-link-action btn-add">
                        <i class="fas fa-plus-circle"></i> MTM Data
                    </a>
                </div>
            </div>

            <!-- MODAL: MTM DATA -->
            <div class="modal fade" id="modalMTMData" tabindex="-1" aria-labelledby="modalMTMDataLabel" aria-hidden="true">
                <div class="modal-dialog modal-xl modal-dialog-scrollable">
                    <div class="modal-content">
                        <div class="modal-header">
                            <h5 class="modal-title" id="modalMTMDataLabel">
                                <i class="fas fa-screwdriver me-2 text-success"></i> MTM Data
                            </h5>
                            <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"
                                    onclick="document.getElementById('<%= hfModalOpenMTMData.ClientID %>').value='0';"></button>
                        </div>

                        <div class="modal-body">
                            <!-- ADD NEW -->
                            <asp:UpdatePanel ID="upMTMForm" runat="server" UpdateMode="Conditional" ChildrenAsTriggers="false">
                                <ContentTemplate>
                                    <div class="content-card mb-3">
                                        <div class="content-card-title">
                                            <i class="fas fa-plus-circle"></i> Add New MTM Data
                                            <a id="openModalMTMDataExcel" href="#" class="btn-link-action btn-add"> Upload Excel MTM </a>
                                        </div>

                                        <!-- Row 1 -->
                                        <div class="row g-2">
                                            <div class="col-md-3">
                                                <label class="form-label">Plant</label>
                                                <asp:DropDownList ID="ddlAddPlant" runat="server" CssClass="form-select form-select-sm"
                                                    AutoPostBack="true" AppendDataBoundItems="false"
                                                    OnSelectedIndexChanged="ddlAddPlant_SelectedIndexChanged">
                                                    <asp:ListItem Text="-- Select Plant --" Value=""></asp:ListItem>
                                                </asp:DropDownList>
                                            </div>
                                            <div class="col-md-3">
                                                <label class="form-label">Floor</label>
                                                <asp:DropDownList ID="ddlAddFloor" runat="server" CssClass="form-select form-select-sm"
                                                    AutoPostBack="true" Enabled="false" AppendDataBoundItems="false"
                                                    OnSelectedIndexChanged="ddlAddFloor_SelectedIndexChanged">
                                                    <asp:ListItem Text="-- Select Floor --" Value=""></asp:ListItem>
                                                </asp:DropDownList>
                                            </div>
                                            <div class="col-md-3">
                                                <label class="form-label">Line</label>
                                                <asp:DropDownList ID="ddlAddLine" runat="server" CssClass="form-select form-select-sm"
                                                    AutoPostBack="true" Enabled="false" AppendDataBoundItems="false"
                                                    OnSelectedIndexChanged="ddlAddLine_SelectedIndexChanged">
                                                    <asp:ListItem Text="-- Select Line --" Value=""></asp:ListItem>
                                                </asp:DropDownList>
                                            </div>
                                            <div class="col-md-3">
                                                <label class="form-label">Station</label>
                                                <asp:DropDownList ID="ddlAddStation" runat="server" CssClass="form-select form-select-sm"
                                                    Enabled="false" AppendDataBoundItems="false">
                                                    <asp:ListItem Text="-- Select Station --" Value=""></asp:ListItem>
                                                </asp:DropDownList>
                                            </div>
                                        </div>

                                        <!-- Row 2 -->
                                        <div class="row g-2 mt-2">
                                            <div class="col-md-6">
                                                <label class="form-label">Reference</label>
                                                <asp:TextBox ID="txtAddReference" runat="server" CssClass="form-control form-control-sm" />
                                            </div>
                                            <div class="col-md-3">
                                                <label class="form-label">UT (dmh)</label>
                                                <asp:TextBox ID="txtAddUTdmh" runat="server" CssClass="form-control form-control-sm" />
                                            </div>
                                            <div class="col-md-3">
                                                <label class="form-label">UT (second)</label>
                                                <asp:TextBox ID="txtAddUTsecond" runat="server" CssClass="form-control form-control-sm" />
                                            </div>
                                        </div>

                                        <!-- Row 3: Action -->
                                        <div class="row mt-3">
                                            <div class="col-12 d-flex justify-content-end">
                                                <asp:Button ID="btnAddMTM" runat="server" Text="Add" CssClass="btn btn-success btn-sm me-2"
                                                    OnClick="btnAddMTM_Click" />
                                                <asp:Button ID="btnClearAdd" runat="server" Text="Clear" CssClass="btn btn-secondary btn-sm"
                                                    OnClick="btnClearAdd_Click" CausesValidation="false" UseSubmitBehavior="false" />
                                            </div>
                                        </div>
                                    </div>
                                </ContentTemplate>
                                <Triggers>
                                    <asp:AsyncPostBackTrigger ControlID="ddlAddPlant" EventName="SelectedIndexChanged" />
                                    <asp:AsyncPostBackTrigger ControlID="ddlAddFloor" EventName="SelectedIndexChanged" />
                                    <asp:AsyncPostBackTrigger ControlID="ddlAddLine" EventName="SelectedIndexChanged" />
                                    <asp:AsyncPostBackTrigger ControlID="btnAddMTM" EventName="Click" />
                                    <asp:AsyncPostBackTrigger ControlID="btnClearAdd" EventName="Click" />
                                    <asp:AsyncPostBackTrigger ControlID="btnModalClosedReset" EventName="Click" />
                                </Triggers>
                            </asp:UpdatePanel>

                            <!-- FILTER & GRID -->
                            <asp:UpdatePanel ID="upMTMGrid" runat="server" UpdateMode="Conditional">
                                <ContentTemplate>
                                    <div class="content-card mb-3">
                                        <div class="content-card-title">
                                            <i class="fas fa-filter"></i> Filter MTM
                                        </div>
                                        <div class="row g-2">
                                            <div class="col-md-3">
                                                <label class="form-label">Plant</label>
                                                <asp:DropDownList ID="ddlSearchPlant" runat="server" CssClass="form-select form-select-sm"
                                                    AutoPostBack="true" AppendDataBoundItems="false"
                                                    OnSelectedIndexChanged="ddlSearchPlant_SelectedIndexChanged">
                                                    <asp:ListItem Text="-- All Plant --" Value=""></asp:ListItem>
                                                </asp:DropDownList>
                                            </div>
                                            <div class="col-md-3">
                                                <label class="form-label">Floor</label>
                                                <asp:DropDownList ID="ddlSearchFloor" runat="server" CssClass="form-select form-select-sm"
                                                    AutoPostBack="true" Enabled="false" AppendDataBoundItems="false"
                                                    OnSelectedIndexChanged="ddlSearchFloor_SelectedIndexChanged">
                                                    <asp:ListItem Text="-- All Floor --" Value=""></asp:ListItem>
                                                </asp:DropDownList>
                                            </div>
                                            <div class="col-md-3">
                                                <label class="form-label">Line</label>
                                                <asp:DropDownList ID="ddlSearchLine" runat="server" CssClass="form-select form-select-sm"
                                                    AutoPostBack="true" Enabled="false" AppendDataBoundItems="false"
                                                    OnSelectedIndexChanged="ddlSearchLine_SelectedIndexChanged">
                                                    <asp:ListItem Text="-- All Line --" Value=""></asp:ListItem>
                                                </asp:DropDownList>
                                            </div>
                                            <div class="col-md-3">
                                                <label class="form-label">Station</label>
                                                <asp:DropDownList ID="ddlSearchStation" runat="server" CssClass="form-select form-select-sm"
                                                    Enabled="false" AppendDataBoundItems="false">
                                                    <asp:ListItem Text="-- All Station --" Value=""></asp:ListItem>
                                                </asp:DropDownList>
                                            </div>
                                        </div>

                                        <div class="row mt-3">
                                            <div class="col-12 d-flex justify-content-end">
                                                <asp:Button ID="btnSearch" runat="server" Text="Search" CssClass="btn btn-primary btn-sm me-2"
                                                    OnClick="btnSearch_Click" />
                                                <asp:Button ID="btnSearchClear" runat="server" Text="Clear" CssClass="btn btn-secondary btn-sm"
                                                    OnClick="btnSearchClear_Click" CausesValidation="false" UseSubmitBehavior="false" />
                                            </div>
                                        </div>
                                        <Triggers>
                                            <asp:AsyncPostBackTrigger ControlID="ddlSearchPlant" EventName="SelectedIndexChanged" />
                                            <asp:AsyncPostBackTrigger ControlID="ddlSearchFloor" EventName="SelectedIndexChanged" />
                                            <asp:AsyncPostBackTrigger ControlID="ddlSearchLine" EventName="SelectedIndexChanged" />
                                            <asp:AsyncPostBackTrigger ControlID="btnSearch" EventName="Click" />
                                            <asp:AsyncPostBackTrigger ControlID="btnSearchClear" EventName="Click" />
                                            <asp:AsyncPostBackTrigger ControlID="btnModalClosedReset" EventName="Click" />
                                        </Triggers>
                                    </div>

                                    <div class="gridview-container">
                                        <asp:GridView ID="gvMTMData" runat="server" AutoGenerateColumns="False" DataKeyNames="ID"
                                            CssClass="table table-striped table-bordered table-hover"
                                            AllowPaging="true" PageSize="20"
                                            OnPageIndexChanging="gvMTMData_PageIndexChanging"
                                            OnRowEditing="gvMTMData_RowEditing"
                                            OnRowUpdating="gvMTMData_RowUpdating"
                                            OnRowCancelingEdit="gvMTMData_RowCancelingEdit"
                                            OnRowDeleting="gvMTMData_RowDeleting">
                                            <Columns>
                                                <asp:TemplateField HeaderText="Plant">
                                                    <ItemTemplate><asp:Label ID="lblPlant" runat="server" Text='<%# Eval("Plant") %>' /></ItemTemplate>
                                                    <EditItemTemplate><asp:TextBox ID="txtPlant" runat="server" CssClass="form-control form-control-sm" Text='<%# Bind("Plant") %>' MaxLength="100" /></EditItemTemplate>
                                                </asp:TemplateField>
                                                <asp:TemplateField HeaderText="Floor">
                                                    <ItemTemplate><asp:Label ID="lblFloor" runat="server" Text='<%# Eval("Floor") %>' /></ItemTemplate>
                                                    <EditItemTemplate><asp:TextBox ID="txtFloor" runat="server" CssClass="form-control form-control-sm" Text='<%# Bind("Floor") %>' MaxLength="100" /></EditItemTemplate>
                                                </asp:TemplateField>
                                                <asp:TemplateField HeaderText="Line">
                                                    <ItemTemplate><asp:Label ID="lblLine" runat="server" Text='<%# Eval("Line") %>' /></ItemTemplate>
                                                    <EditItemTemplate><asp:TextBox ID="txtLine" runat="server" CssClass="form-control form-control-sm" Text='<%# Bind("Line") %>' MaxLength="100" /></EditItemTemplate>
                                                </asp:TemplateField>
                                                <asp:TemplateField HeaderText="Station">
                                                    <ItemTemplate><asp:Label ID="lblStation" runat="server" Text='<%# Eval("Station") %>' /></ItemTemplate>
                                                    <EditItemTemplate><asp:TextBox ID="txtStation" runat="server" CssClass="form-control form-control-sm" Text='<%# Bind("Station") %>' MaxLength="100" /></EditItemTemplate>
                                                </asp:TemplateField>
                                                <asp:TemplateField HeaderText="Reference">
                                                    <ItemTemplate><asp:Label ID="lblReference" runat="server" Text='<%# Eval("Reference") %>' /></ItemTemplate>
                                                    <EditItemTemplate><asp:TextBox ID="txtReference" runat="server" CssClass="form-control form-control-sm" Text='<%# Bind("Reference") %>' MaxLength="200" /></EditItemTemplate>
                                                </asp:TemplateField>
                                                <asp:TemplateField HeaderText="UT (dmh)">
                                                    <ItemTemplate><asp:Label ID="lblUTdmh" runat="server" Text='<%# Eval("UT_dmh") %>' /></ItemTemplate>
                                                    <EditItemTemplate><asp:TextBox ID="txtUTdmh" runat="server" CssClass="form-control form-control-sm" Text='<%# Bind("UT_dmh") %>' MaxLength="50" /></EditItemTemplate>
                                                </asp:TemplateField>
                                                <asp:TemplateField HeaderText="UT (second)">
                                                    <ItemTemplate><asp:Label ID="lblUTsecond" runat="server" Text='<%# Eval("UT_second") %>' /></ItemTemplate>
                                                    <EditItemTemplate><asp:TextBox ID="txtUTsecond" runat="server" CssClass="form-control form-control-sm" Text='<%# Bind("UT_second") %>' MaxLength="50" /></EditItemTemplate>
                                                </asp:TemplateField>
                                                <asp:TemplateField HeaderText="Actions">
                                                    <ItemTemplate>
                                                        <div class="action-buttons">
                                                            <asp:Button ID="btnEdit" runat="server" Text="Edit" CommandName="Edit" CssClass="btn btn-warning btn-sm" CausesValidation="false" />
                                                            <asp:Button ID="btnDelete" runat="server" Text="Delete" CommandName="Delete" CssClass="btn btn-danger btn-sm" CausesValidation="false" OnClientClick="return confirm('Delete data ini?');" />
                                                        </div>
                                                    </ItemTemplate>
                                                    <EditItemTemplate>
                                                        <div class="action-buttons">
                                                            <asp:Button ID="btnUpdate" runat="server" Text="Update" CommandName="Update" CssClass="btn btn-success btn-sm" />
                                                            <asp:Button ID="btnCancelEdit" runat="server" Text="Cancel" CommandName="Cancel" CssClass="btn btn-secondary btn-sm" CausesValidation="false" />
                                                        </div>
                                                    </EditItemTemplate>
                                                </asp:TemplateField>
                                            </Columns>
                                        </asp:GridView>
                                    </div>
                                </ContentTemplate>
                            </asp:UpdatePanel>
                        </div>

                        <div class="modal-footer">
                            <button type="button" class="btn btn-secondary" data-bs-dismiss="modal"
                                    onclick="document.getElementById('<%= hfModalOpenMTMData.ClientID %>').value='0';">
                                Close
                            </button>
                        </div>
                    </div>
                </div>
            </div> 

            <!-- MODAL ANDON -->
            <div class="modal fade" id="modalAndon" tabindex="-1" aria-labelledby="modalAndonLabel" aria-hidden="true">
                <div class="modal-dialog modal-md">
                    <div class="modal-content">

                        <div class="modal-header">
                            <h5 class="modal-title">
                                <i class="fas fa-file-excel text-success me-2"></i> Upload Andon Excel
                            </h5>
                            <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                        </div>

                        <div class="modal-body">
                            <asp:UpdatePanel ID="upAndon" runat="server">
                                <ContentTemplate>
                                    <div class="mb-3">
                                        <label class="form-label">Choose Excel File (.xlsx)</label>
                                        <asp:FileUpload ID="fuAndon" runat="server" CssClass="form-control form-control-sm" />
                                    </div>
                                    <div class="text-end">
                                        <asp:Button ID="btnUploadAndon" runat="server" Text="Upload"
                                            CssClass="btn btn-success btn-sm" OnClick="btnUploadAndon_Click" OnClientClick="showLoading();" />
                                    </div>
                                </ContentTemplate>
                                
                                <Triggers>
                                    <asp:PostBackTrigger ControlID="btnUploadAndon" />
                                </Triggers>

                            </asp:UpdatePanel>
                        </div>

                    </div>
                </div>
            </div>

            <!-- MODAL SPT -->
            <div class="modal fade" id="modalSPT" tabindex="-1" aria-labelledby="modalSPTLabel" aria-hidden="true">
                <div class="modal-dialog modal-md">
                    <div class="modal-content">

                        <div class="modal-header">
                            <h5 class="modal-title">
                                <i class="fas fa-file-excel text-success me-2"></i> Upload SPT Excel
                            </h5>
                            <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                        </div>

                        <div class="modal-body">
                            <asp:UpdatePanel ID="upSPT" runat="server">
                                <ContentTemplate>
                                    <div class="mb-3">
                                        <label class="form-label">Choose Excel File (.xlsx)</label>
                                        <asp:FileUpload ID="fuSPT" runat="server" CssClass="form-control form-control-sm" />
                                    </div>
                                    <div class="text-end">
                                        <asp:Button ID="btnUploadSPT" runat="server" Text="Upload"
                                            CssClass="btn btn-success btn-sm" OnClick="btnUploadSPT_Click" OnClientClick="showLoading();" />
                                    </div>
                                </ContentTemplate>
                    
                                <Triggers>
                                    <asp:PostBackTrigger ControlID="btnUploadSPT" />
                                </Triggers>

                            </asp:UpdatePanel>
                        </div>

                    </div>
                </div>
            </div>

            <!-- MODAL UT -->
            <div class="modal fade" id="modalUT" tabindex="-1" aria-labelledby="modalUTLabel" aria-hidden="true">
                <div class="modal-dialog modal-md">
                    <div class="modal-content">

                        <div class="modal-header">
                            <h5 class="modal-title">
                                <i class="fas fa-file-excel text-success me-2"></i> Upload UT Excel
                            </h5>
                            <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                        </div>

                        <div class="modal-body">
                            <asp:UpdatePanel ID="upUT" runat="server">
                                <ContentTemplate>
                                    <div class="mb-3">
                                        <label class="form-label">Choose Excel File (.xlsx)</label>
                                        <asp:FileUpload ID="fuUT" runat="server" CssClass="form-control form-control-sm" />
                                    </div>
                                    <div class="text-end">
                                        <asp:Button ID="btnUploadUT" runat="server" Text="Upload"
                                            CssClass="btn btn-success btn-sm" OnClick="btnUploadUT_Click" OnClientClick="showLoading();" />
                                    </div>
                                </ContentTemplate>
        
                                <Triggers>
                                    <asp:PostBackTrigger ControlID="btnUploadUT" />
                                </Triggers>

                            </asp:UpdatePanel>
                        </div>

                    </div>
                </div>
            </div>

            <!-- MODAL MTM EXCEL -->
            <div class="modal fade" id="modalMTMexcel" tabindex="-1" aria-labelledby="modalMTMLabel" aria-hidden="true">
                <div class="modal-dialog modal-md">
                    <div class="modal-content">

                        <div class="modal-header">
                            <h5 class="modal-title">
                                <i class="fas fa-file-excel text-success me-2"></i> Upload MTM Excel
                            </h5>
                            <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                        </div>

                        <div class="modal-body">
                            <asp:UpdatePanel ID="upMTMexcel" runat="server">
                                <ContentTemplate>
                                    <div class="mb-3">
                                        <label class="form-label">Choose Excel File (.xlsx)</label>
                                        <asp:FileUpload ID="fuMTM" runat="server" CssClass="form-control form-control-sm" />
                                    </div>
                                    <div class="text-end">
                                        <asp:Button ID="btnUploadMTMexcel" runat="server" Text="Upload"
                                            CssClass="btn btn-success btn-sm" OnClick="btnUploadMTMexcel_Click" />
                                    </div>
                                </ContentTemplate>
        
                                <Triggers>
                                    <asp:PostBackTrigger ControlID="btnUploadMTMexcel" />
                                </Triggers>

                            </asp:UpdatePanel>
                        </div>

                    </div>
                </div>
            </div>

            <!-- DATA OEE -->
            <asp:Panel ID="pnlDataOEE" runat="server">
                <div class="accordion-card">
                    <div class="accordion accordion-flush" id="dataOEEAccordion">
                        <div class="accordion-item">
                            <h2 class="accordion-header">
                                <button class="accordion-button collapsed" type="button" data-bs-toggle="collapse" data-bs-target="#dataOEECollapse" aria-expanded="false" aria-controls="dataOEECollapse">
                                    <span class="accordion-icon"><i class="fas fa-info"></i></span>
                                    Data OEE
                                </button>
                            </h2>
                            <div id="dataOEECollapse" class="accordion-collapse collapse" data-bs-parent="#dataOEEAccordion">
                                <div class="accordion-body">
                                    
                                    

                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </asp:Panel>

            <!-- SELECTION -->
            <div class="steps-bar">
                <asp:LinkButton ID="btnStepAndon" runat="server" CssClass="step-btn active" OnClick="btnStepAndon_Click" CausesValidation="false">
                    Andon
                </asp:LinkButton>

                <div class="step-divider"></div>

                <asp:LinkButton ID="btnStepSPT" runat="server" CssClass="step-btn inactive" OnClick="btnStepSPT_Click" CausesValidation="false">
                    SPT
                </asp:LinkButton>

                <div class="step-divider"></div>

                <asp:LinkButton ID="btnStepUT" runat="server" CssClass="step-btn inactive" OnClick="btnStepUT_Click" CausesValidation="false">
                    UT
                </asp:LinkButton>
            </div>

            <!-- === PANEL ANDON === -->
            <asp:UpdatePanel ID="pnlAndon" runat="server" UpdateMode="Conditional">
                <ContentTemplate>
                    <div class="content-card" style="margin-top:16px;">
                        <h3 class="content-card-title"><i class="fas fa-screwdriver"></i>Andon</h3>
                        <div class="row mb-2">
                            <div class="col-md-4">
                                <asp:DropDownList ID="ddlYearAndon" runat="server" AutoPostBack="true"
                                    CssClass="form-select form-select-sm"
                                    OnSelectedIndexChanged="ddlYearAndon_SelectedIndexChanged" OnClientClick="showLoading();">
                                    <asp:ListItem Value="">-- Select Year --</asp:ListItem>
                                </asp:DropDownList>
                            </div>
                        </div>
                        <div class="gridview-container">
                            <asp:GridView ID="gvAndonWeekly" runat="server" 
                                CssClass="table table-striped table-bordered table-hover"
                                AutoGenerateColumns="True"
                                OnRowDataBound="gvAndonWeekly_RowDataBound">
                            </asp:GridView>
                        </div>
                    </div>
                </ContentTemplate>
                <Triggers>
                    <asp:AsyncPostBackTrigger ControlID="ddlYearAndon" EventName="SelectedIndexChanged" />
                </Triggers>
            </asp:UpdatePanel>

            <!-- === PANEL SPT === -->
            <asp:UpdatePanel ID="pnlSPT" runat="server" ChildrenAsTriggers="true" UpdateMode="Conditional" CssClass="smooth-panel">
                <ContentTemplate>
                    <div class="content-card" style="margin-top:16px;">
                        <h3 class="content-card-title"><i class="fas fa-screwdriver"></i>SPT</h3>
                        <div class="row mb-4">
                            <div class="col-md-3">
                                <asp:DropDownList ID="ddlYearSPT" runat="server"
                                    AutoPostBack="true"
                                    CssClass="form-select form-select-sm"
                                    OnSelectedIndexChanged="ddlYearSPT_SelectedIndexChanged" OnClientClick="showLoading();">
                                </asp:DropDownList>
                            </div>
                        </div>
                        <div class="gridview-container">
                            <asp:GridView ID="gvSPT" runat="server" 
                                CssClass="table table-striped table-bordered table-hover"
                                AutoGenerateColumns="True"
                                OnRowDataBound="gvSPT_RowDataBound">
                            </asp:GridView>
                        </div>
                    </div>
                </ContentTemplate>
                <Triggers>
                    <asp:AsyncPostBackTrigger ControlID="ddlYearSPT" EventName="SelectedIndexChanged" />
                </Triggers>
            </asp:UpdatePanel>

            <!-- === PANEL UT === -->
            <asp:UpdatePanel ID="pnlUT" runat="server" ChildrenAsTriggers="true" UpdateMode="Conditional" CssClass="smooth-panel">
                <ContentTemplate>
                    <div class="content-card" style="margin-top:16px;">
                        <h3 class="content-card-title"><i class="fas fa-screwdriver"></i>UT</h3>
                        <div class="row mb-4">
                            <div class="col-md-3">
                                <asp:DropDownList ID="ddlYearUT" runat="server"
                                    AutoPostBack="true"
                                    CssClass="form-select form-select-sm"
                                    OnSelectedIndexChanged="ddlYearUT_SelectedIndexChanged" OnClientClick="showLoading();">
                                </asp:DropDownList>
                            </div>
                        </div>
                        <div class="gridview-container">
                            <asp:GridView ID="gvUT" runat="server" 
                                CssClass="table table-striped table-bordered table-hover"
                                AutoGenerateColumns="True"
                                OnRowDataBound="gvUT_RowDataBound">
                            </asp:GridView>
                        </div>
                    </div>
                </ContentTemplate>
                <Triggers>
                    <asp:AsyncPostBackTrigger ControlID="ddlYearUT" EventName="SelectedIndexChanged" />
                </Triggers>
            </asp:UpdatePanel>
        
    </div>

        <!-- SPINNER -->
        <div id="loadingOverlay">
            <div class="loader"></div>
        </div>
</form>

    <script src="../../Assets/js/bootstrap.bundle.min.js"></script>

    <!-- HEADER -->
    <script>
        window.addEventListener('load', function () {
            var headerFrame = document.getElementById('headerFrame');
            if (headerFrame && headerFrame.contentWindow) {
                headerFrame.contentWindow.postMessage({ type: 'setHeaderInfo', title: 'OEE Dashboard', icon: 'bi bi-graph-up' }, '*');
            }
        });
    </script>

    <!-- MODAL ADD MTM -->
    <script>
        (function () {
            const modalEl = document.getElementById('modalMTMData');
            const openBtn = document.getElementById('openModalMTMData');
            const hfId = '<%= hfModalOpenMTMData.ClientID %>';
            const btnServerResetUniqueId = '<%= btnModalClosedReset.UniqueID %>';

            function getModal() {
                return bootstrap.Modal.getOrCreateInstance(modalEl, { backdrop: true, keyboard: true, focus: true });
            }

            const $ = (id) => document.getElementById(id);

            function resetModalUI() {
                const idAddPlant   = '<%= ddlAddPlant.ClientID %>';
                const idAddFloor   = '<%= ddlAddFloor.ClientID %>';
                const idAddLine    = '<%= ddlAddLine.ClientID %>';
                const idAddStation = '<%= ddlAddStation.ClientID %>';
                const idRef        = '<%= txtAddReference.ClientID %>';
                const idUTdmh      = '<%= txtAddUTdmh.ClientID %>';
                const idUTsec      = '<%= txtAddUTsecond.ClientID %>';

                const ddlAddPlant = $(idAddPlant);
                const ddlAddFloor = $(idAddFloor);
                const ddlAddLine = $(idAddLine);
                const ddlAddStat = $(idAddStation);
                const txtRef = $(idRef);
                const txtUTdmh = $(idUTdmh);
                const txtUTsec = $(idUTsec);

                if (ddlAddPlant) ddlAddPlant.selectedIndex = 0;

                if (ddlAddFloor) { ddlAddFloor.selectedIndex = 0; ddlAddFloor.disabled = true; }
                if (ddlAddLine) { ddlAddLine.selectedIndex = 0; ddlAddLine.disabled = true; }
                if (ddlAddStat) { ddlAddStat.selectedIndex = 0; ddlAddStat.disabled = true; }

                if (txtRef) txtRef.value = '';
                if (txtUTdmh) txtUTdmh.value = '';
                if (txtUTsec) txtUTsec.value = '';
            }

            // Buka modal via tombol Add
            if (openBtn) {
                openBtn.addEventListener('click', function (e) {
                    e.preventDefault();
                    const hf = $(hfId);
                    if (hf) hf.value = '1';
                    getModal().show();
                });
            }

            // Saat modal benar2 tampil, pastikan tidak ada backdrop berlebih
            modalEl.addEventListener('shown.bs.modal', function () {
                const backs = document.querySelectorAll('.modal-backdrop');
                for (let i = 1; i < backs.length; i++) {
                    backs[i].parentNode && backs[i].parentNode.removeChild(backs[i]);
                }
            });

            // Saat modal ditutup → reset UI (client) + sync server state (async)
            modalEl.addEventListener('hidden.bs.modal', function () {
                const hf = $(hfId);
                if (hf) hf.value = '0';

                resetModalUI(); // client-reset

                // server-reset via tombol hidden agar state ASP.NET clean
                if (typeof __doPostBack === 'function') {
                    __doPostBack(btnServerResetUniqueId, '');
                }
            });

            // Reopen modal setelah partial postback jika flag masih "1"
            function reopenModalIfNeeded() {
                const hf = $(hfId);
                if (hf && hf.value === '1' && !modalEl.classList.contains('show')) {
                    getModal().show();
                }
            }

            // Integrasi dengan UpdatePanel (ASP.NET AJAX)
            if (typeof Sys !== 'undefined' && Sys.WebForms && Sys.WebForms.PageRequestManager) {
                const prm = Sys.WebForms.PageRequestManager.getInstance();
                prm.add_endRequest(function () {
                    reopenModalIfNeeded();
                });
            }

            // Expose untuk server-side call kalau diperlukan
            window.showMTMModal = reopenModalIfNeeded;
        })();
    </script>

    <!-- MODAL ADD ANDON -->
    <script>
        (function () {
            const btnAndon = document.getElementById('openModalAndon');
            const modalAndonEl = document.getElementById('modalAndon');

            if (btnAndon && modalAndonEl) {
                btnAndon.addEventListener('click', function (e) {
                    e.preventDefault();
                    const modal = bootstrap.Modal.getOrCreateInstance(modalAndonEl, { backdrop: true, keyboard: true, focus: true });
                    modal.show();
                });
            }
        })();
    </script>

    <!-- MODAL ADD SPT -->
    <script>
        (function () {
            const btnSPT = document.getElementById('openModalSPT');
            const modalSPTEl = document.getElementById('modalSPT');

            if (btnSPT && modalSPTEl) {
                btnSPT.addEventListener('click', function (e) {
                    e.preventDefault();
                    const modal = bootstrap.Modal.getOrCreateInstance(modalSPTEl, { backdrop: true, keyboard: true, focus: true });
                    modal.show();
                });
            }
        })();
    </script>

    <!-- MODAL ADD UT -->
    <script>
        (function () {
            const btnUT = document.getElementById('openModalUT');
            const modalUTEl = document.getElementById('modalUT');

            if (btnUT && modalUTEl) {
                btnUT.addEventListener('click', function (e) {
                    e.preventDefault();
                    const modal = bootstrap.Modal.getOrCreateInstance(modalUTEl, { backdrop: true, keyboard: true, focus: true });
                    modal.show();
                });
            }
        })();
    </script>

    <!-- MODAL ADD MTM EXCEL -->
    <script>
        (function () {
            const btnMTMexcel = document.getElementById('openModalMTMDataExcel');
            const modalMTMEl = document.getElementById('modalMTMexcel');

            if (btnMTMexcel && modalMTMEl) {
                btnMTMexcel.addEventListener('click', function (e) {
                    e.preventDefault();
                    const modal = bootstrap.Modal.getOrCreateInstance(modalMTMEl, { backdrop: true, keyboard: true, focus: true });
                    modal.show();
                });
            }
        })();
    </script>

    <!-- BUTTON SELECTION -->
    <script>
        /* FIXED: Step navigation cleaned & rebind-safe for UpdatePanel */
        (function () {

            const KEY = "oeeStepActive";

            function apply(step) {
                const andon = document.getElementById("<%= btnStepAndon.ClientID %>");
                const spt = document.getElementById("<%= btnStepSPT.ClientID %>");
                const ut = document.getElementById("<%= btnStepUT.ClientID %>");

                if (!andon || !spt || !ut) return;

                andon.classList.toggle("active", step === "andon");
                spt.classList.toggle("active", step === "spt");
                ut.classList.toggle("active", step === "ut");

                andon.classList.toggle("inactive", step !== "andon");
                spt.classList.toggle("inactive", step !== "spt");
                ut.classList.toggle("inactive", step !== "ut");
            }

            function bind() {
                const andon = document.getElementById("<%= btnStepAndon.ClientID %>");
                const spt = document.getElementById("<%= btnStepSPT.ClientID %>");
                const ut = document.getElementById("<%= btnStepUT.ClientID %>");

                if (andon && !andon.dataset.bound) {
                    andon.addEventListener("click", () => sessionStorage.setItem(KEY, "andon"));
                    andon.dataset.bound = "1";
                }
                if (spt && !spt.dataset.bound) {
                    spt.addEventListener("click", () => sessionStorage.setItem(KEY, "spt"));
                    spt.dataset.bound = "1";
                }
                if (ut && !ut.dataset.bound) {
                    ut.addEventListener("click", () => sessionStorage.setItem(KEY, "ut"));
                    ut.dataset.bound = "1";
                }
            }

            function init() {
                const last = sessionStorage.getItem(KEY) || "andon";
                apply(last);
                bind();
            }

        })();
    </script>

    <!-- SPINNER -->
    <script>
        function showLoading() {
            document.getElementById('loadingOverlay').style.display = 'block';
        }
        function hideLoading() {
            document.getElementById('loadingOverlay').style.display = 'none';
        }

        // AUTO SHOW/HIDE for UpdatePanel postbacks
        Sys.WebForms.PageRequestManager.getInstance().add_beginRequest(function () {
            showLoading();
        });
        Sys.WebForms.PageRequestManager.getInstance().add_endRequest(function () {
            hideLoading();
        });
    </script>


</body>
</html>

   
