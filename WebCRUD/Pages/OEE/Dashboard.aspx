<%@ Page Language="VB" AutoEventWireup="false" CodeFile="Dashboard.aspx.vb" Inherits="Dashboard" %>
<!DOCTYPE html>
<html lang="en" data-theme="dark">
<head runat="server">
<meta charset="UTF-8"/>
<meta name="viewport" content="width=device-width, initial-scale=1.0"/>
<title>DRIVE Production Dashboard</title>
<script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.1/dist/chart.umd.min.js"></script>
<style>
/* ═══════════════════════════════════════════════
   THEME TOKENS
═══════════════════════════════════════════════ */
:root {
  --accent:      #4f6ef7;
  --accent2:     #34d399;
  --accent3:     #f59e0b;
  --accent4:     #f87171;
  --radius-sm:   6px;
  --radius-md:   10px;
  --radius-lg:   14px;
  transition: background .25s, color .25s;
}
[data-theme="dark"] {
  --bg-page:     #0b0e18;
  --bg-card:     #111827;
  --bg-card2:    #1a2235;
  --bg-hover:    #1e293b;
  --border:      #1f2d45;
  --border2:     #243352;
  --text-pri:    #e2e8f0;
  --text-sec:    #94a3b8;
  --text-muted:  #475569;
  --badge-green: #14532d; --badge-green-txt: #4ade80;
  --badge-yel:   #713f12; --badge-yel-txt:   #fcd34d;
  --badge-red:   #7f1d1d; --badge-red-txt:   #fca5a5;
  --badge-blue:  #1e3a5f; --badge-blue-txt:  #93c5fd;
  --shadow:      0 1px 3px rgba(0,0,0,.5);
}
[data-theme="light"] {
  --bg-page:     #f1f5f9;
  --bg-card:     #ffffff;
  --bg-card2:    #f8fafc;
  --bg-hover:    #f1f5f9;
  --border:      #e2e8f0;
  --border2:     #cbd5e1;
  --text-pri:    #0f172a;
  --text-sec:    #475569;
  --text-muted:  #94a3b8;
  --badge-green: #dcfce7; --badge-green-txt: #166534;
  --badge-yel:   #fef9c3; --badge-yel-txt:   #854d0e;
  --badge-red:   #fee2e2; --badge-red-txt:   #991b1b;
  --badge-blue:  #dbeafe; --badge-blue-txt:  #1e40af;
  --shadow:      0 1px 3px rgba(0,0,0,.08);
}

/* ═══════════════════════════════════════════════
   RESET & BASE
═══════════════════════════════════════════════ */
*,*::before,*::after{box-sizing:border-box;margin:0;padding:0}
html,body{height:100%;font-family:'Inter',-apple-system,BlinkMacSystemFont,'Segoe UI',sans-serif;font-size:13px;line-height:1.5;background:var(--bg-page);color:var(--text-pri)}

/* ═══════════════════════════════════════════════
   TOP BAR
═══════════════════════════════════════════════ */
.topbar{
  position:sticky;top:0;z-index:100;
  display:flex;align-items:center;justify-content:space-between;
  padding:0 24px;height:52px;
  background:var(--bg-card);border-bottom:1px solid var(--border);
  box-shadow:var(--shadow);
}
.topbar-brand{display:flex;align-items:center;gap:10px}
.topbar-brand .logo-icon{
  width:32px;height:32px;border-radius:var(--radius-sm);
  background:var(--accent);display:flex;align-items:center;justify-content:center;
  font-size:16px;color:#fff;font-weight:700;flex-shrink:0
}
.topbar-brand .brand-name{font-size:14px;font-weight:600;color:var(--text-pri)}
.topbar-brand .brand-sub{font-size:11px;color:var(--text-muted)}
.topbar-right{display:flex;align-items:center;gap:8px}
.topbar-nav a{
  padding:5px 12px;border-radius:var(--radius-sm);
  font-size:12px;font-weight:500;color:var(--text-sec);
  text-decoration:none;transition:background .15s,color .15s
}
.topbar-nav a:hover,.topbar-nav a.active{background:var(--accent);color:#fff}
.topbar-nav{display:flex;gap:4px;margin-right:12px}

/* Theme Toggle */
.theme-btn{
  display:flex;align-items:center;gap:6px;padding:5px 12px;
  border-radius:var(--radius-sm);border:1px solid var(--border2);
  background:transparent;color:var(--text-sec);cursor:pointer;
  font-size:12px;font-weight:500;transition:all .15s
}
.theme-btn:hover{background:var(--bg-hover);color:var(--text-pri)}

/* ═══════════════════════════════════════════════
   TAB BAR
═══════════════════════════════════════════════ */
.tab-bar{
  display:flex;align-items:center;gap:0;
  padding:0 24px;background:var(--bg-card);
  border-bottom:1px solid var(--border)
}
.tab-btn{
  padding:10px 18px;font-size:12px;font-weight:500;
  color:var(--text-muted);cursor:pointer;border:none;
  background:transparent;border-bottom:2px solid transparent;
  transition:all .15s;white-space:nowrap
}
.tab-btn.active{color:var(--accent);border-bottom-color:var(--accent)}
.tab-btn:hover:not(.active){color:var(--text-pri)}

/* ═══════════════════════════════════════════════
   LAYOUT
═══════════════════════════════════════════════ */
.page-body{padding:20px 24px;max-width:1800px;margin:0 auto}
.tab-panel{display:none}
.tab-panel.active{display:block}

/* ═══════════════════════════════════════════════
   WEEK FILTER BAR
═══════════════════════════════════════════════ */
.filter-bar{
  display:flex;align-items:center;gap:10px;flex-wrap:wrap;
  margin-bottom:18px;padding:12px 16px;
  background:var(--bg-card);border:1px solid var(--border);
  border-radius:var(--radius-md)
}
.filter-bar label{font-size:11px;font-weight:600;color:var(--text-muted);text-transform:uppercase;letter-spacing:.5px}
.pill-group{display:flex;gap:4px}
.fpill{
  padding:4px 12px;border-radius:20px;font-size:11px;font-weight:600;
  cursor:pointer;border:1px solid var(--border2);
  background:transparent;color:var(--text-sec);transition:all .15s
}
.fpill.active{background:var(--accent);border-color:var(--accent);color:#fff}

/* ═══════════════════════════════════════════════
   KPI CARDS
═══════════════════════════════════════════════ */
.kpi-grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(180px,1fr));gap:12px;margin-bottom:18px}
.kpi-card{
  background:var(--bg-card);border:1px solid var(--border);
  border-radius:var(--radius-md);padding:14px 16px;
  position:relative;overflow:hidden
}
.kpi-card::before{
  content:'';position:absolute;top:0;left:0;width:3px;height:100%;
  background:var(--kpi-color,var(--accent))
}
.kpi-label{font-size:10px;font-weight:600;color:var(--text-muted);text-transform:uppercase;letter-spacing:.7px;margin-bottom:6px}
.kpi-val{font-size:26px;font-weight:700;line-height:1;color:var(--kpi-color,var(--text-pri))}
.kpi-bar-wrap{margin-top:8px;height:4px;background:var(--border);border-radius:2px}
.kpi-bar{height:4px;border-radius:2px;background:var(--kpi-color,var(--accent));transition:width .6s ease}
.kpi-sub{font-size:10px;color:var(--text-muted);margin-top:5px}

/* ═══════════════════════════════════════════════
   GRID LAYOUTS
═══════════════════════════════════════════════ */
.grid-2-1{display:grid;grid-template-columns:2fr 1fr;gap:14px;margin-bottom:14px}
.grid-1-1{display:grid;grid-template-columns:1fr 1fr;gap:14px;margin-bottom:14px}
.grid-3{display:grid;grid-template-columns:repeat(3,1fr);gap:14px;margin-bottom:14px}
.grid-full{margin-bottom:14px}
@media(max-width:1100px){.grid-2-1,.grid-3{grid-template-columns:1fr}}
@media(max-width:800px){.grid-1-1{grid-template-columns:1fr}.kpi-grid{grid-template-columns:repeat(2,1fr)}}

/* ═══════════════════════════════════════════════
   PANEL / CARD
═══════════════════════════════════════════════ */
.panel{background:var(--bg-card);border:1px solid var(--border);border-radius:var(--radius-md);overflow:hidden}
.panel-header{
  display:flex;align-items:center;justify-content:space-between;
  padding:12px 16px;border-bottom:1px solid var(--border)
}
.panel-title{font-size:12px;font-weight:600;color:var(--text-pri)}
.panel-sub{font-size:10px;color:var(--text-muted)}
.panel-body{padding:14px 16px}
.panel-body-p0{padding:0}
.chart-wrap{position:relative}

/* ═══════════════════════════════════════════════
   TABLES
═══════════════════════════════════════════════ */
.tbl-wrap{overflow-x:auto}
table{width:100%;border-collapse:collapse;font-size:11px}
thead th{
  background:var(--bg-card2);padding:8px 10px;
  text-align:left;font-size:10px;font-weight:600;
  color:var(--text-muted);text-transform:uppercase;
  letter-spacing:.4px;border-bottom:1px solid var(--border);
  white-space:nowrap;position:sticky;top:0
}
thead th.num{text-align:right}
tbody tr{border-bottom:1px solid var(--border);transition:background .1s}
tbody tr:hover{background:var(--bg-hover)}
tbody td{padding:8px 10px;color:var(--text-sec)}
tbody td.pri{color:var(--text-pri);font-weight:500}
tbody td.num{text-align:right;font-family:monospace}
tbody td.num-hi{text-align:right;font-family:monospace;font-weight:600;color:var(--text-pri)}

/* ═══════════════════════════════════════════════
   BADGES
═══════════════════════════════════════════════ */
.badge{display:inline-block;padding:2px 7px;border-radius:4px;font-size:10px;font-weight:600;white-space:nowrap}
.bg{background:var(--badge-green);color:var(--badge-green-txt)}
.by{background:var(--badge-yel);color:var(--badge-yel-txt)}
.br{background:var(--badge-red);color:var(--badge-red-txt)}
.bb{background:var(--badge-blue);color:var(--badge-blue-txt)}

