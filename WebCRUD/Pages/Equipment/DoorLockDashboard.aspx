<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="DoorLockDashboard.aspx.vb"
    Inherits="WebCRUD.DoorLockDashboard" ClientIDMode="Static" EnableEventValidation="false" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>Door Lock Monitor — Manufacturing Dashboard</title>

    <%-- Theme init BEFORE CSS loads to prevent FOUC --%>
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
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@300;400;500;600;700&family=Syne:wght@700;800&family=JetBrains+Mono:wght@400;500&display=swap" rel="stylesheet" />
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons/font/bootstrap-icons.css" />
    <link rel="stylesheet" href="../../Assets/css/mfg-theme.css" />

    <style>
        /* ════════════════════════════════════════════
           DLM · Door Lock Monitor · Page-specific CSS
        ════════════════════════════════════════════ */
        html, body { transition: background .25s, color .25s !important; font-family: var(--font); }
        .hw  { padding: 14px 14px 28px; }
        .sec { margin-bottom: 14px; }

        /* ── Theme toggle button ─────────────────── */
        .dlm-theme-btn {
            display: inline-flex; align-items: center; justify-content: center;
            width: 32px; height: 32px;
            background: var(--bg-surface2); border: 1px solid var(--border);
            border-radius: var(--r-sm); cursor: pointer; color: var(--tx-sec);
            font-size: 14px; transition: all .2s;
        }
        .dlm-theme-btn:hover {
            background: var(--accent); color: #0f172a;
            border-color: var(--accent); transform: rotate(20deg);
        }
        [data-theme="dark"] .dlm-theme-btn         { color: #f59e0b; }
        [data-theme="dark"] .dlm-theme-btn:hover    { background: #f59e0b; border-color: #f59e0b; color: #0f172a; }

        /* ── Refresh chip ────────────────────────── */
        .dlm-refresh-info {
            font-size: 11.5px; color: var(--tx-muted);
            display: inline-flex; align-items: center; gap: 5px;
            background: var(--bg-surface2); border: 1px solid var(--border);
            padding: 4px 11px; border-radius: 100px;
        }
        .dlm-refresh-info i { color: var(--accent); }

        /* ── Error box ───────────────────────────── */
        .dlm-error-box {
            background: rgba(239,68,68,.07); border: 1px solid rgba(239,68,68,.28);
            border-radius: var(--r-md); padding: 13px 18px; color: var(--danger);
            font-size: 13px; font-weight: 600;
            display: flex; align-items: flex-start; gap: 10px; margin-bottom: 14px;
        }
        .dlm-error-box i { font-size: 18px; flex-shrink: 0; margin-top: 1px; }

        /* ══ HERO ═══════════════════════════════════════════════ */
        .dlm-hero {
            background: var(--bg-dark-hdr);
            border-radius: var(--r-lg);
            padding: 22px 28px 20px;
            border: 1px solid rgba(0,212,170,.15);
            position: relative; overflow: hidden;
        }
        .dlm-hero::before {
            content: ''; position: absolute; inset: 0; pointer-events: none;
            background:
                radial-gradient(ellipse 55% 90% at 85% 50%, rgba(0,212,170,.07) 0%, transparent 70%),
                radial-gradient(ellipse 35% 60% at 10% 80%, rgba(0,151,255,.05) 0%, transparent 60%);
        }
        .dlm-hero-inner {
            display: flex; align-items: flex-start;
            justify-content: space-between; gap: 20px; flex-wrap: wrap;
        }
        .dlm-hero-left  { flex: 1; min-width: 220px; position: relative; z-index: 1; }
        .dlm-hero-stats { display: flex; gap: 10px; flex-wrap: wrap; position: relative; z-index: 1; }

        /* Stat pills */
        .h-stat {
            background: rgba(255,255,255,.05); border: 1px solid rgba(255,255,255,.09);
            border-radius: var(--r-md); padding: 12px 16px; text-align: center;
            min-width: 88px; backdrop-filter: blur(6px);
        }
        .h-stat-v { font-size: 22px; font-weight: 700; line-height: 1; font-family: var(--font-mono); }
        .h-stat-v.c1 { color: var(--accent); }
        .h-stat-v.c2 { color: var(--accent-2); }
        .h-stat-l  { font-size: 9.5px; color: #94a3b8; text-transform: uppercase; letter-spacing: .8px; margin-top: 3px; }

        /* Open stat pill — clickable warning chip */
        .dlm-open-stat {
            cursor: pointer;
            transition: border-color .2s, box-shadow .2s, transform .15s;
            position: relative;
        }
        .dlm-open-stat:hover { transform: translateY(-2px); }
        .dlm-open-stat:focus { outline: 2px solid var(--danger); outline-offset: 3px; }
        /* Has-open state — pulsing red border */
        .dlm-open-stat.has-open {
            border-color: rgba(239,68,68,.6) !important;
            animation: openStatPulse 2.5s ease-in-out infinite;
        }
        @keyframes openStatPulse {
            0%, 100% { box-shadow: 0 0 0 0   rgba(239,68,68,.35); }
            50%       { box-shadow: 0 0 0 6px rgba(239,68,68,.0);  }
        }
        /* Sub-label hint, only shown when open count > 0 */
        .dlm-open-hint {
            font-size: 8px; color: rgba(239,68,68,.75); margin-top: 3px;
            text-transform: uppercase; letter-spacing: .5px; display: none;
        }
        .dlm-open-stat.has-open .dlm-open-hint { display: block; }

        /* Hero typography */
        .hero-tag {
            font-size: 10px; font-weight: 700; letter-spacing: 2.5px;
            text-transform: uppercase; color: var(--accent);
            font-family: var(--font-mono); margin-bottom: 5px;
        }
        .hero-title {
            font-family: 'Syne', sans-serif; font-size: clamp(20px,3vw,30px);
            font-weight: 800; color: #fff; line-height: 1.1;
            margin-bottom: 6px; letter-spacing: -.5px;
        }
        .hero-title span {
            background: linear-gradient(90deg, var(--accent), var(--accent-2));
            -webkit-background-clip: text; -webkit-text-fill-color: transparent;
        }
        .hero-sub  { font-size: 12.5px; color: #64748b; line-height: 1.6; }
        .hero-live {
            display: inline-flex; align-items: center; gap: 6px; margin-top: 10px;
            background: rgba(0,212,170,.1); border: 1px solid rgba(0,212,170,.2);
            border-radius: 100px; padding: 3px 10px;
            font-size: 11px; font-weight: 600; color: var(--accent);
        }
        .hero-live::before {
            content: ''; width: 6px; height: 6px; border-radius: 50%;
            background: var(--accent); animation: dlmBlink 2s ease-in-out infinite;
        }

        /* ══ FILTER BAR ═════════════════════════════════════════ */
        .dlm-filter-bar {
            background: var(--bg-surface); border: 1px solid var(--border);
            border-radius: var(--r-md); padding: 10px 14px;
            box-shadow: var(--sh-sm);
            transition: background .25s, border .25s;
        }
        .dlm-filter-inner {
            display: flex; align-items: center; gap: 10px; flex-wrap: wrap;
        }
        .dlm-filter-label {
            font-size: 11px; font-weight: 700; color: var(--tx-muted);
            text-transform: uppercase; letter-spacing: .6px;
            white-space: nowrap; flex-shrink: 0;
            display: flex; align-items: center; gap: 5px;
        }
        .dlm-filter-label i { color: var(--accent); }
        .dlm-filter-sep { width: 1px; height: 20px; background: var(--border); flex-shrink: 0; }

        /* Search input */
        .dlm-search-wrap {
            display: flex; align-items: center; gap: 7px;
            background: var(--bg-surface2); border: 1px solid var(--border);
            border-radius: var(--r-sm); padding: 6px 10px;
            transition: border-color .2s, box-shadow .2s;
            flex: 1; min-width: 180px;
        }
        .dlm-search-wrap:focus-within {
            border-color: var(--accent); box-shadow: 0 0 0 3px rgba(0,212,170,.12);
        }
        .dlm-search-wrap i { color: var(--tx-muted); font-size: 13px; flex-shrink: 0; }
        .dlm-search-wrap input {
            border: none; outline: none; background: transparent;
            font-family: var(--font); font-size: 12.5px; color: var(--tx-pri); width: 100%;
        }
        .dlm-search-wrap input::placeholder { color: var(--tx-muted); }

        /* Select dropdowns */
        .dlm-select {
            background: var(--bg-surface2); border: 1px solid var(--border);
            border-radius: var(--r-sm); padding: 6px 30px 6px 10px;
            font-family: var(--font); font-size: 12.5px; color: var(--tx-pri);
            appearance: none; cursor: pointer; min-width: 150px;
            background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='12' height='12' viewBox='0 0 16 16'%3E%3Cpath fill='%2394a3b8' d='M7.247 11.14 2.451 5.658C1.885 5.013 2.345 4 3.204 4h9.592a1 1 0 0 1 .753 1.659l-4.796 5.48a1 1 0 0 1-1.506 0z'/%3E%3C/svg%3E");
            background-repeat: no-repeat; background-position: right 8px center;
            transition: border-color .2s, box-shadow .2s;
        }
        .dlm-select:focus { outline: none; border-color: var(--accent); box-shadow: 0 0 0 3px rgba(0,212,170,.12); }
        [data-theme="dark"] .dlm-select {
            background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='12' height='12' viewBox='0 0 16 16'%3E%3Cpath fill='%23475569' d='M7.247 11.14 2.451 5.658C1.885 5.013 2.345 4 3.204 4h9.592a1 1 0 0 1 .753 1.659l-4.796 5.48a1 1 0 0 1-1.506 0z'/%3E%3C/svg%3E");
        }

        /* Result count + Reset */
        .dlm-result-count { font-size: 11.5px; color: var(--tx-muted); flex-shrink: 0; display: none; }
        .dlm-clear-btn {
            display: none; align-items: center; gap: 4px;
            background: rgba(239,68,68,.08); border: 1px solid rgba(239,68,68,.25);
            border-radius: var(--r-sm); padding: 5px 10px;
            font-size: 12px; font-weight: 600; color: var(--danger);
            cursor: pointer; font-family: var(--font); transition: all .15s;
        }
        .dlm-clear-btn:hover   { background: rgba(239,68,68,.15); }
        .dlm-clear-btn.visible { display: inline-flex; }

        /* ══ LINE CARD GRID ═════════════════════════════════════ */
        .dlm-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
            gap: 14px;
        }
        .dlm-no-results {
            display: none; grid-column: 1/-1;
            text-align: center; padding: 48px 20px;
            color: var(--tx-muted); font-size: 14px;
        }
        .dlm-no-results i { font-size: 36px; display: block; margin-bottom: 10px; opacity: .4; }

        /* ══ LINE CARD ══════════════════════════════════════════ */
        .dlm-line-card {
            background: var(--bg-surface); border: 1px solid var(--border);
            border-radius: var(--r-md); box-shadow: var(--sh-sm);
            cursor: pointer; overflow: hidden;
            transition: transform .18s, box-shadow .18s, background .25s, border .25s;
        }
        .dlm-line-card:hover { transform: translateY(-3px); box-shadow: var(--sh-md); }
        .dlm-line-card:focus { outline: 2px solid var(--accent); outline-offset: 2px; }

        .dlm-line-ok     { border-top: 3px solid var(--success); }
        .dlm-line-danger {
            border-top: 3px solid var(--danger);
            background: color-mix(in srgb, var(--bg-surface) 96%, #ef4444 4%);
        }
        [data-theme="dark"] .dlm-line-danger {
            background: color-mix(in srgb, var(--bg-surface) 93%, #ef4444 7%);
        }

        .dlm-lc-hdr {
            display: flex; align-items: center; justify-content: space-between;
            padding: 13px 16px; border-bottom: 1px solid var(--border);
        }
        .dlm-lc-name {
            font-size: 14px; font-weight: 700; color: var(--tx-pri);
            display: flex; align-items: center; gap: 7px;
        }
        .dlm-lc-name i              { color: var(--accent); }
        .dlm-line-danger .dlm-lc-name i { color: var(--danger); }

        .dlm-badge {
            display: inline-flex; align-items: center; gap: 4px;
            padding: 3px 10px; border-radius: 100px;
            font-size: 10.5px; font-weight: 700; white-space: nowrap;
        }
        .dlm-badge-ok     { background: rgba(16,185,129,.12); color: var(--success); }
        .dlm-badge-danger {
            background: rgba(239,68,68,.12); color: var(--danger);
            animation: dlmBlink 1.5s ease-in-out infinite;
        }

        .dlm-lc-body  { padding: 12px 16px; }
        .dlm-lc-stats { display: flex; gap: 8px; margin-bottom: 12px; }
        .dlm-ls {
            flex: 1; text-align: center; background: var(--bg-surface2);
            border: 1px solid var(--border); border-radius: var(--r-sm); padding: 8px 4px;
        }
        .dlm-ls-v { font-size: 18px; font-weight: 700; font-family: var(--font-mono); color: var(--tx-pri); }
        .dlm-ls-l { font-size: 9px; color: var(--tx-muted); text-transform: uppercase; letter-spacing: .5px; margin-top: 2px; }
        .dlm-ls.dlm-ls-ok .dlm-ls-v { color: var(--success); }
        .dlm-ls.dlm-ls-ng .dlm-ls-v { color: var(--danger); }

        .dlm-pills { display: flex; flex-wrap: wrap; gap: 5px; margin-bottom: 10px; }
        .dlm-pill  {
            font-size: 10px; font-weight: 600; font-family: var(--font-mono);
            padding: 3px 7px; border-radius: 4px; white-space: nowrap; cursor: default;
        }
        .dlm-pill-closed { background: rgba(16,185,129,.1);  color: var(--success); border: 1px solid rgba(16,185,129,.2); }
        .dlm-pill-open   { background: rgba(239,68,68,.12);  color: var(--danger);  border: 1px solid rgba(239,68,68,.25); }
        .dlm-pill-more   { background: var(--bg-surface2);   color: var(--tx-muted); border: 1px solid var(--border); }

        .dlm-lc-footer {
            font-size: 11px; color: var(--tx-muted);
            display: flex; align-items: center; justify-content: flex-end; gap: 5px;
            border-top: 1px solid var(--border); padding-top: 9px; margin-top: 2px;
            transition: color .15s;
        }
        .dlm-line-card:hover .dlm-lc-footer { color: var(--accent); }

        /* Text decorators */
        .dlm-line-tag  {
            background: rgba(0,212,170,.1); color: var(--accent);
            padding: 2px 8px; border-radius: 4px;
            font-size: 11px; font-weight: 700; font-family: var(--font-mono);
        }
        .dlm-panel-id  { font-family: var(--font-mono); font-size: 12px; font-weight: 600; color: var(--tx-pri); }
        .dlm-time-cell { font-family: var(--font-mono); font-size: 11.5px; color: var(--tx-sec); }

        /* ══ MODAL (shared) ════════════════════════════════════ */
        .dlm-modal-overlay {
            display: none; position: fixed; inset: 0;
            background: rgba(0,0,0,.52); z-index: 2000;
            align-items: center; justify-content: center;
            backdrop-filter: blur(4px);
        }
        .dlm-modal-overlay.active { display: flex; }
        .dlm-modal {
            background: var(--bg-surface); border: 1px solid var(--border);
            border-radius: var(--r-lg); box-shadow: var(--sh-lg);
            width: min(93vw, 820px); max-height: 86vh;
            display: flex; flex-direction: column; overflow: hidden;
            animation: modalIn .22s ease;
        }
        @keyframes modalIn {
            from { transform: translateY(14px) scale(.97); opacity: 0; }
            to   { transform: translateY(0) scale(1);  opacity: 1; }
        }
        .dlm-modal-hdr {
            display: flex; align-items: center; justify-content: space-between;
            padding: 16px 20px; border-bottom: 1px solid var(--border);
            background: var(--bg-surface2);
        }
        .dlm-modal-title {
            font-size: 14.5px; font-weight: 700; color: var(--tx-pri);
            display: flex; align-items: center; gap: 8px;
        }
        .dlm-modal-title i  { color: var(--accent); }
        .dlm-modal-close {
            background: none; border: none; cursor: pointer;
            color: var(--tx-muted); font-size: 15px; padding: 5px 7px;
            border-radius: var(--r-sm); transition: color .15s, background .15s; line-height: 1;
        }
        .dlm-modal-close:hover { color: var(--danger); background: rgba(239,68,68,.08); }
        .dlm-modal-body { overflow-y: auto; flex: 1; padding: 16px 20px; }

        /* Summary bar inside modal */
        .dlm-modal-sumbar { display: flex; gap: 10px; flex-wrap: wrap; margin-bottom: 14px; }
        .dlm-ms-pill {
            display: inline-flex; align-items: center; gap: 5px;
            background: var(--bg-surface2); border: 1px solid var(--border);
            border-radius: var(--r-sm); padding: 6px 12px;
            font-size: 12px; font-weight: 600; color: var(--tx-pri);
        }
        .dlm-ms-pill i         { color: var(--accent); }
        .dlm-ms-pill.pill-ok i { color: var(--success); }
        .dlm-ms-pill.pill-ng i { color: var(--danger); }

        /* Modal table */
        .dlm-modal-tbl { width: 100%; border-collapse: collapse; font-size: 12.5px; }
        .dlm-modal-tbl thead th {
            background: var(--thead-bg); color: var(--tx-muted);
            font-size: 10px; font-weight: 700; text-transform: uppercase;
            letter-spacing: .05em; padding: 8px 12px;
            border-bottom: 2px solid var(--border);
            text-align: left; white-space: nowrap;
            position: sticky; top: 0; z-index: 1;
        }
        .dlm-modal-tbl tbody td {
            padding: 9px 12px; border-bottom: 1px solid var(--border);
            color: var(--tx-pri); vertical-align: middle;
        }
        .dlm-modal-tbl tbody tr:last-child td   { border-bottom: none; }
        .dlm-modal-tbl tbody tr:hover           { background: var(--row-hover); }
        .dlm-modal-tbl tbody tr:nth-child(odd)  { background: var(--stripe); }
        .dlm-modal-tbl tbody tr.row-open td     { background: rgba(239,68,68,.07) !important; }

        .dlm-status-open {
            display: inline-flex; align-items: center; gap: 5px;
            background: rgba(239,68,68,.12); color: var(--danger);
            padding: 3px 10px; border-radius: 100px; font-size: 11px; font-weight: 700;
        }
        .dlm-status-closed {
            display: inline-flex; align-items: center; gap: 5px;
            background: rgba(16,185,129,.1); color: var(--success);
            padding: 3px 10px; border-radius: 100px; font-size: 11px; font-weight: 700;
        }

        /* No data */
        .dlm-no-data {
            text-align: center; padding: 48px 20px;
            color: var(--tx-muted); font-size: 14px;
        }
        .dlm-no-data i { font-size: 36px; display: block; margin-bottom: 10px; opacity: .4; }

        /* Animations */
        @keyframes dlmBlink { 0%, 100% { opacity: 1; } 50% { opacity: .25; } }
        .dlm-blink { animation: dlmBlink 1.2s ease-in-out infinite; }

        /* Responsive */
        @media(max-width: 768px) {
            .dlm-filter-inner { flex-direction: column; align-items: stretch; }
            .dlm-select       { min-width: unset; width: 100%; }
            .dlm-filter-sep   { display: none; }
        }
        @media(max-width: 640px) {
            .dlm-grid       { grid-template-columns: 1fr; }
            .dlm-hero-inner { flex-direction: column; }
            .dlm-hero-stats { width: 100%; }
            .hw             { padding: 10px; }
        }
        @media(max-width: 480px) {
            .dlm-lc-stats { gap: 5px; }
            .dlm-ls-v     { font-size: 15px; }
            .h-stat       { min-width: 70px; padding: 10px; }
            .h-stat-v     { font-size: 18px; }
        }
    </style>
</head>
<body>
<form id="form1" runat="server">
    <asp:ScriptManager ID="ScriptManager1" runat="server" />
    <iframe src="../../Controls/header.aspx" class="header-frame" id="headerFrame"></iframe>

    <%-- ══════════════════════════════════════════════════════════
         UPDATE PANEL — all live content inside here
    ══════════════════════════════════════════════════════════ --%>
    <asp:UpdatePanel ID="upMain" runat="server" UpdateMode="Conditional">
        <ContentTemplate>

            <asp:Timer       ID="tmrRefresh" runat="server" Interval="1000" />
            <asp:HiddenField ID="hfLineData" runat="server" />

            <div class="hw">

                <%-- ── DB ERROR ────────────────────────────────────── --%>
                <asp:Panel ID="pnlError" runat="server" Visible="false">
                    <div class="dlm-error-box">
                        <i class="bi bi-exclamation-triangle-fill"></i>
                        <div>
                            <strong>Database Error</strong><br />
                            <asp:Literal ID="litErrMsg" runat="server" />
                        </div>
                    </div>
                </asp:Panel>

                <%-- ══ HERO ═══════════════════════════════════════════ --%>
                <div class="dlm-hero sec">
                    <div class="dlm-hero-inner">
                        <div class="dlm-hero-left">
                            <div class="hero-tag">IIOT — MANUFACTURING</div>
                            <div class="hero-title">Panel Lock <span>Status</span></div>
                            <div class="hero-sub">
                                Real-time monitoring of machine panel door lock status
                                across all production lines and stations.
                            </div>
                            <div class="hero-live">Live Dashboard 
                                <span class="dlm-refresh-info">
                                    <i class="bi bi-arrow-clockwise"></i>
                                    <asp:Literal ID="litLastRefresh" runat="server" Text="--:--:--" />
                                    &nbsp;·&nbsp;Auto 1s
                                </span>
                            </div>
                        </div>

                        <div class="dlm-hero-stats">
                            <%-- Lines --%>
                            <div class="h-stat">
                                <div class="h-stat-v c1">
                                    <asp:Literal ID="litStatLines" runat="server">0</asp:Literal>
                                </div>
                                <div class="h-stat-l">Lines</div>
                            </div>
                            <%-- Total panels --%>
                            <div class="h-stat">
                                <div class="h-stat-v c2">
                                    <asp:Literal ID="litStatPanels" runat="server">0</asp:Literal>
                                </div>
                                <div class="h-stat-l">Panels</div>
                            </div>
                            <%-- Closed --%>
                            <div class="h-stat">
                                <div class="h-stat-v" style="color:var(--success)">
                                    <asp:Literal ID="litStatClosed" runat="server">0</asp:Literal>
                                </div>
                                <div class="h-stat-l">Closed</div>
                            </div>
                            <%--
                                OPEN STAT — clickable pill.
                                JS adds .has-open when count > 0 (pulsing red border).
                                Clicking opens the Open Panels modal.
                            --%>
                            <div class="h-stat dlm-open-stat" id="openStatPill"
                                 onclick="showOpenPanelsModal()" tabindex="0"
                                 onkeypress="if(event.key==='Enter')showOpenPanelsModal()"
                                 title="Klik untuk melihat daftar panel yang terbuka">
                                <div class="h-stat-v" id="statOpenVal" style="color:var(--danger)">
                                    <asp:Literal ID="litStatOpen" runat="server">0</asp:Literal>
                                </div>
                                <div class="h-stat-l">
                                    Open
                                    <i class="bi bi-box-arrow-up-right"
                                       style="font-size:8px;vertical-align:middle;margin-left:2px;"></i>
                                </div>
                                <div class="dlm-open-hint">▲ Lihat detail</div>
                            </div>
                        </div>
                    </div>
                </div>

                <%-- ══ FILTER & SEARCH BAR ══════════════════════════ --%>
                <div class="dlm-filter-bar sec">
                    <div class="dlm-filter-inner">
                        <span class="dlm-filter-label">
                            <i class="bi bi-funnel-fill"></i> Filter
                        </span>
                        <div class="dlm-filter-sep"></div>

                        <%-- Full-text search --%>
                        <div class="dlm-search-wrap">
                            <i class="bi bi-search"></i>
                            <input type="text" id="dlmSearch"
                                   placeholder="Cari line, station, panel ID..."
                                   oninput="dlmApplyFilter()" />
                        </div>

                        <%-- Filter by Line — options populated by JS from hfLineData --%>
                        <select id="dlmFilterLine" class="dlm-select" onchange="dlmApplyFilter()">
                            <option value="">Semua Line</option>
                        </select>

                        <%-- Filter by open/closed status --%>
                        <select id="dlmFilterStatus" class="dlm-select" onchange="dlmApplyFilter()">
                            <option value="">Semua Status</option>
                            <option value="open">Ada Panel OPEN</option>
                            <option value="closed">Semua CLOSED</option>
                        </select>

                        <span class="dlm-result-count" id="dlmResultCount"></span>

                        <button type="button" class="dlm-clear-btn" id="dlmClearBtn"
                                onclick="dlmClearFilter()">
                            <i class="bi bi-x-circle"></i> Reset
                        </button>
                    </div>
                </div>

                <%-- ══ LINE CARD GRID ════════════════════════════════ --%>
                <div class="dlm-grid sec" id="dlmGrid">
                    <asp:Literal ID="litLineCards" runat="server" />
                    <div class="dlm-no-results" id="dlmNoResults">
                        <i class="bi bi-search"></i>
                        <p>Tidak ada line yang cocok dengan filter yang dipilih.</p>
                    </div>
                </div>

            </div><%-- /hw --%>
        </ContentTemplate>
        <Triggers>
            <asp:AsyncPostBackTrigger ControlID="tmrRefresh" EventName="Tick" />
        </Triggers>
    </asp:UpdatePanel>

    <%-- ══ MODAL 1 — Line Detail (station table) ═════════════════ --%>
    <div class="dlm-modal-overlay" id="detailModal">
        <div class="dlm-modal">
            <div class="dlm-modal-hdr">
                <div class="dlm-modal-title" id="detailModalTitle">
                    <i class="bi bi-grid-3x3-gap-fill"></i> Detail Line
                </div>
                <button type="button" class="dlm-modal-close" onclick="closeDetail()">
                    <i class="bi bi-x-lg"></i>
                </button>
            </div>
            <div class="dlm-modal-body" id="detailModalBody"></div>
        </div>
    </div>

    <%-- ══ MODAL 2 — Open Panels (clicked from hero Open stat) ══ --%>
    <div class="dlm-modal-overlay" id="openModal">
        <div class="dlm-modal">
            <div class="dlm-modal-hdr"
                 style="background:rgba(239,68,68,.07);border-bottom:1px solid rgba(239,68,68,.2);">
                <div class="dlm-modal-title" style="color:var(--danger);">
                    <i class="bi bi-unlock-fill dlm-blink"></i>
                    Panel Open Alert
                    <span id="openModalBadge"
                          style="background:var(--danger);color:#fff;
                                 padding:2px 9px;border-radius:100px;
                                 font-size:10.5px;font-weight:700;margin-left:4px;"></span>
                </div>
                <button type="button" class="dlm-modal-close" onclick="closeOpenModal()">
                    <i class="bi bi-x-lg"></i>
                </button>
            </div>
            <div class="dlm-modal-body" id="openModalBody"></div>
        </div>
    </div>

</form>
<script src="../../Assets/js/bootstrap.bundle.min.js"></script>
<!-- HEADER -->
<script>
    window.addEventListener('load', function () {
        var headerFrame = document.getElementById('headerFrame');
        if (headerFrame && headerFrame.contentWindow) {
            headerFrame.contentWindow.postMessage({ type: 'setHeaderInfo', title: 'Panel Lock Status', icon: 'bi bi-list-task' }, '*');
        }
    });
</script>
<script>
    /* ════════════════════════════════════════════════════════════════
       DLM — Door Lock Monitor · Client-side JavaScript
    ════════════════════════════════════════════════════════════════ */

    /* ── 1. THEME TOGGLE ──────────────────────────────────────── */
    var THEME_KEY = 'mfg-theme';

    /*
     * dlmApplyLocal(t)
     * ─────────────────
     * ONLY modifies the DOM + icon. Does NOT write localStorage, does NOT
     * broadcast, does NOT postMessage. Called by every listener so they
     * cannot trigger each other.
     *
     * Guard: returns immediately when data-theme already equals t.
     * This breaks any circular chain — even if a listener fires multiple
     * times with the same value, the DOM is only touched once.
     */
    function dlmApplyLocal(t) {
        var h = document.documentElement;
        if (h.getAttribute('data-theme') === t) return;   /* ← loop-breaker */

        h.setAttribute('data-theme', t);
        h.style.background = t === 'dark' ? '#0a0f1e' : '#f0f4f8';
        h.style.colorScheme = t === 'dark' ? 'dark' : 'light';

        var ico = document.getElementById('dlmThemeIcon');
        if (ico) ico.className = t === 'dark' ? 'bi bi-sun-fill' : 'bi bi-moon-fill';
    }

    /*
     * dlmApplyTheme(t)
     * ─────────────────
     * Called ONLY by the toggle button. Applies locally, persists to
     * localStorage, then notifies the iframe and other tabs.
     * Listeners NEVER call this function — they call dlmApplyLocal only,
     * so there is no re-broadcast path.
     */
    function dlmApplyTheme(t) {
        dlmApplyLocal(t);
        localStorage.setItem(THEME_KEY, t);

        /* Notify header iframe — one-way only */
        try {
            var f = document.getElementById('headerFrame');
            if (f && f.contentWindow)
                f.contentWindow.postMessage({ type: 'themeChange', theme: t }, '*');
        } catch (e) { }

        /* Notify other tabs via BroadcastChannel */
        try { new BroadcastChannel('mfg-theme-channel').postMessage({ theme: t }); } catch (e) { }
    }

    function dlmToggleTheme() {
        dlmApplyTheme((localStorage.getItem(THEME_KEY) || 'light') === 'dark' ? 'light' : 'dark');
    }

    /*
     * Listeners — all call dlmApplyLocal (never dlmApplyTheme).
     * This guarantees: receiving a signal never triggers another signal.
     */
    try {
        /* BroadcastChannel: other tabs toggled the theme */
        new BroadcastChannel('mfg-theme-channel').onmessage = function (e) {
            if (e.data && e.data.theme) dlmApplyLocal(e.data.theme);
        };
    } catch (e) { }

    /* storage event: another window wrote localStorage */
    window.addEventListener('storage', function (e) {
        if (e.key === THEME_KEY && e.newValue) dlmApplyLocal(e.newValue);
    });

    /* postMessage: header iframe or parent frame sent a theme change */
    window.addEventListener('message', function (e) {
        if (e.data && e.data.type === 'themeChange' && e.data.theme)
            dlmApplyLocal(e.data.theme);
    });

    /* Set correct icon on first paint */
    (function () {
        var ico = document.getElementById('dlmThemeIcon');
        if (ico) ico.className = (localStorage.getItem(THEME_KEY) || 'light') === 'dark'
            ? 'bi bi-sun-fill' : 'bi bi-moon-fill';
    })();


    /* ── 2. DATA STORE ────────────────────────────────────────── */
    var DLM = { lineData: {} };

    function dlmSyncData() {
        var hf = document.getElementById('hfLineData');
        if (!hf || !hf.value || hf.value === '{}') return;
        try { DLM.lineData = JSON.parse(hf.value); }
        catch (e) { DLM.lineData = {}; }
        dlmPopulateLineDropdown();
        dlmRefreshOpenStatStyle();
    }


    /* ── 3. HERO OPEN STAT — warning style ───────────────────── */
    function dlmRefreshOpenStatStyle() {
        var pill = document.getElementById('openStatPill');
        if (!pill) return;
        var el = document.getElementById('statOpenVal');
        var cnt = el ? parseInt(el.innerText || '0', 10) : 0;
        if (cnt > 0) pill.classList.add('has-open');
        else pill.classList.remove('has-open');
    }


    /* ── 4. FILTER BAR ────────────────────────────────────────── */

    /* Build Line <option> list from hfLineData keys */
    function dlmPopulateLineDropdown() {
        var sel = document.getElementById('dlmFilterLine');
        if (!sel) return;
        var saved = sel.value;            /* preserve current selection */
        while (sel.options.length > 1) sel.remove(1);

        Object.keys(DLM.lineData).sort().forEach(function (safeId) {
            var opt = document.createElement('option');
            opt.value = safeId;
            opt.text = DLM.lineData[safeId].line || safeId;
            if (safeId === saved) opt.selected = true;
            sel.add(opt);
        });
    }

    /* Main filter runner — called on every input/change */
    function dlmApplyFilter() {
        var search = (document.getElementById('dlmSearch').value || '').toLowerCase().trim();
        var lineVal = (document.getElementById('dlmFilterLine').value || '').toLowerCase();
        var statVal = (document.getElementById('dlmFilterStatus').value || '');
        var active = !!(search || lineVal || statVal);

        var cards = document.querySelectorAll('#dlmGrid .dlm-line-card');
        var shown = 0;

        cards.forEach(function (card) {
            var dLine = (card.dataset.line || '').toLowerCase();
            var dSafeId = (card.dataset.safeid || '').toLowerCase();
            var dHasOpen = card.dataset.hasopen === '1';
            var dSearch = (card.dataset.search || '').toLowerCase();

            var okLine = !lineVal || dSafeId === lineVal || dLine === lineVal;
            var okStatus = !statVal
                || (statVal === 'open' && dHasOpen)
                || (statVal === 'closed' && !dHasOpen);
            var okSearch = !search || dSearch.indexOf(search) >= 0;

            var show = okLine && okStatus && okSearch;
            card.style.display = show ? '' : 'none';
            if (show) shown++;
        });

        /* No-results placeholder */
        var noRes = document.getElementById('dlmNoResults');
        if (noRes) noRes.style.display = (shown === 0 && cards.length > 0) ? 'block' : 'none';

        /* Count label */
        var countEl = document.getElementById('dlmResultCount');
        if (countEl) {
            countEl.textContent = shown + ' / ' + cards.length + ' line';
            countEl.style.display = active ? 'inline' : 'none';
        }

        /* Reset button */
        var clearBtn = document.getElementById('dlmClearBtn');
        if (clearBtn) {
            if (active) clearBtn.classList.add('visible');
            else clearBtn.classList.remove('visible');
        }
    }

    function dlmClearFilter() {
        document.getElementById('dlmSearch').value = '';
        document.getElementById('dlmFilterLine').value = '';
        document.getElementById('dlmFilterStatus').value = '';
        dlmApplyFilter();
    }


    /* ── 5. MODAL — Line Detail ──────────────────────────────── */
    function showDetail(safeId) {
        dlmSyncData();
        var entry = DLM.lineData[safeId];
        if (!entry) return;

        var lineName = entry.line || safeId;
        var panels = entry.panels || [];
        var openCnt = panels.filter(function (p) { return p.status === 1; }).length;
        var closedCnt = panels.length - openCnt;

        document.getElementById('detailModalTitle').innerHTML =
            '<i class="bi bi-grid-3x3-gap-fill"></i> ' + escHtml(lineName) +
            '<span style="color:var(--tx-muted);font-weight:400;font-size:13px;"> — Station Detail</span>';

        var html = '<div class="dlm-modal-sumbar">';
        html += '<span class="dlm-ms-pill"><i class="bi bi-layers"></i> ' + panels.length + ' Panel</span>';
        html += '<span class="dlm-ms-pill pill-ok"><i class="bi bi-lock-fill"></i> ' + closedCnt + ' Closed</span>';
        html += '<span class="dlm-ms-pill pill-ng"><i class="bi bi-unlock-fill"></i> ' + openCnt + ' Open</span>';
        html += '</div>';

        if (panels.length === 0) {
            html += '<div class="dlm-no-data"><i class="bi bi-inbox"></i><p>Tidak ada panel.</p></div>';
        } else {
            html += '<div style="overflow-x:auto"><table class="dlm-modal-tbl"><thead><tr>';
            html += '<th><i class="bi bi-layers"></i> Station</th>';
            html += '<th><i class="bi bi-cpu"></i> Panel ID</th>';
            html += '<th><i class="bi bi-toggle-on"></i> Status</th>';
            html += '<th><i class="bi bi-unlock"></i> Last Opened</th>';
            html += '<th><i class="bi bi-lock"></i> Last Closed</th>';
            html += '</tr></thead><tbody>';

            panels.forEach(function (p) {
                var isOpen = p.status === 1;
                html += '<tr' + (isOpen ? ' class="row-open"' : '') + '>';
                html += '<td>' + escHtml(p.station) + '</td>';
                html += '<td><span class="dlm-panel-id">' + escHtml(p.panel_id) + '</span></td>';
                html += '<td>' + (isOpen
                    ? '<span class="dlm-status-open"><i class="bi bi-unlock-fill"></i> OPEN</span>'
                    : '<span class="dlm-status-closed"><i class="bi bi-lock-fill"></i> CLOSED</span>') + '</td>';
                html += '<td class="dlm-time-cell">' + escHtml(p.opened) + '</td>';
                html += '<td class="dlm-time-cell">' + escHtml(p.closed) + '</td>';
                html += '</tr>';
            });
            html += '</tbody></table></div>';
        }

        document.getElementById('detailModalBody').innerHTML = html;
        dlmOpenModal('detailModal');
    }
    function closeDetail() { dlmCloseModal('detailModal'); }


    /* ── 6. MODAL — Open Panels (hero stat click) ────────────── */
    function showOpenPanelsModal() {
        dlmSyncData();

        /* Collect all OPEN panels across all lines */
        var list = [];
        Object.keys(DLM.lineData).forEach(function (safeId) {
            var entry = DLM.lineData[safeId];
            (entry.panels || []).forEach(function (p) {
                if (p.status === 1) {
                    list.push({
                        line: entry.line || safeId,
                        station: p.station,
                        panel_id: p.panel_id,
                        opened: p.opened
                    });
                }
            });
        });

        /* Badge count */
        var badge = document.getElementById('openModalBadge');
        if (badge) badge.textContent = list.length + ' Panel';

        var html = '';
        if (list.length === 0) {
            html = '<div class="dlm-no-data">'
                + '<i class="bi bi-check-circle" style="color:var(--success);opacity:1;font-size:42px;"></i>'
                + '<p style="color:var(--success);font-weight:600;margin-top:6px;">'
                + 'Semua panel dalam kondisi CLOSED.</p></div>';
        } else {
            html += '<div class="dlm-modal-sumbar">'
                + '<span class="dlm-ms-pill pill-ng">'
                + '<i class="bi bi-unlock-fill"></i> ' + list.length + ' Panel Open</span></div>';

            html += '<div style="overflow-x:auto"><table class="dlm-modal-tbl"><thead><tr>';
            html += '<th><i class="bi bi-diagram-3"></i> Line</th>';
            html += '<th><i class="bi bi-layers"></i> Station</th>';
            html += '<th><i class="bi bi-cpu"></i> Panel ID</th>';
            html += '<th><i class="bi bi-clock-history"></i> Last Opened</th>';
            html += '</tr></thead><tbody>';

            list.forEach(function (p) {
                html += '<tr class="row-open">';
                html += '<td><span class="dlm-line-tag">' + escHtml(p.line) + '</span></td>';
                html += '<td>' + escHtml(p.station) + '</td>';
                html += '<td><span class="dlm-panel-id">' + escHtml(p.panel_id) + '</span></td>';
                html += '<td class="dlm-time-cell">' + escHtml(p.opened) + '</td>';
                html += '</tr>';
            });
            html += '</tbody></table></div>';
        }

        document.getElementById('openModalBody').innerHTML = html;
        dlmOpenModal('openModal');
    }
    function closeOpenModal() { dlmCloseModal('openModal'); }


    /* ── 7. MODAL HELPERS ────────────────────────────────────── */
    function dlmOpenModal(id) {
        document.getElementById(id).classList.add('active');
        document.body.style.overflow = 'hidden';
    }
    function dlmCloseModal(id) {
        document.getElementById(id).classList.remove('active');
        if (!document.querySelector('.dlm-modal-overlay.active'))
            document.body.style.overflow = '';
    }

    /* Click backdrop to close */
    document.querySelectorAll('.dlm-modal-overlay').forEach(function (el) {
        el.addEventListener('click', function (e) {
            if (e.target === this) dlmCloseModal(this.id);
        });
    });

    /* ESC to close */
    document.addEventListener('keydown', function (e) {
        if (e.key !== 'Escape') return;
        document.querySelectorAll('.dlm-modal-overlay.active').forEach(function (el) {
            dlmCloseModal(el.id);
        });
    });


    /* ── 8. HTML ESCAPE ──────────────────────────────────────── */
    function escHtml(s) {
        if (s == null) return '-';
        return String(s)
            .replace(/&/g, '&amp;').replace(/</g, '&lt;')
            .replace(/>/g, '&gt;').replace(/"/g, '&quot;');
    }


    /* ── 9. UPDATEPANEL LIFECYCLE ────────────────────────────── */
    if (typeof Sys !== 'undefined') {
        Sys.WebForms.PageRequestManager.getInstance().add_endRequest(function () {
            dlmSyncData();
            dlmApplyFilter();   /* keep filter active after auto-refresh */
        });
    }

    /* First run */
    dlmSyncData();
    dlmApplyFilter();
</script>
</body>
</html>
