<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="jiglist.aspx.vb" Inherits="WebCRUD.jiglist" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>Jig</title>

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

                <!-- MFG TOP BAR -->
                <div class="breadcrumb-card">
                    <div class="breadcrumb-wrapper">
                        <nav aria-label="breadcrumb">
                            <ol class="breadcrumb">
                                <li class="breadcrumb-item"><a href="../Home/home.aspx"><i class="bi bi-house-fill"></i> Home</a></li>
                                <li class="breadcrumb-item active" aria-current="page">Jig Management</li>
                            </ol>
                        </nav>
                    </div>
                </div>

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
                                            <li><span class="badge-info">Step 1</span> Click <strong>Add New Jig</strong> to add new Jig data</li>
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

                <!-- SELECTION -->
                <div class="steps-bar">
                    <asp:LinkButton ID="btnStepJigList" runat="server" CssClass="step-btn active" OnClick="btnStepJigList_Click" CausesValidation="false">
                        Jig List
                    </asp:LinkButton>

                    <div class="step-divider hide-operator"></div>

                    <asp:LinkButton ID="btnStepJigBOM" runat="server" CssClass="step-btn inactive" OnClick="btnStepJigBOM_Click" CausesValidation="false">
                        Jig BOM
                    </asp:LinkButton>

                    <div class="step-divider hide-operator"></div>

                    <asp:LinkButton ID="btnStepJigMaterial" runat="server" CssClass="step-btn inactive hide-operator" OnClick="btnStepJigMaterial_Click" CausesValidation="false">
                        Jig Material
                    </asp:LinkButton>
                </div>

                <!-- === PANEL JIG LIST === -->
                <asp:UpdatePanel ID="pnlJigList" runat="server" ChildrenAsTriggers="true" UpdateMode="Conditional" CssClass="smooth-panel">
                    <ContentTemplate>

                        <div class="cards-row1">

                            <!-- FILTER PANEL -->
                            <asp:Panel ID="pnlFilter" runat="server">
                                <div class="content-card">
                                    <h3 class="content-card-title">
                                        <i class="fas fa-filter"></i> Filter
                                    </h3>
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

                                    </div>
                                </div>
                            </asp:Panel>

                            <!-- SEARCH -->
                            <asp:Panel ID="pnlSearchJigNumber" runat="server">
                                <div class="content-card">
                                    <h3 class="content-card-title">
                                        <i class="fas fa-magnifying-glass"></i> Search
                                    </h3>

                                    <div class="filter-section">
                                        <div class="filter-group">
                                            <label>Jig Number</label>
                                            <asp:TextBox ID="txtSearchJigNumber" runat="server" CssClass="form-control" placeholder="-- Jig Number --"></asp:TextBox>
                                        </div>
                                        <div class="filter-group" style="flex:0 0 auto;">
                                            <asp:Button ID="btnSearchJigNumber" runat="server" Text="Search" CssClass="btn btn-primary" OnClick="btnSearchJigNumber_Click" />
                                            <asp:Button ID="btnClearSearchJigNumber" runat="server" Text="Clear" CssClass="btn btn-secondary" OnClick="btnClearSearchJigNumber_Click" CausesValidation="false" />
                                        </div>
                                    </div>
                                </div>
                            </asp:Panel>

                            <!-- ADD JIG -->
                            <div class="breadcrumb-actions">
                                <a id="openModalAddJig" class="btn-link-action btn-add" style="height:100%; padding:12px;">
                                    <i class="fas fa-plus-circle"></i>Add New Jig
                                </a>

                                <!-- MODAL ADD JIG -->
                                <asp:HiddenField ID="hfModalAddJig" runat="server" Value="0" />
                                <div class="modal" id="modalAddJig" runat="server" ClientIDMode="Static">
                                    <div class="modal-inner" onclick="event.stopPropagation()">
                                        <h2 class="content-card-title"><i class="fas fa-screwdriver"></i>Add New Jig</h2>

                                        <!-- Row 1 -->
                                        <div class="filter-section">
                                            <div class="filter-group">
                                                <label>Floor</label>
                                                <asp:DropDownList ID="ddlAddFloor" runat="server" CssClass="form-select" AutoPostBack="true" AppendDataBoundItems="true" OnSelectedIndexChanged="ddlAddFloor_SelectedIndexChanged">
                                                    <asp:ListItem Value="">-- Select Floor --</asp:ListItem>
                                                </asp:DropDownList>
                                                <asp:RequiredFieldValidator ID="rfvAddFloor" runat="server"
                                                     ControlToValidate="ddlAddFloor" InitialValue=""
                                                     ValidationGroup="AddJig"
                                                     ErrorMessage="Please choose Floor" CssClass="text-danger" Display="Dynamic" />
                                            </div>
                                            <div class="filter-group">
                                                <label>Line</label>
                                                <asp:DropDownList ID="ddlAddLine" runat="server" CssClass="form-select" AutoPostBack="true" AppendDataBoundItems="true" Enabled="false" OnSelectedIndexChanged="ddlAddLine_SelectedIndexChanged">
                                                    <asp:ListItem Value="">-- Select Line --</asp:ListItem>
                                                </asp:DropDownList>
                                                <asp:RequiredFieldValidator ID="rfvAddLine" runat="server"
                                                    ControlToValidate="ddlAddLine" InitialValue=""
                                                    ValidationGroup="AddJig"
                                                    ErrorMessage="Please choose Line" CssClass="text-danger" Display="Dynamic" />
                                            </div>

                                            <div class="filter-group">
                                                <label>Station Code</label>
                                                <asp:DropDownList ID="ddlAddStationCode" runat="server" CssClass="form-select" AutoPostBack="true" AppendDataBoundItems="true" Enabled="false">
                                                    <asp:ListItem Value="">-- Select Station Code --</asp:ListItem>
                                                </asp:DropDownList> 
                                                <asp:RequiredFieldValidator ID="rfvAddStationCode" runat="server"
                                                    ControlToValidate="ddlAddStationCode" InitialValue=""
                                                    ValidationGroup="AddJig"
                                                    ErrorMessage="Please choose Station Code" CssClass="text-danger" Display="Dynamic" />
                                            </div>

                                        </div>

                                        <!-- Row 2 -->
                                        <div class="filter-section">
                                            <div class="filter-group">
                                                <label>Jig Number</label>
                                                <asp:TextBox ID="txtAddJigNumber" runat="server" CssClass="form-control" placeholder="jignumber"></asp:TextBox>
                                                <asp:RequiredFieldValidator ID="rfvAddJigNumber" runat="server"
                                                    ControlToValidate="txtAddJigNumber" ValidationGroup="AddJig"
                                                    ErrorMessage="Please fill the Jig Number" CssClass="text-danger" Display="Dynamic" />
                                            </div>
                                            <div class="filter-group">
                                                <label>Jig Name</label>
                                                <asp:TextBox ID="txtAddJigName" runat="server" CssClass="form-control" placeholder="jigname"></asp:TextBox>
                                                <asp:RequiredFieldValidator ID="rfvAddJigName" runat="server"
                                                    ControlToValidate="txtAddJigName" ValidationGroup="AddJig"
                                                    ErrorMessage="Please fill the Jig Name" CssClass="text-danger" Display="Dynamic" />
                                            </div>
                                            <div class="filter-group">
                                                <label>Jig Code</label>   
                                                <asp:DropDownList ID="ddlAddJigCode" runat="server" CssClass="select2" AutoPostBack="false"><asp:ListItem Value="">-- Select Jig Code --</asp:ListItem></asp:DropDownList>
                                                <asp:RequiredFieldValidator ID="rfvAddJigCode" runat="server" ControlToValidate="ddlAddJigCode" InitialValue="" ValidationGroup="AddJig" ErrorMessage="Please choose Jig Code" CssClass="text-danger" Display="Dynamic" />
                                            </div>
                                            <div id="divAddJigStatus" runat="server" class="filter-group">
                                                <label>Jig Status</label>
                                                <asp:DropDownList ID="ddlAddJigStatus" runat="server" CssClass="form-select">
                                                    <asp:ListItem Value="">-- Select Status --</asp:ListItem>
                                                    <asp:ListItem Value="OK">OK</asp:ListItem>
                                                    <asp:ListItem Value="NG">NG</asp:ListItem>
                                                    <asp:ListItem Value="Unknown">Unknown</asp:ListItem>
                                                </asp:DropDownList>
                                                <asp:RequiredFieldValidator ID="rfvAddJigStatus" runat="server" ControlToValidate="ddlAddJigStatus" InitialValue="" ValidationGroup="AddJig" ErrorMessage="Please fill the Status" CssClass="text-danger" Display="Dynamic" />
                                            </div>
                                        </div>
    
                                        <!-- Action Button -->
                                        <div class="filter-group">
                                            <asp:Button ID="btnAdd" runat="server" Text="Add Jig" CssClass="btn btn-success" ValidationGroup="AddJig" OnClick="btnAdd_Click" UseSubmitBehavior="true" />
                                            <button ID="closeModal" type="button" class="btn btn-danger" runat="server">Cancel</button>
                                        </div>

                                    </div>
                                </div>
                            </div>

                        </div>   

                        <!-- SHOW TABLE -->
                        <div class="content-card" style="margin-top:16px;">
                            <div class="table-toolbar">
                                <div class="table-toolbar-title"><h3 class="content-card-title"><i class="fas fa-screwdriver"></i>Jig List</h3></div>
                                <div class="table-toolbar-actions">
                                    <button type="button" class="btn btn-export btn-sm" onclick="exportGridToExcel(null,'JigList')">
                                        <i class="bi bi-file-earmark-excel"></i> Export Excel
                                    </button>
                                </div>
                            </div>
                            <div class="gridview-container">
                                <asp:GridView ID="gvJigList" runat="server"
                                    AutoGenerateColumns="False"
                                    DataKeyNames="jig_number"
                                    CssClass="table table-striped table-bordered table-hover"
                                    AllowPaging="true"
                                    PageSize="20"
                                    PagerSettings-Visible="false"
                                    OnRowDeleting="gvJigList_RowDeleting"
                                    OnRowCommand="gvJigList_RowCommand">
                                    <Columns>

                                        <asp:BoundField DataField="jig_number" HeaderText="Jig Number" ReadOnly="True" />

                                        <asp:TemplateField HeaderText="Jig Code">
                                            <ItemTemplate><%# Eval("Jig_Code") %></ItemTemplate>
                                            <EditItemTemplate>
                                                <asp:TextBox ID="txtJigCode" runat="server"
                                                    CssClass="form-control form-control-sm"
                                                    Text='<%# Bind("Jig_Code") %>' MaxLength="50" />
                                            </EditItemTemplate>
                                        </asp:TemplateField>

                                        <asp:TemplateField HeaderText="Jig Name">
                                            <ItemTemplate><%# Eval("Jig_Name") %></ItemTemplate>
                                            <EditItemTemplate>
                                                <asp:TextBox ID="txtJigName" runat="server"
                                                    CssClass="form-control form-control-sm"
                                                    Text='<%# Bind("Jig_Name") %>' MaxLength="100" />
                                            </EditItemTemplate>
                                        </asp:TemplateField>

                                        <asp:TemplateField HeaderText="Floor">
                                            <ItemTemplate><%# Eval("Floor") %></ItemTemplate>
                                            <EditItemTemplate>
                                                <asp:DropDownList ID="ddlEditFloor" runat="server"
                                                    CssClass="form-select form-select-sm"
                                                    AutoPostBack="true"
                                                    OnSelectedIndexChanged="ddlEditFloor_SelectedIndexChanged">
                                                </asp:DropDownList>
                                            </EditItemTemplate>
                                        </asp:TemplateField>

                                        <asp:TemplateField HeaderText="Line">
                                            <ItemTemplate><%# Eval("Line_Name") %></ItemTemplate>
                                            <EditItemTemplate>
                                                <asp:DropDownList ID="ddlEditLine" runat="server"
                                                    CssClass="form-select form-select-sm"
                                                    AutoPostBack="true"
                                                    OnSelectedIndexChanged="ddlEditLine_SelectedIndexChanged">
                                                </asp:DropDownList>
                                            </EditItemTemplate>
                                        </asp:TemplateField>

                                        <asp:TemplateField HeaderText="Station">
                                            <ItemTemplate><%# Eval("Station") %></ItemTemplate>
                                            <EditItemTemplate>
                                                <asp:DropDownList ID="ddlEditStation" runat="server"
                                                    CssClass="form-select form-select-sm">
                                                </asp:DropDownList>
                                            </EditItemTemplate>
                                        </asp:TemplateField>

                                        <asp:TemplateField HeaderText="Jig Status">
                                            <ItemTemplate><%# Eval("Jig_Status") %></ItemTemplate>
                                            <EditItemTemplate>
                                                <asp:DropDownList ID="ddlEditJigStatus" runat="server" CssClass="form-select form-select-sm" />
                                            </EditItemTemplate>
                                        </asp:TemplateField>

                                        <asp:TemplateField HeaderText="Actions">
                                            <ItemTemplate>
                                                <div class="action-buttons">
                                                    <asp:Button ID="btnDetailJig" runat="server" Text="Detail" CommandName="Detail" CssClass="btn btn-success btn-sm" CausesValidation="false" />
                                                    <!-- <asp:Button ID="btnEdit" runat="server" Text="Edit" CommandName="Edit" CssClass="btn btn-warning btn-sm" CausesValidation="false" /> -->
                                                    <asp:Button ID="btnDeleteJig" runat="server" Text="Delete" CommandName="Delete" CssClass="btn btn-danger btn-sm" CausesValidation="false" OnClientClick="return confirm('Are you sure you want to delete this jig?');" />
                                                </div>
                                            </ItemTemplate>
                                            <EditItemTemplate>
                                                <div class="action-buttons">
                                                    <asp:Button ID="btnUpdateJig" runat="server" Text="Update" CommandName="Update" CssClass="btn btn-success btn-sm" CausesValidation="false" />
                                                    <asp:Button ID="btnCancelEditJig" runat="server" Text="Cancel" CommandName="Cancel" CssClass="btn btn-secondary btn-sm" CausesValidation="false" />
                                                </div>
                                            </EditItemTemplate>
                                        </asp:TemplateField>
                                    </Columns>

                                </asp:GridView>

                                
                                <!-- ===== DETAIL JIG LIST ===== -->
                                <asp:HiddenField ID="hfJigListDetailOpen" runat="server" Value="0" />
                                <div class="modal" id="detailJigList" runat="server" ClientIDMode="Static">
                                  <div class="modal-inner content-card">
                                    <h4 class="modal-title"><i class="fas fa-eye"></i> Jig Detail</h4>

                                    <div class="modal-grid">
                                      <div class="form-group">
                                        <label>Jig Number</label>
                                        <asp:TextBox ID="txtJigDetNumber" runat="server" CssClass="form-control" ReadOnly="true" />
                                      </div>
                                      <div class="form-group">
                                        <label>Jig Name</label>
                                        <asp:TextBox ID="txtJigDetName" runat="server" CssClass="form-control" />
                                      </div>

                                      <div class="form-group">
                                        <label>Floor</label>
                                        <asp:DropDownList ID="ddlJigDetFloor" runat="server" CssClass="form-select" />
                                      </div>
                                      <div class="form-group">
                                        <label>Line</label>
                                        <asp:DropDownList ID="ddlJigDetLine" runat="server" CssClass="form-select" />
                                      </div>
                                      <div class="form-group">
                                        <label>Station</label>
                                        <asp:DropDownList ID="ddlJigDetStation" runat="server" CssClass="form-select" />
                                      </div>

                                      <div class="form-group">
                                        <label>Jig Code</label>
                                        <asp:DropDownList ID="ddlJigDetCode" runat="server" CssClass="form-select select2" />
                                      </div>

                                      <div class="form-group">
                                        <label>Status</label>
                                        <asp:DropDownList ID="ddlJigDetStatus" runat="server" CssClass="form-select">
                                          <asp:ListItem Value=""></asp:ListItem>
                                          <asp:ListItem Value="OK">OK</asp:ListItem>
                                          <asp:ListItem Value="NG">NG</asp:ListItem>
                                          <asp:ListItem Value="Unknown">Unknown</asp:ListItem>
                                        </asp:DropDownList>
                                      </div>
                                    </div>

                                    <div class="detail-actions">
                                      <asp:Button ID="btnJigDetEdit" runat="server" CssClass="btn btn-primary" Text="Edit" OnClick="btnJigDetEdit_Click" />
                                      <asp:Button ID="btnJigDetUpdate" runat="server" CssClass="btn btn-success" Text="Update" OnClick="btnJigDetUpdate_Click" />
                                      <asp:Button ID="btnJigDetClose" runat="server" CssClass="btn btn-danger" Text="Close" OnClick="btnJigDetClose_Click" />
                                    </div>
                                  </div>
                                </div>

                            </div>

                        </div>

                    </ContentTemplate>
                </asp:UpdatePanel>

                <!-- === PANEL JIG BOM === -->
                <asp:UpdatePanel ID="pnlJigBOM" runat="server" ChildrenAsTriggers="true" UpdateMode="Conditional" CssClass="smooth-panel">
                    <ContentTemplate>

                        <div class="cards-row2">

                            <!-- SEARCH -->
                            <asp:Panel ID="pnlSearchJigCode" runat="server">
                                <div class="content-card">
                                    <div class="table-toolbar">
                                        <div class="table-toolbar-title">
                                            <h3 class="content-card-title"><i class="fas fa-magnifying-glass"></i> Search</h3>
                                        </div>
                                        <div class="table-toolbar-actions">
                                        </div>
                                    </div>

                                    <div class="filter-section">
                                        <div class="filter-group">
                                            <label>Jig Code</label>
                                            <asp:TextBox ID="txtSearchJigCode" runat="server" CssClass="form-control" placeholder="-- Jig Code --"></asp:TextBox>
                                        </div>
                                        <div class="filter-group" style="flex:0 0 auto;">
                                            <asp:Button ID="btnSearchJigCode" runat="server" Text="Search" CssClass="btn btn-primary" OnClick="btnSearchJigCode_Click" />
                                            <asp:Button ID="btnClearSearchJigCode" runat="server" Text="Clear" CssClass="btn btn-secondary" OnClick="btnClearSearchJigCode_Click" CausesValidation="false" />
                                        </div>
                                    </div>
                                </div>
                            </asp:Panel>

                            <!-- ADD JIG BOM -->
                            <div class="breadcrumb-actions" style="margin-bottom:12px">
                                <a id="openModalAddJigBOM" class="btn-link-action btn-add" style="height:100%">
                                    <i class="fas fa-plus-circle"></i>Add New Jig BOM
                                </a>

                                <!-- MODAL ADD JIG BOM -->
                                <asp:HiddenField ID="hfModalAddJigBOM" runat="server" Value="0" />
                                <div class="modal" id="modalAddJigBOM" runat="server" ClientIDMode="Static">
                                    <div class="modal-inner" onclick="event.stopPropagation()">

                                        <h2 class="content-card-title"><i class="fas fa-screwdriver"></i>Add New Jig BOM</h2>

                                        <!-- Row 1 -->
                                        <div class="filter-section">
                                            <div class="filter-group">
                                                <label>Jig Code</label>
                                                <asp:TextBox ID="txtAddJigCodeBOM" runat="server" CssClass="form-control" placeholder="Jig Code"></asp:TextBox>
                                                <asp:RequiredFieldValidator ID="rfvJigCodeBOM" runat="server"
                                                    ControlToValidate="txtAddJigCodeBOM" ValidationGroup="AddJigBOM"
                                                    ErrorMessage="Please fill the Jig Code" CssClass="text-danger" Display="Dynamic" />
                                            </div>
                                        </div>

                                        <!-- Row 2 -->
                                        <div class="filter-section">
                                            <div class="filter-group">
                                                <label>Jig Material 1</label>
                                                <asp:DropDownList ID="ddlAddJigMaterialBOM1" runat="server" CssClass="form-select select2" AppendDataBoundItems="true" >
                                                    <asp:ListItem Value="">-- Select Material --</asp:ListItem>
                                                </asp:DropDownList>

                                            </div>
                                            <div class="filter-group">
                                                <label>Quantity Material 1</label>
                                                <asp:TextBox ID="txtAddJigMatQty1" runat="server" CssClass="form-control qty-int" placeholder="-- Quantity --"></asp:TextBox>

                                            </div>
                                        </div>

                                        <!-- Row 3 -->
                                        <div class="filter-section">
                                            <div class="filter-group">
                                                <label>Jig Material 2</label>
                                                <asp:DropDownList ID="ddlAddJigMaterialBOM2" runat="server" CssClass="form-select select2" AppendDataBoundItems="true" >
                                                    <asp:ListItem Value="">-- Select Material --</asp:ListItem>
                                                </asp:DropDownList>

                                            </div>
                                            <div class="filter-group">
                                                <label>Quantity Material 2</label>
                                                <asp:TextBox ID="txtAddJigMatQty2" runat="server" CssClass="form-control qty-int" placeholder="-- Quantity --"></asp:TextBox>

                                            </div>
                                        </div>

                                        <!-- Row 4 -->
                                        <div class="filter-section">
                                            <div class="filter-group">
                                                <label>Jig Material 3</label>
                                                <asp:DropDownList ID="ddlAddJigMaterialBOM3" runat="server" CssClass="select2 form-select" AppendDataBoundItems="true" >
                                                    <asp:ListItem Value="">-- Select Material --</asp:ListItem>
                                                </asp:DropDownList>

                                            </div>
                                            <div class="filter-group">
                                                <label>Quantity Material 3</label>
                                                <asp:TextBox ID="txtAddJigMatQty3" runat="server" CssClass="form-control qty-int" placeholder="-- Quantity --"></asp:TextBox>

                                            </div>
                                        </div>

                                        <!-- Row 5 -->
                                        <div class="filter-section">
                                            <div class="filter-group">
                                                <label>Jig Material 4</label>
                                                <asp:DropDownList ID="ddlAddJigMaterialBOM4" runat="server" CssClass="select2 form-select" AppendDataBoundItems="true" >
                                                    <asp:ListItem Value="">-- Select Material --</asp:ListItem>
                                                </asp:DropDownList>

                                            </div>
                                            <div class="filter-group">
                                                <label>Quantity Material 4</label>
                                                <asp:TextBox ID="txtAddJigMatQty4" runat="server" CssClass="form-control qty-int" placeholder="-- Quantity --"></asp:TextBox>

                                            </div>
                                        </div>

                                        <!-- Row 6 -->
                                        <div class="filter-section">
                                            <div class="filter-group">
                                                <label>Jig Material 5</label>
                                                <asp:DropDownList ID="ddlAddJigMaterialBOM5" runat="server" CssClass="select2 form-select" AppendDataBoundItems="true" >
                                                    <asp:ListItem Value="">-- Select Material --</asp:ListItem>
                                                </asp:DropDownList>

                                            </div>
                                            <div class="filter-group">
                                                <label>Quantity Material 5</label>
                                                <asp:TextBox ID="txtAddJigMatQty5" runat="server" CssClass="form-control qty-int" placeholder="-- Quantity --"></asp:TextBox>

                                            </div>
                                        </div>

                                        <!-- Row 7 -->
                                        <div class="filter-section">
                                            <div class="filter-group">
                                                <label>Jig Material 6</label>
                                                <asp:DropDownList ID="ddlAddJigMaterialBOM6" runat="server" CssClass="select2 form-select" AppendDataBoundItems="true" >
                                                    <asp:ListItem Value="">-- Select Material --</asp:ListItem>
                                                </asp:DropDownList>

                                            </div>
                                            <div class="filter-group">
                                                <label>Quantity Material 6</label>
                                                <asp:TextBox ID="txtAddJigMatQty6" runat="server" CssClass="form-control qty-int" placeholder="-- Quantity --"></asp:TextBox>

                                            </div>
                                        </div>

                                        <!-- Row 8 -->
                                        <div class="filter-section">
                                            <div class="filter-group">
                                                <label>Jig Material 7</label>
                                                <asp:DropDownList ID="ddlAddJigMaterialBOM7" runat="server" CssClass="select2 form-select" AppendDataBoundItems="true" >
                                                    <asp:ListItem Value="">-- Select Material --</asp:ListItem>
                                                </asp:DropDownList>

                                            </div>
                                            <div class="filter-group">
                                                <label>Quantity Material 7</label>
                                                <asp:TextBox ID="txtAddJigMatQty7" runat="server" CssClass="form-control qty-int" placeholder="-- Quantity --"></asp:TextBox>

                                            </div>
                                        </div>

                                        <!-- Row 9 -->
                                        <div class="filter-section">
                                            <div class="filter-group">
                                                <label>Jig Material 8</label>
                                                <asp:DropDownList ID="ddlAddJigMaterialBOM8" runat="server" CssClass="select2 form-select" AppendDataBoundItems="true" >
                                                    <asp:ListItem Value="">-- Select Material --</asp:ListItem>
                                                </asp:DropDownList>

                                            </div>
                                            <div class="filter-group">
                                                <label>Quantity Material 8</label>
                                                <asp:TextBox ID="txtAddJigMatQty8" runat="server" CssClass="form-control qty-int" placeholder="-- Quantity --"></asp:TextBox>

                                            </div>
                                        </div>

                                        <!-- Row 10 -->
                                        <div class="filter-section">
                                            <div class="filter-group">
                                                <label>Jig Material 9</label>
                                                <asp:DropDownList ID="ddlAddJigMaterialBOM9" runat="server" CssClass="select2 form-select" AppendDataBoundItems="true" >
                                                    <asp:ListItem Value="">-- Select Material --</asp:ListItem>
                                                </asp:DropDownList>

                                            </div>
                                            <div class="filter-group">
                                                <label>Quantity Material 9</label>
                                                <asp:TextBox ID="txtAddJigMatQty9" runat="server" CssClass="form-control qty-int" placeholder="-- Quantity --"></asp:TextBox>

                                            </div>
                                        </div>

                                        <!-- Row 11 -->
                                        <div class="filter-section">
                                            <div class="filter-group">
                                                <label>Jig Material 10</label>
                                                <asp:DropDownList ID="ddlAddJigMaterialBOM10" runat="server" CssClass="select2 form-select" AppendDataBoundItems="true" >
                                                    <asp:ListItem Value="">-- Select Material --</asp:ListItem>
                                                </asp:DropDownList>

                                            </div>
                                            <div class="filter-group">
                                                <label>Quantity Material 10</label>
                                                <asp:TextBox ID="txtAddJigMatQty10" runat="server" CssClass="form-control qty-int" placeholder="-- Quantity --"></asp:TextBox>

                                            </div>
                                        </div>
    
                                        <!-- Action Button -->
                                        <div class="filter-group">
                                            <asp:Button ID="btnAddJigBOM" runat="server" Text="Add BOM" CssClass="btn btn-success" ValidationGroup="AddJigBOM" OnClick="btnAddJigBOM_Click" />
                                            <button ID="btnCloseModalJigBOM" type="button" class="btn btn-danger" runat="server" OnClick="btnCloseModalJigBOM_Click">Cancel</button>
                                        </div>

                                    </div>
    
                                </div>

                            </div>

                        </div>

                        <!-- SHOW TABLE -->
                        <div class="content-card" style="margin-top:16px;">
                            <div class="table-toolbar">
                                <div class="table-toolbar-title">
                                    <h3 class="content-card-title"><i class="fas fa-screwdriver"></i>Jig BOM</h3>
                                </div>
                                <div class="table-toolbar-actions">

                                </div>
                            </div>
                            <div class="gridview-container">
                                <asp:GridView ID="gvJigBOM" runat="server"
                                    AutoGenerateColumns="False"
                                    DataKeyNames="jig_code"
                                    CssClass="table table-striped table-bordered table-hover"
                                    AllowPaging="true"
                                    PageSize="20"
                                    PagerSettings-Visible="false"
                                    OnRowDeleting="gvJigBOM_RowDeleting"
                                    OnRowCommand="gvJigBOM_RowCommand">

                                    <Columns>

                                        <asp:TemplateField HeaderText="Jig Code">
                                            <ItemTemplate><%# Eval("Jig_Code") %></ItemTemplate>
                                            <EditItemTemplate>
                                                <asp:TextBox ID="txtJigCodeBOM" runat="server"
                                                    CssClass="form-control form-control-sm"
                                                    Text='<%# Bind("Jig_Code") %>' MaxLength="50" />
                                            </EditItemTemplate>
                                        </asp:TemplateField>

                                        <asp:TemplateField HeaderText="Actions">
                                            <ItemTemplate>
                                                <div class="action-buttons">
                                                    <asp:Button ID="btnDetailJigBOM" runat="server" Text="Detail" CommandName="Detail" CssClass="btn btn-success btn-sm" CausesValidation="false" />
                                                    <asp:Button ID="btnDeleteJigBOM" runat="server" Text="Delete" CommandName="Delete" CssClass="btn btn-danger btn-sm" CausesValidation="false" OnClientClick="return confirm('Are you sure you want to delete this jig?');" />
                                                </div>
                                            </ItemTemplate>
                                            <EditItemTemplate>
                                                <div class="action-buttons">
                                                    <asp:Button ID="btnUpdateJigBOM" runat="server" Text="Update" CommandName="Update" CssClass="btn btn-success btn-sm" CausesValidation="false" />
                                                    <asp:Button ID="btnCancelEditJigBOM" runat="server" Text="Cancel" CommandName="Cancel" CssClass="btn btn-secondary btn-sm" CausesValidation="false" />
                                                </div>
                                            </EditItemTemplate>
                                        </asp:TemplateField>
                                    </Columns>

                                </asp:GridView>

                                
                                <!-- ===== DETAIL JIG BOM ===== -->
                                <asp:HiddenField ID="hfBOMDetailOpen" runat="server" Value="0" />
                                <div class="modal" id="detailBOMModal" runat="server">
                                  <div class="modal-inner content-card">
                                    <h4 class="modal-title"><i class="fas fa-eye"></i> Jig BOM Detail</h4>

                                    <div class="form-section">
                                      <div class="form-group">
                                        <label>Jig Code</label>
                                        <asp:TextBox ID="txtBOMDetJigCode" runat="server" CssClass="form-control" ReadOnly="true" />
                                      </div>
                                    </div>

                                    <!-- 10 baris part + qty -->
                                    <div class="modal-grid">
                                      <div class="form-group">
                                        <label>Part 1</label>
                                        <asp:DropDownList ID="ddlBOMDetPart1" runat="server" CssClass="form-select select2"  data-placeholder="-- Select Material --"/>
                                      </div>
                                      <div class="form-group">
                                        <label>Qty 1</label>
                                        <asp:TextBox ID="txtBOMDetQty1" runat="server" CssClass="form-control qty-int" />
                                      </div>

                                      <div class="form-group">
                                        <label>Part 2</label>
                                        <asp:DropDownList ID="ddlBOMDetPart2" runat="server" CssClass="form-select select2"  data-placeholder="-- Select Material --"/>
                                      </div>
                                      <div class="form-group">
                                        <label>Qty 2</label>
                                        <asp:TextBox ID="txtBOMDetQty2" runat="server" CssClass="form-control qty-int" />
                                      </div>

                                      <div class="form-group">
                                        <label>Part 3</label>
                                        <asp:DropDownList ID="ddlBOMDetPart3" runat="server" CssClass="form-select select2"  data-placeholder="-- Select Material --"/>
                                      </div>
                                      <div class="form-group">
                                        <label>Qty 3</label>
                                        <asp:TextBox ID="txtBOMDetQty3" runat="server" CssClass="form-control qty-int" />
                                      </div>

                                      <div class="form-group">
                                        <label>Part 4</label>
                                        <asp:DropDownList ID="ddlBOMDetPart4" runat="server" CssClass="form-select select2"  data-placeholder="-- Select Material --"/>
                                      </div>
                                      <div class="form-group">
                                        <label>Qty 4</label>
                                        <asp:TextBox ID="txtBOMDetQty4" runat="server" CssClass="form-control qty-int" />
                                      </div>

                                      <div class="form-group">
                                        <label>Part 5</label>
                                        <asp:DropDownList ID="ddlBOMDetPart5" runat="server" CssClass="form-select select2"  data-placeholder="-- Select Material --"/>
                                      </div>
                                      <div class="form-group">
                                        <label>Qty 5</label>
                                        <asp:TextBox ID="txtBOMDetQty5" runat="server" CssClass="form-control qty-int" />
                                      </div>

                                      <div class="form-group">
                                        <label>Part 6</label>
                                        <asp:DropDownList ID="ddlBOMDetPart6" runat="server" CssClass="form-select select2"  data-placeholder="-- Select Material --"/>
                                      </div>
                                      <div class="form-group">
                                        <label>Qty 6</label>
                                        <asp:TextBox ID="txtBOMDetQty6" runat="server" CssClass="form-control qty-int" />
                                      </div>

                                      <div class="form-group">
                                        <label>Part 7</label>
                                        <asp:DropDownList ID="ddlBOMDetPart7" runat="server" CssClass="form-select select2"  data-placeholder="-- Select Material --"/>
                                      </div>
                                      <div class="form-group">
                                        <label>Qty 7</label>
                                        <asp:TextBox ID="txtBOMDetQty7" runat="server" CssClass="form-control qty-int" />
                                      </div>

                                      <div class="form-group">
                                        <label>Part 8</label>
                                        <asp:DropDownList ID="ddlBOMDetPart8" runat="server" CssClass="form-select select2"  data-placeholder="-- Select Material --"/>
                                      </div>
                                      <div class="form-group">
                                        <label>Qty 8</label>
                                        <asp:TextBox ID="txtBOMDetQty8" runat="server" CssClass="form-control qty-int" />
                                      </div>

                                      <div class="form-group">
                                        <label>Part 9</label>
                                        <asp:DropDownList ID="ddlBOMDetPart9" runat="server" CssClass="form-select select2"  data-placeholder="-- Select Material --"/>
                                      </div>
                                      <div class="form-group">
                                        <label>Qty 9</label>
                                        <asp:TextBox ID="txtBOMDetQty9" runat="server" CssClass="form-control qty-int" />
                                      </div>

                                      <div class="form-group">
                                        <label>Part 10</label>
                                        <asp:DropDownList ID="ddlBOMDetPart10" runat="server" CssClass="form-select select2"  data-placeholder="-- Select Material --"/>
                                      </div>
                                      <div class="form-group">
                                        <label>Qty 10</label>
                                        <asp:TextBox ID="txtBOMDetQty10" runat="server" CssClass="form-control qty-int" />
                                      </div>
                                    </div>

                                    <div class="detail-actions">
                                      <asp:Button ID="btnBOMDetEdit" runat="server" CssClass="btn btn-primary" Text="Edit" OnClick="btnBOMDetEdit_Click" />
                                      <asp:Button ID="btnBOMDetUpdate" runat="server" CssClass="btn btn-success" Text="Update" OnClick="btnBOMDetUpdate_Click" />
                                      <asp:Button ID="btnBOMDetClose" runat="server" CssClass="btn btn-danger" Text="Close" OnClick="btnBOMDetClose_Click" />
                                    </div>
                                  </div>
                                </div>


                            </div>
                        </div>

                    </ContentTemplate>
                </asp:UpdatePanel>

                <!-- === PANEL JIG MATERIAL === -->
                <asp:UpdatePanel ID="pnlJigMaterial" runat="server" ChildrenAsTriggers="true" UpdateMode="Conditional" CssClass="smooth-panel">
                    
                    <ContentTemplate>

                        <!-- FILTER + SEARCH + ADD FORM -->
                        <asp:UpdatePanel ID="upMain" runat="server" ChildrenAsTriggers="true" UpdateMode="Conditional" CssClass="smooth-panel">
                            <ContentTemplate>

                                <div class="cards-row1">

                                    <!-- FILTER PANEL -->
                                    <asp:Panel ID="pnlFilterMaterial" runat="server">
                                        <div class="content-card">
                                            <h3 class="content-card-title"><i class="fas fa-filter"></i>Filter Material</h3>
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

                                    <!-- MODAL ADD MATERIAL -->
                                    <div class="breadcrumb-actions">
                                        <a id="openModalAddMaterial" class="btn-link-action btn-add" style="height:100%; padding:12px;">
                                            <i class="fas fa-plus-circle"></i>Add New Material
                                        </a>

                                        <!-- MODAL ADD MATERIAL -->
                                        <asp:HiddenField ID="hfModalAddMaterial" runat="server" Value="0" />
                                        <div class="modal" id="modalAddMaterial" runat="server" ClientIDMode="Static" >
                                            <div class="modal-inner" onclick="event.stopPropagation()">
                                                <h2 class="content-card-title"><i class="fas fa-screwdriver"></i>Add New Material</h2>

                                                <asp:UpdatePanel ID="upAddMaterial" runat="server" UpdateMode="Conditional">
                                                    <ContentTemplate>
                                                        <!-- Hidden fields untuk hasil upload AJAX -->
                                                        <asp:HiddenField ID="hfPicturePath" runat="server" />
                                                        <asp:HiddenField ID="hfDrawingPath" runat="server" />

                                                        <!-- Row 1 -->
                                                        <div class="form-section">
                                                            <div class="form-group">
                                                                <label>Part Code</label>
                                                                <asp:TextBox ID="txtPartCodeMaterial" runat="server" CssClass="form-control" />
                                                            </div>
                                                            <div class="form-group">
                                                                <label>Name<span class="text-danger">*</span></label>
                                                                <asp:TextBox ID="txtNameMaterial" runat="server" CssClass="form-control" />
                                                                <asp:RequiredFieldValidator ID="rfvNameMaterial" runat="server"
                                                                    ControlToValidate="txtNameMaterial" ValidationGroup="AddJigMaterial"
                                                                    ErrorMessage="Material Name is required" CssClass="text-danger" Display="Dynamic" />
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
                                                                <asp:Button ID="btnAddMaterial" runat="server" Text="Save Material" CssClass="btn btn-success" ValidationGroup="AddJigMaterial" OnClick="btnAddMaterial_Click"/>
                                                                <button id="btnCloseModalMaterial" type="button" class="btn btn-danger">Cancel</button>
                                                            </div>
                                                        </div>

                                                    </ContentTemplate>

                                                    <Triggers>
                                                        <asp:AsyncPostBackTrigger ControlID="btnAddMaterial" EventName="Click" />
                                                    </Triggers>
                                                </asp:UpdatePanel>

                                            </div>
                                        </div>
                                    </div>

                                </div>
                            </ContentTemplate>
                        </asp:UpdatePanel>

                        <!-- CARD -->
                        <asp:UpdatePanel ID="UpdatePanel1" runat="server" UpdateMode="Conditional">
                            <ContentTemplate>
                                <div class="content-card" style="margin-top:16px;">

                                    <!-- CARDS -->
                                    <h3 class="content-card-title"><i class="fas fa-layer-group"></i> Jig Material</h3>
                                    <div class="card-grid">
                                        <asp:Repeater ID="rptJigCards" runat="server"
                                                      OnItemCommand="rptJigCards_ItemCommand"
                                                      OnItemDataBound="rptJigCards_ItemDataBound">
                                            <ItemTemplate>
                                                <div class="jig-card">
                                                    <asp:Image ID="imgCard" runat="server" CssClass="jig-card-img" AlternateText="picture" ImageUrl='<%# If(String.IsNullOrEmpty(Convert.ToString(Eval("Picture"))), "~/Assets/img/placeholder.png", Convert.ToString(Eval("Picture"))) %>'/>

                                                    <div class="jig-card-body">
                                                        <div class="jig-card-title"><%# Convert.ToString(Eval("Name")) %></div>
                                                        <div class="jig-card-sub">Part Code: <%# Convert.ToString(Eval("Part_Code")) %></div>
                                                        <div class="jig-card-actions">

                                                            <asp:LinkButton ID="btnDetail" runat="server" CssClass="btn btn-primary btn-sm"
                                                                CommandName="Detail"
                                                                CommandArgument='<%# (Convert.ToString(Eval("Part_Code")) & "|" & Convert.ToString(Eval("Name"))) %>'>
                                                                <i class="fas fa-eye"></i> Detail
                                                            </asp:LinkButton>

                                                            <asp:LinkButton ID="btnDeleteMaterial" runat="server" CssClass="btn btn-danger btn-sm"
                                                                CommandName="Delete"
                                                                CommandArgument='<%# (Convert.ToString(Eval("Part_Code")) & "|" & Convert.ToString(Eval("Name"))) %>' OnClientClick="return confirm('Are you sure you want to delete this material?');">
                                                                <i class="fas fa-eye"></i> Delete
                                                            </asp:LinkButton>

                                                            <asp:LinkButton ID="btnReq" runat="server" CssClass="btn btn-sm"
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

                                    <!-- DETAIL CARDS -->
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

                    </ContentTemplate>

                </asp:UpdatePanel>

            </div>
        </div>
        <div id="pdfOverlay" style="display:none;position:fixed;inset:0;background:rgba(0,0,0,.85);z-index:9999;padding:40px;">
            <div style="background:white;width:100%;height:100%;border-radius:8px;overflow:hidden;">
                <embed id="pdfFrame" src="" type="application/pdf" style="width:100%;height:100%;">
            </div>
        </div>

    </form>
    <script src="https://cdn.jsdelivr.net/npm/echarts@5/dist/echarts.min.js"></script>
    
    <!-- HEADER -->
    <script>
        window.addEventListener('load', function () {
            var headerFrame = document.getElementById('headerFrame');
            if (headerFrame && headerFrame.contentWindow) {
                headerFrame.contentWindow.postMessage({ type: 'setHeaderInfo', title: 'Jig Dashboard', icon: 'fas fa-screwdriver' }, '*');
            }
        });
    </script>

    <!-- BUTTON SELECTION -->
    <script>
        /* FIXED: Step navigation cleaned & rebind-safe for UpdatePanel */
        (function () {

            const KEY = "jigStepActive";

            function apply(step) {
                const list = document.getElementById("<%= btnStepJigList.ClientID %>");
                const bom = document.getElementById("<%= btnStepJigBOM.ClientID %>");
                const mat = document.getElementById("<%= btnStepJigMaterial.ClientID %>");

                if (!list || !bom || !mat) return;

                list.classList.toggle("active", step === "list");
                bom.classList.toggle("active", step === "bom");
                mat.classList.toggle("active", step === "material");

                list.classList.toggle("inactive", step !== "list");
                bom.classList.toggle("inactive", step !== "bom");
                mat.classList.toggle("inactive", step !== "material");
            }

            function bind() {
                const list = document.getElementById("<%= btnStepJigList.ClientID %>");
                const bom = document.getElementById("<%= btnStepJigBOM.ClientID %>");
                const mat = document.getElementById("<%= btnStepJigMaterial.ClientID %>");

                if (list && !list.dataset.bound) {
                    list.addEventListener("click", () => sessionStorage.setItem(KEY, "list"));
                    list.dataset.bound = "1";
                }
                if (bom && !bom.dataset.bound) {
                    bom.addEventListener("click", () => sessionStorage.setItem(KEY, "bom"));
                    bom.dataset.bound = "1";
                }
                if (mat && !mat.dataset.bound) {
                    mat.addEventListener("click", () => sessionStorage.setItem(KEY, "material"));
                    mat.dataset.bound = "1";
                }
            }

            function init() {
                const last = sessionStorage.getItem(KEY) || "list";
                apply(last);
                bind();
            }

            Sys.Application.add_load(init);

        })();
    </script>

    <!-- TOAST -->
    <script>
        /* CLEANED: toast handler tetap sama, hanya dirapikan */
        function showToast(type, message) {
            const toastEl = (type === 'success')
                ? document.getElementById('successToast')
                : document.getElementById('errorToast');

            const msgEl = (type === 'success')
                ? document.getElementById('successMessage')
                : document.getElementById('errorMessage');

            if (!toastEl || !msgEl) return;

            msgEl.textContent = message;

            const t = new bootstrap.Toast(toastEl, { autohide: true, delay: 3000 });
            t.show();
        }
    </script>

    <!-- PANEL SMOOTH -->
    <script>
        /* CLEANED: smooth panel effect */
        Sys.Application.add_load(function () {
            const list = document.getElementById("<%= pnlJigList.ClientID %>");
            const bom = document.getElementById("<%= pnlJigBOM.ClientID %>");
            const mat = document.getElementById("<%= pnlJigMaterial.ClientID %>");

            [list, bom, mat].forEach(p => {
                if (p && p.style.display !== "none") {
                    p.classList.remove("active");
                    requestAnimationFrame(() => p.classList.add("active"));
                }
            });
        });
    </script>

    <!-- SELECT2 INIT -->
    <script>
        // [FIX] Single initializer: idempotent, aman untuk UpdatePanel + modal, TANPA trigger("change")
        function initSelect2(context) {
            const root = context ? $(context) : $(document);

            root.find("select.select2").each(function () {
                const $el = $(this);

                // [FIX] Hindari destroy + re-init yang memicu event terus-menerus.
                // Cukup init sekali per elemen.
                if ($el.data("s2-inited")) {
                    return; // sudah di-init → skip
                }

                const parentModal = $el.closest(".modal.open");

                $el.select2({
                    width: "100%",
                    allowClear: true,
                    placeholder: $el.data("placeholder") || "-- Select --",
                    dropdownParent: parentModal.length ? parentModal : $(document.body)
                });

                // [IMPORTANT] JANGAN panggil .trigger("change") saat init!
                // Ini yang memicu AutoPostBack loop pada DropDownList ASP.NET.

                $el.data("s2-inited", 1);
            });
        }

        // Init pertama & setelah partial postback
        $(document).ready(() => initSelect2());
        Sys.Application.add_load(() => initSelect2());
    </script>

    <!-- SELECT2 SHOW PLACEHOLDER IF EMPTY -->
    <script>
        /* Sinkronkan Select2 dengan nilai saat ini dari elemen <select> */
        window.syncSelect2 = function (scopeSelector) {
            var $root = scopeSelector ? $(scopeSelector) : $(document);
            $root.find('select.select2').each(function () {
                var $sel = $(this);
                // Ambil value dari elemen <select> (sudah di-set di server)
                var val = $sel.val();
                // Jika null/empty → pastikan benar-benar ke placeholder
                if (val == null || val === "") {
                    $sel.val("").trigger("change.select2");
                } else {
                    $sel.val(val).trigger("change.select2");
                }
            });
        };
    </script>

    <!-- SELECT2 RESET -->
    <script>
        /* CLEANED: Reset select2 values */
        function resetSelect2() {
            $("select.select2").val("").trigger("change");
        }
    </script>

    <!-- QTY INT -->
    <script>
        /* ADDED: integer-only input for qty fields */
        document.addEventListener("input", function (e) {
            if (e.target.classList.contains("qty-int")) {
                e.target.value = e.target.value.replace(/\D+/g, "");
            }
        });
    </script>

    <script>
        /* =========================================================
           ModalManager — close/open/reset terpusat
           - Tutup via tombol, ESC, klik overlay
           - Reset data saat tutup
           - Sinkron hidden field (hf = "1"/"0")
           - Aman untuk UpdatePanel (Sys.Application.add_load)
           ========================================================= */
        (function () {
            const PLACEHOLDER_IMG = "/Assets/img/placeholder.png"; // sesuaikan path jika perlu

            const ModalManager = {
                registry: {},

                register(cfg) {
                    // cfg: { modalId, openBtnId?, closeBtnId?, hiddenFieldId?, name?, onReset? }
                    const modal = document.getElementById(cfg.modalId);
                    if (!modal) return;

                    // Simpan konfigurasi
                    this.registry[cfg.modalId] = cfg;

                    // Pasang atribut standar
                    if (cfg.name) modal.setAttribute("data-modal-name", cfg.name);
                    if (cfg.hiddenFieldId) modal.setAttribute("data-hf-id", cfg.hiddenFieldId);

                    // Bind tombol open
                    const openBtn = cfg.openBtnId ? document.getElementById(cfg.openBtnId) : null;
                    if (openBtn && !openBtn.dataset.bound) {
                        openBtn.addEventListener("click", (e) => {
                            e.preventDefault();
                            this.open(cfg.modalId);
                        });
                        openBtn.dataset.bound = "1";
                    }

                    // Bind tombol close
                    const closeBtn = cfg.closeBtnId ? document.getElementById(cfg.closeBtnId) : null;
                    if (closeBtn && !closeBtn.dataset.bound) {
                        closeBtn.addEventListener("click", (e) => {
                            e.preventDefault();
                            this.close(cfg.modalId, { clear: true });
                        });
                        closeBtn.dataset.bound = "1";
                    }

                    // Bind klik overlay (background close)
                    if (!modal.dataset.bgclose) {
                        modal.addEventListener("click", (e) => {
                            const inner = modal.querySelector(".modal-inner");
                            if (inner && !inner.contains(e.target)) {
                                this.close(cfg.modalId, { clear: true });
                            }
                        });
                        modal.dataset.bgclose = "1";
                    }
                },

                open(modalId) {
                    const cfg = this.registry[modalId];
                    const modal = document.getElementById(modalId);
                    if (!cfg || !modal) return;

                    modal.classList.add("open");
                    this._setHidden(cfg.hiddenFieldId, "1");

                    // Inisialisasi Select2 di dalam modal
                    if (typeof initSelect2 === "function") {
                        initSelect2(modal);
                    }
                },

                close(modalId, opts = { clear: true }) {
                    const cfg = this.registry[modalId];
                    const modal = document.getElementById(modalId);
                    if (!cfg || !modal) return;

                    // Reset isi modal (opsional)
                    if (opts.clear) this._resetContents(modal, cfg.onReset);

                    // Tutup modal & sinkron hidden field
                    modal.classList.remove("open");
                    this._setHidden(cfg.hiddenFieldId, "0");
                },

                closeAll(opts = { clear: true }) {
                    document.querySelectorAll(".modal.open").forEach((m) => {
                        const id = m.id;
                        this.close(id, opts);
                    });
                },

                _setHidden(hfId, val) {
                    if (!hfId) return;
                    const hf = document.getElementById(hfId);
                    if (hf) hf.value = val;
                },

                _resetContents(modal, onReset) {
                    // Input text/number/email/search & textarea
                    modal.querySelectorAll('input[type="text"], input[type="number"], input[type="email"], input[type="search"], textarea').forEach(el => {
                        el.value = "";
                    });

                    // Select biasa
                    modal.querySelectorAll("select").forEach(el => {
                        // Reset ke option pertama (placeholder)
                        el.selectedIndex = 0;
                    });

                    // Select2
                    if (window.$) {
                        $(modal).find("select.select2").each(function () {
                            $(this).val("").trigger("change");
                        });
                    }

                    // Checkbox & Radio
                    modal.querySelectorAll('input[type="checkbox"], input[type="radio"]').forEach(el => {
                        el.checked = false;
                    });

                    // File input
                    modal.querySelectorAll('input[type="file"]').forEach(el => {
                        el.value = "";
                    });

                    // Status upload (gunakan .upload-status di markup)
                    modal.querySelectorAll(".upload-status").forEach(el => {
                        el.textContent = "No file uploaded.";
                    });

                    // Gambar dengan placeholder
                    modal.querySelectorAll("img.detail-img, img[data-placeholder]").forEach(img => {
                        const ph = img.getAttribute("data-placeholder") || PLACEHOLDER_IMG;
                        if (ph) img.src = ph;
                    });

                    // Hyperlink yang perlu di-reset (beri atribut data-reset-link di markup bila perlu)
                    modal.querySelectorAll("a[data-reset-link]").forEach(a => {
                        a.removeAttribute("href");
                        a.textContent = a.getAttribute("data-reset-text") || "No File";
                        a.classList.add("disabled");
                        a.classList.add("btn-secondary");
                    });

                    // Hook reset khusus per modal (opsional)
                    if (typeof onReset === "function") {
                        try { onReset(modal); } catch (e) { /* ignore */ }
                    }
                }
            };

            // === Bind ESC untuk closeAll ===
            function bindEsc() {
                if (document.body.dataset.escbound) return;
                document.addEventListener("keydown", function (e) {
                    if (e.key === "Escape" || e.keyCode === 27) {
                        ModalManager.closeAll({ clear: true });
                    }
                }, true);
                document.body.dataset.escbound = "1";
            }

            // === Register semua modal (standar nama + hidden field) ===

            function registerAll() {
                ModalManager.register({
                    modalId: "modalAddJig",
                    openBtnId: "openModalAddJig",
                    closeBtnId: "<%= closeModal.ClientID %>",
                    hiddenFieldId: "<%= hfModalAddJig.ClientID %>",
                    panelId: "<%= pnlJigList.ClientID %>",
                    name: "modal-jig-add"
                });

                ModalManager.register({
                    modalId: "detailJigList",
                    closeBtnId: "<%= btnJigDetClose.ClientID %>",
                    hiddenFieldId: "<%= hfJigListDetailOpen.ClientID %>",
                    panelId: "<%= pnlJigList.ClientID %>",
                    name: "modal-jig-detail"
                });

                ModalManager.register({
                    modalId: "modalAddJigBOM",
                    openBtnId: "openModalAddJigBOM",
                    closeBtnId: "<%= btnCloseModalJigBOM.ClientID %>",  // [FIX] gunakan ClientID untuk server control
                    hiddenFieldId: "<%= hfModalAddJigBOM.ClientID %>",
                    panelId: "<%= pnlJigBOM.ClientID %>",
                    name: "modal-bom-add"
                });

                ModalManager.register({
                    modalId: "detailBOMModal",
                    closeBtnId: "<%= btnBOMDetClose.ClientID %>",
                    hiddenFieldId: "<%= hfBOMDetailOpen.ClientID %>",
                    panelId: "<%= pnlJigBOM.ClientID %>",
                    name: "modal-bom-detail"
                });

                ModalManager.register({
                    modalId: "modalAddMaterial",
                    openBtnId: "openModalAddMaterial",
                    closeBtnId: "btnCloseModalMaterial",                       // HTML biasa → aman pakai id literal
                    hiddenFieldId: "<%= hfModalAddMaterial.ClientID %>",
                    panelId: "<%= pnlJigMaterial.ClientID %>",
                    name: "modal-material-add",
                    onReset: function (modal) {
                    const picStatus = modal.querySelector("#picStatus");
                    const drawStatus = modal.querySelector("#drawStatus");
                    if (picStatus) picStatus.textContent = "No file uploaded.";
                    if (drawStatus) drawStatus.textContent = "No file uploaded.";
                    }
                });

                ModalManager.register({
                    modalId: "detailModal",
                    closeBtnId: "<%= btnDetClose.ClientID %>",
                    hiddenFieldId: "<%= hfDetailOpen.ClientID %>",
                    panelId: "<%= pnlJigMaterial.ClientID %>",
                    name: "modal-material-detail",
                    onReset: function (modal) {
                        const lnk = modal.querySelector("#<%= lnkDetDrawing.ClientID %>");
                        if (lnk) {
                            lnk.removeAttribute("href");
                            lnk.textContent = "No File";
                            lnk.classList.add("disabled");
                            lnk.classList.add("btn-secondary");
                        }
                    }
                });
            }

            // Tambahkan util di ModalManager untuk set semua hidden field
            ModalManager.setAllHidden = function (val) {
                Object.values(this.registry).forEach(cfg => {
                    this._setHidden(cfg.hiddenFieldId, val);
                });
            };

            // Modifikasi reopenFromState: hanya open jika panel terlihat
            function reopenFromState() {
                Object.values(ModalManager.registry).forEach(cfg => {
                    const hf = cfg.hiddenFieldId ? document.getElementById(cfg.hiddenFieldId) : null;
                    const modal = document.getElementById(cfg.modalId);
                    const panel = cfg.panelId ? document.getElementById(cfg.panelId) : null;

                    // Panel visible check: offsetParent !== null AND not display:none
                    const isPanelVisible = panel && panel.offsetParent !== null && panel.style.display !== "none";

                    if (hf && modal) {
                        if (hf.value === "1" && isPanelVisible) {
                            // buka jika memang panel aktif
                            if (!modal.classList.contains("open")) ModalManager.open(cfg.modalId);
                        } else {
                            // Jangan buka jika panel tidak aktif (hindari flash)
                            if (modal.classList.contains("open")) {
                                ModalManager.close(cfg.modalId, { clear: false });
                            }
                        }
                    }
                });
            }


            // === Init awal + rebind setelah UpdatePanel ===
            function init() {
                bindEsc();
                registerAll();
                reopenFromState();
            }

            if (document.readyState === "loading") {
                document.addEventListener("DOMContentLoaded", init);
            } else {
                init();
            }

            if (window.Sys && Sys.Application) {
                Sys.Application.add_load(init);
            }

            // Expose untuk dipanggil dari tempat lain jika perlu
            window.ModalManager = ModalManager;
            window.closeAllModals = function () { ModalManager.closeAll({ clear: true }); };

        })();
    </script>

    <script>
        /* FIXED: Step navigation cleaned & rebind-safe for UpdatePanel */
        (function () {
            const KEY = "jigStepActive";

            function apply(step) {
                const list = document.getElementById("<%= btnStepJigList.ClientID %>");
                const bom = document.getElementById("<%= btnStepJigBOM.ClientID %>");
                const mat = document.getElementById("<%= btnStepJigMaterial.ClientID %>");

                if (!list || !bom || !mat) return;

                list.classList.toggle("active", step === "list");
                bom.classList.toggle("active", step === "bom");
                mat.classList.toggle("active", step === "material");

                list.classList.toggle("inactive", step !== "list");
                bom.classList.toggle("inactive", step !== "bom");
                mat.classList.toggle("inactive", step !== "material");
                }

                function afterStepChange() {
                // Saat ganti tab, tutup semua modal tanpa clear data (atau clear=false)
                if (window.ModalManager) {
                    // Tidak perlu flash open saat balik: set hidden "0" supaya server-side state juga tertutup
                    ModalManager.closeAll({ clear: true });
                    ModalManager.setAllHidden("0");
                }
            }

            function bind() {
                const list = document.getElementById("<%= btnStepJigList.ClientID %>");
                const bom  = document.getElementById("<%= btnStepJigBOM.ClientID %>");
                const mat  = document.getElementById("<%= btnStepJigMaterial.ClientID %>");

                if (list && !list.dataset.bound) {
                    list.addEventListener("click", () => {
                        sessionStorage.setItem(KEY, "list");
                        afterStepChange();
                    });
                    list.dataset.bound = "1";
                }
                if (bom && !bom.dataset.bound) {
                    bom.addEventListener("click", () => {
                        sessionStorage.setItem(KEY, "bom");
                        afterStepChange();
                    });
                    bom.dataset.bound = "1";
                }
                if (mat && !mat.dataset.bound) {
                    mat.addEventListener("click", () => {
                        sessionStorage.setItem(KEY, "material");
                        afterStepChange();
                    });
                    mat.dataset.bound = "1";
                }
            }

            function init() {
                const last = sessionStorage.getItem(KEY) || "list";
                apply(last);
                bind();
            }

            Sys.Application.add_load(init);
        })();
    </script>


    <!-- [FIX] Wrapper untuk panggilan server-side: reopenModalFromServer & closeModalFromServer -->
    <script>
    (function () {
        // Pastikan ModalManager sudah ada
        function safe(fn) { try { fn(); } catch (e) { /* ignore */ } }

        // [FIX] Tambahkan util reopenFromState jika belum
        safe(function () {
            if (window.ModalManager && typeof ModalManager.reopenFromState !== "function") {
                ModalManager.reopenFromState = function () {
                    Object.values(ModalManager.registry).forEach(function (cfg) {
                        var hf = cfg.hiddenFieldId ? document.getElementById(cfg.hiddenFieldId) : null;
                        var modal = document.getElementById(cfg.modalId);
                        var panel = cfg.panelId ? document.getElementById(cfg.panelId) : null;
                        var isPanelVisible = panel && panel.offsetParent !== null && panel.style.display !== "none";

                        if (hf && modal) {
                            if (hf.value === "1" && isPanelVisible) {
                                if (!modal.classList.contains("open")) ModalManager.open(cfg.modalId);
                            } else {
                                if (modal.classList.contains("open")) ModalManager.close(cfg.modalId, { clear: false });
                            }
                        }
                    });
                };
            }
        });

        // [FIX] Fungsi yang dipanggil dari .vb
        window.reopenModalFromServer = function () {
            safe(function () { ModalManager.reopenFromState(); });
        };

        window.closeModalFromServer = function () {
            safe(function () {
                // Tutup semua modal tanpa reset formulir (biar input tidak hilang saat validasi gagal)
                ModalManager.closeAll({ clear: false });
                // Sinkronkan semua hidden field ke "0"
                ModalManager.setAllHidden("0");
            });
        };
    })();
    </script>
    <!-- [END FIX] -->

    <!-- UPLOAD FILE HELPER MATERIAL -->
    <script>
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
