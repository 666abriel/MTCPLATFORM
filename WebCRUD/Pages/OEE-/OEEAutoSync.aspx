<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="OEEAutoSync.aspx.vb" Inherits="WebCRUD.OEEAutoSync" ResponseEncoding="utf-8" %>
<!DOCTYPE html>
<html lang="en" id="htmlRoot" data-theme="dark">
<head runat="server">
<script>(function () { var t = localStorage.getItem('mfg-theme') || 'dark'; document.documentElement.setAttribute('data-theme', t); document.documentElement.style.background = t === 'dark' ? '#0a0a0a' : '#edf1f7'; })();</script>
<meta charset="UTF-8"/>
<meta name="viewport" content="width=device-width,initial-scale=1"/>
<title>OEE Daily Dashboard</title>
<link rel="preconnect" href="https://fonts.googleapis.com"/>
<link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet"/>
<link rel="stylesheet" href="../../Assets/css/mfg-theme.css"/>
<script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.1/dist/chart.umd.min.js"></script>
</head>
<body class="mfg-oee">
<iframe src="../../Controls/header.aspx" class="hdr-frame" id="hdrF" style="display:none"></iframe>
<div id="loadBar"></div>
<main>
<form id="fMain" runat="server">

<asp:ScriptManager ID="ScriptManager1" runat="server" EnablePartialRendering="true" />

<asp:UpdatePanel ID="upFilter" runat="server" UpdateMode="Always">
<ContentTemplate>

<!-- STATE -->
<asp:HiddenField ID="hfActivePage" runat="server" Value="overview"/>
<asp:HiddenField ID="hfPeriod"     runat="server" Value="daily"/>
    <asp:HiddenField ID="hfActivePill" runat="server" Value="daily"/>
<asp:HiddenField ID="hfDateFrom"   runat="server"/>
<asp:HiddenField ID="hfDateTo"     runat="server"/>
<!-- DATA -->
<asp:HiddenField ID="hfOEE"        runat="server"/>
<asp:HiddenField ID="hfTrend"      runat="server"/>
<asp:HiddenField ID="hfLineSumm"   runat="server"/>
<asp:HiddenField ID="hfAndonLine"  runat="server"/>
<asp:HiddenField ID="hfAndonIssue" runat="server"/>
<asp:HiddenField ID="hfAndonPrd"   runat="server"/>
<asp:HiddenField ID="hfAndonShift" runat="server"/>
<asp:HiddenField ID="hfAndonILW"   runat="server"/>
<asp:HiddenField ID="hfMTTR"       runat="server"/>
<asp:HiddenField ID="hfIncidents"  runat="server"/>
<asp:HiddenField ID="hfKPIs"       runat="server"/>
<asp:HiddenField ID="hfMeta"       runat="server"/>
<asp:HiddenField ID="hfHoursSummary"    runat="server"/>
<asp:HiddenField ID="hfWorkstationState" runat="server"/>

    <!-- LS-HERO -->
<div class="ls-hero">
    <div class="ls-hero-left">
        <div class="ls-hero-tag">Manufacturing · OEE</div>
        <div class="ls-hero-title">OEE <span>Dashboard</span></div>
        <div id="dbgHeroTime">Ready</div>
    </div>
    <div class="breadcrumb-actions">

    </div>
    <span class="hero-meta" id="metaLbl"></span>
</div>

<!-- ?????? SMART FILTER BAR ?????? -->
<div class="fbar">

    <!-- Quick range presets -->
<div style="display:flex;align-items:center;gap:6px">
  <span class="fb-lbl">Quick</span>
  <div class="pills">
      <div class="pill" data-pill="1d-1" onclick="quickRange('1d-1',this)">Yesterday</div>
    <div class="pill" data-pill="1d" onclick="quickRange('1d',this)">Day Now</div>
    <div class="pill" data-pill="1w" onclick="quickRange('1w',this)">Week Now</div>
    <div class="pill" data-pill="1m" onclick="quickRange('1m',this)">Month Now</div>
    <div class="pill" data-pill="1y" onclick="quickRange('1y',this)" style="display:none">Year Now</div>
  </div>
</div>

  <!-- Period pills -->
  <div style="display:flex;align-items:center;gap:6px">
    <span class="fb-lbl">Period</span>
    <div class="pills">
      <div class="pill on"  data-pill="daily"   onclick="setPeriod('daily',this)">Daily</div>
      <div class="pill"     data-pill="weekly"  onclick="setPeriod('weekly',this)">Weekly</div>
      <div class="pill"     data-pill="monthly" onclick="setPeriod('monthly',this)">Monthly</div>
      <div class="pill"     data-pill="yearly"  onclick="setPeriod('yearly',this)">Yearly</div>
    </div>
  </div>

  <div class="fb-sep"></div>

  <!-- ? DAILY: date pickers ??????????????????????????? -->
  <div id="fDay" style="display:flex;align-items:center;gap:6px">
    <span class="fpill-lbl" style="font-size:9px">DATE</span>
    <input type="date" class="inp-date" id="inpFrom" onchange="setDateFrom(this.value)"/>
    <span class="farr">-</span>
    <input type="date" class="inp-date" id="inpTo"   onchange="setDateTo(this.value)"/>
  </div>

  <!-- ? WEEKLY: WK + Year pickers ??????????????????? -->
  <div id="fWeek" style="display:none;align-items:center;gap:5px">
    <span class="fpill-lbl" style="font-size:9px">WK</span>
    <input type="number" class="inp-sm" id="inpFromWk" min="1" max="53" value="1"
      title="From week" oninput="syncWeekDates(this.value)"/>
    <select class="fsel" id="inpFromWkYr" style="width:72px" onchange="syncWeekDates(this.value)"></select>
    <span class="farr">-</span>
    <input type="number" class="inp-sm" id="inpToWk" min="1" max="53"
      title="To week" oninput="syncWeekDates(this.value)"/>
    <select class="fsel" id="inpToWkYr" style="width:72px" onchange="syncWeekDates(this.value)"></select>
  </div>

  <!-- ? MONTHLY: month + year selects ??????????????? -->
  <div id="fMon" style="display:none;align-items:center;gap:5px">
    <span class="fpill-lbl" style="font-size:9px">MONTH</span>
    <select class="fsel" id="inpFromMo" style="width:68px" onchange="syncMonthDates(this.value)"></select>
    <select class="fsel" id="inpFromMoYr" style="width:68px" onchange="syncMonthDates(this.value)"></select>
    <span class="farr">-</span>
    <select class="fsel" id="inpToMo" style="width:68px" onchange="syncMonthDates(this.value)"></select>
    <select class="fsel" id="inpToMoYr" style="width:68px" onchange="syncMonthDates(this.value)"></select>
  </div>

  <!-- ? YEARLY: year selects ????????????????????????? -->
  <div id="fYr" style="display:none;align-items:center;gap:5px">
    <span class="fpill-lbl" style="font-size:9px">YEAR</span>
    <select class="fsel" id="inpFromYr" style="width:72px" onchange="syncYearDates(this.value)"></select>
    <span class="farr">-</span>
    <select class="fsel" id="inpToYr" style="width:72px" onchange="syncYearDates(this.value)"></select>
  </div>

  <div class="fb-sep"></div>

  <!-- Area / Line / Station -->
  <div style="display:flex;align-items:center;gap:5px">
    <span class="fb-lbl">Area</span>
    <asp:DropDownList ID="ddlArea" runat="server" CssClass="fsel" style="min-width:85px"
      AutoPostBack="true" OnSelectedIndexChanged="AreaChanged" />
  </div>
  <div style="display:flex;align-items:center;gap:5px">
    <span class="fb-lbl">Line</span>
    <asp:DropDownList ID="ddlLine" runat="server" CssClass="fsel"
      AutoPostBack="true" OnSelectedIndexChanged="LineChanged" />
  </div>
  <div style="display:flex;align-items:center;gap:5px" id="stWrap">
    <span class="fb-lbl">Station</span>
    <asp:DropDownList ID="ddlStation" runat="server" CssClass="fsel"
      AutoPostBack="true" OnSelectedIndexChanged="StationChanged" />
  </div>
  <div class="fb-sep"></div>
  <asp:Button ID="btnAutoApply" runat="server" Text="Apply" OnClick="AutoApplyClicked" style="display:none" />
</div>

</ContentTemplate>
</asp:UpdatePanel>

<!-- ?????? TOPBAR ?????? -->
<div class="topbar">
  <div class="tab on" onclick="showPage('overview',this)">&#128202; Overview</div>
<div class="tab"    onclick="showPage('hours',this)">&#128200; Hours Summary</div>
<div class="tab"    onclick="showPage('station',this)">&#127981; Station Detail</div>
<div class="tab"    onclick="showPage('andon',this)">&#9889; Andon Monitor</div>
<div class="tab"    onclick="showPage('issue',this)">&#128269; Issue Analysis</div>
<div class="tab"    onclick="showPage('matrix',this)">&#128203; Issue Matrix &amp; Incidents</div>
  <div class="tb-right">
    <a class="nav-link on" href="OEEDailyDash.aspx">Dashboard</a>
    <a class="nav-link" style="display:none" href="UploadDaily.aspx">Upload</a>
    <a class="nav-link" href="MTMDaily.aspx">MTM</a>
  </div>
</div>


<!-- ?????? PAGE: OVERVIEW ?????? -->
<div class="page on" id="pg-overview">
  <div class="g8" id="kpiGrid"></div>
  <div class="g1" style="padding-top:8px">
  <div class="card mb14">
    <div class="card-header">
      <div><div class="card-title">OEE Trend</div><div class="card-sub" id="trendSub">—</div></div>
      <div class="legend" id="trendLegend"></div>
    </div>
    <div class="card-body"><div class="ch" style="height:260px"><canvas id="cTrend"></canvas></div></div>
  </div>
  <div class="card mb14" style="display:none">
    <div class="card-header"><div><div class="card-title">OEE Components</div><div class="card-sub">Average across range</div></div></div>
    <div class="card-body">
      <div class="ch" style="height:145px"><canvas id="cRadar"></canvas></div>
      <div class="gauges" id="gaugeList" style="margin-top:14px"></div>
    </div>
  </div>
</div>
  <div class="g12">
    <div class="card mb14">
      <div class="card-header">
        <div><div class="card-title">BD Hours by Line</div><div class="card-sub">Click bar for issue breakdown</div></div>
        <button type="button" class="btn-ref" onclick="openOpenCasesModal()"> Open Cases <span id="openCasesCountOv"></span></button>
      </div>
      <div class="card-body"><div class="ch" style="height:180px"><canvas id="cBdLineOv"></canvas></div></div>
    </div>
    <div class="card mb14">
      <div class="card-header"><div><div class="card-title">Line Summary</div><div class="card-sub" id="lineSummSub">—</div></div></div>
      <div class="card-body-0 tbl-wrap">
        <table><thead><tr><th>Line</th><th class="thr">Stations</th><th class="thr">Avail%</th><th class="thr">Perf%</th><th class="thr">Qual%</th><th class="thr">OEE%</th><th class="thr">DT(h)</th></tr></thead>
        <tbody id="tbLine"></tbody></table>
      </div>
    </div>
  </div>
    <div class="card mb14" id="ovLineDrillCard" style="display:none">
  <div class="card-header">
    <div><div class="card-title">Issue Breakdown: <span id="ovLineDrillTitle"></span></div><div class="card-sub" id="ovLineDrillSub"></div></div>
    <button type="button" onclick="clearLineDrill('ov')"
      style="font-size:11px;padding:4px 10px;border-radius:6px;border:1px solid var(--b2);background:transparent;color:var(--t2);cursor:pointer">&#10005; Clear</button>
  </div>
  <div class="card-body"><div class="ch" style="height:240px"><canvas id="cOvLineDrill"></canvas></div></div>
</div>
  <div class="g21">
    <div class="card mb14">
      <div class="card-header"><div><div class="card-title">Andon Trend</div><div class="card-sub">BD hours &amp; events per period</div></div></div>
      <div class="card-body"><div class="ch" style="height:220px"><canvas id="cAndonTrend"></canvas></div></div>
    </div>
      <div class="card mb14">
        <div class="card-header"><div><div class="card-title">Event Count by Issue</div><div class="card-sub">Click a slice for line breakdown</div></div></div>
        <div class="card-body">
        <div class="ch" style="height:200px"><canvas id="cEvIssueOv"></canvas></div>
        <div class="gauges" id="evIssueGaugeOv" style="margin-top:12px"></div>
        </div>
    </div>
    
  </div>
  <div class="card mb14" id="ovIssueDrillCard" style="display:none">
  <div class="card-header">
    <div><div class="card-title">Issue Breakdown by Line: <span id="ovIssueDrillTitle"></span></div><div class="card-sub" id="ovIssueDrillSub"></div></div>
    <button type="button" onclick="clearIssueDrill()"
      style="font-size:11px;padding:4px 10px;border-radius:6px;border:1px solid var(--b2);background:transparent;color:var(--t2);cursor:pointer">&#10005; Clear</button>
  </div>
  <div class="card-body"><div class="ch" style="height:240px"><canvas id="cOvIssueDrill"></canvas></div></div>
</div>
</div>

<!-- ?????? PAGE: STATION DETAIL ?????? -->
<div class="page" id="pg-station">
  <div class="lfrow">
    <div style="display:flex;align-items:center;gap:6px"><span class="fb-lbl">Line</span>
      <select class="fsel" id="selStLine" onchange="renderStTable()"><option value="">All Lines</option></select></div>
    <div style="display:flex;align-items:center;gap:6px"><span class="fb-lbl">Sort by</span>
      <select class="fsel" id="selSort" onchange="renderStTable()">
        <option value="oee">OEE%</option><option value="avail">Availability</option>
        <option value="perf">Performance</option><option value="qual">Quality</option><option value="dt">Downtime</option>
      </select></div>
    <div style="display:flex;align-items:center;gap:6px"><span class="fb-lbl">Min OEE</span>
      <select class="fsel" id="selMinOEE" onchange="renderStTable()">
        <option value="0">All</option><option value="65">&#8805;65%</option><option value="50">&#8805;50%</option><option value="1">Has data</option>
      </select></div>
    <span id="stCnt" style="font-size:11px;color:var(--t3)"></span>
  </div>
  <div class="g2 mb14">
    <div class="card">
      <div class="card-header"><div><div class="card-title">Availability vs OEE</div><div class="card-sub">Per station scatter</div></div></div>
      <div class="card-body"><div class="ch" style="height:220px"><canvas id="cScatter"></canvas></div></div>
    </div>
    <div class="card">
      <div class="card-header"><div><div class="card-title">Station Ranking</div><div class="card-sub">Average OEE · top 15</div></div></div>
      <div class="card-body"><div class="ch" style="height:220px"><canvas id="cStRank"></canvas></div></div>
    </div>
  </div>
  <div class="card mb14">
    <div class="card-body-0 tbl-wrap">
      <table><thead><tr>
        <th>#</th><th>Date</th><th>Line</th><th>Station</th>
        <th class="thr">SPT(h)</th><th class="thr">DT(h)</th><th class="thr">UPT(h)</th>
        <th class="thr">RT(h)</th><th class="thr">UT Good</th><th class="thr">UT Bad</th>
        <th class="thr">Avail%</th><th class="thr">Perf%</th><th class="thr">Qual%</th><th class="thr">OEE%</th>
      </tr></thead><tbody id="tbStation"></tbody></table>
    </div>
  </div>
