<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="DashboardOEE.aspx.vb" Inherits="WebCRUD.DashboardOEE" EnableEventValidation="false" %>
<!DOCTYPE html>
<html id="htmlRoot" runat="server">
<head runat="server">
<meta charset="utf-8"/>
<meta name="viewport" content="width=device-width,initial-scale=1.0"/>
<title>OEE Dashboard | Schneider Electric – Batam</title>
<link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&family=JetBrains+Mono:wght@400;500&display=swap" rel="stylesheet"/>
<link href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:opsz,wght,FILL,GRAD@20..48,100..700,0..1,-50..200" rel="stylesheet"/>
<script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.1/dist/chart.umd.min.js"></script>
<style>
/* ── TOKENS ── */
:root{
  --bg:#0b1326;--bg-dim:#060e20;
  --s0:#0b1326;--s1:#131b2e;--s2:#171f33;--s3:#222a3d;--s4:#2d3449;
  --on:#dae2fd;--muted:#8b96b0;
  --border:rgba(255,255,255,.07);--border-hi:rgba(149,211,186,.45);
  --primary:#95d3ba;--primary-dim:#4edea3;--primary-c:#064e3b;
  --secondary:#4edea3;--tertiary:#f59e0b;--blue:#60a5fa;
  --err:#ef4444;--ok:#10b981;
  --r:0.5rem;--rlg:1rem;--rsm:0.25rem;
}
html.light{
  --bg:#f0f4f8;--bg-dim:#e2e8f0;
  --s0:#f0f4f8;--s1:#f8fafc;--s2:#fff;--s3:#f1f5f9;--s4:#e2e8f0;
  --on:#0f172a;--muted:#64748b;
  --border:rgba(0,0,0,.07);--border-hi:rgba(6,78,59,.35);
  --primary:#064e3b;--primary-dim:#059669;--primary-c:#d1fae5;
  --secondary:#047857;--tertiary:#b45309;--blue:#2563eb;
  --err:#dc2626;--ok:#059669;
}
*,*::before,*::after{box-sizing:border-box;margin:0;padding:0;}
html,body{height:100%;}
body{font-family:'Plus Jakarta Sans',sans-serif;background:var(--bg);color:var(--on);transition:background .25s,color .25s;overflow-x:hidden;}
.mono{font-family:'JetBrains Mono',monospace;letter-spacing:.04em;}

/* ── TOPBAR ── */
.topbar{
  position:sticky;top:0;z-index:200;
  height:56px;background:var(--s1);border-bottom:1px solid var(--border);
  display:flex;align-items:center;justify-content:space-between;
  padding:0 28px;gap:16px;
}
.brand{display:flex;align-items:center;gap:10px;flex-shrink:0;}
.brand-icon{font-size:22px;color:var(--primary);}
.brand-name{font-size:14px;font-weight:700;color:var(--primary);letter-spacing:-.01em;}
.brand-sub{font-size:10px;color:var(--muted);font-family:'JetBrains Mono',monospace;text-transform:uppercase;letter-spacing:.06em;}
.nav-tabs{display:flex;align-items:center;gap:2px;flex:1;padding:0 24px;}
.nav-tab{
  padding:6px 14px;border-radius:var(--r);font-size:13px;font-weight:500;
  color:var(--muted);cursor:pointer;border:none;background:transparent;
  display:flex;align-items:center;gap:6px;transition:all .15s;white-space:nowrap;
}
.nav-tab:hover{background:var(--s3);color:var(--on);}
.nav-tab.active{background:var(--primary-c);color:var(--primary);font-weight:600;}
.nav-tab .material-symbols-outlined{font-size:16px;}
.topbar-right{display:flex;align-items:center;gap:8px;flex-shrink:0;}
.btn-icon{
  display:flex;align-items:center;gap:6px;padding:6px 14px;
  border-radius:var(--r);border:1px solid var(--border);background:var(--s3);
  color:var(--muted);font-size:12px;font-weight:500;cursor:pointer;
  transition:all .2s;white-space:nowrap;
}
.btn-icon:hover{border-color:var(--border-hi);color:var(--on);}
.btn-icon .material-symbols-outlined{font-size:15px;}

/* ── PAGE ── */
.page{padding:20px 28px 40px;}