/* ═══════════════════════════════════════════════
   OEE GAUGE ROW
═══════════════════════════════════════════════ */
.gauge-row{display:flex;align-items:center;gap:10px;padding:4px 0}
.gauge-label{width:80px;font-size:10px;color:var(--text-muted);flex-shrink:0}
.gauge-bar-outer{flex:1;height:6px;background:var(--border);border-radius:3px;overflow:hidden}
.gauge-inner{height:6px;border-radius:3px;transition:width .6s ease}
.gauge-pct{width:42px;text-align:right;font-size:11px;font-weight:600;font-family:monospace;flex-shrink:0}

/* ═══════════════════════════════════════════════
   LEGEND
═══════════════════════════════════════════════ */
.legend{display:flex;flex-wrap:wrap;gap:12px;margin-bottom:10px}
.legend-item{display:flex;align-items:center;gap:5px;font-size:11px;color:var(--text-sec)}
.legend-dot{width:10px;height:10px;border-radius:2px;flex-shrink:0}

/* ═══════════════════════════════════════════════
   SECTION HEADER
═══════════════════════════════════════════════ */
.section-header{
  display:flex;align-items:center;justify-content:space-between;
  margin-bottom:12px
}
.section-title{font-size:13px;font-weight:600;color:var(--text-pri)}
.section-sub{font-size:11px;color:var(--text-muted)}

/* ═══════════════════════════════════════════════
   SCROLLABLE TABLE CONTAINER
═══════════════════════════════════════════════ */
.tbl-scroll{max-height:340px;overflow-y:auto}
.tbl-scroll::-webkit-scrollbar{width:4px}
.tbl-scroll::-webkit-scrollbar-track{background:transparent}
.tbl-scroll::-webkit-scrollbar-thumb{background:var(--border2);border-radius:2px}

/* ═══════════════════════════════════════════════
   MINI SPARKLINE INLINE
═══════════════════════════════════════════════ */
.spark{display:inline-block;vertical-align:middle}

/* ═══════════════════════════════════════════════
   RESPONSIVE HELPER
═══════════════════════════════════════════════ */
.mb14{margin-bottom:14px}