</div>

<!-- ?????? PAGE: ANDON MONITOR ?????? -->
<div class="page" id="pg-andon">
  <div class="g4" id="andonKPI"></div>
  <div class="g21">
    <div class="card mb14">
      <div class="card-header">
        <div><div class="card-title">BD Hours by Line</div><div class="card-sub" id="andonLineSub">—</div></div>
        <button type="button" class="btn-ref" onclick="openOpenCasesModal()"> Open Cases <span id="openCasesCountAndon"></span></button>
      </div>
      <div class="card-body"><div class="ch" style="height:260px"><canvas id="cAndonLine"></canvas></div></div>
    </div>
    <div class="card mb14">
      <div class="card-header"><div><div class="card-title">Shift Distribution</div></div></div>
      <div class="card-body">
        <div class="ch" style="height:140px"><canvas id="cShift"></canvas></div>
        <div class="gauges" id="shiftGauge" style="margin-top:12px"></div>
      </div>
    </div>
  </div>
  <div class="card mb14" id="andonLineDrillCard" style="display:none">
    <div class="card-header">
      <div><div class="card-title">Issue Breakdown: <span id="andonLineDrillTitle"></span></div><div class="card-sub" id="andonLineDrillSub"></div></div>
      <button type="button" onclick="clearLineDrill('andon')"
        style="font-size:11px;padding:4px 10px;border-radius:6px;border:1px solid var(--b2);background:transparent;color:var(--t2);cursor:pointer">&#10005; Clear</button>
    </div>
    <div class="card-body"><div class="ch" style="height:240px"><canvas id="cAndonLineDrill"></canvas></div></div>
  </div>
  <div class="g2">
    <div class="card mb14">
      <div class="card-header"><div><div class="card-title">Andon Period Trend</div></div></div>
      <div class="card-body"><div class="ch" style="height:200px"><canvas id="cAndonPrd"></canvas></div></div>
    </div>
    <div class="card mb14">
      <div class="card-header"><div><div class="card-title">Top Lines</div></div></div>
      <div class="card-body-0 tbl-sm">
        <table><thead><tr><th>#</th><th>Line</th><th class="thr">Events</th><th class="thr">BD(h)</th><th>Share</th></tr></thead>
        <tbody id="tbAndonLine"></tbody></table>
      </div>
    </div>
  </div>
  <div class="g21">
    <div class="card mb14">
      <div class="card-header"><div><div class="card-title">MTTR by Technician</div><div class="card-sub">Mean Time To Repair · top 15</div></div></div>
      <div class="card-body"><div class="ch" style="height:260px"><canvas id="cMTTR"></canvas></div></div>
    </div>
    <div class="card mb14">
      <div class="card-header"><div><div class="card-title">MTTR Table</div></div></div>
      <div class="card-body-0 tbl-sm">
        <table><thead><tr><th>#</th><th>Technician</th><th class="thr">Events</th><th class="thr">Total BD</th><th class="thr">MTTR(h)</th><th class="thr">min</th></tr></thead>
        <tbody id="tbMTTR"></tbody></table>
      </div>
    </div>
  </div>
</div>

<!-- ?????? PAGE: ISSUE ANALYSIS ?????? -->
<div class="page" id="pg-issue">
  <div class="g2">
    <div class="card mb14">
      <div class="card-header"><div><div class="card-title">Pareto — Issue BD Hours</div><div class="card-sub">Click bar to drill &#8595;</div></div></div>
      <div class="card-body"><div class="ch" style="height:300px"><canvas id="cIssueBar"></canvas></div></div>
    </div>
    <div class="card mb14">
      <div class="card-header"><div><div class="card-title">Event Count by Issue</div></div></div>
      <div class="card-body">
        <div class="ch" style="height:200px"><canvas id="cIssuePie"></canvas></div>
        <div class="gauges" id="issueGauge" style="margin-top:12px"></div>
      </div>
    </div>
  </div>
  <div class="card mb14" id="p2Card" style="display:none">
    <div class="card-header">
      <div><div class="card-title">Drill-down: <span id="p2Title"></span></div><div class="card-sub" id="p2Sub"></div></div>
      <button type="button" onclick="clearP2()"
        style="font-size:11px;padding:4px 10px;border-radius:6px;border:1px solid var(--b2);background:transparent;color:var(--t2);cursor:pointer">&#10005; Clear</button>
    </div>
    <div class="card-body"><div class="ch" style="height:280px"><canvas id="cP2"></canvas></div></div>
  </div>
  <div class="card mb14">
    <div class="card-header"><div><div class="card-title">Issue Detail</div></div></div>
    <div class="card-body-0 tbl-wrap">
      <table><thead><tr><th>#</th><th>Issue</th><th class="thr">Events</th><th class="thr">BD(h)</th><th>Share</th><th class="thr">Avg(h)</th></tr></thead>
      <tbody id="tbIssue"></tbody></table>
    </div>
  </div>
</div>

<!-- ?????? PAGE: ISSUE MATRIX & TOP INCIDENTS (merged) ?????? -->
<div class="page" id="pg-matrix">
  <div class="lfrow">
    <div style="display:flex;align-items:center;gap:6px"><span class="fb-lbl">Metric</span>
      <select class="fsel" id="selMxMetric" onchange="renderMatrix()">
        <option value="bd">BD Hours</option><option value="ev">Events</option>
      </select></div>
  </div>
  <div class="card mb14">
    <div class="card-header">
      <div><div class="card-title">Line × Issue Heatmap</div><div class="card-sub" id="mxSub">—</div></div>
      <div style="display:flex;gap:10px;font-size:10px;color:var(--t3);align-items:center">
        <span><span class="hm hm-lo">low</span></span>
        <span><span class="hm hm-md">mid</span></span>
        <span><span class="hm hm-hi">high</span></span>
      </div>
    </div>
    <div class="card-body-0 tbl-wrap">
      <table><thead id="mxHead"></thead><tbody id="mxBody"></tbody></table>
    </div>
  </div>

  <div class="lfrow">
    <div style="display:flex;align-items:center;gap:6px"><span class="fb-lbl">Issue</span>
      <select class="fsel" id="selIncIss" onchange="renderInc()"><option value="">All Issues</option></select></div>
    <div style="display:flex;align-items:center;gap:6px"><span class="fb-lbl">Line</span>
      <select class="fsel" id="selIncLine" onchange="renderInc()"><option value="">All Lines</option></select></div>
    <div style="display:flex;align-items:center;gap:6px"><span class="fb-lbl">Min BD(h)</span>
      <select class="fsel" id="selMinBD" onchange="renderInc()">
        <option value="0">All</option><option value="0.5">&#8805;0.5h</option><option value="1">&#8805;1h</option><option value="2">&#8805;2h</option>
      </select></div>
    <span id="incCnt" style="font-size:11px;color:var(--t3)"></span>
  </div>
  <div class="card">
    <div class="card-header"><div><div class="card-title">Top Incidents</div></div></div>
    <div class="card-body-0 tbl-wrap">
      <table><thead><tr>
        <th>#</th><th>Date</th><th>Line</th><th>Issue</th>
        <th class="thr">Shift</th><th class="thr">BD(h)</th>
        <th>State</th><th>Technician</th><th>Comment</th>
      </tr></thead><tbody id="tbInc"></tbody></table>
    </div>
  </div>
</div>

<!-- ?????? PAGE: HOURS SUMMARY (NEW) ?????? -->
<div class="page" id="pg-hours">
  <div class="lfrow" style="margin-bottom:14px">
    <span style="font-size:14px;font-weight:600;color:var(--t1)">&#128200; Production Hours Summary</span>
    <span id="hoursSubTitle" style="font-size:11px;color:var(--t3);margin-left:6px"></span>
    <div style="margin-left:auto;display:flex;align-items:center;gap:10px">
      <span class="fb-lbl">Group by</span>
      <select class="fsel" id="selHoursGroup" onchange="renderHours()" style="width:110px">
        <option value="date">Date (all)</option>
        <option value="line">Line</option>
        <option value="station">Station</option>
      </select>
    </div>
  </div>

  <div class="hours-grid">
    <!-- Left: 4 gauge cards -->
    <div style="display:flex;flex-direction:column;gap:10px">
      <div class="h-gauge-card">
        <div class="h-gauge-lbl">OEE</div>
        <div class="ch" style="height:78px;position:relative">
          <canvas id="hGaugeOEE"></canvas>
          <div class="h-gauge-ctr" id="hValOEE" style="color:var(--accent)">—</div>
        </div>
        <div class="h-gauge-hint">Target: 100%</div>
      </div>
      <div class="h-gauge-card">
        <div class="h-gauge-lbl">Availability</div>
        <div class="ch" style="height:78px;position:relative">
          <canvas id="hGaugeAvail"></canvas>
          <div class="h-gauge-ctr" id="hValAvail" style="color:#0ea5e9">—</div>
        </div>
        <div class="h-gauge-hint">Target: 100%</div>
      </div>
      <div class="h-gauge-card">
        <div class="h-gauge-lbl">Performance</div>
        <div class="ch" style="height:78px;position:relative">
          <canvas id="hGaugePerf"></canvas>
          <div class="h-gauge-ctr" id="hValPerf" style="color:#22c55e">—</div>
        </div>
        <div class="h-gauge-hint">Target: 100%</div>
      </div>
      <div class="h-gauge-card">
        <div class="h-gauge-lbl">Quality</div>
        <div class="ch" style="height:78px;position:relative">
          <canvas id="hGaugeQual"></canvas>
          <div class="h-gauge-ctr" id="hValQual" style="color:#f59e0b">—</div>
        </div>
        <div class="h-gauge-hint">Target: 100%</div>
      </div>
    </div>

    <!-- Right: summary table + chart -->
    <div style="display:flex;flex-direction:column;gap:12px">
      <!-- Summary table (like reference image) -->
      <div class="card">
        <div class="card-header" style="padding-bottom:6px">
          <div class="card-title">Hours Breakdown</div>
          <span id="hoursTotalSPT" style="font-size:11px;color:var(--t3)"></span>
        </div>
        <div class="card-body-0">
          <table>
            <thead><tr>
              <th style="min-width:180px">Category</th>
              <th class="thr">Duration</th>
              <th class="thr">%</th>
              <th class="thr" style="min-width:90px">Bar</th>
              <th class="thr">DMH (h)</th>
            </tr></thead>
            <tbody id="tbHoursSumm"></tbody>
          </table>
        </div>
      </div>

      <!-- Stacked bar chart per day -->
      <div class="card">
        <div class="card-header">
          <div>
            <div class="card-title">Daily Hours Breakdown</div>
            <div class="card-sub" id="hoursChartSub">Stacked bars per production day · DMH hours</div>
          </div>
          <div class="legend" id="hoursLegend"></div>
        </div>
        <div class="card-body">
          <div class="ch" style="height:310px"><canvas id="cHoursChart"></canvas></div>
        </div>
      </div>

      <!-- Workstation State timeline -->
      <div class="card">
        <div class="card-header">
          <div>
            <div class="card-title">Workstation State</div>
            <div class="card-sub">Downtime events from Andon records · DateTimeAct - DateTimeNorm (or + BD_Hours)</div>
          </div>
          <div style="display:flex;gap:12px;align-items:center;font-size:10px;color:var(--t2)">
            <span style="display:flex;align-items:center;gap:4px">
              <span style="display:inline-block;width:10px;height:10px;border-radius:2px;background:rgba(34,197,94,.7)"></span>Running
            </span>
            <span style="display:flex;align-items:center;gap:4px">
              <span style="display:inline-block;width:10px;height:10px;border-radius:2px;background:rgba(239,68,68,.8)"></span>Unplanned Downtime
            </span>
            <span style="display:flex;align-items:center;gap:4px">
              <span style="display:inline-block;width:10px;height:10px;border-radius:2px;background:rgba(100,116,139,.7)"></span>Unknown
            </span>
          </div>
        </div>
        <div class="card-body">
          <div id="wsStateContainer" style="min-height:40px;font-size:11px;color:var(--t2)">
            <div style="text-align:center;padding:16px;color:var(--t3)">Select a line and date to view workstation state</div>
          </div>
        </div>
      </div>

    </div>
  </div>
</div>

</form>
</main>
<div class="notif" id="notif"></div>

<!-- Incident detail modal — opened by clicking a bar in any Issue Breakdown chart -->
<div class="modal" id="incidentModal">
  <div class="modal-inner" style="max-width:820px">
    <div class="modal-title">
      <div class="modal-title-left">&#128203; <span id="incModalTitle">Incident Detail</span></div>
      <button type="button" class="modal-close-x" onclick="closeIncidentModal()">&#10005;</button>
    </div>
    <div class="modal-body">
      <div style="font-size:11px;color:var(--t3);margin-bottom:10px" id="incModalSub"></div>
      <div class="tbl-wrap" style="max-height:60vh">
        <table>
          <thead id="incModalHead"><tr>
            <th class="tr" data-key="d" onclick="sortIncidentModal('d')" style="cursor:pointer;white-space:nowrap">Date <span class="sort-ind">&#9660;</span></th>
            <th class="thr">Shift</th>
            <th class="tr col-bd" data-key="bd" onclick="sortIncidentModal('bd')" style="cursor:pointer">BD (h) <span class="sort-ind">&#8597;</span></th>
            <th class="tr col-time" style="white-space:nowrap">Time</th>
            <th class="col-line">Line</th><th>Technician</th><th>Comment</th><th>Comment Norm</th>
            <th class="tr" data-key="status" onclick="sortIncidentModal('status')" style="cursor:pointer">Status <span class="sort-ind">&#8597;</span></th>
          </tr></thead>
          <tbody id="incModalBody"></tbody>
        </table>
      </div>
    </div>
  </div>
</div>

