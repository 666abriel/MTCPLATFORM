<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="debugtraceability.aspx.vb" Inherits="WebCRUD.debugtraceability" EnableEventValidation="false" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>Debug Traceability</title>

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
    <link href="https://cdnjs.cloudflare.com/ajax/libs/select2/4.0.13/css/select2.min.css" rel="stylesheet" />
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons/font/bootstrap-icons.css"/>
    <link rel="stylesheet" href="../../Assets/css/mfg-theme.css" />

    <style>
        html,body{transition:background .25s,color .25s!important;}

        /* ── LS-HERO ── */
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
        .ls-hero .breadcrumb-actions{position:relative;z-index:1;display:flex;
          align-items:center;gap:8px;flex-wrap:wrap}
        .hero-live{
            display:inline-flex;
            align-items:center;
            gap:6px;
            margin-top:10px;
            background:rgba(0,212,170,.1);
            border:1px solid rgba(0,212,170,.2);
            border-radius:100px;
            padding:3px 10px;
            font-size:11px;
            font-weight:600;
            color:var(--accent);
        }
        .badge-fail{
            background:rgba(239,68,68,.12);
            color:#ef4444;
            border:1px solid rgba(239,68,68,.3);
            padding:3px 8px;
            border-radius:6px;
            font-weight:700;
            font-size:11px;
        }
        .badge-pass {
            background: rgba(16,185,129,.15);
            color: #10b981;
            border: 1px solid rgba(16,185,129,.4);
            padding:3px 8px;
            border-radius:6px;
            font-weight:700;
            font-size:11px;
        }

    </style>

    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/select2/4.0.13/js/select2.min.js"></script>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/xlsx/0.18.5/xlsx.full.min.js"></script>
