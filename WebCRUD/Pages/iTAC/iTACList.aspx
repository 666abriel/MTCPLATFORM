<%@ Page Language="VB" AutoEventWireup="true" CodeBehind="iTACList.aspx.vb" Inherits="WebCRUD.iTACList" EnableEventValidation="false" %>
<!DOCTYPE html>
<html lang="en" id="htmlRoot" data-theme="dark">
<head runat="server">
<script>(function () { var t = localStorage.getItem('mfg-theme') || 'dark'; document.documentElement.setAttribute('data-theme', t); document.documentElement.style.background = t === 'dark' ? '#0a0a0a' : '#edf1f7'; })();</script>
<title>iTAC Unit List</title>
<meta charset="utf-8" />
<meta name="viewport" content="width=device-width,initial-scale=1"/>
<script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.1/dist/chart.umd.min.js"></script>
<link rel="preconnect" href="https://fonts.googleapis.com"/>
<link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet"/>
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" />
<link rel="stylesheet" href="../../Assets/css/mfg-theme.css" />
</head>
<body class="mfg-oee mfg-itac">
<iframe src="../../Controls/header.aspx" class="hdr-frame" id="headerFrame" style="display:none"></iframe>
<main>
<form id="form1" runat="server">

<div class="ls-hero">
    <div class="ls-hero-left">
        <div class="ls-hero-tag">Manufacturing · OEE</div>
        <div class="ls-hero-title">iTAC <span>List</span></div>
        <div id="dbgHeroTime">Ready</div>
    </div>
    <div class="breadcrumb-actions"></div>
</div>

<div class="fbar">
  <div style="display:flex;align-items:center;gap:5px">
    <span class="fb-lbl">Line</span>
    <asp:DropDownList ID="ddlLine" runat="server" CssClass="fsel" AutoPostBack="true" OnSelectedIndexChanged="ddlLine_Changed" />
  </div>
  <div style="display:flex;align-items:center;gap:5px">
    <span class="fb-lbl">Station</span>
    <asp:DropDownList ID="ddlStation" runat="server" CssClass="fsel" />
  </div>
  <div class="fb-sep"></div>
  <div style="display:flex;align-items:center;gap:5px">
    <span class="fb-lbl">From</span>
    <input type="date" id="txtFrom" runat="server" class="inp-date"/>
    <input type="text" id="txtFromTime" runat="server" class="inp-sm" style="width:72px" value="00:00:00" maxlength="8" />
  </div>
  <div style="display:flex;align-items:center;gap:5px">
    <span class="fb-lbl">To</span>
    <input type="date" id="txtTo" runat="server" class="inp-date"/>
    <input type="text" id="txtToTime" runat="server" class="inp-sm" style="width:72px" value="23:59:59" maxlength="8" />
  </div>
  <div class="fb-sep"></div>
  <div style="display:flex;align-items:center;gap:5px">
    <span class="fb-lbl">State</span>
    <asp:DropDownList ID="ddlState" runat="server" CssClass="fsel">
      <asp:ListItem Value="-1">All</asp:ListItem>
      <asp:ListItem Value="0">Pass</asp:ListItem>
      <asp:ListItem Value="1">Fail</asp:ListItem>
    </asp:DropDownList>
  </div>
  <label style="display:flex;align-items:center;gap:6px;font-size:12px;color:var(--t2);white-space:nowrap">
    <asp:CheckBox ID="chkFirstOnly" runat="server" Checked="true" style="accent-color:var(--accent);width:15px;height:15px;margin:0" />
    First Only
  </label>
  <div class="fb-sep"></div>
  <asp:Button ID="btnGet" runat="server" Text="Get Data" CssClass="btn btn-success btn-sml" OnClick="btnGet_Click" OnClientClick="showLoading();" />
</div>

<asp:Panel ID="pnlStatus" runat="server" Visible="false" style="display:none">
  <div id="divStatus" runat="server"><asp:Label ID="lblStatus" runat="server" /></div>