/* ═══════════════════════════════════════════════
   PERIOD FILTER BAR
═══════════════════════════════════════════════ */
.period-bar{
  display:flex;align-items:center;gap:10px;flex-wrap:wrap;
  margin-bottom:18px;padding:12px 16px;
  background:var(--bg-card);border:1px solid var(--border);
  border-radius:var(--radius-md)
}
.period-bar > label{
  font-size:11px;font-weight:600;color:var(--text-muted);
  text-transform:uppercase;letter-spacing:.5px;white-space:nowrap
}
.period-pills{display:flex;gap:4px;flex-shrink:0}
.period-pill{
  padding:5px 14px;border-radius:20px;font-size:11px;font-weight:600;
  cursor:pointer;border:1px solid var(--border2);
  background:transparent;color:var(--text-sec);transition:all .15s
}
.period-pill.active{background:var(--accent);border-color:var(--accent);color:#fff}
.filter-divider{width:1px;height:24px;background:var(--border2);margin:0 4px;flex-shrink:0}
.filter-pane{display:none;align-items:center;gap:8px;flex-wrap:wrap}
.filter-pane.active{display:flex}
.filter-group{display:flex;align-items:center;gap:5px}
.filter-lbl{
  font-size:10px;font-weight:600;color:var(--text-muted);
  text-transform:uppercase;letter-spacing:.5px;white-space:nowrap
}
.filter-input{
  padding:4px 8px;border-radius:var(--radius-sm);
  border:1px solid var(--border2);background:var(--bg-card2);
  color:var(--text-pri);font-size:11px;outline:none;
  transition:border-color .15s;cursor:pointer
}
.filter-input:focus{border-color:var(--accent)}
.filter-sep{font-size:13px;color:var(--text-muted);padding:0 2px}
.btn-apply{
  padding:5px 16px;border-radius:var(--radius-sm);
  background:var(--accent);color:#fff;border:none;
  font-size:11px;font-weight:600;cursor:pointer;
  transition:opacity .15s;flex-shrink:0
}
.btn-apply:hover{opacity:.85}
.filter-active-lbl{
  font-size:10px;color:var(--text-muted);
  padding:3px 8px;border-radius:20px;
  background:var(--bg-card2);border:1px solid var(--border)
}
</style>
</head>
<body>

<!-- ── TOP BAR ────────────────────────────────────────── -->
<div class="topbar">
  <div class="topbar-brand">
    <div class="logo-icon">OE</div>
    <div>
      <div class="brand-name">DRIVE Production</div>
      <div class="brand-sub">Overall Equipment Effectiveness &amp; Andon Monitor</div>
    </div>
  </div>
  <div class="topbar-right">
    <nav class="topbar-nav">
      <a href="Dashboard.aspx" class="active">Dashboard</a>
      <a href="Upload.aspx">Upload</a>
      <a href="Report.aspx">Report</a>
    </nav>
    <button class="theme-btn" onclick="toggleTheme()" id="themeBtn">
      <span id="themeIcon">☀️</span> <span id="themeLabel">Light</span>
    </button>
  </div>
</div>

<!-- ── TAB BAR ────────────────────────────────────────── -->
<div class="tab-bar">
  <button class="tab-btn active" onclick="switchTab('oee',this)">OEE Overview</button>
  <button class="tab-btn" onclick="switchTab('station',this)">Station Detail</button>
  <button class="tab-btn" onclick="switchTab('andon',this)">Andon Monitor</button>
  <button class="tab-btn" onclick="switchTab('issue',this)">Issue Analysis</button>
  <button class="tab-btn" onclick="switchTab('incident',this)">Incidents</button>
</div>

<div class="page-body">
<form id="frmMain" runat="server">

  <!-- ════════════════════════════════════════════
       PERIOD FILTER BAR
  ═══════════════════════════════════════════════ -->
  <div class="period-bar">
    <label>Period</label>
    <div class="period-pills">
      <button type="button" class="period-pill" onclick="setPeriod('daily',this)">Daily</button>
      <button type="button" class="period-pill active" onclick="setPeriod('weekly',this)">Weekly</button>
      <button type="button" class="period-pill" onclick="setPeriod('monthly',this)">Monthly</button>
      <button type="button" class="period-pill" onclick="setPeriod('yearly',this)">Yearly</button>
    </div>

    <div class="filter-divider"></div>

    <!-- Daily: date range -->
    <div class="filter-pane" id="pane-daily">
      <div class="filter-group">
        <span class="filter-lbl">From</span>
        <input type="date" class="filter-input" id="f-daily-from"/>
      </div>
      <span class="filter-sep">—</span>
      <div class="filter-group">
        <span class="filter-lbl">To</span>
        <input type="date" class="filter-input" id="f-daily-to"/>
      </div>
    </div>

    <!-- Weekly: year + week range -->
    <div class="filter-pane active" id="pane-weekly">
      <div class="filter-group">
        <span class="filter-lbl">Year</span>
        <select class="filter-input" id="f-wk-year"></select>
      </div>
      <div class="filter-group">
        <span class="filter-lbl">Week</span>
        <select class="filter-input" id="f-wk-from"></select>
      </div>
      <span class="filter-sep">—</span>
      <select class="filter-input" id="f-wk-to"></select>
    </div>

    <!-- Monthly: year + month range -->
    <div class="filter-pane" id="pane-monthly">
      <div class="filter-group">
        <span class="filter-lbl">Year</span>
        <select class="filter-input" id="f-mo-year"></select>
      </div>
      <div class="filter-group">
        <span class="filter-lbl">Month</span>
        <select class="filter-input" id="f-mo-from"></select>
      </div>
      <span class="filter-sep">—</span>
      <select class="filter-input" id="f-mo-to"></select>
    </div>

    <!-- Yearly: year range -->
    <div class="filter-pane" id="pane-yearly">
      <div class="filter-group">
        <span class="filter-lbl">From Year</span>
        <select class="filter-input" id="f-yr-from"></select>
      </div>
      <span class="filter-sep">—</span>
      <div class="filter-group">
        <span class="filter-lbl">To Year</span>
        <select class="filter-input" id="f-yr-to"></select>
      </div>
    </div>

    <button type="button" class="btn-apply" onclick="applyFilter()">Apply</button>
    <span class="filter-active-lbl" id="filter-active-lbl" style="display:none"></span>
  </div>

  <!-- ════════════════════════════════════════════
       TAB 1 — OEE OVERVIEW
  ═══════════════════════════════════════════════ -->
  <div id="tab-oee" class="tab-panel active">

    <!-- KPI Row -->
    <div class="kpi-grid">
      <div class="kpi-card" style="--kpi-color:#4f6ef7">
        <div class="kpi-label">Avg OEE — WK01</div>
        <div class="kpi-val" id="kpi-oee">65.1%</div>
        <div class="kpi-bar-wrap"><div class="kpi-bar" id="bar-oee" style="width:65.1%"></div></div>
        <div class="kpi-sub">Target: 65% · 11 lines measured</div>
      </div>
      <div class="kpi-card" style="--kpi-color:#34d399">
        <div class="kpi-label">Avg Availability</div>
        <div class="kpi-val" id="kpi-avail">79.0%</div>
        <div class="kpi-bar-wrap"><div class="kpi-bar" id="bar-avail" style="width:79%"></div></div>
        <div class="kpi-sub">UPT / SPT per station</div>
      </div>
      <div class="kpi-card" style="--kpi-color:#f59e0b">
        <div class="kpi-label">Avg Performance</div>
        <div class="kpi-val" id="kpi-perf">57.8%</div>
        <div class="kpi-bar-wrap"><div class="kpi-bar" id="bar-perf" style="width:57.8%"></div></div>
        <div class="kpi-sub">RT / UPT per station</div>
      </div>
      <div class="kpi-card" style="--kpi-color:#a78bfa">
        <div class="kpi-label">Avg Quality</div>
        <div class="kpi-val" id="kpi-qual">87.6%</div>
        <div class="kpi-bar-wrap"><div class="kpi-bar" id="bar-qual" style="width:87.6%"></div></div>
        <div class="kpi-sub">UT(good) / RT per station</div>
      </div>
      <div class="kpi-card" style="--kpi-color:#f87171">
        <div class="kpi-label">Total Downtime WK1+2</div>
        <div class="kpi-val">310.1h</div>
        <div class="kpi-bar-wrap"><div class="kpi-bar" style="width:62%"></div></div>
        <div class="kpi-sub">WK1: 100.7h → WK2: 209.5h</div>
      </div>
      <div class="kpi-card" style="--kpi-color:#fb923c">
        <div class="kpi-label">Total Andon Events</div>
        <div class="kpi-val">1,263</div>
        <div class="kpi-bar-wrap"><div class="kpi-bar" style="width:70%"></div></div>
        <div class="kpi-sub">WK1: 387 · WK2: 876 (+126%)</div>
      </div>
    </div>

    <!-- Charts Row 1 -->
    <div class="grid-2-1">
      <div class="panel">
        <div class="panel-header">
          <span class="panel-title">OEE by Line — WK01</span>
          <span class="panel-sub">Avail × Perf × Quality</span>
        </div>
        <div class="panel-body">
          <div class="legend">
            <span class="legend-item"><span class="legend-dot" style="background:#4f6ef7"></span>OEE %</span>
            <span class="legend-item"><span class="legend-dot" style="background:#34d399"></span>Availability</span>
            <span class="legend-item"><span class="legend-dot" style="background:#f59e0b"></span>Performance</span>
            <span class="legend-item"><span class="legend-dot" style="background:#a78bfa"></span>Quality</span>
          </div>
          <div class="chart-wrap" style="height:260px">
            <canvas id="chartLineOEE"></canvas>
          </div>
        </div>
      </div>
      <div class="panel">
        <div class="panel-header">
          <span class="panel-title">OEE Components</span>
          <span class="panel-sub">All stations avg</span>
        </div>
        <div class="panel-body">
          <div class="chart-wrap" style="height:200px">
            <canvas id="chartComponents"></canvas>
          </div>
          <div style="margin-top:14px">
            <div class="gauge-row">
              <span class="gauge-label">Availability</span>
              <div class="gauge-bar-outer"><div class="gauge-inner" style="width:79%;background:#34d399"></div></div>
              <span class="gauge-pct" style="color:#34d399">79.0%</span>
            </div>
            <div class="gauge-row">
              <span class="gauge-label">Performance</span>
              <div class="gauge-bar-outer"><div class="gauge-inner" style="width:57.8%;background:#f59e0b"></div></div>
              <span class="gauge-pct" style="color:#f59e0b">57.8%</span>
            </div>
            <div class="gauge-row">
              <span class="gauge-label">Quality</span>
              <div class="gauge-bar-outer"><div class="gauge-inner" style="width:87.6%;background:#a78bfa"></div></div>
              <span class="gauge-pct" style="color:#a78bfa">87.6%</span>
            </div>
            <div class="gauge-row">
              <span class="gauge-label" style="font-weight:700;color:var(--text-pri)">OEE</span>
              <div class="gauge-bar-outer"><div class="gauge-inner" style="width:65.1%;background:#4f6ef7"></div></div>
              <span class="gauge-pct" style="color:#4f6ef7;font-size:13px">65.1%</span>
            </div>
          </div>
        </div>
      </div>
    </div>

    <!-- Charts Row 2 -->
    <div class="grid-1-1">
      <div class="panel">
        <div class="panel-header">
          <span class="panel-title">Downtime by Line — WK01 vs WK02</span>
          <div class="legend" style="margin:0">
            <span class="legend-item"><span class="legend-dot" style="background:#4f6ef7"></span>WK01</span>
            <span class="legend-item"><span class="legend-dot" style="background:#f87171"></span>WK02</span>
          </div>
        </div>
        <div class="panel-body">
          <div class="chart-wrap" style="height:220px"><canvas id="chartDtLine"></canvas></div>
        </div>
      </div>
      <div class="panel">
        <div class="panel-header">
          <span class="panel-title">Daily Andon — BD Hours &amp; Events</span>
          <div class="legend" style="margin:0">
            <span class="legend-item"><span class="legend-dot" style="background:#f87171"></span>BD Hours</span>
            <span class="legend-item"><span class="legend-dot" style="background:#4f6ef7"></span>Events</span>
          </div>
        </div>
        <div class="panel-body">
          <div class="chart-wrap" style="height:220px"><canvas id="chartDaily"></canvas></div>
        </div>
      </div>
    </div>

  </div><!-- /tab-oee -->


  <!-- ════════════════════════════════════════════
       TAB 2 — STATION DETAIL
  ═══════════════════════════════════════════════ -->
  <div id="tab-station" class="tab-panel">
    <div class="section-header">
      <div>
        <div class="section-title">Station OEE Detail — WK01</div>
        <div class="section-sub">28 stations · OEE = Availability × Performance × Quality</div>
      </div>
    </div>
    <div class="panel grid-full">
      <div class="panel-body-p0">
        <div class="tbl-wrap">
          <table id="tblStation">
            <thead>
              <tr>
                <th>#</th>
                <th>Line</th>
                <th>Station</th>
                <th class="num">SPT (h)</th>
                <th class="num">DT (h)</th>
                <th class="num">UPT (h)</th>
                <th class="num">RT (h)</th>
                <th class="num">UT Good</th>
                <th class="num">UT Bad</th>
                <th class="num">Avail %</th>
                <th class="num">Perf %</th>
                <th class="num">Qual %</th>
                <th class="num">OEE %</th>
              </tr>
            </thead>
            <tbody id="stationBody"></tbody>
          </table>
        </div>
      </div>
    </div>
  </div><!-- /tab-station -->


  <!-- ════════════════════════════════════════════
       TAB 3 — ANDON MONITOR
  ═══════════════════════════════════════════════ -->
  <div id="tab-andon" class="tab-panel">

    <!-- KPI -->
    <div class="kpi-grid" style="grid-template-columns:repeat(4,1fr)">
      <div class="kpi-card" style="--kpi-color:#f87171">
        <div class="kpi-label">Total BD Hours</div>
        <div class="kpi-val" id="a-bd">310.1h</div>
        <div class="kpi-sub" id="a-bd-sub">WK1: 100.7 · WK2: 209.5</div>
      </div>
      <div class="kpi-card" style="--kpi-color:#fb923c">
        <div class="kpi-label">Total Events</div>
        <div class="kpi-val" id="a-ev">1,263</div>
        <div class="kpi-sub" id="a-ev-sub">WK1: 387 · WK2: 876</div>
      </div>
      <div class="kpi-card" style="--kpi-color:#f59e0b">
        <div class="kpi-label">Avg BD / Event</div>
        <div class="kpi-val" id="a-avg">0.25h</div>
        <div class="kpi-sub">≈ 15 min response avg</div>
      </div>
      <div class="kpi-card" style="--kpi-color:#4f6ef7">
        <div class="kpi-label">Worst Line (Total)</div>
        <div class="kpi-val" style="font-size:15px;padding-top:4px" id="a-worst">ATV320C 3RD</div>
        <div class="kpi-sub" id="a-worst-sub">48.1h · 169 events</div>
      </div>
    </div>

    <!-- Andon Week Filter -->
    <div class="filter-bar">
      <label>Week</label>
      <div class="pill-group">
        <button class="fpill active" onclick="andonFilter('all',this)">All</button>
        <button class="fpill" onclick="andonFilter(1,this)">WK01</button>
        <button class="fpill" onclick="andonFilter(2,this)">WK02</button>
      </div>
    </div>

    <div class="grid-2-1">
      <div class="panel">
        <div class="panel-header">
          <span class="panel-title">BD Hours by Line per Week</span>
          <div class="legend" style="margin:0">
            <span class="legend-item"><span class="legend-dot" style="background:#4f6ef7"></span>WK01</span>
            <span class="legend-item"><span class="legend-dot" style="background:#f87171"></span>WK02</span>
          </div>
        </div>
        <div class="panel-body">
          <div class="chart-wrap" style="height:280px"><canvas id="chartAndonLine"></canvas></div>
        </div>
      </div>
      <div class="panel">
        <div class="panel-header"><span class="panel-title">Shift Distribution</span></div>
        <div class="panel-body">
          <div class="chart-wrap" style="height:160px"><canvas id="chartShift"></canvas></div>
          <div style="margin-top:16px">
            <div class="gauge-row">
              <span class="gauge-label">Shift 1</span>
              <div class="gauge-bar-outer"><div class="gauge-inner" style="width:57%;background:#4f6ef7"></div></div>
              <span class="gauge-pct" style="color:#4f6ef7">178.8h</span>
            </div>
            <div class="gauge-row">
              <span class="gauge-label">Shift 2</span>
              <div class="gauge-bar-outer"><div class="gauge-inner" style="width:37%;background:#a78bfa"></div></div>
              <span class="gauge-pct" style="color:#a78bfa">114.2h</span>
            </div>
            <div class="gauge-row">
              <span class="gauge-label">Shift 3</span>
              <div class="gauge-bar-outer"><div class="gauge-inner" style="width:6%;background:#34d399"></div></div>
              <span class="gauge-pct" style="color:#34d399">17.2h</span>
            </div>
          </div>
        </div>
      </div>
    </div>

    <!-- Daily + Top lines table -->
    <div class="grid-1-1">
      <div class="panel">
        <div class="panel-header"><span class="panel-title">Daily Trend (BD hours)</span></div>
        <div class="panel-body">
          <div class="chart-wrap" style="height:200px"><canvas id="chartAndonDaily"></canvas></div>
        </div>
      </div>
      <div class="panel">
        <div class="panel-header">
          <span class="panel-title">Top Lines by Downtime</span>
          <span class="panel-sub" id="andon-line-sub">Both weeks</span>
        </div>
        <div class="panel-body-p0">
          <div class="tbl-scroll">
            <table>
              <thead><tr><th>Line</th><th class="num">Events</th><th class="num">BD Hours</th></tr></thead>
              <tbody id="andonLineBody"></tbody>
            </table>
          </div>
        </div>
      </div>
    </div>

  </div><!-- /tab-andon -->


  <!-- ════════════════════════════════════════════
       TAB 4 — ISSUE ANALYSIS
  ═══════════════════════════════════════════════ */
  <div id="tab-issue" class="tab-panel">

    <div class="grid-1-1 mb14">
      <div class="panel">
        <div class="panel-header">
          <span class="panel-title">Top Issues by BD Hours (All Weeks)</span>
        </div>
        <div class="panel-body">
          <div class="chart-wrap" style="height:280px"><canvas id="chartIssueBar"></canvas></div>
        </div>
      </div>
      <div class="panel">
        <div class="panel-header">
          <span class="panel-title">Issue Share by Event Count</span>
        </div>
        <div class="panel-body">
          <div class="chart-wrap" style="height:220px"><canvas id="chartIssuePie"></canvas></div>
        </div>
      </div>
    </div>

    <div class="panel grid-full">
      <div class="panel-header">
        <span class="panel-title">Issue Breakdown per Line — All Issues × All Lines</span>
        <span class="panel-sub">BD Hours · click row to highlight</span>
      </div>
      <div class="panel-body-p0">
        <div class="tbl-wrap">
          <table id="tblIssueMatrix">
            <thead id="issueMatHead"></thead>
            <tbody id="issueMatBody"></tbody>
          </table>
        </div>
      </div>
    </div>

  </div><!-- /tab-issue -->


  <!-- ════════════════════════════════════════════
       TAB 5 — TOP INCIDENTS
  ═══════════════════════════════════════════════ -->
  <div id="tab-incident" class="tab-panel">
    <div class="section-header">
      <div>
        <div class="section-title">Top 30 Incidents by Breakdown Hours</div>
        <div class="section-sub">Sorted by BD hours descending · WK01 + WK02</div>
      </div>
    </div>
    <div class="panel grid-full">
      <div class="panel-body-p0">
        <div class="tbl-wrap">
          <table>
            <thead>
              <tr>
                <th>#</th><th>WK</th><th>Date</th><th>Line</th>
                <th>Issue Category</th><th class="num">Shift</th>
                <th class="num">BD (h)</th><th>Comment</th>
              </tr>
            </thead>
            <tbody id="incidentBody"></tbody>
          </table>
        </div>
      </div>
    </div>
  </div><!-- /tab-incident -->
    
<asp:HiddenField ID="hfOEEData" runat="server" />
<asp:HiddenField ID="hfAndonData" runat="server" />
<asp:HiddenField ID="hfAndonIssue" runat="server" />
<asp:HiddenField ID="hfAndonLineWk" runat="server" />
<asp:HiddenField ID="hfAndonDaily" runat="server" />
<asp:HiddenField ID="hfAndonILW" runat="server" />
<asp:HiddenField ID="hfIncidents" runat="server" />

</form>
</div><!-- /page-body -->

<!-- ════════════════════════════════════════════
     EMBEDDED DATA + JAVASCRIPT
═══════════════════════════════════════════════ -->
<script>
// ═══════════════════════════════
// DATA (injected by code-behind via hidden fields in real deployment;
// here embedded as JS constants derived from the Excel files)
// ═══════════════════════════════
const OEE = [
  {line:"ATS FLEXIBLE LINE",station:"ATS22 CT1/Pre Test 1",spt:20.32,dt:0,upt:20.32,rt:24.2,utGood:23.03,utBad:1.17,avail:100,perf:119.1,qual:95.2,oee:113.3},
  {line:"ATS FLEXIBLE LINE",station:"ATS22 CT2/Post Test 1",spt:20.32,dt:0,upt:20.32,rt:13.69,utGood:13.23,utBad:0.47,avail:100,perf:67.4,qual:96.6,oee:65.1},
  {line:"ATS480",station:"ATS48 Final Test 1-1",spt:32.46,dt:0,upt:32.46,rt:14.96,utGood:14.43,utBad:0.53,avail:100,perf:46.1,qual:96.5,oee:44.5},
  {line:"ATS480",station:"ATS48 PRE TEST",spt:32.46,dt:0,upt:32.46,rt:29.05,utGood:24.65,utBad:4.41,avail:100,perf:89.5,qual:84.8,oee:75.9},
  {line:"ATS480",station:"ATS48 Post Test",spt:32.46,dt:0,upt:32.46,rt:5.58,utGood:5.58,utBad:0,avail:100,perf:17.2,qual:100,oee:17.2},
  {line:"ATV212/312 1ST LINE",station:"RS2_MOS Final Test 1-1",spt:0,dt:0,upt:0,rt:2.99,utGood:2.99,utBad:0,avail:0,perf:0,qual:100,oee:0},
  {line:"ATV212/312 1ST LINE",station:"RS2_MOS Final Test 2-1",spt:0,dt:0,upt:0,rt:3.66,utGood:2.83,utBad:0.83,avail:0,perf:0,qual:77.3,oee:0},
  {line:"ATV212/312 1ST LINE",station:"RS2_MOS Pre Test 1-1",spt:0,dt:0,upt:0,rt:6.45,utGood:5.85,utBad:0.6,avail:0,perf:0,qual:90.7,oee:0},
  {line:"ATV212/312 2ND LINE",station:"RS2_EXT Final Test",spt:0,dt:0,upt:0,rt:1.08,utGood:0.76,utBad:0.32,avail:0,perf:0,qual:70.7,oee:0},
  {line:"ATV212/312 2ND LINE",station:"RS2_EXT Pre Test",spt:0,dt:0,upt:0,rt:0.79,utGood:0.59,utBad:0.19,avail:0,perf:0,qual:75.6,oee:0},
  {line:"ATV320B 1ST LINE",station:"RS3_Book_1st - Hipot #1",spt:9.5,dt:0,upt:9.5,rt:4.05,utGood:3.98,utBad:0.06,avail:100,perf:42.6,qual:98.5,oee:41.9},
  {line:"ATV320B 1ST LINE",station:"RS3_Book_1st - UHT1",spt:4.75,dt:0,upt:4.75,rt:2.63,utGood:2.43,utBad:0.2,avail:100,perf:55.5,qual:92.3,oee:51.2},
  {line:"ATV320B 1ST LINE",station:"RS3_Book_1st - UHT2",spt:4.75,dt:0,upt:4.75,rt:2.51,utGood:2.41,utBad:0.1,avail:100,perf:52.8,qual:96,oee:50.7},
  {line:"ATV320B 2ND LINE",station:"RS3_Book_2nd - Hipot #1",spt:10.21,dt:0.56,upt:9.65,rt:6.69,utGood:6.21,utBad:0.48,avail:94.5,perf:69.3,qual:92.9,oee:60.9},
  {line:"ATV320B 2ND LINE",station:"RS3_Book_2nd - UHT #1",spt:5.1,dt:0.56,upt:4.54,rt:3.61,utGood:3.61,utBad:0,avail:89,perf:79.4,qual:100,oee:70.7},
  {line:"ATV320B 2ND LINE",station:"RS3_Book_2nd - UHT #2",spt:5.1,dt:0.56,upt:4.54,rt:3.63,utGood:3.63,utBad:0,avail:89,perf:79.9,qual:100,oee:71.2},
  {line:"ATV320C 1st Line",station:"ATV32C_1 Hipot Test",spt:37.92,dt:0,upt:37.92,rt:25.17,utGood:24.68,utBad:0.49,avail:100,perf:66.4,qual:98,oee:65.1},
  {line:"ATV320C 1st Line",station:"ATV32C_1 UHT",spt:37.92,dt:0,upt:37.92,rt:28.29,utGood:27.25,utBad:1.04,avail:100,perf:74.6,qual:96.3,oee:71.9},
  {line:"ATV320C 2nd Line",station:"ATV32C_2 Hipot Test",spt:43.71,dt:0,upt:43.71,rt:37.05,utGood:36.29,utBad:0.76,avail:100,perf:84.8,qual:98,oee:83},
  {line:"ATV320C 2nd Line",station:"ATV32C_2 UHT",spt:43.71,dt:0,upt:43.71,rt:41.38,utGood:39.26,utBad:2.12,avail:100,perf:94.7,qual:94.9,oee:89.8},
  {line:"ATV320C 3rd Line",station:"ATV32C_3 Hipot Test",spt:30.49,dt:0.3,upt:30.19,rt:21.94,utGood:20.52,utBad:1.42,avail:99,perf:72.7,qual:93.5,oee:67.3},
  {line:"ATV320C 3rd Line",station:"ATV32C_3 UHT",spt:30.49,dt:0.3,upt:30.19,rt:23.93,utGood:21.59,utBad:2.33,avail:99,perf:79.3,qual:90.2,oee:70.8},
  {line:"VFS15 1ST LINE",station:"PHOENIX_1st - Hipot 1",spt:11.5,dt:0,upt:11.5,rt:0,utGood:0,utBad:0,avail:100,perf:0,qual:0,oee:0},
  {line:"VFS15 1ST LINE",station:"PHOENIX_1st - UHT1",spt:5.75,dt:0,upt:5.75,rt:2.39,utGood:2.26,utBad:0.14,avail:100,perf:41.6,qual:94.3,oee:39.2},
  {line:"VFS15 1ST LINE",station:"PHOENIX_1st - UHT2",spt:5.75,dt:0,upt:5.75,rt:2.2,utGood:1.98,utBad:0.21,avail:100,perf:38.2,qual:90.3,oee:34.5},
  {line:"VFS15 2ND LINE",station:"PHOENIX_2nd - Hipot 1",spt:0,dt:0,upt:0,rt:0,utGood:0,utBad:0,avail:0,perf:0,qual:0,oee:0},
  {line:"VFS15 2ND LINE",station:"PHOENIX_2nd - UHT1",spt:0,dt:0,upt:0,rt:0,utGood:0,utBad:0,avail:0,perf:0,qual:0,oee:0},
  {line:"VFS15 2ND LINE",station:"PHOENIX_2nd - UHT2",spt:0,dt:0,upt:0,rt:0,utGood:0,utBad:0,avail:0,perf:0,qual:0,oee:0}
];

const ISSUES = [
  {issue:"Robot Soldering Issue",ev:288,bd:71.33},
  {issue:"Electrical - Printer",ev:357,bd:69.51},
  {issue:"IT & Accessories",ev:224,bd:55.54},
  {issue:"Final Tester Issue",ev:83,bd:44.05},
  {issue:"Mechanical Jig & Fixture",ev:169,bd:26.79},
  {issue:"Pre Tester Issue",ev:48,bd:15.98},
  {issue:"Screwing Issue",ev:32,bd:6.91},
  {issue:"Software Issue",ev:22,bd:6.17},
  {issue:"Flashing Station",ev:6,bd:4.27},
  {issue:"Electrical - Sensor",ev:11,bd:3.11},
  {issue:"Welding Issue",ev:2,bd:2.72},
  {issue:"Vision System Issue",ev:13,bd:2.24},
  {issue:"Change Series",ev:7,bd:1.42},
  {issue:"Tampo Printing",ev:1,bd:0.09}
];

const LINE_WK = [
  {line:"ATV320C 3RD LINE",wk:1,ev:38,bd:11.26},{line:"ATV12 2ND LINE",wk:1,ev:60,bd:11.43},
  {line:"VFS15 1ST LINE",wk:1,ev:25,bd:8.92},{line:"ATV320C 1ST LINE",wk:1,ev:25,bd:8.59},
  {line:"ATV212/ATV312 2ND LINE",wk:1,ev:12,bd:8.45},{line:"ATV320C 2ND LINE",wk:1,ev:50,bd:7.91},
  {line:"ATV MACHINE 1ST LINE",wk:1,ev:35,bd:7.76},{line:"ATV12 1st Line",wk:1,ev:36,bd:7.6},
  {line:"ATV212/ATV312 1ST LINE",wk:1,ev:13,bd:6.84},{line:"ATV320B 1ST LINE",wk:1,ev:24,bd:6.14},
  {line:"ATV630/930 1ST LINE",wk:1,ev:23,bd:4.27},{line:"ATS FLEXIBLE LINE",wk:1,ev:10,bd:3.44},
  {line:"ATV320B 2ND LINE",wk:1,ev:15,bd:3.86},{line:"VFS15 2ND LINE",wk:1,ev:12,bd:2.38},
  {line:"SA Common",wk:1,ev:3,bd:0.69},{line:"SA KALA",wk:1,ev:1,bd:0.24},
  {line:"SA ATS FLEXIBLE",wk:1,ev:1,bd:0.23},{line:"SA RS2-Base",wk:1,ev:3,bd:0.45},
  {line:"ALTIVAR FLEXIBLE LINE",wk:1,ev:1,bd:0.22},
  {line:"ATV320C 3RD LINE",wk:2,ev:131,bd:36.84},{line:"ATV212/ATV312 2ND LINE",wk:2,ev:49,bd:27.14},
  {line:"ATS FLEXIBLE LINE",wk:2,ev:76,bd:27.08},{line:"ATV320C 1ST LINE",wk:2,ev:94,bd:18.2},
  {line:"ATV12 2ND LINE",wk:2,ev:82,bd:14.47},{line:"ATV MACHINE 1ST LINE",wk:2,ev:61,bd:14.18},
  {line:"ATV320C 2ND LINE",wk:2,ev:65,bd:12.57},{line:"VFS15 1ST LINE",wk:2,ev:63,bd:9.75},
  {line:"LXM32/LXM52",wk:2,ev:30,bd:9.04},{line:"ATV12 1st Line",wk:2,ev:30,bd:5.4},
  {line:"ATV320B 1ST LINE",wk:2,ev:25,bd:4.94},{line:"ATV320B 2ND LINE",wk:2,ev:26,bd:4.59},
  {line:"ATV212/ATV312 1ST LINE",wk:2,ev:27,bd:4.78},{line:"ATV630/930 1ST LINE",wk:2,ev:51,bd:6.66},
  {line:"VFS15 2ND LINE",wk:2,ev:34,bd:6.99},{line:"SA RS2-Base",wk:2,ev:12,bd:2.32},
  {line:"SA KALA",wk:2,ev:6,bd:1.76},{line:"BRICK",wk:2,ev:5,bd:1.51},
  {line:"SA Common",wk:1,ev:3,bd:0.69},{line:"SA ATS FLEXIBLE",wk:2,ev:3,bd:0.33},
  {line:"Burn In Group 2",wk:2,ev:2,bd:0.48},{line:"STATION 32 - Packing",wk:2,ev:1,bd:0.18},
  {line:"BURN IN Group 1",wk:2,ev:1,bd:0.13},{line:"Spare Part Drive - FG",wk:2,ev:1,bd:0.09},
  {line:"SRV-101 SCREWING 1",wk:2,ev:1,bd:0.02}
];

const DAILY = [
  {d:"29 Dec",ev:168,bd:51.4,wk:1},{d:"30 Dec",ev:91,bd:22.09,wk:1},{d:"2 Jan",ev:128,bd:27.19,wk:1},
  {d:"5 Jan",ev:183,bd:46.43,wk:2},{d:"6 Jan",ev:194,bd:44.03,wk:2},
  {d:"7 Jan",ev:191,bd:54.83,wk:2},{d:"8 Jan",ev:159,bd:36.82,wk:2},{d:"9 Jan",ev:149,bd:27.34,wk:2}
];

const INCIDENTS = [
  {wk:2,d:"05 Jan",line:"ATV212/ATV312 2ND LINE",issue:"Final Tester Issue",sh:1,bd:7.61,c:"final test fail dc bus"},
  {wk:2,d:"06 Jan",line:"ATV320C 3RD LINE",issue:"Final Tester Issue",sh:1,bd:6.59,c:"fail ir 242"},
  {wk:2,d:"08 Jan",line:"ATV212/ATV312 2ND LINE",issue:"Final Tester Issue",sh:1,bd:4.97,c:"FINAL TEST EROR"},
  {wk:2,d:"07 Jan",line:"ATV212/ATV312 2ND LINE",issue:"Final Tester Issue",sh:2,bd:4.54,c:"masih fail ground screw"},
  {wk:1,d:"30 Dec",line:"ATV212/ATV312 2ND LINE",issue:"Electrical - Printer",sh:1,bd:3.21,c:"SETTING PACKAGING LABEL"},
  {wk:1,d:"29 Dec",line:"ATV320C 1ST LINE",issue:"IT & Accessories",sh:1,bd:2.87,c:"monitor bench 1 slow respond"},
  {wk:2,d:"07 Jan",line:"ATS FLEXIBLE LINE",issue:"Flashing Station",sh:1,bd:2.85,c:"interface flashing error"},
  {wk:1,d:"29 Dec",line:"ATV212/ATV312 2ND LINE",issue:"Electrical - Printer",sh:1,bd:2.71,c:"SETTING LABEL PALLET 2501"},
  {wk:2,d:"06 Jan",line:"LXM32/LXM52",issue:"Welding Issue",sh:2,bd:2.65,c:"BURN IN ERROR"},
  {wk:2,d:"07 Jan",line:"ATS FLEXIBLE LINE",issue:"Electrical - Printer",sh:1,bd:2.59,c:"traceability tdk bisa discan"},
  {wk:1,d:"29 Dec",line:"ATV212/ATV312 1ST LINE",issue:"IT & Accessories",sh:1,bd:2.56,c:"fail parameter datecode outgoing"},
  {wk:2,d:"05 Jan",line:"ATV MACHINE 1ST LINE",issue:"IT & Accessories",sh:1,bd:1.93,c:"tdk bisa change series bench 1"},
  {wk:2,d:"07 Jan",line:"ATS FLEXIBLE LINE",issue:"Pre Tester Issue",sh:3,bd:1.77,c:"Fail test process check (HIPOT)"},
  {wk:1,d:"30 Dec",line:"ATV212/ATV312 1ST LINE",issue:"Electrical - Printer",sh:1,bd:1.6,c:"setting label pallet"},
  {wk:2,d:"07 Jan",line:"ATS FLEXIBLE LINE",issue:"Pre Tester Issue",sh:2,bd:1.52,c:"fail test process check"},
  {wk:1,d:"29 Dec",line:"VFS15 1ST LINE",issue:"Electrical - Printer",sh:1,bd:1.31,c:"wrong D-CODE traceability nameplate"},
  {wk:1,d:"29 Dec",line:"VFS15 1ST LINE",issue:"Electrical - Printer",sh:1,bd:1.28,c:"wrong D-Code week year label packing"},
  {wk:2,d:"08 Jan",line:"ATV212/ATV312 2ND LINE",issue:"Final Tester Issue",sh:1,bd:1.23,c:"FINAL TEST FAIL DC BUSH RELAY"},
  {wk:2,d:"07 Jan",line:"ATS FLEXIBLE LINE",issue:"Pre Tester Issue",sh:2,bd:1.22,c:"ct1 fail test proses check"},
  {wk:2,d:"07 Jan",line:"ATS FLEXIBLE LINE",issue:"Pre Tester Issue",sh:2,bd:1.2,c:"test process check fail terus menerus"},
  {wk:2,d:"09 Jan",line:"ATV320C 3RD LINE",issue:"Final Tester Issue",sh:1,bd:1.15,c:"retest ATV320U30M3C BY TE"},
  {wk:2,d:"07 Jan",line:"ATV320C 3RD LINE",issue:"Robot Soldering Issue",sh:2,bd:1.1,c:"robot 1 emergency"},
  {wk:1,d:"29 Dec",line:"ATV MACHINE 1ST LINE",issue:"IT & Accessories",sh:1,bd:1.09,c:"traceability fail discan bench 2"},
  {wk:2,d:"08 Jan",line:"ATS FLEXIBLE LINE",issue:"Pre Tester Issue",sh:2,bd:1.08,c:"ct1 fail test process check"},
  {wk:1,d:"29 Dec",line:"ATV12 2ND LINE",issue:"Electrical - Printer",sh:2,bd:1.05,c:"setting packaging"},
  {wk:1,d:"29 Dec",line:"ATV212/ATV312 2ND LINE",issue:"Software Issue",sh:1,bd:1.04,c:"set traceability produk pertama"},
  {wk:2,d:"08 Jan",line:"ATS FLEXIBLE LINE",issue:"Pre Tester Issue",sh:2,bd:1.0,c:"intermitten test process check fail"},
  {wk:1,d:"29 Dec",line:"ATV320B 1ST LINE",issue:"Robot Soldering Issue",sh:1,bd:0.99,c:"SEPLES SOLDER ROBOT 1"},
  {wk:1,d:"29 Dec",line:"ATS FLEXIBLE LINE",issue:"Electrical - Printer",sh:1,bd:0.98,c:"Setting datecode label packaging"},
  {wk:1,d:"29 Dec",line:"ATS FLEXIBLE LINE",issue:"Software Issue",sh:1,bd:0.91,c:"wrong datecode fail parameter outgoing"}
];

// Issue-Line-Week matrix data
const ILW = [
  ["ATS FLEXIBLE LINE","Electrical - Printer",1,5,1.55],["ATS FLEXIBLE LINE","IT & Accessories",1,1,0.21],
  ["ATS FLEXIBLE LINE","Mechanical Jig & Fixture",1,3,0.77],["ATS FLEXIBLE LINE","Software Issue",1,1,0.91],
  ["ATS FLEXIBLE LINE","Electrical - Printer",2,20,6.84],["ATS FLEXIBLE LINE","Flashing Station",2,6,4.27],
  ["ATS FLEXIBLE LINE","Pre Tester Issue",2,19,11.25],["ATS FLEXIBLE LINE","Mechanical Jig & Fixture",2,9,1.68],
  ["ATV MACHINE 1ST LINE","Electrical - Printer",1,7,0.6],["ATV MACHINE 1ST LINE","Final Tester Issue",1,7,1.73],
  ["ATV MACHINE 1ST LINE","IT & Accessories",1,8,3.22],["ATV MACHINE 1ST LINE","Mechanical Jig & Fixture",1,12,2.13],
  ["ATV MACHINE 1ST LINE","IT & Accessories",2,13,6.04],["ATV MACHINE 1ST LINE","Electrical - Printer",2,23,3.3],
  ["ATV MACHINE 1ST LINE","Mechanical Jig & Fixture",2,14,2.36],["ATV MACHINE 1ST LINE","Robot Soldering Issue",2,9,1.95],
  ["ATV12 2ND LINE","Electrical - Printer",1,35,6.84],["ATV12 2ND LINE","IT & Accessories",1,10,1.93],
  ["ATV12 2ND LINE","Robot Soldering Issue",1,12,2.23],["ATV12 2ND LINE","Electrical - Printer",2,20,2.04],
  ["ATV12 2ND LINE","IT & Accessories",2,18,2.35],["ATV12 2ND LINE","Robot Soldering Issue",2,18,3.52],
  ["ATV12 2ND LINE","Final Tester Issue",2,5,1.53],["ATV12 2ND LINE","Mechanical Jig & Fixture",2,11,1.8],
  ["ATV212/ATV312 2ND LINE","Electrical - Printer",1,6,6.41],["ATV212/ATV312 2ND LINE","Software Issue",1,1,1.04],
  ["ATV212/ATV312 2ND LINE","Final Tester Issue",2,18,21.99],["ATV212/ATV312 2ND LINE","IT & Accessories",2,8,1.8],
  ["ATV212/ATV312 2ND LINE","Electrical - Printer",2,8,0.78],
  ["ATV320C 1ST LINE","IT & Accessories",1,5,3.88],["ATV320C 1ST LINE","Robot Soldering Issue",1,15,3.38],
  ["ATV320C 1ST LINE","Electrical - Printer",1,3,0.95],["ATV320C 1ST LINE","Robot Soldering Issue",2,37,9.7],
  ["ATV320C 1ST LINE","IT & Accessories",2,21,3.89],["ATV320C 1ST LINE","Mechanical Jig & Fixture",2,18,2.16],
  ["ATV320C 3RD LINE","Electrical - Printer",1,12,3.82],["ATV320C 3RD LINE","Robot Soldering Issue",1,18,5.59],
  ["ATV320C 3RD LINE","Final Tester Issue",1,3,0.92],["ATV320C 3RD LINE","Robot Soldering Issue",2,50,15.24],
  ["ATV320C 3RD LINE","Final Tester Issue",2,11,9.57],["ATV320C 3RD LINE","Electrical - Printer",2,33,4.56],
  ["ATV320C 3RD LINE","IT & Accessories",2,20,4.61],["ATV320C 3RD LINE","Mechanical Jig & Fixture",2,12,2.33],
  ["VFS15 1ST LINE","Electrical - Printer",1,7,3.95],["VFS15 1ST LINE","IT & Accessories",1,7,2.22],
  ["VFS15 1ST LINE","Robot Soldering Issue",1,7,1.34],["VFS15 1ST LINE","Electrical - Printer",2,18,2.0],
  ["VFS15 1ST LINE","Robot Soldering Issue",2,17,3.41],["VFS15 1ST LINE","Pre Tester Issue",2,7,1.33]
];

// ═══════════════════════════════
// PERIOD FILTER
// ═══════════════════════════════
let currentPeriod = 'weekly';

function setPeriod(p, btn) {
  currentPeriod = p;
  document.querySelectorAll('.period-pill').forEach(el => el.classList.remove('active'));
  btn.classList.add('active');
  document.querySelectorAll('.filter-pane').forEach(el => el.classList.remove('active'));
  document.getElementById('pane-' + p).classList.add('active');
}

function applyFilter() {
  let label = '';
  const MONTHS = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];

  if (currentPeriod === 'daily') {
    const from = document.getElementById('f-daily-from').value;
    const to   = document.getElementById('f-daily-to').value;
    if (from && to) label = from + ' – ' + to;
    else label = from || to || '';

  } else if (currentPeriod === 'weekly') {
    const yr  = document.getElementById('f-wk-year').value;
    const wk1 = document.getElementById('f-wk-from').value;
    const wk2 = document.getElementById('f-wk-to').value;
    label = yr + '  WK' + String(wk1).padStart(2,'0') + ' – WK' + String(wk2).padStart(2,'0');
    window.location.href = 'Dashboard.aspx?year=' + yr + '&wk1=' + wk1 + '&wk2=' + wk2;
    return;

  } else if (currentPeriod === 'monthly') {
    const yr = document.getElementById('f-mo-year').value;
    const m1 = parseInt(document.getElementById('f-mo-from').value, 10);
    const m2 = parseInt(document.getElementById('f-mo-to').value,   10);
    label = yr + '  ' + MONTHS[m1-1] + ' – ' + MONTHS[m2-1];

  } else if (currentPeriod === 'yearly') {
    const y1 = document.getElementById('f-yr-from').value;
    const y2 = document.getElementById('f-yr-to').value;
    label = y1 + ' – ' + y2;
  }

  const lbl = document.getElementById('filter-active-lbl');
  if (label) { lbl.textContent = 'Showing: ' + label; lbl.style.display = ''; }
  else        { lbl.style.display = 'none'; }
}

