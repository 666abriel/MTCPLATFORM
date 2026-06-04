<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="jigmaterial.aspx.vb" Inherits="WebCRUD.jigmaterial" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>Jig Material</title>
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
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body { font-family: 'Poppins', sans-serif; background: #f8fafc; margin: 0; padding: 0; min-height: 100vh; }
        .header-frame { width: 100%; height: 70px; border: none; display: block; }
        .content-wrapper { padding-top: 16px; padding-left: 5px; padding-right: 5px; max-width: 100%; margin: 0 auto; }
        .breadcrumb-card { background: white; border-radius: 12px; padding: 12px 16px; margin-bottom: 12px; box-shadow: rgba(0, 0, 0, 0.05) 0px 1px 2px 0px; display: flex; align-items: center; justify-content: space-between; gap: 16px; }
        .breadcrumb-wrapper { flex: 1; }
        .breadcrumb { margin: 0; background: transparent; padding: 0; font-size: 13px; }
        .breadcrumb-item + .breadcrumb-item::before { content: "›"; color: #64748b; font-size: 16px; }
        .breadcrumb-item a { color: #10b981; text-decoration: none; transition: color 0.2s; }
        .breadcrumb-item a:hover { color: #059669; }
        .breadcrumb-item.active { color: #0f172a; font-weight: 500; }
        .breadcrumb-actions { display: flex; gap: 8px; align-items: center; flex-shrink: 0; }
        .btn-link-action { padding: 7px 14px; border-radius: 8px; border: none; cursor: pointer; font-weight: 500; font-size: 12px; transition: all 0.2s ease; display: inline-flex; align-items: center; gap: 6px; text-decoration: none; white-space: nowrap; }
        .btn-link-action:hover { transform: translateY(-1px); box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1); }
        .btn-link-action.btn-add { background: #10b981; color: white; }
        .btn-link-action.btn-add:hover { background: #059669; }
        .btn-link-action.btn-edit-base { background: #0f172a; color: white; }
        .btn-link-action.btn-edit-base:hover { background: #1e293b; }
        .btn { padding: 8px 18px; border-radius: 8px; border: none; cursor: pointer; font-weight: 500; font-size: 13px; transition: all 0.2s ease; display: inline-flex; align-items: center; gap: 6px; }
        .btn:hover { transform: translateY(-1px); box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1); }
        .btn-primary { background: #0f172a; color: white; }
        .btn-primary:hover { background: #1e293b; }
        .btn-success { background: #10b981; color: white; }
        .btn-success:hover { background: #059669; }
        .btn-secondary { background: #64748b; color: white; }
        .btn-secondary:hover { background: #475569; }
        .btn-danger { background: #ef4444; color: white; }
        .btn-danger:hover { background: #dc2626; }
        .btn-warning { background: #f59e0b; color: white; }
        .btn-warning:hover { background: #d97706; }
        .accordion-card { background: white; border-radius: 12px; overflow: hidden; box-shadow: rgba(0, 0, 0, 0.05) 0px 1px 2px 0px; margin-bottom: 16px; }
        .accordion-flush .accordion-item { border: none; background: transparent; }
        .accordion-flush .accordion-button { background: linear-gradient(135deg, #f0fdf4 0%, #dcfce7 100%); color: #0f172a; font-weight: 600; font-size: 14px; padding: 14px 20px; border: none; border-radius: 0; box-shadow: none; position: relative; }
        .accordion-flush .accordion-button:not(.collapsed) { background: linear-gradient(135deg, #dcfce7 0%, #bbf7d0 100%); color: #0f172a; }
        .accordion-flush .accordion-button:focus { box-shadow: none; border: none; }
        .accordion-icon { display: inline-flex; align-items: center; justify-content: center; width: 28px; height: 28px; background: #10b981; border-radius: 6px; color: white; font-size: 14px; margin-right: 10px; }
        .accordion-body { padding: 16px 20px; font-size: 12px; color: #475569; line-height: 1.6; background: white; }
        .instruction-list { margin: 8px 0 0 0; padding-left: 18px; }
        .instruction-list li { margin-bottom: 8px; }
        .badge-info { background: #10b981; color: white; padding: 2px 8px; border-radius: 4px; font-size: 11px; font-weight: 500; margin-right: 6px; }
        .timeline-container { display: flex; align-items: center; justify-content: center; gap: 12px; margin-bottom: 16px; background: white; border-radius: 12px; padding: 16px 24px; box-shadow: rgba(0, 0, 0, 0.05) 0px 1px 2px 0px; }
        .timeline-step { display: flex; align-items: center; gap: 10px; }
        .step-circle { width: 36px; height: 36px; border-radius: 50%; display: flex; align-items: center; justify-content: center; font-weight: 600; font-size: 14px; transition: all 0.3s ease; }
        .step-circle.active { background: #0f172a; color: white; }
        .step-circle.inactive { background: #e2e8f0; color: #94a3b8; }
        .step-line { width: 60px; height: 2px; background: #e2e8f0; transition: all 0.3s ease; }
        .step-line.active { background: #0f172a; }
        .step-label { font-size: 14px; font-weight: 500; color: #64748b; transition: all 0.3s ease; }
        .step-label.active { color: #0f172a; font-weight: 600; }
        .content-card { background: white; border-radius: 12px; padding: 16px; box-shadow: rgba(0, 0, 0, 0.05) 0px 1px 2px 0px; margin-bottom: 12px; }
        .content-card-title { font-size: 15px; font-weight: 600; color: #0f172a; margin-bottom: 12px; display: flex; align-items: center; gap: 8px; }
        .content-card-title i { color: #10b981; font-size: 16px; }
        .form-section { display: flex; gap: 12px; align-items: end; margin-bottom: 12px; flex-wrap: wrap; }
        .form-group { flex: 1; min-width: 180px; }
        .form-group label { display: block; margin-bottom: 6px; font-weight: 500; color: #475569; font-size: 13px; }
        .form-control, .form-select { width: 100%; padding: 8px 12px; border: 1px solid #e2e8f0; border-radius: 8px; font-size: 13px; background: white; transition: all 0.2s ease; color: #0f172a; }
        .form-control:focus, .form-select:focus { outline: none; border-color: #10b981; box-shadow: 0 0 0 3px rgba(16, 185, 129, 0.1); }
        .filter-section { display: flex; gap: 12px; align-items: end; margin-bottom: 12px; flex-wrap: wrap; }
        .filter-group { flex: 1; min-width: 180px; }
        .filter-group label { display: block; margin-bottom: 6px; font-weight: 500; color: #475569; font-size: 13px; }
        .gridview-container { overflow-x: auto; border-radius: 12px; border: 1px solid #e2e8f0; background: white; box-shadow: 0 1px 3px rgba(0, 0, 0, 0.05); }
        .gridview-container .table { margin-bottom: 0; font-size: 12px; }
        .gridview-container .table thead th { background: linear-gradient(135deg, #f8fafc 0%, #f1f5f9 100%); color: #475569; font-weight: 600; border-bottom: 2px solid #e2e8f0; white-space: nowrap; font-size: 12px; padding: 12px 10px; vertical-align: middle; position: sticky; top: 0; z-index: 10; }
        .gridview-container .table tbody td { padding: 10px; vertical-align: middle; color: #1e293b; border-color: #f1f5f9; }
        .gridview-container .table-striped tbody tr:nth-of-type(odd) { background-color: #f8fafc; }
        .gridview-container .table-hover tbody tr:hover { background-color: #f0f9ff; transition: background-color 0.2s ease; }
        .action-buttons { display: flex; gap: 4px; flex-wrap: wrap; }
        .toast-container { position: fixed; top: 90px; right: 20px; z-index: 9999; }
        .toast { min-width: 300px; border: none; border-radius: 10px; box-shadow: 0 4px 12px rgba(0, 0, 0, 0.15); }
        .toast-success { background: white; border-left: 4px solid #10b981; }
        .toast-error { background: white; border-left: 4px solid #ef4444; }
        .toast-header { border-bottom: 1px solid #f1f5f9; padding: 10px 12px; }
        .toast-body { padding: 10px 12px; font-size: 13px; }
        .modal{ background-color:rgba(45, 45, 45, 0.25); backdrop-filter: blur(2px); -webkit-backdrop-filter: blur(2px); opacity:0; position:fixed; top:0; left:0; right:0; bottom:0; transition:all 0.3s ease-in-out; z-index:-1; display:flex; align-items:center; justify-content:center; pointer-events: none; }
        .modal.open{ opacity:1; z-index:999; pointer-events: auto; transform: scale(1); }
        .modal-inner{ background-color:#fff; border-radius:15px; box-shadow: 0 1px 4px rgba(0,0,0,0.3); padding:15px 25px; }
        .wrap { display: grid; grid-template-columns: repeat(3, minmax(280px, 1fr)); gap: 24px; padding: 24px; }
        .card { border: 1px solid #e9edf2; border-radius: 10px; padding: 12px; box-shadow: 0 2px 10px rgba(0,0,0,.03); background: #fff; height: 360px; display: flex; flex-direction: column; }
        .cards-row {display: grid; grid-template-columns: 1fr 1fr; gap: 16px; align-items: start; margin-bottom: 16px;}
        .cards-row .content-card {height: 100%;}
        .title { font-weight: 600; margin: 4px 8px; color: #334155; }
        .chart { flex: 1 1 auto; width: 100%; height: 100%; }

        .cards-section-title { font-size: 16px; font-weight: 600; color: #0f172a; margin-bottom: 12px; display:flex; align-items:center; gap:8px; }
        .card-grid { display: grid; grid-template-columns: repeat(4, minmax(220px, 1fr)); gap: 16px; }
        @media (max-width: 1200px) { .card-grid { grid-template-columns: repeat(3, minmax(220px, 1fr)); } }
        @media (max-width: 992px)  { .card-grid { grid-template-columns: repeat(2, minmax(220px, 1fr)); } }
        @media (max-width: 600px)  { .card-grid { grid-template-columns: 1fr; } }
        .jig-card { background: #fff; border: 1px solid #e2e8f0; border-radius: 12px; box-shadow: 0 4px 12px rgba(0,0,0,0.04); overflow: hidden; display: flex; flex-direction: column; transition: transform .2s ease, box-shadow .2s ease;}
        .jig-card:hover { transform: translateY(-2px); box-shadow: 0 8px 20px rgba(0,0,0,0.08); }
        .jig-card-img { width: 100%; height: 140px; object-fit: cover; background: #f1f5f9; }
        .jig-card-body { padding: 12px; }
        .jig-card-title { font-size: 14px; font-weight: 600; color: #0f172a; margin-bottom: 6px; }
        .jig-card-sub { font-size: 12px; color: #64748b; margin-bottom: 10px; }
        .jig-card-actions { display: flex; gap: 8px; align-items: center; }

        /* Modal Detail */
        .modal { background-color: rgba(45,45,45,.25); backdrop-filter: blur(2px); opacity: 0; position: fixed; inset: 0; transition: all .25s ease; z-index: -1; display: flex; align-items: center; justify-content: center; pointer-events: none; }
        .modal.open { opacity: 1; z-index: 999; pointer-events: auto; }
        .modal-inner { background: #fff; border-radius: 14px; padding: 16px 20px; max-width: 960px; width: 96%; box-shadow: 0 6px 20px rgba(0,0,0,.15); }
        .modal-title { font-weight: 600; color: #0f172a; margin-bottom: 12px; display: flex; align-items: center; gap: 8px; }
        .modal-grid { display: grid; grid-template-columns: repeat(2, minmax(260px, 1fr)); gap: 12px; }
        @media (max-width: 992px) { .modal-grid { grid-template-columns: 1fr; } }
        .form-group label { font-size: 12px; color: #475569; margin-bottom: 4px; font-weight: 500; }
        .form-control, .form-select { font-size: 13px; border-radius: 8px; }
        .detail-img { width: 100%; max-height: 220px; object-fit: contain; background: #f8fafc; border: 1px solid #e2e8f0; border-radius: 8px; }
        .detail-actions { display: flex; gap: 8px; margin-top: 12px; }

        .gv-pager .btn { padding: 4px 10px; border-radius: 6px; font-size: 12px;}
        .gv-pager .page-btn {padding: 4px 10px; border: 1px solid #e2e8f0; border-radius: 6px; font-size: 12px; color: #0f172a; background: #fff; text-decoration: none; margin: 0 2px;}
        .gv-pager .page-btn.active {background: #0d6efd; color: #fff; border-color: #0d6efd;}
        .gv-pager .page-btn:hover {background: #f0f9ff; border-color: #bae6fd;}

        @media (max-width: 960px) { .wrap { grid-template-columns: 1fr; } }
        @media (max-width: 768px) { .content-wrapper { padding: 12px; } .form-section { flex-direction: column; } .form-group { width: 100%; } }
        @media (max-width: 992px) {.cards-row {grid-template-columns: 1fr; }}

    </style>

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
                <div class="toast-body" id="successMessage">
                    Operation completed successfully!
                </div>
            </div>

            <div id="errorToast" class="toast toast-error" role="alert" aria-live="assertive" aria-atomic="true">
                <div class="toast-header">
                    <i class="fas fa-exclamation-circle text-danger me-2"></i>
                    <strong class="me-auto">Error</strong>
                    <button type="button" class="btn-close" data-bs-dismiss="toast" aria-label="Close"></button>
                </div>
                <div class="toast-body" id="errorMessage">
                    An error occurred!
                </div>
            </div>
        </div>

        <div class="content-wrapper">
            <div class="container-fluid">

                <!-- UPPER - ADD FORM -->
                <div class="breadcrumb-card">
                    <div class="breadcrumb-wrapper">
                        <nav aria-label="breadcrumb">
                            <ol class="breadcrumb">
                                <li class="breadcrumb-item"><a href="../Home/home.aspx">Home</a></li>
                                <li class="breadcrumb-item active" aria-current="page">Jig Material</li>
                            </ol>
                        </nav>
                    </div>

                    <div class="breadcrumb-actions">
                        <a id="openModal" class="btn-link-action btn-add">
                            <i class="fas fa-plus-circle"></i>Add New Part
                        </a>

                        
                        <!-- MODAL ADD -->
                        <asp:HiddenField ID="hfModalOpen" runat="server" Value="0" />
                        <div class="modal" id="modal" runat="server">
                            <div class="content-card modal-inner">
                                <h2 class="content-card-title"><i class="fas fa-screwdriver"></i>Add New Material</h2>

                                <asp:UpdatePanel ID="upAdd" runat="server" UpdateMode="Conditional">
                                    <ContentTemplate>
                                        <!-- Hidden fields untuk hasil upload AJAX -->
                                        <asp:HiddenField ID="hfPicturePath" runat="server" />
                                        <asp:HiddenField ID="hfDrawingPath" runat="server" />

                                        <!-- Row 1 -->
                                        <div class="form-section">
                                            <div class="form-group">
                                                <label>Part Code</label>
                                                <asp:TextBox ID="txtPartCode" runat="server" CssClass="form-control" />
                                            </div>
                                            <div class="form-group">
                                                <label>Name <span class="text-danger">*</span></label>
                                                <asp:TextBox ID="txtName" runat="server" CssClass="form-control" />
                                                <asp:RequiredFieldValidator ID="rfvName" runat="server"
                                                    ControlToValidate="txtName" ValidationGroup="AddJigMaterial"
                                                    ErrorMessage="Name is required" CssClass="text-danger" Display="Dynamic" />
                                            </div>
                                            <div class="form-group">
                                                <label>Brand</label>
                                                <asp:TextBox ID="txtBrand" runat="server" CssClass="form-control" />
                                            </div>
                                            <div class="form-group">
                                                <label>Model</label>
                                                <asp:TextBox ID="txtModel" runat="server" CssClass="form-control" />
                                            </div>
                                            
                                        </div>

                                        <!-- Row 3 -->
                                        <div class="form-section">
                                            <div class="form-group">
                                                <label>Supplier</label>
                                                <asp:TextBox ID="txtSupplier" runat="server" CssClass="form-control" />
                                            </div>
                                            <div id="divAddCustom" runat="server" class="filter-group">
                                                <label>Custom</label>
                                                <asp:DropDownList ID="ddlAddCustom" runat="server" CssClass="form-select">
                                                    <asp:ListItem Value="">-- Select Customize --</asp:ListItem>
                                                    <asp:ListItem Value="YES">YES</asp:ListItem>
                                                    <asp:ListItem Value="NO">NO</asp:ListItem>
                                                </asp:DropDownList>
                                                 <asp:RequiredFieldValidator ID="rfvStatus" runat="server"
                                                     ControlToValidate="ddlAddCustom" InitialValue=""
                                                     ValidationGroup="AddJigMaterial"
                                                     ErrorMessage="Please fill the Customize" CssClass="text-danger" Display="Dynamic" />
                                            </div>
                                            <div class="form-group">
                                                <label>Price</label>
                                                <asp:TextBox ID="txtPrice" runat="server" CssClass="form-control" />
                                            </div>
                                        </div>

                                        <!-- Row 4 -->
                                        <div class="form-section">
                                            <div class="form-group">
                                                <label>Picture (jpg/png) <span class="text-muted">(optional)</span></label>
                                                <input type="file" id="filePicture" accept="image/*" class="form-control" />
                                                <div id="picStatus" class="upload-status">No file uploaded.</div>
                                            </div>
                                            <div class="form-group">
                                                <label>Drawing File (pdf/dwg/zip) <span class="text-muted">(optional)</span></label>
                                                <div class="preview-box">
                                                    <i class="fas fa-file-lines fa-2x text-secondary"></i>
                                                    <div>
                                                        <input type="file" id="fileDrawing" accept=".pdf,.dwg,.zip,.rar" class="form-control" />
                                                        <div id="drawStatus" class="upload-status">No file uploaded.</div>
                                                    </div>
                                                </div>
                                            </div>
                                        </div>

                                        <!-- Actions -->
                                        <div class="form-section">
                                            <div class="form-group">
                                                <asp:Button ID="btnAdd" runat="server" Text="Save Material"
                                                    CssClass="btn btn-success"
                                                    ValidationGroup="AddJigMaterial"
                                                    OnClick="btnAdd_Click" />
                                                <button id="closeModal" type="button" class="btn btn-danger">Cancel</button>
                                            </div>
                                        </div>

                                    </ContentTemplate>

                                    <Triggers>
                                        <asp:AsyncPostBackTrigger ControlID="btnAdd" EventName="Click" />
                                    </Triggers>
                                </asp:UpdatePanel>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- STEP -->
                <asp:Panel ID="pnlInstruction" runat="server">
                    <div class="accordion-card">
                        <div class="accordion accordion-flush" id="instructionAccordion">
                            <div class="accordion-item">
                                <h2 class="accordion-header">
                                    <button class="accordion-button collapsed" type="button" data-bs-toggle="collapse" data-bs-target="#instructionCollapse" aria-expanded="false" aria-controls="instructionCollapse">
                                        <span class="accordion-icon"><i class="fas fa-info"></i></span>
                                        How to Use Jig Material Page
                                    </button>
                                </h2>
                                <div id="instructionCollapse" class="accordion-collapse collapse" data-bs-parent="#instructionAccordion">
                                    <div class="accordion-body">
                                        <strong>Step-by-step guide:</strong>
                                        <ul class="instruction-list">
                                            <li><span class="badge-info">Step 1</span> Click <strong>Add New ISD</strong> to add new ISD data</li>
                                            <li><span class="badge-info">Step 2</span> Use <strong>Filter</strong> to filter the data that will be displayed</li>
                                            <li><span class="badge-info">Step 3</span> Click <strong>Detail</strong> button on the row you want to see the detail data</li>
                                            <li><span class="badge-info">Step 4</span> Click <strong>Edit</strong> button on the row you want to modify</li>
                                            <li><span class="badge-info">Step 5</span> Update the values and click <strong>Update</strong> to save or <strong>Cancel</strong> to discard</li>
                                            <li><span class="badge-info">Step 6</span> Click <strong>Delete</strong> button on the row you want to delete</li>
                                        </ul>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </asp:Panel>

                <!-- FILTER + SEARCH  -->
                <asp:UpdatePanel ID="upMain" runat="server" ChildrenAsTriggers="true" UpdateMode="Conditional">
                    <ContentTemplate>

                        <div class="cards-row">
                            <!-- FILTER PANEL -->
                            <asp:Panel ID="pnlFilter" runat="server">
                                <div class="content-card">
                                    <h3 class="content-card-title"><i class="fas fa-filter"></i>Filter</h3>
                                    <div class="filter-section">
                                        <div id="divFilterSupplier" runat="server" class="filter-group">
                                            <label>Supplier</label>
                                            <asp:DropDownList ID="ddlFilterSupplier" runat="server" CssClass="form-select" AppendDataBoundItems="true" AutoPostBack="true" OnSelectedIndexChanged="ddlFilterSupplier_SelectedIndexChanged">
                                                <asp:ListItem Value="">-- Select Supplier --</asp:ListItem>
                                            </asp:DropDownList>
                                        </div>
                                    </div>
                                </div>
                            </asp:Panel>

                            <!-- SEARCH -->
                            <asp:Panel ID="pnlSearchCode" runat="server">
                                <div class="content-card">
                                    <h3 class="content-card-title">
                                        <i class="fas fa-magnifying-glass"></i> Search
                                    </h3>

                                    <div class="filter-section">
                                        <div class="filter-group">
                                            <label>Part Code</label>
                                            <asp:TextBox ID="txtSearchCode" runat="server" CssClass="form-control" placeholder="-- Part Code --"></asp:TextBox>
                                        </div>
                                        <div class="filter-group" style="flex:0 0 auto;">
                                            <asp:Button ID="btnSearchCode" runat="server" Text="Search" CssClass="btn btn-primary" OnClick="btnSearchCode_Click" />
                                            <asp:Button ID="btnClearSearch" runat="server" Text="Clear" CssClass="btn btn-secondary" OnClick="btnClearSearch_Click" CausesValidation="false" />
                                        </div>
                                    </div>
                                </div>
                            </asp:Panel>
                        </div>
                    </ContentTemplate>
                </asp:UpdatePanel>

                <!-- CARD -->
                <asp:UpdatePanel ID="UpdatePanel1" runat="server" UpdateMode="Conditional">
                    <ContentTemplate>
                        <div class="content-card">
                            <h3 class="content-card-title"><i class="fas fa-layer-group"></i> Jig Material</h3>

                            <!-- CARD -->
                            <div class="card-grid">
                                <asp:Repeater ID="rptJigCards" runat="server"
                                              OnItemCommand="rptJigCards_ItemCommand"
                                              OnItemDataBound="rptJigCards_ItemDataBound">
                                    <ItemTemplate>
                                        <div class="jig-card">
                                            <asp:Image ID="imgCard" runat="server" CssClass="jig-card-img" AlternateText="picture" />

                                            <div class="jig-card-body">
                                                <div class="jig-card-title"><%# Convert.ToString(Eval("Name")) %></div>
                                                <div class="jig-card-sub">Part Code: <%# Convert.ToString(Eval("Part_Code")) %></div>
                                                <div class="jig-card-actions">

                                                    <asp:LinkButton ID="btnDetail" runat="server" CssClass="btn btn-primary btn-sm"
                                                        CommandName="Detail"
                                                        CommandArgument='<%# (Convert.ToString(Eval("Part_Code")) & "|" & Convert.ToString(Eval("Name"))) %>'>
                                                        <i class="fas fa-eye"></i> Detail
                                                    </asp:LinkButton>

                                                    <asp:LinkButton ID="btnReq" runat="server" CssClass="btn btn-add btn-link-action btn-sm"
                                                        CommandName="Request"
                                                        CommandArgument='<%# (Convert.ToString(Eval("Part_Code")) & "|" & Convert.ToString(Eval("Name"))) %>'>
                                                        <i class="fas fa-paper-plane"></i> Request
                                                    </asp:LinkButton>
                                                </div>
                                            </div>
                                        </div>
                                    </ItemTemplate>
                                </asp:Repeater>
                            </div>

                            <!-- MODAL DETAIL -->
                            <asp:HiddenField ID="hfDetailOpen" runat="server" Value="0" />
                            <asp:HiddenField ID="hfDetailEditMode" runat="server" Value="0" />
                            <asp:HiddenField ID="hfDetPartCode" runat="server" />
                            <asp:HiddenField ID="hfDetName" runat="server" />

                            <div class="modal" id="detailModal" runat="server">
                                <div class="modal-inner content-card">
                                    <h4 class="modal-title"><i class="fas fa-eye"></i> Material Detail</h4>

                                    <asp:Image ID="imgDetPicture" runat="server" CssClass="detail-img" ImageUrl="~/Assets/img/placeholder.png" AlternateText="Picture" />

                                    <div class="modal-grid">
                                        <div class="form-group"><label>Part Code</label><asp:TextBox ID="txtDetPartCode" runat="server" CssClass="form-control" /></div>
                                        <div class="form-group"><label>Name</label><asp:TextBox ID="txtDetName" runat="server" CssClass="form-control" /></div>
                                        <div class="form-group"><label>Brand</label><asp:TextBox ID="txtDetBrand" runat="server" CssClass="form-control" /></div>
                                        <div class="form-group"><label>Model</label><asp:TextBox ID="txtDetModel" runat="server" CssClass="form-control" /></div>
                                        <div class="form-group"><label>Supplier</label><asp:TextBox ID="txtDetSupplier" runat="server" CssClass="form-control" /></div>
                                        <div class="form-group"><label>Custom</label><asp:TextBox ID="txtDetCustom" runat="server" CssClass="form-control" /></div>
                                        <div class="form-group"><label>Price</label><asp:TextBox ID="txtDetPrice" runat="server" CssClass="form-control" /></div>
                                        <div class="form-group"><label>Drawing File</label><br />
                                            <asp:HyperLink ID="lnkDetDrawing" runat="server" Text="Download" Target="_blank" CssClass="btn btn-secondary btn-sm" />
                                        </div>
                                    </div>

                                    <div class="detail-actions">
                                        <asp:Button ID="btnDetEdit" runat="server" CssClass="btn btn-primary" Text="Edit" OnClick="btnDetEdit_Click" />
                                        <asp:Button ID="btnDetUpdate" runat="server" CssClass="btn btn-success" Text="Update" OnClick="btnDetUpdate_Click" />
                                        <asp:Button ID="btnDetClose" runat="server" CssClass="btn btn-danger" Text="Close" OnClick="btnDetClose_Click" />
                                        <asp:Button ID="btnDetRequest" runat="server" CssClass="btn btn-warning" Text="Request" OnClick="btnDetRequest_Click" />
                                    </div>
                                </div>
                            </div>

                        </div>
                    </ContentTemplate>
                </asp:UpdatePanel>

            </div>
        </div>

    </form>

    <script src="../../Assets/js/bootstrap.bundle.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/echarts@5/dist/echarts.min.js"></script>

    <!-- HEADER -->
    <script>
        window.addEventListener('load', function () {
            var headerFrame = document.getElementById('headerFrame');
            if (headerFrame && headerFrame.contentWindow) {
                headerFrame.contentWindow.postMessage({ type: 'setHeaderInfo', title: 'Jig Material', icon: 'fas fa-screwdriver' }, '*');
            }
        });
    </script>

    <!-- MODAL ADD MATERIAL -->
    <script>
        (function () {
            const openBtn = document.getElementById('openModal');
            const closeBtn = document.getElementById('closeModal');
            const modalEl = document.getElementById('<%= modal.ClientID %>');
            const hfOpen = document.getElementById('<%= hfModalOpen.ClientID %>');

            function openModal() {
                modalEl.classList.add('open');
                hfOpen.value = '1';
            }

            function closeModal() {
                resetAddFormFields();
                modalEl.classList.remove('open');
                hfOpen.value = '0';
            }

            if (openBtn) openBtn.addEventListener('click', openModal);
            if (closeBtn) closeBtn.addEventListener('click', closeModal);

            // Keep state after partial postback
            document.addEventListener('DOMContentLoaded', function () {
                if (hfOpen.value === '1') { modalEl.classList.add('open'); }
            });
            Sys.WebForms.PageRequestManager.getInstance().add_endRequest(function () {
                if (hfOpen.value === '1') { modalEl.classList.add('open'); }
            });

            function resetAddFormFields() {
                try {
                    // TextBox ASP.NET di-embed sebagai <input> biasa; kita cari di dalam modal
                    const inputs = modalEl.querySelectorAll('input[type="text"], textarea, select');
                    inputs.forEach(el => {
                        if (el.tagName.toLowerCase() === 'select') {
                            // Reset dropdown ke nilai pertama jika ada
                            el.selectedIndex = 0;
                        } else {
                            el.value = '';
                        }
                    });

                    // Reset file input (client) + status text
                    const filePic = document.getElementById('filePicture');
                    const fileDraw = document.getElementById('fileDrawing');
                    const picStatus = document.getElementById('picStatus');
                    const drawStatus = document.getElementById('drawStatus');
                    if (filePic) filePic.value = '';
                    if (fileDraw) fileDraw.value = '';
                    if (picStatus) picStatus.textContent = 'No file uploaded.';
                    if (drawStatus) drawStatus.textContent = 'No file uploaded.';

                    // Reset hidden fields (server-bound)
                    const hfPic = document.getElementById('<%= hfPicturePath.ClientID %>');
                    const hfDraw = document.getElementById('<%= hfDrawingPath.ClientID %>');
                    if (hfPic) hfPic.value = '';
                    if (hfDraw) hfDraw.value = '';

                    // Jika kamu punya preview image, pastikan disembunyikan (walau sekarang tidak dipakai)
                    const previewImg = document.getElementById('imgPreview');
                    if (previewImg) {
                        previewImg.src = '';
                        previewImg.style.display = 'none';
                    }
                } catch (e) {
                    console.warn('Reset form error:', e);
                }
            }

            // 1) Tutup dengan ESC
            document.addEventListener('keydown', function (e) {
                // Jika ESC ditekan dan modal sedang terbuka
                if (e.key === 'Escape' || e.keyCode === 27) {
                    if (hfOpen.value === '1') {
                        e.preventDefault();
                        closeModal();
                    }
                }
            });

            // 2) Tutup saat klik di luar modal-inner (klik overlay)
            // Pastikan tidak menutup saat klik di dalam konten modal
            if (modalEl) {
                modalEl.addEventListener('click', function (e) {
                    // Jika target klik adalah overlay (elemen .modal itu sendiri), bukan .modal-inner
                    // kita tutup modal. Periksa dengan closest() untuk menghindari menutup saat klik elemen di dalam .modal-inner
                    const isInsideInner = e.target.closest('.modal-inner');
                    if (!isInsideInner && hfOpen.value === '1') {
                        closeModal();
                    }
                });
            }

            // 3) Pastikan klik di dalam modal-inner tidak menutup (optional guard)
            const modalInner = modalEl.querySelector('.modal-inner');
            if (modalInner) {
                modalInner.addEventListener('click', function (e) {
                    // Mencegah bubbling ke overlay
                    e.stopPropagation();
                });
            }

            // 4) Hubungkan tombol Cancel (yang sudah ada)
            if (closeBtn) {
                closeBtn.addEventListener('click', function (e) {
                    e.preventDefault();
                    closeModal();
                });
            }

            // 5) Jaga state modal setelah partial postback (UpdatePanel)
            // Kalau hfModalOpen=1, tetap tampil
            Sys.WebForms.PageRequestManager.getInstance().add_endRequest(function () {
                if (hfOpen.value === '1') {
                    modalEl.classList.add('open');
                } else {
                    modalEl.classList.remove('open');
                }
            });


        })();

        // ---------- AJAX Upload helper ----------
        async function uploadFile(inputId, statusId, hiddenId, folder) {
            const fileInput = document.getElementById(inputId);
            const statusEl = document.getElementById(statusId);
            const hiddenEl = document.getElementById(hiddenId);
            const f = fileInput.files[0];
            if (!f) return;

            statusEl.textContent = 'Uploading...';
            const formData = new FormData();
            formData.append('file', f);
            formData.append('folder', folder); // 'Pictures' atau 'Drawings'

            try {
                const resp = await fetch('UploadHandler.ashx', { method: 'POST', body: formData });
                if (!resp.ok) throw new Error('Upload failed');
                const data = await resp.json();
                if (data && data.success) {
                    hiddenEl.value = data.path;                  // path untuk DB
                    statusEl.textContent = 'Uploaded: ' + (data.name || f.name);
                    window.showToast('success', 'File uploaded');
                } else {
                    throw new Error(data && data.error ? data.error : 'Upload error');
                }
            } catch (e) {
                statusEl.textContent = 'Error: ' + e.message;
                window.showToast('error', 'Upload failed: ' + e.message);
            }
        }

        // Hook change events (tanpa preview parameter)
        document.getElementById('filePicture')?.addEventListener('change', function () {
            uploadFile('filePicture', 'picStatus', '<%= hfPicturePath.ClientID %>', 'Pictures');
        });
        document.getElementById('fileDrawing')?.addEventListener('change', function () {
            uploadFile('fileDrawing', 'drawStatus', '<%= hfDrawingPath.ClientID %>', 'Drawings');
        });

    </script>

    <!-- MODAL DETAIL -->
    <script>
        (function () {
            // [ADDED] helper: disable body scroll without changing visual position
            let _scrollY = 0;
            function lockBodyScroll() {
                _scrollY = window.scrollY || window.pageYOffset || 0;
                document.body.style.position = 'fixed';
                document.body.style.top = `-${_scrollY}px`;
                document.body.style.left = '0';
                document.body.style.right = '0';
                document.body.style.width = '100%';
            }
            function unlockBodyScroll() {
                document.body.style.position = '';
                document.body.style.top = '';
                document.body.style.left = '';
                document.body.style.right = '';
                document.body.style.width = '';
                window.scrollTo(0, _scrollY || 0);
            }

            // fresh references every time (prevent stale)
            function getModalEl() {
                return document.getElementById('<%= detailModal.ClientID %>');
            }
            function getHfOpen() {
                return document.getElementById('<%= hfDetailOpen.ClientID %>');
            }
            function getHfEdit() {
                return document.getElementById('<%= hfDetailEditMode.ClientID %>');
            }

            function openModal() {
                const modalEl = getModalEl();
                const hfOpen = getHfOpen();
                if (!modalEl || !hfOpen) return;
                modalEl.classList.add('open');
                hfOpen.value = '1';
                lockBodyScroll();
            }
            function closeModal() {
                const modalEl = getModalEl();
                const hfOpen = getHfOpen();
                if (!modalEl || !hfOpen) return;
                modalEl.classList.remove('open');
                hfOpen.value = '0';
                unlockBodyScroll();
            }

            // [CHANGED] bind handlers (overlay click close is disabled while editing)
            function bindDetailModalHandlers() {
                const modalEl = getModalEl();
                const hfOpen = getHfOpen();
                if (!modalEl || !hfOpen) return;

                // --- ESC handler (opsional: blok ESC saat edit) ---
                function escHandler(e) {
                    const hfOpenNow = getHfOpen();
                    const hfEditNow = getHfEdit();
                    const isOpen = hfOpenNow && hfOpenNow.value === '1';
                    const isEdit = hfEditNow && hfEditNow.value === '1';
                    if ((e.key === 'Escape' || e.keyCode === 27) && isOpen) {
                        // [CHANGED] jika sedang edit, jangan tutup dengan ESC
                        if (isEdit) {
                            e.preventDefault();
                            return;
                        }
                        e.preventDefault();
                        closeModal();
                    }
                }
                if (!window.__detailEscBound) {
                    document.addEventListener('keydown', escHandler, false);
                    window.__detailEscBound = true;
                }

                // --- Klik overlay (jangan tutup saat edit) ---
                if (modalEl.__overlayHandler) {
                    modalEl.removeEventListener('click', modalEl.__overlayHandler);
                }
                modalEl.__overlayHandler = function (e) {
                    const hfOpenNow = getHfOpen();
                    const hfEditNow = getHfEdit();
                    const inside = e.target.closest('.modal-inner');
                    const isOpen = hfOpenNow && hfOpenNow.value === '1';
                    const isEdit = hfEditNow && hfEditNow.value === '1';

                    // Klik di luar konten (overlay)
                    if (!inside && isOpen) {
                        // [CHANGED] Saat Edit => JANGAN tutup
                        if (isEdit) {
                            e.preventDefault();
                            e.stopPropagation();
                            return;
                        }
                        closeModal();
                    }
                };
                modalEl.addEventListener('click', modalEl.__overlayHandler, false);

                // --- Enter untuk Update saat Edit ---
                if (modalEl.__enterHandler) {
                    modalEl.removeEventListener('keydown', modalEl.__enterHandler, true);
                }
                modalEl.__enterHandler = function (e) {
                    // hanya tangkap keydown dari field input/textarea/select
                    const tag = (e.target && e.target.tagName) ? e.target.tagName.toLowerCase() : '';
                    const isEditableTarget = /^(input|textarea|select)$/i.test(tag);
                    if (!isEditableTarget) return;

                    const hfEditNow = getHfEdit();
                    const isEdit = hfEditNow && hfEditNow.value === '1';
                    const key = e.key || e.keyCode;

                    // Abaikan jika dalam proses IME composition (untuk user JP/CN/KR)
                    if (e.isComposing) return;

                    if (isEdit && (key === 'Enter' || key === 13)) {
                        e.preventDefault();
                        e.stopPropagation();
                        const btnUpd = document.getElementById('<%= btnDetUpdate.ClientID %>');
                        if (btnUpd) {
                            // [ADDED] Trigger update -> server-side akan SetDetailEditMode(False)
                            btnUpd.click();
                        }
                    }
                };
                // gunakan capture 'true' agar lebih dulu menangkap sebelum bubbling ke form/asp
                modalEl.addEventListener('keydown', modalEl.__enterHandler, true);
            }

            // ensure binding on initial load and after every async postback
            function safeInit() {
                bindDetailModalHandlers();
                const modalEl = getModalEl();
                const hfOpen = getHfOpen();
                if (modalEl && hfOpen) {
                    if (hfOpen.value === '1') {
                        modalEl.classList.add('open');
                        lockBodyScroll();
                    } else {
                        modalEl.classList.remove('open');
                        unlockBodyScroll();
                    }
                }
            }

            // Initial after DOM ready
            if (document.readyState === 'loading') {
                document.addEventListener('DOMContentLoaded', safeInit);
            } else {
                safeInit();
            }

            // partial postback (UpdatePanel)
            if (window.Sys && Sys.WebForms && Sys.WebForms.PageRequestManager) {
                var prm = Sys.WebForms.PageRequestManager.getInstance();
                prm.add_pageLoaded(function () {
                    safeInit();
                });
            }

            // expose if needed
            window.__openDetailModal = openModal;
            window.__closeDetailModal = closeModal;
        })();
    </script>

</body>
</html>