</asp:Panel>

<asp:Panel ID="pnlKPI" runat="server" Visible="false">
  <div class="card mb14">
    <div class="card-header">
      <div><div class="card-title">&#128200; Performance</div></div>
    </div>
    <div class="card-body">
      <div class="g2" style="margin-bottom:10px">
        <div class="kpi" style="--kc:var(--accent)">
          <span class="kpi-icon">&#127919;</span>
          <div class="kpi-lbl">FPY</div>
          <div class="kpi-val"><asp:Label ID="lblFPY" runat="server" />%</div>
          <div class="kpi-track"><div class="kpi-fill" id="fpyFill" style="width:0%"></div></div>
          <div class="kpi-hint">Target 95%</div>
        </div>
        <div class="kpi" style="--kc:#0ea5e9">
          <span class="kpi-icon">&#9989;</span>
          <div class="kpi-lbl">Yield</div>
          <div class="kpi-val"><asp:Label ID="lblYield" runat="server" />%</div>
          <div class="kpi-track"><div class="kpi-fill" id="yieldFill" style="width:0%;background:#0ea5e9"></div></div>
          <div class="kpi-hint">Target 95%</div>
        </div>
      </div>
      <asp:Button ID="btnTopFailure" runat="server" Text="&#128202; View Top Failure Analysis" CssClass="btn btn-secondary btn-top-failure" OnClick="btnTopFailure_Click" OnClientClick="showLoading();" style="width:100%" />
    </div>
  </div>

  <asp:Panel ID="pnlTopFailures" runat="server" Visible="false" CssClass="modal">
    <div class="modal-inner" style="max-width:1000px;background:var(--bg-base)">
      <div class="modal-title">
        <div class="modal-title-left">&#128202; Top Failure</div>
        <button type="button" class="modal-close-x" onclick="closeTopFailureModal()">&#10005;</button>
      </div>
      <div class="modal-body">
        <div class="card mb14">
          <div class="card-header">
            <div><div class="card-title">Daily FPY &amp; Yield Trend</div></div>
            <div class="legend chart-legend-row" id="trendLegend"></div>
          </div>
          <div class="card-body">
            <div class="ch" style="height:280px"><canvas id="chartTrend"></canvas></div>
          </div>
        </div>

        <asp:Panel ID="pnlParetoSection" runat="server" Visible="false">
          <div class="card mb14">
            <div class="card-header"><div><div class="card-title">Pareto Top Failures</div></div></div>
            <div class="card-body">
              <div class="ch" style="height:300px"><canvas id="chartPareto"></canvas></div>
            </div>
          </div>

          <div class="card">
            <div class="card-header">
              <div><div class="card-title">Top Failures Detail</div><div class="card-sub"><asp:Label ID="lblParetoCount" runat="server" /></div></div>
            </div>
            <div class="card-body-0 tbl-wrap">
            <table>
              <thead><tr><th>#</th><th>Failure Code</th><th>Description</th><th class="tr">Count</th><th class="tr">Cumulative %</th></tr></thead>
              <tbody>
                <asp:Repeater ID="rptTopFailures" runat="server">
                  <ItemTemplate>
                    <tr>
                      <td class="dim"><%# Container.ItemIndex + 1 %></td>
                      <td><span class="badge b-red"><%# Eval("FailureTypeCode") %></span></td>
                      <td class="hi-left"><%# Eval("FailureTypeDesc") %></td>
                      <td class="mono"><%# Eval("TotalCount") %></td>
                      <td class="mono"><%# Eval("CumPct") %>%</td>
                    </tr>
                  </ItemTemplate>
                </asp:Repeater>
              </tbody>
            </table>
            </div>
          </div>
        </asp:Panel>
      </div>
    </div>
  </asp:Panel>
</asp:Panel>