</head>
<body>
<form id="form1" runat="server">
    <asp:ScriptManager ID="ScriptManager1" runat="server" EnablePageMethods="true"/>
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

            <!-- LS-HERO -->
            <div class="ls-hero">
                <div class="ls-hero-left">
                    <div class="ls-hero-tag">Manufacturing · Traceability</div>
                    <div class="ls-hero-title">Debug <span>Traceability</span></div>
                    <div id="dbgHeroTime">Ready</div>
                </div>
                <div class="breadcrumb-actions">
                    <%-- Add New Routing button: only visible when Routing tab is active --%>
                    <a id="btnOpenAddRouting" class="btn-link-action btn-add"
                        href="javascript:void(0);" onclick="modalOpen('modalAddRouting')"
                        style="display:none">
                        <i class="fas fa-plus-circle"></i> Add New Routing
                    </a>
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
                                            onclick="showPDF('../../Assets/pdf/OWS_DebugTraceability.pdf')">
                                            <i class="bi bi-file-pdf"></i> Work Instructions
                                        </button>
                                    </div>
                                    <ul class="instruction-list">
                                        <li><span class="badge-info">Traceability</span> Type <strong>Product Serial Number (PSN)</strong> then click <strong>Search</strong> to display trace data</li>
                                        <li><span class="badge-info">Traceability</span> Click <strong>Edit</strong> to modify a row — update Reference, Station, Next To, Stat, Failure, or Created fields</li>
                                        <li><span class="badge-info">Traceability</span> Click <strong>Delete</strong> to remove a trace record (confirmation required)</li>
                                        <li><span class="badge-info">Station</span> Select <strong>Filter by</strong> criteria and type keyword, then click <strong>Search</strong></li>
                                        <li><span class="badge-info">Routing</span> Search by <strong>Product ID</strong> or <strong>Reference</strong> to view routing data</li>
                                        <li><span class="badge-info">Routing</span> Click <strong>Add New Routing</strong> to create a new routing entry</li>
                                        <li><span class="badge-info">Routing</span> Click <strong>Edit</strong> / <strong>Delete</strong> on a routing row to modify or remove it</li>
                                    </ul>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </asp:Panel>

            <!-- STEP TABS -->
            <div class="steps-bar">
                <asp:LinkButton ID="btnTraceabilityPnl" runat="server" CssClass="step-btn active"
                    OnClick="btnTraceabilityPnl_Click" CausesValidation="false">
                    <i class="bi bi-search" style="margin-right:5px"></i>Traceability
                </asp:LinkButton>
                <div class="step-divider"></div>
                <asp:LinkButton ID="btnStationPnl" runat="server" CssClass="step-btn inactive"
                    OnClick="btnStationPnl_Click" CausesValidation="false">
                    <i class="bi bi-building" style="margin-right:5px"></i>Station
                </asp:LinkButton>
                <div class="step-divider"></div>
                <asp:LinkButton ID="btnRoutingPnl" runat="server" CssClass="step-btn inactive"
                    OnClick="btnRoutingPnl_Click" CausesValidation="false">
                    <i class="bi bi-diagram-3" style="margin-right:5px"></i>Routing
                </asp:LinkButton>
            </div>

            <!-- ══ PANEL: TRACEABILITY ══ -->
            <asp:UpdatePanel ID="pnlTraceability" runat="server" ChildrenAsTriggers="true"
                UpdateMode="Conditional" CssClass="smooth-panel">
                <ContentTemplate>

                    <!-- Search card -->
                    <div class="content-card">
                        <div class="table-toolbar">
                            <div class="table-toolbar-title">
                                <h3 class="content-card-title">
                                    <i class="fas fa-screwdriver-wrench"></i> PSN Search
                                </h3>
                            </div>
                        </div>
                        <div class="filter-section">
                            <div class="filter-group">
                                <label>Product Serial Number</label>
                                <asp:TextBox ID="txtSearchPSN" runat="server" CssClass="form-control"
                                    AutoPostBack="True" OnTextChanged="btnSearchPSN_Click"
                                    placeholder="Enter PSN..."/>
                            </div>
                            <div class="filter-group" style="flex:0 0 auto;align-self:flex-end;">
                                <asp:Button ID="btnSearchPSN" runat="server" Text="Search"
                                    CssClass="btn btn-success" OnClick="btnSearchPSN_Click"/>
                                <asp:Button ID="btnClearPSN" runat="server" Text="Clear"
                                    CssClass="btn btn-secondary ms-2" OnClick="btnClearPSN_Click"
                                    CausesValidation="false"/>
                            </div>
                        </div>
                    </div>

                    <!-- Result grid -->
                    <asp:Panel ID="pnlTraceabilitySeach" runat="server" Visible="false">
                        <div class="content-card mt-3">
                            <div class="table-toolbar">
                                <div class="table-toolbar-title">
                                    <h3 class="content-card-title" style="margin-bottom:0">
                                        <i class="bi bi-table"></i> Trace Data
                                    </h3>
                                </div>
                                <div class="table-toolbar-actions">
                                    <asp:Label ID="lblResultInfo" runat="server" CssClass="text-muted"
                                        style="font-size:12px"/>
                                </div>
                            </div>
                            <div class="gridview-container" id="gridScrollHost">
                                <asp:UpdatePanel ID="updGrid" runat="server" UpdateMode="Conditional"
                                    ChildrenAsTriggers="true">
                                    <ContentTemplate>
                                        <asp:GridView ID="gvTraceability" runat="server"
                                            AutoGenerateColumns="False"
                                            CssClass="table table-striped table-bordered table-hover"
                                            DataKeyNames="serial_number,station_number,created"
                                            OnRowEditing="gvTraceability_RowEditing"
                                            OnRowUpdating="gvTraceability_RowUpdating"
                                            OnRowCancelingEdit="gvTraceability_RowCancelingEdit"
                                            OnRowCommand="gvTraceability_RowCommand"
                                            OnRowDataBound="gvTraceability_RowDataBound"
                                            UseAccessibleHeader="true"
                                            OnPreRender="gvTraceability_PreRender">
                                            <Columns>
                                                <asp:TemplateField HeaderText="PSN">
                                                    <ItemTemplate><%# Eval("serial_number") %></ItemTemplate>
                                                </asp:TemplateField>

                                                <asp:TemplateField HeaderText="Reference">
                                                    <ItemTemplate><%# Eval("reference") %></ItemTemplate>
                                                    <EditItemTemplate>
                                                        <asp:TextBox ID="txtRef" runat="server" CssClass="form-control"
                                                            Text='<%# Bind("reference") %>'/>
                                                    </EditItemTemplate>
                                                </asp:TemplateField>

                                                <asp:TemplateField HeaderText="Station Number">
                                                    <ItemTemplate><%# Eval("station_number") %></ItemTemplate>
                                                    <EditItemTemplate>
                                                        <asp:TextBox ID="txtStation" runat="server" CssClass="form-control"
                                                            Text='<%# Bind("station_number") %>'/>
                                                    </EditItemTemplate>
                                                </asp:TemplateField>

                                                <asp:BoundField HeaderText="Station Desc"
                                                    DataField="station_description" ReadOnly="True"/>

                                                <asp:TemplateField HeaderText="Next To">
                                                    <ItemTemplate><%# Eval("next_to") %></ItemTemplate>
                                                    <EditItemTemplate>
                                                        <asp:TextBox ID="txtNextTo" runat="server" CssClass="form-control"
                                                            Text='<%# Bind("next_to") %>'/>
                                                    </EditItemTemplate>
                                                </asp:TemplateField>

                                                <asp:TemplateField HeaderText="Stat">
                                                    <ItemTemplate>
                                                        <span class='badge <%# If(Eval("stat").ToString() = "PASS", "badge-pass", "badge-fail") %>'>
                                                            <%# Eval("stat") %>
                                                        </span>
                                                    </ItemTemplate>
                                                    <EditItemTemplate>
                                                        <asp:DropDownList ID="ddlStat" runat="server" CssClass="form-select"
                                                            SelectedValue='<%# Bind("stat") %>'>
                                                            <asp:ListItem Text="PASS" Value="PASS"/>
                                                            <asp:ListItem Text="FAIL" Value="FAIL"/>
                                                        </asp:DropDownList>
                                                    </EditItemTemplate>
                                                </asp:TemplateField>

                                                <asp:TemplateField HeaderText="Failure">
                                                    <ItemTemplate><%# Eval("failure") %></ItemTemplate>
                                                    <EditItemTemplate>
                                                        <asp:TextBox ID="txtFailure" runat="server" CssClass="form-control"
                                                            Text='<%# Bind("failure") %>' TextMode="MultiLine" Rows="2"/>
                                                    </EditItemTemplate>
                                                </asp:TemplateField>

                                                <asp:TemplateField HeaderText="Created">
                                                    <ItemTemplate>
                                                        <%# String.Format("{0:yyyy-MM-dd HH:mm:ss}", Eval("created")) %>
                                                    </ItemTemplate>
                                                    <EditItemTemplate>
                                                        <asp:TextBox ID="txtCreated" runat="server" CssClass="form-control"
                                                            Text='<%# Bind("created","{0:yyyy-MM-dd HH:mm:ss}") %>'/>
                                                    </EditItemTemplate>
                                                </asp:TemplateField>

                                                <asp:BoundField HeaderText="Routing No."
                                                    DataField="routing_number" ReadOnly="True"/>

                                                <asp:TemplateField HeaderText="Actions">
                                                    <ItemTemplate>
                                                        <div class="action-buttons">
                                                            <asp:LinkButton ID="btnEdit" runat="server"
                                                                CssClass="btn btn-warning btn-sm"
                                                                CommandName="Edit">Edit</asp:LinkButton>
                                                            <asp:LinkButton ID="btnDelete" runat="server"
                                                                CssClass="btn btn-danger btn-sm"
                                                                CommandName="DeleteRow"
                                                                CommandArgument='<%# Eval("serial_number") & "|" & Eval("station_number") & "|" & String.Format("{0:O}", Eval("created")) %>'
                                                                OnClientClick="return confirm('Delete this trace record?');">
                                                                Delete</asp:LinkButton>
                                                        </div>
                                                    </ItemTemplate>
                                                    <EditItemTemplate>
                                                        <div class="action-buttons">
                                                            <asp:LinkButton ID="btnUpdate" runat="server"
                                                                CssClass="btn btn-success btn-sm"
                                                                CommandName="Update">Update</asp:LinkButton>
                                                            <asp:LinkButton ID="btnCancel" runat="server"
                                                                CssClass="btn btn-secondary btn-sm"
                                                                CommandName="Cancel">Cancel</asp:LinkButton>
                                                        </div>
                                                    </EditItemTemplate>
                                                </asp:TemplateField>
                                            </Columns>
                                        </asp:GridView>
                                    </ContentTemplate>
                                </asp:UpdatePanel>
                            </div>
                        </div>
                    </asp:Panel>

                </ContentTemplate>
            </asp:UpdatePanel>

            <!-- ══ PANEL: STATION ══ -->
            <asp:UpdatePanel ID="pnlStation" runat="server" ChildrenAsTriggers="true"
                UpdateMode="Conditional" CssClass="smooth-panel">
                <ContentTemplate>

                    <!-- Search card -->
                    <div class="content-card">
                        <div class="table-toolbar">
                            <div class="table-toolbar-title">
                                <h3 class="content-card-title">
                                    <i class="bi bi-search"></i> Search Station
                                </h3>
                            </div>
                        </div>
                        <div class="filter-section">
                            <div class="filter-group" style="flex:0 0 200px;">
                                <label>Filter by</label>
                                <asp:DropDownList ID="ddlStationFilterBy" runat="server" CssClass="form-select">
                                    <asp:ListItem Text="Station Number"  Value="station_number" Selected="True"/>
                                    <asp:ListItem Text="Station Group"   Value="station_group"/>
                                    <asp:ListItem Text="Routing Number"  Value="routing_number"/>
                                </asp:DropDownList>
                            </div>
                            <div class="filter-group">
                                <label>Keyword</label>
                                <asp:TextBox ID="txtSearchStation" runat="server" CssClass="form-control"
                                    AutoPostBack="True" OnTextChanged="btnSearchStation_Click"
                                    placeholder="Search..."/>
                            </div>
                            <div class="filter-group" style="flex:0 0 auto;align-self:flex-end;">
                                <asp:Button ID="btnSearchStation" runat="server" Text="Search"
                                    CssClass="btn btn-primary" OnClick="btnSearchStation_Click"/>
                                <asp:Button ID="btnClearStation" runat="server" Text="Clear"
                                    CssClass="btn btn-secondary ms-2" OnClick="btnClearStation_Click"
                                    CausesValidation="false"/>
                            </div>
                        </div>
                    </div>

                    <!-- Station grid -->
                    <div class="content-card mt-3">
                        <div class="table-toolbar">
                            <div class="table-toolbar-title">
                                <h3 class="content-card-title" style="margin-bottom:0">
                                    <i class="bi bi-table"></i> Station List
                                </h3>
                            </div>
                        </div>
                        <div class="gridview-container mt-2">
                            <asp:GridView ID="gvStation" runat="server"
                                AutoGenerateColumns="False"
                                CssClass="table table-striped table-bordered table-hover"
                                AllowPaging="true" PageSize="10"
                                OnPageIndexChanging="gvStation_PageIndexChanging"
                                UseAccessibleHeader="true"
                                OnPreRender="gvStation_PreRender"
                                PagerStyle-CssClass="gv-pager"
                                PagerSettings-Mode="NumericFirstLast"
                                PagerSettings-PageButtonCount="7"
                                EmptyDataText="No station data found.">
                                <Columns>
                                    <asp:BoundField DataField="station_number"      HeaderText="Station Number"  ItemStyle-Wrap="false"/>
                                    <asp:BoundField DataField="station_description" HeaderText="Station Desc"/>
                                    <asp:BoundField DataField="station_group"       HeaderText="Station Group"   ItemStyle-Wrap="false"/>
                                    <asp:BoundField DataField="pass_group"          HeaderText="Pass Group"      ItemStyle-Wrap="false"/>
                                    <asp:BoundField DataField="pass_station"        HeaderText="Pass Station"/>
                                    <asp:BoundField DataField="routing_number"      HeaderText="Routing No."     ItemStyle-Wrap="false"/>
                                    <asp:BoundField DataField="debug_routing"       HeaderText="Debug Routing"   ItemStyle-Wrap="false"/>
                                </Columns>
                            </asp:GridView>
                        </div>
                    </div>

                </ContentTemplate>
            </asp:UpdatePanel>

            <!-- ══ PANEL: ROUTING ══ -->
            <asp:UpdatePanel ID="pnlRouting" runat="server" UpdateMode="Conditional"
                CssClass="smooth-panel">
                <ContentTemplate>

                    <!-- Search card -->
                    <div class="content-card">
                        <div class="table-toolbar">
                            <div class="table-toolbar-title">
                                <h3 class="content-card-title">
                                    <i class="bi bi-search"></i> Search Routing
                                </h3>
                            </div>
                        </div>
                        <div class="filter-section">
                            <div class="filter-group" style="flex:0 0 200px;">
                                <label>Search by</label>
                                <asp:DropDownList ID="ddlSearchBy" runat="server" CssClass="form-select"
                                    AutoPostBack="true"
                                    OnSelectedIndexChanged="ddlSearchBy_SelectedIndexChanged">
                                    <asp:ListItem Text="Product ID"  Value="productid"/>
                                    <asp:ListItem Text="Reference"   Value="reference" Selected="True"/>
                                </asp:DropDownList>
                            </div>
                            <div class="filter-group" id="wrapPID" runat="server" visible="false">
                                <label>Product ID</label>
                                <asp:TextBox ID="txtProductID" runat="server" CssClass="form-control"
                                    placeholder="Enter Product ID..."/>
                            </div>
                            <div class="filter-group" id="wrapRef" runat="server">
                                <label>Reference</label>
                                <asp:TextBox ID="txtReference" runat="server" CssClass="form-control"
                                    placeholder="Enter Reference..."/>
                            </div>
                            <div class="filter-group" style="flex:0 0 auto;align-self:flex-end;">
                                <asp:Button ID="btnSearchRouting" runat="server" Text="Search"
                                    CssClass="btn btn-primary" OnClick="btnSearchRouting_Click"/>
                                <asp:Button ID="btnClearRouting" runat="server" Text="Clear"
                                    CssClass="btn btn-secondary ms-2" OnClick="btnClearRouting_Click"
                                    CausesValidation="false"/>
                            </div>
                        </div>
                    </div>

                    <!-- Routing grid -->
                    <div class="content-card mt-3">
                        <div class="table-toolbar">
                            <div class="table-toolbar-title">
                                <h3 class="content-card-title" style="margin-bottom:0">
                                    <i class="bi bi-table"></i> Routing List
                                </h3>
                            </div>
                            <div class="table-toolbar-actions">
                                <asp:Label ID="lblInfo" runat="server" CssClass="text-muted"
                                    style="font-size:12px"/>
                            </div>
                        </div>
                        <div class="gridview-container mt-2">
                            <asp:GridView ID="gvRouting" runat="server"
                                AutoGenerateColumns="False"
                                CssClass="table table-striped table-bordered table-hover"
                                DataKeyNames="product_id"
                                AllowPaging="true" PageSize="10"
                                OnPageIndexChanging="gvRouting_PageIndexChanging"
                                OnRowEditing="gvRouting_RowEditing"
                                OnRowCancelingEdit="gvRouting_RowCancelingEdit"
                                OnRowUpdating="gvRouting_RowUpdating"
                                OnRowDeleting="gvRouting_RowDeleting"
                                OnRowDataBound="gvRouting_RowDataBound"
                                UseAccessibleHeader="true"
                                OnPreRender="gvRouting_PreRender"
                                PagerStyle-CssClass="gv-pager"
                                PagerSettings-Mode="NumericFirstLast"
                                PagerSettings-PageButtonCount="7"
                                EmptyDataText="No routing data found.">
                                <Columns>
                                    <asp:TemplateField HeaderText="Product ID">
                                        <ItemTemplate><%# Eval("product_id") %></ItemTemplate>
                                        <EditItemTemplate>
                                            <asp:TextBox ID="txtProductID" runat="server" CssClass="form-control"
                                                Text='<%# Bind("product_id") %>'/>
                                        </EditItemTemplate>
                                    </asp:TemplateField>

                                    <asp:TemplateField HeaderText="Reference">
                                        <ItemTemplate><%# Eval("ref_name") %></ItemTemplate>
                                        <EditItemTemplate>
                                            <asp:TextBox ID="txtReference" runat="server" CssClass="form-control"
                                                Text='<%# Bind("ref_name") %>'/>
                                        </EditItemTemplate>
                                    </asp:TemplateField>

                                    <asp:TemplateField HeaderText="Routing Number">
                                        <ItemTemplate><%# Eval("routing_number") %></ItemTemplate>
                                        <EditItemTemplate>
                                            <asp:TextBox ID="txtRouting" runat="server" CssClass="form-control"
                                                Text='<%# Bind("routing_number") %>'/>
                                        </EditItemTemplate>
                                    </asp:TemplateField>

                                    <asp:TemplateField HeaderText="Actions">
                                        <ItemTemplate>
                                            <div class="action-buttons">
                                                <asp:Button ID="btnEditRouting" runat="server" Text="Edit"
                                                    CommandName="Edit" CssClass="btn btn-warning btn-sm"/>
                                                <asp:Button ID="btnDeleteRouting" runat="server" Text="Delete"
                                                    CommandName="Delete" CssClass="btn btn-danger btn-sm"
                                                    OnClientClick="return confirm('Delete this routing?');"/>
                                            </div>
                                        </ItemTemplate>
                                        <EditItemTemplate>
                                            <div class="action-buttons">
                                                <asp:Button ID="btnUpdateRouting" runat="server" Text="Update"
                                                    CommandName="Update" CausesValidation="false"
                                                    CssClass="btn btn-success btn-sm" UseSubmitBehavior="false"/>
                                                <asp:Button ID="btnCancelRouting" runat="server" Text="Cancel"
                                                    CommandName="Cancel" CausesValidation="false"
                                                    CssClass="btn btn-secondary btn-sm" UseSubmitBehavior="false"/>
                                            </div>
                                        </EditItemTemplate>
                                    </asp:TemplateField>
                                </Columns>
                            </asp:GridView>
                        </div>
                    </div>

                </ContentTemplate>
            </asp:UpdatePanel>

        </div>
    </div>

    <!-- ══ MODAL: ADD ROUTING ══ -->
    <div class="modal" id="modalAddRouting" runat="server" ClientIDMode="Static">
        <div class="modal-inner" onclick="event.stopPropagation()" style="max-width:540px;">
            <div class="modal-title">
                <div class="modal-title-left">
                    <i class="bi bi-diagram-3 text-success"></i> Add New Routing
                </div>
                <button class="modal-close-x" type="button" onclick="modalClose('modalAddRouting')">
                    <i class="bi bi-x-lg"></i>
                </button>
            </div>

            <asp:UpdatePanel ID="upAddRouting" runat="server" UpdateMode="Conditional" ChildrenAsTriggers="true">
                <ContentTemplate>

                    <div class="filter-section" style="flex-wrap:wrap;gap:14px;">
                        <div class="filter-group" style="flex:1;min-width:180px;">
                            <label>Product ID <span style="color:var(--danger)">*</span></label>
                            <asp:TextBox ID="txtAddProductID" runat="server" CssClass="form-control"
                                placeholder="e.g. 12345"/>
                        </div>
                        <div class="filter-group" style="flex:1;min-width:180px;">
                            <label>Reference <span style="color:var(--danger)">*</span></label>
                            <asp:TextBox ID="txtAddReference" runat="server" CssClass="form-control"
                                placeholder="e.g. REF-001"/>
                        </div>
                    </div>

                    <div class="filter-section mt-2" style="flex-wrap:wrap;gap:14px;">
                        <div class="filter-group" style="flex:1;min-width:180px;">
                            <label>Routing Number <span style="color:var(--danger)">*</span></label>
                            <asp:TextBox ID="txtAddRouting" runat="server" CssClass="form-control"
                                placeholder="e.g. 1001"/>
                        </div>
                    </div>

                    <div class="detail-actions mt-3">
                        <asp:Button ID="btnAddRouting" runat="server" Text="Add Routing"
                            CssClass="btn btn-success"
                            OnClientClick="return validateRoutingForm();"
                            OnClick="btnAdd_Click"/>
                        <button type="button" class="btn btn-secondary ms-2"
                            onclick="modalClose('modalAddRouting')">Cancel</button>
                    </div>

                </ContentTemplate>
            </asp:UpdatePanel>
        </div>
    </div>

    <!-- PDF OVERLAY -->
    <div id="pdfOverlay" style="display:none;position:fixed;inset:0;background:rgba(0,0,0,.7);z-index:9999;padding:40px;">
        <div style="background:#fff;width:100%;height:100%;">
            <embed id="pdfFrame" type="application/pdf" style="width:100%;height:100%;"/>
        </div>
    </div>

