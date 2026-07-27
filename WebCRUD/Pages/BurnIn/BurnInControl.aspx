<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="BurnInControl.aspx.vb" Inherits="WebCRUD.BurnInControl" EnableEventValidation="false" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>Burn In Control</title>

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
    <%-- Semua styling (termasuk modal change-log, sortable header, badge) ada di mfg-theme.css --%>
    <%-- shared: section 35 (change-log modal), 36 (sortable header), reuse section 17 (status-chip) --%>
    <link rel="stylesheet" href="../../Assets/css/mfg-theme.css" />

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
                    <div class="ls-hero-title">Burn In <span>Control</span></div>
                    <div id="biHeroTime">Ready</div>
                </div>
                <div class="breadcrumb-actions">
                    <a class="btn-link-action btn-add" href="javascript:void(0);" onclick="openAddModal()">
                        <i class="fas fa-plus-circle"></i> Add New Setting
                    </a>
                    <button type="button" class="btn btn-primary" onclick="openBiHistory()">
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
                                    <ul class="instruction-list">
                                        <li><span class="badge-info">Step 1</span> Tab <strong>Setting</strong> untuk atur persentase burn-in per Line/Product/Cavity</li>
                                        <li><span class="badge-info">Step 2</span> Klik <strong>Add New Setting</strong> untuk menambah kombinasi baru</li>
                                        <li><span class="badge-info">Step 3</span> Klik <strong>Edit</strong> pada baris untuk mengubah nilai, <strong>Update</strong> untuk simpan</li>
                                        <li><span class="badge-info">Step 4</span> Klik <strong>Delete</strong> untuk hapus (khusus admin)</li>
                                        <li><span class="badge-info">Step 5</span> Tab <strong>Burn In Log</strong> untuk melihat riwayat unit yang masuk/skip burn-in (read-only)</li>
                                        <li><span class="badge-info">Step 6</span> Klik header kolom untuk sorting, gunakan <strong>Change Log</strong> untuk audit perubahan setting</li>
                                    </ul>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </asp:Panel>

            <!-- SELECTION TABS -->
            <div class="steps-bar">
                <asp:LinkButton ID="btnSettingTab" runat="server" CssClass="step-btn active"
                    OnClick="btnSettingTab_Click" CausesValidation="false">
                    Setting
                </asp:LinkButton>
                <div class="step-divider"></div>
                <asp:LinkButton ID="btnLogTab" runat="server" CssClass="step-btn inactive"
                    OnClick="btnLogTab_Click" CausesValidation="false">
                    Burn In Log
                </asp:LinkButton>
            </div>

            <!-- PANEL: SETTING -->
            <asp:UpdatePanel ID="pnlSetting" runat="server" ChildrenAsTriggers="true"
                UpdateMode="Conditional" CssClass="smooth-panel">
                <ContentTemplate>

                    <!-- SEARCH CARD -->
                    <div class="content-card">
                        <div class="table-toolbar">
                            <div class="table-toolbar-title">
                                <h3 class="content-card-title">
                                    <i class="bi bi-search"></i> Search
                                </h3>
                            </div>
                        </div>
                        <div class="filter-section">
                            <div class="filter-group" style="flex:0 0 200px;">
                                <label>Search by</label>
                                <asp:DropDownList ID="ddlSearchBy" runat="server" CssClass="form-select"
                                    AutoPostBack="true" OnSelectedIndexChanged="ddlSearchBy_SelectedIndexChanged">
                                    <asp:ListItem Text="Line" Value="line" Selected="True"/>
                                    <asp:ListItem Text="Product ID" Value="productid"/>
                                </asp:DropDownList>
                            </div>
                            <div class="filter-group" id="wrapLine" runat="server">
                                <label>Line</label>
                                <asp:DropDownList ID="ddlLine" runat="server" CssClass="form-select"/>
                            </div>
                            <div class="filter-group" id="wrapProd" runat="server" visible="false">
                                <label>Product ID</label>
                                <asp:TextBox ID="txtProductID" runat="server" CssClass="form-control"
                                    placeholder="Enter Product ID..."/>
                            </div>
                            <div class="filter-group" style="flex:0 0 auto;align-self:flex-end;">
                                <asp:Button ID="btnSearch" runat="server" Text="Search"
                                    CssClass="btn btn-primary" OnClick="btnSearch_Click"/>
                                <asp:Button ID="btnClear" runat="server" Text="Clear"
                                    CssClass="btn btn-secondary ms-2" OnClick="btnClear_Click" CausesValidation="false"/>
                            </div>
                        </div>
                    </div>

                    <!-- GRID TABLE -->
                    <div class="content-card mt-3">
                        <div class="table-toolbar">
                            <div class="table-toolbar-title">
                                <h3 class="content-card-title" style="margin-bottom:0">
                                    <i class="bi bi-table"></i> Burn In Setting List
                                </h3>
                            </div>
                            <div class="table-toolbar-actions">
                                <button type="button" class="btn btn-export btn-sm"
                                    onclick="exportGridToExcel(null,'BurnInSetting')">
                                    <i class="bi bi-file-earmark-excel"></i> Export Excel
                                </button>
                            </div>
                        </div>
                        <div class="gridview-container">
                            <asp:GridView ID="gvSetting" runat="server"
                                AutoGenerateColumns="False"
                                CssClass="table table-striped table-bordered table-hover"
                                AllowPaging="true" PageSize="20"
                                AllowSorting="true"
                                OnPageIndexChanging="gvSetting_PageIndexChanging"
                                OnSorting="gvSetting_Sorting"
                                DataKeyNames="SettingID"
                                OnRowEditing="gvSetting_RowEditing"
                                OnRowCancelingEdit="gvSetting_RowCancelingEdit"
                                OnRowUpdating="gvSetting_RowUpdating"
                                OnRowDeleting="gvSetting_RowDeleting"
                                OnRowDataBound="gvSetting_RowDataBound"
                                OnPreRender="gvSetting_PreRender"
                                UseAccessibleHeader="true"
                                PagerStyle-CssClass="gv-pager"
                                PagerSettings-Mode="NumericFirstLast"
                                PagerSettings-PageButtonCount="7"
                                EmptyDataText="No data available.">
                                <Columns>
                                    <asp:BoundField DataField="SettingID" HeaderText="ID" ReadOnly="True" Visible="False"/>

                                    <asp:TemplateField HeaderText="Line" SortExpression="LineName">
                                        <HeaderTemplate>
                                            <asp:LinkButton runat="server" CommandName="Sort" CommandArgument="LineName" CssClass="sort-link">
                                                Line <i class='<%# SortIcon("Setting","LineName") %>'></i>
                                            </asp:LinkButton>
                                        </HeaderTemplate>
                                        <ItemTemplate><%# Eval("LineName") %></ItemTemplate>
                                        <EditItemTemplate>
                                            <asp:DropDownList ID="ddlEditLine" runat="server"
                                                CssClass="form-select" style="min-width:120px"/>
                                        </EditItemTemplate>
                                    </asp:TemplateField>

                                    <asp:TemplateField HeaderText="Cavity" SortExpression="Cavity">
                                        <HeaderTemplate>
                                            <asp:LinkButton runat="server" CommandName="Sort" CommandArgument="Cavity" CssClass="sort-link">
                                                Cavity <i class='<%# SortIcon("Setting","Cavity") %>'></i>
                                            </asp:LinkButton>
                                        </HeaderTemplate>
                                        <ItemTemplate><%# Eval("Cavity") %></ItemTemplate>
                                        <EditItemTemplate>
                                            <asp:TextBox ID="txtEditCavity" runat="server" CssClass="form-control"
                                                Text='<%# Bind("Cavity") %>'/>
                                        </EditItemTemplate>
                                    </asp:TemplateField>

                                    <asp:TemplateField HeaderText="Product ID" SortExpression="ProductID">
                                        <HeaderTemplate>
                                            <asp:LinkButton runat="server" CommandName="Sort" CommandArgument="ProductID" CssClass="sort-link">
                                                Product ID <i class='<%# SortIcon("Setting","ProductID") %>'></i>
                                            </asp:LinkButton>
                                        </HeaderTemplate>
                                        <ItemTemplate><%# Eval("ProductID") %></ItemTemplate>
                                        <EditItemTemplate>
                                            <asp:TextBox ID="txtEditProductID" runat="server" CssClass="form-control"
                                                Text='<%# Bind("ProductID") %>'/>
                                        </EditItemTemplate>
                                    </asp:TemplateField>

                                    <asp:TemplateField HeaderText="Product Name" SortExpression="ProductName">
                                        <HeaderTemplate>
                                            <asp:LinkButton runat="server" CommandName="Sort" CommandArgument="ProductName" CssClass="sort-link">
                                                Product Name <i class='<%# SortIcon("Setting","ProductName") %>'></i>
                                            </asp:LinkButton>
                                        </HeaderTemplate>
                                        <ItemTemplate><%# Eval("ProductName") %></ItemTemplate>
                                        <EditItemTemplate>
                                            <asp:TextBox ID="txtEditProductName" runat="server" CssClass="form-control"
                                                Text='<%# Bind("ProductName") %>'/>
                                        </EditItemTemplate>
                                    </asp:TemplateField>

                                    <asp:TemplateField HeaderText="Percentage" SortExpression="BI_Percentage">
                                        <HeaderTemplate>
                                            <asp:LinkButton runat="server" CommandName="Sort" CommandArgument="BI_Percentage" CssClass="sort-link">
                                                Percentage <i class='<%# SortIcon("Setting","BI_Percentage") %>'></i>
                                            </asp:LinkButton>
                                        </HeaderTemplate>
                                        <ItemTemplate><%# Eval("BI_Percentage") %>%</ItemTemplate>
                                        <EditItemTemplate>
                                            <asp:TextBox ID="txtEditPercentage" runat="server" CssClass="form-control"
                                                Text='<%# Bind("BI_Percentage") %>'/>
                                        </EditItemTemplate>
                                    </asp:TemplateField>

                                    <asp:TemplateField HeaderText="Actions">
                                        <ItemTemplate>
                                            <div class="action-buttons">
                                                <asp:Button ID="btnEdit" runat="server" Text="Edit"
                                                    CommandName="Edit" CausesValidation="false"
                                                    CssClass="btn btn-warning btn-sm"/>
                                                <asp:Button ID="btnDelete" runat="server" Text="Delete"
                                                    CommandName="Delete" CausesValidation="false"
                                                    CssClass="btn btn-danger btn-sm"
                                                    OnClientClick="return confirm('Delete this setting?');"/>
                                            </div>
                                        </ItemTemplate>
                                        <EditItemTemplate>
                                            <div class="action-buttons">
                                                <asp:Button ID="btnUpdate" runat="server" Text="Update"
                                                    CommandName="Update" CausesValidation="false"
                                                    CssClass="btn btn-success btn-sm" UseSubmitBehavior="false"/>
                                                <asp:Button ID="btnCancel" runat="server" Text="Cancel"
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

            <!-- PANEL: BURN IN LOG (read-only) -->
            <asp:UpdatePanel ID="pnlLog" runat="server" ChildrenAsTriggers="true"
                UpdateMode="Conditional" CssClass="smooth-panel">
                <ContentTemplate>

                    <!-- SEARCH CARD -->
                    <div class="content-card">
                        <div class="table-toolbar">
                            <div class="table-toolbar-title">
                                <h3 class="content-card-title">
                                    <i class="bi bi-search"></i> Search
                                </h3>
                            </div>
                        </div>
                        <div class="filter-section" style="flex-wrap:wrap;gap:14px;">
                            <div class="filter-group" style="flex:1;min-width:160px;">
                                <label>Serial Number</label>
                                <asp:TextBox ID="txtLogSerial" runat="server" CssClass="form-control"
                                    placeholder="Serial Number..."/>
                            </div>
                            <div class="filter-group" style="flex:1;min-width:160px;">
                                <label>Line</label>
                                <asp:DropDownList ID="ddlLogLine" runat="server" CssClass="form-select"/>
                            </div>
                            <div class="filter-group" style="flex:1;min-width:160px;">
                                <label>Product ID</label>
                                <asp:TextBox ID="txtLogProductID" runat="server" CssClass="form-control"
                                    placeholder="Product ID..."/>
                            </div>
                            <div class="filter-group" style="flex:1;min-width:150px;">
                                <label>From</label>
                                <asp:TextBox ID="txtLogDateFrom" runat="server" CssClass="form-control" TextMode="Date"/>
                            </div>
                            <div class="filter-group" style="flex:1;min-width:150px;">
                                <label>To</label>
                                <asp:TextBox ID="txtLogDateTo" runat="server" CssClass="form-control" TextMode="Date"/>
                            </div>
                            <div class="filter-group" style="flex:0 0 auto;align-self:flex-end;">
                                <asp:Button ID="btnLogSearch" runat="server" Text="Search"
                                    CssClass="btn btn-primary" OnClick="btnLogSearch_Click"/>
                                <asp:Button ID="btnLogClear" runat="server" Text="Clear"
                                    CssClass="btn btn-secondary ms-2" OnClick="btnLogClear_Click" CausesValidation="false"/>
                            </div>
                        </div>
                    </div>

                    <!-- GRID TABLE -->
                    <div class="content-card mt-3">
                        <div class="table-toolbar">
                            <div class="table-toolbar-title">
                                <h3 class="content-card-title" style="margin-bottom:0">
                                    <i class="bi bi-table"></i> Burn In Log
                                </h3>
                            </div>
                            <div class="table-toolbar-actions">
                                <button type="button" class="btn btn-export btn-sm"
                                    onclick="exportGridToExcel(null,'BurnInLog')">
                                    <i class="bi bi-file-earmark-excel"></i> Export Excel
                                </button>
                            </div>
                        </div>
                        <div class="gridview-container">
                            <asp:GridView ID="gvLog" runat="server"
                                AutoGenerateColumns="False"
                                CssClass="table table-striped table-bordered table-hover"
                                AllowPaging="true" PageSize="20"
                                AllowSorting="true"
                                OnPageIndexChanging="gvLog_PageIndexChanging"
                                OnSorting="gvLog_Sorting"
                                OnRowDataBound="gvLog_RowDataBound"
                                DataKeyNames="LogID"
                                UseAccessibleHeader="true"
                                PagerStyle-CssClass="gv-pager"
                                PagerSettings-Mode="NumericFirstLast"
                                PagerSettings-PageButtonCount="7"
                                EmptyDataText="No data available.">
                                <Columns>
                                    <asp:TemplateField HeaderText="Date / Time" SortExpression="CreatedOn">
                                        <HeaderTemplate>
                                            <asp:LinkButton runat="server" CommandName="Sort" CommandArgument="CreatedOn" CssClass="sort-link">
                                                Date / Time <i class='<%# SortIcon("Log","CreatedOn") %>'></i>
                                            </asp:LinkButton>
                                        </HeaderTemplate>
                                        <ItemTemplate><%# Eval("CreatedOn", "{0:dd-MMM-yyyy HH:mm:ss}") %></ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField HeaderText="Serial Number" SortExpression="SerialNumber">
                                        <HeaderTemplate>
                                            <asp:LinkButton runat="server" CommandName="Sort" CommandArgument="SerialNumber" CssClass="sort-link">
                                                Serial Number <i class='<%# SortIcon("Log","SerialNumber") %>'></i>
                                            </asp:LinkButton>
                                        </HeaderTemplate>
                                        <ItemTemplate><%# Eval("SerialNumber") %></ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField HeaderText="Line" SortExpression="LineName">
                                        <HeaderTemplate>
                                            <asp:LinkButton runat="server" CommandName="Sort" CommandArgument="LineName" CssClass="sort-link">
                                                Line <i class='<%# SortIcon("Log","LineName") %>'></i>
                                            </asp:LinkButton>
                                        </HeaderTemplate>
                                        <ItemTemplate><%# Eval("LineName") %></ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField HeaderText="Cavity" SortExpression="Cavity">
                                        <HeaderTemplate>
                                            <asp:LinkButton runat="server" CommandName="Sort" CommandArgument="Cavity" CssClass="sort-link">
                                                Cavity <i class='<%# SortIcon("Log","Cavity") %>'></i>
                                            </asp:LinkButton>
                                        </HeaderTemplate>
                                        <ItemTemplate><%# Eval("Cavity") %></ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField HeaderText="Product ID" SortExpression="ProductID">
                                        <HeaderTemplate>
                                            <asp:LinkButton runat="server" CommandName="Sort" CommandArgument="ProductID" CssClass="sort-link">
                                                Product ID <i class='<%# SortIcon("Log","ProductID") %>'></i>
                                            </asp:LinkButton>
                                        </HeaderTemplate>
                                        <ItemTemplate><%# Eval("ProductID") %></ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField HeaderText="Product Name" SortExpression="ProductName">
                                        <HeaderTemplate>
                                            <asp:LinkButton runat="server" CommandName="Sort" CommandArgument="ProductName" CssClass="sort-link">
                                                Product Name <i class='<%# SortIcon("Log","ProductName") %>'></i>
                                            </asp:LinkButton>
                                        </HeaderTemplate>
                                        <ItemTemplate><%# Eval("ProductName") %></ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField HeaderText="Result" SortExpression="Result">
                                        <HeaderTemplate>
                                            <asp:LinkButton runat="server" CommandName="Sort" CommandArgument="Result" CssClass="sort-link">
                                                Result <i class='<%# SortIcon("Log","Result") %>'></i>
                                            </asp:LinkButton>
                                        </HeaderTemplate>
                                        <ItemTemplate>
                                            <span class='<%# If(CBool(Eval("Result")), "status-chip status-ok", "status-chip status-idle") %>'>
                                                <%# If(CBool(Eval("Result")), "BURN-IN", "SKIP") %>
                                            </span>
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField HeaderText="Actual %" SortExpression="ActualPercent">
                                        <HeaderTemplate>
                                            <asp:LinkButton runat="server" CommandName="Sort" CommandArgument="ActualPercent" CssClass="sort-link">
                                                Actual % <i class='<%# SortIcon("Log","ActualPercent") %>'></i>
                                            </asp:LinkButton>
                                        </HeaderTemplate>
                                        <ItemTemplate><%# Eval("ActualPercent") %>%</ItemTemplate>
                                    </asp:TemplateField>
                                </Columns>
                            </asp:GridView>
                        </div>
                    </div>

                </ContentTemplate>
            </asp:UpdatePanel>

        </div>
    </div>

    <!-- ══ MODAL: ADD SETTING ══ -->
    <div class="modal" id="modalAddProduct" runat="server" ClientIDMode="Static">
        <div class="modal-inner" onclick="event.stopPropagation()" style="max-width:560px;">
            <div class="modal-title">
                <div class="modal-title-left">
                    <i class="fas fa-plus-circle text-success"></i> Add New Setting
                </div>
                <button class="modal-close-x" type="button" onclick="closeAddModal()">
                    <i class="bi bi-x-lg"></i>
                </button>
            </div>

            <asp:UpdatePanel ID="upAddProduct" runat="server" UpdateMode="Conditional" ChildrenAsTriggers="true">
                <ContentTemplate>

                    <div class="filter-section" style="flex-wrap:wrap;gap:14px;">
                        <div class="filter-group" style="flex:1;min-width:200px;">
                            <label>Line <span style="color:var(--danger)">*</span></label>
                            <asp:DropDownList ID="ddlAddLine" runat="server" CssClass="form-select"
                                AppendDataBoundItems="true"/>
                        </div>
                        <div class="filter-group" style="flex:1;min-width:200px;">
                            <label>Cavity <span style="color:var(--danger)">*</span></label>
                            <asp:TextBox ID="txtAddCavity" runat="server" CssClass="form-control"
                                placeholder="e.g. C1"/>
                        </div>
                    </div>

                    <div class="filter-section mt-2" style="flex-wrap:wrap;gap:14px;">
                        <div class="filter-group" style="flex:1;min-width:200px;">
                            <label>Product ID <span style="color:var(--danger)">*</span></label>
                            <asp:TextBox ID="txtAddProductID" runat="server" CssClass="form-control"
                                placeholder="e.g. P001"/>
                        </div>
                        <div class="filter-group" style="flex:1;min-width:200px;">
                            <label>Product Name <span style="color:var(--danger)">*</span></label>
                            <asp:TextBox ID="txtAddProductName" runat="server" CssClass="form-control"
                                placeholder="e.g. Widget A"/>
                        </div>
                    </div>

                    <div class="filter-section mt-2" style="flex-wrap:wrap;gap:14px;">
                        <div class="filter-group" style="flex:1;min-width:200px;">
                            <label>Percentage (0-100) <span style="color:var(--danger)">*</span></label>
                            <asp:TextBox ID="txtAddPercentage" runat="server" CssClass="form-control"
                                placeholder="Numeric only, no decimal"/>
                        </div>
                    </div>

                    <div class="detail-actions mt-3">
                        <asp:Button ID="btnAdd" runat="server" Text="Add Setting"
                            CssClass="btn btn-success" OnClick="btnAdd_Click"
                            OnClientClick="return validateAddForm();"/>
                        <button type="button" class="btn btn-secondary ms-2" onclick="closeAddModal()">Cancel</button>
                    </div>

                </ContentTemplate>
            </asp:UpdatePanel>

        </div>
    </div>

    <!-- ══ MODAL: CHANGE LOG ══ -->
    <div class="mfg-modal" id="modalBiHistory">
        <div class="mbox mbox-wide" onclick="event.stopPropagation()">
            <div class="mhdr">
                <div class="mhdr-l">
                    <div class="mhdr-ic ic-gray"><i class="bi bi-clock-history"></i></div>
                    <div>
                        <h4>Change Log — Burn In Setting</h4>
                        <div class="msub" id="biHistSub">Loading...</div>
                    </div>
                </div>
                <button class="mbtn-x" type="button" onclick="closeBiHistory()">
                    <i class="bi bi-x-lg"></i>
                </button>
            </div>
            <div class="hist-filter-bar">
                <div class="hist-filter-search">
                    <i class="bi bi-search hist-filter-ico"></i>
                    <input type="text" id="biHistSearch"
                        placeholder="Filter by user, field, value..." oninput="biHistFilter()"/>
                </div>
                <div class="hist-filter-dates">
                    <span class="hist-date-lbl"><i class="bi bi-calendar3"></i> From</span>
                    <input type="date" id="biHistDateFrom" onchange="biHistFilter()"/>
                    <span class="hist-date-lbl">To</span>
                    <input type="date" id="biHistDateTo" onchange="biHistFilter()"/>
                    <button type="button" class="hist-date-clear" onclick="clearBiHistFilter()" title="Clear">
                        <i class="bi bi-x-circle"></i>
                    </button>
                </div>
            </div>
            <div class="hist-scroll">
                <table class="hist-tbl" id="biHistTable">
                    <thead>
                        <tr>
                            <th>Date / Time</th><th>User</th><th>Action</th>
                            <th>Record ID</th><th>Field</th><th>Old Value</th><th>New Value</th>
                        </tr>
                    </thead>
                    <tbody id="biHistBody">
                        <tr><td colspan="7" class="hist-empty">
                            <i class="bi bi-hourglass-split"></i> Loading...
                        </td></tr>
                    </tbody>
                </table>
            </div>
            <div class="mftr">
                <button type="button" class="btn-export" onclick="exportBiHistory()">
                    <i class="bi bi-file-earmark-excel"></i> Export Excel
                </button>
                <button type="button" class="btn btn-secondary" onclick="closeBiHistory()">Close</button>
            </div>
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
            f.contentWindow.postMessage({ type: 'setHeaderInfo', title: 'Burn In Control', icon: 'bi bi-thermometer-half' }, '*');
    });

    window.addEventListener('message', function (e) {
        if (e.data && e.data.type === 'setUserInfo') {
            var el = document.getElementById('biHeroTime');
            if (el) {
                el.setAttribute('data-user', e.data.user);
                el.setAttribute('data-role', e.data.role);
            }
        }
    });

    /* ── Hero clock ── */
    function tickHero() {
        var el = document.getElementById('biHeroTime');
        if (!el) return;
        var n = new Date();
        var p = function (x) { return String(x).padStart(2, '0'); };
        var time = p(n.getHours()) + ':' + p(n.getMinutes()) + ':' + p(n.getSeconds());
        var user = el.getAttribute('data-user') || '';
        var role = el.getAttribute('data-role') || '';
        el.innerHTML =
            '<span class="hero-live">' + time + '</span>' +
            (user ? ' · <span style="color:#fff;font-size:11px;">' + user + '</span>' : '') +
            (role ? ' <span style="color:#10b981;font-size:11px;">(' + role + ')</span>' : '');
    }
    tickHero();
    setInterval(tickHero, 1000);
