<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="debugtraceability.aspx.vb" Inherits="WebCRUD.debugtraceability" EnableEventValidation="false" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>Debug Traceability</title>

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
                                            <li><span class="badge-info">Step 1</span> Type <strong>Product Serial Number</strong> to find the data debug interlock</li>
                                            <li><span class="badge-info">Step 2</span> Click <strong>Search</strong> to show the data that will be displayed</li>
                                            <li><span class="badge-info">Step 3</span> Click <strong>Delete</strong> button on the row you want to delete</li>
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
                                <li class="breadcrumb-item active" aria-current="page">Debug Traceability</li>
                            </ol>
                        </nav>
                    </div>
                </div>

                <!-- SELECTION -->
                <div class="steps-bar">
                    <asp:LinkButton ID="btnTraceabilityPnl" runat="server" CssClass="step-btn active" OnClick="btnTraceabilityPnl_Click" CausesValidation="false">
                        Traceability
                    </asp:LinkButton>

                    <div class="step-divider"></div>

                    <asp:LinkButton ID="btnStationPnl" runat="server" CssClass="step-btn inactive" OnClick="btnStationPnl_Click" CausesValidation="false">
                        Station
                    </asp:LinkButton>

                    <div class="step-divider"></div>

                    <asp:LinkButton ID="btnRoutingPnl" runat="server" CssClass="step-btn inactive" OnClick="btnRoutingPnl_Click" CausesValidation="false">
                        Routing
                    </asp:LinkButton>

                </div>

                <!-- === PANEL TRACEABILITY === -->
                <asp:UpdatePanel ID="pnlTraceability" runat="server" ChildrenAsTriggers="true" UpdateMode="Conditional" CssClass="smooth-panel">
                    <ContentTemplate>
                        <div class="content-card">
                            <div class="table-toolbar">
                                <div class="table-toolbar-title"><h3 class="content-card-title">
                                <i class="fas fa-screwdriver-wrench"></i> Debug Traceability - PSN Search
                            </h3></div>
                                <div class="table-toolbar-actions">
                                    
                                </div>
                            </div>

                            <div class="filter-section">
                                <div class="filter-group">
                                    <asp:TextBox ID="txtSearchPSN" runat="server" CssClass="form-control" AutoPostBack="True" OnTextChanged="btnSearchPSN_Click" placeholder="-- Product Serial Number --"></asp:TextBox>
                                </div>
                                <div class="filter-group" style="flex:0 0 auto;">
                                    <asp:Button ID="btnSearchPSN" runat="server" Text="Search" CssClass="btn btn-success" OnClick="btnSearchPSN_Click" />
                                    <asp:Button ID="btnClearPSN" runat="server" Text="Clear" CssClass="btn btn-secondary ms-2" OnClick="btnClearPSN_Click" CausesValidation="false" />
                                </div>
                            </div>
                        </div>

                        <!-- ===== HASIL SEARCH ===== -->
                        <asp:Panel ID="pnlTraceabilitySeach" runat="server" Visible="false">
                            <div class="content-card mt-3">
                                <h3 class="content-card-title"><i class="fas fa-table"></i> Show Data Traceability</h3>

                                <asp:Label ID="lblResultInfo" runat="server" CssClass="text-muted" />

                                <div class="gridview-container" id="gridScrollHost">
                                    <asp:UpdatePanel ID="updGrid" runat="server" UpdateMode="Conditional" ChildrenAsTriggers="true">
                                        <ContentTemplate>
                                                <asp:GridView ID="gvTraceability"
                                                    runat="server"
                                                    AutoGenerateColumns="False"
                                                    CssClass="table table-striped table-bordered table-hover"
                                                    DataKeyNames="serial_number,station_number,created"
                                                    OnRowEditing="gvTraceability_RowEditing"
                                                    OnRowUpdating="gvTraceability_RowUpdating"
                                                    OnRowCancelingEdit="gvTraceability_RowCancelingEdit"
                                                    OnRowCommand="gvTraceability_RowCommand"
                                                    OnRowDataBound="gvTraceability_RowDataBound"
                                                    UseAccessibleHeader="true"
                                                    OnPreRender="gvTraceability_PreRender"
                                                    >

                                                    <Columns>
                                                        <asp:TemplateField HeaderText="PSN">
                                                            <ItemTemplate>
                                                                <%# Eval("serial_number") %>
                                                            </ItemTemplate>
                                                        </asp:TemplateField>

                                                        <asp:TemplateField HeaderText="Reference">
                                                            <ItemTemplate>
                                                                <%# Eval("reference") %>
                                                            </ItemTemplate>
                                                            <EditItemTemplate>
                                                                <asp:TextBox ID="txtRef" runat="server" CssClass="form-control" 
                                                                    Text='<%# Bind("reference") %>' />
                                                            </EditItemTemplate>
                                                        </asp:TemplateField>

                                                        <asp:TemplateField HeaderText="Station Number">
                                                            <ItemTemplate>
                                                                <%# Eval("station_number") %>
                                                            </ItemTemplate>
                                                            <EditItemTemplate>
                                                                <asp:TextBox ID="txtStation" runat="server" CssClass="form-control" 
                                                                    Text='<%# Bind("station_number") %>' />
                                                            </EditItemTemplate>
                                                        </asp:TemplateField>

                                                        <asp:BoundField HeaderText="Station Desc" DataField="station_description" ReadOnly="True" />

                                                        <asp:TemplateField HeaderText="Next To">
                                                            <ItemTemplate>
                                                                <%# Eval("next_to") %>
                                                            </ItemTemplate>
                                                            <EditItemTemplate>
                                                                <asp:TextBox ID="txtNextTo" runat="server" CssClass="form-control" 
                                                                    Text='<%# Bind("next_to") %>' />
                                                            </EditItemTemplate>
                                                        </asp:TemplateField>

                                                        <asp:TemplateField HeaderText="Stat">
                                                            <ItemTemplate>
                                                                <%# Eval("stat") %>
                                                            </ItemTemplate>
                                                            <EditItemTemplate>
                                                                <asp:DropDownList ID="ddlStat" runat="server" CssClass="form-select"
                                                                    SelectedValue='<%# Bind("stat") %>'>
                                                                    <asp:ListItem Text="PASS" Value="PASS" />
                                                                    <asp:ListItem Text="FAIL" Value="FAIL" />
                                                                </asp:DropDownList>
                                                            </EditItemTemplate>
                                                        </asp:TemplateField>

                                                        <asp:TemplateField HeaderText="Failure">
                                                            <ItemTemplate>
                                                                <%# Eval("failure") %>
                                                            </ItemTemplate>
                                                            <EditItemTemplate>
                                                                <asp:TextBox ID="txtFailure" runat="server" CssClass="form-control" 
                                                                    Text='<%# Bind("failure") %>' TextMode="MultiLine" Rows="2" />
                                                            </EditItemTemplate>
                                                        </asp:TemplateField>

                                                        <asp:TemplateField HeaderText="Created">
                                                            <ItemTemplate>
                                                                <%# String.Format("{0:yyyy-MM-dd HH:mm:ss}", Eval("created")) %>
                                                            </ItemTemplate>
                                                            <EditItemTemplate>
                                                                <asp:TextBox ID="txtCreated" runat="server" CssClass="form-control"
                                                                    Text='<%# Bind("created","{0:yyyy-MM-dd HH:mm:ss}") %>' />
                                                            </EditItemTemplate>
                                                        </asp:TemplateField>

                                                        <asp:BoundField HeaderText="Routing No." DataField="routing_number" ReadOnly="True" />

                                                        <asp:TemplateField HeaderText="Actions">
                                                            <ItemTemplate>
                                                                <asp:LinkButton ID="btnEdit" runat="server" CssClass="btn btn-warning btn-sm"
                                                                    CommandName="Edit">
                                                                    Edit
                                                                </asp:LinkButton>

                                                                <asp:LinkButton ID="btnDelete" runat="server" CssClass="btn btn-danger btn-sm"
                                                                    CommandName="DeleteRow"
                                                                    CommandArgument='<%# Eval("serial_number") & "|" & Eval("station_number") & "|" & String.Format("{0:O}", Eval("created")) %>'
                                                                    OnClientClick="return confirm('Delete this data?');">
                                                                    Delete
                                                                </asp:LinkButton>
                                                            </ItemTemplate>

                                                            <EditItemTemplate>
                                                                <asp:LinkButton ID="btnUpdate" runat="server" CssClass="btn btn-success btn-sm" CommandName="Update">Update</asp:LinkButton>
                                                                <asp:LinkButton ID="btnCancel" runat="server" CssClass="btn btn-secondary btn-sm" CommandName="Cancel">Cancel</asp:LinkButton>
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

                <!-- === PANEL STATION === -->
                <asp:UpdatePanel ID="pnlStation" runat="server" ChildrenAsTriggers="true" UpdateMode="Conditional" CssClass="smooth-panel">
                  <ContentTemplate>

                    <div class="content-card">
                      <div class="table-toolbar">
                        <div class="table-toolbar-title">
                            <h3 class="content-card-title"><i class="fas fa-industry"></i> Station Master</h3>
                        </div>
                        <div class="table-toolbar-actions">
                                    
                        </div>
                      </div>

                      <div class="filter-section">
                        <div class="filter-group" style="flex:0 0 220px;">
                          <label>Filter by:</label>
                          <asp:DropDownList ID="ddlStationFilterBy" runat="server" CssClass="form-select">
                            <asp:ListItem Text="Station Number" Value="station_number" Selected="True"></asp:ListItem>
                            <asp:ListItem Text="Station Group"  Value="station_group"></asp:ListItem>
                            <asp:ListItem Text="Routing Number" Value="routing_number"></asp:ListItem>
                          </asp:DropDownList>
                        </div>
                        <div class="filter-group">
                          <label>Search:</label>
                          <asp:TextBox ID="txtSearchStation" runat="server" CssClass="form-control" AutoPostBack="True" OnTextChanged="btnSearchStation_Click" placeholder="-- Search Data --"></asp:TextBox>
                        </div>
                        <div class="filter-group" style="flex:0 0 auto;">
                          <label>&nbsp;</label>
                          <div>
                            <asp:Button ID="btnSearchStation" runat="server" Text="Search" CssClass="btn btn-primary" OnClick="btnSearchStation_Click" />
                            <asp:Button ID="btnClearStation" runat="server" Text="Clear" CssClass="btn btn-secondary ms-2" OnClick="btnClearStation_Click" CausesValidation="false" />
                          </div>
                        </div>
                      </div>
                    </div>

                    <div class="content-card mt-3">
                      <h3 class="content-card-title"><i class="fas fa-table"></i> Station List</h3>
                      <div class="gridview-container mt-2">
                        <asp:GridView ID="gvStation"
                            runat="server"
                            AutoGenerateColumns="False"
                            CssClass="table table-striped table-bordered table-hover"
                            AllowPaging="true"
                            PageSize="10"
                            OnPageIndexChanging="gvStation_PageIndexChanging"
                            UseAccessibleHeader="true"
                            OnPreRender="gvStation_PreRender"
                            PagerStyle-CssClass="gv-pager"
                            PagerSettings-Mode="NumericFirstLast"
                            PagerSettings-PreviousPageText="Previous"
                            PagerSettings-NextPageText="Next"
                            PagerSettings-PageButtonCount="7"
                            EmptyDataText="No data station.">

                            <Columns>
                                <asp:BoundField DataField="station_number" HeaderText="Station Number" ItemStyle-Wrap="false" />
                                <asp:BoundField DataField="station_description" HeaderText="Station Description" />
                                <asp:BoundField DataField="station_group" HeaderText="Station Group" ItemStyle-Wrap="false" />
                                <asp:BoundField DataField="pass_group" HeaderText="Pass Group" ItemStyle-Wrap="false" />
                                <asp:BoundField DataField="pass_station" HeaderText="Pass Station" />
                                <asp:BoundField DataField="routing_number" HeaderText="Routing No." ItemStyle-Wrap="false" />
                                <asp:BoundField DataField="debug_routing" HeaderText="Debug Routing" ItemStyle-Wrap="false" />
                            </Columns>
                        </asp:GridView>
                      </div>
                    </div>

                  </ContentTemplate>
                </asp:UpdatePanel>

                <!-- === PANEL ROUTING === -->
                <asp:UpdatePanel ID="pnlRouting" runat="server" UpdateMode="Conditional" CssClass="smooth-panel">
                    <ContentTemplate>

                        <div class="cards-row2">

                            <div class="content-card">
                                <div class="table-toolbar">
                                    <div class="table-toolbar-title"><h3 class="content-card-title"><i class="fas fa-list"></i> Routing List</h3></div>
                                    <div class="table-toolbar-actions">
                                    
                                    </div>
                                </div>

                                <div class="filter-section">

                                    <div class="filter-group" style="flex:0 0 220px;">
                                        <label>Search by</label>
                                        <asp:DropDownList ID="ddlSearchBy" runat="server" CssClass="form-select" AutoPostBack="true" OnSelectedIndexChanged="ddlSearchBy_SelectedIndexChanged">
                                            <asp:ListItem Text="Product ID" Value="productid"></asp:ListItem>
                                            <asp:ListItem Text="Reference" Value="reference" Selected="True"></asp:ListItem>
                                        </asp:DropDownList>
                                    </div>

                                    <div class="filter-group" id="wrapPID" runat="server" visible="false">
                                        <label>Product ID</label>
                                        <asp:TextBox ID="txtProductID" runat="server" CssClass="form-control" placeholder="-- Product ID --"></asp:TextBox>
                                    </div>

                                    <div class="filter-group" id="wrapRef" runat="server">
                                        <label>Reference</label>
                                        <asp:TextBox ID="txtReference" runat="server" CssClass="form-control" placeholder="-- Reference --"></asp:TextBox>
                                    </div>

                                    <div class="filter-group" style="flex:0 0 auto;">
                                        <label>&nbsp;</label>
                                        <div>
                                        <asp:Button ID="btnSearchRouting" runat="server" Text="Search" CssClass="btn btn-primary" OnClick="btnSearchRouting_Click" />
                                        <asp:Button ID="btnClearRouting" runat="server" Text="Clear" CssClass="btn btn-secondary ms-2" OnClick="btnClearRouting_Click" CausesValidation="false" />
                                        </div>
                                    </div>

                                </div>

                            </div>

                            <div class="breadcrumb-actions" style="margin-bottom:12px">
                                <!-- OPEN MODAL BUTTON -->
                                  <a id="openModalAddRouting" class="btn-link-action btn-add" style="height:100%" href="javascript:void(0);">
                                    <i class="fas fa-plus-circle"></i> Add New Routing
                                  </a>

                                  <!-- MODAL ADD ROUTING -->
                                  <div class="modal" id="modalAddRouting" runat="server" ClientIDMode="Static">
                                    <div class="modal-inner" onclick="event.stopPropagation()">
                                        <div class="modal-title">
                                            <div class="modal-title-left"><i class="fas fa-screwdriver"></i> Add New Routing</div>
                                            <button class="modal-close-x" type="button" onclick="modalClose('modalAddRouting')"><i class="bi bi-x-lg"></i></button>
                                        </div>

                                        <!-- Row 1 -->
                                        <div class="filter-section">
                                            <div class="filter-group">
                                                <label>Product ID</label>
                                                <asp:TextBox ID="txtAddProductID" runat="server" CssClass="form-control" placeholder="-- Product ID --"></asp:TextBox>
                                                <asp:RequiredFieldValidator ID="rfvAddProductID" runat="server"
                                                    ControlToValidate="txtAddProductID" ValidationGroup="AddProduct"
                                                    ErrorMessage="Please fill the Product ID" CssClass="text-danger" Display="Dynamic" />
                                            </div>

                                            <div class="filter-group">
                                                <label>Reference</label>
                                                <asp:TextBox ID="txtAddReference" runat="server" CssClass="form-control" placeholder="-- Reference --"></asp:TextBox>
                                                <asp:RequiredFieldValidator ID="rfvAddReference" runat="server"
                                                    ControlToValidate="txtAddReference" ValidationGroup="AddProduct"
                                                    ErrorMessage="Please fill the Reference" CssClass="text-danger" Display="Dynamic" />
                                            </div>

                                            <div class="filter-group">
                                                <label>Routing Number</label>
                                                <asp:TextBox ID="txtAddRouting" runat="server" CssClass="form-control" placeholder="-- Routing Number --"></asp:TextBox>
                                                <asp:RequiredFieldValidator ID="rfvAddRoutingNumber" runat="server"
                                                    ControlToValidate="txtAddRouting" ValidationGroup="AddProduct"
                                                    ErrorMessage="Please fill the Routing" CssClass="text-danger" Display="Dynamic" />
                                            </div>
                                        </div>

                                      <!-- Actions -->
                                      <div class="filter-group">
                                        <asp:Button ID="btnAddRouting" runat="server" Text="Add Product"
                                            CssClass="btn btn-success" ValidationGroup="AddProduct" OnClick="btnAdd_Click" />
                                        <button type="button" class="btn btn-secondary" onclick="closeAddModal()">Cancel</button>
                                      </div>
                                    </div>
                                  </div>
                                </div>

                        </div>

                        <div class="content-card mt-3">
                            <h3 class="content-card-title">
                            <i class="fas fa-table"></i> Routing List
                            </h3>
                            <asp:Label ID="lblInfo" runat="server" CssClass="text-muted" />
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
                                    OnPreRender="gvRouting_PreRender">

                                    <Columns>

                                        <asp:TemplateField HeaderText="Product ID">
                                            <ItemTemplate>
                                                <%# Eval("product_id") %>
                                            </ItemTemplate>
                                            <EditItemTemplate>
                                                <asp:TextBox ID="txtProductID" runat="server" CssClass="form-control"
                                                    Text='<%# Bind("product_id") %>' />
                                            </EditItemTemplate>
                                        </asp:TemplateField>

                                        <asp:TemplateField HeaderText="Reference">
                                            <ItemTemplate>
                                                <%# Eval("ref_name") %>
                                            </ItemTemplate>
                                            <EditItemTemplate>
                                                <asp:TextBox ID="txtReference" runat="server" CssClass="form-control"
                                                    Text='<%# Bind("ref_name") %>' />
                                            </EditItemTemplate>
                                        </asp:TemplateField>

                                        <asp:TemplateField HeaderText="Routing Number">
                                            <ItemTemplate>
                                                <%# Eval("routing_number") %>
                                            </ItemTemplate>
                                            <EditItemTemplate>
                                                <asp:TextBox ID="txtRouting" runat="server" CssClass="form-control"
                                                    Text='<%# Bind("routing_number") %>' />
                                            </EditItemTemplate>
                                        </asp:TemplateField>

                                        <asp:TemplateField HeaderText="Actions">
                                            <ItemTemplate>

                                                <asp:Button ID="btnEditRouting" runat="server" Text="Edit"
                                                    CommandName="Edit" CssClass="btn btn-warning btn-sm" />
                                                <asp:Button ID="btnDeleteRouting" runat="server" Text="Delete"
                                                    CommandName="Delete" CssClass="btn btn-danger btn-sm"
                                                    OnClientClick="return confirm('Are you sure you want to delete?');" />

                                            </ItemTemplate>

                                            <EditItemTemplate>
                                                
                                                <asp:Button ID="btnUpdateRouting" runat="server" Text="Update"
                                                    CommandName="Update" CausesValidation="false" CssClass="btn btn-success btn-sm" UseSubmitBehavior="false"/>
                                                <asp:Button ID="btnCancelRouting" runat="server" Text="Cancel"
                                                    CommandName="Cancel" CausesValidation="false" CssClass="btn btn-secondary btn-sm" UseSubmitBehavior="false"/>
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

        <!-- PDF MODAL -->
        <div id="pdfOverlay" style="display:none; position:fixed; inset:0; background:rgba(0,0,0,0.7);z-index:9999; padding:40px;">
          <div style="background:white; width:100%; height:100%;">
              <embed id="pdfFrame" type="application/pdf" style="width:100%; height:100%;" />
          </div>
        </div>
    </form>

    <!-- HEADER -->
    <script>
        window.addEventListener('load', function () {
            var headerFrame = document.getElementById('headerFrame');
            if (headerFrame && headerFrame.contentWindow) {
                headerFrame.contentWindow.postMessage({ type: 'setHeaderInfo', title: 'Debug Traceability', icon: 'bi bi-lock' }, '*');
            }
        });
    </script>

    <!-- BUTTON SELECTION -->
    <script>
        (function () {

            const KEY = "jigStepActive";

            function apply(step) {
                const traceability = document.getElementById("<%= btnTraceabilityPnl.ClientID %>");
                const station = document.getElementById("<%= btnStationPnl.ClientID %>");
                const routing = document.getElementById("<%= btnRoutingPnl.ClientID %>");

                if (!traceability || !station || !routing) return;

                traceability.classList.toggle("active", step === "traceability");
                station.classList.toggle("active", step === "station");
                routing.classList.toggle("active", step === "routing");

                traceability.classList.toggle("inactive", step !== "traceability");
                station.classList.toggle("inactive", step !== "station");
                routing.classList.toggle("inactive", step !== "routing");
            }

            function bind() {
                const traceability = document.getElementById("<%= btnTraceabilityPnl.ClientID %>");
                const station = document.getElementById("<%= btnStationPnl.ClientID %>");
                const routing = document.getElementById("<%= btnRoutingPnl.ClientID %>");

                if (traceability && !traceability.dataset.bound) {
                    traceability.addEventListener("click", () => sessionStorage.setItem(KEY, "traceability"));
                    traceability.dataset.bound = "1";
                }
                if (station && !station.dataset.bound) {
                    station.addEventListener("click", () => sessionStorage.setItem(KEY, "station"));
                    station.dataset.bound = "1";
                }
                if (routing && !routing.dataset.bound) {
                    routing.addEventListener("click", () => sessionStorage.setItem(KEY, "routing"));
                    routing.dataset.bound = "1";
                }
            }

            function init() {
                const last = sessionStorage.getItem(KEY) || "traceability";
                apply(last);
                bind();
            }

            Sys.Application.add_load(init);

        })();
    </script>

    <!-- PDF MODAL -->
    <script>
        function showPDF() {
            document.getElementById("pdfFrame").src = "../../Assets/pdf/OWS_DebugTraceability.pdf";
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

    <!-- SEARCH TRACEABILITY -->
    <script>
        function openEditModal() {
            var m = new bootstrap.Modal(document.getElementById('editModal'));
            m.show();
        }
        function closeEditModal() {
            var el = document.getElementById('editModal');
            var modal = bootstrap.Modal.getInstance(el) || new bootstrap.Modal(el);
            modal.hide();
        }
    </script>

    <!-- MODAL ADD ROUTING -->
    <script>
        document.getElementById("openModalAddRouting").addEventListener("click", function () {
            document.getElementById("modalAddRouting").classList.add("open");
        });

        function closeAddModal() {
            document.getElementById("modalAddRouting").classList.remove("open");
        }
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
