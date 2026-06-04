<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="jiglistop.aspx.vb" Inherits="WebCRUD.jiglistop" %>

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
                                <li class="breadcrumb-item active" aria-current="page">Jig Dashboard PRD</li>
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
                                            <li><span class="badge-info"> 1 </span> If jig <strong>broken</strong>, Click <strong>Check Out</strong> and scan <strong>Jig ID</strong></li>
                                            <li><span class="badge-info"> 2 </span> Give the broken jig to <strong>Maintenance Technician</strong> to repair</li>
                                            <li><span class="badge-info"> 3 </span> If jig already <strong>repaired</strong>, Click <strong>Check In</strong> and scan <strong>Jig ID</strong></li>
                                            <li><span class="badge-info"> 4 </span> Jig can be use again</li>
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
                </div>

                <!-- CHECK IN -->
                <asp:Panel ID="pnlCheckIn" runat="server" UpdateMode="Conditional">
                    <div class="content-card">
                        <h3 class="content-card-title">
                            <i class="fas fa-screwdriver-wrench"></i> Check In - After Repair
                        </h3>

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
                            <i class="fas fa-screwdriver-wrench"></i> Check Out - Jig Broken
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

            </div>
        </div>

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
                headerFrame.contentWindow.postMessage({ type: 'setHeaderInfo', title: 'Jig Dashboard PRD', icon: 'fas fa-screwdriver' }, '*');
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

                if (!checkin || !checkout) return;

                checkin.classList.toggle("active", step === "checkin");
                checkout.classList.toggle("active", step === "checkout");

                checkin.classList.toggle("inactive", step !== "checkin");
                checkout.classList.toggle("inactive", step !== "checkout");
            }

            function bind() {
                const checkin = document.getElementById("<%= btnStepCheckIn.ClientID %>");
                const checkout = document.getElementById("<%= btnStepCheckOut.ClientID %>");

                if (checkin && !checkin.dataset.bound) {
                    checkin.addEventListener("click", () => sessionStorage.setItem(KEY, "checkin"));
                    checkin.dataset.bound = "1";
                }
                if (checkout && !checkout.dataset.bound) {
                    checkout.addEventListener("click", () => sessionStorage.setItem(KEY, "checkout"));
                    bcheckoutom.dataset.bound = "1";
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