function initFilterDropdowns() {
  const now       = new Date();
  const thisYear  = now.getFullYear();
  const thisMonth = now.getMonth() + 1; // 1-based

  // ── Year options (5-year window centred on current year) ──
  const years = [];
  for (let y = thisYear - 2; y <= thisYear + 2; y++) years.push(y);

  function fillSelect(id, options, selectedVal) {
    const el = document.getElementById(id);
    if (!el) return;
    options.forEach(({val, txt}) => {
      const o = document.createElement('option');
      o.value = val; o.textContent = txt;
      if (val == selectedVal) o.selected = true;
      el.appendChild(o);
    });
  }

  const yearOpts = years.map(y => ({val: y, txt: y}));
  fillSelect('f-wk-year', yearOpts, thisYear);
  fillSelect('f-mo-year', yearOpts, thisYear);
  fillSelect('f-yr-from', yearOpts, thisYear - 1);
  fillSelect('f-yr-to',   yearOpts, thisYear);

  // ── Weeks 1-53 ──
  const weekOpts = [];
  for (let w = 1; w <= 53; w++) weekOpts.push({val: w, txt: 'WK' + String(w).padStart(2,'0')});
  fillSelect('f-wk-from', weekOpts, 1);
  fillSelect('f-wk-to',   weekOpts, 2);

  // ── Months ──
  const MONTH_NAMES = ['January','February','March','April','May','June',
                       'July','August','September','October','November','December'];
  const monthOpts = MONTH_NAMES.map((m, i) => ({val: i+1, txt: m}));
  fillSelect('f-mo-from', monthOpts, 1);
  fillSelect('f-mo-to',   monthOpts, thisMonth);

  // ── Daily default: last 7 days ──
  const toDate   = now.toISOString().slice(0,10);
  const fromDate = new Date(now - 7*24*60*60*1000).toISOString().slice(0,10);
  document.getElementById('f-daily-from').value = fromDate;
  document.getElementById('f-daily-to').value   = toDate;
}