<script>
    'use strict';
    /* ?? DATA ??????????????????????????????????????????????? */
    const D = {
        oee: [], trend: [], lineSumm: [], andonLine: [], andonIssue: [],
        andonPrd: [], andonShift: [], andonILW: [], mttr: [], incidents: [],
        hours: [], kpis: {}, meta: {}
    };
    const CHARTS = {};

    /* ?? INIT ?????????????????????????????????????????????? */
    function refreshFilterAndData() {
        initPeriodFilter();      // build week/month/year selects + show correct row
        initDateInputsDaily();   // sync daily pickers with hidden fields
        loadData();
    }

    document.addEventListener('DOMContentLoaded', () => {
        restoreTheme();
        refreshFilterAndData();
        initThemeSync();
        // Re-run the init/render flow after every async (UpdatePanel) postback —
        // e.g. changing Area/Line/Station or any filter value — so the UI
        // updates without a full page reload/blink.
        if (window.Sys && Sys.WebForms && Sys.WebForms.PageRequestManager) {
            Sys.WebForms.PageRequestManager.getInstance().add_endRequest(() => {
                refreshFilterAndData();
            });
        }
        // Auto-sync from SQL every 60 seconds (async partial postback, no blink).
        setInterval(triggerAutoApply, 60000);
        window.addEventListener('load', () => {
            try {
                document.getElementById('hdrF').contentWindow.postMessage(
                    { type: 'setHeaderInfo', title: 'OEE Daily Dashboard', icon: 'fas fa-chart-line' }, '*');
            } catch { }
        });
    });
    window.addEventListener('message', function (e) {

        if (e.data && e.data.type === 'setUserInfo') {

            var el = document.getElementById('dbgHeroTime');

            if (el) {
                el.setAttribute('data-user', e.data.user);
                el.setAttribute('data-role', e.data.role);
            }
        }

    });
    /* -- Hero clock -- */
    function tickHero() {

        var el = document.getElementById('dbgHeroTime');
        if (!el) return;

        var n = new Date();
        var p = function (x) { return String(x).padStart(2, '0'); };

        var time =
            p(n.getHours()) + ':' +
            p(n.getMinutes()) + ':' +
            p(n.getSeconds());

        var user = el.getAttribute('data-user') || '';
        var role = el.getAttribute('data-role') || '';

        el.innerHTML =
            '<span class="hero-live">' + time + '</span>' +
            (user ? ' · <span style="color:#fff;font-size:11px;">' + user + '</span>' : '') +
            (role ? ' <span style="color:#10b981;font-size:11px;">(' + role + ')</span>' : '');
    }

    /* start */
    tickHero();
    setInterval(tickHero, 1000);

    /* ??????????????????????????????????????????????????????
       AUTO-APPLY FILTER (no buttons — any filter change applies automatically)
    ?????????????????????????????????????????????????????? */
    let _autoApplyDeb = null;
    function triggerAutoApply() {
        // Debounced async postback of the hidden btnAutoApply button — this is
        // what actually re-queries SQL with the current filter values. Because
        // btnAutoApply lives inside the UpdatePanel, this is a partial postback
        // (no full page reload, no blink).
        clearTimeout(_autoApplyDeb);
        _autoApplyDeb = setTimeout(() => {
            const btn = document.getElementById('<%= btnAutoApply.ClientID %>');
            if (btn) btn.click();
        }, 500);
    }

    /* ??????????????????????????????????????????????????????
       PILL SELECTION — Period (4) + Quick (4) share one selection.
       Exactly one of the 8 pills is highlighted at a time.
    ?????????????????????????????????????????????????????? */
    function clearAllPillsOn() {
        document.querySelectorAll('.fbar .pills .pill').forEach(p => p.classList.remove('on'));
    }
    function restorePillSelection() {
        const active = hfV('<%= hfActivePill.ClientID %>') || 'daily';
        clearAllPillsOn();
        const el = document.querySelector(`.fbar .pills .pill[data-pill="${active}"]`);
        if (el) el.classList.add('on');
    }
    /* ??????????????????????????????????????????????????????
       QUICK RANGE PRESETS (1 Day / 1 Week / 1 Month / 1 Year)
       Sets date range + period, then auto-applies. Uses the existing
       daily/weekly/monthly/yearly period pipeline — no backend change.
    ?????????????????????????????????????????????????????? */
    function quickRange(type, el) {
        const today = new Date();
        let from = new Date(today), to = new Date(today), period = 'daily';
        switch (type) {
            case '1d-1': from.setDate(today.getDate() - 1); to.setDate(today.getDate() - 1); period = 'daily'; break;
            case '1d': period = 'daily'; break;
            case '1w': from.setDate(today.getDate() - 6); period = 'daily'; break;
            case '1m': from = new Date(today.getFullYear(), today.getMonth(), 1); period = 'daily'; break;
            case '1y': from = new Date(today.getFullYear(), 0, 1); period = 'monthly'; break;
        }
        document.getElementById(hfFromId).value = toISO(from);
        document.getElementById(hfToId).value = toISO(to);
        document.getElementById('<%= hfPeriod.ClientID %>').value = period;
        document.getElementById('<%= hfActivePill.ClientID %>').value = type;

        // Only the clicked Quick pill stays highlighted (Period pills cleared)
        clearAllPillsOn();
        if (el) el.classList.add('on');
        showFilterForPeriod(period);

        const elF = document.getElementById('inpFrom'), elT = document.getElementById('inpTo');
        if (elF) elF.value = toISO(from);
        if (elT) elT.value = toISO(to);
        restorePeriodSelections();
        triggerAutoApply();
    }

    /* ??????????????????????????????????????????????????????
       SMART PERIOD FILTER
    ?????????????????????????????????????????????????????? */
    function initPeriodFilter() {
        const now = new Date();
        const yr = now.getFullYear();
        // Build year options 2024 … yr+1
        const yrs = [];
        for (let y = 2024; y <= yr + 1; y++) yrs.push(y);

        ['inpFromWkYr', 'inpToWkYr', 'inpFromMoYr', 'inpToMoYr', 'inpFromYr', 'inpToYr'].forEach(id => {
            const el = document.getElementById(id); if (!el) return;
            el.innerHTML = '';
            yrs.forEach(y => {
                const o = document.createElement('option');
                o.value = y; o.textContent = y;
                if (y === yr) o.selected = true;
                el.appendChild(o);
            });
        });

        // Month selects
        const MN = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
        [['inpFromMo', 0], ['inpToMo', now.getMonth()]].forEach(([id, def]) => {
            const el = document.getElementById(id); if (!el) return;
            el.innerHTML = '';
            MN.forEach((m, i) => {
                const o = document.createElement('option');
                o.value = i + 1; o.textContent = m;
                if (i === def) o.selected = true;
                el.appendChild(o);
            });
        });

        // Week defaults (fallback only — overridden below by restorePeriodSelections)
        const curWk = getISOWeek(now);
        const fwEl = document.getElementById('inpFromWk');
        const twEl = document.getElementById('inpToWk');
        if (fwEl) fwEl.value = 1;
        if (twEl) twEl.value = curWk;

        // Restore actual selected date/week/month/year from hidden fields
        // so the filter never reverts to default after a postback.
        restorePeriodSelections();

        // Show correct filter row
        const p = hfV('<%= hfPeriod.ClientID %>') || 'daily';
        showFilterForPeriod(p);

        // Restore which pill (Period or Quick) was active before this postback —
        // needed because the pill markup lives inside the UpdatePanel and gets
        // re-rendered with its hardcoded default ("Daily on") on every partial postback.
        restorePillSelection();
    }

    function restorePeriodSelections() {
        const dtf = hfV('<%= hfDateFrom.ClientID %>');
        const dtt = hfV('<%= hfDateTo.ClientID %>');
        if (!dtf || !dtt) return;
        const df = new Date(dtf + 'T00:00:00');
        const dt = new Date(dtt + 'T00:00:00');
        if (isNaN(df) || isNaN(dt)) return;

        // Weekly
        const fwEl = document.getElementById('inpFromWk');
        const fwyEl = document.getElementById('inpFromWkYr');
        const twEl = document.getElementById('inpToWk');
        const twyEl = document.getElementById('inpToWkYr');
        if (fwEl) fwEl.value = getISOWeek(df);
        if (fwyEl) fwyEl.value = df.getFullYear();
        if (twEl) twEl.value = getISOWeek(dt);
        if (twyEl) twyEl.value = dt.getFullYear();

        // Monthly
        const fmEl = document.getElementById('inpFromMo');
        const fmyEl = document.getElementById('inpFromMoYr');
        const tmEl = document.getElementById('inpToMo');
        const tmyEl = document.getElementById('inpToMoYr');
        if (fmEl) fmEl.value = df.getMonth() + 1;
        if (fmyEl) fmyEl.value = df.getFullYear();
        if (tmEl) tmEl.value = dt.getMonth() + 1;
        if (tmyEl) tmyEl.value = dt.getFullYear();

        // Yearly
        const fyEl = document.getElementById('inpFromYr');
        const tyEl = document.getElementById('inpToYr');
        if (fyEl) fyEl.value = df.getFullYear();
        if (tyEl) tyEl.value = dt.getFullYear();
    }

    function showFilterForPeriod(p) {
        document.getElementById('fDay').style.display = p === 'daily' ? 'flex' : 'none';
        document.getElementById('fWeek').style.display = p === 'weekly' ? 'flex' : 'none';
        document.getElementById('fMon').style.display = p === 'monthly' ? 'flex' : 'none';
        document.getElementById('fYr').style.display = p === 'yearly' ? 'flex' : 'none';
    }

    function initDateInputsDaily() {
        const hfF = '<%= hfDateFrom.ClientID %>';
        const hfT = '<%= hfDateTo.ClientID %>';
        const now = new Date(), y = now.getFullYear();
        const f = hfV(hfF) || `${y}-01-01`;
        const t = hfV(hfT) || toISO(now);
        const elF = document.getElementById('inpFrom');
        const elT = document.getElementById('inpTo');
        if (elF) elF.value = f;
        if (elT) elT.value = t;
        document.getElementById(hfF).value = f;
        document.getElementById(hfT).value = t;
    }

    /* ?? ISO week helpers ??????????????????????????????? */
    function getISOWeek(d) {
        const dt = new Date(d); dt.setHours(0, 0, 0, 0);
        dt.setDate(dt.getDate() + 3 - (dt.getDay() + 6) % 7);
        const wk1 = new Date(dt.getFullYear(), 0, 4);
        return 1 + Math.round(((dt - wk1) / 86400000 - 3 + (wk1.getDay() + 6) % 7) / 7);
    }
    function isoWeekMonday(yr, wk) {
        // Monday of ISO week wk in year yr
        const jan4 = new Date(yr, 0, 4);
        const d = new Date(jan4);
        d.setDate(jan4.getDate() - (jan4.getDay() || 7) + 1 + (wk - 1) * 7);
        return d;
    }
    function isoWeekSunday(yr, wk) {
        const d = isoWeekMonday(yr, wk);
        d.setDate(d.getDate() + 6);
        return d;
    }

    /* ?? Period sync functions — update hidden fields AND auto-apply ??????????????????????????? */
    const hfFromId = '<%= hfDateFrom.ClientID %>';
    const hfToId = '<%= hfDateTo.ClientID %>';

    function syncWeekDates() {
        const fw = Math.max(1, Math.min(53, parseInt(document.getElementById('inpFromWk')?.value) || 1));
        const fwy = parseInt(document.getElementById('inpFromWkYr')?.value) || new Date().getFullYear();
        const tw = Math.max(fw, Math.min(53, parseInt(document.getElementById('inpToWk')?.value) || fw));
        const twy = parseInt(document.getElementById('inpToWkYr')?.value) || fwy;
        document.getElementById(hfFromId).value = toISO(isoWeekMonday(fwy, fw));
        document.getElementById(hfToId).value = toISO(isoWeekSunday(twy, tw));
        triggerAutoApply();
    }
    function syncMonthDates() {
        const fm = parseInt(document.getElementById('inpFromMo')?.value) || 1;
        const fmy = parseInt(document.getElementById('inpFromMoYr')?.value) || new Date().getFullYear();
        const tm = parseInt(document.getElementById('inpToMo')?.value) || 12;
        const tmy = parseInt(document.getElementById('inpToMoYr')?.value) || fmy;
        document.getElementById(hfFromId).value = `${fmy}-${String(fm).padStart(2, '0')}-01`;
        const last = new Date(tmy, tm, 0).getDate();
        document.getElementById(hfToId).value = `${tmy}-${String(tm).padStart(2, '0')}-${last}`;
        triggerAutoApply();
    }
    function syncYearDates() {
        const fy = parseInt(document.getElementById('inpFromYr')?.value) || new Date().getFullYear();
        const ty = parseInt(document.getElementById('inpToYr')?.value) || fy;
        document.getElementById(hfFromId).value = `${fy}-01-01`;
        document.getElementById(hfToId).value = `${ty}-12-31`;
        triggerAutoApply();
    }

    /* ?? Period pill click ????????????????????????????? */
    function setPeriod(p, el) {
        document.getElementById('<%= hfPeriod.ClientID %>').value = p;
        document.getElementById('<%= hfActivePill.ClientID %>').value = p;
        // Only the clicked Period pill stays highlighted (Quick pills cleared)
        clearAllPillsOn();
        el.classList.add('on');
        showFilterForPeriod(p);
        // Compute date range for the new period, then auto-apply
        if (p === 'weekly') syncWeekDates();
        else if (p === 'monthly') syncMonthDates();
        else if (p === 'yearly') syncYearDates();
        else triggerAutoApply();
    }
    function setDateFrom(v) {
        document.getElementById(hfFromId).value = v;
        triggerAutoApply();
    }
    function setDateTo(v) {
        document.getElementById(hfToId).value = v;
        triggerAutoApply();
    }

    /* ?? Helpers ??????????????????????????????????????? */
    const toISO = d => { const p = n => String(n).padStart(2, '0'); return `${d.getFullYear()}-${p(d.getMonth() + 1)}-${p(d.getDate())}`; };
    const hfV = id => (document.getElementById(id) || {}).value || '';
    const pJ = (s, fb) => { try { return s && s.length > 2 ? JSON.parse(s) : fb; } catch { return fb; } };

    /* ??????????????????????????????????????????????????????
       LOAD DATA
    ?????????????????????????????????????????????????????? */
    function loadData() {
        setLoading(true);
        D.oee = pJ(hfV('<%= hfOEE.ClientID %>'), []);
        D.trend = pJ(hfV('<%= hfTrend.ClientID %>'), []);
        D.lineSumm = pJ(hfV('<%= hfLineSumm.ClientID %>'), []);
        D.andonLine = pJ(hfV('<%= hfAndonLine.ClientID %>'), []);
        D.andonIssue = pJ(hfV('<%= hfAndonIssue.ClientID %>'), []);
  D.andonPrd   = pJ(hfV('<%= hfAndonPrd.ClientID %>'), []);
  D.andonShift = pJ(hfV('<%= hfAndonShift.ClientID %>'), []);
  D.andonILW   = pJ(hfV('<%= hfAndonILW.ClientID %>'), []);
  D.mttr       = pJ(hfV('<%= hfMTTR.ClientID %>'), []);
  D.incidents  = pJ(hfV('<%= hfIncidents.ClientID %>'), []);
  D.kpis       = pJ(hfV('<%= hfKPIs.ClientID %>'), {});
  D.meta       = pJ(hfV('<%= hfMeta.ClientID %>'), {});
  D.hours      = pJ(hfV('<%= hfHoursSummary.ClientID %>'), []);
  D.wsState    = pJ(hfV('<%= hfWorkstationState.ClientID %>'), []);

  populateFilters();
  updateOpenCasesButtons();
  renderAll();
  restoreTab();
  setLoading(false);
  document.getElementById('metaLbl').textContent =
    `Updated: ${D.meta.updated||'—'} · ${D.meta.rangeLabel||''}`;
        const err = D.meta.error ? `\u26A0 ${D.meta.error}` : '';
  notify(`Loaded · ${D.oee.length} station rows · ${D.andonLine.reduce((s,r)=>s+r.ev,0)} events${err}`,
         D.meta.error?'err':'ok');
}