</form>

<!-- SCRIPTS -->
<script>
    /* ── Header ── */
    window.addEventListener('load', function () {
        var f = document.getElementById('headerFrame');
        if (f && f.contentWindow)
            f.contentWindow.postMessage({ type: 'setHeaderInfo', title: 'Debug Traceability', icon: 'bi bi-lock' }, '*');
    });

    window.addEventListener('message', function (e) {

        if (e.data && e.data.type === 'setUserInfo') {

            var el = document.getElementById('dbgHeroTime');

            if (el) {
                el.setAttribute('data-user', e.data.user);
                el.setAttribute('data-role', e.data.role);
            }
        }

    });


    /* ── Hero clock ── */
    function tickHero() {

        var el = document.getElementById('dbgHeroTime');
        if (!el) return;

        var n = new Date();
        var p = function (x) { return String(x).padStart(2, '0'); };

        var time =
            p(n.getHours()) + ':' +
            p(n.getMinutes()) + ':' +
            p(n.getSeconds());

        var user = el.getAttribute('data-user') || '';
        var role = el.getAttribute('data-role') || '';

        el.innerHTML =
            '<span class="hero-live">' + time + '</span>' +
            (user ? ' · <span style="color:#fff;font-size:11px;">' + user + '</span>' : '') +
            (role ? ' <span style="color:#10b981;font-size:11px;">(' + role + ')</span>' : '');
    }

    /* start */
    tickHero();
    setInterval(tickHero, 1000);