/* ── FILTER BAR ── */
.filter-card{
  background:var(--s2);border:1px solid var(--border);border-radius:var(--rlg);
  padding:14px 20px;display:flex;flex-wrap:wrap;gap:12px;align-items:flex-end;
  margin-bottom:22px;
}
.fg{display:flex;flex-direction:column;gap:4px;}
.fg label{font-family:'JetBrains Mono',monospace;font-size:10px;font-weight:500;text-transform:uppercase;letter-spacing:.08em;color:var(--muted);}
.fg select,.fg input[type=date]{
  background:var(--s3);border:1px solid var(--border);border-radius:var(--r);
  color:var(--on);font-family:'Plus Jakarta Sans',sans-serif;font-size:13px;
  padding:7px 12px;min-width:130px;outline:none;
  transition:border .2s;appearance:none;cursor:pointer;
}
.fg select:focus,.fg input[type=date]:focus{border-color:var(--primary);}
.btn-load{
  background:var(--primary-c);color:var(--primary);border:1px solid var(--border-hi);
  border-radius:var(--r);padding:8px 22px;font-size:13px;font-weight:700;
  cursor:pointer;height:36px;transition:all .15s;white-space:nowrap;
}
.btn-load:hover{background:var(--primary);color:#fff;}
.btn-process{
  background:transparent;color:var(--muted);border:1px solid var(--border);
  border-radius:var(--r);padding:8px 16px;font-size:13px;font-weight:500;
  cursor:pointer;height:36px;transition:all .15s;white-space:nowrap;
}
.btn-process:hover{border-color:var(--border-hi);color:var(--on);}

/* ── SECTION LABEL ── */
.sec-label{
  font-family:'JetBrains Mono',monospace;font-size:10px;font-weight:500;
  text-transform:uppercase;letter-spacing:.1em;color:var(--muted);
  margin-bottom:12px;
}

/* ── KPI GRID ── */
.kpi-grid{display:grid;grid-template-columns:repeat(4,1fr);gap:14px;margin-bottom:22px;}
.kpi{
  background:var(--s2);border:1px solid var(--border);border-radius:var(--rlg);
  padding:18px 20px;position:relative;overflow:hidden;
  transition:border .2s,transform .15s;
}
.kpi:hover{border-color:var(--border-hi);transform:translateY(-1px);}
.kpi::before{content:'';position:absolute;top:0;left:0;right:0;height:3px;border-radius:var(--rlg) var(--rlg) 0 0;}
.kpi-oee::before{background:var(--primary);}
.kpi-avail::before{background:var(--secondary);}
.kpi-perf::before{background:var(--tertiary);}
.kpi-qual::before{background:var(--blue);}
.kpi-hd{display:flex;justify-content:space-between;align-items:center;margin-bottom:10px;}
.kpi-lbl{font-family:'JetBrains Mono',monospace;font-size:10px;font-weight:500;text-transform:uppercase;letter-spacing:.08em;color:var(--muted);}
.kpi-ico{font-size:18px;}
.kpi-oee .kpi-ico{color:var(--primary);}
.kpi-avail .kpi-ico{color:var(--secondary);}
.kpi-perf .kpi-ico{color:var(--tertiary);}
.kpi-qual .kpi-ico{color:var(--blue);}
.kpi-val{font-size:38px;font-weight:700;line-height:1;letter-spacing:-.02em;margin-bottom:4px;}
.kpi-oee .kpi-val{color:var(--primary);}
.kpi-avail .kpi-val{color:var(--secondary);}
.kpi-perf .kpi-val{color:var(--tertiary);}
.kpi-qual .kpi-val{color:var(--blue);}
.kpi-meta{font-size:11px;color:var(--muted);margin-bottom:10px;display:flex;gap:10px;flex-wrap:wrap;}
.kpi-meta span{display:flex;align-items:center;gap:3px;}
.kpi-track{height:4px;background:var(--s4);border-radius:99px;overflow:hidden;}
.kpi-fill{height:100%;border-radius:99px;transition:width .8s ease;}
.kpi-oee .kpi-fill{background:var(--primary);}
.kpi-avail .kpi-fill{background:var(--secondary);}
.kpi-perf .kpi-fill{background:var(--tertiary);}
.kpi-qual .kpi-fill{background:var(--blue);}

/* ── SUMMARY ROW ── */
.summary-row{display:grid;grid-template-columns:repeat(6,1fr);gap:10px;margin-bottom:22px;}
.sum-card{
  background:var(--s2);border:1px solid var(--border);border-radius:var(--r);
  padding:12px 14px;
}
.sum-lbl{font-family:'JetBrains Mono',monospace;font-size:9px;text-transform:uppercase;letter-spacing:.08em;color:var(--muted);margin-bottom:4px;}
.sum-val{font-size:18px;font-weight:700;color:var(--on);}
.sum-unit{font-size:10px;color:var(--muted);font-family:'JetBrains Mono',monospace;}

/* ── CHART GRID ── */
.chart-grid{display:grid;grid-template-columns:3fr 2fr;gap:14px;margin-bottom:22px;}
.card{background:var(--s2);border:1px solid var(--border);border-radius:var(--rlg);padding:18px 20px;transition:background .25s;}
.card-hd{display:flex;justify-content:space-between;align-items:flex-start;margin-bottom:16px;}
.card-title{font-size:14px;font-weight:600;}
.card-sub{font-size:11px;color:var(--muted);margin-top:2px;}
.chart-wrap{position:relative;height:260px;}

/* ── DOWNTIME FULL ── */
.dt-grid{display:grid;grid-template-columns:1fr 1fr;gap:14px;margin-bottom:22px;}
.dt-bar-list{display:flex;flex-direction:column;gap:10px;}
.dt-item-hd{display:flex;justify-content:space-between;margin-bottom:4px;}
.dt-name{font-size:12px;color:var(--on);}
.dt-val{font-family:'JetBrains Mono',monospace;font-size:11px;color:var(--muted);}
.dt-track{height:6px;background:var(--s4);border-radius:99px;overflow:hidden;}
.dt-fill{height:100%;border-radius:99px;transition:width .8s;}

/* ── ANDON TABLE ── */
.tbl-card{background:var(--s2);border:1px solid var(--border);border-radius:var(--rlg);overflow:hidden;margin-bottom:22px;}
.tbl-hd{padding:14px 20px;border-bottom:1px solid var(--border);display:flex;justify-content:space-between;align-items:center;}
.tbl-resp{overflow-x:auto;max-height:340px;overflow-y:auto;}
table.gt{width:100%;border-collapse:collapse;}
table.gt thead tr{background:var(--s3);position:sticky;top:0;z-index:1;}
table.gt th{
  padding:9px 14px;font-family:'JetBrains Mono',monospace;font-size:10px;
  font-weight:500;text-transform:uppercase;letter-spacing:.07em;color:var(--muted);
  text-align:left;white-space:nowrap;border-bottom:1px solid var(--border);
}
table.gt td{
  padding:9px 14px;font-size:12.5px;color:var(--on);
  border-bottom:1px solid var(--border);
}
table.gt tbody tr:last-child td{border-bottom:none;}
table.gt tbody tr:hover{background:var(--s3);}

/* ── BADGES ── */
.badge{display:inline-flex;align-items:center;padding:2px 8px;border-radius:99px;font-family:'JetBrains Mono',monospace;font-size:10px;font-weight:600;}
.b-ok{background:rgba(16,185,129,.15);color:#10b981;}
.b-warn{background:rgba(245,158,11,.15);color:#f59e0b;}
.b-bad{background:rgba(239,68,68,.15);color:#ef4444;}
.b-neu{background:var(--s4);color:var(--muted);}

/* ── MINI OEE BAR in table ── */
.oee-cell{display:flex;align-items:center;gap:7px;}
.oee-mini-track{flex:1;height:5px;background:var(--s4);border-radius:99px;overflow:hidden;min-width:50px;}
.oee-mini-fill{height:100%;border-radius:99px;}

/* ── DOTS ── */
.dot{display:inline-block;width:7px;height:7px;border-radius:50%;margin-right:4px;}
.dot-ok{background:var(--ok);}
.dot-warn{background:var(--tertiary);}
.dot-bad{background:var(--err);}

/* ── LOADING ── */
#loadingOverlay{
  position:fixed;inset:0;background:rgba(11,19,38,.75);
  display:none;align-items:center;justify-content:center;z-index:9999;
  backdrop-filter:blur(4px);
}
html.light #loadingOverlay{background:rgba(240,244,248,.75);}
.spinner{width:40px;height:40px;border:3px solid var(--s4);border-top-color:var(--primary);border-radius:50%;animation:spin .7s linear infinite;}
@keyframes spin{to{transform:rotate(360deg);}}

/* ── AMBIENT ── */
.ambient{pointer-events:none;position:fixed;inset:0;z-index:-1;overflow:hidden;}
.ab{position:absolute;border-radius:50%;filter:blur(110px);opacity:.06;}
.ab1{width:500px;height:500px;background:var(--primary);top:-120px;right:-100px;}
.ab2{width:400px;height:400px;background:var(--secondary);bottom:-80px;left:-80px;}
html.light .ab{opacity:.03;}

/* ── EMPTY STATE ── */
.empty{text-align:center;padding:48px 24px;color:var(--muted);}
.empty .material-symbols-outlined{font-size:36px;display:block;margin-bottom:8px;}
.empty p{font-size:13px;}

/* ── TOAST ── */
#toast{
  position:fixed;bottom:24px;right:24px;z-index:9999;
  background:var(--s3);border:1px solid var(--border);border-radius:var(--r);
  padding:12px 18px;font-size:13px;display:none;align-items:center;gap:10px;
  box-shadow:0 8px 32px rgba(0,0,0,.3);max-width:360px;
}
#toast .material-symbols-outlined{font-size:18px;}
#toast.ok{border-color:rgba(16,185,129,.4);color:var(--ok);}
#toast.err{border-color:rgba(239,68,68,.4);color:var(--err);}

/* ── SCROLLBAR ── */
::-webkit-scrollbar{width:5px;height:5px;}
::-webkit-scrollbar-track{background:var(--bg-dim);}
::-webkit-scrollbar-thumb{background:var(--s4);border-radius:99px;}

/* ── RESPONSIVE ── */
@media(max-width:1100px){
  .kpi-grid{grid-template-columns:repeat(2,1fr);}
  .chart-grid{grid-template-columns:1fr;}
  .dt-grid{grid-template-columns:1fr;}
  .summary-row{grid-template-columns:repeat(3,1fr);}
}
@media(max-width:640px){
  .kpi-grid{grid-template-columns:1fr 1fr;}
  .nav-tabs{display:none;}
  .topbar{padding:0 16px;}
  .page{padding:14px 16px 40px;}
  .summary-row{grid-template-columns:repeat(2,1fr);}
}
</style>
</head>
<body>
<form id="frmMain" runat="server">
<asp:ScriptManager ID="sm" runat="server" EnablePageMethods="true"/>

<!-- Ambient -->
<div class="ambient"><div class="ab ab1"></div><div class="ab ab2"></div></div>

<!-- Loading -->
<div id="loadingOverlay">
  <div style="text-align:center">
    <div class="spinner"></div>
    <p style="margin-top:12px;font-size:12px;color:var(--muted);font-family:'JetBrains Mono',monospace;" id="loadingMsg">Processing data...</p>
  </div>
</div>

<!-- Toast -->
<div id="toast"><span class="material-symbols-outlined" id="toastIcon">info</span><span id="toastMsg"></span></div>

<!-- ══ TOPBAR ══ -->
<header class="topbar">
  <div class="brand">
    <span class="brand-icon">⚡</span>
    <div>
      <div class="brand-name">OEE Dashboard</div>
      <div class="brand-sub">Schneider Electric · Batam</div>
    </div>
  </div>

  <nav class="nav-tabs">
    <button class="nav-tab active" onclick="scrollTo('secOverview')" id="tab-overview">
      <span class="material-symbols-outlined">dashboard</span>Overview
    </button>
    <button class="nav-tab" onclick="scrollTo('secTrend')" id="tab-trend">
      <span class="material-symbols-outlined">show_chart</span>OEE Trend
    </button>
    <button class="nav-tab" onclick="scrollTo('secDowntime')" id="tab-downtime">
      <span class="material-symbols-outlined">warning</span>Downtime
    </button>
    <button class="nav-tab" onclick="scrollTo('secStation')" id="tab-station">
      <span class="material-symbols-outlined">table_chart</span>Station Detail
    </button>
  </nav>

  <div class="topbar-right">
    <span id="lastUpdated" class="mono" style="font-size:10px;color:var(--muted);"></span>
    <button class="btn-icon" onclick="toggleTheme()">
      <span class="material-symbols-outlined" id="themeIcon">light_mode</span>
      <span id="themeLabel">Light</span>
    </button>
    <button class="btn-icon" onclick="exportCSV()">
      <span class="material-symbols-outlined">download</span>Export
    </button>
  </div>
</header>

<!-- ══ PAGE ══ -->
<div class="page">

  <!-- FILTER -->
  <div class="filter-card">
    <div class="fg">
      <label>Date From</label>
      <asp:TextBox ID="txtDateFrom" runat="server" TextMode="Date"/>
    </div>
    <div class="fg">
      <label>Date To</label>
      <asp:TextBox ID="txtDateTo" runat="server" TextMode="Date"/>
    </div>
    <div class="fg">
      <label>Sector</label>
      <asp:DropDownList ID="ddlSector" runat="server">
        <asp:ListItem Value="">All Sectors</asp:ListItem>
        <asp:ListItem Value="DRIVE">DRIVE</asp:ListItem>
        <asp:ListItem Value="AUTO">AUTO</asp:ListItem>
      </asp:DropDownList>
    </div>
    <div class="fg">
      <label>Line</label>
      <asp:DropDownList ID="ddlLine" runat="server">
        <asp:ListItem Value="">All Lines</asp:ListItem>
      </asp:DropDownList>
    </div>
    <div class="fg">
      <label>Station</label>
      <asp:DropDownList ID="ddlStation" runat="server">
        <asp:ListItem Value="">All Stations</asp:ListItem>
      </asp:DropDownList>
    </div>
    <div style="display:flex;gap:8px;align-self:flex-end;">
      <asp:Button ID="btnLoad" runat="server" Text="Load" CssClass="btn-load"
        OnClick="btnLoad_Click" OnClientClick="showLoading('Loading data...');"/>
      <asp:Button ID="btnProcess" runat="server" Text="Process OEE" CssClass="btn-process"
        OnClick="btnProcess_Click" OnClientClick="return confirmProcess();"/>
    </div>
  </div>

  <!-- ══ SECTION: OVERVIEW ══ -->
  <div id="secOverview">

    <!-- KPI CARDS -->
    <p class="sec-label">Key Performance Indicators</p>
    <div class="kpi-grid" style="margin-bottom:14px;">
      <div class="kpi kpi-oee">
        <div class="kpi-hd"><span class="kpi-lbl">Overall OEE</span><span class="material-symbols-outlined kpi-ico">assessment</span></div>
        <div class="kpi-val" id="kOEE">—</div>
        <div class="kpi-meta">
          <span>Target: <b id="kOEEtgt">—</b></span>
          <span id="kOEEdiff" style="display:none;"></span>
        </div>
        <div class="kpi-track"><div class="kpi-fill" id="kOEEbar" style="width:0%"></div></div>
      </div>
      <div class="kpi kpi-avail">
        <div class="kpi-hd"><span class="kpi-lbl">Availability</span><span class="material-symbols-outlined kpi-ico">timer</span></div>
        <div class="kpi-val" id="kAvail">—</div>
        <div class="kpi-meta">
          <span>Target: <b id="kAvailtgt">—</b></span>
          <span>SPT: <b id="kSPT">—</b> min</span>
        </div>
        <div class="kpi-track"><div class="kpi-fill" id="kAvailbar" style="width:0%"></div></div>
      </div>
      <div class="kpi kpi-perf">
        <div class="kpi-hd"><span class="kpi-lbl">Performance</span><span class="material-symbols-outlined kpi-ico">bolt</span></div>
        <div class="kpi-val" id="kPerf">—</div>
        <div class="kpi-meta">
          <span>Target: <b id="kPerftgt">—</b></span>
          <span>UPT: <b id="kUPT">—</b> min</span>
        </div>
        <div class="kpi-track"><div class="kpi-fill" id="kPerfbar" style="width:0%"></div></div>
      </div>
      <div class="kpi kpi-qual">
        <div class="kpi-hd"><span class="kpi-lbl">Quality</span><span class="material-symbols-outlined kpi-ico">verified</span></div>
        <div class="kpi-val" id="kQual">—</div>
        <div class="kpi-meta">
          <span>Target: <b id="kQualtgt">—</b></span>
          <span>FPY: <b id="kFPY">—</b></span>
        </div>
        <div class="kpi-track"><div class="kpi-fill" id="kQualbar" style="width:0%"></div></div>
      </div>
    </div>

    <!-- SUMMARY ROW -->
    <div class="summary-row" style="margin-bottom:22px;">
      <div class="sum-card">
        <div class="sum-lbl">Total SPT</div>
        <div class="sum-val" id="sTotalSPT">—</div>
        <div class="sum-unit">minutes</div>
      </div>
      <div class="sum-card">
        <div class="sum-lbl">Total Downtime</div>
        <div class="sum-val" id="sTotalDT" style="color:var(--err);">—</div>
        <div class="sum-unit">minutes (all andon)</div>
      </div>
      <div class="sum-card">
        <div class="sum-lbl">Total UPT</div>
        <div class="sum-val" id="sTotalUPT">—</div>
        <div class="sum-unit">minutes</div>
      </div>
      <div class="sum-card">
        <div class="sum-lbl">Good Parts</div>
        <div class="sum-val" id="sGood" style="color:var(--ok);">—</div>
        <div class="sum-unit">units (Pass)</div>
      </div>
      <div class="sum-card">
        <div class="sum-lbl">Bad Parts</div>
        <div class="sum-val" id="sBad" style="color:var(--err);">—</div>
        <div class="sum-unit">units (Fail)</div>
      </div>
      <div class="sum-card">
        <div class="sum-lbl">Andon Events</div>
        <div class="sum-val" id="sEvents">—</div>
        <div class="sum-unit">total events</div>
      </div>
    </div>
  </div>

  <!-- ══ SECTION: TREND ══ -->
  <div id="secTrend">
    <p class="sec-label">OEE Trend</p>
    <div class="chart-grid">
      <!-- Trend Line Chart -->
      <div class="card">
        <div class="card-hd">
          <div>
            <div class="card-title">Daily OEE Trend</div>
            <div class="card-sub">Availability · Performance · Quality per day</div>
          </div>
          <div style="display:flex;gap:10px;align-items:center;">
            <span class="mono" style="font-size:10px;color:var(--primary);display:flex;align-items:center;gap:3px;"><span style="width:12px;height:2px;background:var(--primary);display:inline-block;border-radius:99px;"></span>OEE</span>
            <span class="mono" style="font-size:10px;color:var(--secondary);display:flex;align-items:center;gap:3px;"><span style="width:12px;height:2px;background:var(--secondary);display:inline-block;border-radius:99px;"></span>Avail</span>
            <span class="mono" style="font-size:10px;color:var(--tertiary);display:flex;align-items:center;gap:3px;"><span style="width:12px;height:2px;background:var(--tertiary);display:inline-block;border-radius:99px;"></span>Perf</span>
            <span class="mono" style="font-size:10px;color:var(--blue);display:flex;align-items:center;gap:3px;"><span style="width:12px;height:2px;background:var(--blue);display:inline-block;border-radius:99px;"></span>Qual</span>
          </div>
        </div>
        <div class="chart-wrap"><canvas id="chartTrend"></canvas></div>
      </div>
      <!-- OEE by Line Bar Chart -->
      <div class="card">
        <div class="card-hd">
          <div>
            <div class="card-title">OEE by Line</div>
            <div class="card-sub">Average OEE per production line</div>
          </div>
        </div>
        <div class="chart-wrap"><canvas id="chartLine"></canvas></div>
      </div>
    </div>

    <!-- Downtime Trend Chart -->
    <div class="card" style="margin-bottom:22px;">
      <div class="card-hd">
        <div>
          <div class="card-title">Downtime Trend</div>
          <div class="card-sub">All Andon events — daily total downtime (minutes)</div>
        </div>
      </div>
      <div class="chart-wrap"><canvas id="chartDTTrend"></canvas></div>
    </div>
  </div>

  <!-- ══ SECTION: DOWNTIME ══ -->
  <div id="secDowntime">
    <p class="sec-label">Downtime Analysis — All Andon</p>
    <div class="dt-grid">
      <!-- Top issues bar -->
      <div class="card">
        <div class="card-hd">
          <div><div class="card-title">Top Downtime Issues</div><div class="card-sub">By total minutes</div></div>
        </div>
        <div class="dt-bar-list" id="dtBarList">
          <div class="empty"><span class="material-symbols-outlined">bar_chart</span><p>Process OEE first</p></div>
        </div>
      </div>
      <!-- Donut chart -->
      <div class="card">
        <div class="card-hd">
          <div><div class="card-title">Issue Distribution</div><div class="card-sub">Share of total downtime</div></div>
        </div>
        <div class="chart-wrap"><canvas id="chartDTDonut"></canvas></div>
      </div>
    </div>

    <!-- Andon Detail Table -->
    <div class="tbl-card">
      <div class="tbl-hd">
        <div><div class="card-title">Andon Event Log</div><div class="card-sub">All andon events in selected period</div></div>
        <span class="mono" style="font-size:11px;color:var(--muted);" id="dtEventCount"></span>
      </div>
      <div class="tbl-resp">
        <asp:Literal ID="litAndon" runat="server"/>
      </div>
    </div>
  </div>

  <!-- ══ SECTION: STATION ══ -->
  <div id="secStation">
    <p class="sec-label">Station Detail — OEE Breakdown</p>

    <!-- Station OEE heatmap / bar -->
    <div class="card" style="margin-bottom:14px;">
      <div class="card-hd">
        <div><div class="card-title">OEE per Station</div><div class="card-sub">Availability uses Tester Andon only (IssueId 8 & 9)</div></div>
        <div style="display:flex;gap:10px;align-items:center;">
          <span><span class="dot dot-ok"></span><span style="font-size:11px;color:var(--muted);">≥85%</span></span>
          <span><span class="dot dot-warn"></span><span style="font-size:11px;color:var(--muted);">70–85%</span></span>
          <span><span class="dot dot-bad"></span><span style="font-size:11px;color:var(--muted);">&lt;70%</span></span>
        </div>
      </div>
      <div class="chart-wrap" style="height:200px;"><canvas id="chartStation"></canvas></div>
    </div>

    <!-- Station Detail Table -->
    <div class="tbl-card">
      <div class="tbl-hd">
        <div><div class="card-title">Station Detail Table</div><div class="card-sub">Full OEE metrics per station per date</div></div>
        <span class="mono" style="font-size:11px;color:var(--muted);" id="stationRowCount"></span>
      </div>
      <div class="tbl-resp">
        <asp:Literal ID="litTable" runat="server"/>
      </div>
    </div>
  </div>

</div><!-- /page -->

<!-- Hidden data fields -->
<asp:HiddenField ID="hfKpi"      runat="server"/>
<asp:HiddenField ID="hfTrend"    runat="server"/>
<asp:HiddenField ID="hfDTBars"   runat="server"/>
<asp:HiddenField ID="hfDTDonut"  runat="server"/>
<asp:HiddenField ID="hfDTTrend"  runat="server"/>
<asp:HiddenField ID="hfLineBar"  runat="server"/>
<asp:HiddenField ID="hfStation"  runat="server"/>
<asp:HiddenField ID="hfSummary"  runat="server"/>

</form>

<script>
    /* ══ THEME ══ */
    const html = document.getElementById('htmlRoot');
    let dark = true;
    (function () {
        const s = localStorage.getItem('oee-theme') || 'dark';
        dark = s === 'dark';
        html.className = dark ? '' : 'light';
        document.getElementById('themeIcon').textContent = dark ? 'light_mode' : 'dark_mode';
        document.getElementById('themeLabel').textContent = dark ? 'Light' : 'Dark';
    })();
    function toggleTheme() {
        dark = !dark;
        html.className = dark ? '' : 'light';
        document.getElementById('themeIcon').textContent = dark ? 'light_mode' : 'dark_mode';
        document.getElementById('themeLabel').textContent = dark ? 'Light' : 'Dark';
        localStorage.setItem('oee-theme', dark ? 'dark' : 'light');
        rebuildAllCharts();
    }

    /* ══ NAV SCROLL ══ */
    function scrollTo(id) {
        document.getElementById(id).scrollIntoView({ behavior: 'smooth', block: 'start' });
        document.querySelectorAll('.nav-tab').forEach(t => t.classList.remove('active'));
        const map = { secOverview: 'tab-overview', secTrend: 'tab-trend', secDowntime: 'tab-downtime', secStation: 'tab-station' };
        if (map[id]) document.getElementById(map[id]).classList.add('active');
    }

    /* ══ LOADING / TOAST ══ */
    function showLoading(msg) {
        document.getElementById('loadingMsg').textContent = msg || 'Processing...';
        document.getElementById('loadingOverlay').style.display = 'flex';
    }
    function hideLoading() { document.getElementById('loadingOverlay').style.display = 'none'; }
    function toast(msg, type) {
        const el = document.getElementById('toast');
        const ic = document.getElementById('toastIcon');
        el.className = type || '';
        ic.textContent = type === 'ok' ? 'check_circle' : type === 'err' ? 'error' : 'info';
        document.getElementById('toastMsg').textContent = msg;
        el.style.display = 'flex';
        setTimeout(() => el.style.display = 'none', 4000);
    }
    function confirmProcess() {
        if (!confirm('Process & save OEE data for selected date range?\nThis will write to OEE_Daily table.')) return false;
        showLoading('Calculating OEE...');
        return true;
    }

    /* ══ CHARTS ══ */
    const charts = {};
    function gc(v) { return getComputedStyle(document.documentElement).getPropertyValue(v).trim(); }
    function chOpts(isDk) {
        return {
            grid: isDk ? 'rgba(255,255,255,.05)' : 'rgba(0,0,0,.06)',
            tick: isDk ? '#8b96b0' : '#64748b',
            tt: { bg: isDk ? '#171f33' : '#fff', title: isDk ? '#dae2fd' : '#0f172a', body: isDk ? '#8b96b0' : '#64748b', border: isDk ? 'rgba(255,255,255,.07)' : 'rgba(0,0,0,.07)' }
        };
    }

    function buildTrend(d) {
        const ctx = document.getElementById('chartTrend');
        if (!ctx) return;
        if (charts.trend) charts.trend.destroy();
        const o = chOpts(dark);
        charts.trend = new Chart(ctx, {
            type: 'line',
            data: {
                labels: d.labels, datasets: [
                    { label: 'OEE', data: d.oee, borderColor: '#95d3ba', backgroundColor: 'rgba(149,211,186,.08)', borderWidth: 2.5, tension: .4, fill: true, pointRadius: 3, pointHoverRadius: 6 },
                    { label: 'Availability', data: d.avail, borderColor: '#4edea3', borderWidth: 1.5, tension: .4, fill: false, pointRadius: 2, borderDash: [4, 3] },
                    { label: 'Performance', data: d.perf, borderColor: '#f59e0b', borderWidth: 1.5, tension: .4, fill: false, pointRadius: 2, borderDash: [4, 3] },
                    { label: 'Quality', data: d.quality, borderColor: '#60a5fa', borderWidth: 1.5, tension: .4, fill: false, pointRadius: 2, borderDash: [4, 3] }
                ]
            },
            options: {
                responsive: true, maintainAspectRatio: false,
                interaction: { mode: 'index', intersect: false },
                plugins: { legend: { display: false }, tooltip: { backgroundColor: o.tt.bg, titleColor: o.tt.title, bodyColor: o.tt.body, borderColor: o.tt.border, borderWidth: 1, callbacks: { label: c => ` ${c.dataset.label}: ${c.parsed.y.toFixed(1)}%` } } },
                scales: {
                    x: { grid: { color: o.grid }, ticks: { color: o.tick, font: { family: 'JetBrains Mono', size: 10 } } },
                    y: { min: 0, max: 100, grid: { color: o.grid }, ticks: { color: o.tick, font: { family: 'JetBrains Mono', size: 10 }, callback: v => v + '%' } }
                }
            }
        });
    }

    function buildLineBar(d) {
        const ctx = document.getElementById('chartLine');
        if (!ctx) return;
        if (charts.line) charts.line.destroy();
        const o = chOpts(dark);
        charts.line = new Chart(ctx, {
            type: 'bar',
            data: {
                labels: d.labels, datasets: [
                    { label: 'OEE%', data: d.oee, backgroundColor: 'rgba(149,211,186,.7)', borderColor: '#95d3ba', borderWidth: 1, borderRadius: 4 },
                    { label: 'Avail%', data: d.avail, backgroundColor: 'rgba(78,222,163,.5)', borderColor: '#4edea3', borderWidth: 1, borderRadius: 4 },
                    { label: 'Perf%', data: d.perf, backgroundColor: 'rgba(245,158,11,.5)', borderColor: '#f59e0b', borderWidth: 1, borderRadius: 4 }
                ]
            },
            options: {
                responsive: true, maintainAspectRatio: false,
                plugins: { legend: { display: false }, tooltip: { backgroundColor: o.tt.bg, titleColor: o.tt.title, bodyColor: o.tt.body, borderColor: o.tt.border, borderWidth: 1, callbacks: { label: c => ` ${c.dataset.label}: ${c.parsed.y.toFixed(1)}%` } } },
                scales: {
                    x: { grid: { display: false }, ticks: { color: o.tick, font: { family: 'JetBrains Mono', size: 9 }, maxRotation: 30 } },
                    y: { min: 0, max: 100, grid: { color: o.grid }, ticks: { color: o.tick, font: { family: 'JetBrains Mono', size: 9 }, callback: v => v + '%' } }
                }
            }
        });
    }

    function buildDTTrend(d) {
        const ctx = document.getElementById('chartDTTrend');
        if (!ctx) return;
        if (charts.dttrend) charts.dttrend.destroy();
        const o = chOpts(dark);
        charts.dttrend = new Chart(ctx, {
            type: 'bar',
            data: { labels: d.labels, datasets: [{ label: 'Downtime (min)', data: d.values, backgroundColor: 'rgba(239,68,68,.6)', borderColor: '#ef4444', borderWidth: 1, borderRadius: 3 }] },
            options: {
                responsive: true, maintainAspectRatio: false,
                plugins: { legend: { display: false }, tooltip: { backgroundColor: o.tt.bg, titleColor: o.tt.title, bodyColor: o.tt.body, borderColor: o.tt.border, borderWidth: 1, callbacks: { label: c => ` ${c.parsed.y.toFixed(1)} min` } } },
                scales: {
                    x: { grid: { display: false }, ticks: { color: o.tick, font: { family: 'JetBrains Mono', size: 10 } } },
                    y: { grid: { color: o.grid }, ticks: { color: o.tick, font: { family: 'JetBrains Mono', size: 10 } } }
                }
            }
        });
    }

    function buildDTDonut(d) {
        const ctx = document.getElementById('chartDTDonut');
        if (!ctx) return;
        if (charts.dtdonut) charts.dtdonut.destroy();
        const o = chOpts(dark);
        const colors = ['#ef4444', '#f59e0b', '#60a5fa', '#95d3ba', '#4edea3', '#a78bfa', '#fb923c', '#34d399', '#f87171', '#93c5fd'];
        charts.dtdonut = new Chart(ctx, {
            type: 'doughnut',
            data: { labels: d.labels, datasets: [{ data: d.values, backgroundColor: colors.slice(0, d.values.length), borderWidth: 2, borderColor: dark ? '#131b2e' : '#fff' }] },
            options: {
                responsive: true, maintainAspectRatio: false, cutout: '60%',
                plugins: {
                    legend: { position: 'right', labels: { color: o.tick, font: { family: 'JetBrains Mono', size: 10 }, boxWidth: 10, padding: 8 } },
                    tooltip: { backgroundColor: o.tt.bg, titleColor: o.tt.title, bodyColor: o.tt.body, borderColor: o.tt.border, borderWidth: 1, callbacks: { label: c => ` ${c.label}: ${c.parsed.toFixed(1)} min` } }
                }
            }
        });
    }

    function buildStationChart(d) {
        const ctx = document.getElementById('chartStation');
        if (!ctx) return;
        if (charts.station) charts.station.destroy();
        const o = chOpts(dark);
        const colors = d.oee.map(v => v >= 85 ? 'rgba(16,185,129,.7)' : v >= 70 ? 'rgba(245,158,11,.7)' : 'rgba(239,68,68,.7)');
        const borders = d.oee.map(v => v >= 85 ? '#10b981' : v >= 70 ? '#f59e0b' : '#ef4444');
        charts.station = new Chart(ctx, {
            type: 'bar',
            data: { labels: d.labels, datasets: [{ label: 'OEE%', data: d.oee, backgroundColor: colors, borderColor: borders, borderWidth: 1, borderRadius: 3 }] },
            options: {
                responsive: true, maintainAspectRatio: false, indexAxis: 'y',
                plugins: { legend: { display: false }, tooltip: { backgroundColor: o.tt.bg, titleColor: o.tt.title, bodyColor: o.tt.body, borderColor: o.tt.border, borderWidth: 1, callbacks: { label: c => ` OEE: ${c.parsed.x.toFixed(1)}%` } } },
                scales: {
                    x: { min: 0, max: 100, grid: { color: o.grid }, ticks: { color: o.tick, font: { family: 'JetBrains Mono', size: 10 }, callback: v => v + '%' } },
                    y: { grid: { display: false }, ticks: { color: o.tick, font: { family: 'JetBrains Mono', size: 10 } } }
                }
            }
        });
    }

    function rebuildAllCharts() {
        const tryParse = id => { try { const v = document.getElementById(id)?.value; return v && v !== '' ? JSON.parse(v) : null; } catch { return null; } };
        const trend = tryParse('<%=hfTrend.ClientID%>');
    const line = tryParse('<%=hfLineBar.ClientID%>');
    const dtT = tryParse('<%=hfDTTrend.ClientID%>');
    const dtD = tryParse('<%=hfDTDonut.ClientID%>');
  const st=tryParse('<%=hfStation.ClientID%>');
  if(trend)buildTrend(trend);
  if(line)buildLineBar(line);
  if(dtT)buildDTTrend(dtT);
  if(dtD)buildDTDonut(dtD);
  if(st)buildStationChart(st);
}

/* ══ KPI UPDATE ══ */
function updateKPI(d){
  function setV(id,v){const el=document.getElementById(id);if(el)el.textContent=v;}
  function setPct(id,v){const el=document.getElementById(id);if(el)el.textContent=v.toFixed(1)+'%';}
  function setBar(id,v){const el=document.getElementById(id);if(el)el.style.width=Math.min(v,100)+'%';}
  setPct('kOEE',d.oee); setBar('kOEEbar',d.oee); setV('kOEEtgt',d.tgtOee>0?d.tgtOee.toFixed(1)+'%':'—');
  setPct('kAvail',d.avail); setBar('kAvailbar',d.avail); setV('kAvailtgt',d.tgtAvail>0?d.tgtAvail.toFixed(1)+'%':'—');
  setV('kSPT',d.spt?d.spt.toFixed(0):'—');
  setPct('kPerf',d.perf); setBar('kPerfbar',d.perf); setV('kPerftgt',d.tgtPerf>0?d.tgtPerf.toFixed(1)+'%':'—');
  setV('kUPT',d.upt?d.upt.toFixed(0):'—');
  setPct('kQual',d.quality); setBar('kQualbar',d.quality); setV('kQualtgt',d.tgtQual>0?d.tgtQual.toFixed(1)+'%':'—');
  setV('kFPY',d.quality>0?d.quality.toFixed(1)+'%':'—');
}

/* ══ SUMMARY UPDATE ══ */
function updateSummary(d){
  function setV(id,v){const el=document.getElementById(id);if(el)el.textContent=v;}
  setV('sTotalSPT',d.spt?d.spt.toFixed(1):'—');
  setV('sTotalDT',d.downtime?d.downtime.toFixed(1):'—');
  setV('sTotalUPT',d.upt?d.upt.toFixed(1):'—');
  setV('sGood',d.good?d.good.toLocaleString():'—');
  setV('sBad',d.bad?d.bad.toLocaleString():'—');
  setV('sEvents',d.events?d.events.toLocaleString():'—');
}

/* ══ DOWNTIME BARS ══ */
function updateDTBars(items){
  const el=document.getElementById('dtBarList');
  if(!el)return;
  if(!items||items.length===0){el.innerHTML='<div class="empty"><span class="material-symbols-outlined">bar_chart</span><p>No downtime data</p></div>';return;}
  const max=Math.max(...items.map(x=>x.m));
  const colors=['#ef4444','#f59e0b','#60a5fa','#95d3ba','#4edea3','#a78bfa','#fb923c'];
  el.innerHTML=items.map((item,i)=>{
    const pct=max>0?(item.m/max*100).toFixed(1):0;
    const hrs=(item.m/60).toFixed(1);
    const c=colors[i%colors.length];
    return`<div class="dt-item" style="margin-bottom:10px;">
      <div class="dt-item-hd">
        <span class="dt-name">${item.n}</span>
        <span class="dt-val">${hrs} hr · ${item.e} events</span>
      </div>
      <div class="dt-track"><div class="dt-fill" style="width:${pct}%;background:${c};"></div></div>
    </div>`;
  }).join('');
}

/* ══ CASCADE DROPDOWNS ══ */
function setupCascade(){
  const sec=document.getElementById('<%=ddlSector.ClientID%>');
  const ln=document.getElementById('<%=ddlLine.ClientID%>');
  const st=document.getElementById('<%=ddlStation.ClientID%>');
        if (!sec || !ln || !st) return;
        sec.addEventListener('change', function () {
            PageMethods.GetLines(this.value, function (lines) {
                ln.innerHTML = '<option value="">All Lines</option>';
                lines.forEach(l => { ln.innerHTML += `<option value="${l}">${l}</option>`; });
                st.innerHTML = '<option value="">All Stations</option>';
            });
        });
        ln.addEventListener('change', function () {
            PageMethods.GetStations(sec.value, this.value, function (stations) {
                st.innerHTML = '<option value="">All Stations</option>';
                stations.forEach(s => { st.innerHTML += `<option value="${s}">${s}</option>`; });
            });
        });
    }

    /* ══ EXPORT CSV ══ */
    function exportCSV() {
        const tbl = document.querySelector('#secStation table.gt');
        if (!tbl) { toast('No data to export.', 'err'); return; }
        let csv = [];
        tbl.querySelectorAll('tr').forEach(row => {
            const cells = Array.from(row.querySelectorAll('th,td')).map(c => '"' + c.innerText.replace(/"/g, '""') + '"');
            csv.push(cells.join(','));
        });
        const blob = new Blob([csv.join('\n')], { type: 'text/csv' });
        const a = document.createElement('a');
        a.href = URL.createObjectURL(blob);
        a.download = 'OEE_Export_' + new Date().toISOString().slice(0, 10) + '.csv';
        a.click();
    }

    /* ══ INIT ══ */
    window.onload = function () {
        hideLoading();
        document.getElementById('lastUpdated').textContent = new Date().toLocaleString('id-ID', { hour12: false });

        function tryParse(id) {
            try { const v = document.getElementById(id)?.value; return v && v !== '' ? JSON.parse(v) : null; }
            catch (e) { return null; }
        }

        const kpi = tryParse('<%=hfKpi.ClientID%>');
    const sum = tryParse('<%=hfSummary.ClientID%>');
    const trend = tryParse('<%=hfTrend.ClientID%>');
    const dtBars = tryParse('<%=hfDTBars.ClientID%>');
    const dtDonut = tryParse('<%=hfDTDonut.ClientID%>');
    const dtTrend = tryParse('<%=hfDTTrend.ClientID%>');
    const lineBar = tryParse('<%=hfLineBar.ClientID%>');
    const station = tryParse('<%=hfStation.ClientID%>');

        if (kpi) updateKPI(kpi);
        if (sum) updateSummary(sum);
        if (trend) buildTrend(trend);
        if (lineBar) buildLineBar(lineBar);
        if (dtTrend) buildDTTrend(dtTrend);
        if (dtDonut) buildDTDonut(dtDonut);
        if (dtBars) updateDTBars(dtBars);
        if (station) buildStationChart(station);

        // row counts
        const andonRows = document.querySelectorAll('#secDowntime table.gt tbody tr').length;
        const stRows = document.querySelectorAll('#secStation table.gt tbody tr').length;
        if (andonRows > 0) { const el = document.getElementById('dtEventCount'); if (el) el.textContent = andonRows + ' events'; }
        if (stRows > 0) { const el = document.getElementById('stationRowCount'); if (el) el.textContent = stRows + ' records'; }

        setupCascade();
    };
</script>
</body>
</html>