</script>

<script>
    /* ── Step tab highlight ── */
    (function () {
        var KEY = 'biStepActive';
        function apply(step) {
            var b1 = document.getElementById('<%= btnSettingTab.ClientID %>');
            var b2 = document.getElementById('<%= btnLogTab.ClientID %>');
            if (!b1 || !b2) return;
            b1.classList.toggle('active',   step === 'setting');
            b1.classList.toggle('inactive', step !== 'setting');
            b2.classList.toggle('active',   step === 'log');
            b2.classList.toggle('inactive', step !== 'log');
        }
        function bind() {
            var b1 = document.getElementById('<%= btnSettingTab.ClientID %>');
            var b2 = document.getElementById('<%= btnLogTab.ClientID %>');
            if (b1 && !b1.dataset.bound) { b1.addEventListener('click', function(){ sessionStorage.setItem(KEY,'setting'); }); b1.dataset.bound='1'; }
            if (b2 && !b2.dataset.bound) { b2.addEventListener('click', function(){ sessionStorage.setItem(KEY,'log');  }); b2.dataset.bound='1'; }
        }
        function init() { apply(sessionStorage.getItem(KEY) || 'setting'); bind(); }
        if (window.Sys && Sys.Application) Sys.Application.add_load(init);
        else window.addEventListener('load', init);
    })();
