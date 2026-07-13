<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="Dashboard.aspx.vb" Inherits="WebCRUD.Dashboard" %>

<!DOCTYPE html>
<html lang="en" id="htmlRoot">
<head runat="server">
    <%-- ANTI-FLASH: apply mfg-theme before any render --%>
    <script>
        (function () {
            var t = localStorage.getItem('mfg-theme') || 'dark';
            var h = document.documentElement;
            h.setAttribute('data-theme', t);
            document.documentElement.style.background = t === 'dark' ? '#0b1120' : '#f0f4f8';
        })();
    </script>
    <meta charset="UTF-8"/>
    <meta name="viewport" content="width=device-width,initial-scale=1.0"/>
    <title>DRIVE OEE Dashboard</title>
    <link rel="preconnect" href="https://fonts.googleapis.com"/>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet"/>
    <link href="~/Assets/css/site.css" rel="stylesheet"/>
    <style>
        /* Global filter bar tweaks */
        .range-filter { display:flex; align-items:center; gap:6px; }
        .range-filter label { font-size:10px; font-weight:600; color:var(--t3); text-transform:uppercase; letter-spacing:.4px; white-space:nowrap; }
        .filter-ddl { padding:5px 10px; border:1px solid var(--b2); border-radius:var(--r-sm); background:var(--s2); color:var(--t1); font-size:12px; font-family:var(--ff); cursor:pointer; outline:none; min-width:80px; }
        .filter-ddl-yr { min-width:68px; }
        .filter-ddl:focus { border-color:var(--accent); }
        .range-arrow { font-size:12px; color:var(--t3); padding:0 2px; }
        .header-frame{width:100%;border:none;display:block;margin:0;padding:0;vertical-align:top;line-height:0;height:75px;}

    </style>
    <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.1/dist/chart.umd.min.js"></script>
</head>
<body>
    <iframe src="../../Controls/header.aspx" class="header-frame" id="headerFrame"></iframe>
<div class="loading-bar" style="visibility:hidden" id="loadBar"></div>

