<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="productline.aspx.vb" Inherits="WebCRUD.productline" EnableEventValidation="false" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>Product Line Editor</title>

    <%-- ANTI-FLASH --%>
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
    
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons/font/bootstrap-icons.css"/>
    <link rel="stylesheet" href="../../Assets/css/mfg-theme.css" />

    <style>
        html,body{transition:background .25s,color .25s!important;}

        /* ── HISTORY MODAL ── */
        .mfg-modal{background:rgba(10,15,30,.62);backdrop-filter:blur(7px);position:fixed;inset:0;
            z-index:-1;display:flex;align-items:center;justify-content:center;
            opacity:0;pointer-events:none;transition:opacity .2s;}
        .mfg-modal.open{opacity:1;z-index:9100;pointer-events:auto;}
        .mbox{background:var(--bg-surface,#fff);border:1px solid var(--border,#e2e8f0);
            border-radius:12px;box-shadow:0 20px 60px rgba(0,0,0,.18);
            width:96%;max-width:680px;max-height:90vh;overflow-y:auto;padding:22px 26px;
            transform:translateY(10px);transition:transform .2s;}
        .mfg-modal.open .mbox{transform:translateY(0);}
        .mbox-wide{max-width:980px;}
        .mhdr{display:flex;align-items:center;justify-content:space-between;
            border-bottom:1px solid var(--border,#e2e8f0);padding-bottom:12px;margin-bottom:18px;}
        .mhdr-l{display:flex;align-items:center;gap:10px;}
        .mhdr-ic{width:34px;height:34px;border-radius:8px;display:flex;align-items:center;
            justify-content:center;font-size:15px;}
        .ic-gray{background:rgba(148,163,184,.12);color:#64748b;}
        .mhdr h4{margin:0;font-size:15px;font-weight:700;color:var(--tx-pri,#1e293b);}
        .msub{font-size:11px;color:var(--tx-muted,#94a3b8);margin-top:1px;}
        .mbtn-x{background:none;border:none;cursor:pointer;color:var(--tx-muted,#94a3b8);
            font-size:18px;padding:2px 6px;border-radius:6px;transition:all .15s;line-height:1;}
        .mbtn-x:hover{color:var(--tx-pri,#1e293b);background:var(--bg-surface2,#f1f5f9);}
        .mftr{border-top:1px solid var(--border,#e2e8f0);padding-top:14px;margin-top:18px;
            display:flex;justify-content:flex-end;gap:8px;}

        /* ── HISTORY TABLE ── */
        .hist-tbl{width:100%;font-size:11px;border-collapse:collapse;}
        .hist-tbl th{background:var(--bg-surface2,#f8fafc);color:var(--tx-muted,#94a3b8);
            font-size:10px;text-transform:uppercase;letter-spacing:.05em;
            padding:8px 10px;border-bottom:1px solid var(--border,#e2e8f0);
            position:sticky;top:0;white-space:nowrap;}
        .hist-tbl td{padding:7px 10px;border-bottom:1px solid var(--border,#e2e8f0);
            color:var(--tx-pri,#1e293b);vertical-align:top;}
        .hist-tbl tr:last-child td{border-bottom:none;}
        .hist-tbl tbody tr:nth-child(odd){background:rgba(248,250,252,.5);}
        .hist-tbl tbody tr:hover{background:var(--row-hover,rgba(0,212,170,.05))!important;}
        .hist-scroll{max-height:52vh;overflow-y:auto;border:1px solid var(--border,#e2e8f0);border-radius:8px;}
        .hbadge{padding:2px 8px;border-radius:100px;font-size:10px;font-weight:700;}
        .hb-add{background:rgba(0,212,170,.12);color:#00d4aa;}
        .hb-edit{background:rgba(0,151,255,.12);color:#0097ff;}
        .hb-delete{background:rgba(239,68,68,.12);color:#ef4444;}
        .hist-empty{text-align:center;padding:28px;color:var(--tx-muted,#94a3b8);font-size:13px;}

        /* ── HISTORY FILTER BAR ── */
        .hist-filter-bar{display:flex;flex-direction:column;gap:8px;margin-bottom:10px;}
        .hist-filter-search{position:relative;}
        .hist-filter-ico{position:absolute;left:10px;top:50%;transform:translateY(-50%);
            color:var(--tx-muted,#94a3b8);font-size:13px;pointer-events:none;}
        .hist-filter-search input{width:100%;box-sizing:border-box;padding:8px 10px 8px 32px;
            font-size:12.5px;border:1px solid var(--border,#e2e8f0);border-radius:8px;
            background:var(--bg-surface2,#f8fafc);color:var(--tx-pri,#1e293b);
            outline:none;font-family:inherit;transition:border-color .18s,box-shadow .18s;}
        .hist-filter-search input:focus{border-color:#00d4aa;box-shadow:0 0 0 3px rgba(0,212,170,.1);}
        .hist-filter-dates{display:flex;align-items:center;gap:8px;flex-wrap:wrap;}
        .hist-date-lbl{font-size:11px;font-weight:700;color:var(--tx-muted,#94a3b8);
            text-transform:uppercase;letter-spacing:.05em;white-space:nowrap;
            display:flex;align-items:center;gap:4px;}
        .hist-filter-dates input[type=date]{padding:6px 10px;font-size:12px;
            border:1px solid var(--border,#e2e8f0);border-radius:8px;
            background:var(--bg-surface2,#f8fafc);color:var(--tx-pri,#1e293b);
            outline:none;font-family:inherit;flex:1;min-width:130px;transition:border-color .18s;}
        .hist-filter-dates input[type=date]:focus{border-color:#00d4aa;box-shadow:0 0 0 3px rgba(0,212,170,.1);}
        [data-theme="dark"] .hist-filter-dates input[type=date]{color-scheme:dark;}
        .hist-date-clear{background:none;border:1px solid var(--border,#e2e8f0);color:var(--tx-muted,#94a3b8);
            border-radius:8px;padding:5px 9px;cursor:pointer;font-size:13px;transition:all .15s;}
        .hist-date-clear:hover{border-color:#ef4444;color:#ef4444;background:rgba(239,68,68,.08);}
        .btn-export{background:rgba(0,168,90,.1);color:#00a85a;border:1px solid rgba(0,168,90,.25);
            border-radius:8px;padding:7px 14px;font-size:12.5px;font-weight:600;font-family:inherit;
            cursor:pointer;display:inline-flex;align-items:center;gap:6px;transition:all .15s;}
        .btn-export:hover{background:rgba(0,168,90,.18);}

        /* ── LS-HERO (same as labelsetting) ── */
        .ls-hero{background:var(--bg-dark-hdr);border-radius:var(--r-lg);padding:14px 22px;
          border:1px solid rgba(129,140,248,.2);display:flex;align-items:center;
          justify-content:space-between;gap:16px;flex-wrap:wrap;position:relative;
          overflow:hidden;margin-bottom:10px}
        .ls-hero::before{content:'';position:absolute;inset:0;pointer-events:none;
          background:radial-gradient(ellipse 55% 110% at 90% 50%,rgba(129,140,248,.08),transparent 70%)}
        .ls-hero-left{display:flex;flex-direction:column;gap:2px;position:relative;z-index:1}
        .ls-hero-tag{font-size:9px;font-weight:700;letter-spacing:2.5px;text-transform:uppercase;
          color:#a5b4fc;font-family:'JetBrains Mono',monospace}
        .ls-hero-title{font-size:clamp(36px,2.5vw,22px);font-weight:800;color:#fff;
          letter-spacing:-.5px;line-height:1;margin-top:10px;}
        .ls-hero-title span{background:linear-gradient(90deg,#818cf8,#a78bfa);
          -webkit-background-clip:text;-webkit-text-fill-color:transparent}
        .ls-hero-sub{font-size:11px;color:#64748b;margin-top:3px;font-family:'JetBrains Mono',monospace}
        .ls-hero .breadcrumb-actions{position:relative;z-index:1;display:flex;align-items:center;
          gap:8px;flex-wrap:wrap}
        .hero-live{display:inline-flex;align-items:center;gap:6px;margin-top:10px;
            background:rgba(0,212,170,.1);border:1px solid rgba(0,212,170,.2);
            border-radius:100px;padding:3px 10px;font-size:11px;font-weight:600;color:var(--accent);
        }

        /* ── NATIVE DATALIST INPUT ── */
        input[list]{appearance:none;-webkit-appearance:none;}
        input[list]::-webkit-calendar-picker-indicator{
            background:transparent;cursor:pointer;
            padding:4px;margin-right:2px;opacity:.6;
            filter:invert(var(--icon-invert,0));
        }
        [data-theme="dark"] input[list]::-webkit-calendar-picker-indicator{opacity:.4;}

        /* ── LINE CHECKBOX GRID in Add Modal ── */
        .cbl-lines-table td{padding:3px 10px 3px 0;}
        .cbl-lines-table input[type=checkbox]{accent-color:var(--accent,#00d4aa);
            width:15px;height:15px;cursor:pointer;}
        .cbl-lines-table label{font-size:12.5px;color:var(--tx-pri,#1e293b);cursor:pointer;margin-left:4px;}
    </style>

    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
    
    <script src="https://cdnjs.cloudflare.com/ajax/libs/xlsx/0.18.5/xlsx.full.min.js"></script>
</head>
<body>
<form id="form1" runat="server">
    <asp:ScriptManager ID="ScriptManager1" runat="server" EnablePageMethods="true"/>
    <asp:HiddenField ID="hfFamilyOptions" runat="server"/>
    <iframe src="../../Controls/header.aspx" class="header-frame" id="headerFrame" style="display:none;"></iframe>

    <!-- TOAST -->
    <div class="toast-container">
        <div id="successToast" class="toast toast-success" role="alert" aria-live="assertive" aria-atomic="true">
            <div class="toast-header">
                <i class="fas fa-check-circle text-success me-2"></i>
                <strong class="me-auto">Success</strong>
                <button type="button" class="btn-close" data-bs-dismiss="toast"></button>
            </div>
            <div class="toast-body" id="successMessage">Operation completed successfully!</div>
        </div>
        <div id="errorToast" class="toast toast-error" role="alert" aria-live="assertive" aria-atomic="true">
            <div class="toast-header">
                <i class="fas fa-exclamation-circle text-danger me-2"></i>
                <strong class="me-auto">Error</strong>
                <button type="button" class="btn-close" data-bs-dismiss="toast"></button>
            </div>
            <div class="toast-body" id="errorMessage">An error occurred!</div>
        </div>
    </div>

    <div class="content-wrapper">
        <div class="container-fluid">

            <!-- LS-HERO (labelsetting style) -->
            <div class="ls-hero">
                <div class="ls-hero-left">
                    <div class="ls-hero-tag">Manufacturing · Production</div>
                    <div class="ls-hero-title">Product <span>Line Editor</span></div>
                    <div class="" id="plHeroTime">Ready</div>
                </div>
                <div class="breadcrumb-actions">
                    <a class="btn-link-action btn-add" onclick="openModalAddProduct(); return false;" href="#">
                        <i class="fas fa-plus-circle"></i> Add New Product
                    </a>
                    <button type="button" class="btn btn-primary" onclick="openHistoryModal()">
                        <i class="bi bi-clock-history"></i> Change Log
                    </button>
                </div>
            </div>

            <!-- WORK INSTRUCTIONS -->
            <asp:Panel ID="pnlInstruction" runat="server">
                <div class="accordion-card">
                    <div class="accordion accordion-flush" id="instructionAccordion">
                        <div class="accordion-item">
                            <h2 class="accordion-header">
                                <button class="accordion-button collapsed" type="button"
                                    data-bs-toggle="collapse" data-bs-target="#instructionCollapse"
                                    aria-expanded="false" aria-controls="instructionCollapse">
                                    <span class="accordion-icon"><i class="fas fa-info"></i></span>
                                    Work Instructions
                                </button>
                            </h2>
                            <div id="instructionCollapse" class="accordion-collapse collapse"
                                data-bs-parent="#instructionAccordion">
                                <div class="accordion-body">
                                    <div class="d-flex justify-content-between align-items-start">
                                        <span class="fw-bold">Step-by-step guide:</span>
                                        <button type="button" class="btn btn-primary btn-sm rounded-pill ms-3"
                                            onclick="showPDF('../../Assets/pdf/OWS_ProductLine.pdf')">
                                            <i class="bi bi-file-pdf"></i> Work Instructions
                                        </button>
                                    </div>
                                    <ul class="instruction-list">
                                        <li><span class="badge-info">Step 1</span> Click <strong>Add New Product</strong> to add a new product entry</li>
                                        <li><span class="badge-info">Step 2</span> Use <strong>Filter</strong> (Line / Family) to narrow down the data displayed</li>
                                        <li><span class="badge-info">Step 3</span> Use <strong>Search</strong> to find specific records by column keyword</li>
                                        <li><span class="badge-info">Step 4</span> Click <strong>Edit</strong> on any row to modify values — check/uncheck Line columns directly</li>
                                        <li><span class="badge-info">Step 5</span> Click <strong>Update</strong> to save changes or <strong>Cancel</strong> to discard</li>
                                        <li><span class="badge-info">Step 6</span> Click <strong>Delete</strong> to remove a product (confirmation required)</li>
                                        <li><span class="badge-info">Step 7</span> Use <strong>Change Log</strong> to review all edits with user, date, and value changes</li>
                                    </ul>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </asp:Panel>

            <!-- FILTER + SEARCH in one card row -->
            <div class="cards-row">

                <!-- FILTER -->
                <div class="content-card">
                    <div class="table-toolbar">
                        <div class="table-toolbar-title">
                            <h3 class="content-card-title"><i class="bi bi-funnel-fill"></i> Filter</h3>
                        </div>
                    </div>
                    <div class="filter-section">
                        <div class="filter-group">
                            <label>Line</label>
                            <asp:DropDownList ID="ddlFilterProductLine" runat="server" CssClass="form-select"
                                AppendDataBoundItems="true" AutoPostBack="true"
                                OnSelectedIndexChanged="ddlFilterProductLine_SelectedIndexChanged">
                                <asp:ListItem Value="">-- All Lines --</asp:ListItem>
                            </asp:DropDownList>
                        </div>
                        <div class="filter-group">
                            <label>Family</label>
                            <asp:DropDownList ID="ddlFilterProductFamily" runat="server" CssClass="form-select"
                                AppendDataBoundItems="true" AutoPostBack="true"
                                OnSelectedIndexChanged="ddlFilterProductFamily_SelectedIndexChanged">
                                <asp:ListItem Value="">-- All Families --</asp:ListItem>
                            </asp:DropDownList>
                        </div>
                    </div>
                </div>

                <!-- SEARCH -->
                <div class="content-card">
                    <div class="table-toolbar">
                        <div class="table-toolbar-title">
                            <h3 class="content-card-title"><i class="bi bi-search"></i> Search</h3>
                        </div>
                    </div>
                    <div class="filter-section">
                        <div class="filter-group">
                            <label>Column</label>
                            <asp:DropDownList ID="ddlColumnSearchProduct" runat="server" CssClass="form-select"
                                AppendDataBoundItems="true" AutoPostBack="true"
                                OnSelectedIndexChanged="ddlColumnSearchProduct_SelectedIndexChanged">
                                <asp:ListItem Value="">-- Select Column --</asp:ListItem>
                            </asp:DropDownList>
                        </div>
                        <div class="filter-group">
                            <label>Keyword</label>
                            <asp:TextBox ID="txtColumnSearchProduct" runat="server" CssClass="form-control" placeholder="Search..."/>
                        </div>
                        <div class="filter-group" style="flex:0 0 auto;align-self:flex-end;">
                            <asp:Button ID="btnSearchColumnProduct" runat="server" Text="Search"
                                CssClass="btn btn-primary" OnClick="btnSearchColumnProduct_Click"/>
                            <asp:Button ID="btnClearSearchProduct" runat="server" Text="Clear"
                                CssClass="btn btn-secondary ms-2" OnClick="btnClearSearchProduct_Click" CausesValidation="false"/>
                        </div>
                    </div>
                </div>

            </div>

            <!-- GRID TABLE -->
            <div class="content-card mt-3">
                <div class="table-toolbar">
                    <div class="table-toolbar-title">
                        <h3 class="content-card-title" style="margin-bottom:0">
                            <i class="bi bi-grid-fill"></i> Product Line
                        </h3>
                    </div>
                    <div class="table-toolbar-actions">
                        <button type="button" class="btn btn-export btn-sm"
                            onclick="exportGridToExcel(null,'ProductLine')">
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
                                                    CommandName="Edit" CssClass="btn btn-warning btn-sm"/>
                                                <asp:Button ID="btnDeleteProduct" runat="server" Text="Delete"
                                                    CommandName="Delete" CssClass="btn btn-danger btn-sm"
                                                    OnClientClick="return confirm('Delete this product?');"/>
                                            </div>
                                        </ItemTemplate>
                                        <EditItemTemplate>
                                            <div class="action-buttons">
                                                <asp:Button ID="btnUpdateProduct" runat="server" Text="Update"
                                                    CommandName="Update" CssClass="btn btn-success btn-sm"/>
                                                <asp:Button ID="btnCancelEditProduct" runat="server" Text="Cancel"
                                                    CommandName="Cancel" CssClass="btn btn-secondary btn-sm"/>
                                            </div>
                                        </EditItemTemplate>
                                    </asp:TemplateField>
                                </Columns>
                            </asp:GridView>
                        </ContentTemplate>
                        <Triggers>
                            <asp:AsyncPostBackTrigger ControlID="gvProductLine" EventName="RowUpdating"/>
                            <asp:AsyncPostBackTrigger ControlID="gvProductLine" EventName="RowEditing"/>
                            <asp:AsyncPostBackTrigger ControlID="gvProductLine" EventName="RowCancelingEdit"/>
                            <asp:AsyncPostBackTrigger ControlID="gvProductLine" EventName="RowDeleting"/>
                        </Triggers>
                    </asp:UpdatePanel>
                </div>
            </div>

        </div>
    </div>

    <!-- ══ MODAL: ADD PRODUCT ══ -->
    <div class="modal" id="modalAddProduct">
        <div class="modal-inner" onclick="event.stopPropagation()" style="max-width:640px;">
            <div class="modal-title">
                <div class="modal-title-left">
                    <i class="fas fa-plus-circle text-success"></i> Add New Product
                </div>
                <button class="modal-close-x" type="button" onclick="closeModalAddProduct()">
                    <i class="bi bi-x-lg"></i>
                </button>
            </div>

            <div class="filter-section" style="flex-wrap:wrap;gap:14px;">
                <div class="filter-group" style="flex:1;min-width:180px;">
                    <label>Product ID <span style="color:var(--danger)">*</span></label>
                    <asp:TextBox ID="txtAddProductID" runat="server" CssClass="form-control" placeholder="e.g. 12345"/>
                </div>
                <div class="filter-group" style="flex:1;min-width:180px;">
                    <label>Ref Name <span style="color:var(--danger)">*</span></label>
                    <asp:TextBox ID="txtAddRefName" runat="server" CssClass="form-control" placeholder="e.g. REF-001"/>
                </div>
                <div class="filter-group" style="flex:1;min-width:180px;">
                    <label>Family <span style="color:var(--danger)">*</span></label>
                    <%-- Native datalist: no Select2 z-index issues, supports free-type new value --%>
                    <div style="position:relative;">
                        <input type="text" id="inpFamilyAdd"
                            class="form-control"
                            list="familyDatalist"
                            placeholder="Select or type new family"
                            autocomplete="off"
                            oninput="syncFamilyHidden(this.value)"
                            onchange="syncFamilyHidden(this.value)"
                            style="width:100%"/>
                        <datalist id="familyDatalist"></datalist>
                        <%-- Hidden ASP field that VB reads via Request.Form(ddlFamilyAdd.UniqueID) --%>
                        <asp:HiddenField ID="ddlFamilyAdd" runat="server"/>
                    </div>
                </div>
            </div>

            <div class="filter-group mt-3">
                <label style="font-weight:600;color:var(--tx-pri);margin-bottom:8px;display:block;">
                    <i class="bi bi-check2-square"></i> Lines
                </label>
                <div style="background:var(--bg-surface2);border:1px solid var(--border);border-radius:8px;padding:12px;">
                    <asp:CheckBoxList ID="cblAddLines" runat="server"
                        CssClass="cbl-lines-table"
                        RepeatLayout="Table"
                        RepeatDirection="Horizontal"
                        RepeatColumns="4"/>
                </div>
            </div>

            <div class="detail-actions mt-3">
                <asp:Button ID="btnSaveAddProduct" runat="server" Text="Save Product"
                    CssClass="btn btn-success" OnClick="btnSaveAddProduct_Click"/>
                <button type="button" class="btn btn-secondary ms-2" onclick="closeModalAddProduct()">Cancel</button>
            </div>
        </div>
    </div>

    <!-- ══ MODAL: CHANGE LOG (History) ══ -->
    <div class="mfg-modal" id="modalProductHistory">
        <div class="mbox mbox-wide" onclick="event.stopPropagation()">
            <div class="mhdr">
                <div class="mhdr-l">
                    <div class="mhdr-ic ic-gray"><i class="bi bi-clock-history"></i></div>
                    <div>
                        <h4>Change Log — Product Line</h4>
                        <div class="msub" id="plHistSub">Loading...</div>
                    </div>
                </div>
                <button class="mbtn-x" type="button" onclick="closePlHistory()">
                    <i class="bi bi-x-lg"></i>
                </button>
            </div>

            <!-- Filter bar -->
            <div class="hist-filter-bar">
                <div class="hist-filter-search">
                    <i class="bi bi-search hist-filter-ico"></i>
                    <input type="text" id="plHistSearch" placeholder="Filter by user, field, value..." oninput="plHistFilter()"/>
                </div>
                <div class="hist-filter-dates">
                    <span class="hist-date-lbl"><i class="bi bi-calendar3"></i> From</span>
                    <input type="date" id="plHistDateFrom" onchange="plHistFilter()"/>
                    <span class="hist-date-lbl">To</span>
                    <input type="date" id="plHistDateTo" onchange="plHistFilter()"/>
                    <button type="button" class="hist-date-clear" onclick="clearPlHistFilter()" title="Clear filters">
                        <i class="bi bi-x-circle"></i>
                    </button>
                </div>
            </div>

            <!-- Table -->
            <div class="hist-scroll" id="plHistScroll">
                <table class="hist-tbl" id="plHistTable">
                    <thead>
                        <tr>
                            <th>Date / Time</th>
                            <th>User</th>
                            <th>Action</th>
                            <th>Product ID</th>
                            <th>Field</th>
                            <th>Old Value</th>
                            <th>New Value</th>
                        </tr>
                    </thead>
                    <tbody id="plHistBody">
                        <tr><td colspan="7" class="hist-empty">
                            <i class="bi bi-hourglass-split"></i> Loading...
                        </td></tr>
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

    <!-- PDF OVERLAY -->
    <div id="pdfOverlay" style="display:none;position:fixed;inset:0;background:rgba(0,0,0,.7);z-index:9999;padding:40px;">
        <div style="background:#fff;width:100%;height:100%;">
            <embed id="pdfFrame" src="" type="application/pdf" style="width:100%;height:100%;"/>
        </div>
    </div>

</form>

<!-- SCRIPTS -->
<script>
    /* ── Header ── */
    window.addEventListener('load', function () {
        var f = document.getElementById('headerFrame');
        if (f && f.contentWindow)
            f.contentWindow.postMessage({ type: 'setHeaderInfo', title: 'Product Line Editor', icon: 'bi bi-box2' }, '*');
    });
    window.addEventListener('message', function (e) {

        if (e.data && e.data.type === 'setUserInfo') {

            var el = document.getElementById('plHeroTime');

            if (el) {
                el.setAttribute('data-user', e.data.user);
                el.setAttribute('data-role', e.data.role);
            }
        }

    });

    /* ── Hero clock ── */
    function tickHero() {

        var el = document.getElementById('plHeroTime');
        if (!el) return;

        var n = new Date();
        var p = x => String(x).padStart(2, '0');

        var time =
            p(n.getHours()) + ':' +
            p(n.getMinutes()) + ':' +
            p(n.getSeconds());

        var user = el.getAttribute('data-user') || '';
        var role = el.getAttribute('data-role') || '';


        el.innerHTML =
            '<span class="hero-live">' + time + '</span>' +

            (user ?
                ' · <span style="color:#ffffff;font-size:11px;">' + user + '</span>' +

                (role ?
                    ' (<span style="color:#10b981;font-size:11px;">(' + role + ')</span>)'
                    : ''
                )
                : '');

    }
    
    tickHero();
    setInterval(tickHero, 1000);

    /* ── Grid scroll restore after postback ── */
    var _lastScroll = 0;
    document.getElementById('gridScrollHost').addEventListener('scroll', function () {
        _lastScroll = this.scrollTop;
    });
    if (typeof Sys !== 'undefined') {
        Sys.WebForms.PageRequestManager.getInstance().add_endRequest(function () {
            document.getElementById('gridScrollHost').scrollTop = _lastScroll;
        });
    }
</script>

<script>
    /* ══ ADD PRODUCT MODAL ══ */
    function openModalAddProduct() {
        document.getElementById('modalAddProduct').classList.add('open');
        populateFamilyDatalist();
    }
    function closeModalAddProduct() {
        document.getElementById('modalAddProduct').classList.remove('open');
    }

    /* Sync text input → hidden field (VB reads this as ddlFamilyAdd value) */
    function syncFamilyHidden(val) {
        var hf = document.getElementById('<%= ddlFamilyAdd.ClientID %>');
        if (hf) hf.value = val;
    }

    /* Populate datalist from VB-rendered options stored in hfFamilyOptions */
    function populateFamilyDatalist() {
        var dl = document.getElementById('familyDatalist');
        if (!dl) return;
        var raw = document.getElementById('<%= hfFamilyOptions.ClientID %>');
        if (!raw || !raw.value) return;
        var opts = raw.value.split('||').filter(function (s) { return s.trim(); });
        dl.innerHTML = '';
        opts.forEach(function (o) {
            var opt = document.createElement('option');
            opt.value = o.trim();
            dl.appendChild(opt);
        });
    }

    /* Backdrop click */
    document.addEventListener('click', function (e) {
        var m = document.getElementById('modalAddProduct');
        if (m && m.classList.contains('open') && e.target === m) closeModalAddProduct();
    });
</script>

<script>
    /* ══ HISTORY MODAL ══ */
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
        }, function () {
            document.getElementById('plHistBody').innerHTML =
                '<tr><td colspan="7" class="hist-empty" style="color:#ef4444">Error loading history.</td></tr>';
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
                + '<td style="white-space:nowrap;font-size:11px">' + esc2(formatDt(r.dt)) + '</td>'
                + '<td>' + esc2(r.user) + '</td>'
                + '<td><span class="hbadge ' + actCls + '">' + actLabel + '</span></td>'
                + '<td style="font-size:10px;max-width:110px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap" title="' + esc2(r.productId) + '">' + esc2(r.productId) + '</td>'
                + '<td style="font-weight:600">' + esc2(r.field) + '</td>'
                + '<td style="color:#ef4444;max-width:120px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap" title="' + esc2(r.oldVal) + '">' + esc2(r.oldVal) + '</td>'
                + '<td style="color:#00d4aa;max-width:120px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap" title="' + esc2(r.newVal) + '">' + esc2(r.newVal) + '</td>'
                + '</tr>';
        });
        tb.innerHTML = html;
    }

    function plHistFilter() {
        var kw = (document.getElementById('plHistSearch').value || '').toLowerCase();
        var dateFrom = document.getElementById('plHistDateFrom').value;
        var dateTo = document.getElementById('plHistDateTo').value;
        var filtered = _plHistData.filter(function (r) {
            if (kw && !(r.user + r.productId + r.field + r.oldVal + r.newVal + r.action).toLowerCase().includes(kw))
                return false;
            if (dateFrom || dateTo) {
                var rowDate = (r.dt || '').substring(0, 10);
                if (dateFrom && rowDate < dateFrom) return false;
                if (dateTo && rowDate > dateTo) return false;
            }
            return true;
        });
        renderPlHistory(filtered);
        document.getElementById('plHistSub').textContent = filtered.length + ' / ' + _plHistData.length + ' record(s)';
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

    /* Close history modal on backdrop click */
    document.addEventListener('click', function (e) {
        var m = document.getElementById('modalProductHistory');
        if (m && m.classList.contains('open') && e.target === m) closePlHistory();
    });

    /* Helpers */
    function formatDt(s) {
        if (!s) return '';
        var d = new Date(s.replace(' ', 'T'));
        if (isNaN(d.getTime())) return s;
        return d.toLocaleDateString('en-GB', { day: '2-digit', month: 'short', year: 'numeric' })
            + ' ' + d.toLocaleTimeString('en-GB', { hour: '2-digit', minute: '2-digit', second: '2-digit' });
    }
    function esc2(s) {
        return (s || '').toString()
            .replace(/&/g, '&amp;').replace(/</g, '&lt;')
            .replace(/>/g, '&gt;').replace(/"/g, '&quot;');
    }
</script>

<script src="../../Assets/js/bootstrap.bundle.min.js"></script>

<script>
    /* ══ MFG THEME ENGINE ══ */
    var THEME_KEY = 'mfg-theme';
    var CHANNEL_NAME = 'mfg-theme-channel';

    function applyTheme(t) {
        var h = document.documentElement;
        h.setAttribute('data-theme', t);
        h.style.background = t === 'dark' ? '#0a0f1e' : '#f0f4f8';
        h.style.colorScheme = t === 'dark' ? 'dark' : 'light';
        localStorage.setItem(THEME_KEY, t);
    }
    try {
        var _bc = new BroadcastChannel(CHANNEL_NAME);
        _bc.onmessage = function (e) { if (e.data && e.data.theme) applyTheme(e.data.theme); };
    } catch (e) { }
    window.addEventListener('message', function (e) {
        if (e.data && e.data.type === 'themeChange') applyTheme(e.data.theme);
    });
    window.addEventListener('storage', function (e) {
        if (e.key === THEME_KEY && e.newValue) applyTheme(e.newValue);
    });
    document.addEventListener('DOMContentLoaded', function () {
        if (typeof Sys !== 'undefined') {
            Sys.WebForms.PageRequestManager.getInstance().add_endRequest(function () {
                applyTheme(localStorage.getItem(THEME_KEY) || 'light');
            });
        }
    });

    /* ── Modal helpers (used by mfg-theme.css modal class) ── */
    function modalOpen(id) { var e = document.getElementById(id); if (e) e.classList.add('open'); }
    function modalClose(id) { var e = document.getElementById(id); if (e) e.classList.remove('open'); }
    document.addEventListener('keydown', function (e) {
        if (e.key !== 'Escape') return;
        /* Close mfg-modal first */
        var mfgOpen = document.querySelectorAll('.mfg-modal.open');
        if (mfgOpen.length) { mfgOpen[mfgOpen.length - 1].classList.remove('open'); return; }
        /* Then close regular modal */
        var open = document.querySelectorAll('.modal.open');
        if (open.length) modalClose(open[open.length - 1].id);
    });
    document.addEventListener('click', function (e) {
        if (e.target.classList && e.target.classList.contains('modal') && e.target.classList.contains('open'))
            modalClose(e.target.id);
    });

    /* ── Toast ── */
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

    /* ── Excel Export ── */
    function exportGridToExcel(gvId, filename) {
        var root = gvId ? document.getElementById(gvId) : null;
        var tbl = root ? (root.tagName === 'TABLE' ? root : root.querySelector('table')) : null;
        if (!tbl) {
            var all = document.querySelectorAll('.gridview-container table');
            for (var i = 0; i < all.length; i++) { if (all[i].offsetParent !== null) { tbl = all[i]; break; } }
        }
        if (!tbl) { alert('Table not found.'); return; }
        if (typeof XLSX === 'undefined') { alert('SheetJS not loaded.'); return; }
        var wb = XLSX.utils.book_new();
        var ws = XLSX.utils.table_to_sheet(tbl);
        XLSX.utils.book_append_sheet(wb, ws, 'Data');
        XLSX.writeFile(wb, filename + '_' + new Date().toISOString().slice(0, 10) + '.xlsx');
    }

    /* ── PDF ── */
    function showPDF(src) {
        var el = document.getElementById('pdfFrame'); if (el) el.src = src || '';
        var ov = document.getElementById('pdfOverlay'); if (ov) ov.style.display = 'block';
    }
    document.addEventListener('click', function (e) {
        if (e.target && e.target.id === 'pdfOverlay') e.target.style.display = 'none';
    });
</script>

</body>
</html>
