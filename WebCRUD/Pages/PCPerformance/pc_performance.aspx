<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="pc_performance.aspx.vb" Inherits="WebCRUD.pc_performance" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>PC Performance Dashboard</title>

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
        <iframe src="../../Controls/header.aspx" class="header-frame" id="headerFrame">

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

        <!-- MFG TOP BAR -->
        <div class="mfg-topbar" style="padding:12px 12px 0;">
            <div class="breadcrumb-card">
                <div class="breadcrumb-wrapper">
                    <nav aria-label="breadcrumb">
                        <ol class="breadcrumb">
                            <li class="breadcrumb-item"><a href="../Home/home.aspx"><i class="bi bi-house-fill"></i> Home</a></li>
                            <li class="breadcrumb-item active" aria-current="page">PC Performance</li>
                        </ol>
                    </nav>
                </div>
                <div class="breadcrumb-actions">
                    <button type="button" class="btn btn-secondary btn-sm" onclick="location.reload()">
                        <i class="bi bi-arrow-clockwise"></i> Refresh
                    </button>
                            <i class="bi bi-moon-fill" style="font-size:14px;color:var(--tx-sec);"></i>
                        </div>
                </div>
            </div>
        </div>
</iframe>

        
        <div class="container py-3">
            <div id="cardsGrid" class="row g-3 row-cols-1 row-cols-sm-2 row-cols-lg-3 row-cols-xl-4">
                <asp:Repeater ID="rptCards" runat="server">
                    <ItemTemplate>
                        <div class="col" data-key="<%# Eval("CardKey") %>">
                            <div class="card card-soft p-4">
                                <div class="card-head">
                                    <h6 class="title-text"><%# Eval("Line") %> - <%# Eval("Station") %></h6>
                                    <button type="button" class="btn btn-sm btn-pill btn-green"
                                            data-for="<%# Eval("CardId") %>" onclick="toggleCard(this)">Details</button>
                                </div>

                                <div id="<%# Eval("CardId") %>" class="mt-3">
                                    <div class="front">
                                        <!-- CPU -->
                                        <div class="metric-block">
                                            <div class="d-flex justify-content-between">
                                                <span class="metric-label">CPU Usage</span>
                                                <span class="metric-value" data-bind="cpuText">
                                                    <%# Eval("CpuUsageText") %>
                                                </span>
                                            </div>
                                            <div class="progress">
                                                <div class="progress-bar <%# Eval("CpuColorClass") %>"
                                                     data-bind="cpuBar"
                                                     role="progressbar"
                                                     style='width:<%# Eval("CpuLimitPercent") %>%;'></div>
                                            </div>
                                        </div>

                                        <!-- RAM -->
                                        <div class="metric-block">
                                            <div class="d-flex justify-content-between">
                                                <span class="metric-label">
                                                    RAM Usage <span data-bind="ramCount"><%# Eval("RamCountText") %></span>
                                                </span>
                                                <span class="metric-value" data-bind="ramText">
                                                    <%# Eval("RamUsageText") %>
                                                </span>
                                            </div>
                                            <div class="progress">
                                                <div class="progress-bar <%# Eval("RamColorClass") %>"
                                                     data-bind="ramBar"
                                                     role="progressbar"
                                                     style='width:<%# Eval("RamLimitPercent") %>%;'></div>
                                            </div>
                                        </div>

                                        <!-- Disk -->
                                        <div class="metric-block">
                                            <div class="d-flex justify-content-between">
                                                <span class="metric-label">
                                                    Disk Usage <span data-bind="diskCount"><%# Eval("DiskCountText") %></span>
                                                </span>
                                                <span class="metric-value" data-bind="diskText">
                                                    <%# Eval("DiskUsageText") %>
                                                </span>
                                            </div>
                                            <div class="progress">
                                                <div class="progress-bar <%# Eval("DiskColorClass") %>"
                                                     data-bind="diskBar"
                                                     role="progressbar"
                                                     style='width:<%# Eval("DiskLimitPercent") %>%;'></div>
                                            </div>
                                        </div>

                                        <!-- Temperature -->
                                        <div class="metric-block">
                                            <div class="d-flex justify-content-between align-items-center mb-1">
                                                <span class="metric-label">Temperature</span>
                                                <span class="metric-value" data-bind="tempText"><%# Eval("TempText") %></span>
                                            </div>
                                            <div class="progress">
                                                <div class="progress-bar <%# Eval("TempColorClass") %>"
                                                     role="progressbar"
                                                     data-bind="tempBar"
                                                     style='width:<%# Eval("TempPercent") %>%;'></div>
                                            </div>
                                        </div>
                                    </div>

                                    <div class="back d-none">
                                        <div class="mt-1">
                                            <p class="mb-2 fw-semibold">
                                                IP Address : <span class="fw-normal" data-bind="ip"><%# Eval("IPAddress") %></span>
                                            </p>
                                            <p class="mb-0 fw-semibold">
                                                Hostname : <span class="fw-normal" data-bind="host"><%# Eval("Hostname") %></span>
                                            </p>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>
            </div>
        </div>

        <script>
            function toggleCard(btn) {
                const cardId = btn.getAttribute('data-for');
                const wrap = document.getElementById(cardId);
                if (!wrap) return;
                const front = wrap.querySelector('.front');
                const back = wrap.querySelector('.back');
                const frontShown = !front.classList.contains('d-none');
                if (frontShown) {
                    front.classList.add('d-none'); back.classList.remove('d-none');
                    btn.textContent = 'Back'; btn.classList.remove('btn-green'); btn.classList.add('btn-pink');
                } else {
                    back.classList.add('d-none'); front.classList.remove('d-none');
                    btn.textContent = 'Details'; btn.classList.remove('btn-pink'); btn.classList.add('btn-green');
                }
            }

            // ======= REALTIME (polling) =======
            let refreshBusy = false;
            function refreshData() {
                if (refreshBusy) return;
                refreshBusy = true;
                PageMethods.FetchDashboardData(
                    function (data) { applyData(data); refreshBusy = false; },
                    function (err) { console.error('FetchDashboardData error:', err); refreshBusy = false; }
                );
            }

            function applyData(list) {
                const grid = document.getElementById('cardsGrid');
                const map = {}; list.forEach(item => map[item.Key] = item);

                grid.querySelectorAll('.col[data-key]').forEach(col => {
                    const key = col.getAttribute('data-key');
                    const item = map[key]; if (!item) return;
                    const wrap = col.querySelector('#' + item.CardId); if (!wrap) return;

                    // CPU
                    setText(wrap, '[data-bind="cpuText"]', `${clamp(item.CPUPercent)}%`); // (Limit ${clamp(item.LimitCPU)}%)
                    setWidth(wrap, '[data-bind="cpuBar"]', item.CpuLimitPercent);
                    setBarColor(wrap, '[data-bind="cpuBar"]', item.CpuColorClass);

                    // RAM
                    setText(wrap, '[data-bind="ramCount"]', `${item.CurrentRAM}/${item.MaxRAM}`);
                    setText(wrap, '[data-bind="ramText"]', `${clamp(item.RAMPercent)}%`);
                    setWidth(wrap, '[data-bind="ramBar"]', item.RamLimitPercent);
                    setBarColor(wrap, '[data-bind="ramBar"]', item.RamColorClass);

                    // Disk
                    setText(wrap, '[data-bind="diskCount"]', `${item.CurrentDisk}/${item.MaxDisk}`);
                    setText(wrap, '[data-bind="diskText"]', `${clamp(item.DiskPercent)}%`);
                    setWidth(wrap, '[data-bind="diskBar"]', item.DiskLimitPercent);
                    setBarColor(wrap, '[data-bind="diskBar"]', item.DiskColorClass);

                    // Temperature
                    setText(wrap, '[data-bind="tempText"]',
                        `${Number(item.Temperature || 0).toFixed(1)} C`);
                    setWidth(wrap, '[data-bind="tempBar"]', item.TempPercent);
                    setBarColor(wrap, '[data-bind="tempBar"]', item.TempColorClass);
                });

                // (opsional) tambah card baru jika ada data baru
                list.forEach(item => {
                    const exists = grid.querySelector('.col[data-key="' + item.Key + '"]');
                    if (!exists) {
                        const html = buildCardHtml(item);
                        const temp = document.createElement('div'); temp.innerHTML = html.trim();
                        grid.appendChild(temp.firstChild);
                    }
                });
            }

            function setText(wrap, selector, text) {
                const el = wrap.querySelector(selector);
                if (el) el.textContent = text;
            }
            function setWidth(wrap, selector, percent) {
                const el = wrap.querySelector(selector); if (!el) return;
                el.style.transition = 'width .35s ease';
                el.style.width = clamp(percent) + '%';
            }
            function setBarColor(wrap, selector, cls) {
                const el = wrap.querySelector(selector); if (!el) return;
                el.classList.remove('bar-green', 'bar-yellow', 'bar-red');
                if (cls) el.classList.add(cls);
            }
            function clamp(p) {
                p = Number(p || 0);
                if (p < 0) p = 0; if (p > 100) p = 100;
                return Math.round(p);
            }

            // Card HTML builder (kalau ada baris baru di DB)
            function buildCardHtml(item) {
                const keyAttr = ' data-key="' + item.Key + '" ';
                return `
                    <div class="col"${keyAttr}>
                      <div class="card card-soft p-3">
                        <div class="card-head">
                          <h6 class="title-text">${item.Line} - ${item.Station}</h6>
                          <button type="button" class="btn btn-sm btn-pill btn-green" data-for="${item.CardId}" onclick="toggleCard(this)">Details</button>
                        </div>
                        <div id="${item.CardId}" class="mt-3">
                          <div class="front">
                            <div class="metric-block">
                              <div class="d-flex justify-content-between">
                                <span class="metric-label">CPU Usage</span>
                                <span class="metric-value" data-bind="cpuText">${clamp(item.CPUPercent)}%</span>
                              </div>
                              <div class="progress"><div class="progress-bar ${item.CpuColorClass}" data-bind="cpuBar" style="width:${clamp(item.CpuLimitPercent)}%;"></div></div>
                            </div>
                            <div class="metric-block">
                              <div class="d-flex justify-content-between">
                                <span class="metric-label">RAM Usage <span data-bind="ramCount">${item.CurrentRAM}/${item.MaxRAM}</span></span>
                                <span class="metric-value" data-bind="ramText">${clamp(item.RAMPercent)}%</span>
                              </div>
                              <div class="progress"><div class="progress-bar ${item.RamColorClass}" data-bind="ramBar" style="width:${clamp(item.RamLimitPercent)}%;"></div></div>
                            </div>
                            <div class="metric-block">
                              <div class="d-flex justify-content-between">
                                <span class="metric-label">Disk Usage <span data-bind="diskCount">${item.CurrentDisk}/${item.MaxDisk}</span></span>
                                <span class="metric-value" data-bind="diskText">${clamp(item.DiskPercent)}%</span>
                              </div>
                              <div class="progress"><div class="progress-bar ${item.DiskColorClass}" data-bind="diskBar" style="width:${clamp(item.DiskLimitPercent)}%;"></div></div>
                            </div>
                            <div class="mt-3">
                              <div class="d-flex justify-content-between align-items-center mb-1">
                                <span class="metric-label">Temperature</span>
                                <span class="metric-value" data-bind="tempText">${Number(item.Temperature || 0).toFixed(1)} C</span>
                              </div>
                              <div class="progress"><div class="progress-bar ${item.TempColorClass}" data-bind="tempBar" style="width:${clamp(item.TempPercent)}%;"></div></div>
                            </div>
                          </div>
                          <div class="back d-none">
                            <div class="mt-1">
                              <p class="mb-2 fw-semibold">IP Address : <span class="fw-normal" data-bind="ip">${item.IPAddress || ''}</span></p>
                              <p class="mb-0 fw-semibold">Hostname : <span class="fw-normal" data-bind="host">${item.Hostname || ''}</span></p>
                            </div>
                          </div>
                        </div>
                      </div>
                    </div>
                `;
            }

            document.addEventListener('DOMContentLoaded', function () {
                refreshData(); // load pertama
                setInterval(refreshData, 3000); // refresh for 3 sec
            });
        </script>

            <div id="pdfOverlay" style="display:none;position:fixed;inset:0;background:rgba(0,0,0,.85);z-index:9999;padding:40px;">
            <div style="background:white;width:100%;height:100%;border-radius:8px;overflow:hidden;">
                <embed id="pdfFrame" src="" type="application/pdf" style="width:100%;height:100%;">
            </div>
        </div>

    </form>
    <script>
        window.addEventListener('load', function () {
            var headerFrame = document.getElementById('headerFrame');
            if (headerFrame && headerFrame.contentWindow) {
                headerFrame.contentWindow.postMessage({ type: 'setHeaderInfo', title: 'PC Performance', icon: 'fas fa-display' }, '*');
            }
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