</script>

<script>
    /* ── Add Setting Modal ── */
    window.openAddModal  = function () { var m = document.getElementById('modalAddProduct'); if (m) m.classList.add('open'); };
    window.closeAddModal = function () { var m = document.getElementById('modalAddProduct'); if (m) m.classList.remove('open'); };

    document.addEventListener('click', function (e) {
        var m = document.getElementById('modalAddProduct');
        if (m && m.classList.contains('open') && e.target === m) closeAddModal();
    });

    function validateAddForm() {
        var line = document.getElementById('<%=ddlAddLine.ClientID%>');
        var cav  = document.getElementById('<%=txtAddCavity.ClientID%>');
        var pid  = document.getElementById('<%=txtAddProductID.ClientID%>');
        var pname= document.getElementById('<%=txtAddProductName.ClientID%>');
        var pct  = document.getElementById('<%=txtAddPercentage.ClientID%>');
        if (!line || !line.value) { showToast('error','Line wajib dipilih.'); return false; }
        if (!cav  || !cav.value.trim()) { showToast('error','Cavity wajib diisi.'); return false; }
        if (!pid  || !pid.value.trim()) { showToast('error','Product ID wajib diisi.'); return false; }
        if (!pname|| !pname.value.trim()) { showToast('error','Product Name wajib diisi.'); return false; }
        if (!pct  || !pct.value.trim()) { showToast('error','Percentage wajib diisi.'); return false; }
        if (!/^\d+$/.test(pct.value.trim())) { showToast('error','Percentage harus numerik tanpa koma.'); return false; }
        if (parseInt(pct.value.trim(),10) > 100) { showToast('error','Percentage maksimal 100.'); return false; }
        return true;
    }

    if (typeof Sys !== 'undefined') {
        Sys.WebForms.PageRequestManager.getInstance().add_endRequest(function () {
            applyTheme(localStorage.getItem('mfg-theme') || 'light');
        });
    }