function populateFilters() {
  const lines = [...new Set(D.oee.map(r=>r.line))].sort();
  const sl = document.getElementById('selStLine');
  if(sl) sl.innerHTML='<option value="">All Lines</option>'+lines.map(l=>`<option>${l}</option>`).join('');
  const is=[...new Set(D.incidents.map(r=>r.issue))].sort();
  const il=[...new Set(D.incidents.map(r=>r.line))].sort();
  const si=document.getElementById('selIncIss'); if(si) si.innerHTML='<option value="">All Issues</option>'+is.map(x=>`<option>${x}</option>`).join('');
  const sil=document.getElementById('selIncLine'); if(sil) sil.innerHTML='<option value="">All Lines</option>'+il.map(x=>`<option>${x}</option>`).join('');
}

function renderAll() {
  renderKPIs(); renderTrend(); renderRadar(); renderGauges();
  renderEvIssueOv(); renderLineSumm(); renderAndonTrend(); renderBdLineOv();
  renderStTable(); renderScatter(); renderStRank();
  renderAndonKPIs(); renderAndonLine(); renderShift('cShift','shiftGauge');
  renderAndonPrd(); renderAndonLineTable();
  renderMTTR(); renderMTTRTable();
  renderIssueBar(); renderIssuePie(); renderIssueGauge(); renderIssueTable();
  renderMatrix(); renderInc();
  renderHours();
  updateSubs();
}

function updateSubs() {
  const r=D.meta.rangeLabel||'—', p=D.meta.period||'daily';
  document.getElementById('trendSub').textContent=`${cap(p)} · ${r}`;
  document.getElementById('lineSummSub').textContent=r;
  document.getElementById('andonLineSub').textContent=r;
  document.getElementById('mxSub').textContent=r;
}
const cap=s=>s.charAt(0).toUpperCase()+s.slice(1);

/* ?? Colours ??????????????????????????????????????? */
const PAL=['#34d399','#0ea5e9','#22c55e','#f59e0b','#14b8a6','#3b82f6',
           '#84cc16','#06b6d4','#f97316','#a3e635','#38bdf8','#10b981'];
function cc() {
  const dark=document.documentElement.getAttribute('data-theme')!=='light';
  return dark?{grid:'rgba(255,255,255,.05)',text:'#737373',bg:'transparent'}
             :{grid:'rgba(0,0,0,.07)',text:'#6090b0',bg:'transparent'};
}
function mkChart(id,cfg) {
  const el=document.getElementById(id); if(!el) return;
  if(CHARTS[id]){CHARTS[id].destroy();delete CHARTS[id];}
  CHARTS[id]=new Chart(el,cfg); return CHARTS[id];
}

/* ??????????????????????????????????????????????????????
   OVERVIEW
?????????????????????????????????????????????????????? */
function renderKPIs() {
  const k=D.kpis;
    const valid = D.oee.filter(r => r.spt > 0);
    // Weighted aggregate (sum hours across the period, divide once) — matches
    // the Line Summary SQL exactly, instead of averaging daily % values which
    // weights every day equally regardless of volume and is skewed by outliers.
    const totSPT = valid.reduce((s, r) => s + (r.spt || 0), 0);
    const totUPT = valid.reduce((s, r) => s + (r.upt || 0), 0);
    const totRT = valid.reduce((s, r) => s + (r.rt || 0), 0);
    const totUTGood = valid.reduce((s, r) => s + (r.utGood || 0), 0);

    const avgAvail = totSPT > 0 ? totUPT / totSPT * 100 : 0;
    const avgPerf = totUPT > 0 ? totRT / totUPT * 100 : 0;
    const avgQual = totRT > 0 ? totUTGood / totRT * 100 : 0;
    const avgOEE = totSPT > 0 ? totUTGood / totSPT * 100 : 0;

    const lineCnt = new Set(valid.map(r => r.line)).size;
  const staCnt =new Set(valid.map(r=>r.station)).size;
  const items=[
      { lbl: 'Avg OEE', val: fmt1(avgOEE) + '%', fill: avgOEE, c: '#34d399', sub: 'Target 65% \u00b7 ' + staCnt + ' stations', icon: '\uD83D\uDCCA' },
      { lbl: 'Availability', val: fmt1(avgAvail) + '%', fill: avgAvail, c: '#0ea5e9', sub: lineCnt + ' production lines', icon: '\u2705' },
      { lbl: 'Performance', val: fmt1(avgPerf) + '%', fill: avgPerf, c: '#d33483', sub: 'RT / UPT', icon: '\u26A1' },
      { lbl: 'Quality', val: fmt1(avgQual) + '%', fill: avgQual, c: '#f59e0b', sub: 'UT Good / RT', icon: '\uD83D\uDC8E' },
      { lbl: 'Total DT All Station', val: fmt1(k.totalDT) + 'h', fill: Math.min((k.totalDT || 0) / 300 * 100, 100), c: '#ef4444', sub: D.meta.rangeLabel || '—', icon: '\u23F1\uFE0F' },
      { lbl: 'Total Events', val: fmtN(k.totalEv), fill: Math.min((k.totalEv || 0) / 1200 * 100, 100), c: '#14b8a6', sub: 'Avg ' + fmt2(k.avgBD) + 'h/event', icon: '\uD83D\uDD14' },
      { lbl: 'Days w/Data', val: fmtN(k.dateCnt), fill: Math.min((k.dateCnt || 0) / 365 * 100, 100), c: '#3b82f6', sub: 'Production days in range', icon: '\uD83D\uDCC5' },
      { lbl: 'Best Line', val: (k.bestLine || '—').substring(0, 14), fill: 100, c: '#84cc16', sub: 'Highest avg OEE', icon: '\uD83C\uDFC6' },
  ];
  document.getElementById('kpiGrid').innerHTML=items.map(i=>`
  <div class="kpi" style="--kc:${i.c}">
    <span class="kpi-icon">${i.icon}</span>
    <div class="kpi-lbl">${i.lbl}</div>
    <div class="kpi-val" style="font-size:${String(i.val).length>7?'18px':'26px'}">${i.val}</div>
    <div class="kpi-track"><div class="kpi-fill" style="width:${Math.min(i.fill||0,100)}%"></div></div>
    <div class="kpi-hint">${i.sub}</div>
  </div>`).join('');
}
/* ?? OEE Trend line visibility toggle (this chart only) ?????????????? */
let trendHidden = [false, false, false, false];
let trendLineHidden = false; // the dashed linear-regression "direction" line
let trendLineColor = '#ef4444'; // green if trend is rising, red if falling — updated each renderTrend()
function toggleTrendLine(i) {
  trendHidden[i] = !trendHidden[i];
  const ch = CHARTS['cTrend'];
  if (ch) { ch.setDatasetVisibility(i, !trendHidden[i]); ch.update(); }
  updateTrendLegendHTML();
}
function toggleTrendLineOverlay() {
  trendLineHidden = !trendLineHidden;
  const ch = CHARTS['cTrend'];
  if (ch) { ch.setDatasetVisibility(4, !trendLineHidden); ch.update(); }
  updateTrendLegendHTML();
}
function updateTrendLegendHTML() {
  const METRIC_COLORS = ['#34d399', '#0ea5e9', '#d33483', '#f59e0b'];
  const METRIC_LABELS = ['OEE', 'Availability', 'Performance', 'Quality'];
  let html = METRIC_LABELS.map((l, i) => {
    const off = trendHidden[i];
    return `<span class="leg-i trend-toggle" onclick="toggleTrendLine(${i})"
       style="cursor:pointer;user-select:none;padding:3px 9px;border-radius:20px;
              border:1px solid ${off ? 'var(--card-border)' : METRIC_COLORS[i] + '55'};
              background:${off ? 'transparent' : METRIC_COLORS[i] + '18'};
              opacity:${off ? '.5' : '1'};transition:all .15s;">
       <span class="leg-dot" style="background:${METRIC_COLORS[i]};${off ? 'opacity:.4' : ''}"></span>
       <span style="${off ? 'text-decoration:line-through' : ''}">${l}</span></span>`;
  }).join('');
  // Separate chip for the dashed linear-regression trend line — dashed border
  // hints it's a different kind of line from the 4 raw metric series above.
  const tOff = trendLineHidden;
  html += `<span class="leg-i trend-toggle" onclick="toggleTrendLineOverlay()"
     style="cursor:pointer;user-select:none;padding:3px 9px;border-radius:20px;
            border:1px dashed ${tOff ? 'var(--card-border)' : trendLineColor + '88'};
            background:${tOff ? 'transparent' : trendLineColor + '18'};
            opacity:${tOff ? '.5' : '1'};transition:all .15s;">
     <span class="leg-dot" style="background:${trendLineColor};${tOff ? 'opacity:.4' : ''}"></span>
     <span style="${tOff ? 'text-decoration:line-through' : ''}">Trend Line</span></span>`;
  document.getElementById('trendLegend').innerHTML = html;
}

    function renderTrend() {
        const c = cc();
        const labels = [...new Set(D.trend.map(r => r.label))];
        if (!labels.length) { mkChart('cTrend', { type: 'line', data: { labels: [], datasets: [] } }); return; }

        // For each label, average across all lines in D.trend
        const avgByLabel = (key) => labels.map(lb => {
            const rows = D.trend.filter(r => r.label === lb && (r[key] || 0) > 0);
            if (!rows.length) return 0;
            return rows.reduce((s, r) => s + (r[key] || 0), 0) / rows.length;
        });

        const rawOEE = avgByLabel('oee');
        const rawAvail = avgByLabel('avail');
        const rawPerf = avgByLabel('perf');
        const rawQual = avgByLabel('qual');

        // Cap visual: >100 becomes 110
        const cap = arr => arr.map(v => v > 100 ? 110 : v);

        // Linear regression (least squares) over the OEE series only — this is
        // the dotted "direction" trend line, separate from the 4 raw metric
        // lines above. Zero/no-data points are excluded so gaps don't skew the slope.
        const regPts = rawOEE.map((v, i) => ({ x: i, y: v })).filter(p => p.y > 0);
        let trendLineData = [];
        if (regPts.length >= 2) {
            const n = regPts.length;
            const sumX = regPts.reduce((s, p) => s + p.x, 0);
            const sumY = regPts.reduce((s, p) => s + p.y, 0);
            const sumXY = regPts.reduce((s, p) => s + p.x * p.y, 0);
            const sumX2 = regPts.reduce((s, p) => s + p.x * p.x, 0);
            const denom = (n * sumX2 - sumX * sumX) || 1;
            const slope = (n * sumXY - sumX * sumY) / denom;
            const intercept = (sumY - slope * sumX) / n;
            trendLineData = labels.map((_, i) => +(slope * i + intercept).toFixed(2));
            trendLineColor = slope >= 0 ? '#22c55e' : '#ef4444';
        }

        const ds = [
            {
                label: 'OEE',
                data: cap(rawOEE),
                borderColor: '#34d399', backgroundColor: 'rgba(52,211,153,.12)',
                borderWidth: 2.5, pointRadius: 0, pointHoverRadius: 3, pointHoverBackgroundColor: '#34d399',
                tension: .35, fill: true, order: 1, hidden: trendHidden[0]
            },
            {
                label: 'Availability',
                data: cap(rawAvail),
                borderColor: '#0ea5e9', backgroundColor: 'transparent',
                borderWidth: 1.5, pointRadius: 0, pointHoverRadius: 3, pointHoverBackgroundColor: '#0ea5e9',
                tension: .35, order: 2, hidden: trendHidden[1]
            },
            {
                label: 'Performance',
                data: cap(rawPerf),
                borderColor: '#d33483', backgroundColor: 'transparent',
                borderWidth: 1.5, pointRadius: 0, pointHoverRadius: 3, pointHoverBackgroundColor: '#d33483',
                tension: .35, order: 3, hidden: trendHidden[2]
            },
            {
                label: 'Quality',
                data: cap(rawQual),
                borderColor: '#f59e0b', backgroundColor: 'transparent',
                borderWidth: 1.5, pointRadius: 0, pointHoverRadius: 3, pointHoverBackgroundColor: '#f59e0b',
                tension: .35, order: 4, hidden: trendHidden[3]
            },
            {
                label: 'OEE Trend Line',
                data: trendLineData,
                borderColor: trendLineColor, backgroundColor: 'transparent',
                borderWidth: 2, borderDash: [6, 4], pointRadius: 0, pointHitRadius: 0,
                tension: 0, fill: false, order: 0, hidden: trendLineHidden
            }
        ];

        // Determine flexible Y max: round up to nearest 10 above max value
        const allVals = [...rawOEE, ...rawAvail, ...rawPerf, ...rawQual].filter(v => v > 0);
        const dataMax = allVals.length ? Math.max(...allVals) : 100;
        const yMax = dataMax > 100 ? 110 : Math.ceil(dataMax / 10) * 10 + 10;

        mkChart('cTrend', {
            type: 'line',
            data: { labels, datasets: ds },
            options: {
                responsive: true, maintainAspectRatio: false,
                interaction: { mode: 'index', intersect: false },
                plugins: {
                    legend: { display: false },
                    tooltip: {
                        callbacks: {
                            label: ctx => {
                                if (ctx.dataset.label === 'OEE Trend Line') {
                                    return ` OEE Trend Line: ${fmt1(ctx.parsed.y)}%`;
                                }
                                const raw = [rawOEE, rawAvail, rawPerf, rawQual][ctx.datasetIndex];
                                const v = raw ? raw[ctx.dataIndex] : ctx.parsed.y;
                                return ` ${ctx.dataset.label}: ${fmt1(v)}%${v > 100 ? ' \u2191' : ''}`;
                            }
                        }
                    }
                },
                scales: {
                    x: {
                        ticks: { color: c.text, font: { size: 9, family: 'Poppins' }, maxTicksLimit: 14 },
                        grid: { color: c.grid }
                    },
                    y: {
                        min: 0, max: yMax,
                        ticks: {
                            color: c.text, font: { size: 9 },
                            callback: v => v === 110 ? '>100%' : v + '%'
                        },
                        grid: { color: c.grid }
                    }
                }
            }
        });

        // Legend (clickable — toggles that line's visibility, this chart only)
        updateTrendLegendHTML();
    }