// ═══════════════════════════════
// THEME
// ═══════════════════════════════
let isDark = true;
function toggleTheme(){
  isDark = !isDark;
  document.documentElement.setAttribute('data-theme', isDark?'dark':'light');
  document.getElementById('themeIcon').textContent = isDark?'☀️':'🌙';
  document.getElementById('themeLabel').textContent = isDark?'Light':'Dark';
  rebuildAllCharts();
}
function chartColors(){
  return isDark
    ? {grid:'#1f2d45',text:'#64748b',bg:'#111827'}
    : {grid:'#e2e8f0',text:'#94a3b8',bg:'#ffffff'};
}

// ═══════════════════════════════
// TAB SWITCHING
// ═══════════════════════════════
function switchTab(id,btn){
  document.querySelectorAll('.tab-panel').forEach(p=>p.classList.remove('active'));
  document.querySelectorAll('.tab-btn').forEach(b=>b.classList.remove('active'));
  document.getElementById('tab-'+id).classList.add('active');
  btn.classList.add('active');
}

// ═══════════════════════════════
// CHART REGISTRY
// ═══════════════════════════════
const CHARTS = {};
function destroyChart(id){if(CHARTS[id]){CHARTS[id].destroy();delete CHARTS[id];}}
function mkChart(id,cfg){destroyChart(id);CHARTS[id]=new Chart(document.getElementById(id),cfg);return CHARTS[id];}

