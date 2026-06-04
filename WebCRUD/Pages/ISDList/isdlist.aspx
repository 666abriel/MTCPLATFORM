<%@ Page Language="vb" ClientIDMode="Static" AutoEventWireup="false" CodeBehind="isdlist.aspx.vb" Inherits="WebCRUD.isdlist" MaintainScrollPositionOnPostBack="true" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>ISD List</title>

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
                                        <!-- Baris judul kiri & tombol kanan -->
                                        <div class="d-flex justify-content-between align-items-start">
                                            <h7 class="mb-0 fw-bold">Step-by-step guide:</h7>
                                            <a href="#" class="btn btn-success btn-sml rounded-pill ms-3"><i class="bi bi-journal-check"></i> Work Instructions</a>
                                        </div>
                      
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

                <!-- UPPER - ADD FORM -->
                <div class="breadcrumb-card">
                    <div class="breadcrumb-wrapper">
                        <nav aria-label="breadcrumb">
                            <ol class="breadcrumb">
                                <li class="breadcrumb-item"><a href="../Home/home.aspx">Home</a></li>
                                <li class="breadcrumb-item active" aria-current="page">ISD List</li>
                            </ol>
                        </nav>
                    </div>

                    <div class="breadcrumb-actions">
                        <a id="openModal" class="btn-link-action btn-add">
                            <i class="fas fa-plus-circle"></i>Add New ISD
                        </a>

                        <!-- MODAL -->
                        <asp:HiddenField ID="hfModalOpen" runat="server" Value="0" />
                        <div class="modal" id="modal" runat="server">
                            <div class="content-card modal-inner">
                                <div class="modal-title">
                                    <div class="modal-title-left"><i class="fas fa-screwdriver"></i> Add New Routing</div>
                                    <button class="modal-close-x" type="button" onclick="modalClose('modal')"><i class="bi bi-x-lg"></i></button>
                                </div>
                            
                                <!-- Row 1 -->
                                <div class="filter-section">
                                    <div id="divAddFloor" runat="server" class="filter-group">
                                        <label>Floor</label>
                                        <asp:DropDownList ID="ddlAddFloor" runat="server" CssClass="form-select" AutoPostBack="true" AppendDataBoundItems="true" OnSelectedIndexChanged="ddlAddFloor_SelectedIndexChanged">
                                            <asp:ListItem Value="">-- Select Floor --</asp:ListItem>
                                        </asp:DropDownList>
                                        <asp:RequiredFieldValidator ID="rfvAddFloor" runat="server"
                                             ControlToValidate="ddlAddFloor" InitialValue=""
                                             ValidationGroup="AddISD"
                                             ErrorMessage="Please choose Floor" CssClass="text-danger" Display="Dynamic" />
                                    </div>
                            
                                    <div id="divAddLine" runat="server" class="filter-group">
                                        <label>Line</label>
                                        <asp:DropDownList ID="ddlAddline" runat="server" CssClass="form-select" AutoPostBack="true" AppendDataBoundItems="true" OnSelectedIndexChanged="ddlAddLine_SelectedIndexChanged">
                                            <asp:ListItem Value="">-- Select Line --</asp:ListItem>
                                        </asp:DropDownList>
                                        <asp:RequiredFieldValidator ID="rfvAddLine" runat="server"
                                            ControlToValidate="ddlAddLine" InitialValue=""
                                            ValidationGroup="AddISD"
                                            ErrorMessage="Please choose Line" CssClass="text-danger" Display="Dynamic" />
                                    </div>
                                    <div id="divAddStationCode" runat="server" class="filter-group">
                                        <label>Station Code</label>
                                        <asp:DropDownList ID="ddlAddStationCode" runat="server" CssClass="form-select" AutoPostBack="false" AppendDataBoundItems="true">
                                            <asp:ListItem Value="">-- Select Station Code --</asp:ListItem>
                                        </asp:DropDownList> 
                                        <asp:RequiredFieldValidator ID="rfvAddStationCode" runat="server"
                                            ControlToValidate="ddlAddStationCode" InitialValue=""
                                            ValidationGroup="AddISD"
                                            ErrorMessage="Please choose Station Code" CssClass="text-danger" Display="Dynamic" />
                                    </div>
                                </div>

                                <!-- Row 2 -->
                                <div class="filter-section">
                                    <div id="divAddBrand" runat="server" class="filter-group">
                                        <label>Brand</label>
                                        <asp:DropDownList ID="ddlAddBrand" runat="server" CssClass="form-select">
                                            <asp:ListItem Value="">-- Select Brand --</asp:ListItem>
                                            <asp:ListItem Value="Desoutter">Desoutter</asp:ListItem>
                                            <asp:ListItem Value="Atlas Copco">Atlas Copco</asp:ListItem>
                                        </asp:DropDownList>
                                        <asp:RequiredFieldValidator ID="rfvBrand" runat="server"
                                            ControlToValidate="ddlAddBrand" ValidationGroup="AddISD"
                                            ErrorMessage="Please fill the brand." CssClass="text-danger" Display="Dynamic" />
                                    </div>
                                    <div id="divAddModel" runat="server" class="filter-group">
                                        <label>Model</label>
                                        <asp:TextBox ID="txtAddModel" runat="server" CssClass="form-control" placeholder="Model"></asp:TextBox>
                                        <asp:RequiredFieldValidator ID="rfvModel" runat="server"
                                            ControlToValidate="txtAddModel" ValidationGroup="AddISD"
                                            ErrorMessage="Please fill the Model" CssClass="text-danger" Display="Dynamic" />
                                    </div>
                                    <div id="divAddController" runat="server" class="filter-group">
                                        <label>Controller</label>
                                        <asp:TextBox ID="txtAddController" runat="server" CssClass="form-control" placeholder="Controller"></asp:TextBox>
                                        <asp:RequiredFieldValidator ID="rfvController" runat="server"
                                            ControlToValidate="txtAddController" ValidationGroup="AddISD"
                                            ErrorMessage="Please fill the Controller" CssClass="text-danger" Display="Dynamic" />
                                    </div>
                                    <div id="divAddSN" runat="server" class="filter-group">
                                        <label>Serial Number</label>
                                        <asp:TextBox ID="txtAddSN" runat="server" CssClass="form-control" placeholder="Serial Number"></asp:TextBox>
                                        <asp:RequiredFieldValidator ID="rfvSerial" runat="server"
                                            ControlToValidate="txtAddSN" ValidationGroup="AddISD"
                                            ErrorMessage="Please fill the Serial Number" CssClass="text-danger" Display="Dynamic" />
                                    </div>
                                </div>

                                <!-- Row 3 -->
                                <div class="filter-section">
                                    <div id="divAddLastCalibration" runat="server" class="filter-group">
                                        <label>Last Calibration</label>
                                        <asp:TextBox ID="txtAddLastCalibration" runat="server" CssClass="form-control" placeholder="Last Calibration" TextMode="Date"></asp:TextBox>
                                        <asp:CompareValidator ID="cvLastDate" runat="server"
                                            ControlToValidate="txtAddLastCalibration" Operator="DataTypeCheck" Type="Date"
                                            ValidationGroup="AddISD"
                                            ErrorMessage="Wrong date format!" CssClass="text-danger" Display="Dynamic" />
                                    </div>
                                    <div id="divAddDueCalibration" runat="server" class="filter-group">
                                        <label>Due Calibration</label>
                                        <asp:TextBox ID="txtAddDueCalibration" runat="server" CssClass="form-control" placeholder="Due Calibration" TextMode="Date"></asp:TextBox>
                                        <asp:CompareValidator ID="cvDueDate" runat="server"
                                            ControlToValidate="txtAddDueCalibration" Operator="DataTypeCheck" Type="Date"
                                            ValidationGroup="AddISD"
                                            ErrorMessage="Wrong date format!" CssClass="text-danger" Display="Dynamic" />
                                    </div>
                                    <div id="divAddStatus" runat="server" class="filter-group">
                                        <label>Status</label>
                                        <asp:DropDownList ID="ddlAddStatus" runat="server" CssClass="form-select">
                                            <asp:ListItem Value="">-- Select Status --</asp:ListItem>
                                            <asp:ListItem Value="OK">OK</asp:ListItem>
                                            <asp:ListItem Value="NG">NG</asp:ListItem>
                                            <asp:ListItem Value="Unknown">Unknown</asp:ListItem>
                                        </asp:DropDownList>
                                         <asp:RequiredFieldValidator ID="rfvStatus" runat="server"
                                             ControlToValidate="ddlAddStatus" InitialValue=""
                                             ValidationGroup="AddISD"
                                             ErrorMessage="Please fill the Status" CssClass="text-danger" Display="Dynamic" />
                                    </div>
                                </div>
    
                                <!-- Action Button -->
                                <div class="filter-group">
                                    <asp:Button ID="btnAdd" runat="server" Text="Add" CssClass="btn btn-success" ValidationGroup="AddISD" OnClick="btnAdd_Click" UseSubmitBehavior="true" />
                                    <button ID="closeModal" type="button" class="btn btn-danger">Cancel</button>
                                </div>

                                 
                            </div>
                        </div> 
                    </div>

                </div>

                <!-- GRAPH -->
                <asp:Panel ID="pnlGraph" runat="server">
                    <div class="accordion-card">
                        <div class="accordion accordion-flush" id="graphAccordion">
                            <div class="accordion-item">
                                <h2 class="accordion-header">
                                    <button class="accordion-button collapsed" type="button" data-bs-toggle="collapse" data-bs-target="#graphCollapse" aria-expanded="true" aria-controls="graphCollapse">
                                        <span class="accordion-icon"><i class="bi bi-pie-chart"></i></span>
                                        Graph
                                    </button>
                                </h2>
                                <div id="graphCollapse" class="accordion-collapse collapse" data-bs-parent="#graphAccordion">
                                    <div class="accordion-body">
                                        <div class="wrap">
                                            <div class="card"><div class="title">Brand</div><div id="chartBrand" class="chart"></div></div>
                                            <div class="card"><div class="title">Model</div><div id="chartModel" class="chart"></div></div>
                                            <div class="card"><div class="title">Status</div><div id="chartStatus" class="chart"></div></div>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </asp:Panel>

                <!-- FILTER + SEARCH + TABLE + DETAIL -->
                <asp:UpdatePanel ID="upMain" runat="server" ChildrenAsTriggers="true" UpdateMode="Conditional">
                    <ContentTemplate>

                        <!-- FILTER + SEARCH -->
                        <div class="cards-row">

                            <!-- FILTER PANEL -->
                            <asp:Panel ID="pnlFilter" runat="server">
                                <div class="content-card">
                                    <h3 class="content-card-title"><i class="fas fa-filter"></i>Filter</h3>

                                    <div class="filter-section">
                                        <div id="divFilterFloor" runat="server" class="filter-group">
                                            <label>Floor</label>
                                            <asp:DropDownList ID="ddlFilterFloor" runat="server" CssClass="form-select" AppendDataBoundItems="true" AutoPostBack="true" OnSelectedIndexChanged="ddlFilterFloor_SelectedIndexChanged">
                                                <asp:ListItem Value="">-- Select Floor --</asp:ListItem>
                                            </asp:DropDownList>
                                        </div>
                                        <div id="divFilterLine" runat="server" class="filter-group">
                                            <label>Line</label>
                                            <asp:DropDownList ID="ddlFilterLine" runat="server" CssClass="form-select" AppendDataBoundItems="true" AutoPostBack="true" OnSelectedIndexChanged="ddlFilterLine_SelectedIndexChanged">
                                                <asp:ListItem Value="">-- Select Line --</asp:ListItem>
                                            </asp:DropDownList>
                                        </div>
                                        <div id="divFilterBrand" runat="server" class="filter-group">
                                            <label>Brand</label>
                                            <asp:DropDownList ID="ddlFilterBrand" runat="server" CssClass="form-select" AppendDataBoundItems="true" AutoPostBack="true" OnSelectedIndexChanged="ddlFilterBrand_SelectedIndexChanged">
                                                <asp:ListItem Value="">-- Select Brand --</asp:ListItem>
                                            </asp:DropDownList>
                                        </div>

                                    </div>

                                </div>
                            </asp:Panel>

                            <!-- SEARCH -->
                            <asp:Panel ID="pnlSearchSerial" runat="server">
                                <div class="content-card">
                                    <h3 class="content-card-title">
                                        <i class="fas fa-magnifying-glass"></i> Search
                                    </h3>

                                    <div class="filter-section">
                                        <div class="filter-group">
                                            <label>Serial Number</label>
                                            <asp:TextBox ID="txtSearchSerial" runat="server" CssClass="form-control" placeholder="Serial Number"></asp:TextBox>
                                        </div>
                                        <div class="filter-group" style="flex:0 0 auto;">
                                            <asp:Button ID="btnSearchSerial" runat="server" Text="Search" CssClass="btn btn-primary" OnClick="btnSearchSerial_Click" />
                                            <asp:Button ID="btnClearSearch" runat="server" Text="Clear" CssClass="btn btn-secondary" OnClick="btnClearSearch_Click" CausesValidation="false" />
                                        </div>
                                    </div>

                                </div>
                            </asp:Panel>

                        </div>
                        
                        <!-- SHOW TABLE -->
                        <div class="content-card">
                            <h3 class="content-card-title"><i class="bi bi-screwdriver"></i>ISD List</h3>
                            <div class="gridview-container">
                                <asp:GridView ID="gvISD" runat="server" AutoGenerateColumns="False" DataKeyNames="ID"
                                    CssClass="table table-striped table-bordered table-hover"
                                    AllowPaging="true"                              
                                    PageSize="20"                                  
                                    PagerSettings-Visible="true"                       
                                    OnRowEditing="gvISD_RowEditing"
                                    OnRowCancelingEdit="gvISD_RowCancelingEdit"
                                    OnRowUpdating="gvISD_RowUpdating"
                                    OnRowDeleting="gvISD_RowDeleting"
                                    OnRowDataBound="gvISD_RowDataBound"
                                    OnRowCommand="gvISD_RowCommand"
                                    >
                                    <Columns>
                                        <asp:TemplateField HeaderText="Floor">
                                            <ItemTemplate><%# Eval("Floor") %></ItemTemplate>
                                            <EditItemTemplate><asp:TextBox ID="txtFloor" runat="server" CssClass="form-control form-control-sm" Text='<%# Bind("Floor") %>' MaxLength="50" /></EditItemTemplate>
                                        </asp:TemplateField>

                                        <asp:TemplateField HeaderText="Line">
                                            <ItemTemplate><%# Eval("Line") %></ItemTemplate>
                                            <EditItemTemplate><asp:TextBox ID="txtLine" runat="server" CssClass="form-control form-control-sm" Text='<%# Bind("Line") %>' MaxLength="50" /></EditItemTemplate>
                                        </asp:TemplateField>

                                        <asp:TemplateField HeaderText="Station Code">
                                            <ItemTemplate><%# Eval("Station_Code") %></ItemTemplate>
                                            <EditItemTemplate><asp:TextBox ID="txtStationCode" runat="server" CssClass="form-control form-control-sm" Text='<%# Bind("Station_Code") %>' MaxLength="50" /></EditItemTemplate>
                                        </asp:TemplateField>

                                        <asp:TemplateField HeaderText="Brand">
                                            <ItemTemplate><%# Eval("Brand") %></ItemTemplate>
                                            <EditItemTemplate><asp:TextBox ID="txtBrand" runat="server" CssClass="form-control form-control-sm" Text='<%# Bind("Brand") %>' MaxLength="50" /></EditItemTemplate>
                                        </asp:TemplateField>

                                        <asp:TemplateField HeaderText="Model">
                                            <ItemTemplate><%# Eval("Model") %></ItemTemplate>
                                            <EditItemTemplate><asp:TextBox ID="txtModel" runat="server" CssClass="form-control form-control-sm" Text='<%# Bind("Model") %>' MaxLength="50" /></EditItemTemplate>
                                        </asp:TemplateField>

                                        <asp:BoundField DataField="Serial_Number" HeaderText="Serial Number" ReadOnly="True" />

                                        <asp:TemplateField HeaderText="Controller">
                                            <ItemTemplate><%# Eval("Controller") %></ItemTemplate>
                                            <EditItemTemplate><asp:TextBox ID="txtController" runat="server" CssClass="form-control form-control-sm" Text='<%# Bind("Controller") %>' MaxLength="50" /></EditItemTemplate>
                                        </asp:TemplateField>

                                        <asp:TemplateField HeaderText="Status">
                                            <ItemTemplate><%# GetStatusText(Eval("Status")) %></ItemTemplate>
                                            <EditItemTemplate><asp:DropDownList ID="ddlEditStatus" runat="server" CssClass="form-select form-select-sm" /></EditItemTemplate>
                                        </asp:TemplateField>

                                        <asp:TemplateField HeaderText="Actions">
                                            <ItemTemplate>
                                                <div class="action-buttons">
                                                    <asp:Button ID="btnDetail" runat="server" Text="Detail" CommandName="Detail" CssClass="btn btn-success btn-sm" CausesValidation="false"/>
                                                    <!--<asp:Button ID="btnEdit" runat="server" Text="Edit" CommandName="Edit" CssClass="btn btn-warning btn-sm" CausesValidation="false"/>-->
                                                    <asp:Button ID="btnDelete" runat="server" Text="Delete" CommandName="Delete" CssClass="btn btn-danger btn-sm" CausesValidation="false" OnClientClick="return confirm('Are you sure you want to delete this ISD?');" />
                                                </div>
                                            </ItemTemplate>
                                            <EditItemTemplate>
                                                <div class="action-buttons">
                                                    <asp:Button ID="btnUpdate" runat="server" Text="Update" CommandName="Update" CssClass="btn btn-success btn-sm" CausesValidation="false"/>
                                                    <asp:Button ID="btnCancelEdit" runat="server" Text="Cancel" CommandName="Cancel" CssClass="btn btn-secondary btn-sm" CausesValidation="false"/>
                                                </div>
                                            </EditItemTemplate>
                                        </asp:TemplateField>
                                    </Columns>

                                </asp:GridView>
                            </div>
                        </div>

                        <!-- MODAL SEARCH -->
                        <asp:HiddenField ID="hfDetailOpen" runat="server" Value="0" />
                        <!-- read only -->
                        <asp:HiddenField ID="hfDetId" runat="server" Value="" />
                        <!-- edit mode -->
                        <asp:HiddenField ID="hfDetailEditMode" runat="server" Value="0" />

                        <!-- MODAL DETAIL -->
                        <div class="modal" id="detailModal" runat="server">
                            <div class="content-card modal-inner">
                                <h2 class="content-card-title">
                                    <i class="bi bi-eye"></i> ISD Detail
                                </h2>

                                <!-- Baris 1 -->
                                <div class="filter-section">
                                    <div class="filter-group">
                                        <label>Floor</label>
                                        <asp:TextBox ID="txtDetFloor" runat="server" CssClass="form-control" ReadOnly="true" />
                                    </div>
                                    
                                    <div class="filter-group">
                                        <label>Line</label>
                                        <asp:DropDownList ID="ddlDetLine" runat="server" CssClass="form-select"
                                            AutoPostBack="true" Enabled="false"
                                            OnSelectedIndexChanged="ddlDetLine_SelectedIndexChanged">
                                        </asp:DropDownList>
                                    </div>

                                    <div class="filter-group">
                                        <label>Station Num</label>
                                        <asp:TextBox ID="txtDetStationNum" runat="server" CssClass="form-control" ReadOnly="true" />
                                    </div>
                                    
                                    <div class="filter-group">
                                        <label>Station Code</label>
                                        <asp:DropDownList ID="ddlDetStationCode" runat="server" CssClass="form-select" Enabled="false">
                                        </asp:DropDownList>
                                    </div>

                                </div>

                                <!-- Baris 2 -->
                                <div class="filter-section">
                                    <div class="filter-group">
                                        <label>Brand</label>
                                        <asp:TextBox ID="txtDetBrand" runat="server" CssClass="form-control" ReadOnly="true" />
                                    </div>
                                    <div class="filter-group">
                                        <label>Model</label>
                                        <asp:TextBox ID="txtDetModel" runat="server" CssClass="form-control" ReadOnly="true" />
                                    </div>
                                    <div class="filter-group">
                                        <label>Serial Number</label>
                                        <asp:TextBox ID="txtDetSerial" runat="server" CssClass="form-control" ReadOnly="true" />
                                    </div>
                                    <div class="filter-group">
                                        <label>Status</label>
                                        <asp:TextBox ID="txtDetStatus" runat="server" CssClass="form-control" ReadOnly="true" />
                                    </div>
                                </div>

                                <!-- Baris 3 -->
                                <div class="filter-section">
                                    <div class="filter-group">
                                        <label>Controller</label>
                                        <asp:TextBox ID="txtDetController" runat="server" CssClass="form-control" ReadOnly="true" />
                                    </div>
                                    <div class="filter-group">
                                        <label>FW Controller</label>
                                        <asp:TextBox ID="txtDetFWController" runat="server" CssClass="form-control" ReadOnly="true" />
                                    </div>
                                    <div class="filter-group">
                                        <label>No Asset</label>
                                        <asp:TextBox ID="txtDetNoAsset" runat="server" CssClass="form-control" ReadOnly="true" />
                                    </div>
                                    <div class="filter-group">
                                        <label>Remark</label>
                                        <asp:TextBox ID="txtDetRemark" runat="server" CssClass="form-control" ReadOnly="true" TextMode="MultiLine" Rows="2" />
                                    </div>
                                </div>

                                <!-- Baris 4 -->
                                <div class="filter-section">
                                    <div class="filter-group">
                                        <label>Last Calibration</label>
                                        <asp:TextBox ID="txtDetLastCal" runat="server" CssClass="form-control" ReadOnly="true" TextMode="Date" />
                                    </div>
                                    <div class="filter-group">
                                        <label>Due Calibration</label>
                                        <asp:TextBox ID="txtDetDueCal" runat="server" CssClass="form-control" ReadOnly="true" TextMode="Date"/>
                                    </div>
                                    <div class="filter-group">
                                        <label>Created At (UTC)</label>
                                        <asp:TextBox ID="txtDetCreatedAt" runat="server" CssClass="form-control" ReadOnly="true" />
                                    </div>
                                    <div class="filter-group">
                                        <label>Updated At (UTC)</label>
                                        <asp:TextBox ID="txtDetUpdatedAt" runat="server" CssClass="form-control" ReadOnly="true" />
                                    </div>
                                </div>

                                <div class="filter-section" style="justify-content:flex-end; gap:8px;">
                                    <asp:Button ID="btnDetEdit" runat="server" Text="Edit" CssClass="btn btn-warning" OnClick="btnDetEdit_Click" />
                                    <asp:Button ID="btnDetUpdate" runat="server" Text="Update" CssClass="btn btn-success btn-sm" OnClick="btnDetUpdate_Click" Visible="false" />
                                    <asp:Button ID="btnDetCancel" runat="server" Text="Cancel" CssClass="btn btn-secondary btn-sm" OnClick="btnDetCancel_Click" Visible="false" />
                                    <button id="closeDetail" type="button" class="btn btn-danger">Close</button>
                                </div>
                            </div>
                        </div>

                    </ContentTemplate>
                </asp:UpdatePanel>

            </div>
        </div>

        <!-- PDF MODAL -->
        <div id="pdfOverlay" style="display:none;position:fixed;inset:0;background:rgba(0,0,0,.85);z-index:9999;padding:40px;">
            <div style="background:white;width:100%;height:100%;border-radius:8px;overflow:hidden;">
                <embed id="pdfFrame" src="" type="application/pdf" style="width:100%;height:100%;" />
            </div>
        </div>

    </form>
    <script src="https://cdn.jsdelivr.net/npm/echarts@5/dist/echarts.min.js"></script>

    <!-- HEADER -->
    <script>
        window.addEventListener('load', function () {
            var headerFrame = document.getElementById('headerFrame');
            if (headerFrame && headerFrame.contentWindow) {
                headerFrame.contentWindow.postMessage({ type: 'setHeaderInfo', title: 'ISD List', icon: 'bi bi-screwdriver' }, '*');
            }
        });
    </script>
    
    <!-- MODAL ADD ISD -->
    <script>
        (function () {
            const modal = document.getElementById('modal');
            const hf = document.getElementById('<%= hfModalOpen.ClientID %>');
            const openBtn = document.getElementById('openModal');          // tombol buka (kalau ada)
            const closeBtn = document.getElementById('closeModal');        // tombol cancel di modal

            function isModalOpen() {
                return modal.classList.contains('open');
            }

            function clearModalForm() {
                // Kosongkan semua input/select di dalam modal
                const inputs = modal.querySelectorAll('input[type="text"], input[type="date"], input[type="number"], textarea');
                inputs.forEach(i => { i.value = ''; });

                const selects = modal.querySelectorAll('select');
                selects.forEach(s => { s.selectedIndex = 0; });

                // Reset dropdown Line & Station jika kamu pakai cascade di modal
                const ddlLine = document.getElementById('ddlAddLine');
                const ddlStation = document.getElementById('ddlAddStationCode');
                if (ddlLine) { ddlLine.innerHTML = '<option value="">-- Select Line --</option>'; ddlLine.disabled = true; }
                if (ddlStation) { ddlStation.innerHTML = '<option value="">-- Select Station Code --</option>'; ddlStation.disabled = true; }
            }

            function openModalSmooth() {
                modal.classList.add('open');
                if (hf) hf.value = '1';
            }

            function closeModalSmooth({ clear = true } = {}) {
                // Set flag closed untuk server
                if (hf) hf.value = '0';
                // Clear isi form jika diminta
                if (clear) clearModalForm();
                // Smooth close: cukup remove class 'open' → CSS transition yang mengurus
                modal.classList.remove('open');
            }

            // Buka via tombol
            if (openBtn) {
                openBtn.addEventListener('click', (e) => {
                    e.preventDefault();
                    openModalSmooth();
                });
            }

            // Cancel button tidak postback
            if (closeBtn) {
                closeBtn.addEventListener('click', (e) => {
                    e.preventDefault();
                    closeModalSmooth({ clear: true });
                });
            }

            // Klik overlay (di luar .modal-inner) → close (opsional)
            modal.addEventListener('click', (e) => {
                const inner = modal.querySelector('.modal-inner');
                if (!inner) return;
                const clickedOutside = !inner.contains(e.target);
                if (clickedOutside && isModalOpen()) {
                    e.preventDefault();
                    closeModalSmooth({ clear: true }); // biasanya tidak perlu clear saat accidental click
                }
            });

            // ESC untuk keluar (tanpa kedip, smooth)
            document.addEventListener('keydown', (e) => {
                // Jika ada dropdown yang sedang open, ESC akan menutup dropdown terlebih dahulu—biarkan default.
                if (e.key === 'Escape' || e.key === 'Esc') {
                    if (isModalOpen()) {
                        e.preventDefault();
                        closeModalSmooth({ clear: true }); // bisa pilih clear:true kalau kamu ingin bersih setiap ESC
                    }
                }
            });

            // Re-open dari server setelah partial postback (misal cascade DDL di modal)
            window.reopenModalFromServer = function () {
                openModalSmooth();
            };
            window.closeModalFromServer = function () {
                closeModalSmooth({ clear: false });
            };
        })();

    </script>

    <!-- MODAL DETAIL -->
    <script>
        (function () {
            function wireDetailModal() {
                const modal = document.getElementById('detailModal');
                const hf = document.getElementById('<%= hfDetailOpen.ClientID %>');
                const closeBtn = document.getElementById('closeDetail');

                if (!modal || !hf) return;

                // helper
                function isOpen() { return modal.classList.contains('open'); }
                function openDetail() { modal.classList.add('open'); hf.value = '1'; }
                function closeDetail() { hf.value = '0'; modal.classList.remove('open'); }

                // expose for server
                window.reopenDetailFromServer = function () { openDetail(); };
                window.closeDetailFromServer = function () { closeDetail(); };

                // [FIX] re-bind Close button setiap kali fungsi ini dipanggil
                if (closeBtn) {
                    // bersihkan handler lama dulu
                    closeBtn.onclick = null;
                    closeBtn.addEventListener('click', function (e) {
                        e.preventDefault();
                        closeDetail();
                    });
                }

                // [FIX] klik overlay tutup
                modal.addEventListener('click', function (e) {
                    const inner = modal.querySelector('.modal-inner');
                    if (!inner) return;
                    const clickedOutside = !inner.contains(e.target);
                    if (clickedOutside && isOpen()) {
                        e.preventDefault();
                        closeDetail();
                    }
                });

                // [FIX] ESC tutup
                document.addEventListener('keydown', function (e) {
                    if ((e.key === 'Escape' || e.key === 'Esc') && isOpen()) {
                        e.preventDefault();
                        closeDetail();
                    }
                });
            }

            // initial
            document.addEventListener('DOMContentLoaded', wireDetailModal);

            // [FIX] setelah partial postback dari UpdatePanel → re-wire
            if (window.Sys && Sys.WebForms && Sys.WebForms.PageRequestManager) {
                Sys.WebForms.PageRequestManager.getInstance().add_endRequest(function () {
                    wireDetailModal();
                });
            }
        })();
    </script>

    <!-- GRAPH -->
    <script>
        (function () {
            // [CHANGED] Satu endpoint: GetChartsFiltered
            const API_FILTERED = '<%= ResolveUrl("~/Pages/ISDList/isdlist.aspx/GetChartsFiltered") %>';

            const IDS = { brand: 'chartBrand', model: 'chartModel', status: 'chartStatus' };

            const PALETTE = {
                brand: ['#9AE6B4', '#68D391', '#48BB78', '#38A169', '#2F855A', '#276749', '#22543D'],
                model: ['#90CDF4', '#63B3ED', '#4299E1', '#3182CE', '#2B6CB0', '#2C5282', '#1A365D'],
                statusBase: ['#FFE066', '#FFD43B', '#FCC419', '#FAB005', '#F59F00', '#F08C00', '#E67700']
            };

            function fitChartContainer(chartId) {
                const el = document.getElementById(chartId);
                if (!el) return;
                const card = el.closest('.card') || el.parentElement;
                const title = card ? card.querySelector('.title') : null;
                const pad = 16;
                const h = (card ? card.clientHeight : 360) - (title ? title.offsetHeight : 0) - pad;
                el.style.height = Math.max(260, h) + 'px';
                el.style.width = '100%';
            }

            function waitForStableSize(el, timeoutMs = 1000) {
                return new Promise(resolve => {
                    const start = performance.now();
                    let lastW = 0, lastH = 0, sameCount = 0;
                    function tick() {
                        const w = el.clientWidth, h = el.clientHeight;
                        if (w === lastW && h === lastH && w > 0 && h > 0) {
                            sameCount++;
                            if (sameCount >= 2) return resolve();
                        } else {
                            sameCount = 0;
                            lastW = w; lastH = h;
                        }
                        if (performance.now() - start > timeoutMs) return resolve();
                        requestAnimationFrame(tick);
                    }
                    requestAnimationFrame(tick);
                });
            }

            function installResizeGuards(instances, elements) {
                window.addEventListener('resize', () => {
                    window.requestAnimationFrame(() => instances.forEach(c => c.resize()));
                });
                if (document.fonts && document.fonts.ready) {
                    document.fonts.ready.then(() => instances.forEach(c => c.resize()));
                }
                elements.forEach((el, i) => {
                    if (!('ResizeObserver' in window)) return;
                    const ro = new ResizeObserver(() => {
                        fitChartContainer(el.id);
                        instances[i].resize();
                    });
                    ro.observe(el);
                });
                document.addEventListener('visibilitychange', () => {
                    if (!document.hidden) instances.forEach(c => c.resize());
                });
            }

            function donutOption(titleText, data, colors) {
                const total = data.reduce((s, d) => s + Number(d.value || 0), 0) || 0;
                return {
                    color: colors,
                    tooltip: {
                        trigger: 'item',
                        backgroundColor: '#fff',
                        borderColor: '#e2e8f0',
                        borderWidth: 1,
                        textStyle: { color: '#0f172a' },
                        formatter: (p) => {
                            const pct = total ? (p.value / total * 100) : 0;
                            return `<div><b>${p.name}</b></div><div>${pct.toFixed(1)}% <span style="color:#64748b">(${p.value})</span></div>`;
                        }
                    },
                    series: [{
                        name: titleText,
                        type: 'pie',
                        radius: ['45%', '80%'],
                        center: ['50%', '50%'],
                        minShowLabelAngle: 4,
                        avoidLabelOverlap: true,
                        itemStyle: { borderRadius: 3, borderColor: '#fff', borderWidth: 2 },
                        label: {
                            show: true,
                            position: 'outer',
                            alignTo: 'edge',
                            edgeDistance: 12,
                            formatter: (p) => {
                                const pct = total ? (p.value / total * 100) : 0;
                                return `{name|${p.name}}\n{perc|${pct.toFixed(1)}%}  {dim|(${p.value})}`;
                            },
                            rich: {
                                name: { fontSize: 12, color: '#0f172a', lineHeight: 18 },
                                perc: { fontSize: 12, color: '#0f172a', fontWeight: 600 },
                                dim: { fontSize: 11, color: '#64748b' }
                            }
                        },
                        labelLine: { length: 14, length2: 18, smooth: 0.25 },
                        emphasis: {
                            focus: 'self', scale: true, scaleSize: 8, blurScope: 'series',
                            itemStyle: { shadowBlur: 20, shadowColor: 'rgba(0,0,0,0.25)' },
                            label: { fontWeight: 'bolder' }
                        },
                        blur: { itemStyle: { opacity: 0.18 } },
                        animation: true,
                        animationDuration: 700,
                        animationEasing: 'cubicOut',
                        animationDurationUpdate: 550,
                        animationEasingUpdate: 'cubicInOut',
                        universalTransition: true,
                        data: data
                    }]
                };
            }

            function getFilterValues() {
                const floor = document.getElementById('<%= ddlFilterFloor.ClientID %>').value || null;
                const line = document.getElementById('<%= ddlFilterLine.ClientID %>').value || null;
                const brand = document.getElementById('<%= ddlFilterBrand.ClientID %>').value || null;
                return { floor, line, brand }; // null = tampil semua
            }

            async function fetchChartsFiltered() {
                const f = getFilterValues();
                const res = await fetch(API_FILTERED, {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json; charset=utf-8' },
                    body: JSON.stringify(f)
                });
                const json = await res.json();
                return json.d;
            }

            (async function main() {
                fitChartContainer(IDS.brand);
                fitChartContainer(IDS.model);
                fitChartContainer(IDS.status);

                await Promise.all([
                    waitForStableSize(document.getElementById(IDS.brand)),
                    waitForStableSize(document.getElementById(IDS.model)),
                    waitForStableSize(document.getElementById(IDS.status))
                ]);

                const chartBrand = echarts.init(document.getElementById(IDS.brand), null, { renderer: 'canvas' });
                const chartModel = echarts.init(document.getElementById(IDS.model), null, { renderer: 'canvas' });
                const chartStatus = echarts.init(document.getElementById(IDS.status), null, { renderer: 'canvas' });

                let payload = await fetchChartsFiltered();
                renderAll(payload);

                installResizeGuards([chartBrand, chartModel, chartStatus],
                    [document.getElementById(IDS.brand), document.getElementById(IDS.model), document.getElementById(IDS.status)]);

                let lastKey = JSON.stringify(payload);
                setInterval(async () => {
                    try {
                        const p = await fetchChartsFiltered();
                        const key = JSON.stringify(p);
                        if (key !== lastKey) {
                            renderAll(p);
                            lastKey = key;
                        }
                    } catch (e) { console.error(e); }
                }, 30000);

                function renderAll(p) {
                    chartBrand.setOption(donutOption('Brand', p.brand, PALETTE.brand), { notMerge: false, lazyUpdate: true });
                    chartModel.setOption(donutOption('Model', p.model, PALETTE.model), { notMerge: false, lazyUpdate: true });

                    const statusData = (p.status || []).map(s => ({ name: s.name, value: s.value, itemStyle: { color: s.color } }));
                    chartStatus.setOption(donutOption('Status', statusData, PALETTE.statusBase), { notMerge: false, lazyUpdate: true });

                    setTimeout(() => { chartBrand.resize(); chartModel.resize(); chartStatus.resize(); }, 0);
                }

                window.refreshCharts = async function () {
                    const p = await fetchChartsFiltered();
                    renderAll(p);
                    lastKey = JSON.stringify(p);
                };
            })();

            document.addEventListener('DOMContentLoaded', function () {
                if (window.Sys && Sys.WebForms && Sys.WebForms.PageRequestManager) {
                    Sys.WebForms.PageRequestManager.getInstance().add_endRequest(function () {
                        if (typeof window.refreshCharts === 'function') window.refreshCharts();
                    });
                }
            });
        })();
    </script>

    <!-- lock scroll position -->
    <script>
        (function () {
            var prm = window.Sys && Sys.WebForms && Sys.WebForms.PageRequestManager.getInstance();
            if (!prm) return;
            var lastX = 0, lastY = 0;

            prm.add_beginRequest(function () {
                lastX = window.pageXOffset || document.documentElement.scrollLeft || document.body.scrollLeft || 0;
                lastY = window.pageYOffset || document.documentElement.scrollTop || document.body.scrollTop || 0;
            });

            prm.add_endRequest(function () {
                window.scrollTo(lastX, lastY);
            });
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