function renderRadar() {
  const c=cc(); const valid=D.oee.filter(r=>r.spt>0);
  const avg=key=>{const v=valid.map(r=>r[key]||0).filter(x=>x>0);return v.length?(v.reduce((s,x)=>s+x,0)/v.length).toFixed(1):0;};
  mkChart('cRadar',{type:'radar',
    data:{labels:['Availability','Performance','Quality','OEE'],datasets:[{label:'Avg',
      data:[avg('avail'),avg('perf'),avg('qual'),avg('oee')],
      borderColor:'#34d399',backgroundColor:'rgba(52,211,153,.12)',pointBackgroundColor:'#34d399',pointRadius:4}]},
    options:{responsive:true,maintainAspectRatio:false,
      scales:{r:{min:0,max:100,ticks:{stepSize:25,color:c.text,font:{size:9},backdropColor:'transparent'},
        grid:{color:c.grid},pointLabels:{color:c.text,font:{size:10,family:'Poppins'}}}},
      plugins:{legend:{display:false}}}});
}
function renderGauges() {
  const valid=D.oee.filter(r=>r.spt>0);
  const avg=key=>{const v=valid.map(r=>r[key]||0).filter(x=>x>0);return v.length?(v.reduce((s,x)=>s+x,0)/v.length):0;};
  const items=[{lbl:'Availability',val:avg('avail'),c:'#0ea5e9'},{lbl:'Performance',val:avg('perf'),c:'#22c55e'},
               {lbl:'Quality',val:avg('qual'),c:'#f59e0b'},{lbl:'OEE',val:avg('oee'),c:'#34d399',bold:true}];
  document.getElementById('gaugeList').innerHTML=items.map(it=>`
  <div class="g-row">
    <span class="g-lbl" style="${it.bold?'font-weight:600;color:var(--t1)':''}">${it.lbl}</span>
    <div class="g-outer"><div class="g-inner" style="width:${Math.min(it.val,100)}%;background:${it.c}"></div></div>
    <span class="g-pct" style="color:${it.c};${it.bold?'font-size:13px':''}">${fmt1(it.val)}%</span>
  </div>`).join('');
}

/* Event Count by Issue (donut) — Overview page. Click a slice to see which
   line that issue hits hardest, with the hours breakdown per line. */
function renderEvIssueOv() {
  mkChart('cEvIssueOv',{type:'doughnut',data:{labels:D.andonIssue.map(r=>r.issue),
    datasets:[{data:D.andonIssue.map(r=>r.ev),backgroundColor:PAL,borderWidth:0,hoverOffset:4}]},
    options:{responsive:true,maintainAspectRatio:false,cutout:'58%',
      onClick:(_,els)=>{if(els.length)drillIssueLine(D.andonIssue[els[0].index].issue);},
      plugins:{legend:{display:false},tooltip:{callbacks:{label:ctx=>ctx.label+': '+ctx.parsed+' events'}}}}});

  const s=[...D.andonIssue].sort((a,b)=>b.bd-a.bd).slice(0,5);const m=s.length?s[0].bd:1;
  document.getElementById('evIssueGaugeOv').innerHTML=s.map((r,i)=>`<div class="g-row">
    <span class="g-lbl" title="${r.issue}">${r.issue.substring(0,22)}</span>
    <div class="g-outer"><div class="g-inner" style="width:${r.bd/m*100}%;background:${PAL[i]}"></div></div>
    <span class="g-pct" style="color:${PAL[i]}">${fmt1(r.bd)}h</span></div>`).join('');
}
    function drillIssueLine(issue) {
        const c = cc(); const rows = D.andonILW.filter(r => r.issue === issue); const map = {};
        rows.forEach(r => { if (!map[r.line]) map[r.line] = { bd: 0, ev: 0 }; map[r.line].bd += r.bd; map[r.line].ev += r.ev; });
        const full = Object.entries(map).sort((a, b) => b[1].bd - a[1].bd);
        const totBD = full.reduce((a, [, v]) => a + v.bd, 0), totEv = full.reduce((a, [, v]) => a + v.ev, 0);
        const s = full.slice(0, 15); //jumlah line
  document.getElementById('ovIssueDrillCard').style.display='';
  document.getElementById('ovIssueDrillTitle').textContent=issue;
  document.getElementById('ovIssueDrillSub').textContent=`${totEv} events · ${fmt2(totBD)}h total · most on ${s.length?s[0][0]:'—'} (${s.length?fmt2(s[0][1].bd):'0'}h)`;
  mkChart('cOvIssueDrill',{type:'bar',data:{labels:s.map(([k])=>k),datasets:[{label:'BD Hours',
    data:s.map(([,v])=>+v.bd.toFixed(2)),backgroundColor:s.map((_,i)=>PAL[i%PAL.length]+'cc'),borderRadius:4}]},
    options:{indexAxis:'y',responsive:true,maintainAspectRatio:false,
      onClick:(_,els)=>{if(els.length)openIncidentModal(s[els[0].index][0], issue);},
      plugins:{legend:{display:false},tooltip:{callbacks:{label:ctx=>fmt2(ctx.parsed.x)+'h ('+s[ctx.dataIndex][1].ev+' events)'}}},
      scales:{x:{ticks:{color:c.text,font:{size:9}},grid:{color:c.grid}},y:{ticks:{color:c.text,font:{size:9}},grid:{display:false}}}}});
  document.getElementById('ovIssueDrillCard').scrollIntoView({behavior:'smooth',block:'start'});
}
function clearIssueDrill() {
  document.getElementById('ovIssueDrillCard').style.display='none';
  if(CHARTS['cOvIssueDrill']){CHARTS['cOvIssueDrill'].destroy();delete CHARTS['cOvIssueDrill'];}
}

function renderBdLineOv() {
  const c=cc();const tot={};D.andonLine.forEach(r=>{tot[r.line]=(tot[r.line]||0)+r.bd;});
  const s=Object.entries(tot).sort((a,b)=>b[1]-a[1]).slice(0,14);
  mkChart('cBdLineOv',{type:'bar',data:{labels:s.map(([l])=>l),datasets:[{label:'BD Hours',
    data:s.map(([,v])=>+v.toFixed(2)),backgroundColor:s.map((_,i)=>PAL[i%PAL.length]+'bb'),borderRadius:5}]},
    options:{responsive:true,maintainAspectRatio:false,plugins:{legend:{display:false}},
      onClick:(_,els)=>{if(els.length)drillLineIssue(s[els[0].index][0],'ov');},
      scales:{x:{ticks:{color:c.text,font:{size:9}},grid:{color:c.grid}},y:{ticks:{color:c.text,font:{size:9}},grid:{color:c.grid}}}}});
}

/* ?? Line -> Issue drill-down (shared: Overview 'ov' + Andon Monitor 'andon') ?? */
const LINE_DRILL_TARGETS = {
  ov:    { card:'ovLineDrillCard',    title:'ovLineDrillTitle',    sub:'ovLineDrillSub',    chart:'cOvLineDrill' },
  andon: { card:'andonLineDrillCard', title:'andonLineDrillTitle', sub:'andonLineDrillSub', chart:'cAndonLineDrill' }
};
function drillLineIssue(line, target) {
  const t=LINE_DRILL_TARGETS[target]||LINE_DRILL_TARGETS.ov;
  const c=cc();const rows=D.andonILW.filter(r=>r.line===line);const map={};
  rows.forEach(r=>{if(!map[r.issue])map[r.issue]={bd:0,ev:0};map[r.issue].bd+=r.bd;map[r.issue].ev+=r.ev;});
  const s=Object.entries(map).sort((a,b)=>b[1].bd-a[1].bd);
  const totBD=s.reduce((a,[,v])=>a+v.bd,0), totEv=s.reduce((a,[,v])=>a+v.ev,0);
  document.getElementById(t.card).style.display='';
  document.getElementById(t.title).textContent=line;
  document.getElementById(t.sub).textContent=`${totEv} events · ${fmt2(totBD)}h total`;
  mkChart(t.chart,{type:'bar',data:{labels:s.map(([k])=>k),datasets:[{label:'BD Hours',
    data:s.map(([,v])=>+v.bd.toFixed(2)),backgroundColor:s.map((_,i)=>PAL[i%PAL.length]+'cc'),borderRadius:4}]},
    options:{indexAxis:'y',responsive:true,maintainAspectRatio:false,
      onClick:(_,els)=>{if(els.length)openIncidentModal(line, s[els[0].index][0]);},
      plugins:{legend:{display:false},tooltip:{callbacks:{label:ctx=>fmt2(ctx.parsed.x)+'h ('+s[ctx.dataIndex][1].ev+' events)'}}},
      scales:{x:{ticks:{color:c.text,font:{size:9}},grid:{color:c.grid}},y:{ticks:{color:c.text,font:{size:9}},grid:{display:false}}}}});
  document.getElementById(t.card).scrollIntoView({behavior:'smooth',block:'start'});
}
function clearLineDrill(target) {
  const t=LINE_DRILL_TARGETS[target]||LINE_DRILL_TARGETS.ov;
  document.getElementById(t.card).style.display='none';
  if(CHARTS[t.chart]){CHARTS[t.chart].destroy();delete CHARTS[t.chart];}
}

function renderLineSumm() {
  const oc=v=>v>=65?'b-teal':v>=50?'b-warn':v>0?'b-red':'';
  document.getElementById('tbLine').innerHTML=D.lineSumm.length
    ?D.lineSumm.map(r=>`<tr><td class="hi-left">${r.line}</td><td class="tr">${r.stations}</td>
      <td class="tr">${fmtPct(r.avail)}</td><td class="tr">${fmtPct(r.perf)}</td><td class="tr">${fmtPct(r.qual)}</td>
      <td class="tr"><span class="badge ${oc(r.oee)}">${fmt1(r.oee)}%</span></td>
      <td class="mono" style="color:${r.dt>0?'var(--danger)':'var(--t3)'}">${fmt2(r.dt)}</td></tr>`).join('')
      :'<tr><td colspan="7"><div class="empty"><div class="empty-icon">\uD83D\uDCCA</div>No data</div></td></tr>';
}
function renderAndonTrend() {
  const c=cc();
  mkChart('cAndonTrend',{data:{labels:D.andonPrd.map(r=>r.label),datasets:[
    {type:'bar',label:'Events',data:D.andonPrd.map(r=>r.ev),backgroundColor:'rgba(52,211,153,.3)',yAxisID:'y2',order:2},
    {type:'line',label:'BD Hrs',data:D.andonPrd.map(r=>r.bd),borderColor:'#ef4444',backgroundColor:'rgba(239,68,68,.08)',
     fill:true,tension:.3,pointRadius:4,pointBackgroundColor:'#ef4444',yAxisID:'y1',order:1}]},
    options:{responsive:true,maintainAspectRatio:false,plugins:{legend:{display:false}},
      scales:{y1:{type:'linear',position:'left',ticks:{color:'#ef4444',font:{size:9},callback:v=>v+'h'},grid:{color:c.grid}},
              y2:{type:'linear',position:'right',ticks:{color:'#34d399',font:{size:9}},grid:{display:false}},
              x:{ticks:{color:c.text,font:{size:9},maxTicksLimit:14},grid:{color:c.grid}}}}});
}
function renderShift(chartId,gaugeId) {
  const SC=['#0ea5e9','#34d399','#f59e0b'];
  const labels=D.andonShift.map(r=>'Shift '+r.sh);const data=D.andonShift.map(r=>r.bd);
  const total=data.reduce((s,v)=>s+v,0);
  mkChart(chartId,{type:'doughnut',data:{labels,datasets:[{data,backgroundColor:SC,borderWidth:0,hoverOffset:4}]},
    options:{responsive:true,maintainAspectRatio:false,cutout:'65%',
      plugins:{legend:{display:false},tooltip:{callbacks:{label:ctx=>ctx.label+': '+fmt1(ctx.parsed)+'h'}}}}});
  const el=document.getElementById(gaugeId);
  if(el) el.innerHTML=D.andonShift.map((r,i)=>`<div class="g-row">
    <span class="g-lbl">Shift ${r.sh}</span>
    <div class="g-outer"><div class="g-inner" style="width:${total>0?r.bd/total*100:0}%;background:${SC[i]}"></div></div>
    <span class="g-pct" style="color:${SC[i]}">${fmt1(r.bd)}h</span></div>`).join('');
}