</script>

<script>
    /* ── Step tab highlight + show/hide Add Routing button ── */
    (function () {
        var KEY = 'dbgStepActive';

        function apply(step) {
            var btns = {
                traceability: document.getElementById('<%= btnTraceabilityPnl.ClientID %>'),
                station:      document.getElementById('<%= btnStationPnl.ClientID %>'),
                routing:      document.getElementById('<%= btnRoutingPnl.ClientID %>')
            };
            Object.keys(btns).forEach(function (k) {
                if (!btns[k]) return;
                btns[k].classList.toggle('active',   k === step);
                btns[k].classList.toggle('inactive', k !== step);
            });
            /* Show Add Routing button only on routing tab */
            var addBtn = document.getElementById('btnOpenAddRouting');
            if (addBtn) addBtn.style.display = (step === 'routing') ? '' : 'none';
        }

        function bind() {
            [
                ['<%= btnTraceabilityPnl.ClientID %>', 'traceability'],
                ['<%= btnStationPnl.ClientID %>',      'station'],
                ['<%= btnRoutingPnl.ClientID %>',      'routing']
            ].forEach(function (pair) {
                var el = document.getElementById(pair[0]);
                if (el && !el.dataset.bound) {
                    el.addEventListener('click', function () { sessionStorage.setItem(KEY, pair[1]); });
                    el.dataset.bound = '1';
                }
            });
        }

        function init() { apply(sessionStorage.getItem(KEY) || 'traceability'); bind(); }
        if (window.Sys && Sys.Application) Sys.Application.add_load(init);
        else window.addEventListener('load', init);
    })();