</script>

<script>
    /* ── Change Log (History) ── */
    var _biHistData = [];

    function openBiHistory() {
        var m = document.getElementById('modalBiHistory');
        if (m) m.classList.add('open');
        loadBiHistory();
    }
    function closeBiHistory() {
        var m = document.getElementById('modalBiHistory');
        if (m) m.classList.remove('open');
    }
    function loadBiHistory() {
        document.getElementById('biHistBody').innerHTML =
            '<tr><td colspan="7" class="hist-empty"><i class="bi bi-hourglass-split"></i> Loading...</td></tr>';
        document.getElementById('biHistSub').textContent = 'Loading...';
        PageMethods.GetBurnInHistory(function (data) {
            _biHistData = data || [];
            document.getElementById('biHistSub').textContent = _biHistData.length + ' record(s)';
            renderBiHistory(_biHistData);
        }, function () {
            document.getElementById('biHistBody').innerHTML =
                '<tr><td colspan="7" class="hist-empty" style="color:#ef4444">Error loading history.</td></tr>';
        });
    }
    function renderBiHistory(rows) {
        var tb = document.getElementById('biHistBody');
        if (!rows || !rows.length) {
            tb.innerHTML = '<tr><td colspan="7" class="hist-empty"><i class="bi bi-inbox"></i> No history found.</td></tr>';
            return;
        }
        var html = '';
        rows.forEach(function (r) {
            var actCls   = r.action === 'ADD'    ? 'hb-add'
                         : r.action === 'DELETE' ? 'hb-delete' : 'hb-edit';
            html += '<tr>'
                + '<td style="white-space:nowrap;font-size:11px">' + esc2(formatDt(r.dt)) + '</td>'
                + '<td>' + esc2(r.user) + '</td>'
                + '<td><span class="hbadge ' + actCls + '">' + esc2(r.action) + '</span></td>'
                + '<td style="font-size:10px;max-width:100px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap" title="' + esc2(r.recordId) + '">' + esc2(r.recordId) + '</td>'
                + '<td style="font-weight:600">' + esc2(r.field) + '</td>'
                + '<td style="color:#ef4444;max-width:150px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap" title="' + esc2(r.oldVal) + '">' + esc2(r.oldVal) + '</td>'
                + '<td style="color:#00d4aa;max-width:150px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap" title="' + esc2(r.newVal) + '">' + esc2(r.newVal) + '</td>'
                + '</tr>';
        });
        tb.innerHTML = html;
    }
    function biHistFilter() {
        var kw       = (document.getElementById('biHistSearch').value || '').toLowerCase();
        var dateFrom = document.getElementById('biHistDateFrom').value;
        var dateTo   = document.getElementById('biHistDateTo').value;
        var filtered = _biHistData.filter(function (r) {
            if (kw && !(r.user+r.recordId+r.field+r.oldVal+r.newVal+r.action).toLowerCase().includes(kw)) return false;
            if (dateFrom || dateTo) {
                var d = (r.dt||'').substring(0,10);
                if (dateFrom && d < dateFrom) return false;
                if (dateTo   && d > dateTo  ) return false;
            }
            return true;
        });
        renderBiHistory(filtered);
        document.getElementById('biHistSub').textContent = filtered.length + ' / ' + _biHistData.length + ' record(s)';
    }
    function clearBiHistFilter() {
        document.getElementById('biHistSearch').value   = '';
        document.getElementById('biHistDateFrom').value = '';
        document.getElementById('biHistDateTo').value   = '';
        renderBiHistory(_biHistData);
        document.getElementById('biHistSub').textContent = _biHistData.length + ' record(s)';
    }
    function exportBiHistory() {
        if (typeof XLSX === 'undefined') return;
        var tbl = document.getElementById('biHistTable'); if (!tbl) return;
        var wb = XLSX.utils.book_new();
        XLSX.utils.book_append_sheet(wb, XLSX.utils.table_to_sheet(tbl), 'ChangeLog');
        XLSX.writeFile(wb, 'BurnInControl_ChangeLog_' + new Date().toISOString().slice(0,10) + '.xlsx');
    }
    document.addEventListener('click', function (e) {
        var m = document.getElementById('modalBiHistory');
        if (m && m.classList.contains('open') && e.target === m) closeBiHistory();
    });

    /* Helpers */
    function formatDt(s) {
        if (!s) return '';
        var d = new Date(s.replace(' ','T'));
        if (isNaN(d.getTime())) return s;
        return d.toLocaleDateString('en-GB',{day:'2-digit',month:'short',year:'numeric'})
             + ' ' + d.toLocaleTimeString('en-GB',{hour:'2-digit',minute:'2-digit',second:'2-digit'});
    }
    function esc2(s) {
        return (s||'').toString()
            .replace(/&/g,'&amp;').replace(/</g,'&lt;')
            .replace(/>/g,'&gt;').replace(/"/g,'&quot;');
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
        var mfgOpen = document.querySelectorAll('.mfg-modal.open');
        if (mfgOpen.length) { mfgOpen[mfgOpen.length - 1].classList.remove('open'); return; }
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