/* ??????????????????????????????????????????????????????
   STATION DETAIL
?????????????????????????????????????????????????????? */
function renderStTable() {
  const lf=document.getElementById('selStLine')?.value||'';
  const sf=document.getElementById('selSort')?.value||'oee';
  const mf=parseFloat(document.getElementById('selMinOEE')?.value||'0');
  let rows=D.oee.filter(r=>(!lf||r.line===lf)&&(mf===0||r.oee>=mf));
  rows.sort((a,b)=>(b[sf]||0)-(a[sf]||0));
  document.getElementById('stCnt').textContent=rows.length+' rows';
  const oc=v=>v>=65?'b-teal':v>=50?'b-warn':v>0?'b-red':'';
  document.getElementById('tbStation').innerHTML=rows.length
    ?rows.map((r,i)=>`<tr><td class="dim">${i+1}</td>
      <td class="dim" style="white-space:nowrap">${r.dateLabel}</td>
      <td class="hi">${r.line}</td><td>${r.station}</td>
      <td class="mono">${fmt3(r.spt)}</td>
      <td class="mono" style="color:${r.dt>0?'var(--danger)':'var(--t3)'}">${fmt3(r.dt)}</td>
      <td class="mono">${fmt3(r.upt)}</td><td class="mono">${fmt3(r.rt)}</td>
      <td class="mono" style="color:var(--green)">${fmt3(r.utGood)}</td>
      <td class="mono" style="color:var(--danger)">${fmt3(r.utBad)}</td>
      <td class="tr">${fmtPct(r.avail)}</td><td class="tr">${fmtPct(r.perf)}</td>
      <td class="tr">${fmtPct(r.qual)}</td>
      <td class="tr"><span class="badge ${oc(r.oee)}">${r.oee>0?fmt1(r.oee)+'%':'—'}</span></td>
    </tr>`).join('')
      :'<tr><td colspan="14"><div class="empty"><div class="empty-icon">\uD83D\uDD0D</div>No data</div></td></tr>';
}
function renderScatter() {
  const c=cc();const pts=D.oee.filter(r=>r.spt>0&&r.avail>0&&r.oee>0).map(r=>({x:r.avail,y:r.oee,label:r.station}));
  mkChart('cScatter',{type:'scatter',data:{datasets:[{label:'Station',data:pts,backgroundColor:'rgba(52,211,153,.55)',pointRadius:5,pointHoverRadius:7}]},
    options:{responsive:true,maintainAspectRatio:false,
      plugins:{legend:{display:false},tooltip:{callbacks:{label:ctx=>`${ctx.raw.label}: A=${fmt1(ctx.raw.x)}% OEE=${fmt1(ctx.raw.y)}%`}}},
      scales:{x:{title:{display:true,text:'Availability %',color:c.text,font:{size:10}},ticks:{color:c.text,font:{size:9}},grid:{color:c.grid}},
              y:{title:{display:true,text:'OEE %',color:c.text,font:{size:10}},ticks:{color:c.text,font:{size:9}},grid:{color:c.grid}}}}});
}
function renderStRank() {
  const c=cc();const stMap={};
  D.oee.filter(r=>r.spt>0).forEach(r=>{if(!stMap[r.station])stMap[r.station]=[];stMap[r.station].push(r.oee||0);});
  const avg=arr=>arr.length?(arr.reduce((s,v)=>s+v,0)/arr.length).toFixed(1):0;
  const sorted=Object.entries(stMap).map(([s,v])=>({s,oee:+avg(v)})).sort((a,b)=>b.oee-a.oee).slice(0,15);
  mkChart('cStRank',{type:'bar',data:{labels:sorted.map(r=>r.s),datasets:[{label:'Avg OEE%',data:sorted.map(r=>r.oee),
    backgroundColor:sorted.map(r=>r.oee>=65?'rgba(52,211,153,.75)':r.oee>=50?'rgba(245,158,11,.75)':'rgba(239,68,68,.75)'),borderRadius:4}]},
    options:{indexAxis:'y',responsive:true,maintainAspectRatio:false,plugins:{legend:{display:false}},
      scales:{x:{min:0,max:110,ticks:{color:c.text,font:{size:9},callback:v=>v+'%'},grid:{color:c.grid}},y:{ticks:{color:c.text,font:{size:9}},grid:{display:false}}}}});
}

/* ??????????????????????????????????????????????????????
   ANDON MONITOR
?????????????????????????????????????????????????????? */
function renderAndonKPIs() {
  const tot=D.andonLine.reduce((s,r)=>({bd:s.bd+r.bd,ev:s.ev+r.ev}),{bd:0,ev:0});
  const avgBD=tot.ev>0?tot.bd/tot.ev:0;
  const worst=[...D.andonLine].sort((a,b)=>b.bd-a.bd)[0]||{line:'—',bd:0};
    const items = [{ lbl: 'Total BD Hours', val: fmt1(tot.bd) + 'h', fill: tot.bd / 310 * 100, c: '#ef4444', sub: D.meta.rangeLabel || '—', icon: '\u23F1\uFE0F' },
        { lbl: 'Total Events', val: fmtN(tot.ev), fill: tot.ev / 1200 * 100, c: '#f59e0b', sub: `Avg ${fmt2(avgBD)}h/event`, icon: '\uD83D\uDD14' },
        { lbl: 'Avg BD/Event', val: fmt2(avgBD) + 'h', fill: avgBD / 0.5 * 100, c: '#0ea5e9', sub: `\u2248 ${Math.round(avgBD * 60)} min`, icon: '\uD83D\uDCC8' },
        { lbl: 'Worst Line', val: (worst.line || '—').substring(0, 14), fill: worst.bd / 50 * 100, c: '#34d399', sub: fmt1(worst.bd) + 'h DT', icon: '\uD83D\uDEA8' }];
  document.getElementById('andonKPI').innerHTML=items.map(i=>`
  <div class="kpi" style="--kc:${i.c}"><span class="kpi-icon">${i.icon}</span>
    <div class="kpi-lbl">${i.lbl}</div>
    <div class="kpi-val" style="font-size:${String(i.val).length>8?'18px':'24px'}">${i.val}</div>
    <div class="kpi-track"><div class="kpi-fill" style="width:${Math.min(i.fill||0,100)}%"></div></div>
    <div class="kpi-hint">${i.sub}</div></div>`).join('');
}
function renderAndonLine() {
  const c=cc();const s=[...D.andonLine].sort((a,b)=>b.bd-a.bd).slice(0,14);
  mkChart('cAndonLine',{type:'bar',data:{labels:s.map(r=>r.line),datasets:[{label:'BD Hours',
    data:s.map(r=>+r.bd.toFixed(2)),backgroundColor:'rgba(239,68,68,.72)',borderRadius:5}]},
    options:{responsive:true,maintainAspectRatio:false,plugins:{legend:{display:false}},
      onClick:(_,els)=>{if(els.length)drillLineIssue(s[els[0].index].line,'andon');},
      scales:{x:{ticks:{color:c.text,font:{size:9}},grid:{color:c.grid}},y:{ticks:{color:c.text,font:{size:9}},grid:{color:c.grid}}}}});
}
function renderAndonPrd() {
  const c=cc();
  mkChart('cAndonPrd',{type:'line',data:{labels:D.andonPrd.map(r=>r.label),datasets:[{label:'BD Hours',
    data:D.andonPrd.map(r=>r.bd),borderColor:'#ef4444',backgroundColor:'rgba(239,68,68,.1)',fill:true,
    tension:.3,pointRadius:4,pointBackgroundColor:'#ef4444'}]},
    options:{responsive:true,maintainAspectRatio:false,plugins:{legend:{display:false}},
      scales:{x:{ticks:{color:c.text,font:{size:9},maxTicksLimit:14},grid:{color:c.grid}},y:{ticks:{color:c.text,font:{size:9}},grid:{color:c.grid}}}}});
}
function renderAndonLineTable() {
  const map={};D.andonLine.forEach(r=>{if(!map[r.line])map[r.line]={ev:0,bd:0};map[r.line].ev+=r.ev;map[r.line].bd=+(map[r.line].bd+r.bd).toFixed(2);});
  const rows=Object.entries(map).sort((a,b)=>b[1].bd-a[1].bd);
  const max=rows.length?rows[0][1].bd:1;
  document.getElementById('tbAndonLine').innerHTML=rows.map(([l,v],i)=>`<tr>
    <td class="dim">${i+1}</td>
    <td class="hi-left" style="max-width:160px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap">${l}</td>
    <td class="tr">${v.ev}</td><td class="mono">${fmt2(v.bd)}</td>
    <td><div class="prog"><div class="prog-bar"><div class="prog-fill" style="width:${v.bd/max*100}%;background:#ef4444"></div></div>
    <span class="prog-pct" style="color:#ef4444">${Math.round(v.bd/max*100)}%</span></div></td></tr>`).join('');
}
function renderMTTR() {
  const c=cc();const top=D.mttr.slice(0,15);const vals=top.map(r=>+r.mttr.toFixed(3));
  const avg=vals.length?vals.reduce((s,v)=>s+v,0)/vals.length:0;
  mkChart('cMTTR',{type:'bar',data:{labels:top.map(r=>r.tech),datasets:[{label:'MTTR(h)',data:vals,
    backgroundColor:vals.map(v=>v>avg?'rgba(239,68,68,.75)':'rgba(52,211,153,.75)'),borderRadius:4}]},
    options:{indexAxis:'y',responsive:true,maintainAspectRatio:false,
      plugins:{legend:{display:false},tooltip:{callbacks:{label:ctx=>`MTTR: ${fmt2(ctx.parsed.x)}h (${Math.round(ctx.parsed.x*60)} min)`}}},
      scales:{x:{ticks:{color:c.text,font:{size:9},callback:v=>v+'h'},grid:{color:c.grid}},y:{ticks:{color:c.text,font:{size:10,family:'Poppins'}},grid:{display:false}}}}});
}
function renderMTTRTable() {
  const s=[...D.mttr].sort((a,b)=>b.mttr-a.mttr);const m=s.length?s[0].mttr:1;
  document.getElementById('tbMTTR').innerHTML=s.length
    ?s.map((r,i)=>{const cl=r.mttr>m*.66?'b-red':r.mttr>m*.33?'b-warn':'b-teal';
      return `<tr><td class="dim">${i+1}</td><td class="hi-left">${r.tech}</td>
        <td class="tr">${r.ev}</td><td class="mono">${fmt2(r.totalBD)}</td>
        <td class="tr"><span class="badge ${cl}">${fmt2(r.mttr)}h</span></td>
        <td class="mono">${Math.round(r.mttr*60)}</td></tr>`;}).join('')
      :'<tr><td colspan="6"><div class="empty"><div class="empty-icon">\uD83D\uDC77</div>No data</div></td></tr>';
}

/* ??????????????????????????????????????????????????????
   ISSUE ANALYSIS
?????????????????????????????????????????????????????? */
function renderIssueBar() {
  const c=cc();const s=[...D.andonIssue].sort((a,b)=>b.bd-a.bd);
  mkChart('cIssueBar',{type:'bar',data:{labels:s.map(r=>r.issue),datasets:[{label:'BD Hours',
    data:s.map(r=>r.bd),backgroundColor:s.map((_,i)=>PAL[i%PAL.length]+'cc'),borderRadius:4}]},
    options:{indexAxis:'y',responsive:true,maintainAspectRatio:false,plugins:{legend:{display:false}},
      onClick:(_,els)=>{if(els.length)drillP2(s[els[0].index].issue,PAL[els[0].index%PAL.length]);},
      scales:{x:{ticks:{color:c.text,font:{size:9}},grid:{color:c.grid}},y:{ticks:{color:c.text,font:{size:9}},grid:{display:false}}}}});
}
function drillP2(issue,color) {
  const c=cc();const rows=D.incidents.filter(r=>r.issue===issue);const map={};
  rows.forEach(r=>{const k=(r.c||'(no comment)').substring(0,70).trim()||'(no comment)';
    if(!map[k])map[k]={bd:0,ev:0};map[k].bd+=r.bd;map[k].ev++;});
  const s=Object.entries(map).sort((a,b)=>b[1].bd-a[1].bd).slice(0,20);
  document.getElementById('p2Card').style.display='';
  document.getElementById('p2Title').textContent=issue;
  document.getElementById('p2Sub').textContent=`${rows.length} incidents · ${fmt2(rows.reduce((a,r)=>a+r.bd,0))}h total`;
  mkChart('cP2',{type:'bar',data:{labels:s.map(([k])=>k),datasets:[{label:'BD Hours',
    data:s.map(([,v])=>+v.bd.toFixed(2)),backgroundColor:color+'bb',borderRadius:4}]},
    options:{indexAxis:'y',responsive:true,maintainAspectRatio:false,
      plugins:{legend:{display:false},tooltip:{callbacks:{label:ctx=>fmt2(ctx.parsed.x)+'h ('+s[ctx.dataIndex][1].ev+' events)'}}},
      scales:{x:{ticks:{color:c.text,font:{size:9}},grid:{color:c.grid}},y:{ticks:{color:c.text,font:{size:9},maxTicksLimit:20},grid:{display:false}}}}});
  document.getElementById('p2Card').scrollIntoView({behavior:'smooth',block:'start'});
}
function clearP2() {
  document.getElementById('p2Card').style.display='none';
  if(CHARTS['cP2']){CHARTS['cP2'].destroy();delete CHARTS['cP2'];}
}
function renderIssuePie() {
  mkChart('cIssuePie',{type:'doughnut',data:{labels:D.andonIssue.map(r=>r.issue),
    datasets:[{data:D.andonIssue.map(r=>r.ev),backgroundColor:PAL,borderWidth:0,hoverOffset:4}]},
    options:{responsive:true,maintainAspectRatio:false,cutout:'58%',
      plugins:{legend:{display:false},tooltip:{callbacks:{label:ctx=>ctx.label+': '+ctx.parsed+' events'}}}}});
}
function renderIssueGauge() {
  const s=[...D.andonIssue].sort((a,b)=>b.bd-a.bd).slice(0,5);const m=s.length?s[0].bd:1;
  document.getElementById('issueGauge').innerHTML=s.map((r,i)=>`<div class="g-row">
    <span class="g-lbl" title="${r.issue}">${r.issue.substring(0,22)}</span>
    <div class="g-outer"><div class="g-inner" style="width:${r.bd/m*100}%;background:${PAL[i]}"></div></div>
    <span class="g-pct" style="color:${PAL[i]}">${fmt1(r.bd)}h</span></div>`).join('');
}
function renderIssueTable() {
  const s=[...D.andonIssue].sort((a,b)=>b.bd-a.bd);const total=s.reduce((x,r)=>x+r.bd,0);
  document.getElementById('tbIssue').innerHTML=s.map((r,i)=>`
  <tr style="cursor:pointer" onclick="drillP2('${r.issue.replace(/'/g,"\\'")}','${PAL[i%PAL.length]}')">
    <td class="dim">${i+1}</td>
    <td class="hi-left"><span style="display:inline-block;width:8px;height:8px;border-radius:2px;background:${PAL[i%PAL.length]};margin-right:7px;vertical-align:middle"></span>${r.issue}</td>
    <td class="mono">${fmtN(r.ev)}</td><td class="mono">${fmt2(r.bd)}</td>
    <td><div class="prog"><div class="prog-bar"><div class="prog-fill" style="width:${total?r.bd/total*100:0}%;background:${PAL[i%PAL.length]}"></div></div>
    <span class="prog-pct" style="color:${PAL[i%PAL.length]}">${total?fmt1(r.bd/total*100):'0'}%</span></div></td>
    <td class="mono">${fmt2(r.bd/r.ev)}</td></tr>`).join('');
}