<!-- ═══════════════════ LAYOUT ═══════════════════ -->
<div class="layout">

    <!-- MAIN -->
    <main class="main">
    <form id="frmMain" runat="server">

        <!-- ═══════════════════ TOPBAR ═══════════════════ -->
        <div class="topbar">
            <div class="tb-left">
                <div class="subnav-item on" onclick="showPage('overview', this)">
                    <span class="sb-icon">📊</span> OEE Overview
                </div>

                <div class="subnav-item" onclick="showPage('station', this)">
                    <span class="sb-icon">🏭</span> Station Detail
                </div>

                <div class="subnav-item" onclick="showPage('andon', this)">
                    <span class="sb-icon">⚡</span> Andon Monitor
                </div>

                <div class="subnav-item" onclick="showPage('issue', this)">
                    <span class="sb-icon">🔍</span> Issue Analysis
                </div>

                <div class="subnav-item" onclick="showPage('matrix', this)">
                    <span class="sb-icon">📋</span> Issue Matrix
                </div>

                <div class="subnav-item" onclick="showPage('incident', this)">
                    <span class="sb-icon">🚨</span> Top Incidents
                </div>
            </div>
            <div class="tb-right">

                <!-- Dashboard / Upload nav -->
                <nav class="tb-nav">
                    <a href="Dashboard.aspx" class="on">Dashboard</a>
                    <a href="Upload.aspx" runat="server" id="navUpload">Upload</a>
                    <a href="MTM.aspx" runat="server" id="navMTM">MTM</a>
                </nav>


                <div class="tb-sep"></div>
            </div>
        </div>

        <!-- ═══════════════════ GLOBAL FILTER (shared across all pages) ═══════════════════ -->
        <div class="top-subnav" style="margin-top:4px">
            <div class="tb-left">
                <!-- ── Line filter ── -->
                <div class="filter-group">
                    <span class="filter-label">Line</span>
                    <asp:DropDownList ID="ddlLine" runat="server" AutoPostBack="true" OnSelectedIndexChanged="LineChanged" CssClass="filter-select"/>
                </div>

                <div class="filter-group" id="stationFilterWrap">
                    <span class="filter-label">Station</span>
                    <asp:DropDownList ID="ddlStation" runat="server" AutoPostBack="true" OnSelectedIndexChanged="FilterChanged" CssClass="filter-select"/>
                </div>

                <div class="tb-sep"></div>

                <!-- ── From ── -->
                <div class="filter-group">
                    <span class="filter-label">From</span>
                    <asp:DropDownList ID="ddlWkFrom" runat="server" AutoPostBack="true" OnSelectedIndexChanged="FilterChanged" CssClass="filter-select"/>
                    <asp:DropDownList ID="ddlYrFrom" runat="server" AutoPostBack="true" OnSelectedIndexChanged="FilterChanged" CssClass="filter-select filter-ddl-yr"/>
                </div>

                <span class="range-arrow">→</span>

                <!-- ── To ── -->
                <div class="filter-group">
                    <span class="filter-label">To</span>
                    <asp:DropDownList ID="ddlWkTo" runat="server" AutoPostBack="true" OnSelectedIndexChanged="FilterChanged" CssClass="filter-select"/>
                    <asp:DropDownList ID="ddlYrTo" runat="server" AutoPostBack="true" OnSelectedIndexChanged="FilterChanged" CssClass="filter-select filter-ddl-yr"/>
                </div>

                <div class="tb-sep"></div>
                <div class="btn-refresh ml-auto" onclick="refreshDash()">↻ Refresh</div>
            </div>
            <div class="tb-right"></div>
        </div>

        <!-- Hidden data fields -->
        <asp:HiddenField ID="hfActivePage" runat="server" Value="overview"/>
        <asp:HiddenField ID="hfOEE"        runat="server"/>
        <asp:HiddenField ID="hfOEETrend"   runat="server"/>
        <asp:HiddenField ID="hfLineSumm"   runat="server"/>
        <asp:HiddenField ID="hfAndonLine"  runat="server"/>
        <asp:HiddenField ID="hfAndonIssue" runat="server"/>
        <asp:HiddenField ID="hfAndonDaily" runat="server"/>
        <asp:HiddenField ID="hfAndonShift" runat="server"/>
        <asp:HiddenField ID="hfAndonILW"   runat="server"/>
        <asp:HiddenField ID="hfMTTR"       runat="server"/>
        <asp:HiddenField ID="hfIncidents"  runat="server"/>
        <asp:HiddenField ID="hfKPIs"       runat="server"/>
        <asp:HiddenField ID="hfMeta"       runat="server"/>

        <!-- ══ PAGE: OVERVIEW ══════════════════════════ -->
        <div class="page" id="pg-overview">
            <!-- KPI CARDS -->
            <div class="kpi-grid" id="kpiGrid"></div>

            <!-- OEE by Line (trend per week) + OEE Components -->
            <div class="g21">
                <div class="card">
                    <div class="card-header">
                        <div>
                            <div class="card-title">OEE by Line</div>
                            <div class="card-sub" id="oeeLineSubtitle">Trend per week</div>
                        </div>
                        <div style="display:flex;align-items:center;gap:10px;flex-wrap:wrap">
                            <div class="legend" id="oeeLineLegend"></div>
                        </div>
                    </div>
                    <div class="card-body">
                        <div class="ch-wrap" style="height:260px"><canvas id="cLineOEE"></canvas></div>
                    </div>
                </div>
                <div class="card">
                    <div class="card-header">
                        <div><div class="card-title">OEE Components</div><div class="card-sub">Avg across all stations</div></div>
                    </div>
                    <div class="card-body">
                        <div class="ch-wrap" style="height:160px"><canvas id="cRadar"></canvas></div>
                        <div style="margin-top:16px" class="gauge-list" id="gaugeList"></div>
                    </div>
                </div>
            </div>

            <!-- Downtime by Line (single bar total) + Daily Andon -->
            <div class="g2">
                <div class="card">
                    <div class="card-header">
                        <div>
                            <div class="card-title">Downtime by Line</div>
                            <div class="card-sub">Total BD hours across selected range</div>
                        </div>
                    </div>
                    <div class="card-body">
                        <div class="ch-wrap" style="height:220px"><canvas id="cDtLine"></canvas></div>
                    </div>
                </div>
                <div class="card">
                    <div class="card-header">
                        <div><div class="card-title">Daily Andon Trend</div><div class="card-sub">BD hours &amp; event count per day</div></div>
                    </div>
                    <div class="card-body">
                        <div class="ch-wrap" style="height:220px"><canvas id="cDaily"></canvas></div>
                    </div>
                </div>
            </div>
        </div>

        <!-- ══ PAGE: STATION ═══════════════════════════ -->
        <div class="page" id="pg-station">
            <div class="filter-row">
                <div class="filter-group">
                    <span class="filter-label">Week</span>
                    <select class="filter-select" id="selStWk" onchange="renderStationTable()">
                        <option value="">All Weeks</option>
                    </select>
                </div>
                <div class="filter-group">
                    <span class="filter-label">Sort by</span>
                    <select class="filter-select" id="selSort" onchange="renderStationTable()">
                        <option value="oee">OEE %</option>
                        <option value="avail">Availability</option>
                        <option value="perf">Performance</option>
                        <option value="qual">Quality</option>
                        <option value="dt">Downtime</option>
                    </select>
                </div>
                <div class="filter-group">
                    <span class="filter-label">Min OEE</span>
                    <select class="filter-select" id="selMinOEE" onchange="renderStationTable()">
                        <option value="0">All</option>
                        <option value="65">≥ 65%</option>
                        <option value="50">≥ 50%</option>
                        <option value="1">Has Data</option>
                    </select>
                </div>
                <span class="ml-auto" style="font-size:11px;color:var(--t3)" id="stationCount"></span>
            </div>
            <div class="card mb16">
                <div class="card-body-0 tbl-wrap">
                    <table>
                        <thead>
                            <tr>
                                <th>#</th><th>WK</th><th>Line</th><th>Station</th>
                                <th class="r">SPT(h)</th><th class="r">DT(h)</th><th class="r">UPT(h)</th>
                                <th class="r">RT(h)</th><th class="r">UT Good</th><th class="r">UT Bad</th>
                                <th class="r">Avail%</th><th class="r">Perf%</th><th class="r">Qual%</th>
                                <th class="r">OEE%</th>
                            </tr>
                        </thead>
                        <tbody id="tbStation"></tbody>
                    </table>
                </div>
            </div>
        </div>

        <!-- ══ PAGE: ANDON ════════════════════════════ -->
        <div class="page" id="pg-andon">
            <!-- KPIs — driven by global range, no local week filter -->
            <div class="kpi-grid" id="andonKPI"></div>

            <!-- BD Hours by Line + Shift -->
            <div class="g21">
                <div class="card">
                    <div class="card-header">
                        <div><div class="card-title">BD Hours by Line</div><div class="card-sub" id="andonLineSub">Selected range</div></div>
                    </div>
                    <div class="card-body">
                        <div class="ch-wrap" style="height:280px"><canvas id="cAndonLine"></canvas></div>
                    </div>
                </div>
                <div class="card">
                    <div class="card-header"><div class="card-title">Shift Distribution</div></div>
                    <div class="card-body">
                        <div class="ch-wrap" style="height:150px"><canvas id="cShift"></canvas></div>
                        <div style="margin-top:16px" class="gauge-list" id="shiftGauge"></div>
                    </div>
                </div>
            </div>

            <!-- Daily + Top Lines -->
            <div class="g2">
                <div class="card">
                    <div class="card-header"><div class="card-title">Daily BD Hours</div></div>
                    <div class="card-body">
                        <div class="ch-wrap" style="height:200px"><canvas id="cAndonDaily"></canvas></div>
                    </div>
                </div>
                <div class="card">
                    <div class="card-header"><div class="card-title">Top Lines Ranking</div></div>
                    <div class="card-body-0 tbl-scroll">
                        <table>
                            <thead><tr><th>Line</th><th class="r">Events</th><th class="r">BD Hours</th><th>Share</th></tr></thead>
                            <tbody id="tbAndonLine"></tbody>
                        </table>
                    </div>
                </div>
            </div>

            <!-- ── MTTR PER PERSON ── -->
            <div class="g21">
                <div class="card">
                    <div class="card-header">
                        <div><div class="card-title">MTTR Rate</div><div class="card-sub">Mean Time To Repair · User Name Norm</div></div>
                    </div>
                    <div class="card-body">
                        <div class="ch-wrap" style="height:280px"><canvas id="cMTTR"></canvas></div>
                    </div>
                </div>
                <div class="card">
                    <div class="card-header"><div class="card-title">MTTR Detail</div><div class="card-sub">Sorted by MTTR (longest first)</div></div>
                    <div class="card-body-0 tbl-scroll">
                        <table>
                            <thead>
                                <tr>
                                    <th>#</th>
                                    <th>Person Name</th>
                                    <th class="r">Events</th>
                                    <th class="r">Total BD (h)</th>
                                    <th class="r">MTTR (h)</th>
                                    <th class="r">MTTR (min)</th>
                                </tr>
                            </thead>
                            <tbody id="tbMTTR"></tbody>
                        </table>
                    </div>
                </div>
            </div>
        </div>

        <!-- ══ PAGE: ISSUE ════════════════════════════ -->
        <div class="page" id="pg-issue">
            <!-- Pareto 1: Issue Category -->
            <div class="g2">
                <div class="card">
                    <div class="card-header">
                        <div><div class="card-title">Pareto 1 — Issue Category</div><div class="card-sub" id="issueRangeSub">Selected range · click bar to drill down</div></div>
                    </div>
                    <div class="card-body">
                        <div class="ch-wrap" style="height:300px"><canvas id="cIssueBar"></canvas></div>
                    </div>
                </div>
                <div class="card">
                    <div class="card-header"><div class="card-title">Event Count by Issue</div></div>
                    <div class="card-body">
                        <div class="ch-wrap" style="height:220px"><canvas id="cIssuePie"></canvas></div>
                        <div class="gauge-list" style="margin-top:16px" id="issueGauge"></div>
                    </div>
                </div>
            </div>

            <!-- Pareto 2: Detail per selected Issue Category -->
            <div class="card mb16" id="pareto2Card" style="display:none">
                <div class="card-header">
                    <div>
                        <div class="card-title">Pareto 2 — <span id="pareto2Title">Detail Problem</span></div>
                        <div class="card-sub">Comment detail per incident · <span id="pareto2Sub"></span></div>
                    </div>
                    <button type="button" onclick="clearPareto2()" style="font-size:11px;padding:4px 10px;border-radius:6px;border:1px solid var(--b2);background:transparent;color:var(--t2);cursor:pointer">✕ Clear</button>
                </div>
                <div class="card-body">
                    <div class="ch-wrap" style="height:280px"><canvas id="cPareto2"></canvas></div>
                </div>
            </div>

            <div class="card mb16">
                <div class="card-header"><div class="card-title">Issue Detail Table</div><div class="card-sub">Sorted by total BD hours · click row to drill down</div></div>
                <div class="card-body-0 tbl-wrap">
                    <table>
                        <thead><tr><th>#</th><th>Issue Category</th><th class="r">Events</th><th class="r">BD Hours</th><th>Share</th><th class="r">Avg BD/Event</th></tr></thead>
                        <tbody id="tbIssue"></tbody>
                    </table>
                </div>
            </div>
        </div>

        <!-- ══ PAGE: MATRIX ═══════════════════════════ -->
        <div class="page" id="pg-matrix">
            <div class="filter-row">
                <div class="filter-group">
                    <span class="filter-label">Metric</span>
                    <select class="filter-select" id="selMatMetric" onchange="renderMatrix()">
                        <option value="bd">BD Hours</option>
                        <option value="ev">Event Count</option>
                    </select>
                </div>
            </div>
            <div class="card mb16">
                <div class="card-header">
                    <div><div class="card-title">Line × Issue Heatmap</div><div class="card-sub" id="matrixRangeSub">Selected range</div></div>
                    <div style="font-size:10px;color:var(--t3);display:flex;gap:10px;align-items:center">
                        <span><span class="hm hm-lo">low</span></span>
                        <span><span class="hm hm-md">med</span></span>
                        <span><span class="hm hm-hi">high</span></span>
                    </div>
                </div>
                <div class="card-body-0 tbl-wrap">
                    <table id="tblMatrix">
                        <thead id="matHead"></thead>
                        <tbody id="matBody"></tbody>
                    </table>
                </div>
            </div>
        </div>

        <!-- ══ PAGE: INCIDENTS ════════════════════════ -->
        <div class="page" id="pg-incident">
            <div class="filter-row">
                <div class="filter-group">
                    <span class="filter-label">Issue</span>
                    <select class="filter-select" id="selIncIssue" onchange="renderIncidents()">
                        <option value="">All Issues</option>
                    </select>
                </div>
                <div class="filter-group">
                    <span class="filter-label">Line</span>
                    <select class="filter-select" id="selIncLine" onchange="renderIncidents()">
                        <option value="">All Lines</option>
                    </select>
                </div>
                <div class="filter-group">
                    <span class="filter-label">Min BD (h)</span>
                    <select class="filter-select" id="selMinBD" onchange="renderIncidents()">
                        <option value="0">All</option>
                        <option value="0.5">≥ 0.5h</option>
                        <option value="1">≥ 1h</option>
                        <option value="2">≥ 2h</option>
                    </select>
                </div>
                <span class="ml-auto" style="font-size:11px;color:var(--t3)" id="incCount"></span>
            </div>
            <div class="card">
                <div class="card-body-0 tbl-wrap">
                    <table>
                        <thead><tr>
                            <th>#</th><th>WK</th><th>Date</th><th>Line</th><th>Issue</th>
                            <th class="r">Shift</th><th class="r">BD(h)</th><th>Comment</th>
                        </tr></thead>
                        <tbody id="tbInc"></tbody>
                    </table>
                </div>
            </div>
        </div>

    </form>
    </main>