<asp:Panel ID="pnlResult" runat="server" Visible="false">
  <div class="card mb14">
    <div class="card-header">
      <div><div class="card-title">Unit List</div><div class="card-sub"><asp:Label ID="lblCount" runat="server" /></div></div>
      <asp:LinkButton ID="btnExportExcel" runat="server" CssClass="btn btn-export btn-sml" OnClick="btnExportExcel_Click"><i class="fas fa-file-excel"></i> Download Excel</asp:LinkButton>
    </div>
    <div class="card-body-0 tbl-wrap">
    <table>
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
            <th class="thr">Cycle Time</th>
            <th>Created On</th>
        </tr>
      </thead>
      <tbody>
        <asp:Repeater ID="rptList" runat="server" OnItemCommand="rptList_ItemCommand">
          <ItemTemplate>
            <tr>
              <td class="dim"><%# Container.ItemIndex + 1 %></td>
              <td class="mono">
                <asp:LinkButton runat="server" CommandName="Detail"
                  CommandArgument='<%# Eval("SerialNumber") %>' CssClass="hi" OnClientClick="showLoading();" style="color:var(--accent);text-decoration:none;font-weight:600"><%# Eval("SerialNumber") %></asp:LinkButton>
              </td>
              <td class="dim"><%# Eval("StationNo") %></td>
              <td><%# Eval("StationDesc") %></td>
              <td class="dim"><%# Eval("CustomerPartNumber") %></td>
              <td><%# Eval("PartNumber") %></td>
              <td class="mono"><%# Eval("WorkOrder") %></td>
              <td><span class="badge <%# If(Eval("State").ToString()="0","b-teal","b-red") %>"><%# If(Eval("State").ToString()="0","Pass","Fail") %></span></td>
              <td class="mono tr"><%# Eval("CycleTime") %></td>
              <td class="dim mono"><%# Eval("CreatedOn") %></td>
            </tr>
          </ItemTemplate>
        </asp:Repeater>
      </tbody>
    </table>
    </div>
    <asp:Button ID="btnMore" runat="server" Text="Load 50 More" CssClass="btn btn-secondary" OnClick="btnMore_Click" OnClientClick="showLoading();" Visible="false" style="width:100%;margin-top:10px" />
  </div>

  <asp:Panel ID="pnlDetail" runat="server" Visible="false" CssClass="modal">
    <div class="modal-inner" style="max-width:1000px">
      <div class="modal-title">
        <div class="modal-title-left">All Bookings — <asp:Label ID="lblDetailSN" runat="server" style="color:var(--accent)" /> (<asp:Label ID="lblDetailPN" runat="server" />)</div>
        <button type="button" class="modal-close-x" onclick="closeDetailModal()">&#10005;</button>
      </div>
      <div class="modal-body tbl-wrap">
      <table>
        <thead><tr><th>#</th><th>State</th><th>Station No</th><th>Station</th><th>Customer PN</th><th>WO</th><th class="thr">Cycle Time</th><th>Created On</th></tr></thead>
        <tbody>
          <asp:Repeater ID="rptDetail" runat="server" OnItemDataBound="rptDetail_ItemDataBound">
            <ItemTemplate>
              <tr>
                <td class="dim"><%# Container.ItemIndex + 1 %></td>
                <td>
                  <span class="badge <%# If(Eval("State").ToString()="0","b-teal","b-red") %>"
                    <%# If(Eval("State").ToString()<>"0","onclick=""toggleFailRow(this)"" style=""cursor:pointer""","") %>><%# If(Eval("State").ToString() = "0", "Pass", "Fail &#9660;") %></span>
                </td>
                <td class="dim"><%# Eval("StationNo") %></td>
                <td><%# Eval("StationDesc") %></td>
                <td class="dim"><%# Eval("CustomerPartNumber") %></td>
                <td class="mono"><%# Eval("WO") %></td>
                <td class="mono tr"><%# Eval("CycleTime") %></td>
                <td class="dim mono"><%# Eval("LastReportDate") %></td>
              </tr>
              <tr class="fail-row" style="display:none">
                <td colspan="8">
                  <div class="fail-panel">
                    <p class="fail-panel-title">&#9888; Failure Detail</p>
                    <table>
                      <thead><tr><th>#</th><th>Failure Code</th><th>Failure Description</th></tr></thead>
                      <tbody>
                        <asp:Repeater ID="rptRowFailures" runat="server">
                          <ItemTemplate>
                            <tr>
                              <td class="dim"><%# Container.ItemIndex + 1 %></td>
                              <td><span class="badge b-red"><%# Eval("FailureCode") %></span></td>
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