/* ??????????????????????????????????????????????????????
   ISSUE MATRIX + TOP INCIDENTS (merged page)
?????????????????????????????????????????????????????? */
function renderMatrix() {
  const metric=document.getElementById('selMxMetric')?.value||'bd';
  const lines=[...new Set(D.andonILW.map(r=>r.line))];
  const issues=[...new Set(D.andonILW.map(r=>r.issue))];
  const mat={};D.andonILW.forEach(r=>{const k=r.line+'|'+r.issue;mat[k]=(mat[k]||0)+(metric==='bd'?r.bd:r.ev);});
  const vals=Object.values(mat).filter(v=>v>0);const max=vals.length?Math.max(...vals):1;
  const p33=vals.length?[...vals].sort((a,b)=>a-b)[Math.floor(vals.length*.33)]:max*.33;
  const p66=vals.length?[...vals].sort((a,b)=>a-b)[Math.floor(vals.length*.66)]:max*.66;
  const hc=v=>v===0?'hm0':v<=p33?'hm-lo':v<=p66?'hm-md':'hm-hi';
  const ab=s=>s.replace(' Issue','').replace(' & accessories','').substring(0,20);
  document.getElementById('mxHead').innerHTML='<tr><th>Line</th>'+issues.map(i=>`<th class="thr" style="min-width:58px;font-size:9px">${ab(i)}</th>`).join('')+'<th class="thr">Total</th></tr>';
  document.getElementById('mxBody').innerHTML=lines.map(line=>{
    const cells=issues.map(iss=>{const v=mat[line+'|'+iss]||0;
      return `<td class="tr"><span class="hm ${hc(v)}">${v===0?'—':(metric==='bd'?fmt1(v):v)}</span></td>`;}).join('');
    const tot=issues.reduce((s,iss)=>s+(mat[line+'|'+iss]||0),0);
    return `<tr><td class="hi-left" style="white-space:nowrap;font-size:11px">${line}</td>${cells}<td class="mono">${metric==='bd'?fmt1(tot):tot}</td></tr>`;
  }).join('');
}
function renderInc() {
  const fi=document.getElementById('selIncIss')?.value||'';
  const fl=document.getElementById('selIncLine')?.value||'';
  const fm=parseFloat(document.getElementById('selMinBD')?.value||'0');
  const rows=D.incidents.filter(r=>(!fi||r.issue===fi)&&(!fl||r.line===fl)&&r.bd>=fm);
  document.getElementById('incCnt').textContent=rows.length+' incidents';
  document.getElementById('tbInc').innerHTML=rows.length
    ?rows.map((r,i)=>`<tr>
      <td class="dim">${i+1}</td>
      <td class="dim" style="white-space:nowrap">${r.d}</td>
      <td class="hi-left" style="max-width:150px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap">${r.line}</td>
      <td style="color:var(--t2)">${r.issue}</td><td class="tr">${r.sh}</td>
      <td class="tr"><span class="badge ${r.bd>=3?'b-red':r.bd>=1?'b-warn':'b-blue'}">${fmt2(r.bd)}h</span></td>
      <td class="dim">${r.evState||'—'}</td><td class="dim">${r.tech||'—'}</td>
      <td class="dim" style="max-width:220px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap">${r.c||r.cn||'—'}</td>
    </tr>`).join('')
      :'<tr><td colspan="9"><div class="empty"><div class="empty-icon">\uD83D\uDCED</div>No incidents match filter</div></td></tr>';
}

/* ??????????????????????????????????????????????????????
   INCIDENT DETAIL MODAL (drill-down from Issue Breakdown bar charts)
   Reuses the global .modal / .modal-inner system (mfg-theme.css section 13).
?????????????????????????????????????????????????????? */
let _incModalRows = [];
let _incModalSort = { key: 'd', dir: -1 };

/* Shows ALL currently-open incidents (DateTimeNorm still null) in D.incidents —
   D.incidents already respects whatever Area/Line/Station/date filter is
   active, so this reflects "open cases under the current filter", not tied
   to any single line+issue bar. */
let _incShowLineCol = false; // Line column only makes sense when spanning multiple lines
function openOpenCasesModal() {
  _incShowLineCol = true;
  _incModalRows = D.incidents.filter(r => !r.dateTimeNorm).map(r => ({ ...r, status: 'Open' }));
  document.getElementById('incModalTitle').textContent = 'Open Andon Cases';
  const totBD = _incModalRows.reduce((s, r) => s + (r.bd || 0), 0);
  document.getElementById('incModalSub').textContent =
    `${_incModalRows.length} open case(s) · ${fmt2(totBD)}h so far · ${D.meta.rangeLabel || 'current filter'}`;
  _incModalSort = { key: 'd', dir: -1 };
  renderIncidentModalTable();
  document.getElementById('incidentModal').classList.add('open');
}
function updateOpenCasesButtons() {
  const cnt = D.incidents.filter(r => !r.dateTimeNorm).length;
  const label = cnt > 0 ? `(${cnt})` : '';
  ['openCasesCountOv', 'openCasesCountAndon'].forEach(id => {
    const el = document.getElementById(id);
    if (el) el.textContent = label;
  });
}

function openIncidentModal(line, issue) {
  _incShowLineCol = false;
  _incModalRows = D.incidents.filter(r => r.line === line && r.issue === issue)
    .map(r => ({ ...r, status: r.status || (r.dateTimeNorm ? 'Closed' : 'Open') }));
  document.getElementById('incModalTitle').textContent = `${line} — ${issue}`;
  const totBD = _incModalRows.reduce((s, r) => s + (r.bd || 0), 0);
  document.getElementById('incModalSub').textContent =
    `${_incModalRows.length} incident(s) · ${fmt2(totBD)}h total`;
  _incModalSort = { key: 'd', dir: -1 };
  renderIncidentModalTable();
  document.getElementById('incidentModal').classList.add('open');
}
function closeIncidentModal() {
  document.getElementById('incidentModal').classList.remove('open');
}
function sortIncidentModal(key) {
  if (_incModalSort.key === key) _incModalSort.dir *= -1;
  else _incModalSort = { key, dir: 1 };
  renderIncidentModalTable();
}
function renderIncidentModalTable() {
  const { key, dir } = _incModalSort;
  const rows = [..._incModalRows].sort((a, b) => {
    let va = a[key], vb = b[key];
    if (key === 'd') { va = new Date(a.d).getTime() || 0; vb = new Date(b.d).getTime() || 0; }
    if (key === 'status') { va = va || ''; vb = vb || ''; }
    return va > vb ? dir : va < vb ? -dir : 0;
  });
  document.querySelectorAll('#incModalHead th[data-key]').forEach(th => {
    th.querySelector('.sort-ind').textContent = th.dataset.key === key ? (dir === 1 ? '\u25B2' : '\u25BC') : '\u2195';
  });
  document.getElementById('incModalBody').innerHTML = rows.length
    ? rows.map(r => {
        const statusCls = r.status === 'Closed' ? 'b-teal' : 'b-warn';
        const techDisplay = r.status === 'Open' ? (r.techAck || '—') : (r.tech || '—');
        return `<tr>
        <td class="tr" style="white-space:nowrap">${r.d}</td>
        <td class="tr">${r.sh}</td>
        <td class="mono tr col-bd">${fmt2(r.bd)}</td>
        <td class="tr col-time">${r.timeAct || '—'}</td>
        <td class="tr col-line">${r.line || '—'}</td>
        <td class="tr">${techDisplay}</td>
        <td class="tr">${clampText(r.c)}</td>
        <td class="tr">${clampText(r.cn)}</td>
        <td class="tr"><span class="badge ${statusCls}">${r.status}</span></td>
      </tr>`;
      }).join('')
    : '<tr><td colspan="9"><div class="empty"><div class="empty-icon">\uD83D\uDCED</div>No matching incidents</div></td></tr>';
  document.querySelectorAll('#incidentModal .col-line').forEach(el => {
    el.style.display = _incShowLineCol ? '' : 'none';
  });
  document.querySelectorAll('#incidentModal .col-bd').forEach(el => {
    el.style.display = _incShowLineCol ? 'none' : '';
  });
  document.querySelectorAll('#incidentModal .col-time').forEach(el => {
    el.style.display = _incShowLineCol ? '' : 'none';
  });
}
/* Truncate long comment text with a "show all" toggle instead of silently
   clipping it with CSS ellipsis (which hides content with no way to read it). */
function clampText(text) {
  const t = (text || '—').toString();
  if (t.length <= 60) return `<span style="max-width:220px;display:inline-block;word-break:break-word">${t}</span>`;
  const short = t.substring(0, 60) + '\u2026';
  return `<span class="clamp-txt" data-full="${t.replace(/"/g, '&quot;')}" data-short="${short.replace(/"/g, '&quot;')}"
            style="max-width:260px;display:inline-block;word-break:break-word">${short}
            <a href="javascript:void(0)" onclick="toggleClamp(this)" style="color:var(--accent);font-size:10.5px;margin-left:4px;white-space:nowrap">Show all</a></span>`;
}
function toggleClamp(a) {
  const span = a.closest('.clamp-txt');
  const expanded = span.dataset.expanded === '1';
  span.dataset.expanded = expanded ? '0' : '1';
  span.firstChild.textContent = expanded ? span.dataset.short : span.dataset.full;
  a.textContent = expanded ? 'Show all' : 'Show less';
}
document.addEventListener('DOMContentLoaded', () => {
  const ov = document.getElementById('incidentModal');
  if (ov) ov.addEventListener('click', e => { if (e.target === ov) closeIncidentModal(); });
});

/* ??????????????????????????????????????????????????????
   HOURS SUMMARY PAGE
?????????????????????????????????????????????????????? */
function renderHours() {
  const raw = D.hours;
  const subEl = document.getElementById('hoursSubTitle');
  if (!raw || !raw.length) {
    if (subEl) subEl.textContent = 'No data — select a line/station and date range';
    ['tbHoursSumm','hoursLegend'].forEach(id => {
      const el=document.getElementById(id); if(el) el.innerHTML='';
    });
    document.getElementById('hoursTotalSPT').textContent='';
    return;
  }

  const groupBy = document.getElementById('selHoursGroup')?.value || 'date';

  // Aggregate per [group key]
  const agg = {};
  raw.forEach(r => {
    let key, label;
    if (groupBy==='line')    { key=r.line;      label=r.line; }
    else if(groupBy==='station'){ key=r.station;  label=r.station; }
    else                     { key=r.txDate;    label=r.shortLabel; }

    if (!agg[key]) agg[key]={label,spt:0,upt:0,dt:0,rt:0,utGood:0,utBad:0,avail:[],perf:[],qual:[],oee:[]};
    const a=agg[key];
    a.spt+=r.spt; a.upt+=r.upt; a.dt+=r.dt; a.rt+=r.rt;
    a.utGood+=r.utGood; a.utBad+=r.utBad;
    if(r.avail>0)a.avail.push(r.avail);
    if(r.perf>0) a.perf.push(r.perf);
    if(r.qual>0) a.qual.push(r.qual);
    if(r.oee>0)  a.oee.push(r.oee);
  });

  const avg=arr=>arr.length?arr.reduce((s,v)=>s+v,0)/arr.length:0;
  const keys   = Object.keys(agg).sort();
  const labels = keys.map(k=>agg[k].label);

  // Totals for gauges + summary table
  const T={spt:0,upt:0,dt:0,rt:0,utGood:0,utBad:0,avail:[],perf:[],qual:[],oee:[]};
  keys.forEach(k=>{const a=agg[k];T.spt+=a.spt;T.upt+=a.upt;T.dt+=a.dt;T.rt+=a.rt;T.utGood+=a.utGood;T.utBad+=a.utBad;
    a.avail.forEach(v=>T.avail.push(v));a.perf.forEach(v=>T.perf.push(v));
    a.qual.forEach(v=>T.qual.push(v)); a.oee.forEach(v=>T.oee.push(v));});

  const avgOEE=avg(T.oee), avgAvail=avg(T.avail), avgPerf=avg(T.perf), avgQual=avg(T.qual);

  if(subEl) subEl.textContent=`${D.meta.rangeLabel||''} · ${keys.length} ${groupBy}(s) · ${raw.length} station-days`;

  // Gauges
  renderHoursGauges(avgOEE,avgAvail,avgPerf,avgQual);

  // Summary table
  renderHoursSummaryTable(T);

  // Chart
  renderHoursChart(keys,labels,agg);

  // Workstation State timeline
  renderWorkstationState();
}

function renderHoursGauges(oee,avail,perf,qual) {
  const GS=[
    {chartId:'hGaugeOEE',  valId:'hValOEE',  val:oee,  c:'#34d399'},
    {chartId:'hGaugeAvail',valId:'hValAvail', val:avail,c:'#0ea5e9'},
    {chartId:'hGaugePerf', valId:'hValPerf',  val:perf, c:'#22c55e'},
    {chartId:'hGaugeQual', valId:'hValQual',  val:qual, c:'#f59e0b'},
  ];
  GS.forEach(g=>{
    const el=document.getElementById(g.valId);
    if(el) el.textContent=fmt1(g.val)+'%';
    const v=Math.min(g.val,100), bg=`rgba(${g.c==='#34d399'?'52,211,153':''}${g.c==='#0ea5e9'?'14,165,233':''}${g.c==='#22c55e'?'34,197,94':''}${g.c==='#f59e0b'?'245,158,11':''},.12)`;
    mkChart(g.chartId,{type:'doughnut',
      data:{datasets:[{data:[v,Math.max(0,100-v)],
        backgroundColor:[g.c, document.documentElement.getAttribute('data-theme')==='light'?'rgba(0,0,0,.07)':'rgba(255,255,255,.07)'],
        borderWidth:0,hoverOffset:0}]},
      options:{responsive:true,maintainAspectRatio:false,cutout:'74%',
        plugins:{legend:{display:false},tooltip:{enabled:false}},animation:{duration:700}}});
  });
}