</div>

<div class="notif" id="notif"></div>

<!-- ═══════════════════════════════════════════════
     JAVASCRIPT
═══════════════════════════════════════════════ -->
<script src="../../Assets/js/bootstrap.bundle.min.js"></script>
<script>
    window.addEventListener('load', function () {
        var headerFrame = document.getElementById('headerFrame');
        if (headerFrame && headerFrame.contentWindow) {
            headerFrame.contentWindow.postMessage({ type: 'setHeaderInfo', title: 'OEE Dashboard', icon: 'fas fa-house' }, '*');
        }
    });
</script>

<script>
    'use strict';

    // ─── DATA ───────────────────────────────────────
    let D = {
        oee: [], oeetrend: [], lineSumm: [],
        andonLine: [], andonIssue: [], andonDaily: [], andonShift: [], andonILW: [],
        mttr: [], incidents: [], kpis: {}, meta: {}
    };
    let CHARTS = {};

    // ─── INIT ───────────────────────────────────────
    window.addEventListener('DOMContentLoaded', () => {
        restoreTheme();
        loadData();
    });

    function hf(id) {
        const el = document.getElementById(id);
        return el ? el.value : '';
    }
    function parseJSON(s, fallback = []) {
        if (!s || s === '' || s === '[]' || s === '{}') return fallback;
        try { return JSON.parse(s); } catch (e) { return fallback; }
    }

    function loadData() {
        setLoading(true);
        D.oee = parseJSON(hf('<%= hfOEE.ClientID %>'));
        D.oeetrend = parseJSON(hf('<%= hfOEETrend.ClientID %>'));
        D.lineSumm = parseJSON(hf('<%= hfLineSumm.ClientID %>'));
        D.andonLine = parseJSON(hf('<%= hfAndonLine.ClientID %>'));
        D.andonIssue = parseJSON(hf('<%= hfAndonIssue.ClientID %>'));
        D.andonDaily = parseJSON(hf('<%= hfAndonDaily.ClientID %>'));
        D.andonShift = parseJSON(hf('<%= hfAndonShift.ClientID %>'));
        D.andonILW = parseJSON(hf('<%= hfAndonILW.ClientID %>'));
    D.mttr       = parseJSON(hf('<%= hfMTTR.ClientID %>'));
    D.incidents  = parseJSON(hf('<%= hfIncidents.ClientID %>'));
    D.kpis       = parseJSON(hf('<%= hfKPIs.ClientID %>'), {});
    D.meta = parseJSON(hf('<%= hfMeta.ClientID %>'), {});

        populateFilters();
        renderAll();
        updateSidebarInfo();
        restoreActivePage();
        setLoading(false);
        notify('Loaded — ' + D.oee.length + ' stations · ' + (D.meta.wkLabel || ''), 'info');
    }

    function renderAll() {
        renderKPIs();
        renderLineOEEChart();
        renderRadarChart();
        renderGauges();
        renderDtLineChart();
        renderDailyChart();
        renderStationTable();
        renderAndonKPIs();
        renderAndonLineChart();
        renderShiftChart();
        renderAndonDailyChart();
        renderAndonLineTable();
        renderMTTRChart();
        renderMTTRTable();
        renderIssueBar();
        renderIssuePie();
        renderIssueGauge();
        renderIssueTable();
        renderMatrix();
        renderIncidents();
        updateSubtitles();
    }

    // ─── SUBTITLE UPDATES (global range) ────────────
    function updateSubtitles() {
        const r = D.meta.wkLabel || '—';
        const els = ['andonLineSub', 'issueRangeSub', 'matrixRangeSub'];
        els.forEach(id => { const el = document.getElementById(id); if (el) el.textContent = r; });
        const ls = document.getElementById('oeeLineSubtitle');
        if (ls) ls.textContent = 'Last 8 weeks trend · ' + r;
    }

    // ─── THEME ENGINE v3 — driven by sidebar BroadcastChannel ──────────────
    // Reads mfg-theme key (same as sidebar/content pages).
    // No local toggle button — sidebar footer is the single source of truth.
    var THEME_KEY    = 'mfg-theme';
    var CHANNEL_NAME = 'mfg-theme-channel';

    // dark = true by default; updated on init + incoming messages
    let dark = localStorage.getItem(THEME_KEY) !== 'light';

    function applyTheme(t) {
        dark = (t === 'dark');
        document.body.setAttribute('data-theme', t);
        document.documentElement.setAttribute('data-theme', t);
        document.documentElement.style.background = dark ? '#0b1120' : '#f0f4f8';
        localStorage.setItem(THEME_KEY, t);
        rebuildCharts();
    }

    function restoreTheme() {
        // Already handled by anti-flash; just sync the `dark` var
        const t = localStorage.getItem(THEME_KEY) || 'dark';
        dark = (t === 'dark');
        document.body.setAttribute('data-theme', t);
    }

    // cc() returns chart color tokens based on current theme
    function cc() {
        return dark
            ? { grid: 'rgba(255,255,255,.06)', text: '#475569', bg: 'transparent' }
            : { grid: 'rgba(0,0,0,.06)',       text: '#94a3b8', bg: 'transparent' };
    }

    // ── BroadcastChannel: instant from sidebar ───────────────────────────────
    try {
        var _dashBc = new BroadcastChannel(CHANNEL_NAME);
        _dashBc.onmessage = function(e) {
            if (e.data && e.data.theme) applyTheme(e.data.theme);
        };
    } catch(err) {}

    // ── postMessage fallback (parent window relay) ───────────────────────────
    window.addEventListener('message', function(e) {
        if (e.data && e.data.type === 'themeChange') applyTheme(e.data.theme);
    });

    // ── localStorage cross-tab fallback ─────────────────────────────────────
    window.addEventListener('storage', function(e) {
        if (e.key === THEME_KEY && e.newValue) applyTheme(e.newValue);
    });

    function rebuildCharts() {
        Object.values(CHARTS).forEach(c => { try { c.destroy(); } catch (e) { } });
        CHARTS = {};
        renderLineOEEChart(); renderRadarChart(); renderDtLineChart(); renderDailyChart();
        renderAndonLineChart(); renderShiftChart(); renderAndonDailyChart();
        renderIssueBar(); renderIssuePie(); clearPareto2();
    }

    // ─── SIDEBAR NAV ────────────────────────────────
    // Pages where Station filter is visible
    const STATION_FILTER_PAGES = ['overview', 'station'];

    function showPage(id, btn) {
        document.querySelectorAll('.page').forEach(p => p.classList.remove('on'));
        document.querySelectorAll('.subnav-item').forEach(b => b.classList.remove('on'));
        document.getElementById('pg-' + id).classList.add('on');
        btn.classList.add('on');
        // Persist active page for postback restore
        const hf = document.getElementById('<%= hfActivePage.ClientID %>');
        if (hf) hf.value = id;
        // Show/hide Station filter based on page
        const sf = document.getElementById('stationFilterWrap');
        if (sf) sf.style.display = STATION_FILTER_PAGES.includes(id) ? '' : 'none';
    }

    // Restore active page after postback
    function restoreActivePage() {
        const hf = document.getElementById('<%= hfActivePage.ClientID %>');
        const id = hf && hf.value ? hf.value : 'overview';

        const pages = ['overview', 'station', 'andon', 'issue', 'matrix', 'incident'];
        const btns = document.querySelectorAll('.subnav-item');

        const idx = pages.indexOf(id);
        if (idx >= 0 && btns[idx]) {
            showPage(id, btns[idx]);
        }
    }

    // ─── POPULATE FILTERS ───────────────────────────
    function populateFilters() {
        // Line DDL for station table (client-side secondary filter)
        const lines = [...new Set(D.oee.map(r => r.line))].sort();
        const selLine = document.getElementById('selLine');
        if (selLine) selLine.innerHTML = '<option value="">All Lines</option>' + lines.map(l => `<option>${l}</option>`).join('');

        // Week DDL for station table
        const weeks = [...new Set(D.oee.map(r => r.wk))].sort((a, b) => a - b);
        const selStWk = document.getElementById('selStWk');
        if (selStWk) selStWk.innerHTML = '<option value="">All Weeks</option>' + weeks.map(w => `<option value="${w}">WK${String(w).padStart(2, '0')}</option>`).join('');

        // Incident filters
        const issues = [...new Set(D.incidents.map(r => r.issue))].sort();
        const iLines = [...new Set(D.incidents.map(r => r.line))].sort();
        const si = document.getElementById('selIncIssue');
        const sl = document.getElementById('selIncLine');
        if (si) si.innerHTML = '<option value="">All Issues</option>' + issues.map(i => `<option>${i}</option>`).join('');
        if (sl) sl.innerHTML = '<option value="">All Lines</option>' + iLines.map(l => `<option>${l}</option>`).join('');
    }

    // ─── KPI CARDS ──────────────────────────────────
    function renderKPIs() {
        const k = D.kpis;
        const items = [
            { label: 'Avg OEE', val: fmt1(k.avgOEE) + '%', fill: k.avgOEE, color: '#6366f1', sub: `Target 65% · ${k.stationCount || 0} stations`, icon: '📊' },
            { label: 'Availability', val: fmt1(k.avgAvail) + '%', fill: k.avgAvail, color: '#10b981', sub: `UPT / SPT · ${k.lineCount || 0} lines`, icon: '✅' },
            { label: 'Performance', val: fmt1(k.avgPerf) + '%', fill: k.avgPerf, color: '#f59e0b', sub: 'RT / UPT', icon: '⚡' },
            { label: 'Quality', val: fmt1(k.avgQual) + '%', fill: k.avgQual, color: '#8b5cf6', sub: 'UT(good) / RT', icon: '💎' },
            { label: 'Total Downtime', val: fmt1(k.totalDT) + 'h', fill: Math.min((k.totalDT || 0) / 300 * 100, 100), color: '#f43f5e', sub: D.meta.wkLabel || '—', icon: '⏱️' },
            { label: 'Total Events', val: fmtN(k.totalEv), fill: Math.min((k.totalEv || 0) / 1300 * 100, 100), color: '#0ea5e9', sub: `${k.totalEv || 0} andon events`, icon: '🔔' },
        ];
        document.getElementById('kpiGrid').innerHTML = items.map(it => `
        <div class="kpi" style="--kc:${it.color}">
            <div class="kpi-icon">${it.icon}</div>
            <div class="kpi-label">${it.label}</div>
            <div class="kpi-val">${it.val}</div>
            <div class="kpi-track"><div class="kpi-fill" style="width:${Math.min(it.fill || 0, 100)}%"></div></div>
            <div class="kpi-sub">${it.sub}</div>
        </div>`).join('');
    }

    // ─── OEE BY LINE CHART (X=weeknum, Y=%, filter by line DDL) ──
    function renderLineOEEChart() {
        const c = cc();
        // Data already filtered server-side by Line; aggregate by week
        const wkMap = {};
        D.oeetrend.forEach(r => {
            if (!wkMap[r.wk]) wkMap[r.wk] = { avail: [], perf: [], qual: [], oee: [] };
            wkMap[r.wk].avail.push(r.avail || 0);
            wkMap[r.wk].perf.push(r.perf || 0);
            wkMap[r.wk].qual.push(r.qual || 0);
            wkMap[r.wk].oee.push(r.oee || 0);
        });

        const avg = arr => arr.length ? +(arr.reduce((s, v) => s + v, 0) / arr.length).toFixed(1) : 0;
        const wks = Object.keys(wkMap).sort((a, b) => +a - +b);
        const lbl = wks.map(w => 'WK' + String(w).padStart(2, '0'));

        mkChart('cLineOEE', {
            type: 'line',
            data: {
                labels: lbl,
                datasets: [
                    { label: 'OEE%', data: wks.map(w => avg(wkMap[w].oee)), borderColor: '#6366f1', backgroundColor: 'rgba(99,102,241,.1)', fill: true, tension: .3, pointRadius: 4, pointBackgroundColor: '#6366f1' },
                    { label: 'Avail', data: wks.map(w => avg(wkMap[w].avail)), borderColor: '#10b981', backgroundColor: 'transparent', tension: .3, pointRadius: 3 },
                    { label: 'Perf', data: wks.map(w => avg(wkMap[w].perf)), borderColor: '#f59e0b', backgroundColor: 'transparent', tension: .3, pointRadius: 3 },
                    { label: 'Qual', data: wks.map(w => avg(wkMap[w].qual)), borderColor: '#8b5cf6', backgroundColor: 'transparent', tension: .3, pointRadius: 3 },
                ]
            },
            options: {
                responsive: true, maintainAspectRatio: false,
                plugins: { legend: { display: false } },
                scales: {
                    x: { ticks: { color: c.text, font: { size: 10 } }, grid: { color: c.grid } },
                    y: { min: 0, max: 110, ticks: { color: c.text, font: { size: 9 }, callback: v => v + '%' }, grid: { color: c.grid } }
                }
            }
        });

        document.getElementById('oeeLineLegend').innerHTML = [
            ['OEE%', '#6366f1'], ['Avail', '#10b981'], ['Perf', '#f59e0b'], ['Qual', '#8b5cf6']
        ].map(([l, col]) => `<span class="leg-item"><span class="leg-dot" style="background:${col}"></span>${l}</span>`).join('');
    }

    // ─── RADAR ──────────────────────────────────────
    function renderRadarChart() {
        const c = cc();
        const valid = D.oee.filter(r => r.spt > 0);
        const avg = key => {
            const v = valid.map(r => r[key] || 0).filter(x => x > 0);
            return v.length ? +(v.reduce((s, x) => s + x, 0) / v.length).toFixed(1) : 0;
        };
        mkChart('cRadar', {
            type: 'radar',
            data: {
                labels: ['Availability', 'Performance', 'Quality', 'OEE'],
                datasets: [{ label: 'Avg', data: [avg('avail'), avg('perf'), avg('qual'), avg('oee')], borderColor: '#6366f1', backgroundColor: 'rgba(99,102,241,.12)', pointBackgroundColor: '#6366f1', pointRadius: 4 }]
            },
            options: {
                responsive: true, maintainAspectRatio: false,
                scales: { r: { min: 0, max: 100, ticks: { stepSize: 25, color: c.text, font: { size: 9 }, backdropColor: 'transparent' }, grid: { color: c.grid }, pointLabels: { color: c.text, font: { size: 10 } } } },
                plugins: { legend: { display: false } }
            }
        });
    }

    // ─── GAUGES ─────────────────────────────────────
    function renderGauges() {
        const valid = D.oee.filter(r => r.spt > 0);
        const avg = key => {
            const v = valid.map(r => r[key] || 0).filter(x => x > 0);
            return v.length ? +(v.reduce((s, x) => s + x, 0) / v.length).toFixed(1) : 0;
        };
        const items = [
            { lbl: 'Availability', val: avg('avail'), color: '#10b981' },
            { lbl: 'Performance', val: avg('perf'), color: '#f59e0b' },
            { lbl: 'Quality', val: avg('qual'), color: '#8b5cf6' },
            { lbl: 'OEE', val: avg('oee'), color: '#6366f1', bold: true },
        ];
        document.getElementById('gaugeList').innerHTML = items.map(it => `
        <div class="gauge-row">
            <span class="gauge-lbl" style="${it.bold ? 'font-weight:600;color:var(--t1)' : ''}">${it.lbl}</span>
            <div class="gauge-outer"><div class="gauge-inner" style="width:${Math.min(it.val, 100)}%;background:${it.color}"></div></div>
            <span class="gauge-pct" style="color:${it.color};${it.bold ? 'font-size:13px' : ''}">${fmt1(it.val)}%</span>
        </div>`).join('');
    }

    // ─── DOWNTIME BY LINE (single bar total) ────────
    function renderDtLineChart() {
        const c = cc();
        // Aggregate total BD per line across all weeks in range
        const totals = {};
        D.andonLine.forEach(r => { totals[r.line] = (totals[r.line] || 0) + r.bd; });
        const sorted = Object.entries(totals).sort((a, b) => b[1] - a[1]).slice(0, 14);
        const lbl = sorted.map(([l]) => l.replace(/ LINE$/i, '').replace(/ 1ST$/, '1').replace(/ 2ND$/, '2').replace(/ 3RD$/, '3'));

        mkChart('cDtLine', {
            type: 'bar',
            data: {
                labels: lbl,
                datasets: [{ label: 'BD Hours', data: sorted.map(([, v]) => +v.toFixed(2)), backgroundColor: 'rgba(99,102,241,.8)', borderRadius: 4 }]
            },
            options: {
                responsive: true, maintainAspectRatio: false,
                plugins: { legend: { display: false } },
                scales: {
                    x: { ticks: { color: c.text, font: { size: 9 } }, grid: { color: c.grid } },
                    y: { ticks: { color: c.text, font: { size: 9 } }, grid: { color: c.grid } }
                }
            }
        });
    }

    // ─── DAILY CHART ────────────────────────────────
    function renderDailyChart() {
        const c = cc();
        mkChart('cDaily', {
            data: {
                labels: D.andonDaily.map(r => r.d),
                datasets: [
                    { type: 'bar', label: 'Events', data: D.andonDaily.map(r => r.ev), backgroundColor: 'rgba(99,102,241,.4)', yAxisID: 'y2', order: 2 },
                    { type: 'line', label: 'BD Hrs', data: D.andonDaily.map(r => r.bd), borderColor: '#f43f5e', backgroundColor: 'rgba(244,63,94,.08)', fill: true, tension: .3, pointRadius: 4, pointBackgroundColor: '#f43f5e', yAxisID: 'y1', order: 1 }
                ]
            },
            options: {
                responsive: true, maintainAspectRatio: false,
                plugins: { legend: { display: false } },
                scales: {
                    y1: { type: 'linear', position: 'left', ticks: { color: '#f43f5e', font: { size: 9 } }, grid: { color: c.grid } },
                    y2: { type: 'linear', position: 'right', ticks: { color: '#6366f1', font: { size: 9 } }, grid: { display: false } },
                    x: { ticks: { color: c.text, font: { size: 9 } }, grid: { color: c.grid } }
                }
            }
        });
    }

    // ─── STATION TABLE ──────────────────────────────
    function renderStationTable() {
        const lineF = document.getElementById('selLine')?.value || '';
        const wkF = document.getElementById('selStWk')?.value || '';
        const sortF = document.getElementById('selSort')?.value || 'oee';
        const minOEE = parseFloat(document.getElementById('selMinOEE')?.value || '0');
        let rows = D.oee.filter(r =>
            (!lineF || r.line === lineF) &&
            (!wkF || String(r.wk) === wkF) &&
            (minOEE === 0 || r.oee >= minOEE)
        );
        rows.sort((a, b) => (b[sortF] || 0) - (a[sortF] || 0));
        document.getElementById('stationCount').textContent = rows.length + ' rows';
        const oeeClass = v => v >= 65 ? 'bg' : v >= 50 ? 'ba' : v > 0 ? 'br' : '';
        document.getElementById('tbStation').innerHTML = rows.length ? rows.map((r, i) => `
        <tr>
            <td class="dim">${i + 1}</td>
            <td><span class="badge bb">WK${String(r.wk).padStart(2, '0')}</span></td>
            <td class="hi">${r.line}</td>
            <td>${r.station}</td>
            <td class="mno">${fmt2(r.spt)}</td>
            <td class="mno" style="color:${r.dt > 0 ? '#f43f5e' : 'var(--t3)'}">${fmt2(r.dt)}</td>
            <td class="mno">${fmt2(r.upt)}</td>
            <td class="mno">${fmt2(r.rt)}</td>
            <td class="mno" style="color:#10b981">${fmt2(r.utGood)}</td>
            <td class="mno" style="color:#f43f5e">${fmt2(r.utBad)}</td>
            <td class="r">${fmtPct(r.avail)}</td>
            <td class="r">${fmtPct(r.perf)}</td>
            <td class="r">${fmtPct(r.qual)}</td>
            <td class="r"><span class="badge ${oeeClass(r.oee)}">${r.oee > 0 ? fmt1(r.oee) + '%' : '—'}</span></td>
        </tr>`).join('')
            : '<tr><td colspan="14"><div class="empty"><div class="empty-icon">🔍</div>No data matching filters</div></td></tr>';
    }

    // ─── ANDON KPIs (uses global range data) ────────
    function renderAndonKPIs() {
        const k = D.kpis;
        const rows = D.andonLine;
        const totalBD = rows.reduce((s, r) => s + r.bd, 0);
        const totalEv = rows.reduce((s, r) => s + r.ev, 0);
        const avgBD = totalEv > 0 ? totalBD / totalEv : 0;
        const lineMap = {};
        rows.forEach(r => { lineMap[r.line] = (lineMap[r.line] || 0) + r.bd; });
        const worst = Object.entries(lineMap).sort((a, b) => b[1] - a[1])[0] || ['—', 0];

        const items = [
            { label: 'Total BD Hours', val: fmt1(totalBD) + 'h', fill: totalBD / 310 * 100, color: '#f43f5e', sub: D.meta.wkLabel || '—', icon: '⏱️' },
            { label: 'Total Events', val: fmtN(totalEv), fill: totalEv / 1300 * 100, color: '#f59e0b', sub: `Avg ${fmt2(avgBD)}h per event`, icon: '🔔' },
            { label: 'Avg BD/Event', val: fmt2(avgBD) + 'h', fill: avgBD / 0.5 * 100, color: '#0ea5e9', sub: '≈ ' + Math.round(avgBD * 60) + ' min', icon: '📈' },
            { label: 'Worst Line', val: worst[0].replace(/ LINE$/i, ''), fill: worst[1] / 50 * 100, color: '#8b5cf6', sub: fmt1(worst[1]) + 'h downtime', icon: '🚨' },
        ];
        document.getElementById('andonKPI').innerHTML = items.map(it => `
        <div class="kpi" style="--kc:${it.color}">
            <div class="kpi-icon">${it.icon}</div>
            <div class="kpi-label">${it.label}</div>
            <div class="kpi-val" style="font-size:${it.val.length > 8 ? '18px' : '28px'}">${it.val}</div>
            <div class="kpi-track"><div class="kpi-fill" style="width:${Math.min(it.fill || 0, 100)}%"></div></div>
            <div class="kpi-sub">${it.sub}</div>
        </div>`).join('');
    }

    // ─── ANDON LINE CHART (single bar total) ────────
    function renderAndonLineChart() {
        const c = cc();
        const totals = {};
        D.andonLine.forEach(r => { totals[r.line] = (totals[r.line] || 0) + r.bd; });
        const sorted = Object.entries(totals).sort((a, b) => b[1] - a[1]).slice(0, 14);
        const lbl = sorted.map(([l]) => l.replace(/ LINE$/i, '').replace(/ 1ST$/, '1').replace(/ 2ND$/, '2').replace(/ 3RD$/, '3'));

        mkChart('cAndonLine', {
            type: 'bar',
            data: { labels: lbl, datasets: [{ label: 'BD Hours', data: sorted.map(([, v]) => +v.toFixed(2)), backgroundColor: 'rgba(244,63,94,.75)', borderRadius: 4 }] },
            options: {
                responsive: true, maintainAspectRatio: false,
                plugins: { legend: { display: false } },
                scales: {
                    x: { ticks: { color: c.text, font: { size: 9 } }, grid: { color: c.grid } },
                    y: { ticks: { color: c.text, font: { size: 9 } }, grid: { color: c.grid } }
                }
            }
        });
    }

    // ─── SHIFT CHART ────────────────────────────────
    function renderShiftChart() {
        const COLORS = ['#6366f1', '#8b5cf6', '#10b981'];
        const labels = D.andonShift.map(r => 'Shift ' + r.sh);
        const data = D.andonShift.map(r => r.bd);
        const total = data.reduce((s, v) => s + v, 0);
        mkChart('cShift', {
            type: 'doughnut',
            data: { labels, datasets: [{ data, backgroundColor: COLORS, borderWidth: 0, hoverOffset: 4 }] },
            options: { responsive: true, maintainAspectRatio: false, cutout: '65%', plugins: { legend: { display: false }, tooltip: { callbacks: { label: ctx => ctx.label + ': ' + fmt1(ctx.parsed) + 'h' } } } }
        });
        document.getElementById('shiftGauge').innerHTML = D.andonShift.map((r, i) => `
        <div class="gauge-row">
            <span class="gauge-lbl">Shift ${r.sh}</span>
            <div class="gauge-outer"><div class="gauge-inner" style="width:${total > 0 ? r.bd / total * 100 : 0}%;background:${COLORS[i]}"></div></div>
            <span class="gauge-pct" style="color:${COLORS[i]}">${fmt1(r.bd)}h</span>
        </div>`).join('');
    }

    // ─── ANDON DAILY CHART ──────────────────────────
    function renderAndonDailyChart() {
        const c = cc();
        mkChart('cAndonDaily', {
            type: 'line',
            data: { labels: D.andonDaily.map(r => r.d), datasets: [{ label: 'BD Hours', data: D.andonDaily.map(r => r.bd), borderColor: '#f43f5e', backgroundColor: 'rgba(244,63,94,.1)', fill: true, tension: .3, pointRadius: 5, pointBackgroundColor: '#f43f5e' }] },
            options: { responsive: true, maintainAspectRatio: false, plugins: { legend: { display: false } }, scales: { x: { ticks: { color: c.text, font: { size: 9 } }, grid: { color: c.grid } }, y: { ticks: { color: c.text, font: { size: 9 } }, grid: { color: c.grid } } } }
        });
    }

    // ─── ANDON LINE TABLE ───────────────────────────
    function renderAndonLineTable() {
        const map = {};
        D.andonLine.forEach(r => {
            if (!map[r.line]) map[r.line] = { ev: 0, bd: 0 };
            map[r.line].ev += r.ev;
            map[r.line].bd = +(map[r.line].bd + r.bd).toFixed(2);
        });
        const rows = Object.entries(map).sort((a, b) => b[1].bd - a[1].bd);
        const maxBD = rows.length ? rows[0][1].bd : 1;
        document.getElementById('tbAndonLine').innerHTML = rows.map(([l, v]) => `
        <tr>
            <td class="hi" style="max-width:160px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap">${l}</td>
            <td class="r">${v.ev}</td>
            <td class="mno">${fmt2(v.bd)}</td>
            <td>
                <div class="prog">
                    <div class="prog-bar"><div class="prog-fill" style="width:${v.bd / maxBD * 100}%;background:#f43f5e"></div></div>
                    <span class="prog-val" style="color:#f43f5e">${Math.round(v.bd / maxBD * 100)}%</span>
                </div>
            </td>
        </tr>`).join('');
    }

    // ─── MTTR CHART & TABLE ─────────────────────────
    function renderMTTRChart() {
        const c = cc();
        // D.mttr: [{tech, ev, totalBD, mttr}, ...] sorted by mttr desc
        const top = D.mttr.slice(0, 15);
        const lbl = top.map(r => r.tech);
        const vals = top.map(r => +r.mttr.toFixed(3));

        // color: red if mttr > avg, green if below
        const avg = vals.length ? vals.reduce((s, v) => s + v, 0) / vals.length : 0;
        const colors = vals.map(v => v > avg ? 'rgba(244,63,94,.8)' : 'rgba(16,185,129,.8)');

        mkChart('cMTTR', {
            type: 'bar',
            data: {
                labels: lbl,
                datasets: [{
                    label: 'MTTR (h)',
                    data: vals,
                    backgroundColor: colors,
                    borderRadius: 4
                }]
            },
            options: {
                indexAxis: 'y',
                responsive: true, maintainAspectRatio: false,
                plugins: {
                    legend: { display: false },
                    tooltip: { callbacks: { label: ctx => `MTTR: ${fmt2(ctx.parsed.x)}h (${Math.round(ctx.parsed.x * 60)} min)` } }
                },
                scales: {
                    x: { ticks: { color: c.text, font: { size: 9 }, callback: v => v + 'h' }, grid: { color: c.grid } },
                    y: { ticks: { color: c.text, font: { size: 10 } }, grid: { display: false } }
                }
            }
        });
    }

    function renderMTTRTable() {
        const sorted = [...D.mttr].sort((a, b) => b.mttr - a.mttr);
        const maxMTTR = sorted.length ? sorted[0].mttr : 1;
        document.getElementById('tbMTTR').innerHTML = sorted.length ? sorted.map((r, i) => {
            const mttrMin = Math.round(r.mttr * 60);
            const cls = r.mttr > maxMTTR * 0.66 ? 'br' : r.mttr > maxMTTR * 0.33 ? 'ba' : 'bg';
            return `<tr>
            <td class="dim">${i + 1}</td>
            <td class="hi">${r.tech}</td>
            <td class="r">${r.ev}</td>
            <td class="mno">${fmt2(r.totalBD)}</td>
            <td class="r"><span class="badge ${cls}">${fmt2(r.mttr)}h</span></td>
            <td class="mno">${mttrMin} min</td>
        </tr>`;
        }).join('')
            : '<tr><td colspan="6"><div class="empty"><div class="empty-icon">👷</div>No technician data</div></td></tr>';
    }

    // ─── ISSUE BAR (Pareto 1) ───────────────────────
    function renderIssueBar() {
        const c = cc();
        const sorted = [...D.andonIssue].sort((a, b) => b.bd - a.bd);
        const PALETTE = ['#6366f1', '#f43f5e', '#f59e0b', '#10b981', '#8b5cf6', '#0ea5e9', '#ec4899', '#14b8a6', '#f97316', '#84cc16'];
        mkChart('cIssueBar', {
            type: 'bar',
            data: {
                labels: sorted.map(r => r.issue),
                datasets: [{ label: 'BD Hours', data: sorted.map(r => r.bd), backgroundColor: sorted.map((_, i) => PALETTE[i % PALETTE.length] + 'cc'), borderRadius: 4 }]
            },
            options: {
                indexAxis: 'y', responsive: true, maintainAspectRatio: false,
                plugins: {
                    legend: { display: false },
                    tooltip: { callbacks: { label: ctx => fmt2(ctx.parsed.x) + 'h' } }
                },
                onClick: (evt, els) => {
                    if (!els.length) return;
                    renderPareto2(sorted[els[0].index].issue, PALETTE[els[0].index % PALETTE.length]);
                },
                scales: {
                    x: { ticks: { color: c.text, font: { size: 9 } }, grid: { color: c.grid } },
                    y: { ticks: { color: c.text, font: { size: 9 } }, grid: { display: false } }
                }
            }
        });
    }

    // ─── PARETO 2 — detail comments per issue ───────
    function renderPareto2(issue, color) {
        const c = cc();
        const filtered = D.incidents.filter(r => r.issue === issue);
        // Group by comment (first 70 chars)
        const map = {};
        filtered.forEach(r => {
            const key = (r.c || '(no comment)').substring(0, 70).trim() || '(no comment)';
            if (!map[key]) map[key] = { bd: 0, ev: 0 };
            map[key].bd += r.bd;
            map[key].ev += 1;
        });
        const sorted2 = Object.entries(map).sort((a, b) => b[1].bd - a[1].bd).slice(0, 20);
        // Show card
        const card = document.getElementById('pareto2Card');
        if (card) card.style.display = '';
        const ttl = document.getElementById('pareto2Title');
        if (ttl) ttl.textContent = issue;
        const sub = document.getElementById('pareto2Sub');
        if (sub) sub.textContent = filtered.length + ' incidents · ' + fmt2(filtered.reduce((a, r) => a + r.bd, 0)) + 'h total BD';
        mkChart('cPareto2', {
            type: 'bar',
            data: {
                labels: sorted2.map(([k]) => k),
                datasets: [{ label: 'BD Hours', data: sorted2.map(([, v]) => +v.bd.toFixed(2)), backgroundColor: color + 'bb', borderRadius: 4 }]
            },
            options: {
                indexAxis: 'y', responsive: true, maintainAspectRatio: false,
                plugins: {
                    legend: { display: false },
                    tooltip: { callbacks: { label: ctx => fmt2(ctx.parsed.x) + 'h (' + sorted2[ctx.dataIndex][1].ev + ' events)' } }
                },
                scales: {
                    x: { ticks: { color: c.text, font: { size: 9 } }, grid: { color: c.grid } },
                    y: { ticks: { color: c.text, font: { size: 9 }, maxTicksLimit: 20 }, grid: { display: false } }
                }
            }
        });
        document.getElementById('pareto2Card').scrollIntoView({ behavior: 'smooth', block: 'start' });
    }

    function clearPareto2() {
        const card = document.getElementById('pareto2Card');
        if (card) card.style.display = 'none';
        if (CHARTS['cPareto2']) { CHARTS['cPareto2'].destroy(); delete CHARTS['cPareto2']; }
    }
    // ─── ISSUE PIE ──────────────────────────────────
    function renderIssuePie() {
        const PALETTE = ['#6366f1', '#f43f5e', '#f59e0b', '#10b981', '#8b5cf6', '#0ea5e9', '#ec4899', '#14b8a6', '#f97316', '#84cc16', '#a78bfa', '#fb923c', '#34d399', '#22d3ee'];
        mkChart('cIssuePie', { type: 'doughnut', data: { labels: D.andonIssue.map(r => r.issue), datasets: [{ data: D.andonIssue.map(r => r.ev), backgroundColor: PALETTE, borderWidth: 0, hoverOffset: 4 }] }, options: { responsive: true, maintainAspectRatio: false, cutout: '58%', plugins: { legend: { display: false }, tooltip: { callbacks: { label: ctx => ctx.label + ': ' + ctx.parsed + ' events' } } } } });
    }

    // ─── ISSUE GAUGE ────────────────────────────────
    function renderIssueGauge() {
        const sorted = [...D.andonIssue].sort((a, b) => b.bd - a.bd).slice(0, 5);
        const max = sorted.length ? sorted[0].bd : 1;
        const COLORS = ['#6366f1', '#f43f5e', '#f59e0b', '#10b981', '#8b5cf6'];
        document.getElementById('issueGauge').innerHTML = sorted.map((r, i) => `
        <div class="gauge-row">
            <span class="gauge-lbl" title="${r.issue}">${r.issue.replace(' Issue', '').replace(' & accessories', '').replace(' - Jig & Fixture', '')}</span>
            <div class="gauge-outer"><div class="gauge-inner" style="width:${r.bd / max * 100}%;background:${COLORS[i]}"></div></div>
            <span class="gauge-pct" style="color:${COLORS[i]}">${fmt1(r.bd)}h</span>
        </div>`).join('');
    }

    // ─── ISSUE TABLE ────────────────────────────────
    function renderIssueTable() {
        const sorted = [...D.andonIssue].sort((a, b) => b.bd - a.bd);
        const totalBD = sorted.reduce((s, r) => s + r.bd, 0);
        const PALETTE = ['#6366f1', '#f43f5e', '#f59e0b', '#10b981', '#8b5cf6', '#0ea5e9', '#ec4899', '#14b8a6', '#f97316', '#84cc16'];
        document.getElementById('tbIssue').innerHTML = sorted.map((r, i) => `
        <tr style="cursor:pointer" onclick="renderPareto2('${r.issue}','${PALETTE[i % PALETTE.length]}')">
            <td class="dim">${i + 1}</td>
            <td class="hi"><span style="display:inline-block;width:8px;height:8px;border-radius:2px;background:${PALETTE[i % PALETTE.length]};margin-right:7px;vertical-align:middle"></span>${r.issue}</td>
            <td class="mno">${fmtN(r.ev)}</td>
            <td class="mno">${fmt2(r.bd)}</td>
            <td><div class="prog"><div class="prog-bar"><div class="prog-fill" style="width:${totalBD > 0 ? r.bd / totalBD * 100 : 0}%;background:${PALETTE[i % PALETTE.length]}"></div></div><span class="prog-val" style="color:${PALETTE[i % PALETTE.length]};font-size:10px">${totalBD > 0 ? fmt1(r.bd / totalBD * 100) + '%' : '0%'}</span></div></td>
            <td class="mno">${fmt2(r.bd / r.ev)}h</td>
        </tr>`).join('');
    }

    // ─── MATRIX ─────────────────────────────────────
    function renderMatrix() {
        const metric = document.getElementById('selMatMetric')?.value || 'bd';
        const lineSet = new Set(), issueSet = new Set();
        D.andonILW.forEach(r => { lineSet.add(r.line); issueSet.add(r.issue); });
        const lines = [...lineSet], issues = [...issueSet];
        const mat = {};
        D.andonILW.forEach(r => { const k = r.line + '||' + r.issue; mat[k] = (mat[k] || 0) + (metric === 'bd' ? r.bd : r.ev); });
        const vals = Object.values(mat).filter(v => v > 0);
        const max = vals.length ? Math.max(...vals) : 1;
        const p33 = vals.length ? [...vals].sort((a, b) => a - b)[Math.floor(vals.length * .33)] : max * .33;
        const p66 = vals.length ? [...vals].sort((a, b) => a - b)[Math.floor(vals.length * .66)] : max * .66;
        const hmCls = v => v === 0 ? 'hm0' : v <= p33 ? 'hm-lo' : v <= p66 ? 'hm-md' : 'hm-hi';

        document.getElementById('matHead').innerHTML = '<tr><th>Line</th>' + issues.map(i => `<th class="r" style="min-width:68px;font-size:9px">${i.replace(' Issue', '').replace(' & accessories', '').replace('- Jig & Fixture', 'Jig')}</th>`).join('') + '<th class="r">Total</th></tr>';
        document.getElementById('matBody').innerHTML = lines.map(line => {
            const cells = issues.map(issue => { const v = mat[line + '||' + issue] || 0; return `<td class="r"><span class="hm ${hmCls(v)}">${v === 0 ? '—' : (metric === 'bd' ? fmt1(v) : v)}</span></td>`; }).join('');
            const tot = issues.reduce((s, iss) => s + (mat[line + '||' + iss] || 0), 0);
            return `<tr><td class="hi" style="white-space:nowrap;font-size:11px">${line}</td>${cells}<td class="mno">${metric === 'bd' ? fmt1(tot) : tot}</td></tr>`;
        }).join('');
    }

    // ─── INCIDENTS ──────────────────────────────────
    function renderIncidents() {
        const issueF = document.getElementById('selIncIssue')?.value || '';
        const lineF = document.getElementById('selIncLine')?.value || '';
        const minBD = parseFloat(document.getElementById('selMinBD')?.value || '0');
        let rows = D.incidents.filter(r => (!issueF || r.issue === issueF) && (!lineF || r.line === lineF) && r.bd >= minBD);
        document.getElementById('incCount').textContent = rows.length + ' incidents';
        const bc = bd => bd >= 3 ? 'br' : bd >= 1 ? 'ba' : 'bb';
        document.getElementById('tbInc').innerHTML = rows.length ? rows.map((r, i) => `
        <tr>
            <td class="dim">${i + 1}</td>
            <td><span class="badge bb">WK${String(r.wk).padStart(2, '0')}</span></td>
            <td class="dim" style="white-space:nowrap">${r.d}</td>
            <td class="hi" style="max-width:170px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap">${r.line}</td>
            <td style="color:var(--t2)">${r.issue}</td>
            <td class="r">${r.sh}</td>
            <td class="r"><span class="badge ${bc(r.bd)}">${fmt2(r.bd)}h</span></td>
            <td class="dim" style="max-width:220px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap">${r.c}</td>
        </tr>`).join('')
            : '<tr><td colspan="8"><div class="empty"><div class="empty-icon">📭</div>No incidents match the filter</div></td></tr>';
    }

    // ─── SIDEBAR INFO ───────────────────────────────
    function updateSidebarInfo() {
        const m = D.meta;
        document.getElementById('sbRangeInfo').innerHTML = `<b style="color:var(--t2)">${m.wkLabel || '—'}</b><br>${m.year || ''}`;
        document.getElementById('sbLastUpdate').textContent = 'Updated: ' + (m.updated || '—');
    }

    // ─── CHART HELPER ───────────────────────────────
    function mkChart(id, cfg) {
        const el = document.getElementById(id);
        if (!el) return;
        if (CHARTS[id]) { CHARTS[id].destroy(); delete CHARTS[id]; }
        CHARTS[id] = new Chart(el, cfg);
        return CHARTS[id];
    }

    // ─── FORMAT HELPERS ─────────────────────────────
    const fmt1 = v => isNaN(v) || v === null ? '0' : (+v).toFixed(1);
    const fmt2 = v => isNaN(v) || v === null ? '—' : (+v).toFixed(2);
    const fmtN = v => isNaN(v) ? '0' : Math.round(v).toLocaleString();
    function fmtPct(v) {
        if (!v || v === 0) return '<span style="color:var(--t3)">—</span>';
        const cls = v >= 90 ? 'style="color:#10b981"' : v >= 70 ? 'style="color:#f59e0b"' : 'style="color:#f43f5e"';
        return `<span ${cls}>${fmt1(v)}%</span>`;
    }

    // ─── LOADING / NOTIFY ───────────────────────────
    function setLoading(on) {
        const b = document.getElementById('loadBar');
        if (on) { b.style.width = '60%'; b.style.transition = 'width 2s'; }
        else { b.style.width = '100%'; b.style.transition = 'width .2s'; setTimeout(() => { b.style.opacity = 0; setTimeout(() => { b.style.width = '0'; b.style.opacity = 1; b.style.transition = 'none'; }, 300); }, 200); }
    }
    function notify(msg, type = 'info') {
        const n = document.getElementById('notif');
        n.textContent = msg;
        n.className = `notif notif-${type} show`;
        setTimeout(() => n.classList.remove('show'), 3500);
    }
    function refreshDash() { setLoading(true); setTimeout(() => window.location.reload(), 100); }
</script>

<script>
    window.addEventListener('DOMContentLoaded', function () {
        const active = '<%= Session("ActivePage") %>' || 'overview';
        const btns = document.querySelectorAll('.subnav-item');
        const pages = ['overview', 'station', 'andon', 'issue', 'matrix', 'incident'];
        const idx = pages.indexOf(active);
        if (idx >= 0 && btns[idx]) {
            showPage(active, btns[idx]);
        }
    });
</script>


</body>
</html>