<div class="notif" id="notif"></div>
<div class="mfg-loading" id="loadingOverlay">
  <div class="mfg-loading-inner">
    <div class="mfg-loading-dots"><span></span><span></span><span></span></div>
    <div class="mfg-loading-text">Loading data...</div>
  </div>
</div>

<script>
function closeDetailModal(){document.getElementById('<%=pnlDetail.ClientID%>').classList.remove('open');}
function closeTopFailureModal(){document.getElementById('<%=pnlTopFailures.ClientID%>').classList.remove('open');}
function showLoading(){ var o=document.getElementById('loadingOverlay'); if(o) o.classList.add('show'); }
function hideLoading(){ var o=document.getElementById('loadingOverlay'); if(o) o.classList.remove('show'); }
function notify(msg,type){
  if(!msg) return;
  var n=document.getElementById('notif');
  n.textContent=msg; n.className='notif n-'+(type||'info')+' show';
  setTimeout(function(){n.classList.remove('show');},4500);
}
function fillKpiBars(){
  var fpy=parseFloat('<%=lblFPY.Text%>')||0, yld=parseFloat('<%=lblYield.Text%>')||0;
  var fEl=document.getElementById('fpyFill'), yEl=document.getElementById('yieldFill');
  if(fEl) fEl.style.width=Math.min(fpy,100)+'%';
  if(yEl) yEl.style.width=Math.min(yld,100)+'%';
}
window.addEventListener('load',function(){
  hideLoading();
  fillKpiBars();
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
        notify(statusMsg.textContent, toastType === 'er' ? 'err' : (toastType === 'ok' ? 'ok' : 'info'));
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

</form>
</main>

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
        var time = p(n.getHours()) + ':' + p(n.getMinutes()) + ':' + p(n.getSeconds());
        var user = el.getAttribute('data-user') || '';
        var role = el.getAttribute('data-role') || '';
        el.innerHTML =
            '<span class="hero-live">' + time + '</span>' +
            (user ? ' · <span style="color:#fff;font-size:11px;">' + user + '</span>' : '') +
            (role ? ' <span style="color:#10b981;font-size:11px;">(' + role + ')</span>' : '');
    }
    tickHero();
    setInterval(tickHero, 1000);

    function toggleFailRow(el) {
        var tr = el.closest('tr');
        var next = tr.nextElementSibling;
        if (next && next.classList.contains('fail-row')) {
            next.style.display = (next.style.display === 'none' || next.style.display === '') ? 'table-row' : 'none';
        }
    }

    /* -- THEME ENGINE (same pattern as OEE Dashboard) -- */
    function restoreTheme() { applyTheme(localStorage.getItem('mfg-theme') || 'dark'); }
    function applyTheme(t) {
        document.documentElement.setAttribute('data-theme', t);
        document.documentElement.style.background = t === 'dark' ? '#0a0a0a' : '#edf1f7';
        localStorage.setItem('mfg-theme', t);
        rebuildItacCharts();
    }
    function initThemeSync() {
        try { var bc = new BroadcastChannel('mfg-theme-channel'); bc.onmessage = function (e) { if (e.data && e.data.theme) applyTheme(e.data.theme); }; } catch (e) { }
        window.addEventListener('message', function (e) { if (e.data && e.data.type === 'themeChange') applyTheme(e.data.theme); });
        window.addEventListener('storage', function (e) { if (e.key === 'mfg-theme' && e.newValue) applyTheme(e.newValue); });
    }
    function chartTextColor() {
        return document.documentElement.getAttribute('data-theme') === 'light' ? '#6090b0' : '#737373';
    }

    var tfLabels = <%=TfLabelsJson%>, tfFPY = <%=TfFPYJson%>, tfYield = <%=TfYieldJson%>, tfHasData = <%=TfHasDataJson%>;
    var pLabels = <%=ParetoLabelsJson%>, pCounts = <%=ParetoCountsJson%>, pCum = <%=ParetoCumPctJson%>;
    var trendChart = null, paretoChart = null;
    var itacTrendHidden = [false, false, false];
    function toggleItacTrendLine(i) {
        itacTrendHidden[i] = !itacTrendHidden[i];
        if (trendChart) { trendChart.setDatasetVisibility(i, !itacTrendHidden[i]); trendChart.update(); }
        updateItacTrendLegend();
    }
    function updateItacTrendLegend() {
        var COLORS = ['#34d399', '#10b981', '#f59e0b'];
        var LABELS = ['FPY %', 'Yield %', 'Target 95%'];
        var el = document.getElementById('trendLegend');
        if (!el) return;
        el.innerHTML = LABELS.map(function (l, i) {
            var off = itacTrendHidden[i];
            return '<span onclick="toggleItacTrendLine(' + i + ')" style="cursor:pointer;user-select:none;padding:3px 9px;border-radius:20px;'
                + 'border:1px solid ' + (off ? 'var(--card-border)' : COLORS[i] + '55') + ';'
                + 'background:' + (off ? 'transparent' : COLORS[i] + '18') + ';'
                + 'opacity:' + (off ? '.5' : '1') + ';display:inline-flex;align-items:center;gap:5px;font-size:11px;transition:all .15s">'
                + '<span style="width:8px;height:8px;border-radius:50%;background:' + COLORS[i] + (off ? ';opacity:.4' : '') + '"></span>'
                + '<span style="' + (off ? 'text-decoration:line-through' : '') + '">' + l + '</span></span>';
        }).join('');
    }
    function buildTrendChart() {
        var c = document.getElementById('chartTrend');
        if (!c || !tfLabels || tfLabels.length === 0) return;
        if (trendChart) { trendChart.destroy(); trendChart = null; }
        var tc = chartTextColor();
        var ctx = c.getContext('2d');
        var fpyGrad = ctx.createLinearGradient(0, 0, 0, 280);
        fpyGrad.addColorStop(0, 'rgba(52,211,153,.28)'); fpyGrad.addColorStop(1, 'rgba(52,211,153,0)');
        var yldGrad = ctx.createLinearGradient(0, 0, 0, 280);
        yldGrad.addColorStop(0, 'rgba(16,185,129,.18)'); yldGrad.addColorStop(1, 'rgba(16,185,129,0)');
        var fpyD = tfFPY.map(function (v, i) { return tfHasData[i] ? v : null; });
        var yldD = tfYield.map(function (v, i) { return tfHasData[i] ? v : null; });
        trendChart = new Chart(c, {
            type: 'line', data: {
                labels: tfLabels, datasets: [
                    { label: 'FPY %', data: fpyD, borderColor: '#34d399', backgroundColor: fpyGrad, borderWidth: 2.5, pointRadius: 4, pointHoverRadius: 7, pointBackgroundColor: '#34d399', pointBorderColor: '#fff', pointBorderWidth: 2, fill: true, tension: .35, spanGaps: false, hidden: itacTrendHidden[0] },
                    { label: 'Yield %', data: yldD, borderColor: '#10b981', backgroundColor: yldGrad, borderWidth: 2.5, pointRadius: 4, pointHoverRadius: 7, pointBackgroundColor: '#10b981', pointBorderColor: '#fff', pointBorderWidth: 2, fill: true, tension: .35, spanGaps: false, hidden: itacTrendHidden[1] },
                    { label: 'Target 95%', data: tfLabels.map(function () { return 95; }), borderColor: '#f59e0b', borderWidth: 1.5, borderDash: [6, 4], pointRadius: 0, fill: false, hidden: itacTrendHidden[2] }
                ]
            }, options: {
                responsive: true, maintainAspectRatio: false, interaction: { mode: 'index', intersect: false },
                plugins: {
                    legend: { display: false },
                    tooltip: { backgroundColor: '#0f172a', titleFont: { size: 11 }, bodyFont: { size: 12, weight: '600' }, padding: 10, cornerRadius: 8 }
                },
                scales: {
                    x: { grid: { display: false }, ticks: { font: { size: 10.5 }, color: tc } },
                    y: { min: 0, max: 102, grid: { color: 'rgba(128,128,128,.08)' }, ticks: { font: { size: 10.5 }, color: tc, callback: function (v) { return v + '%'; } } }
                }
            }
        });
        updateItacTrendLegend();
    }
    function buildParetoChart() {
        var c = document.getElementById('chartPareto');
        if (!c || !pLabels || pLabels.length === 0) return;
        if (paretoChart) { paretoChart.destroy(); paretoChart = null; }
        var tc = chartTextColor();
        paretoChart = new Chart(c, {
            data: {
                labels: pLabels, datasets: [
                    {
                        type: 'bar', label: 'Failure Count', data: pCounts, borderRadius: 5, maxBarThickness: 42,
                        backgroundColor: pCounts.map(function (v, i) { var p = pCum[i]; return p <= 50 ? '#ef4444' : p <= 80 ? '#f59e0b' : '#94a3b8'; }), yAxisID: 'yBar'
                    },
                    { type: 'line', label: 'Cumulative %', data: pCum, borderColor: '#0ea5e9', backgroundColor: '#0ea5e9', borderWidth: 2.5, pointRadius: 4, pointBackgroundColor: '#0ea5e9', pointBorderColor: '#fff', pointBorderWidth: 2, tension: .3, yAxisID: 'yCum' }
                ]
            }, options: {
                responsive: true, maintainAspectRatio: false, interaction: { mode: 'index', intersect: false },
                plugins: {
                    legend: { position: 'top', align: 'end', labels: { usePointStyle: true, boxWidth: 8, font: { size: 11, family: "'Poppins',sans-serif" }, color: tc } },
                    tooltip: { backgroundColor: '#0f172a', padding: 10, cornerRadius: 8 }
                },
                scales: {
                    x: { grid: { display: false }, ticks: { font: { size: 10 }, color: tc, maxRotation: 30 } },
                    yBar: { type: 'linear', position: 'left', grid: { color: 'rgba(128,128,128,.08)' }, ticks: { font: { size: 10.5 }, color: tc } },
                    yCum: { type: 'linear', position: 'right', min: 0, max: 100, grid: { drawOnChartArea: false }, ticks: { font: { size: 10.5 }, color: '#0ea5e9', callback: function (v) { return v + '%'; } } }
                }
            }
        });
    }
    function rebuildItacCharts() { buildTrendChart(); buildParetoChart(); }
    window.addEventListener('load', function () {
        restoreTheme();
        initThemeSync();
        rebuildItacCharts();
        var headerFrame = document.getElementById('headerFrame');
        if (headerFrame && headerFrame.contentWindow) {
            headerFrame.contentWindow.postMessage({ type: 'setHeaderInfo', title: 'iTAC Unit List', icon: 'fas fa-list-check' }, '*');
        }
    });
</script>
<script src="../../Assets/js/bootstrap.bundle.min.js"></script>
</body>
</html>