function renderHoursSummaryTable(T) {
  const total = T.spt || 1;
  const perfLoss = Math.max(0, T.upt - T.rt);

  // Format hours as HH:MM — avoid '<' in template literals (ASPX escaping issue)
  function toHHMM(h) {
    if (!h || h<=0) return '0:00';
    const hh=Math.floor(h), mm=Math.round((h-hh)*60);
    return hh + ':' + String(mm).padStart(2,'0');
  }

  document.getElementById('hoursTotalSPT').textContent =
    'SPT total: ' + toHHMM(T.spt) + ' (' + fmt3(T.spt) + 'h)';

  const rows=[
      { label: '\uD83D\uDFE2 Actual Production', h: T.utGood, pct: T.utGood / total * 100, c: '#22c55e' },
      { label: '\uD83D\uDD34 Availability Loss', h: T.dt, pct: T.dt / total * 100, c: '#ef4444' },
      { label: '\u2B1C Performance Loss', h: perfLoss, pct: perfLoss / total * 100, c: '#64748b' },
      { label: '\uD83D\uDFE0 Quality Loss', h: T.utBad, pct: T.utBad / total * 100, c: '#f59e0b' },
      { label: '\uD83D\uDCCB Total SPT (Plan)', h: T.spt, pct: 100, c: 'var(--t3)', isTot: true },
  ];

  // Build via string concat to avoid raw HTML tags inside template literals
  let html = '';
  rows.forEach(function(r) {
    const bStyle = r.isTot ? 'border-top:1px solid var(--card-border)' : '';
    const lColor = r.isTot ? 'var(--t3)' : 'var(--t2)';
    const fw     = r.isTot ? 400 : 600;
    let barCell;
    if (r.isTot) {
      barCell = '<div style="font-size:10px;color:var(--t3)">100%</div>';
    } else {
      barCell = '<div style="height:6px;border-radius:3px;background:var(--bg3)">'
              + '<div style="width:' + Math.min(r.pct,100) + '%;height:100%;background:' + r.c + ';border-radius:3px"></div>'
              + '</div>';
    }
    html += '<tr style="' + bStyle + '">';
    html += '<td class="hi-left" style="padding:8px 14px;font-size:12px;color:' + lColor + '">' + r.label + '</td>';
    html += '<td style="padding:8px 14px;text-align:center;font-family:monospace;font-size:12px;color:var(--t1);font-weight:600">' + toHHMM(r.h) + '</td>';
    html += '<td style="padding:8px 14px;text-align:center;font-size:12px;font-weight:' + fw + ';color:' + r.c + '">' + fmt1(r.pct) + '%</td>';
    html += '<td style="padding:8px 14px;min-width:120px">' + barCell + '</td>';
    html += '<td style="padding:8px 14px;text-align:center;font-family:monospace;font-size:11.5px;color:var(--t1)">' + fmt3(r.h) + '</td>';
    html += '</tr>';
  });
  document.getElementById('tbHoursSumm').innerHTML = html;
}

function renderHoursChart(keys, labels, agg) {
  const c = cc();
  const get = function(k,field){ return +Math.max(0,agg[k][field]).toFixed(3); };
  const perfLossArr = keys.map(function(k){ return +Math.max(0,agg[k].upt-agg[k].rt).toFixed(3); });

  mkChart('cHoursChart',{type:'bar',
    data:{
      labels:labels,
      datasets:[
        {label:'Actual Production (UT Good)', data:keys.map(function(k){return get(k,'utGood');}),
         backgroundColor:'rgba(34,197,94,0.75)',  borderRadius:2, stack:'s'},
        {label:'Quality Loss (UT Bad)',       data:keys.map(function(k){return get(k,'utBad');}),
         backgroundColor:'rgba(245,158,11,0.75)', borderRadius:2, stack:'s'},
        {label:'Performance Loss',            data:perfLossArr,
         backgroundColor:'rgba(100,116,139,0.65)',borderRadius:2, stack:'s'},
        {label:'Availability Loss (Downtime)',data:keys.map(function(k){return get(k,'dt');}),
         backgroundColor:'rgba(239,68,68,0.75)',  borderRadius:2, stack:'s'},
      ]
    },
    options:{responsive:true,maintainAspectRatio:false,
      plugins:{
        legend:{display:false},
        tooltip:{mode:'index',intersect:false,
          callbacks:{label:function(ctx){ return ctx.dataset.label + ': ' + fmt3(ctx.parsed.y) + 'h'; }}}
      },
      scales:{
        x:{stacked:true,ticks:{color:c.text,font:{size:9,family:'Poppins'},maxTicksLimit:31},grid:{color:c.grid}},
        y:{stacked:true,ticks:{color:c.text,font:{size:9},callback:function(v){return v.toFixed(1)+'h';}},
           grid:{color:c.grid},title:{display:true,text:'Hours (DMH)',color:c.text,font:{size:9}}}
      }}
  });

  // Build legend via DOM API — avoids any '<' escaping issue in ASPX script blocks
  const legendEl = document.getElementById('hoursLegend');
  if (legendEl) {
    legendEl.innerHTML = '';
    const items = [
      {c:'rgba(34,197,94,0.75)',   l:'Actual Production'},
      {c:'rgba(245,158,11,0.75)',  l:'Quality Loss'},
      {c:'rgba(100,116,139,0.65)', l:'Performance Loss'},
      {c:'rgba(239,68,68,0.75)',   l:'Availability Loss'},
    ];
    items.forEach(function(x) {
      const wrap = document.createElement('span');
      wrap.className = 'leg-i';
      const dot = document.createElement('span');
      dot.className = 'leg-dot';
      dot.style.background = x.c;
      wrap.appendChild(dot);
      wrap.appendChild(document.createTextNode(x.l));
      legendEl.appendChild(wrap);
    });
  }

  const grpLabel = (document.getElementById('selHoursGroup') || {}).value || 'date';
  document.getElementById('hoursChartSub').textContent =
    keys.length + ' ' + grpLabel + '(s) \u00b7 DMH hours \u00b7 stacked';
}

/* ??????????????????????????????????????????????????????
   WORKSTATION STATE TIMELINE
?????????????????????????????????????????????????????? */
function renderWorkstationState() {
  const data = (D.wsState || []).filter(function(d){ return d.startMin >= 0 && d.endMin >= 0; });
  const container = document.getElementById('wsStateContainer');
  if (!container) return;

  if (!data.length) {
    container.innerHTML = '<div style="text-align:center;padding:20px;color:var(--t3);font-size:11px">'
      + 'No DateTimeAct data found in Andon records for this range.<br>'
      + 'DateTimeAct / DateTimeNorm columns must be populated in Daily_Andon.'
      + '</div>';
    return;
  }

  // Group by date
  const byDate = {};
  data.forEach(function(r) {
    if (!byDate[r.txDate]) byDate[r.txDate] = [];
    byDate[r.txDate].push(r);
  });

  const dates = Object.keys(byDate).sort().slice(0, 10); // max 10 days
  const dark = document.documentElement.getAttribute('data-theme') !== 'light';
  const trackBg   = dark ? 'rgba(255,255,255,0.07)' : 'rgba(0,0,0,0.06)';
  const runBg     = 'rgba(34,197,94,0.55)';
  const dtBg      = 'rgba(239,68,68,0.82)';
  const unknownBg = dark ? 'rgba(100,116,139,0.35)' : 'rgba(150,160,170,0.3)';
  const textColor = dark ? '#737373' : '#6090b0';

  let html = '';
  dates.forEach(function(d) {
    const events = byDate[d].filter(function(e){ return e.startMin >= 0; })
                             .sort(function(a,b){ return a.startMin - b.startMin; });
    if (!events.length) return;

    // Auto-scale: 1h buffer on each side, capped at 00:00–23:59
    const minT = Math.max(0,   Math.min.apply(null, events.map(function(e){return e.startMin;})) - 60);
    const maxT = Math.min(1440, Math.max.apply(null, events.map(function(e){return e.endMin;}))  + 60);
    const span = maxT - minT || 480;
    function toX(m) { return ((m - minT) / span * 100).toFixed(2) + '%'; }
    function toW(s,e){ return (Math.max(0.3,(e-s))/span*100).toFixed(2)+'%'; }

    // Merge overlapping downtime intervals to find running gaps
    const merged = [];
    events.forEach(function(e) {
      if (merged.length && e.startMin <= merged[merged.length-1].end) {
        merged[merged.length-1].end = Math.max(merged[merged.length-1].end, e.endMin);
      } else {
        merged.push({start:e.startMin, end:e.endMin});
      }
    });

    html += '<div style="margin-bottom:14px">';
    // Date label
    html += '<div style="font-size:10px;color:' + textColor + ';margin-bottom:4px;font-weight:600">';
    html += (byDate[d][0] ? byDate[d][0].dateLabel : d);
    html += ' \u2014 ' + events.length + ' downtime event(s) \u2014 ';
    html += fmt2(events.reduce(function(s,e){return s+e.bdHours;},0)) + 'h total downtime';
    html += '</div>';

    // Timeline bar
    html += '<div style="position:relative;height:24px;background:' + unknownBg + ';border-radius:4px;overflow:hidden;cursor:pointer">';

    // Running segments (between downtime events)
    let prev = minT;
    merged.forEach(function(seg) {
      if (seg.start > prev) {
        // Running segment before this downtime
        html += '<div style="position:absolute;top:0;height:100%;left:' + toX(prev) + ';width:' + toW(prev,seg.start) + ';background:' + runBg + '"></div>';
      }
      prev = seg.end;
    });
    // Running after last downtime
    if (prev < maxT) {
      html += '<div style="position:absolute;top:0;height:100%;left:' + toX(prev) + ';width:' + toW(prev,maxT) + ';background:' + runBg + '"></div>';
    }

    // Downtime segments (on top)
    events.forEach(function(e) {
      const tipText = e.issue + ': ' + e.startLabel + '-' + e.endLabel + ' (' + fmt2(e.bdHours) + 'h)';
      html += '<div style="position:absolute;top:0;height:100%;left:' + toX(e.startMin) + ';width:' + toW(e.startMin,e.endMin) + ';background:' + dtBg + ';border-left:1px solid rgba(255,100,100,.5)" title="' + tipText + '"></div>';
    });
    html += '</div>';

    // Time axis (6 labels)
    html += '<div style="position:relative;height:13px;font-size:8.5px;color:' + textColor + ';margin-top:1px">';
    for (let i = 0; i <= 6; i++) {
      const m  = minT + span * i / 6;
      const hh = String(Math.floor(m/60)%24).padStart(2,'0');
      const mm = String(Math.floor(m%60)).padStart(2,'0');
      const pct = (i/6*100).toFixed(1) + '%';
      html += '<span style="position:absolute;left:' + pct + ';transform:translateX(-50%)">' + hh + ':' + mm + '</span>';
    }
    html += '</div>';

    // Downtime event list (compact)
    html += '<div style="margin-top:5px;font-size:10px;color:' + textColor + ';display:flex;flex-wrap:wrap;gap:5px">';
    events.forEach(function(e) {
      html += '<span style="padding:2px 6px;border-radius:3px;background:rgba(239,68,68,.12);color:var(--danger)">';
      html += e.startLabel + '-' + e.endLabel + ' ' + (e.issue||'') + ' (' + fmt2(e.bdHours) + 'h)';
      html += '</span>';
    });
    html += '</div>';

    html += '</div>'; // end date block
  });

  container.innerHTML = html;
}

/* ??????????????????????????????????????????????????????
   PAGE NAVIGATION
?????????????????????????????????????????????????????? */
function showPage(id, btn) {
  document.querySelectorAll('.page').forEach(p=>p.classList.remove('on'));
  document.querySelectorAll('.tab').forEach(b=>b.classList.remove('on'));
  const pg=document.getElementById('pg-'+id);
  if(pg) pg.classList.add('on');
  btn.classList.add('on');
  document.getElementById('<%= hfActivePage.ClientID %>').value=id;
  const sw=document.getElementById('stWrap');
  if(sw) sw.style.display=(id==='overview'||id==='station'||id==='hours')?'':'none';
}
function restoreTab() {
  const id=hfV('<%= hfActivePage.ClientID %>')||'overview';
  // Order must match the .tab DOM order in the topbar exactly.
  const pages=['overview','hours','station','andon','issue','matrix'];
  const idx=pages.indexOf(id);
  const btns=document.querySelectorAll('.tab');
  if(idx>=0&&btns[idx]) showPage(id,btns[idx]);
  else if(btns[0]) showPage('overview',btns[0]);
}

/* ??????????????????????????????????????????????????????
   THEME ENGINE
?????????????????????????????????????????????????????? */
function restoreTheme() { applyTheme(localStorage.getItem('mfg-theme')||'dark'); }
function applyTheme(t) {
  document.documentElement.setAttribute('data-theme',t);
  document.documentElement.style.background=t==='dark'?'#0a0a0a':'#edf1f7';
  localStorage.setItem('mfg-theme',t);
  rebuildCharts();
}
function rebuildCharts() {
  Object.values(CHARTS).forEach(ch=>{try{ch.destroy();}catch{}});
  Object.keys(CHARTS).forEach(k=>delete CHARTS[k]);
  if(D.oee.length||D.trend.length) renderAll();
}
function initThemeSync() {
  try{const bc=new BroadcastChannel('mfg-theme-channel');bc.onmessage=e=>{if(e.data?.theme)applyTheme(e.data.theme);};}catch{}
  window.addEventListener('message',e=>{if(e.data?.type==='themeChange')applyTheme(e.data.theme);});
  window.addEventListener('storage',e=>{if(e.key==='mfg-theme'&&e.newValue)applyTheme(e.newValue);});
}

/* ?? Format helpers ???????????????????????????????? */
const fmt1=v=>isNaN(v)||v==null?'0':(+v).toFixed(1);
const fmt2=v=>isNaN(v)||v==null?'—':(+v).toFixed(2);
const fmt3=v=>isNaN(v)||v==null?'—':(+v).toFixed(3);
const fmtN=v=>isNaN(v)?'0':Math.round(v).toLocaleString();
function fmtPct(v){
  if(!v||v===0)return '<span style="color:var(--t3)">—</span>';
  const s=v>=90?'color:var(--green)':v>=70?'color:var(--warn)':'color:var(--danger)';
  return `<span style="${s}">${fmt1(v)}%</span>`;
}

/* ?? Loading + Notifications ??????????????????????? */
function setLoading(on) {
  const b=document.getElementById('loadBar');
  if(on){b.style.visibility='visible';b.style.width='65%';b.style.transition='width 2s ease';}
  else{b.style.width='100%';b.style.transition='width .2s';
    setTimeout(()=>{b.style.opacity=0;setTimeout(()=>{b.style.width='0';b.style.opacity=1;b.style.transition='none';b.style.visibility='hidden';},300);},200);}
}
function notify(msg,type='info'){
  const n=document.getElementById('notif');n.textContent=msg;n.className=`notif n-${type} show`;
  setTimeout(()=>n.classList.remove('show'),4500);
}
</script>

<script>
window.addEventListener('DOMContentLoaded',function(){
  var pg='<%= If(Session("DailyActivePage") IsNot Nothing, Session("DailyActivePage").ToString(), "overview") %>';
    var pages = ['overview', 'hours', 'station', 'andon', 'issue', 'matrix'];
    var idx = pages.indexOf(pg); var btns = document.querySelectorAll('.tab');
    if (idx >= 0 && btns[idx]) showPage(pg, btns[idx]);
});
</script>
</body>
</html>
