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
/* -- LS-HERO -- */
.ls-hero{background:var(--bg-dark-hdr);border-radius:var(--r-lg);padding:14px 22px;
  border:1px solid rgba(129,140,248,.2);display:flex;align-items:center;
  justify-content:space-between;gap:16px;flex-wrap:wrap;position:relative;
  overflow:hidden;margin-bottom:10px}
.ls-hero::before{content:'';position:absolute;inset:0;pointer-events:none;
  background:radial-gradient(ellipse 55% 110% at 90% 50%,rgba(129,140,248,.08),transparent 70%)}
.ls-hero-left{display:flex;flex-direction:column;gap:2px;position:relative;z-index:1}
.ls-hero-tag{font-size:9px;font-weight:700;letter-spacing:2.5px;text-transform:uppercase;
  color:#a5b4fc;font-family:'JetBrains Mono',monospace}
.ls-hero-title{font-size:clamp(36px,2.5vw,22px);font-weight:800;color:#fff;
  letter-spacing:-.5px;line-height:1;margin-top:10px;}
.ls-hero-title span{background:linear-gradient(90deg,#818cf8,#a78bfa);
  -webkit-background-clip:text;-webkit-text-fill-color:transparent}
.ls-hero-sub{font-size:11px;color:#64748b;margin-top:3px;font-family:'JetBrains Mono',monospace}
.ls-hero .breadcrumb-actions{position:relative;z-index:1;display:flex;
  align-items:center;gap:8px;flex-wrap:wrap}
.hero-live{
    display:inline-flex;
    align-items:center;
    gap:6px;
    margin-top:10px;
    background:rgba(0,212,170,.1);
    border:1px solid rgba(0,212,170,.2);
    border-radius:100px;
    padding:3px 10px;
    font-size:11px;
    font-weight:600;
    color:var(--accent);
}

/* -- FILTER BAR (compact pill toolbar) -- */
.filter-bar{display:flex;align-items:center;gap:16px;flex-wrap:wrap;
  background:var(--bg-surface2);border:1px solid var(--border);border-radius:100px;padding:8px 18px}
.filter-item{display:flex;align-items:center;gap:8px}
.filter-item label{font-size:10px;font-weight:700;color:var(--accent-d);text-transform:uppercase;
  letter-spacing:.06em;white-space:nowrap}
.filter-item select,.filter-item input{border:1px solid var(--border);border-radius:100px;padding:6px 12px;
  font-size:12.5px;background:var(--bg-surface);color:var(--tx-pri);height:32px}
.filter-item select:focus,.filter-item input:focus{outline:none;border-color:var(--accent)}
.filter-item input[type=date]{width:118px}
.filter-item input.tt{width:80px;font-family:'JetBrains Mono',monospace;font-size:11px;text-align:center}
.filter-sep{width:1px;height:22px;background:var(--border)}
.filter-toggle{display:flex;align-items:center;gap:6px;font-size:12px;color:var(--tx-sec);white-space:nowrap}
.filter-toggle input{width:15px;height:15px;accent-color:var(--accent);margin:0}
.btn-pill{padding:7px 20px;border:none;border-radius:100px;font-size:12.5px;font-weight:700;cursor:pointer;
  color:#ffffff;background:var(--accent);white-space:nowrap;transition:background .15s}
.btn-pill:hover{background:var(--accent-d)}

/* -- TOAST -- */
.toast-container{position:fixed;bottom:24px;right:24px;z-index:99999;display:flex;flex-direction:column;gap:10px}
.toast{min-width:280px;max-width:380px;background:#0f172a;color:#fff;padding:12px 16px;border-radius:10px;
  font-size:13px;box-shadow:0 10px 30px rgba(0,0,0,.25);display:flex;align-items:flex-start;gap:10px;
  animation:toastIn .25s ease-out;border-left:3px solid #3b82f6}
.toast.ok{border-left-color:var(--accent)}
.toast.er{border-left-color:#ef4444}
.toast.inf{border-left-color:#3b82f6}
.toast-close{margin-left:auto;cursor:pointer;opacity:.6;background:none;border:none;color:#fff;font-size:14px;line-height:1}
.toast-close:hover{opacity:1}
@keyframes toastIn{from{transform:translateX(30px);opacity:0}to{transform:translateX(0);opacity:1}}

.kpi-row{display:flex;flex-direction:column;gap:12px}
.kpi-cards{display:grid;grid-template-columns:1fr 1fr;gap:14px}
.kpi-box{background:var(--bg-surface2);border:1px solid var(--border);border-radius:var(--r-md);
  padding:16px 20px;display:flex;align-items:center;justify-content:space-between;transition:box-shadow .15s}
.kpi-box:hover{box-shadow:0 2px 10px rgba(0,0,0,.06)}
.kpi-label{font-size:11px;color:var(--tx-sec);font-weight:700;text-transform:uppercase;letter-spacing:.05em}
.kpi-value{font-family:'JetBrains Mono',monospace;font-size:30px;font-weight:700;color:var(--tx-pri)}
.kpi-icon{width:38px;height:38px;border-radius:9px;display:flex;align-items:center;justify-content:center;
  background:rgba(0,212,170,.12);color:var(--accent-d);font-size:16px}

/* -- Outline / secondary action button (Top Failure, Load More) -- */
.btn-outline-mfg{padding:10px;border:1px solid var(--border);border-radius:var(--r-sm);font-size:13px;
  font-weight:600;cursor:pointer;color:var(--tx-pri);background:var(--bg-surface2);transition:all .15s}
.btn-outline-mfg:hover{background:var(--bg-surface);border-color:var(--accent);color:var(--accent-d)}

/* -- List header row (count + export) -- */
.list-hdr-row{display:flex;align-items:center;justify-content:space-between;gap:10px;margin-bottom:8px}
.btn-export-sm{padding:6px 14px;border:1px solid var(--border);border-radius:100px;font-size:11.5px;
  font-weight:600;color:var(--accent-d);background:var(--bg-surface2);cursor:pointer;white-space:nowrap;
  text-decoration:none;transition:all .15s}
.btn-export-sm:hover{background:rgba(0,212,170,.1);border-color:var(--accent)}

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

.btn-green{padding:6px 12px;border-radius:var(--r-sm);font-size:11.5px;color:var(--t3);transition:all .18s;}
.btn-green:hover{background:var(--hover);color:var(--t1);}
.btn-green.on{background:var(--bg3);color:var(--accent);font-weight:600;}
</style>
</head>
<body>
<form id="form1" runat="server">
<iframe src="../../Controls/header.aspx" class="header-frame" id="headerFrame" style="display:none"></iframe>

<div class="content-wrapper">
<div class="container-fluid">

<div class="ls-hero">
    <div class="ls-hero-left">
        <div class="ls-hero-tag">Manufacturing · OEE</div>
        <div class="ls-hero-title">iTAC <span>List</span></div>
        <div id="dbgHeroTime">Ready</div>
    </div>
    <div class="breadcrumb-actions">

    </div>
</div>

  <div class="filter-bar" style="margin-bottom:12px">
    <div class="filter-item">
      <label>Line</label>
      <asp:DropDownList ID="ddlLine" runat="server" AutoPostBack="true" OnSelectedIndexChanged="ddlLine_Changed" />
    </div>
    <div class="filter-item">
      <label>Station</label>
      <asp:DropDownList ID="ddlStation" runat="server" />
    </div>
    <div class="filter-sep"></div>
    <div class="filter-item">
      <label>From</label>
      <input type="date" id="txtFrom" runat="server" />
      <input type="text" id="txtFromTime" runat="server" class="tt" value="00:00:00" maxlength="8" />
    </div>
    <div class="filter-item">
      <label>To</label>
      <input type="date" id="txtTo" runat="server" />
      <input type="text" id="txtToTime" runat="server" class="tt" value="23:59:59" maxlength="8" />
    </div>
    <div class="filter-sep"></div>
    <div class="filter-item">
      <label>State</label>
      <asp:DropDownList ID="ddlState" runat="server">
        <asp:ListItem Value="-1">All</asp:ListItem>
        <asp:ListItem Value="0">Pass</asp:ListItem>
        <asp:ListItem Value="1">Fail</asp:ListItem>
      </asp:DropDownList>
    </div>
    <label class="filter-toggle">
      <asp:CheckBox ID="chkFirstOnly" runat="server" Checked="true" />
      First Only
    </label>
    <div class="filter-sep"></div>
    <asp:Button ID="btnGet" runat="server" Text="Get Data" CssClass="btn-pill" OnClick="btnGet_Click" />
  </div>
  <asp:Panel ID="pnlStatus" runat="server" Visible="false" style="display:none">
    <div id="divStatus" runat="server">
      <asp:Label ID="lblStatus" runat="server" />
    </div>
  </asp:Panel>


<asp:Panel ID="pnlKPI" runat="server" Visible="false">
  <div class="content-card">
    <h3 class="content-card-title"><i class="fas fa-chart-line"></i> Performance</h3>
    <div id="perfCardBody">
    <div class="kpi-row">
      <div class="kpi-cards">
        <div class="kpi-box"><div><div class="kpi-label">FPY</div><div class="kpi-value"><asp:Label ID="lblFPY" runat="server" />%</div></div>
          <div class="kpi-icon"><i class="fas fa-bullseye"></i></div></div>
        <div class="kpi-box"><div><div class="kpi-label">Yield</div><div class="kpi-value"><asp:Label ID="lblYield" runat="server" />%</div></div>
          <div class="kpi-icon"><i class="fas fa-check-double"></i></div></div>
      </div>
      <asp:Button ID="btnTopFailure" runat="server" Text="Top Failure" CssClass="btn-outline-mfg" OnClick="btnTopFailure_Click" style="width:100%" />
    </div>

    <asp:Panel ID="pnlTopFailures" runat="server" Visible="false" CssClass="detail-modal">
      <div class="detail-modal-box">
        <div class="detail-modal-hdr">
          <p class="section-label" style="margin:0">Top Failure</p>
          <button type="button" class="detail-modal-close" onclick="closeTopFailureModal()">?</button>
        </div>
        <p class="section-label">Daily FPY & Yield Trend</p>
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
    <div class="list-hdr-row">
      <span style="font-size:12px;color:var(--tx-muted)"><asp:Label ID="lblCount" runat="server" /></span>
      <asp:LinkButton ID="btnExportExcel" runat="server" CssClass="btn-export-sm" OnClick="btnExportExcel_Click"><i class="fas fa-file-excel"></i> Download Excel</asp:LinkButton>
    </div>
    <div style="overflow-x:auto">
    <table class="mfg-tbl">
      <thead>
        <tr>
          <th>#</th>
            <th>Serial Number</th>
            <th>Station No</th>
            <th>Station</th>
            <th>Product ID</th>
            <th>Product Name</th>
            <th>Work Order</th>
            <th>State</th>
            <th>Cycle Time</th>
            <th>Created On</th>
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
              <td><%# Eval("CustomerPartNumber") %></td>
              <td><%# Eval("PartNumber") %></td>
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
        <button type="button" class="detail-modal-close" onclick="closeDetailModal()">X</button>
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
                    <%# If(Eval("State").ToString()<>"0","onclick=""toggleFailRow(this)""","") %>><%# If(Eval("State").ToString() = "0", "Pass", "Fail ?") %></span>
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
                    <p class="fail-panel-title"><i class="fas fa-triangle-exclamation"></i> Failure Detail</p>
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

<div id="toastContainer" class="toast-container"></div>

<script>
function closeDetailModal(){document.getElementById('<%=pnlDetail.ClientID%>').classList.remove('open');}
function closeTopFailureModal(){document.getElementById('<%=pnlTopFailures.ClientID%>').classList.remove('open');}
function showToast(msg, type){
  if(!msg) return;
  var c = document.getElementById('toastContainer');
  if(!c) return;
  var t = document.createElement('div');
  t.className = 'toast ' + (type||'inf');
  var span = document.createElement('span');
  span.textContent = msg;
  var closeBtn = document.createElement('button');
  closeBtn.className = 'toast-close'; closeBtn.innerHTML = '&times;';
  closeBtn.onclick = function(){ t.remove(); };
  t.appendChild(span); t.appendChild(closeBtn);
  c.appendChild(t);
  setTimeout(function(){ if(t.parentElement) t.remove(); }, 6000);
}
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
  var statusMsg = document.getElementById('<%=lblStatus.ClientID%>');
    if (statusMsg && statusMsg.textContent.trim() !== '') {
        var toastType = '<%=StatusToastType%>';
        showToast(statusMsg.textContent, toastType);
    }
});
    document.addEventListener('keydown', function (e) {
        if (e.key === 'Escape') {
            var m = document.getElementById('<%=pnlDetail.ClientID%>');
      if (m) closeDetailModal();
      var tf = document.getElementById('<%=pnlTopFailures.ClientID%>');
        if (tf) closeTopFailureModal();
    }
});
</script>

</div>
</div>
</form>

<script>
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
    function toggleFailRow(el) {
        var tr = el.closest('tr');
        var next = tr.nextElementSibling;
        if (next && next.classList.contains('fail-row')) {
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
        var ctx = c.getContext('2d');
        var fpyGrad = ctx.createLinearGradient(0, 0, 0, 280);
        fpyGrad.addColorStop(0, 'rgba(0,212,170,.28)'); fpyGrad.addColorStop(1, 'rgba(0,212,170,0)');
        var yldGrad = ctx.createLinearGradient(0, 0, 0, 280);
        yldGrad.addColorStop(0, 'rgba(16,185,129,.18)'); yldGrad.addColorStop(1, 'rgba(16,185,129,0)');
        var fpyD = tfFPY.map(function (v, i) { return tfHasData[i] ? v : null; });
        var yldD = tfYield.map(function (v, i) { return tfHasData[i] ? v : null; });
        trendChart = new Chart(c, {
            type: 'line', data: {
                labels: tfLabels, datasets: [
                    { label: 'FPY %', data: fpyD, borderColor: '#00b894', backgroundColor: fpyGrad, borderWidth: 2.5, pointRadius: 4, pointHoverRadius: 7, pointBackgroundColor: '#00b894', pointBorderColor: '#fff', pointBorderWidth: 2, fill: true, tension: .35, spanGaps: false },
                    { label: 'Yield %', data: yldD, borderColor: '#10b981', backgroundColor: yldGrad, borderWidth: 2.5, pointRadius: 4, pointHoverRadius: 7, pointBackgroundColor: '#10b981', pointBorderColor: '#fff', pointBorderWidth: 2, fill: true, tension: .35, spanGaps: false },
                    { label: 'Target 95%', data: tfLabels.map(function () { return 95; }), borderColor: '#f59e0b', borderWidth: 1.5, borderDash: [6, 4], pointRadius: 0, fill: false }
                ]
            }, options: {
                responsive: true, maintainAspectRatio: false, interaction: { mode: 'index', intersect: false },
                plugins: {
                    legend: { position: 'top', align: 'end', labels: { usePointStyle: true, boxWidth: 8, font: { size: 11, family: "'Poppins',sans-serif" }, color: '#64748b' } },
                    tooltip: { backgroundColor: '#0f172a', titleFont: { size: 11 }, bodyFont: { size: 12, weight: '600' }, padding: 10, cornerRadius: 8 }
                },
                scales: {
                    x: { grid: { display: false }, ticks: { font: { size: 10.5 }, color: '#94a3b8' } },
                    y: { min: 0, max: 102, grid: { color: 'rgba(0,0,0,.05)' }, ticks: { font: { size: 10.5 }, color: '#94a3b8', callback: function (v) { return v + '%'; } } }
                }
            }
        });
    }
    function buildParetoChart() {
        var c = document.getElementById('chartPareto');
        if (!c || !pLabels || pLabels.length === 0) return;
        if (paretoChart) { paretoChart.destroy(); paretoChart = null; }
        paretoChart = new Chart(c, {
            data: {
                labels: pLabels, datasets: [
                    {
                        type: 'bar', label: 'Failure Count', data: pCounts, borderRadius: 5, maxBarThickness: 42,
                        backgroundColor: pCounts.map(function (v, i) { var p = pCum[i]; return p <= 50 ? '#dc2626' : p <= 80 ? '#f59e0b' : '#94a3b8'; }), yAxisID: 'yBar'
                    },
                    { type: 'line', label: 'Cumulative %', data: pCum, borderColor: '#2563eb', backgroundColor: '#2563eb', borderWidth: 2.5, pointRadius: 4, pointBackgroundColor: '#2563eb', pointBorderColor: '#fff', pointBorderWidth: 2, tension: .3, yAxisID: 'yCum' }
                ]
            }, options: {
                responsive: true, maintainAspectRatio: false, interaction: { mode: 'index', intersect: false },
                plugins: {
                    legend: { position: 'top', align: 'end', labels: { usePointStyle: true, boxWidth: 8, font: { size: 11, family: "'Poppins',sans-serif" }, color: '#64748b' } },
                    tooltip: { backgroundColor: '#0f172a', padding: 10, cornerRadius: 8 }
                },
                scales: {
                    x: { grid: { display: false }, ticks: { font: { size: 10 }, color: '#94a3b8', maxRotation: 30 } },
                    yBar: { type: 'linear', position: 'left', grid: { color: 'rgba(0,0,0,.05)' }, ticks: { font: { size: 10.5 }, color: '#94a3b8' } },
                    yCum: { type: 'linear', position: 'right', min: 0, max: 100, grid: { drawOnChartArea: false }, ticks: { font: { size: 10.5 }, color: '#2563eb', callback: function (v) { return v + '%'; } } }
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