// ═══════════════════════════════
// OEE TAB CHARTS
// ═══════════════════════════════
function buildOEELineChart(){
  const cc = chartColors();
  // aggregate by line
  const lineMap = {};
  OEE.forEach(r=>{
    if(!lineMap[r.line]) lineMap[r.line]={avail:[],perf:[],qual:[],oee:[]};
    if(r.spt>0||r.rt>0){
      lineMap[r.line].avail.push(r.avail);
      lineMap[r.line].perf.push(r.perf);
      lineMap[r.line].qual.push(r.qual);
      lineMap[r.line].oee.push(r.oee);
    }
  });
  const avg = arr=>arr.length?+(arr.reduce((a,b)=>a+b,0)/arr.length).toFixed(1):0;
  const lines = Object.keys(lineMap).filter(l=>lineMap[l].oee.length);
  const lbl = lines.map(l=>l.replace(' LINE','').replace(' FLEXIBLE','').replace('ATV320C','C').replace('ATV320B','B').replace('ATV212/312','212'));
  mkChart('chartLineOEE',{
    type:'bar',
    data:{labels:lbl,datasets:[
      {label:'OEE %',data:lines.map(l=>avg(lineMap[l].oee)),backgroundColor:'rgba(79,110,247,.85)',borderRadius:3,order:1},
      {label:'Avail',data:lines.map(l=>avg(lineMap[l].avail)),type:'line',borderColor:'#34d399',backgroundColor:'transparent',tension:.3,pointRadius:3,order:0},
      {label:'Perf',data:lines.map(l=>avg(lineMap[l].perf)),type:'line',borderColor:'#f59e0b',backgroundColor:'transparent',tension:.3,pointRadius:3,order:0},
      {label:'Qual',data:lines.map(l=>avg(lineMap[l].qual)),type:'line',borderColor:'#a78bfa',backgroundColor:'transparent',tension:.3,pointRadius:3,order:0},
    ]},
    options:{responsive:true,maintainAspectRatio:false,plugins:{legend:{display:false}},
      scales:{x:{ticks:{color:cc.text,font:{size:9}},grid:{color:cc.grid}},
              y:{min:0,max:120,ticks:{color:cc.text,font:{size:9},callback:v=>v+'%'},grid:{color:cc.grid}}}}
  });
}

