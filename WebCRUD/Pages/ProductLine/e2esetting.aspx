<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="e2esetting.aspx.vb" Inherits="WebCRUD.e2esetting" EnableEventValidation="false" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>E2E Setting</title>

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
        .hist-scroll{max-height:50vh;overflow-y:auto;border:1px solid var(--border,#e2e8f0);border-radius:8px;}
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
        .btn-export-hist{background:rgba(0,168,90,.1);color:#00a85a;border:1px solid rgba(0,168,90,.25);border-radius:8px;padding:7px 14px;font-size:12.5px;font-weight:600;font-family:inherit;cursor:pointer;display:inline-flex;align-items:center;gap:6px;transition:all .15s;}
        .btn-export-hist:hover{background:rgba(0,168,90,.18);}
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
                                        <div class="d-flex justify-content-between align-items-start">
                                            <h7 class="mb-0 fw-bold">Step-by-step guide:</h7>
                                            <button type="button" class="btn btn-primary btn-sml rounded-pill ms-3" onclick="showPDF()">Work Instructions</button>
                                        </div>
      
                                        <ul class="instruction-list">
                                            <li><span class="badge-info">Step 1</span> Click <strong>Add New Product</strong> to add new Product data</li>
                                            <li><span class="badge-info">Step 2</span> Use <strong>Filter</strong> to filter the data that will be displayed</li>
                                            <li><span class="badge-info">Step 3</span> Click <strong>Edit</strong> button on the row you want to modify</li>
                                            <li><span class="badge-info">Step 4</span> Update the values and click <strong>Update</strong> to save or <strong>Cancel</strong> to discard</li>
                                            <li><span class="badge-info">Step 5</span> Click <strong>Delete</strong> button on the row you want to delete</li>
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
                                <li class="breadcrumb-item active" aria-current="page">E2E Setting</li>
                            </ol>
                        </nav>
                    </div>

                    <!-- MODAL HISTORY -->
                    <div class="breadcrumb-actions">
                        <asp:HiddenField ID="hfModalOpen" runat="server" Value="0" />
                        <button type="button" class="btn btn-primary" onclick="openE2eHistory()">
                            <i class="bi bi-clock-history"></i> Change Log
                        </button>

                    </div>
                </div>

                <!-- SELECTION -->
                <div class="steps-bar">
                    <asp:LinkButton ID="btnBOMWPpnl" runat="server" CssClass="step-btn active" OnClick="btnBOMWPpnl_Click" CausesValidation="false">
                        BOM - WP List
                    </asp:LinkButton>

                    <div class="step-divider"></div>

                    <asp:LinkButton ID="btnPnl2" runat="server" CssClass="step-btn inactive" OnClick="btnPnl2_Click" CausesValidation="false">
                        ...
                    </asp:LinkButton>

                </div>

                <!-- === PANEL TRACEABILITY === -->
                <asp:UpdatePanel ID="pnlBOMWP" runat="server" ChildrenAsTriggers="true" UpdateMode="Conditional" CssClass="smooth-panel">
                    <ContentTemplate>

                        <div class="cards-row2">

                            <div class="content-card">
                                <div class="table-toolbar">
                                    <div class="table-toolbar-title"><h3 class="content-card-title"><i class="fas fa-list"></i> BOM - WP List</h3></div>
                                    <div class="table-toolbar-actions">
                                        
                                    </div>
                                </div>

                                <div class="filter-section">

                                    <div class="filter-group" style="flex:0 0 220px;">
                                        <label>Search by</label>
                                        <asp:DropDownList ID="ddlSearchBy" runat="server" CssClass="form-select" AutoPostBack="true" OnSelectedIndexChanged="ddlSearchBy_SelectedIndexChanged">
                                            <asp:ListItem Text="Reference" Value="reference"></asp:ListItem>
                                            <asp:ListItem Text="Line" Value="line" Selected="True"></asp:ListItem>
                                        </asp:DropDownList>
                                    </div>

                                    <div class="filter-group" id="wrapLine" runat="server">
                                        <label>Line</label>
                                        <asp:DropDownList ID="ddlLine" runat="server" CssClass="form-select"></asp:DropDownList>
                                    </div>

                                    <div class="filter-group" id="wrapRef" runat="server" visible="false">
                                        <label>Reference</label>
                                        <asp:TextBox ID="txtReference" runat="server" CssClass="form-control" placeholder="-- Reference --"></asp:TextBox>
                                    </div>

                                    <div class="filter-group" style="flex:0 0 auto;">
                                        <label>&nbsp;</label>
                                        <div>
                                        <asp:Button ID="btnSearch" runat="server" Text="Search" CssClass="btn btn-primary" OnClick="btnSearch_Click" />
                                        <asp:Button ID="btnClear" runat="server" Text="Clear" CssClass="btn btn-secondary ms-2" OnClick="btnClear_Click" CausesValidation="false" />
                                        </div>
                                    </div>

                                </div>

                            </div>

                            <div class="breadcrumb-actions" style="margin-bottom:12px">
                                <!-- OPEN MODAL BUTTON -->
                                  <a id="openModalAddProduct" class="btn-link-action btn-add" style="height:100%" href="javascript:void(0);">
                                    <i class="fas fa-plus-circle"></i> Add New Product
                                  </a>

                                  <!-- MODAL ADD PRODUCT -->
                                  <div class="modal" id="modalAddProduct" runat="server" ClientIDMode="Static">
                                    <div class="modal-inner" onclick="event.stopPropagation()">
                                        <div class="modal-title">
                                            <div class="modal-title-left"><i class="fas fa-screwdriver"></i> Add New Product</div>
                                            <button class="modal-close-x" type="button" onclick="modalClose('modalAddProduct')"><i class="bi bi-x-lg"></i></button>
                                        </div>

                                      <!-- Row 1 -->
                                      <div class="filter-section">
                                        <div class="filter-group">
                                          <label>Line</label>
                                          <asp:DropDownList ID="ddlAddLine" runat="server" CssClass="form-select"
                                              AppendDataBoundItems="true">
                                            
                                          </asp:DropDownList>
                                          <asp:RequiredFieldValidator ID="rfvAddLine" runat="server"
                                              ControlToValidate="ddlAddLine" InitialValue=""
                                              ValidationGroup="AddProduct"
                                              ErrorMessage="Please choose Line" CssClass="text-danger" Display="Dynamic" />
                                        </div>

                                        <div class="filter-group">
                                          <label>Reference</label>
                                          <asp:TextBox ID="txtAddReference" runat="server" CssClass="form-control" placeholder="-- Reference --"></asp:TextBox>
                                          <asp:RequiredFieldValidator ID="rfvAddReference" runat="server"
                                              ControlToValidate="txtAddReference" ValidationGroup="AddProduct"
                                              ErrorMessage="Please fill the Reference" CssClass="text-danger" Display="Dynamic" />
                                        </div>
                                      </div>

                                      <!-- Row 2 -->
                                      <div class="filter-section">
                                        <div class="filter-group">
                                          <label>BOM</label>
                                          <asp:TextBox ID="txtAddBOM" runat="server" CssClass="form-control" placeholder="-- BOM --"></asp:TextBox>
                                          <asp:RequiredFieldValidator ID="rfvAddBOM" runat="server"
                                              ControlToValidate="txtAddBOM" ValidationGroup="AddProduct"
                                              ErrorMessage="Please fill the BOM" CssClass="text-danger" Display="Dynamic" />
                                          <asp:RegularExpressionValidator ID="revAddBOM" runat="server"
                                              ControlToValidate="txtAddBOM" ValidationGroup="AddProduct"
                                              ValidationExpression="^\d+$" ErrorMessage="BOM must be numeric"
                                              CssClass="text-danger" Display="Dynamic" />
                                        </div>
                                        <div class="filter-group">
                                          <label>Work Plan</label>
                                          <asp:TextBox ID="txtAddWP" runat="server" CssClass="form-control" placeholder="-- Work Plan --"></asp:TextBox>
                                          <asp:RequiredFieldValidator ID="rfvAddWP" runat="server"
                                              ControlToValidate="txtAddWP" ValidationGroup="AddProduct"
                                              ErrorMessage="Please fill the Work Plan" CssClass="text-danger" Display="Dynamic" />
                                          <asp:RegularExpressionValidator ID="revAddWP" runat="server"
                                              ControlToValidate="txtAddWP" ValidationGroup="AddProduct"
                                              ValidationExpression="^\d+$" ErrorMessage="WP must be numeric"
                                              CssClass="text-danger" Display="Dynamic" />
                                        </div>
                                      </div>

                                      <!-- Actions -->
                                      <div class="filter-group">
                                        <asp:Button ID="btnAdd" runat="server" Text="Add Product"
                                            CssClass="btn btn-success" ValidationGroup="AddProduct" OnClick="btnAdd_Click" />
                                        <button type="button" class="btn btn-secondary" onclick="closeAddModal()">Cancel</button>
                                      </div>
                                    </div>
                                  </div>
                                </div>

                        </div>
                    
                        <div class="content-card mt-3">
                            <div class="table-toolbar">
                                <div class="table-toolbar-title"><h3 class="content-card-title"><i class="fas fa-table"></i> Product List</h3></div>
                                <div class="table-toolbar-actions">
                                    <button type="button" class="btn btn-export btn-sm" onclick="exportGridToExcel(null,'E2ESetting')">
                                        <i class="bi bi-file-earmark-excel"></i> Export Excel
                                    </button>
                                </div>
                            </div>
                            <div class="gridview-container">
                                <asp:GridView ID="gvBOMWP" runat="server"
                                    AutoGenerateColumns="False"
                                    CssClass="table table-striped table-bordered table-hover"
                                    AllowPaging="true" PageSize="20"
                                    OnPageIndexChanging="gvBOMWP_PageIndexChanging"
                                    DataKeyNames="id"
                                    OnRowEditing="gvBOMWP_RowEditing"    
                                    OnRowCancelingEdit="gvBOMWP_RowCancelingEdit"    
                                    OnRowUpdating="gvBOMWP_RowUpdating"    
                                    OnRowDeleting="gvBOMWP_RowDeleting"   
                                    OnRowDataBound="gvBOMWP_RowDataBound" 
                                    OnPreRender="gvBOMWP_PreRender"
                                    UseAccessibleHeader="true"
                                    PagerStyle-CssClass="gv-pager"
                                    PagerSettings-Mode="NumericFirstLast"
                                    PagerSettings-PreviousPageText="Previous"
                                    PagerSettings-NextPageText="Next"
                                    PagerSettings-PageButtonCount="7"
                                    EmptyDataText="No data.">

                                    <Columns>
                                    <asp:BoundField DataField="id" HeaderText="ID" ReadOnly="True" Visible="False" />

                                    <asp:TemplateField HeaderText="Line" >
                                        <ItemTemplate><%# Eval("Line") %></ItemTemplate>
                                        <EditItemTemplate>
                                        <asp:TextBox ID="txtLine" runat="server" CssClass="form-control" Text='<%# Bind("Line") %>' />
                                        </EditItemTemplate>
                                    </asp:TemplateField>

                                    <asp:TemplateField HeaderText="Reference">
                                        <ItemTemplate><%# Eval("Reference") %></ItemTemplate>
                                        <EditItemTemplate>
                                        <asp:TextBox ID="txtRef" runat="server" CssClass="form-control" Text='<%# Bind("Reference") %>' />
                                        </EditItemTemplate>
                                    </asp:TemplateField>

                                    <asp:TemplateField HeaderText="BOM">
                                        <ItemTemplate><%# Eval("BOM") %></ItemTemplate>
                                        <EditItemTemplate>
                                        <asp:TextBox ID="txtBOM" runat="server" CssClass="form-control" Text='<%# Bind("BOM") %>' />
                                        </EditItemTemplate>
                                    </asp:TemplateField>

                                    <asp:TemplateField HeaderText="WP">
                                        <ItemTemplate><%# Eval("WP") %></ItemTemplate>
                                        <EditItemTemplate>
                                        <asp:TextBox ID="txtWP" runat="server" CssClass="form-control" Text='<%# Bind("WP") %>' />
                                        </EditItemTemplate>
                                    </asp:TemplateField>

                                    <asp:TemplateField HeaderText="Actions">
                                        <ItemTemplate>

                                        

                                        <asp:Button ID="btnEdit" runat="server" Text="Edit"
                                            CommandName="Edit" CausesValidation="false" CssClass="btn btn-warning btn-sm" />
                                        <asp:Button ID="btnDelete" runat="server" Text="Delete"
                                            CommandName="Delete" CausesValidation="false" CssClass="btn btn-danger btn-sm"
                                            OnClientClick="return confirm('Are you sure you want to delete?');" />

                                        </ItemTemplate>
                                        <EditItemTemplate>

                                        <asp:Button ID="btnUpdate" runat="server" Text="Update"
                                            CommandName="Update" CausesValidation="false" CssClass="btn btn-success btn-sm" UseSubmitBehavior="false"/>
                                        <asp:Button ID="btnCancel" runat="server" Text="Cancel"
                                            CommandName="Cancel" CausesValidation="false" CssClass="btn btn-secondary btn-sm" UseSubmitBehavior="false"/>

                                        </EditItemTemplate>
                                    </asp:TemplateField>
                                    </Columns>
                                </asp:GridView>    
                            </div>
                        </div>

                    </ContentTemplate>
                </asp:UpdatePanel>

                <!-- === PANEL STATION === -->
                <asp:UpdatePanel ID="pnl2" runat="server" ChildrenAsTriggers="true" UpdateMode="Conditional" CssClass="smooth-panel">
                  <ContentTemplate>

                  </ContentTemplate>
                </asp:UpdatePanel>

            </div>
        </div>

        <!-- ══ MODAL: HISTORY (client-side PageMethod) ══ -->
        <div class="mfg-modal" id="modalE2eHistory">
            <div class="mbox mbox-wide" onclick="event.stopPropagation()">
                <div class="mhdr">
                    <div class="mhdr-l">
                        <div class="mhdr-ic ic-gray"><i class="bi bi-clock-history"></i></div>
                        <div><h4>Change Log</h4><div class="msub" id="e2eHistSub">Loading...</div></div>
                    </div>
                    <button class="mbtn-x" type="button" onclick="closeE2eHistory()"><i class="bi bi-x-lg"></i></button>
                </div>
                <div class="hist-filter-bar">
                    <div class="hist-filter-search">
                        <i class="bi bi-search hist-filter-ico"></i>
                        <input type="text" id="e2eHistSearch" placeholder="Filter by user, field, value..." oninput="e2eHistFilter()" />
                    </div>
                    <div class="hist-filter-dates">
                        <span class="hist-date-lbl"><i class="bi bi-calendar3"></i> From</span>
                        <input type="date" id="e2eHistDateFrom" onchange="e2eHistFilter()" />
                        <span class="hist-date-lbl">To</span>
                        <input type="date" id="e2eHistDateTo" onchange="e2eHistFilter()" />
                        <button type="button" class="hist-date-clear" onclick="clearE2eHistFilter()" title="Clear filters">
                            <i class="bi bi-x-circle"></i>
                        </button>
                    </div>
                </div>
                <div class="hist-scroll">
                    <table class="hist-tbl" id="e2eHistTable">
                        <thead>
                            <tr>
                                <th>Date/Time</th><th>User</th><th>Action</th>
                                <th>Record ID</th><th>Field</th><th>Old Value</th><th>New Value</th>
                            </tr>
                        </thead>
                        <tbody id="e2eHistBody">
                            <tr><td colspan="7" class="hist-empty"><i class="bi bi-hourglass-split"></i> Loading...</td></tr>
                        </tbody>
                    </table>
                </div>
                <div class="mftr">
                    <button type="button" class="btn-export-hist" onclick="exportE2eHistory()">
                        <i class="bi bi-file-earmark-excel"></i> Export Excel
                    </button>
                    <button type="button" class="btn btn-secondary" onclick="closeE2eHistory()">Close</button>
                </div>
            </div>
        </div>

        <!-- PDF MODAL -->
        <div id="pdfOverlay" style="display:none; position:fixed; inset:0; background:rgba(0,0,0,0.7);z-index:9999; padding:40px;">
          <div style="background:white; width:100%; height:100%;">
              <embed id="pdfFrame" type="application/pdf" style="width:100%; height:100%;" />
          </div>
        </div>

    </form>
    <script src="https://cdn.jsdelivr.net/npm/echarts@5/dist/echarts.min.js"></script>

    <!-- PDF MODAL -->
    <script>
        function showPDF() {
            document.getElementById("pdfFrame").src = "../../Assets/pdf/OWS_E2Esetting.pdf";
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

    <!-- HEADER -->
    <script>
        window.addEventListener('load', function () {
            var headerFrame = document.getElementById('headerFrame');
            if (headerFrame && headerFrame.contentWindow) {
                headerFrame.contentWindow.postMessage({ type: 'setHeaderInfo', title: 'E2E Setting', icon: 'bi bi-list-task' }, '*');
            }
        });
    </script>

    <!-- BUTTON SELECTION -->
    <script>
        (function () {

            const KEY = "jigStepActive";

            function apply(step) {
                const bomwp = document.getElementById("<%= btnBOMWPpnl.ClientID %>");
                const pnl2 = document.getElementById("<%= btnPnl2.ClientID %>");

                if (!bomwp || !pnl2) return;

                bomwp.classList.toggle("active", step === "bomwp");
                pnl2.classList.toggle("active", step === "pnl2");

                bomwp.classList.toggle("inactive", step !== "bomwp");
                pnl2.classList.toggle("inactive", step !== "pnl2");
            }

            function bind() {
                const bomwp = document.getElementById("<%= btnBOMWPpnl.ClientID %>");
                const pnl2 = document.getElementById("<%= btnPnl2.ClientID %>");

                if (bomwp && !bomwp.dataset.bound) {
                    bomwp.addEventListener("click", () => sessionStorage.setItem(KEY, "bomwp"));
                    bomwp.dataset.bound = "1";
                }
                if (pnl2 && !pnl2.dataset.bound) {
                    pnl2.addEventListener("click", () => sessionStorage.setItem(KEY, "pnl2"));
                    pnl2.dataset.bound = "1";
                }

            }

            function init() {
                const last = sessionStorage.getItem(KEY) || "bomwp";
                apply(last);
                bind();
            }

            Sys.Application.add_load(init);

        })();
    </script>

    <!-- MODAL HISTORY — client-side PageMethod -->
    <script>
        function formatDt(s) {
            if (!s) return '';
            var d = new Date(s.toString().replace(' ', 'T'));
            if (isNaN(d.getTime())) return s;
            return d.toLocaleDateString('en-GB',{day:'2-digit',month:'short',year:'numeric'})
                 + ' ' + d.toLocaleTimeString('en-GB',{hour:'2-digit',minute:'2-digit',second:'2-digit'});
        }
        function esc2(s) {
            return (s||'').toString()
                .replace(/&/g,'&amp;').replace(/</g,'&lt;')
                .replace(/>/g,'&gt;').replace(/"/g,'&quot;');
        }

        var _e2eHistData = [];

        function openE2eHistory() {
            var m = document.getElementById('modalE2eHistory');
            if (m) m.classList.add('open');
            loadE2eHistory();
        }
        function closeE2eHistory() {
            var m = document.getElementById('modalE2eHistory');
            if (m) m.classList.remove('open');
        }
        function loadE2eHistory() {
            document.getElementById('e2eHistBody').innerHTML =
                '<tr><td colspan="7" class="hist-empty"><i class="bi bi-hourglass-split"></i> Loading...</td></tr>';
            document.getElementById('e2eHistSub').textContent = 'Loading...';
            PageMethods.GetE2eHistory(function(data) {
                _e2eHistData = data || [];
                document.getElementById('e2eHistSub').textContent = _e2eHistData.length + ' record(s)';
                renderE2eHistory(_e2eHistData);
            }, function(err) {
                document.getElementById('e2eHistBody').innerHTML =
                    '<tr><td colspan="7" class="hist-empty" style="color:#ef4444;">Error loading history.</td></tr>';
            });
        }
        function renderE2eHistory(rows) {
            var tb = document.getElementById('e2eHistBody');
            if (!rows || !rows.length) {
                tb.innerHTML = '<tr><td colspan="7" class="hist-empty"><i class="bi bi-inbox"></i> No history found.</td></tr>';
                return;
            }
            var html = '';
            rows.forEach(function(r) {
                var actCls = r.action === 'addproduct' ? 'hb-add'
                           : r.action === 'deleteproduct' ? 'hb-delete' : 'hb-edit';
                var actLabel = r.action === 'addproduct' ? 'ADD'
                             : r.action === 'deleteproduct' ? 'DELETE' : 'EDIT';
                html += '<tr>'
                    + '<td style="white-space:nowrap;font-size:11px;">' + esc2(formatDt(r.dt)) + '</td>'
                    + '<td>' + esc2(r.user) + '</td>'
                    + '<td><span class="hbadge ' + actCls + '">' + esc2(actLabel) + '</span></td>'
                    + '<td style="font-size:10px;max-width:100px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;" title="' + esc2(r.recordId) + '">' + esc2(r.recordId) + '</td>'
                    + '<td style="font-weight:600;">' + esc2(r.field) + '</td>'
                    + '<td style="color:#ef4444;max-width:130px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;" title="' + esc2(r.oldVal) + '">' + esc2(r.oldVal) + '</td>'
                    + '<td style="color:#00d4aa;max-width:130px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;" title="' + esc2(r.newVal) + '">' + esc2(r.newVal) + '</td>'
                    + '</tr>';
            });
            tb.innerHTML = html;
        }
        function e2eHistFilter() {
            var kw       = (document.getElementById('e2eHistSearch').value || '').toLowerCase();
            var dateFrom = document.getElementById('e2eHistDateFrom').value;
            var dateTo   = document.getElementById('e2eHistDateTo').value;
            var filtered = _e2eHistData.filter(function(r) {
                if (kw && !(r.user + r.recordId + r.field + r.oldVal + r.newVal + r.action).toLowerCase().includes(kw)) return false;
                if (dateFrom || dateTo) {
                    var rowDate = (r.dt || '').toString().substring(0, 10);
                    if (!rowDate || rowDate.length < 10) return true;
                    if (dateFrom && rowDate < dateFrom) return false;
                    if (dateTo   && rowDate > dateTo  ) return false;
                }
                return true;
            });
            renderE2eHistory(filtered);
            document.getElementById('e2eHistSub').textContent = filtered.length + ' / ' + _e2eHistData.length + ' record(s)';
        }
        function clearE2eHistFilter() {
            document.getElementById('e2eHistSearch').value = '';
            document.getElementById('e2eHistDateFrom').value = '';
            document.getElementById('e2eHistDateTo').value = '';
            renderE2eHistory(_e2eHistData);
            document.getElementById('e2eHistSub').textContent = _e2eHistData.length + ' record(s)';
        }
        function exportE2eHistory() {
            if (typeof XLSX === 'undefined') return;
            var tbl = document.getElementById('e2eHistTable');
            if (!tbl) return;
            var wb = XLSX.utils.book_new();
            XLSX.utils.book_append_sheet(wb, XLSX.utils.table_to_sheet(tbl), 'ChangeLog');
            XLSX.writeFile(wb, 'E2ESetting_ChangeLog_' + new Date().toISOString().slice(0,10) + '.xlsx');
        }
        document.addEventListener('click', function(e) {
            var m = document.getElementById('modalE2eHistory');
            if (m && m.classList.contains('open') && e.target === m) closeE2eHistory();
        });
        document.addEventListener('keydown', function(e) {
            if (e.key === 'Escape') {
                var m = document.getElementById('modalE2eHistory');
                if (m && m.classList.contains('open')) { closeE2eHistory(); return; }
            }
        });
    </script>

    <!-- MODAL ADD PRODUCT -->
    <script>
        (function () {
            function bindAddModalEvents() {
                var openBtn = document.getElementById('openModalAddProduct');
                var modal = document.getElementById('modalAddProduct');
                if (openBtn && modal) {
                    openBtn.onclick = function (e) { e.preventDefault(); openAddModal(); };
                }

                // click backdrop untuk close
                document.addEventListener('click', function (ev) {
                    var m = document.getElementById('modalAddProduct');
                    if (!m) return;
                    if (m.classList.contains('open') && ev.target === m) {
                        closeAddModal();
                    }
                });

                // esc untuk close
                document.addEventListener('keydown', function (ev) {
                    if (ev.key === 'Escape') closeAddModal();
                });
            }

            window.openAddModal = function () {
                var m = document.getElementById('modalAddProduct');
                if (m) m.classList.add('open');
            };
            window.closeAddModal = function () {
                var m = document.getElementById('modalAddProduct');
                if (m) m.classList.remove('open');
            };

            // Pastikan re-bind setelah partial postback UpdatePanel
            if (window.Sys && Sys.Application) {
                Sys.Application.add_load(bindAddModalEvents);
            } else {
                window.addEventListener('load', bindAddModalEvents);
            }
        })();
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

</body>
</html>

