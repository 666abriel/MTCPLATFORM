<%@ Page Language="VB" AutoEventWireup="true" CodeBehind="iTACList.aspx.vb" Inherits="WebCRUD.iTACList" EnableEventValidation="false" %>
<!DOCTYPE html>
<html>
<head runat="server">
<title>iTAC Unit List</title>
<meta charset="utf-8" />
<script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.1/dist/chart.umd.min.js"></script>
<link href="../../Assets/css/bootstrap.min.css" rel="stylesheet" />
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" />
<link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;700;800&family=Poppins:wght@400;500;600&family=JetBrains+Mono:wght@400;500;600&display=swap" rel="stylesheet" />
<link rel="stylesheet" href="../../Assets/css/mfg-theme.css" />
<style>
.ls-hero{background:var(--bg-dark-hdr);border-radius:var(--r-lg);padding:16px 22px;border:1px solid rgba(0,212,170,.25);
  display:flex;align-items:center;justify-content:space-between;gap:16px;flex-wrap:wrap;position:relative;overflow:hidden;margin-bottom:12px}
.ls-hero::before{content:'';position:absolute;inset:0;pointer-events:none;background:radial-gradient(ellipse 55% 110% at 90% 50%,rgba(0,212,170,.08),transparent 70%)}
.ls-hero-tag{font-size:9px;font-weight:700;letter-spacing:2.5px;text-transform:uppercase;color:#5eead4;font-family:'JetBrains Mono',monospace}
.ls-hero-title{font-family:'Plus Jakarta Sans',sans-serif;font-size:20px;font-weight:800;color:#fff;letter-spacing:-.4px;margin-top:2px}
.ls-hero-title span{background:linear-gradient(90deg,#00d4aa,#5eead4);-webkit-background-clip:text;-webkit-text-fill-color:transparent}
.ls-hero-sub{font-size:10px;color:rgba(255,255,255,.45);font-family:'JetBrains Mono',monospace;margin-top:3px}

.filter-section{display:flex;gap:16px;flex-wrap:wrap;align-items:flex-end;background:var(--bg-surface2);
  border:1px solid var(--border);border-radius:var(--r-md);padding:16px}
.filter-group{display:flex;flex-direction:column;gap:5px;min-width:140px}
.filter-group label{font-size:10px;font-weight:700;color:var(--tx-muted);text-transform:uppercase;letter-spacing:.05em}
.filter-group select,.filter-group input{padding:9px 11px;border:1px solid var(--border);border-radius:var(--r-sm);
  font-size:13px;background:var(--bg-surface);color:var(--tx-pri)}
.filter-group select:focus,.filter-group input:focus{outline:none;border-color:var(--accent)}
.filter-dt{display:flex;gap:4px}
.filter-dt input[type=date]{width:130px}
.filter-dt input.tt{width:76px;font-family:'JetBrains Mono',monospace;font-size:11.5px}
.filter-chk{display:flex;align-items:center;gap:7px;font-size:12.5px;color:var(--tx-sec);padding:9px 0;font-weight:500}
.filter-chk input{width:16px;height:16px;accent-color:var(--accent)}

.btn-mfg{padding:11px;border:none;border-radius:var(--r-sm);font-size:13.5px;font-weight:600;cursor:pointer;
  color:#0f172a;background:var(--accent);width:100%;transition:background .15s}
.btn-mfg:hover{background:var(--accent-d)}
.btn-outline-mfg{background:transparent;border:1px solid var(--border);color:var(--tx-pri);
  padding:9px 18px;border-radius:var(--r-sm);font-size:13px;font-weight:600;cursor:pointer}
.btn-export{background:var(--accent);color:#0f172a;border:none;padding:8px 16px;border-radius:var(--r-sm);
  font-size:12.5px;font-weight:600;cursor:pointer;float:right;text-decoration:none;display:inline-block}

.status-banner{padding:9px 14px;border-radius:var(--r-sm);font-size:12.5px;font-weight:600;margin-top:12px}
.status-ok-banner{background:rgba(0,212,170,.1);color:#059669;border:1px solid rgba(0,212,170,.25)}
.status-err-banner{background:rgba(239,68,68,.1);color:#dc2626;border:1px solid rgba(239,68,68,.25)}
.status-inf-banner{background:rgba(59,130,246,.1);color:#2563eb;border:1px solid rgba(59,130,246,.25)}

.kpi-row{display:flex;flex-direction:column;gap:12px}
.kpi-cards{display:grid;grid-template-columns:1fr 1fr;gap:14px}
.kpi-box{background:var(--bg-surface2);border:1px solid var(--border);border-radius:var(--r-md);
  padding:16px 20px;display:flex;align-items:center;justify-content:space-between}
.kpi-label{font-size:11px;color:var(--tx-sec);font-weight:700;text-transform:uppercase;letter-spacing:.05em}
.kpi-value{font-family:'JetBrains Mono',monospace;font-size:30px;font-weight:700;color:var(--tx-pri)}
.kpi-icon{width:38px;height:38px;border-radius:9px;display:flex;align-items:center;justify-content:center;
  background:rgba(0,212,170,.12);color:var(--accent-d);font-size:16px}

table.mfg-tbl{width:100%;border-collapse:collapse;font-size:12.5px}
table.mfg-tbl thead th{background:var(--bg-surface2);color:var(--tx-sec);font-weight:700;font-size:10.5px;
  text-transform:uppercase;letter-spacing:.04em;padding:10px 12px;border-bottom:2px solid var(--border);
  text-align:left;white-space:nowrap}
table.mfg-tbl tbody td{padding:9px 12px;border-bottom:1px solid var(--border);color:var(--tx-pri)}
table.mfg-tbl tbody tr:hover td{background:rgba(0,212,170,.04)}
.mono{font-family:'JetBrains Mono',monospace}
.lnk-mfg{color:var(--accent-d);text-decoration:none;font-weight:600;cursor:pointer}

.status-chip{display:inline-flex;align-items:center;gap:4px;padding:3px 10px;border-radius:100px;
  font-size:10.5px;font-weight:700;letter-spacing:.02em}
.status-ok{background:rgba(0,212,170,.15);color:#059669}
.status-ng{background:rgba(239,68,68,.15);color:#dc2626;cursor:pointer}

.fail-row td{background:#fff7f5;padding:14px}
.fail-panel{background:#fff1ee;border:1px solid rgba(239,68,68,.2);border-radius:var(--r-sm);padding:12px}
.fail-panel-title{font-size:12px;font-weight:700;color:#b91c1c;margin:0 0 8px}

.section-label{font-size:12.5px;font-weight:700;color:var(--tx-pri);margin-bottom:10px}
.card-hdr-row{display:flex;justify-content:space-between;align-items:center;margin-bottom:12px}
.btn-hide{background:transparent;border:1px solid var(--border);color:var(--tx-sec);padding:5px 12px;
  border-radius:var(--r-sm);font-size:12px;cursor:pointer}
.detail-modal{background:rgba(15,23,42,.6);position:fixed;inset:0;z-index:9999;display:none;align-items:center;justify-content:center;padding:20px}
.detail-modal.open{display:flex}
.detail-modal-box{background:var(--bg-surface);border-radius:10px;width:96%;max-width:1100px;max-height:88vh;overflow-y:auto;padding:20px 24px;box-shadow:0 20px 60px rgba(0,0,0,.3)}
.detail-modal-hdr{display:flex;justify-content:space-between;align-items:center;border-bottom:1px solid var(--border);padding-bottom:12px;margin-bottom:14px}
.detail-modal-close{background:none;border:none;font-size:20px;cursor:pointer;color:var(--tx-muted);padding:2px 8px;border-radius:6px}
.detail-modal-close:hover{color:#dc2626;background:rgba(239,68,68,.1)}
</style>
</head>
<body>
<form id="form1" runat="server">
<iframe src="../../Controls/header.aspx" class="header-frame" id="headerFrame"></iframe>

<div class="content-wrapper">
<div class="container-fluid">

<div class="ls-hero">
  <div class="ls-hero-left">
    <div class="ls-hero-tag">Manufacturing · Traceability</div>
    <div class="ls-hero-title">iTAC <span>Unit List</span></div>
    <div class="ls-hero-sub">Serial number traceability & FPY dashboard</div>
  </div>
</div>

<div class="content-card">
  <h3 class="content-card-title"><i class="bi bi-funnel-fill"></i> Filter</h3>
  <div class="filter-section">
    <div class="filter-group">
      <label>Line</label>
      <asp:DropDownList ID="ddlLine" runat="server" AutoPostBack="true" OnSelectedIndexChanged="ddlLine_Changed" />
    </div>
    <div class="filter-group">
      <label>Station</label>
      <asp:DropDownList ID="ddlStation" runat="server" />
    </div>
    <div class="filter-group">
      <label>Dari</label>
      <div class="filter-dt">
        <input type="date" id="txtFrom" runat="server" />
        <input type="text" id="txtFromTime" runat="server" class="tt" value="00:00:00" maxlength="8" />
      </div>
    </div>
    <div class="filter-group">
      <label>Sampai</label>
      <div class="filter-dt">
        <input type="date" id="txtTo" runat="server" />
        <input type="text" id="txtToTime" runat="server" class="tt" value="23:59:59" maxlength="8" />
      </div>
    </div>
    <div class="filter-group">
      <label>State</label>
      <asp:DropDownList ID="ddlState" runat="server">
        <asp:ListItem Value="-1">All</asp:ListItem>
        <asp:ListItem Value="0">Pass</asp:ListItem>
        <asp:ListItem Value="1">Fail</asp:ListItem>
      </asp:DropDownList>
    </div>
    <div class="filter-group">
      <label>First Only</label>
      <div style="padding:8px 0"><asp:CheckBox ID="chkFirstOnly" runat="server" Checked="true" CssClass="filter-chk" /></div>
    </div>
  </div>
  <asp:Button ID="btnGet" runat="server" Text="Get Data" CssClass="btn-mfg" OnClick="btnGet_Click" style="margin-top:12px" />
  <asp:Panel ID="pnlStatus" runat="server" Visible="false">
    <div id="divStatus" runat="server" class="status-banner status-inf-banner">
      <asp:Label ID="lblStatus" runat="server" />
    </div>
  </asp:Panel>
</div>

<asp:Panel ID="pnlKPI" runat="server" Visible="false">
  <div class="content-card">
    <h3 class="content-card-title"><i class="bi bi-graph-up"></i> Performance</h3>
    <div id="perfCardBody">
    <div class="kpi-row">
      <div class="kpi-cards">
        <div class="kpi-box"><div><div class="kpi-label">FPY</div><div class="kpi-value"><asp:Label ID="lblFPY" runat="server" />%</div></div>
          <div class="kpi-icon"><i class="bi bi-bullseye"></i></div></div>
        <div class="kpi-box"><div><div class="kpi-label">Yield</div><div class="kpi-value"><asp:Label ID="lblYield" runat="server" />%</div></div>
          <div class="kpi-icon"><i class="bi bi-check2-all"></i></div></div>
      </div>
      <asp:Button ID="btnTopFailure" runat="server" Text="Top Failure" CssClass="btn-outline-mfg" OnClick="btnTopFailure_Click" style="width:100%" />
    </div>

    <asp:Panel ID="pnlTopFailures" runat="server" Visible="false" CssClass="detail-modal">
      <div class="detail-modal-box">
        <div class="detail-modal-hdr">
          <p class="section-label" style="margin:0">Top Failure</p>
          <button type="button" class="detail-modal-close" onclick="closeTopFailureModal()">✕</button>
        </div>
        <p class="section-label">Trend FPY & Yield Harian</p>
        <div style="position:relative;height:280px"><canvas id="chartTrend"></canvas></div>

        <asp:Panel ID="pnlParetoSection" runat="server" Visible="false">
          <p class="section-label" style="margin-top:20px">Pareto Top Failures</p>
          <div style="position:relative;height:300px"><canvas id="chartPareto"></canvas></div>
          <p class="section-label" style="margin-top:16px">Top Failures Detail — <asp:Label ID="lblParetoCount" runat="server" /></p>
          <table class="mfg-tbl">
            <thead><tr><th>#</th><th>Failure Code</th><th>Description</th><th>Count</th><th>Cumulative %</th></tr></thead>
            <tbody>
              <asp:Repeater ID="rptTopFailures" runat="server">
                <ItemTemplate>
                  <tr>
                    <td><%# Container.ItemIndex + 1 %></td>
                    <td><span class="status-chip status-ng"><%# Eval("FailureTypeCode") %></span></td>
                    <td><%# Eval("FailureTypeDesc") %></td>
                    <td><%# Eval("TotalCount") %></td>
                    <td><%# Eval("CumPct") %>%</td>
                  </tr>
                </ItemTemplate>
              </asp:Repeater>
            </tbody>
          </table>
        </asp:Panel>
      </div>
    </asp:Panel>
    </div>
  </div>
</asp:Panel>

<asp:Panel ID="pnlResult" runat="server" Visible="false">
  <div class="content-card">
    <span style="font-size:12px;color:var(--tx-muted)"><asp:Label ID="lblCount" runat="server" /></span>
    <asp:LinkButton ID="btnExportExcel" runat="server" CssClass="btn-export" OnClick="btnExportExcel_Click">Download Excel (All)</asp:LinkButton>
    <div style="overflow-x:auto;clear:both;margin-top:8px">
    <table class="mfg-tbl">
      <thead>
        <tr>
          <th>#</th><th>Serial Number</th><th>Station No</th><th>Station</th>
          <th>Product ID</th><th>Product Name</th><th>Customer PN</th><th>Work Order</th><th>State</th><th>Cycle Time</th><th>Created On</th>
        </tr>
      </thead>
      <tbody>
        <asp:Repeater ID="rptList" runat="server" OnItemCommand="rptList_ItemCommand">
          <ItemTemplate>
            <tr>
              <td><%# Container.ItemIndex + 1 %></td>
              <td class="mono">
                <asp:LinkButton runat="server" CommandName="Detail"
                  CommandArgument='<%# Eval("SerialNumber") %>' CssClass="lnk-mfg"><%# Eval("SerialNumber") %></asp:LinkButton>
              </td>
              <td><%# Eval("StationNo") %></td>
              <td><%# Eval("StationDesc") %></td>
              <td><%# Eval("PartNumber") %></td>
              <td><%# Eval("PartDesc") %></td>
              <td><%# Eval("CustomerPartNumber") %></td>
              <td><%# Eval("WorkOrder") %></td>
              <td><span class="status-chip <%# If(Eval("State").ToString()="0","status-ok","status-ng") %>"><%# If(Eval("State").ToString()="0","Pass","Fail") %></span></td>
              <td><%# Eval("CycleTime") %></td>
              <td class="mono"><%# Eval("CreatedOn") %></td>
            </tr>
          </ItemTemplate>
        </asp:Repeater>
      </tbody>
    </table>
    </div>
    <asp:Button ID="btnMore" runat="server" Text="Load 50 More" CssClass="btn-outline-mfg" OnClick="btnMore_Click" Visible="false" style="width:100%;margin-top:10px" />
  </div>

  <asp:Panel ID="pnlDetail" runat="server" Visible="false" CssClass="detail-modal">
    <div class="detail-modal-box">
      <div class="detail-modal-hdr">
        <p class="section-label" style="margin:0">All Bookings — <asp:Label ID="lblDetailSN" runat="server" CssClass="lnk-mfg" /> (<asp:Label ID="lblDetailPN" runat="server" />)</p>
        <button type="button" class="detail-modal-close" onclick="closeDetailModal()">✕</button>
      </div>
      <div style="overflow-x:auto">
      <table class="mfg-tbl">
        <thead><tr><th>#</th><th>State</th><th>Station No</th><th>Station</th><th>Customer PN</th><th>WO</th><th>Cycle Time</th><th>Created On</th></tr></thead>
        <tbody>
          <asp:Repeater ID="rptDetail" runat="server" OnItemDataBound="rptDetail_ItemDataBound">
            <ItemTemplate>
              <tr>
                <td><%# Container.ItemIndex + 1 %></td>
                <td>
                  <span class="status-chip <%# If(Eval("State").ToString()="0","status-ok","status-ng") %>"
                    <%# If(Eval("State").ToString()<>"0","onclick=""toggleFailRow(this)""","") %>><%# If(Eval("State").ToString()="0","Pass","Fail ▾") %></span>
                </td>
                <td><%# Eval("StationNo") %></td>
                <td><%# Eval("StationDesc") %></td>
                <td><%# Eval("CustomerPartNumber") %></td>
                <td><%# Eval("WO") %></td>
                <td><%# Eval("CycleTime") %></td>
                <td class="mono"><%# Eval("LastReportDate") %></td>
              </tr>
              <tr class="fail-row" style="display:none">
                <td colspan="8">
                  <div class="fail-panel">
                    <p class="fail-panel-title"><i class="bi bi-exclamation-triangle-fill"></i> Failure Detail</p>
                    <table class="mfg-tbl">
                      <thead><tr><th>#</th><th>Failure Code</th><th>Failure Description</th></tr></thead>
                      <tbody>
                        <asp:Repeater ID="rptRowFailures" runat="server">
                          <ItemTemplate>
                            <tr>
                              <td><%# Container.ItemIndex + 1 %></td>
                              <td><span class="status-chip status-ng"><%# Eval("FailureCode") %></span></td>
                              <td><%# Eval("FailureDesc") %></td>
                            </tr>
                          </ItemTemplate>
                        </asp:Repeater>
                      </tbody>
                    </table>
                  </div>
                </td>
              </tr>
            </ItemTemplate>
          </asp:Repeater>
        </tbody>
      </table>
      </div>
    </div>
  </asp:Panel>
</asp:Panel>

<script>
function closeDetailModal(){document.getElementById('<%=pnlDetail.ClientID%>').classList.remove('open');}
function closeTopFailureModal(){document.getElementById('<%=pnlTopFailures.ClientID%>').classList.remove('open');}
window.addEventListener('load',function(){
  var m = document.getElementById('<%=pnlDetail.ClientID%>');
  if(m){
    m.classList.add('open');
    m.addEventListener('click', function(e){ if(e.target === m) closeDetailModal(); });
  }
  var tf = document.getElementById('<%=pnlTopFailures.ClientID%>');
  if(tf){
    tf.classList.add('open');
    tf.addEventListener('click', function(e){ if(e.target === tf) closeTopFailureModal(); });
  }
});
document.addEventListener('keydown', function(e){
  if(e.key === 'Escape'){
    var m = document.getElementById('<%=pnlDetail.ClientID%>');
    if(m) closeDetailModal();
    var tf = document.getElementById('<%=pnlTopFailures.ClientID%>');
    if(tf) closeTopFailureModal();
  }
});
</script>

</div>
</div>
</form>

<script>
function toggleFailRow(el){
  var tr = el.closest('tr');
  var next = tr.nextElementSibling;
  if(next && next.classList.contains('fail-row')){
    next.style.display = (next.style.display === 'none' || next.style.display === '') ? 'table-row' : 'none';
  }
}
var tfLabels = <%=TfLabelsJson%>, tfFPY = <%=TfFPYJson%>, tfYield = <%=TfYieldJson%>, tfHasData = <%=TfHasDataJson%>;
var pLabels = <%=ParetoLabelsJson%>, pCounts = <%=ParetoCountsJson%>, pCum = <%=ParetoCumPctJson%>;
    var trendChart = null, paretoChart = null;
    function buildTrendChart() {
        var c = document.getElementById('chartTrend');
        if (!c || !tfLabels || tfLabels.length === 0) return;
        if (trendChart) { trendChart.destroy(); trendChart = null; }
        var fpyD = tfFPY.map(function (v, i) { return tfHasData[i] ? v : null; });
        var yldD = tfYield.map(function (v, i) { return tfHasData[i] ? v : null; });
        trendChart = new Chart(c, {
            type: 'line', data: {
                labels: tfLabels, datasets: [
                    { label: 'FPY %', data: fpyD, borderColor: '#00d4aa', backgroundColor: 'rgba(0,212,170,.15)', borderWidth: 2, pointRadius: 4, fill: true, tension: .3, spanGaps: false },
                    { label: 'Yield %', data: yldD, borderColor: '#10b981', backgroundColor: 'rgba(16,185,129,.12)', borderWidth: 2, pointRadius: 4, fill: true, tension: .3, spanGaps: false },
                    { label: 'Target 95%', data: tfLabels.map(function () { return 95; }), borderColor: '#f59e0b', borderWidth: 2, borderDash: [6, 4], pointRadius: 0, fill: false }
                ]
            }, options: { responsive: true, maintainAspectRatio: false, scales: { y: { min: 0, max: 102, ticks: { callback: function (v) { return v + '%'; } } } } }
        });
    }
    function buildParetoChart() {
        var c = document.getElementById('chartPareto');
        if (!c || !pLabels || pLabels.length === 0) return;
        if (paretoChart) { paretoChart.destroy(); paretoChart = null; }
        paretoChart = new Chart(c, {
            data: {
                labels: pLabels, datasets: [
                    { type: 'bar', label: 'Failure Count', data: pCounts, backgroundColor: pCounts.map(function (v, i) { var p = pCum[i]; return p <= 50 ? 'rgba(220,38,38,.8)' : p <= 80 ? 'rgba(234,179,8,.8)' : 'rgba(100,116,139,.7)'; }), yAxisID: 'yBar' },
                    { type: 'line', label: 'Cumulative %', data: pCum, borderColor: '#2563eb', borderWidth: 2, pointRadius: 3, tension: .3, yAxisID: 'yCum' }
                ]
            }, options: {
                responsive: true, maintainAspectRatio: false, scales: {
                    yBar: { type: 'linear', position: 'left' },
                    yCum: { type: 'linear', position: 'right', min: 0, max: 100, grid: { drawOnChartArea: false }, ticks: { callback: function (v) { return v + '%'; } } }
                }
            }
        });
    }
    window.addEventListener('load', function () {
        buildTrendChart(); buildParetoChart();
        var headerFrame = document.getElementById('headerFrame');
        if (headerFrame && headerFrame.contentWindow) {
            headerFrame.contentWindow.postMessage({ type: 'setHeaderInfo', title: 'iTAC Unit List', icon: 'fas fa-list-check' }, '*');
        }
    });
</script>
<script src="../../Assets/js/bootstrap.bundle.min.js"></script>
</body>
</html>
