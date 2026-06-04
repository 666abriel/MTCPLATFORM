<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="jiglistmtc.aspx.vb" Inherits="WebCRUD.jiglistmtc" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>Jig MTC</title>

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
                                <li class="breadcrumb-item active" aria-current="page">Jig MTC</li>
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
                                            <li><span class="badge-info"> 1 </span> Got broken jig from production line.</li>
                                            <li><span class="badge-info"> 2 </span> Click button Check In and scan Jig ID</li>
                                            <li><span class="badge-info"> 3 </span> Repair jig and make sure the jig is OK</li>
                                            <li><span class="badge-info"> 4 </span> Click button Check Out and scan Jig ID</li>
                                            <li><span class="badge-info"> 5 </span> Give back the repaired jig to production line</li>
                                        </ul>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </asp:Panel>

                <!-- SELECTION -->
                <div class="steps-bar">
                    <asp:LinkButton ID="btnStepCheckIn" runat="server" CssClass="step-btn active" OnClick="btnStepCheckIn_Click" CausesValidation="false">
                        Check In
                    </asp:LinkButton>

                    <div class="step-divider"></div>

                    <asp:LinkButton ID="btnStepCheckOut" runat="server" CssClass="step-btn inactive" OnClick="btnStepCheckOut_Click" CausesValidation="false">
                        Check Out
                    </asp:LinkButton>

                    <div class="step-divider"></div>

                    <asp:LinkButton ID="btnStepStatus" runat="server" CssClass="step-btn inactive" OnClick="btnStepStatus_Click" CausesValidation="false">
                        Status
                    </asp:LinkButton>

                    <div class="step-divider"></div>

                    <asp:LinkButton ID="btnStepHistory" runat="server" CssClass="step-btn inactive" OnClick="btnStepHistory_Click" CausesValidation="false">
                        History
                    </asp:LinkButton>
                </div>

                <!-- CHECK IN -->
                <asp:Panel ID="pnlCheckIn" runat="server" UpdateMode="Conditional">
                    <div class="content-card">
                        <div class="table-toolbar">
                            <div class="table-toolbar-title">
                                <h3 class="content-card-title"><i class="fas fa-screwdriver-wrench"></i> Check In - Need to Repair</h3>
                            </div>
                            <div class="table-toolbar-actions">

                            </div>
                        </div>

                        <div class="filter-section">
                            <div class="filter-group">
                                <label>Jig Number</label>
                                <asp:TextBox ID="txtJigCheckIn" runat="server" CssClass="form-control" placeholder="-- Jig Number --"></asp:TextBox>
                            </div>
                            <div class="filter-group" style="flex:0 0 auto;">
                                <asp:Button ID="btnSubmitJigCheckIn" runat="server" Text="Check In" CssClass="btn btn-primary" OnClick="btnSubmitJigCheckIn_Click" />
                            </div>
                        </div>
                    </div>
                </asp:Panel>

                <!-- CHECK OUT -->
                <asp:Panel ID="pnlCheckOut" runat="server" UpdateMode="Conditional">
                    <div class="content-card">
                        <h3 class="content-card-title">
                            <i class="fas fa-screwdriver-wrench"></i> Check Out - Finished Repair
                        </h3>

                        <div class="filter-section">
                            <div class="filter-group">
                                <label>Jig Number</label>
                                <asp:TextBox ID="txtJigCheckOut" runat="server" CssClass="form-control" placeholder="-- Jig Number --"></asp:TextBox>
                            </div>
                            <div class="filter-group" style="flex:0 0 auto;">
                                <asp:Button ID="btnSubmitJigCheckOut" runat="server" Text="Check Out" CssClass="btn btn-primary" OnClick="btnSubmitJigCheckOut_Click" />
                            </div>
                        </div>
                    </div>
                </asp:Panel>

                <!-- STATUS -->
                <asp:Panel ID="pnlStatus" runat="server" UpdateMode="Conditional">

                    <div class="cards-row">

                        <!-- FILTER PANEL -->
                        <asp:Panel ID="pnlFilterStatus" runat="server">
                            <div class="content-card">
                                <h3 class="content-card-title"><i class="fas fa-filter"></i>Filter Status</h3>

                                <div class="filter-section">

                                    <div id="divFilterStatusFloor" runat="server" class="filter-group">
                                        <label>Floor</label>
                                        <asp:DropDownList ID="ddlFilterStatusFloor" runat="server" CssClass="form-select" AppendDataBoundItems="true" AutoPostBack="true" OnSelectedIndexChanged="ddlFilterStatusFloor_SelectedIndexChanged">
                                            <asp:ListItem Value="">-- Select Floor --</asp:ListItem>
                                        </asp:DropDownList>
                                    </div>

                                    <div id="divFilterStatusLine" runat="server" class="filter-group">
                                        <label>Line</label>
                                        <asp:DropDownList ID="ddlFilterStatusLine" runat="server" CssClass="form-select" AppendDataBoundItems="true" AutoPostBack="true" OnSelectedIndexChanged="ddlFilterStatusLine_SelectedIndexChanged">
                                            <asp:ListItem Value="">-- Select Line --</asp:ListItem>
                                        </asp:DropDownList>
                                    </div>

                                    <div id="divFilterStatus" runat="server" class="filter-group">
                                        <label>Status</label>
                                        <asp:DropDownList ID="ddlFilterStatus" runat="server" CssClass="form-select" AppendDataBoundItems="true" AutoPostBack="true" OnSelectedIndexChanged="ddlFilterStatus_SelectedIndexChanged">
                                            <asp:ListItem Value="">-- Select Status --</asp:ListItem>
                                            <asp:ListItem Value="OK">OK</asp:ListItem>
                                            <asp:ListItem Value="NG">NG</asp:ListItem>
                                            <asp:ListItem Value="Unknown">Unknown</asp:ListItem>
                                        </asp:DropDownList>
                                    </div>  

                                </div>
                            </div>
                        </asp:Panel>

                        <!-- SEARCH -->
                        <asp:Panel ID="pnlSearchStatusJigNumber" runat="server">
                            <div class="content-card">
                                <h3 class="content-card-title">
                                    <i class="fas fa-magnifying-glass"></i> Search
                                </h3>

                                <div class="filter-section">
                                    <div class="filter-group">
                                        <label>Jig Number</label>
                                        <asp:TextBox ID="txtSearchStatusJigNumber" runat="server" CssClass="form-control" placeholder="-- Jig Number --"></asp:TextBox>
                                    </div>
                                    <div class="filter-group" style="flex:0 0 auto;">
                                        <asp:Button ID="btnSearchStatusJigNumber" runat="server" Text="Search" CssClass="btn btn-primary" OnClick="btnSearchStatusJigNumber_Click" />
                                        <asp:Button ID="btnClearSearchStatusJigNumber" runat="server" Text="Clear" CssClass="btn btn-secondary" OnClick="btnClearSearchStatusJigNumber_Click" CausesValidation="false" />
                                    </div>
                                </div>
                            </div>
                        </asp:Panel>

                    </div>   

                    <!-- TABLE -->
                    <div class="content-card" style="margin-top:16px;">
                        <h3 class="content-card-title">
                            <i class="fas fa-clock-rotate-left"></i> Jig Status
                        </h3>

                        <div class="gridview-container">
                            <asp:GridView ID="gvStatus" runat="server"
                                AutoGenerateColumns="False"
                                AllowPaging="True" PageSize="20"
                                AllowSorting="True"
                                OnPageIndexChanging="gvStatus_PageIndexChanging"
                                OnSorting="gvStatus_Sorting"
                                OnRowDataBound="gvStatus_RowDataBound"
                                DataKeyNames="jig_number"
                                CssClass="table table-striped table-bordered table-hover">

                                <Columns>
                                    <asp:BoundField DataField="jig_number" HeaderText="Jig Number" ReadOnly="True" />
                                    <asp:BoundField DataField="jig_line" HeaderText="Jig Line" ReadOnly="True" />
                                    <asp:TemplateField HeaderText="Jig Status">
                                        <ItemTemplate>
                                            <asp:Label ID="lblJigStatus" runat="server" Text='<%# Eval("jig_status") %>'></asp:Label>
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:BoundField DataField="current_location" HeaderText="Jig Location" ReadOnly="True" />
                                </Columns>
                            </asp:GridView>
                        </div>
                    </div>

                </asp:Panel>

                <!-- HISTORY -->
                <asp:Panel ID="pnlHistory" runat="server" UpdateMode="Conditional">

                    <!-- FILTER -->
                    <div class="content-card">
                        <div class="table-toolbar">
                            <div class="table-toolbar-title">
                                <h3 class="content-card-title"><i class="fas fa-magnifying-glass"></i> Filter History</h3>
                            </div>
                            <div class="table-toolbar-actions">
   
                            </div>
                        </div>

                        <div class="filter-section">
                            <div class="filter-group">
                                <label>Jig Number</label>
                                <asp:TextBox ID="txtFilterJigNumber" runat="server" CssClass="form-control" placeholder="-- Jig Number --"></asp:TextBox>
                            </div>
                            <div class="filter-group" style="flex:0 0 auto;">
                                <asp:Button ID="btnFilterHistory" runat="server" Text="Search" CssClass="btn btn-primary" OnClick="btnFilterHistory_Click" />
                                <asp:Button ID="btnClearFilterHistory" runat="server" Text="Clear" CssClass="btn btn-secondary" OnClick="btnClearFilterHistory_Click" CausesValidation="false" />
                            </div>
                        </div>
                    </div>

                    <!-- TABLE -->
                    <div class="content-card" style="margin-top:16px;">
                        <h3 class="content-card-title">
                            <i class="fas fa-clock-rotate-left"></i> Jig History
                        </h3>

                        <div class="gridview-container">
                            <asp:GridView ID="gvHistory" runat="server"
                                AutoGenerateColumns="False"
                                AllowPaging="True" PageSize="20"
                                AllowSorting="True"
                                OnPageIndexChanging="gvHistory_PageIndexChanging"
                                OnSorting="gvHistory_Sorting"
                                DataKeyNames="history_id"
                                CssClass="table table-striped table-bordered table-hover">

                                <Columns>

                                    <asp:BoundField DataField="history_id" HeaderText="ID" ReadOnly="True" SortExpression="history_id" />

                                    <asp:BoundField DataField="jig_number" HeaderText="Jig Number" SortExpression="jig_number" />
                    
                                    <asp:BoundField DataField="checkout_op" HeaderText="Checkout OP" DataFormatString="{0:yyyy-MM-dd HH:mm:ss}" HtmlEncode="False" SortExpression="checkout_op" />
                                    <asp:BoundField DataField="checkout_opname" HeaderText="OP Name (Out)" SortExpression="checkout_opname" />

                                    <asp:BoundField DataField="checkin_mtc" HeaderText="Checkin MTC" DataFormatString="{0:yyyy-MM-dd HH:mm:ss}" HtmlEncode="False" SortExpression="checkin_mtc" />
                                    <asp:BoundField DataField="checkin_mtcname" HeaderText="MTC Name (In)" SortExpression="checkin_mtcname" />
                                    <asp:BoundField DataField="aging_op_to_mtc" HeaderText="Aging OP ➜ MTC" SortExpression="aging_op_to_mtc" />

                                    <asp:BoundField DataField="checkout_mtc" HeaderText="Checkout MTC" DataFormatString="{0:yyyy-MM-dd HH:mm:ss}" HtmlEncode="False" SortExpression="checkout_mtc" />
                                    <asp:BoundField DataField="checkout_mtcname" HeaderText="MTC Name (Out)" SortExpression="checkout_mtcname" />

                                    <asp:BoundField DataField="checkin_op" HeaderText="Checkin OP" DataFormatString="{0:yyyy-MM-dd HH:mm:ss}" HtmlEncode="False" SortExpression="checkin_op" />
                                    <asp:BoundField DataField="checkin_opname" HeaderText="OP Name (In)" SortExpression="checkin_opname" />
                                    <asp:BoundField DataField="aging_mtc_to_op" HeaderText="Aging MTC ➜ OP" SortExpression="aging_mtc_to_op" />

                                </Columns>
                            </asp:GridView>
                        </div>
                    </div>

                </asp:Panel>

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
             headerFrame.contentWindow.postMessage({ type: 'setHeaderInfo', title: 'Jig Dashboard MTC', icon: 'fas fa-screwdriver' }, '*');
         }
     });
 </script>
     
 <!-- ENTER -->
 <script>
     document.addEventListener("DOMContentLoaded", function () {
         const txtout = document.getElementById("<%= txtJigCheckOut.ClientID %>");
         const btnout = document.getElementById("<%= btnSubmitJigCheckOut.ClientID %>");

         txtout.addEventListener("keyup", function (event) {
             if (event.key === "Enter") {
                 event.preventDefault();
                 btnout.click();
             }
         });
     });

     document.addEventListener("DOMContentLoaded", function () {
         const txtin = document.getElementById("<%= txtJigCheckIn.ClientID %>");
         const btnin = document.getElementById("<%= btnSubmitJigCheckIn.ClientID %>");

         txtin.addEventListener("keyup", function (event) {
             if (event.key === "Enter") {
                 event.preventDefault();
                 btnin.click();
             }
         });
     });
 </script>

 <!-- BUTTON SELECTION -->
 <script>
     (function () {

         const KEY = "jigStepActive";

         function apply(step) {
             const checkin = document.getElementById("<%= btnStepCheckIn.ClientID %>");
             const checkout = document.getElementById("<%= btnStepCheckOut.ClientID %>");
             const history = document.getElementById("<%= btnStepHistory.ClientID %>");
             const status = document.getElementById("<%= btnStepStatus.ClientID %>");

             if (!checkin || !checkout || !history || !status) return;

             checkin.classList.toggle("active", step === "checkin");
             checkout.classList.toggle("active", step === "checkout");
             history.classList.toggle("active", step === "history");
             status.classList.toggle("active", step === "status");

             checkin.classList.toggle("inactive", step !== "checkin");
             checkout.classList.toggle("inactive", step !== "checkout");
             history.classList.toggle("inactive", step !== "history");
             status.classList.toggle("inactive", step !== "status");
         }

         function bind() {
             const checkin = document.getElementById("<%= btnStepCheckIn.ClientID %>");
             const checkout = document.getElementById("<%= btnStepCheckOut.ClientID %>");
             const history = document.getElementById("<%= btnStepHistory.ClientID %>");
             const status = document.getElementById("<%= btnStepStatus.ClientID %>");

             if (checkin && !checkin.dataset.bound) {
                 checkin.addEventListener("click", () => sessionStorage.setItem(KEY, "checkin"));
                 checkin.dataset.bound = "1";
             }
             if (checkout && !checkout.dataset.bound) {
                 checkout.addEventListener("click", () => sessionStorage.setItem(KEY, "checkout"));
                 checkout.dataset.bound = "1";
             }
             if (history && !history.dataset.bound) {
                history.addEventListener("click", () => sessionStorage.setItem(KEY, "history"));
                history.dataset.bound = "1";
            }
             if (status && !status.dataset.bound) {
                status.addEventListener("click", () => sessionStorage.setItem(KEY, "status"));
                status.dataset.bound = "1";
            }
         }

         function init() {
             const last = sessionStorage.getItem(KEY) || "checkin";
             apply(last);
             bind();
         }

         Sys.Application.add_load(init);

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
