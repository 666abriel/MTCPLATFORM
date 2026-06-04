<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="db_editor.aspx.vb" Inherits="WebCRUD.home" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">

<head runat="server">
    <title>Database Editor</title>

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
        <asp:ScriptManager ID="ScriptManager1" runat="server"></asp:ScriptManager>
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

        <!-- MAIN PAGE -->
        <div class="content-wrapper">
            <div class="container-fluid">

                <!-- UPPER -->
                <div class="breadcrumb-card">
                    <div class="breadcrumb-wrapper">
                        <nav aria-label="breadcrumb">
                            <ol class="breadcrumb">
                                <li class="breadcrumb-item"><a href="#">Home</a></li>
                                <li class="breadcrumb-item active" aria-current="page">Choose Database</li>
                            </ol>
                        </nav>
                    </div>
                    <div class="breadcrumb-actions">
                        <a href="db_addform.aspx" class="btn-link-action btn-add">
                            <i class="fas fa-plus-circle"></i>Add Form
                        </a>
                        <a href="db_editbase.aspx" class="btn-link-action btn-edit-base">
                            <i class="fas fa-edit"></i>Edit Base
                        </a>
                    </div>
                </div>

                <!-- INSTRUCTION -->
                <asp:Panel ID="pnlInstruction" runat="server">
                    <div class="accordion-card">
                        <div class="accordion accordion-flush" id="instructionAccordion">
                            <div class="accordion-item">
                                <h2 class="accordion-header">
                                    <button class="accordion-button collapsed" type="button" data-bs-toggle="collapse" data-bs-target="#instructionCollapse" aria-expanded="false" aria-controls="instructionCollapse">
                                        <span class="accordion-icon"><i class="fas fa-info"></i></span>
                                        How to Edit Database
                                    </button>
                                </h2>
                                <div id="instructionCollapse" class="accordion-collapse collapse" data-bs-parent="#instructionAccordion">
                                    <div class="accordion-body">
                                        <strong>Step-by-step guide:</strong>
                                        <ul class="instruction-list">
                                            <li><span class="badge-info">Step 1</span> Select your <strong>Database</strong> from the dropdown menu</li>
                                            <li><span class="badge-info">Step 2</span> Choose the <strong>Sub Database</strong> and <strong>Line</strong></li>
                                            <li><span class="badge-info">Step 3</span> Click <strong>Next</strong> to proceed to data editing</li>
                                            <li><span class="badge-info">Step 4</span> Click <strong>Edit</strong> button on the row you want to modify</li>
                                            <li><span class="badge-info">Step 5</span> Update the values and click <strong>Update</strong> to save or <strong>Cancel</strong> to discard</li>
                                        </ul>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </asp:Panel>

                <!-- TIMELINE -->
                <div class="timeline-container">
                    <div class="timeline-step">
                        <div class="step-circle active" id="step1Circle">1</div>
                        <span class="step-label active" id="step1Label">Database Selection</span>
                    </div>
                    <div class="step-line" id="stepLine"></div>
                    <div class="timeline-step">
                        <div class="step-circle inactive" id="step2Circle">2</div>
                        <span class="step-label" id="step2Label">Edit Data</span>
                    </div>
                </div>

                <!-- FILTER PANEL -->
                <asp:Panel ID="pnlFilter" runat="server">
                    <div class="content-card">
                        <div class="table-toolbar">
                                <div class="table-toolbar-title"><h3 class="content-card-title"><i class="fas fa-filter"></i>Database Configuration</h3></div>
                                <div class="table-toolbar-actions">
                                    <button type="button" class="btn btn-export btn-sm" onclick="exportGridToExcel(null,'DBData')">
                                        <i class="bi bi-file-earmark-excel"></i> Export Excel
                                    </button>
                                </div>
                            </div>
                        
                        <div class="filter-section">
                            <div class="filter-group">
                                <label>Database</label>
                                <asp:DropDownList ID="ddlDatabase" runat="server" CssClass="form-select" AutoPostBack="true" OnSelectedIndexChanged="ddlDatabase_SelectedIndexChanged">
                                    <asp:ListItem Value="edit_default" Selected="True">Select Database</asp:ListItem>
                                    <asp:ListItem Value="edit_assy">Assembly</asp:ListItem>
                                    <asp:ListItem Value="edit_robotsolder">Robot Solder</asp:ListItem>
                                    <asp:ListItem Value="edit_pretest">PreTest</asp:ListItem>
                                    <asp:ListItem Value="edit_finaltest">Final Test</asp:ListItem>
                                    <asp:ListItem Value="edit_postflash">Post Flash</asp:ListItem>
                                    <asp:ListItem Value="edit_flp">FLP</asp:ListItem>
                                    <asp:ListItem Value="edit_jig">Jig and Fixture</asp:ListItem>
                                </asp:DropDownList>
                            </div>
                        </div>

                        <div class="filter-section">
                            <div id="divTableDatabase" runat="server" class="filter-group">
                                <label>Table</label>
                                <asp:DropDownList ID="ddlTableDatabase" runat="server" CssClass="form-select" AutoPostBack="true" Enabled="false" OnSelectedIndexChanged="ddlTable_SelectedIndexChanged">
                                    <asp:ListItem Value="">-- Select Table --</asp:ListItem>
                                </asp:DropDownList>
                            </div>
                        </div>

                        <div class="filter-section">
                            <div id="divLineName" runat="server" class="filter-group">
                                <label>Line</label>
                                <asp:DropDownList ID="ddlLineName" runat="server" CssClass="form-select" Enabled="false" AutoPostBack="true" OnSelectedIndexChanged="ddlLine_SelectedIndexChanged">
                                    <asp:ListItem Value="">-- Select Line --</asp:ListItem>
                                </asp:DropDownList>
                            </div>
                        </div>

                        <div class="filter-section">
                           <div id="divCavityID" runat="server" class="filter-group">
                                <label>Cavity</label>
                                <asp:DropDownList ID="ddlCavityID" runat="server" CssClass="form-select" Enabled="false" AutoPostBack="true">
                                    <asp:ListItem Value="">-- Select Cav --</asp:ListItem>
                                </asp:DropDownList>
                            </div>
                            

                            <div class="filter-group">
                                <asp:Button ID="btnNext" runat="server" Text="Next" CssClass="btn btn-primary" OnClick="btnNext_Click" />
                            </div>
                        </div>
                    </div>
                </asp:Panel>

                <!-- RESULT PANEL -->
                <asp:Panel ID="pnlGrid" runat="server" Visible="false">
                    <asp:Panel ID="pnlFilterInfo" runat="server" CssClass="filter-info-card">
                        <div class="filter-info-icon">
                            <i class="fas fa-filter"></i>
                        </div>
                        <div class="filter-info-content">
                            <div class="filter-info-title">Active Filter Selection</div>
                            <div class="filter-info-details">
                                <asp:Literal ID="litFilterInfo" runat="server"></asp:Literal>
                            </div>
                        </div>
                    </asp:Panel>

                    <div class="content-card">
                        <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 12px;">
                            <h3 class="content-card-title" style="margin-bottom: 0;"><i class="fas fa-table"></i>Parameter Data</h3>
                            <asp:Button ID="btnBack" runat="server" Text="Back to Filter" CssClass="btn btn-secondary" OnClick="btnBack_Click" />
                        </div>

                        <!-- Tabel hasil -->
                        <div class="gridview-container">
                            <asp:GridView ID="gvResult" runat="server"
                                CssClass="table table-striped table-bordered table-hover"
                                EmptyDataText="No Data Available."
                                AutoGenerateColumns="true"
                                DataKeyNames="No"
                                >

                                <Columns>
                                    <asp:TemplateField HeaderText="Actions">
                                        <ItemTemplate>
                                            <div class="action-buttons">
                                                <asp:Button ID="btnEdit" runat="server" Text="Edit" CommandName="Edit" CssClass="btn btn-warning btn-sm" />
                                                <asp:Button ID="btnDelete" runat="server" Text="Delete" CommandName="Delete" CssClass="btn btn-danger btn-sm" OnClientClick="return confirm('Are you sure you want to delete?');" />
                                            </div>
                                        </ItemTemplate>
                                        <EditItemTemplate>
                                            <div class="action-buttons">
                                                <asp:Button ID="btnUpdate" runat="server" Text="Update" CommandName="Update" CssClass="btn btn-success btn-sm" />
                                                <asp:Button ID="btnCancelEdit" runat="server" Text="Cancel" CommandName="Cancel" CssClass="btn btn-secondary btn-sm" />
                                            </div>
                                        </EditItemTemplate>
                                    </asp:TemplateField>
                                </Columns>

                            </asp:GridView>

                        </div>

                    </div>

                </asp:Panel>

            </div>
        </div>

        <div id="pdfOverlay" style="display:none;position:fixed;inset:0;background:rgba(0,0,0,.85);z-index:9999;padding:40px;">
            <div style="background:white;width:100%;height:100%;border-radius:8px;overflow:hidden;">
                <embed id="pdfFrame" src="" type="application/pdf" style="width:100%;height:100%;" />
            </div>
        </div>

    </form>
    <script>
        window.addEventListener('load', function () {
            var headerFrame = document.getElementById('headerFrame');
            if (headerFrame && headerFrame.contentWindow) {
                headerFrame.contentWindow.postMessage({ type: 'setHeaderInfo', title: 'Database Editor', icon: 'fas fa-database' }, '*');
            }
            updateTimeline();
        });

        function updateTimeline() {
            var pnlGrid = document.getElementById('<%= pnlGrid.ClientID %>');
            var step1Circle = document.getElementById('step1Circle');
            var step2Circle = document.getElementById('step2Circle');
            var step1Label = document.getElementById('step1Label');
            var step2Label = document.getElementById('step2Label');
            var stepLine = document.getElementById('stepLine');

            if (!step1Circle || !step2Circle || !step1Label || !step2Label || !stepLine) return;

            var isGridVisible = pnlGrid && pnlGrid.style.display !== 'none';

            if (isGridVisible) {
                step1Circle.className = 'step-circle inactive';
                step2Circle.className = 'step-circle active';
                step1Label.className = 'step-label';
                step2Label.className = 'step-label active';
                stepLine.className = 'step-line active';
            } else {
                step1Circle.className = 'step-circle active';
                step2Circle.className = 'step-circle inactive';
                step1Label.className = 'step-label active';
                step2Label.className = 'step-label';
                stepLine.className = 'step-line';
            }
        }

        var prm = Sys.WebForms.PageRequestManager.getInstance();
        if (prm) {
            prm.add_endRequest(function () {
                updateTimeline();
            });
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