function buildComponentsChart(){
  const cc = chartColors();
  const validOEE = OEE.filter(r=>r.spt>0);
  const avg = key=>{
    const vals = validOEE.map(r=>r[key]).filter(v=>v>0);
    return vals.length?+(vals.reduce((a,b)=>a+b,0)/vals.length).toFixed(1):0;
  };
  mkChart('chartComponents',{
    type:'radar',
    data:{labels:['Availability','Performance','Quality','OEE'],
      datasets:[{label:'WK01 Avg',data:[avg('avail'),avg('perf'),avg('qual'),avg('oee')],
        borderColor:'#4f6ef7',backgroundColor:'rgba(79,110,247,.15)',pointBackgroundColor:'#4f6ef7',pointRadius:4}]},
    options:{responsive:true,maintainAspectRatio:false,
      scales:{r:{min:0,max:100,ticks:{color:cc.text,font:{size:9},stepSize:25,backdropColor:'transparent'},
                 grid:{color:cc.grid},pointLabels:{color:cc.text,font:{size:10}}}},
      plugins:{legend:{display:false}}}
  });
}

function buildDtLineChart(){
  const cc = chartColors();
  const topLines = ['ATV320C 3RD LINE','ATV12 2ND LINE','ATV320C 1ST LINE','ATV320C 2ND LINE',
                    'ATV212/ATV312 2ND LINE','VFS15 1ST LINE','ATV MACHINE 1ST LINE','ATS FLEXIBLE LINE'];
  const getWk = (line,wk)=>{const r=LINE_WK.find(x=>x.line===line&&x.wk===wk);return r?r.bd:0;};
  const lbl = topLines.map(l=>l.replace(' LINE','').replace(' 1ST','1').replace(' 2ND','2').replace(' 3RD','3'));
  mkChart('chartDtLine',{
    type:'bar',
    data:{labels:lbl,datasets:[
      {label:'WK01',data:topLines.map(l=>getWk(l,1)),backgroundColor:'rgba(79,110,247,.8)',borderRadius:3},
      {label:'WK02',data:topLines.map(l=>getWk(l,2)),backgroundColor:'rgba(248,113,113,.8)',borderRadius:3}
    ]},
    options:{responsive:true,maintainAspectRatio:false,plugins:{legend:{display:false}},
      scales:{x:{ticks:{color:cc.text,font:{size:9}},grid:{color:cc.grid}},
              y:{ticks:{color:cc.text,font:{size:9}},grid:{color:cc.grid}}}}
  });
}

function buildDailyChart(){
  const cc = chartColors();
  mkChart('chartDaily',{
    data:{labels:DAILY.map(r=>r.d),
      datasets:[
        {type:'bar',label:'Events',data:DAILY.map(r=>r.ev),backgroundColor:'rgba(79,110,247,.5)',yAxisID:'y2',order:2},
        {type:'line',label:'BD Hours',data:DAILY.map(r=>r.bd),borderColor:'#f87171',backgroundColor:'rgba(248,113,113,.1)',
         tension:.3,fill:true,pointRadius:4,yAxisID:'y1',order:1}
      ]},
    options:{responsive:true,maintainAspectRatio:false,plugins:{legend:{display:false}},
      scales:{
        y1:{type:'linear',position:'left',ticks:{color:'#f87171',font:{size:9}},grid:{color:cc.grid}},
        y2:{type:'linear',position:'right',ticks:{color:'#60a5fa',font:{size:9}},grid:{display:false}},
        x:{ticks:{color:cc.text,font:{size:9}},grid:{color:cc.grid}}
      }}
  });
}

// ═══════════════════════════════
// STATION TABLE
// ═══════════════════════════════
function buildStationTable(){
  const oee_cls=v=>v>=65?'bg':v>=50?'by':v>0?'br':'';
  const fmt=v=>v===0?'—':v.toFixed(2);
  const fmtp=v=>v===0?'—':v.toFixed(1)+'%';
  document.getElementById('stationBody').innerHTML = OEE.map((r,i)=>`
    <tr>
      <td class="num" style="color:var(--text-muted)">${i+1}</td>
      <td class="pri">${r.line}</td>
      <td>${r.station}</td>
      <td class="num">${fmt(r.spt)}</td>
      <td class="num">${fmt(r.dt)}</td>
      <td class="num">${fmt(r.upt)}</td>
      <td class="num">${fmt(r.rt)}</td>
      <td class="num" style="color:#34d399">${fmt(r.utGood)}</td>
      <td class="num" style="color:#f87171">${fmt(r.utBad)}</td>
      <td class="num">${fmtp(r.avail)}</td>
      <td class="num">${fmtp(r.perf)}</td>
      <td class="num">${fmtp(r.qual)}</td>
      <td class="num"><span class="badge ${oee_cls(r.oee)}">${r.oee===0?'—':r.oee.toFixed(1)+'%'}</span></td>
    </tr>`).join('');
}

// ═══════════════════════════════
// ANDON TAB
// ═══════════════════════════════
let andonWk = 'all';
function andonFilter(wk,btn){
  andonWk=wk;
  document.querySelectorAll('.fpill').forEach(p=>p.classList.remove('active'));
  btn.classList.add('active');
  buildAndonLineTable();
  updateAndonKPIs();
  buildAndonLineChart();
}

function updateAndonKPIs(){
  const wk = andonWk;
  if(wk==='all'){
    document.getElementById('a-bd').textContent='310.1h';
    document.getElementById('a-bd-sub').textContent='WK1: 100.7h · WK2: 209.5h';
    document.getElementById('a-ev').textContent='1,263';
    document.getElementById('a-ev-sub').textContent='WK1: 387 · WK2: 876 (+126%)';
    document.getElementById('a-avg').textContent='0.25h';
    document.getElementById('a-worst').textContent='ATV320C 3RD';
    document.getElementById('a-worst-sub').textContent='48.1h · 169 events';
  } else if(wk==1){
    document.getElementById('a-bd').textContent='100.7h';
    document.getElementById('a-bd-sub').textContent='Week 01 total';
    document.getElementById('a-ev').textContent='387';
    document.getElementById('a-ev-sub').textContent='Week 01 events';
    document.getElementById('a-avg').textContent='0.26h';
    document.getElementById('a-worst').textContent='ATV12 2ND';
    document.getElementById('a-worst-sub').textContent='11.4h · 60 events';
  } else {
    document.getElementById('a-bd').textContent='209.5h';
    document.getElementById('a-bd-sub').textContent='Week 02 total (+108%)';
    document.getElementById('a-ev').textContent='876';
    document.getElementById('a-ev-sub').textContent='Week 02 events');
    document.getElementById('a-avg').textContent='0.24h';
    document.getElementById('a-worst').textContent='ATV320C 3RD';
    document.getElementById('a-worst-sub').textContent='36.8h · 131 events';
  }
}

