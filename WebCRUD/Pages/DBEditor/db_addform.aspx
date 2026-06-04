<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="db_addform.aspx.vb" Inherits="WebCRUD.db_addform" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>Add Form Parameter</title>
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

    .content-card {
        background: white;
        border-radius: 12px;
        padding: 24px;
        box-shadow: rgba(0, 0, 0, 0.05) 0px 1px 2px 0px;
        margin-bottom: 12px;
    }

    .content-card-title {
        font-size: 18px;
        font-weight: 600;
        color: #0f172a;
        margin-bottom: 20px;
        display: flex;
        align-items: center;
        gap: 8px;
    }

    .content-card-title i {
        color: #10b981;
        font-size: 20px;
    }

    .form-section {
        margin-bottom: 24px;
    }

    .section-title {
        font-size: 15px;
        font-weight: 600;
        color: #0f172a;
        margin-bottom: 16px;
        padding-bottom: 8px;
        border-bottom: 2px solid #e2e8f0;
    }

    .form-row {
        display: grid;
        grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
        gap: 16px;
        margin-bottom: 16px;
    }

    .form-group {
        display: flex;
        flex-direction: column;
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
        padding: 10px 12px;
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

    .btn {
        padding: 10px 24px;
        border-radius: 8px;
        border: none;
        cursor: pointer;
        font-weight: 500;
        font-size: 14px;
        transition: all 0.2s ease;
        display: inline-flex;
        align-items: center;
        gap: 8px;
    }

    .btn:hover {
        transform: translateY(-1px);
        box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1);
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

    .form-actions {
        display: flex;
        gap: 12px;
        justify-content: flex-end;
        margin-top: 24px;
        padding-top: 20px;
        border-top: 2px solid #e2e8f0;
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

    @media (max-width: 768px) {
        .content-wrapper {
            padding: 12px;
        }

        .form-row {
            grid-template-columns: 1fr;
        }

        .breadcrumb-card {
            flex-direction: column;
            align-items: flex-start;
        }

        .breadcrumb-actions {
            width: 100%;
            justify-content: flex-start;
        }

        .btn-link-action {
            font-size: 11px;
            padding: 6px 12px;
        }
    }
</style>
</head>
<body>
    <form id="form1" runat="server">
        <asp:ScriptManager ID="ScriptManager1" runat="server"></asp:ScriptManager>
        <iframe src="../../UserControls/header.aspx" class="header-frame" id="headerFrame"></iframe>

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
                <div class="breadcrumb-card">
                    <div class="breadcrumb-wrapper">
                        <nav aria-label="breadcrumb">
                            <ol class="breadcrumb">
                                <li class="breadcrumb-item"><a href="#">Home</a></li>
                                <li class="breadcrumb-item"><a href="sa_parameter.aspx">SA Line</a></li>
                                <li class="breadcrumb-item active" aria-current="page">Add Parameter</li>
                            </ol>
                        </nav>
                    </div>
                    <div class="breadcrumb-actions">
                        <a href="sa_parameter.aspx" class="btn-link-action btn-edit-base">
                            <i class="fas fa-arrow-left"></i>Back to Parameter
                        </a>
                    </div>
                </div>

                <div class="content-card">
                    <h3 class="content-card-title"><i class="fas fa-plus-circle"></i>Add New Parameter</h3>

                    <div class="form-section">
                        <div class="section-title">Basic Information</div>
                        <div class="form-row">
                            <div class="form-group">
                                <label>Prod ID <span style="color: red;">*</span></label>
                                <asp:TextBox ID="txtProdID" runat="server" CssClass="form-control" placeholder="Enter Prod ID"></asp:TextBox>
                            </div>
                            <div class="form-group">
                                <label>Commercial Reference <span style="color: red;">*</span></label>
                                <asp:TextBox ID="txtCommercialReference" runat="server" CssClass="form-control" placeholder="Enter Commercial Reference"></asp:TextBox>
                            </div>
                            <div class="form-group">
                                <label>Sequence <span style="color: red;">*</span></label>
                                <asp:TextBox ID="txtSequence" runat="server" CssClass="form-control" placeholder="Enter Sequence"></asp:TextBox>
                            </div>
                            <div class="form-group">
                                <label>Cavity ID <span style="color: red;">*</span></label>
                                <asp:TextBox ID="txtCavityID" runat="server" CssClass="form-control" placeholder="Enter Cavity ID"></asp:TextBox>
                            </div>
                        </div>
                    </div>

                    <div class="form-section">
                        <div class="section-title">C1 Parameters</div>
                        <div class="form-row">
                            <div class="form-group">
                                <label>C1SV</label>
                                <asp:TextBox ID="txtC1SV" runat="server" CssClass="form-control" Text="0" TextMode="Number"></asp:TextBox>
                            </div>
                            <div class="form-group">
                                <label>C1SC</label>
                                <asp:TextBox ID="txtC1SC" runat="server" CssClass="form-control" Text="0" TextMode="Number"></asp:TextBox>
                            </div>
                            <div class="form-group">
                                <label>C1SB</label>
                                <asp:TextBox ID="txtC1SB" runat="server" CssClass="form-control" Text="0" TextMode="Number"></asp:TextBox>
                            </div>
                        </div>
                    </div>

                    <div class="form-section">
                        <div class="section-title">C2 Parameters</div>
                        <div class="form-row">
                            <div class="form-group">
                                <label>C2SV</label>
                                <asp:TextBox ID="txtC2SV" runat="server" CssClass="form-control" Text="0" TextMode="Number"></asp:TextBox>
                            </div>
                            <div class="form-group">
                                <label>C2SC</label>
                                <asp:TextBox ID="txtC2SC" runat="server" CssClass="form-control" Text="0" TextMode="Number"></asp:TextBox>
                            </div>
                            <div class="form-group">
                                <label>C2SB</label>
                                <asp:TextBox ID="txtC2SB" runat="server" CssClass="form-control" Text="0" TextMode="Number"></asp:TextBox>
                            </div>
                        </div>
                    </div>

                    <div class="form-section">
                        <div class="section-title">C3 Parameters</div>
                        <div class="form-row">
                            <div class="form-group">
                                <label>C3SV</label>
                                <asp:TextBox ID="txtC3SV" runat="server" CssClass="form-control" Text="0" TextMode="Number"></asp:TextBox>
                            </div>
                            <div class="form-group">
                                <label>C3SC</label>
                                <asp:TextBox ID="txtC3SC" runat="server" CssClass="form-control" Text="0" TextMode="Number"></asp:TextBox>
                            </div>
                            <div class="form-group">
                                <label>C3SB</label>
                                <asp:TextBox ID="txtC3SB" runat="server" CssClass="form-control" Text="0" TextMode="Number"></asp:TextBox>
                            </div>
                        </div>
                    </div>

                    <div class="form-section">
                        <div class="section-title">C4 Parameters</div>
                        <div class="form-row">
                            <div class="form-group">
                                <label>C4SV</label>
                                <asp:TextBox ID="txtC4SV" runat="server" CssClass="form-control" Text="0" TextMode="Number"></asp:TextBox>
                            </div>
                            <div class="form-group">
                                <label>C4SC</label>
                                <asp:TextBox ID="txtC4SC" runat="server" CssClass="form-control" Text="0" TextMode="Number"></asp:TextBox>
                            </div>
                            <div class="form-group">
                                <label>C4SB</label>
                                <asp:TextBox ID="txtC4SB" runat="server" CssClass="form-control" Text="0" TextMode="Number"></asp:TextBox>
                            </div>
                        </div>
                    </div>

                    <div class="form-section">
                        <div class="section-title">C5 Parameters</div>
                        <div class="form-row">
                            <div class="form-group">
                                <label>C5SV</label>
                                <asp:TextBox ID="txtC5SV" runat="server" CssClass="form-control" Text="0" TextMode="Number"></asp:TextBox>
                            </div>
                            <div class="form-group">
                                <label>C5SC</label>
                                <asp:TextBox ID="txtC5SC" runat="server" CssClass="form-control" Text="0" TextMode="Number"></asp:TextBox>
                            </div>
                            <div class="form-group">
                                <label>C5SB</label>
                                <asp:TextBox ID="txtC5SB" runat="server" CssClass="form-control" Text="0" TextMode="Number"></asp:TextBox>
                            </div>
                        </div>
                    </div>

                    <div class="form-section">
                        <div class="section-title">C6 Parameters</div>
                        <div class="form-row">
                            <div class="form-group">
                                <label>C6SV</label>
                                <asp:TextBox ID="txtC6SV" runat="server" CssClass="form-control" Text="0" TextMode="Number"></asp:TextBox>
                            </div>
                            <div class="form-group">
                                <label>C6SC</label>
                                <asp:TextBox ID="txtC6SC" runat="server" CssClass="form-control" Text="0" TextMode="Number"></asp:TextBox>
                            </div>
                            <div class="form-group">
                                <label>C6SB</label>
                                <asp:TextBox ID="txtC6SB" runat="server" CssClass="form-control" Text="0" TextMode="Number"></asp:TextBox>
                            </div>
                        </div>
                    </div>

                    <div class="form-section">
                        <div class="section-title">C7 Parameters</div>
                        <div class="form-row">
                            <div class="form-group">
                                <label>C7SV</label>
                                <asp:TextBox ID="txtC7SV" runat="server" CssClass="form-control" Text="0" TextMode="Number"></asp:TextBox>
                            </div>
                            <div class="form-group">
                                <label>C7SC</label>
                                <asp:TextBox ID="txtC7SC" runat="server" CssClass="form-control" Text="0" TextMode="Number"></asp:TextBox>
                            </div>
                            <div class="form-group">
                                <label>C7SB</label>
                                <asp:TextBox ID="txtC7SB" runat="server" CssClass="form-control" Text="0" TextMode="Number"></asp:TextBox>
                            </div>
                        </div>
                    </div>

                    <div class="form-section">
                        <div class="section-title">Industrial Parameters</div>
                        <div class="form-row">
                            <div class="form-group">
                                <label>C1SV Indus</label>
                                <asp:TextBox ID="txtC1SV_Indus" runat="server" CssClass="form-control" placeholder="Enter C1SV Indus"></asp:TextBox>
                            </div>
                            <div class="form-group">
                                <label>C1SC Indus</label>
                                <asp:TextBox ID="txtC1SC_Indus" runat="server" CssClass="form-control" Text="0" TextMode="Number"></asp:TextBox>
                            </div>
                            <div class="form-group">
                                <label>C1SB Indus</label>
                                <asp:TextBox ID="txtC1SB_Indus" runat="server" CssClass="form-control" Text="0" TextMode="Number"></asp:TextBox>
                            </div>
                            <div class="form-group">
                                <label>C4SV Indus</label>
                                <asp:TextBox ID="txtC4SV_Indus" runat="server" CssClass="form-control" Text="0" TextMode="Number"></asp:TextBox>
                            </div>
                            <div class="form-group">
                                <label>C4SC Indus</label>
                                <asp:TextBox ID="txtC4SC_Indus" runat="server" CssClass="form-control" Text="0" TextMode="Number"></asp:TextBox>
                            </div>
                            <div class="form-group">
                                <label>C4SB Indus</label>
                                <asp:TextBox ID="txtC4SB_Indus" runat="server" CssClass="form-control" Text="0" TextMode="Number"></asp:TextBox>
                            </div>
                        </div>
                    </div>

                    <div class="form-actions">
                        <asp:Button ID="btnSave" runat="server" Text="Save Parameter" CssClass="btn btn-success" OnClick="btnSave_Click" />
                        <asp:Button ID="btnCancel" runat="server" Text="Cancel" CssClass="btn btn-secondary" OnClick="btnCancel_Click" />
                    </div>
                </div>
            </div>
        </div>
    </form>
</body>
</html>
