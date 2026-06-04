<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="productline.aspx.vb" Inherits="WebCRUD.productline" EnableEventValidation="false" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>Product Line Editor</title>

    <%-- ── ANTI-FLASH ── --%>
    <script>
        (function () {
            var t = localStorage.getItem('mfg-theme') || 'light';
            var h = document.documentElement;
            h.setAttribute('data-theme', t);
            h.style.background = t === 'dark' ? '#0a0f1e' : '#f0f4f8';
            h.style.colorScheme = t === 'dark' ? 'dark' : 'light';
        })();
    </script>

    <link href="../../Assets/css/bootstrap.min.css" rel="stylesheet" />
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" />
    <link rel="preconnect" href="https://fonts.googleapis.com" />
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin="true" />
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@300;400;500;600;700&family=JetBrains+Mono:wght@400;500&display=swap" rel="stylesheet" />
    <link href="https://cdnjs.cloudflare.com/ajax/libs/select2/4.0.13/css/select2.min.css" rel="stylesheet" />
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons/font/bootstrap-icons.css"/>
    <link rel="stylesheet" href="../../Assets/css/mfg-theme.css" />
    <style>
        /* Instant theme transition - no reload, no flash */
        html, body {
            transition: background .25s ease, color .25s ease !important;
        }

        /* ══ HISTORY MODAL ══ */
        .mfg-modal{background:rgba(10,15,30,.62);backdrop-filter:blur(7px);position:fixed;inset:0;z-index:-1;display:flex;align-items:center;justify-content:center;opacity:0;pointer-events:none;transition:opacity .2s;}
        .mfg-modal.open{opacity:1;z-index:9100;pointer-events:auto;}
        .mbox{background:var(--bg-surface,#fff);border:1px solid var(--border,#e2e8f0);border-radius:12px;box-shadow:0 20px 60px rgba(0,0,0,.18);width:96%;max-width:680px;max-height:90vh;overflow-y:auto;padding:22px 26px;transform:translateY(10px);transition:transform .2s;}
        .mfg-modal.open .mbox{transform:translateY(0);}
        .mbox-wide{max-width:980px;}
        .mhdr{display:flex;align-items:center;justify-content:space-between;border-bottom:1px solid var(--border,#e2e8f0);padding-bottom:12px;margin-bottom:18px;}
        .mhdr-l{display:flex;align-items:center;gap:10px;}
        .mhdr-ic{width:34px;height:34px;border-radius:8px;display:flex;align-items:center;justify-content:center;font-size:15px;}
        .ic-gray{background:rgba(148,163,184,.12);color:#64748b;}
        .mhdr h4{margin:0;font-size:15px;font-weight:700;color:var(--tx-pri,#1e293b);}
        .msub{font-size:11px;color:var(--tx-muted,#94a3b8);margin-top:1px;}
        .mbtn-x{background:none;border:none;cursor:pointer;color:var(--tx-muted,#94a3b8);font-size:18px;padding:2px 6px;border-radius:6px;transition:all .15s;line-height:1;}
        .mbtn-x:hover{color:var(--tx-pri,#1e293b);background:var(--bg-surface2,#f1f5f9);}
        .mftr{border-top:1px solid var(--border,#e2e8f0);padding-top:14px;margin-top:18px;display:flex;justify-content:flex-end;gap:8px;}
        .hist-tbl{width:100%;font-size:11px;border-collapse:collapse;}
        .hist-tbl th{background:var(--bg-surface2,#f8fafc);color:var(--tx-muted,#94a3b8);font-size:10px;text-transform:uppercase;letter-spacing:.05em;padding:8px 10px;border-bottom:1px solid var(--border,#e2e8f0);position:sticky;top:0;white-space:nowrap;}
        .hist-tbl td{padding:7px 10px;border-bottom:1px solid var(--border,#e2e8f0);color:var(--tx-pri,#1e293b);vertical-align:top;}
        .hist-tbl tr:last-child td{border-bottom:none;}
        .hist-tbl tbody tr:nth-child(odd){background:rgba(248,250,252,.5);}
        .hist-tbl tbody tr:hover{background:var(--row-hover,rgba(0,212,170,.05))!important;}
        .hist-scroll{max-height:52vh;overflow-y:auto;border:1px solid var(--border,#e2e8f0);border-radius:8px;}
        .hbadge{padding:2px 8px;border-radius:100px;font-size:10px;font-weight:700;}
        .hb-add{background:rgba(0,212,170,.12);color:#00d4aa;}
        .hb-edit{background:rgba(0,151,255,.12);color:#0097ff;}
        .hb-delete{background:rgba(239,68,68,.12);color:#ef4444;}
        .hist-empty{text-align:center;padding:28px;color:var(--tx-muted,#94a3b8);font-size:13px;}
        .hist-filter-bar{display:flex;flex-direction:column;gap:8px;margin-bottom:10px;}
        .hist-filter-search{position:relative;}
        .hist-filter-ico{position:absolute;left:10px;top:50%;transform:translateY(-50%);color:var(--tx-muted,#94a3b8);font-size:13px;pointer-events:none;}
        .hist-filter-search input{width:100%;box-sizing:border-box;padding:8px 10px 8px 32px;font-size:12.5px;border:1px solid var(--border,#e2e8f0);border-radius:8px;background:var(--bg-surface2,#f8fafc);color:var(--tx-pri,#1e293b);outline:none;font-family:inherit;transition:border-color .18s,box-shadow .18s;}
        .hist-filter-search input:focus{border-color:#00d4aa;box-shadow:0 0 0 3px rgba(0,212,170,.1);}
        .hist-filter-dates{display:flex;align-items:center;gap:8px;flex-wrap:wrap;}
        .hist-date-lbl{font-size:11px;font-weight:700;color:var(--tx-muted,#94a3b8);text-transform:uppercase;letter-spacing:.05em;white-space:nowrap;display:flex;align-items:center;gap:4px;}
        .hist-filter-dates input[type=date]{padding:6px 10px;font-size:12px;border:1px solid var(--border,#e2e8f0);border-radius:8px;background:var(--bg-surface2,#f8fafc);color:var(--tx-pri,#1e293b);outline:none;font-family:inherit;flex:1;min-width:130px;transition:border-color .18s;}
        .hist-filter-dates input[type=date]:focus{border-color:#00d4aa;box-shadow:0 0 0 3px rgba(0,212,170,.1);}
        [data-theme="dark"] .hist-filter-dates input[type=date]{color-scheme:dark;}
        .hist-date-clear{background:none;border:1px solid var(--border,#e2e8f0);color:var(--tx-muted,#94a3b8);border-radius:8px;padding:5px 9px;cursor:pointer;font-size:13px;transition:all .15s;}
        .hist-date-clear:hover{border-color:#ef4444;color:#ef4444;background:rgba(239,68,68,.08);}
        .btn-export{background:rgba(0,168,90,.1);color:#00a85a;border:1px solid rgba(0,168,90,.25);border-radius:8px;padding:7px 14px;font-size:12.5px;font-weight:600;font-family:inherit;cursor:pointer;display:inline-flex;align-items:center;gap:6px;transition:all .15s;}
        .btn-export:hover{background:rgba(0,168,90,.18);}
    </style>
    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/select2/4.0.13/js/select2.min.js"></script>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/xlsx/0.18.5/xlsx.full.min.js"></script>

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

        <div class="content-wrapper">
            <div class="container-fluid">

                <!-- INSTRUCTIONS -->
                <asp:Panel ID="pnlInstruction" runat="server">
                    <div class="accordion-card">
                        <div class="accordion accordion-flush" id="instructionAccordion">
                            <div class="accordion-item">
                                <h2 class="accordion-header">
                                    <button class="accordion-button collapsed" type="button" data-bs-toggle="collapse" data-bs-target="#instructionCollapse" aria-expanded="false" aria-controls="instructionCollapse">
                                        <span class="accordion-icon"><i class="fas fa-info"></i></span>
                                        Work Instructions
                                    </button>
                                </h2>
                                <div id="instructionCollapse" class="accordion-collapse collapse" data-bs-parent="#instructionAccordion">
                                    <div class="accordion-body">
                                        <!-- Baris judul kiri & tombol kanan -->
                                        <div class="d-flex justify-content-between align-items-start">
                                            <h7 class="mb-0 fw-bold">Step-by-step guide:</h7>
                                            <button type="button" class="btn btn-primary btn-sml rounded-pill ms-3" onclick="showPDF()">Work Instructions</button>
                                        </div>
                                      
                                        <ul class="instruction-list">
                                            <li><span class="badge-info">Step 1</span> Click <strong>Add Product</strong> to add new Product data</li>
                                            <li><span class="badge-info">Step 2</span> Use <strong>Filter</strong> to filter the data that will be displayed</li>
                                            <li><span class="badge-info">Step 3</span> Use <strong>Search</strong> to search based on column that choosed then the data will be displayed</li>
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

                <!-- UPPER -->
                <div class="breadcrumb-card">
                    <div class="breadcrumb-wrapper">
                        <nav aria-label="breadcrumb">
                            <ol class="breadcrumb">
                                <li class="breadcrumb-item"><a href="../Home/home.aspx">Home</a></li>
                                <li class="breadcrumb-item active" aria-current="page">Product Line</li>
                            </ol>
                        </nav>
                    </div>

                    <!-- MODAL HISTORY button -->
                    <div class="breadcrumb-actions">
                        <asp:HiddenField ID="hfModalOpen" runat="server" Value="0" />
                        <button type="button" class="btn btn-primary" onclick="openHistoryModal()">
                            <i class="bi bi-clock-history"></i> Change Log
                        </button>

                    </div>

                </div>

                <div class="cards-row1">
                    <!-- FILTER -->
                    <asp:Panel ID="pnlFilterProduct" runat="server">
                        <div class="content-card">
                            <div class="table-toolbar">
                                <div class="table-toolbar-title"><h3 class="content-card-title"><i class="bi bi-funnel-fill"></i>Filter Product</h3></div>
                                <div class="table-toolbar-actions">
                                    
                                </div>
                            </div>

                            <div class="filter-section">

                                <div id="divFilterProductLine" runat="server" class="filter-group">
                                    <label>Line</label>
                                    <asp:DropDownList ID="ddlFilterProductLine" runat="server" CssClass="form-select" AppendDataBoundItems="true" AutoPostBack="true" OnSelectedIndexChanged="ddlFilterProductLine_SelectedIndexChanged">
                                        <asp:ListItem Value="">-- Select Line --</asp:ListItem>
                                    </asp:DropDownList>
                                </div>

                                <div id="divFilterProductFamily" runat="server" class="filter-group">
                                    <label>Family</label>
                                    <asp:DropDownList ID="ddlFilterProductFamily" runat="server" CssClass="form-select" AppendDataBoundItems="true" AutoPostBack="true" OnSelectedIndexChanged="ddlFilterProductFamily_SelectedIndexChanged">
                                        <asp:ListItem Value="">-- Select Family --</asp:ListItem>
                                    </asp:DropDownList>
                                </div> 

                            </div>
                        </div>
                    </asp:Panel>

                    <!-- SEARCH -->
                    <asp:Panel ID="pnlSearchProduct" runat="server">
                        <div class="content-card">
                            <h3 class="content-card-title">
                                <i class="bi bi-search"></i> Search
                            </h3>
                            <div class="filter-section">
                                <div class="filter-group">
                                    <label>Column</label>
                                    <asp:DropDownList ID="ddlColumnSearchProduct" runat="server" CssClass="form-select" AppendDataBoundItems="true" AutoPostBack="true" OnSelectedIndexChanged="ddlColumnSearchProduct_SelectedIndexChanged">
                                        <asp:ListItem Value="">-- Select Column --</asp:ListItem>
                                    </asp:DropDownList>
                                </div>
                                <div class="filter-group">
                                    <label>Search</label>
                                    <asp:TextBox ID="txtColumnSearchProduct" runat="server" CssClass="form-control" placeholder="Search"></asp:TextBox>
                                </div>
                                <div class="filter-group mt-4" style="flex:0 0 auto;">
                                    <asp:Button ID="btnSearchColumnProduct" runat="server" Text="Search" CssClass="btn btn-primary" OnClick="btnSearchColumnProduct_Click" />
                                    <asp:Button ID="btnClearSearchProduct" runat="server" Text="Clear" CssClass="btn btn-secondary" OnClick="btnClearSearchProduct_Click" CausesValidation="false" />
                                </div>
                            </div>
                        </div>
                    </asp:Panel>

                    <!-- ADD PRODUCT -->
                    <div class="breadcrumb-actions">

                        <a id="openModalAddProduct" class="btn-link-action btn-add" style="height:100%" onclick="openModalAddProduct(); return false;">
                          <i class="fas fa-plus-circle"></i> Add New Product
                        </a>

                        <!-- MODAL ADD PRODUCT -->
                        <div id="modalAddProduct" class="modal">
                            <div class="modal-inner" onclick="event.stopPropagation()">
                                <div class="modal-title">
                                    <div class="modal-title-left"><i class="fas fa-plus-circle text-success"></i> Add New Product</div>
                                    <button class="modal-close-x" type="button" onclick="modalClose('modalAddProduct')"><i class="bi bi-x-lg"></i></button>
                                </div>

                                <div class="modal-grid-3col">

                                    <div class="form-group">
                                        <label>Product ID</label>
                                        <asp:TextBox ID="txtAddProductID" runat="server" CssClass="form-control"></asp:TextBox>
                                    </div>

                                    <div class="form-group">
                                        <label>Ref Name</label>
                                        <asp:TextBox ID="txtAddRefName" runat="server" CssClass="form-control"></asp:TextBox>
                                    </div>

                                    <div class="form-group mb-3">
                                        <label>Family</label>
                                        <asp:DropDownList ID="ddlFamilyAdd" runat="server" CssClass="form-select select2" AutoPostBack="false"></asp:DropDownList>
                                    </div>

                                    <!-- LINE CHECKBOX LIST -->
                                    <div class="form-group" style="grid-column: span 2;">
                                        <label>Line</label>
                                        <asp:CheckBoxList ID="cblAddLines" runat="server"
                                            CssClass="cbl-lines-table"
                                            RepeatLayout="Table"
                                            RepeatDirection="Horizontal"
                                            RepeatColumns="6">
                                        </asp:CheckBoxList>
                                    </div>

                                </div>

                                <div class="detail-actions">
                                    <asp:Button ID="btnSaveAddProduct" runat="server" Text="Save" CssClass="btn btn-success mt-3" OnClick="btnSaveAddProduct_Click" />
                                    <button type="button" class="btn btn-secondary mt-3" onclick="closeModalAddProduct()">Cancel</button>
                                </div>

                            </div>
                        </div>

                    </div>
                </div> 

                <!-- SHOW TABLE -->
                <div class="content-card mt-3">
                    <div class="table-toolbar">
                        <div class="table-toolbar-title"><h3 class="content-card-title" style="margin-bottom: 0;"><i class="bi bi-grid-fill"></i> Product Line</h3></div>
                        <div class="table-toolbar-actions">
                            <button type="button" class="btn btn-export btn-sm" onclick="exportGridToExcel(null,'ProductLine')">
                                <i class="bi bi-file-earmark-excel"></i> Export Excel
                            </button>
                        </div>
                    </div>

                    <div class="gridview-container" id="gridScrollHost">
                        <asp:UpdatePanel ID="upGridProductLine" runat="server" UpdateMode="Conditional" ChildrenAsTriggers="true">
                            <ContentTemplate>

                                <asp:GridView ID="gvProductLine" runat="server"
                                    CssClass="table table-striped table-bordered table-hover"
                                    AutoGenerateColumns="true"
                                    DataKeyNames="ProductID"
                                    EmptyDataText="No Data Available."
                                    OnRowEditing="gvProductLine_RowEditing"
                                    OnRowCancelingEdit="gvProductLine_RowCancelingEdit"
                                    OnRowUpdating="gvProductLine_RowUpdating"
                                    OnRowDeleting="gvProductLine_RowDeleting"
                                    OnRowDataBound="gvProductLine_RowDataBound"
                                    OnPreRender="gvProductLine_PreRender"
                                    OnRowCreated="gvProductLine_RowCreated">
                                    <Columns>
                                        <asp:TemplateField HeaderText="Actions">
                                            <ItemTemplate>
                                                <div class="action-buttons">
                                                    <asp:Button ID="btnEditProduct" runat="server" Text="Edit"
                                                        CommandName="Edit" CssClass="btn btn-warning btn-sm" />
                                                    <asp:Button ID="btnDeleteProduct" runat="server" Text="Delete"
                                                        CommandName="Delete" CssClass="btn btn-danger btn-sm"
                                                        OnClientClick="return confirm('Are you sure you want to delete?');" />
                                                </div>
                                            </ItemTemplate>
                                            <EditItemTemplate>
                                                <div class="action-buttons">
                                                    <asp:Button ID="btnUpdateProduct" runat="server" Text="Update"
                                                        CommandName="Update" CssClass="btn btn-success btn-sm" />
                                                    <asp:Button ID="btnCancelEditProduct" runat="server" Text="Cancel"
                                                        CommandName="Cancel" CssClass="btn btn-secondary btn-sm" />
                                                </div>
                                            </EditItemTemplate>
                                        </asp:TemplateField>
                                    </Columns>
                                </asp:GridView>
                            </ContentTemplate>
                            <Triggers>
                                <asp:AsyncPostBackTrigger ControlID="gvProductLine" EventName="RowUpdating" />
                                <asp:AsyncPostBackTrigger ControlID="gvProductLine" EventName="RowEditing" />
                                <asp:AsyncPostBackTrigger ControlID="gvProductLine" EventName="RowCancelingEdit" />
                                <asp:AsyncPostBackTrigger ControlID="gvProductLine" EventName="RowDeleting" />
                            </Triggers>
                        </asp:UpdatePanel>
                    </div>
                </div>

            </div>
        </div>
            
        <!-- ══ MODAL: HISTORY (PageMethod, client-side) ══ -->
        <div class="mfg-modal" id="modalProductHistory">
            <div class="mbox mbox-wide" onclick="event.stopPropagation()">
                <div class="mhdr">
                    <div class="mhdr-l">
                        <div class="mhdr-ic ic-gray"><i class="bi bi-clock-history"></i></div>
                        <div><h4>Change Log</h4><div class="msub" id="plHistSub">Loading...</div></div>
                    </div>
                    <button class="mbtn-x" type="button" onclick="closePlHistory()"><i class="bi bi-x-lg"></i></button>
                </div>
                <div class="hist-filter-bar">
                    <div class="hist-filter-search">
                        <i class="bi bi-search hist-filter-ico"></i>
                        <input type="text" id="plHistSearch" placeholder="Filter by user, field, value..." oninput="plHistFilter()" />
                    </div>
                    <div class="hist-filter-dates">
                        <span class="hist-date-lbl"><i class="bi bi-calendar3"></i> From</span>
                        <input type="date" id="plHistDateFrom" onchange="plHistFilter()" />
                        <span class="hist-date-lbl">To</span>
                        <input type="date" id="plHistDateTo" onchange="plHistFilter()" />
                        <button type="button" class="hist-date-clear" onclick="clearPlHistFilter()" title="Clear">
                            <i class="bi bi-x-circle"></i>
                        </button>
                    </div>
                </div>
                <div class="hist-scroll" id="plHistScroll">
                    <table class="hist-tbl" id="plHistTable">
                        <thead>
                            <tr>
                                <th>Date/Time</th><th>User</th><th>Action</th>
                                <th>Product ID</th><th>Field</th><th>Old Value</th><th>New Value</th>
                            </tr>
                        </thead>
                        <tbody id="plHistBody">
                            <tr><td colspan="7" class="hist-empty"><i class="bi bi-hourglass-split"></i> Loading...</td></tr>
                        </tbody>
                    </table>
                </div>
                <div class="mftr">
                    <button type="button" class="btn-export" onclick="exportPlHistory()">
                        <i class="bi bi-file-earmark-excel"></i> Export Excel
                    </button>
                    <button type="button" class="btn btn-secondary" onclick="closePlHistory()">Close</button>
                </div>
            </div>
        </div>

        <!-- PDF MODAL -->
        <div id="pdfOverlay" style="display:none; position:fixed; inset:0; background:rgba(0,0,0,0.7);z-index:9999; padding:40px;">
          <div style="background:white; width:100%; height:100%;">
              <embed id="pdfFrame" src="../../Assets/pdf/OWS_ProductLine.pdf" type="application/pdf" style="width:100%; height:100%;" />
          </div>
        </div>
    </form>

    <!-- HEADER -->
    <script>
        window.addEventListener('load', function () {
            var headerFrame = document.getElementById('headerFrame');
            if (headerFrame && headerFrame.contentWindow) {
                headerFrame.contentWindow.postMessage({ type: 'setHeaderInfo', title: 'Product Line Editor', icon: 'bi bi-box2' }, '*');
            }
        });
    </script>

    <!-- SCROLL -->
    <script>
        // Simpan posisi scroll grid
        let lastScroll = 0;
        document.getElementById("gridScrollHost").addEventListener("scroll", function () {
            lastScroll = this.scrollTop;
        });

        // Restore setelah postback
        Sys.WebForms.PageRequestManager.getInstance().add_endRequest(function () {
            document.getElementById("gridScrollHost").scrollTop = lastScroll;
        });
    </script>

    <!-- MODAL ADD PRODUCT -->
    <script>
        function openModalAddProduct() {
            document.getElementById("modalAddProduct").classList.add("open");
        }
        function closeModalAddProduct() {
            document.getElementById("modalAddProduct").classList.remove("open");
        }

        function resetAddProductForm() {
            var txtId = document.getElementById("<%= txtAddProductID.ClientID %>");
            var txtRef = document.getElementById("<%= txtAddRefName.ClientID %>");

            if (txtId) txtId.value = "";
            if (txtRef) txtRef.value = "";
            //if (txtFamily) txtFamily.value = "";

            // Uncheck semua checkbox di CheckBoxList Line
            var cbl = document.getElementById("<%= cblAddLines.ClientID %>");
            if (cbl) {
                var inputs = cbl.getElementsByTagName("input");
                for (var i = 0; i < inputs.length; i++) {
                    if (inputs[i].type === "checkbox") inputs[i].checked = false;
                }
            }
        }

        function openModalAddProduct() {
            var m = document.getElementById("modalAddProduct");
            if (!m) return;
            m.classList.add("open");
        }

        function closeModalAddProduct() {
            var m = document.getElementById("modalAddProduct");
            if (!m) return;

            // Reset **hanya** saat menutup modal (dipanggil server ketika sukses)
            resetAddProductForm();

            // Tutup modal
            m.classList.remove("open");
        }

        // Klik backdrop → tutup & reset (opsional; kalau kamu mau tetap buka, hapus blok ini)
        document.addEventListener("click", function (e) {
            var m = document.getElementById("modalAddProduct");
            if (!m) return;
            if (m.classList.contains("open") && e.target === m) {
                closeModalAddProduct();
            }
        });

        // ESC → tutup & reset (opsional)
        document.addEventListener("keydown", function (e) {
            if (e.key === "Escape") {
                var m = document.getElementById("modalAddProduct");
                if (m && m.classList.contains("open")) {
                    closeModalAddProduct();
                }
            }
        });
    </script>

    <!-- SELECT2 --> 
    <script>
        function initSelect2Family() {
            $('.select2-family').select2({
                tags: true,                // <<< ini membuat DDL bisa ketik value baru
                placeholder: "Select or type new family",
                allowClear: true,
                width: '100%'
            });
        }

        // init pertama
        $(document).ready(function () {
            initSelect2Family();
        });

        // re-init setelah partial postback dari UpdatePanel
        Sys.WebForms.PageRequestManager.getInstance().add_endRequest(function () {
            initSelect2Family();
        });
    </script>

    <!-- PDF MODAL -->
    <script>
        function showPDF() {
            document.getElementById("pdfFrame").src = "../../Assets/pdf/OWS_ProductLine.pdf";
            document.getElementById("pdfOverlay").style.display = "block";
        }

        document.addEventListener("keydown", function (e) {
            if (e.key === "Escape") {
                document.getElementById("pdfOverlay").style.display = "none";
            }
        });

        document.addEventListener("click", function (e) {
            if (e.target.id === "pdfOverlay") {
                document.getElementById("pdfOverlay").style.display = "none";
            }
        });
    </script>

    <!-- MODAL HISTORY — client-side PageMethod -->
    <script>
        function formatDt(s) {
            if (!s) return '';
            var d = new Date(s.toString().replace(' ', 'T'));
            if (isNaN(d.getTime())) return s;
            return d.toLocaleDateString('en-GB', { day: '2-digit', month: 'short', year: 'numeric' })
                + ' ' + d.toLocaleTimeString('en-GB', { hour: '2-digit', minute: '2-digit', second: '2-digit' });
        }
        function esc2(s) {
            return (s || '').toString()
                .replace(/&/g, '&amp;').replace(/</g, '&lt;')
                .replace(/>/g, '&gt;').replace(/"/g, '&quot;');
        }

        var _plHistData = [];

        function openHistoryModal() {
            var m = document.getElementById('modalProductHistory');
            if (m) m.classList.add('open');
            loadPlHistory();
        }
        function closePlHistory() {
            var m = document.getElementById('modalProductHistory');
            if (m) m.classList.remove('open');
        }
        function loadPlHistory() {
            document.getElementById('plHistBody').innerHTML =
                '<tr><td colspan="7" class="hist-empty"><i class="bi bi-hourglass-split"></i> Loading...</td></tr>';
            document.getElementById('plHistSub').textContent = 'Loading...';
            PageMethods.GetProductHistory(function (data) {
                _plHistData = data || [];
                document.getElementById('plHistSub').textContent = _plHistData.length + ' record(s)';
                renderPlHistory(_plHistData);
            }, function (err) {
                document.getElementById('plHistBody').innerHTML =
                    '<tr><td colspan="7" class="hist-empty" style="color:#ef4444;">Error loading history.</td></tr>';
            });
        }
        function renderPlHistory(rows) {
            var tb = document.getElementById('plHistBody');
            if (!rows || !rows.length) {
                tb.innerHTML = '<tr><td colspan="7" class="hist-empty"><i class="bi bi-inbox"></i> No history found.</td></tr>';
                return;
            }
            var html = '';
            rows.forEach(function (r) {
                var actCls = r.action === 'addproduct' ? 'hb-add'
                    : r.action === 'deleteproduct' ? 'hb-delete' : 'hb-edit';
                var actLabel = r.action === 'addproduct' ? 'ADD'
                    : r.action === 'deleteproduct' ? 'DELETE' : 'EDIT';
                html += '<tr>'
                    + '<td style="white-space:nowrap;font-size:11px;">' + esc2(formatDt(r.dt)) + '</td>'
                    + '<td>' + esc2(r.user) + '</td>'
                    + '<td><span class="hbadge ' + actCls + '">' + esc2(actLabel) + '</span></td>'
                    + '<td style="font-size:10px;max-width:110px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;" title="' + esc2(r.productId) + '">' + esc2(r.productId) + '</td>'
                    + '<td style="font-weight:600;">' + esc2(r.field) + '</td>'
                    + '<td style="color:#ef4444;max-width:120px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;" title="' + esc2(r.oldVal) + '">' + esc2(r.oldVal) + '</td>'
                    + '<td style="color:#00d4aa;max-width:120px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;" title="' + esc2(r.newVal) + '">' + esc2(r.newVal) + '</td>'
                    + '</tr>';
            });
            tb.innerHTML = html;
        }
        function plHistFilter() {
            var kw = (document.getElementById('plHistSearch').value || '').toLowerCase();
            var dateFrom = document.getElementById('plHistDateFrom').value; // "2026-03-02"
            var dateTo = document.getElementById('plHistDateTo').value;   // "2026-03-18"

            var filtered = _plHistData.filter(function (r) {
                // 1. Keyword filter
                if (kw && !(r.user + r.productId + r.field + r.oldVal + r.newVal + r.action).toLowerCase().includes(kw))
                    return false;

                // 2. Date range filter — use string prefix comparison (YYYY-MM-DD)
                // r.dt = "2026-03-31 10:52:26" → prefix "2026-03-31"
                // This avoids ALL timezone and Date() parsing issues
                if (dateFrom || dateTo) {
                    var rowDate = (r.dt || '').toString().substring(0, 10); // "2026-03-31"
                    if (!rowDate || rowDate.length < 10) return true;
                    if (dateFrom && rowDate < dateFrom) return false;
                    if (dateTo && rowDate > dateTo) return false;
                }
                return true;
            });
            renderPlHistory(filtered);
            var sub = document.getElementById('plHistSub');
            if (sub) sub.textContent = filtered.length + ' / ' + _plHistData.length + ' record(s)';
        }
        function clearPlHistFilter() {
            document.getElementById('plHistSearch').value = '';
            document.getElementById('plHistDateFrom').value = '';
            document.getElementById('plHistDateTo').value = '';
            renderPlHistory(_plHistData);
            document.getElementById('plHistSub').textContent = _plHistData.length + ' record(s)';
        }
        function exportPlHistory() {
            if (typeof XLSX === 'undefined') return;
            var tbl = document.getElementById('plHistTable');
            if (!tbl) return;
            var wb = XLSX.utils.book_new();
            XLSX.utils.book_append_sheet(wb, XLSX.utils.table_to_sheet(tbl), 'ChangeLog');
            XLSX.writeFile(wb, 'ProductLine_ChangeLog_' + new Date().toISOString().slice(0, 10) + '.xlsx');
        }
        document.addEventListener('click', function (e) {
            var m = document.getElementById('modalProductHistory');
            if (m && m.classList.contains('open') && e.target === m) closePlHistory();
        });
    </script>

    <script src="../../Assets/js/bootstrap.bundle.min.js"></script>
    <!-- MFG THEME ENGINE -->
    <script>
        /* ══════════════════════════════════════════════════
           MFG THEME ENGINE v3 — Instant, no reload
           Methods: BroadcastChannel (primary, same-origin)
                    postMessage (fallback via parent relay)
                    localStorage storage event (cross-tab)
        ══════════════════════════════════════════════════ */
        var THEME_KEY = 'mfg-theme';
        var CHANNEL_NAME = 'mfg-theme-channel';

        function applyTheme(t) {
            var h = document.documentElement;
            h.setAttribute('data-theme', t);
            h.style.background = (t === 'dark') ? '#0a0f1e' : '#f0f4f8';
            h.style.colorScheme = (t === 'dark') ? 'dark' : 'light';
            localStorage.setItem(THEME_KEY, t);
        }

        /* 1. BroadcastChannel — instant, works across all same-origin iframes */
        try {
            var _bc = new BroadcastChannel(CHANNEL_NAME);
            _bc.onmessage = function (e) {
                if (e.data && e.data.theme) applyTheme(e.data.theme);
            };
        } catch (err) { }

        /* 2. postMessage — fallback via parent window relay */
        window.addEventListener('message', function (e) {
            if (e.data && e.data.type === 'themeChange') applyTheme(e.data.theme);
        });

        /* 3. localStorage storage event — cross-tab sync */
        window.addEventListener('storage', function (e) {
            if (e.key === THEME_KEY && e.newValue) applyTheme(e.newValue);
        });

        /* 4. UpdatePanel: re-apply after every partial postback */
        document.addEventListener('DOMContentLoaded', function () {
            if (typeof Sys !== 'undefined') {
                Sys.WebForms.PageRequestManager.getInstance().add_endRequest(function () {
                    applyTheme(localStorage.getItem(THEME_KEY) || 'light');
                });
            }
        });

        /* Modal */
        function modalOpen(id) { var e = document.getElementById(id); if (e) e.classList.add('open'); }
        function modalClose(id) { var e = document.getElementById(id); if (e) e.classList.remove('open'); }
        document.addEventListener('keydown', function (e) {
            if (e.key !== 'Escape') return;
            var open = document.querySelectorAll('.modal.open');
            if (open.length) modalClose(open[open.length - 1].id);
        });
        document.addEventListener('click', function (e) {
            if (e.target.classList && e.target.classList.contains('modal') && e.target.classList.contains('open'))
                modalClose(e.target.id);
        });

        /* Toast */
        function showToast(type, message) {
            function go() {
                var el = document.getElementById(type === 'success' ? 'successToast' : 'errorToast');
                var mg = document.getElementById(type === 'success' ? 'successMessage' : 'errorMessage');
                if (!el || !mg) return;
                mg.textContent = message;
                if (typeof bootstrap !== 'undefined') new bootstrap.Toast(el, { autohide: true, delay: 3500 }).show();
            }
            document.readyState === 'loading' ? document.addEventListener('DOMContentLoaded', go) : go();
        }
        window.showToast = showToast;

        /* Excel Export */
        function exportGridToExcel(gvId, filename) {
            var root = gvId ? document.getElementById(gvId) : null;
            var tbl = root ? (root.tagName === 'TABLE' ? root : root.querySelector('table')) : null;
            if (!tbl) {
                var all = document.querySelectorAll('.gridview-container table');
                for (var i = 0; i < all.length; i++) { if (all[i].offsetParent !== null) { tbl = all[i]; break; } }
            }
            if (!tbl) { alert('Table not found.'); return; }
            var clone = tbl.cloneNode(true);
            var origChks = tbl.querySelectorAll('input[type=checkbox]');
            clone.querySelectorAll('input[type=checkbox]').forEach(function (chk, idx) {
                var td = chk.closest('td') || chk.closest('th');
                if (td) td.textContent = (origChks[idx] && origChks[idx].checked) ? '1' : '0';
            });
            _xlDown(clone, filename);
        }
        function _xlDown(tbl, filename) {
            if (typeof XLSX === 'undefined') { alert('SheetJS not loaded.'); return; }
            var wb = XLSX.utils.book_new();
            var ws = XLSX.utils.table_to_sheet(tbl);
            var range = XLSX.utils.decode_range(ws['!ref'] || 'A1');
            var cols = [];
            for (var c = range.s.c; c <= range.e.c; c++) {
                var mx = 10;
                for (var r = range.s.r; r <= range.e.r; r++) {
                    var cell = ws[XLSX.utils.encode_cell({ r: r, c: c })];
                    if (cell && cell.v) mx = Math.max(mx, String(cell.v).length + 2);
                }
                cols.push({ wch: Math.min(mx, 40) });
            }
            ws['!cols'] = cols;
            XLSX.utils.book_append_sheet(wb, ws, 'Data');
            XLSX.writeFile(wb, filename + '_' + new Date().toISOString().slice(0, 10) + '.xlsx');
        }

        /* PDF Overlay */
        function showPDF(src) {
            var el = document.getElementById('pdfFrame'); if (el) el.src = src || '';
            var ov = document.getElementById('pdfOverlay'); if (ov) ov.style.display = 'block';
        }
        document.addEventListener('click', function (e) {
            if (e.target && e.target.id === 'pdfOverlay') e.target.style.display = 'none';
        });
    </script>

    <script>
        function showModalAddProduct() {
            document.getElementById('modalAddProduct').classList.add('open');

            setTimeout(initAddProductSelect2, 0);
        }

        function initAddProductSelect2() {
            const el = $('#<%= ddlFamilyAdd.ClientID %>');

            if (el.hasClass('select2-hidden-accessible')) {
                el.select2('destroy');
            }

            el.select2({
                tags: true,
                width: '100%',
                dropdownParent: $('#modalAddProduct') // ✅ FIX SESUNGGUHNYA
            });
        }
</script>

</body>
</html>