function buildAndonLineChart(){
  const cc = chartColors();
  const wk = andonWk;
  const topLines = ['ATV320C 3RD LINE','ATV212/ATV312 2ND LINE','ATS FLEXIBLE LINE',
    'ATV320C 1ST LINE','ATV12 2ND LINE','ATV MACHINE 1ST LINE','ATV320C 2ND LINE',
    'VFS15 1ST LINE','ATV630/930 1ST LINE','ATV12 1st Line','LXM32/LXM52','ATV320B 1ST LINE'];
  const lbl = topLines.map(l=>l.replace(' LINE','').replace(' 1ST','1').replace(' 2ND','2').replace(' 3RD','3').replace('ATV212/ATV312','212').replace('ATV MACHINE','MACH'));
  const getWk = (line,w)=>{const r=LINE_WK.find(x=>x.line===line&&x.wk===w);return r?r.bd:0;};

  let datasets;
  if(wk==='all'){
    datasets=[
      {label:'WK01',data:topLines.map(l=>getWk(l,1)),backgroundColor:'rgba(79,110,247,.8)',borderRadius:3},
      {label:'WK02',data:topLines.map(l=>getWk(l,2)),backgroundColor:'rgba(248,113,113,.8)',borderRadius:3}
    ];
  } else {
    datasets=[{label:`WK0${wk}`,data:topLines.map(l=>getWk(l,wk)),
      backgroundColor:wk==1?'rgba(79,110,247,.85)':'rgba(248,113,113,.85)',borderRadius:3}];
  }
  mkChart('chartAndonLine',{type:'bar',data:{labels:lbl,datasets},
    options:{responsive:true,maintainAspectRatio:false,plugins:{legend:{display:false}},
      scales:{x:{ticks:{color:cc.text,font:{size:9}},grid:{color:cc.grid}},
              y:{ticks:{color:cc.text,font:{size:9}},grid:{color:cc.grid}}}}
  });
}

function buildShiftChart(){
  const cc = chartColors();
  mkChart('chartShift',{type:'doughnut',
    data:{labels:['Shift 1','Shift 2','Shift 3'],
      datasets:[{data:[178.76,114.15,17.22],backgroundColor:['#4f6ef7','#a78bfa','#34d399'],borderWidth:0,hoverOffset:4}]},
    options:{responsive:true,maintainAspectRatio:false,cutout:'68%',
      plugins:{legend:{display:false},tooltip:{callbacks:{label:ctx=>ctx.label+': '+ctx.parsed.toFixed(1)+'h'}}}}
  });
}

function buildAndonDailyChart(){
  const cc = chartColors();
  mkChart('chartAndonDaily',{type:'line',
    data:{labels:DAILY.map(r=>r.d),datasets:[
      {label:'BD Hours',data:DAILY.map(r=>r.bd),borderColor:'#f87171',backgroundColor:'rgba(248,113,113,.12)',
       tension:.3,fill:true,pointRadius:4,pointBackgroundColor:'#f87171'}
    ]},
    options:{responsive:true,maintainAspectRatio:false,plugins:{legend:{display:false}},
      scales:{x:{ticks:{color:cc.text,font:{size:9}},grid:{color:cc.grid}},
              y:{ticks:{color:cc.text,font:{size:9}},grid:{color:cc.grid}}}}
  });
}

function buildAndonLineTable(){
  const wk = andonWk;
  const totals = {};
  LINE_WK.forEach(r=>{
    if(wk!=='all'&&r.wk!=wk) return;
    if(!totals[r.line]) totals[r.line]={ev:0,bd:0};
    totals[r.line].ev+=r.ev;
    totals[r.line].bd=+(totals[r.line].bd+r.bd).toFixed(2);
  });
  const sorted = Object.entries(totals).sort((a,b)=>b[1].bd-a[1].bd);
  const maxBD = sorted.length?sorted[0][1].bd:1;
  document.getElementById('andon-line-sub').textContent = wk==='all'?'Both weeks':`Week 0${wk}`;
  document.getElementById('andonLineBody').innerHTML = sorted.map(([line,v])=>`
    <tr>
      <td class="pri" style="max-width:160px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap">${line}</td>
      <td class="num">${v.ev}</td>
      <td class="num">
        <div style="display:flex;align-items:center;gap:6px">
          <div style="flex:1;height:4px;background:var(--border);border-radius:2px;min-width:40px">
            <div style="height:4px;border-radius:2px;background:#f87171;width:${Math.round(v.bd/maxBD*100)}%"></div>
          </div>
          <span style="font-weight:600;font-family:monospace;color:var(--text-pri);min-width:36px;text-align:right">${v.bd.toFixed(1)}</span>
        </div>
      </td>
    </tr>`).join('');
}

// ═══════════════════════════════
// ISSUE TAB
// ═══════════════════════════════
function buildIssueBar(){
  const cc = chartColors();
  mkChart('chartIssueBar',{type:'bar',
    data:{labels:ISSUES.map(r=>r.issue),datasets:[
      {label:'BD Hours',data:ISSUES.map(r=>r.bd),backgroundColor:'rgba(79,110,247,.8)',borderRadius:3},
      {label:'Events',data:ISSUES.map(r=>r.ev),backgroundColor:'rgba(167,139,250,.6)',borderRadius:3}
    ]},
    options:{indexAxis:'y',responsive:true,maintainAspectRatio:false,plugins:{legend:{display:false}},
      scales:{x:{ticks:{color:cc.text,font:{size:9}},grid:{color:cc.grid}},
              y:{ticks:{color:cc.text,font:{size:9}},grid:{display:false}}}}
  });
}

function buildIssuePie(){
  mkChart('chartIssuePie',{type:'doughnut',
    data:{labels:ISSUES.map(r=>r.issue),
      datasets:[{data:ISSUES.map(r=>r.ev),
        backgroundColor:['#4f6ef7','#f87171','#f59e0b','#34d399','#a78bfa','#fb923c','#38bdf8','#818cf8','#e879f9','#4ade80','#fbbf24','#f472b6','#22d3ee','#a3e635'],
        borderWidth:0,hoverOffset:4}]},
    options:{responsive:true,maintainAspectRatio:false,cutout:'55%',
      plugins:{legend:{display:false},tooltip:{callbacks:{label:ctx=>ctx.label+': '+ctx.parsed+' events'}}}}
  });
}

function buildIssueMatrix(){
  // aggregate ILW: line × issue → total bd
  const lineSet = new Set(), issueSet = new Set();
  const mat = {};
  ILW.forEach(([line,issue,wk,ev,bd])=>{
    lineSet.add(line);
    issueSet.add(issue);
    const k = `${line}||${issue}`;
    mat[k] = (mat[k]||0)+bd;
  });
  const lines = [...lineSet];
  const issues = [...issueSet];

  const head = document.getElementById('issueMatHead');
  const body = document.getElementById('issueMatBody');

  head.innerHTML = '<tr><th>Line</th>'+issues.map(i=>`<th class="num" style="min-width:72px">${i.replace(' Issue','').replace(' - ','<br>').replace(' & ',' &<br>')}</th>`).join('')+'<th class="num">Total</th></tr>';

  const maxBD = Math.max(...Object.values(mat));
  body.innerHTML = lines.map(line=>{
    const cells = issues.map(issue=>{
      const v = mat[`${line}||${issue}`]||0;
      if(!v) return '<td class="num" style="color:var(--text-muted)">—</td>';
      const pct = Math.round(v/maxBD*100);
      const col = v>=5?'#f87171':v>=2?'#f59e0b':'#4f6ef7';
      return `<td class="num"><span style="display:inline-block;padding:2px 5px;border-radius:3px;font-size:10px;font-weight:600;background:${col}22;color:${col}">${v.toFixed(1)}</span></td>`;
    }).join('');
    const total = issues.reduce((s,issue)=>s+(mat[`${line}||${issue}`]||0),0);
    return `<tr><td class="pri" style="white-space:nowrap">${line}</td>${cells}<td class="num-hi">${total.toFixed(1)}</td></tr>`;
  }).join('');
}

// ═══════════════════════════════
// INCIDENTS TABLE
// ═══════════════════════════════
function buildIncidents(){
  const badgeCls=bd=>bd>=3?'br':bd>=1?'by':'bb';
  document.getElementById('incidentBody').innerHTML = INCIDENTS.map((r,i)=>`
    <tr>
      <td class="num" style="color:var(--text-muted)">${i+1}</td>
      <td><span class="badge bb">WK0${r.wk}</span></td>
      <td style="white-space:nowrap;color:var(--text-muted)">${r.d}</td>
      <td class="pri" style="max-width:170px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap">${r.line}</td>
      <td style="color:var(--text-sec)">${r.issue}</td>
      <td class="num">${r.sh}</td>
      <td class="num"><span class="badge ${badgeCls(r.bd)}">${r.bd.toFixed(2)}h</span></td>
      <td style="color:var(--text-muted);font-size:10px;max-width:220px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap">${r.c}</td>
    </tr>`).join('');
}

// ═══════════════════════════════
// REBUILD ALL
// ═══════════════════════════════
function rebuildAllCharts(){
  buildOEELineChart();
  buildComponentsChart();
  buildDtLineChart();
  buildDailyChart();
  buildAndonLineChart();
  buildShiftChart();
  buildAndonDailyChart();
  buildIssueBar();
  buildIssuePie();
}

// ═══════════════════════════════
// INIT
// ═══════════════════════════════
window.addEventListener('DOMContentLoaded',()=>{
  initFilterDropdowns();
  rebuildAllCharts();
  buildStationTable();
  buildAndonLineTable();
  buildIssueMatrix();
  buildIncidents();
});
</script>
</body>
</html>