</script>

<script>
    /* ── Add Routing client-side validation ── */
    function validateRoutingForm() {
        var pid = document.getElementById('<%= txtAddProductID.ClientID %>');
        var ref = document.getElementById('<%= txtAddReference.ClientID %>');
        var rtn = document.getElementById('<%= txtAddRouting.ClientID %>');
        if (!pid || !pid.value.trim()) { showToast('error', 'Product ID wajib diisi.'); return false; }
        if (!ref || !ref.value.trim()) { showToast('error', 'Reference wajib diisi.'); return false; }
        if (!rtn || !rtn.value.trim()) { showToast('error', 'Routing Number wajib diisi.'); return false; }
        return true;
    }
</script>

<script src="../../Assets/js/bootstrap.bundle.min.js"></script>

<script>
    /* ══ MFG THEME ENGINE ══ */
    var THEME_KEY = 'mfg-theme';
    function applyTheme(t) {
        var h = document.documentElement;
        h.setAttribute('data-theme', t);
        h.style.background = t === 'dark' ? '#0a0f1e' : '#f0f4f8';
        h.style.colorScheme = t === 'dark' ? 'dark' : 'light';
        localStorage.setItem(THEME_KEY, t);
    }
    try { var _bc = new BroadcastChannel('mfg-theme-channel'); _bc.onmessage = function (e) { if (e.data && e.data.theme) applyTheme(e.data.theme); }; } catch (e) { }
    window.addEventListener('message', function (e) { if (e.data && e.data.type === 'themeChange') applyTheme(e.data.theme); });
    window.addEventListener('storage', function (e) { if (e.key === THEME_KEY && e.newValue) applyTheme(e.newValue); });
    document.addEventListener('DOMContentLoaded', function () {
        if (typeof Sys !== 'undefined') {
            Sys.WebForms.PageRequestManager.getInstance().add_endRequest(function () {
                applyTheme(localStorage.getItem(THEME_KEY) || 'light');
            });
        }
    });

    /* ── Modal helpers ── */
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
        XLSX.utils.book_append_sheet(wb, XLSX.utils.table_to_sheet(tbl), 'Data');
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
