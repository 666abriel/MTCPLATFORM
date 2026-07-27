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
<style>
.mode-bar{display:flex;align-items:center;gap:8px;margin-bottom:10px}
.mode-lbl{font-size:11px;color:var(--t2);font-weight:600;margin-right:2px}
.pill-btn{padding:5px 14px;border-radius:20px;border:1px solid var(--card-border);background:transparent;
  color:var(--t2);font-size:12px;font-weight:600;cursor:pointer;transition:all .15s;white-space:nowrap}
.pill-btn:hover{border-color:var(--accent);color:var(--accent)}
.pill-btn.active{background:var(--accent);border-color:var(--accent);color:#04120f}
.chk-pill-wrap{position:relative;display:inline-flex}
.chk-pill-wrap input[type=checkbox]{position:absolute;inset:0;opacity:0;margin:0;cursor:pointer;width:100%;height:100%;z-index:2}
.chk-pill-label{padding:5px 14px;border-radius:20px;border:1px solid var(--card-border);color:var(--t2);
  font-size:12px;font-weight:600;pointer-events:none;transition:all .15s;white-space:nowrap}
.chk-pill-wrap input:checked + .chk-pill-label{background:var(--accent);border-color:var(--accent);color:#04120f}
.pb-modal{background:rgba(0,0,0,.55);position:fixed;inset:0;z-index:10050;display:none;align-items:center;justify-content:center;padding:20px}
.pb-modal.open{display:flex}
.pb-modal-box{background:var(--bg-base);border-radius:12px;width:96%;max-width:480px;max-height:70vh;overflow-y:auto;
  padding:18px 20px;box-shadow:0 20px 60px rgba(0,0,0,.4);border:1px solid var(--card-border)}
.pb-modal-hdr{display:flex;justify-content:space-between;align-items:center;border-bottom:1px solid var(--card-border);
  padding-bottom:10px;margin-bottom:12px}
.pb-modal-title{font-size:14px;font-weight:700;color:var(--t1)}
.pb-modal-close{background:none;border:none;font-size:18px;cursor:pointer;color:var(--t2);padding:2px 8px;border-radius:6px}
.pb-modal-close:hover{color:#ef4444}
.pb-row{display:flex;justify-content:space-between;align-items:center;padding:8px 0;border-bottom:1px solid var(--card-border);font-size:13px}
.pb-row:last-child{border-bottom:none}
.pb-qty{font-weight:700;color:var(--accent)}
</style>
</head>
<body class="mfg-oee mfg-itac">
<iframe src="../../Controls/header.aspx" class="hdr-frame" id="headerFrame" style="display:none"></iframe>
<main>
<form id="form1" runat="server">

<div class="ls-hero">
    <div class="ls-hero-left">
        <div class="ls-hero-tag">Manufacturing · OEE</div>
        <div class="ls-hero-title">FPY <span>Dashboard</span></div>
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

<button type="button" class="pill-btn" id="modeBtnCustom" onclick="setFilterMode('custom')">Custom</button>
<button type="button" class="pill-btn active" id="modeBtnShift" onclick="setFilterMode('shift')">Shift</button>

    <div class="fb-sep"></div>

  <div id="customFields" style="display:none;align-items:center;gap:10px;flex-wrap:wrap">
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
  </div>

  <div id="shiftFields" style="display:flex;align-items:center;gap:10px;flex-wrap:wrap">
    <div style="display:flex;align-items:center;gap:5px">
      <span class="fb-lbl">Date</span>
      <input type="date" id="shiftDateInput" class="inp-date"/>
    </div>
    <div style="display:flex;align-items:center;gap:5px">
      <span class="fb-lbl">Shift</span>
      <select id="shiftSelect" class="fsel">
        <option value="1">Shift 1 (06:00–15:00)</option>
        <option value="2">Shift 2 (15:00–23:30)</option>
        <option value="3">Shift 3 (23:30–06:00)</option>
      </select>
    </div>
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
  <label class="chk-pill-wrap">
    <asp:CheckBox ID="chkFirstOnly" runat="server" Checked="true" />
    <span class="chk-pill-label">First Only</span>
  </label>
  <div class="fb-sep"></div>
  <asp:Button ID="btnGet" runat="server" Text="Search" CssClass="btn btn-success btn-sml" OnClick="btnGet_Click" OnClientClick="syncFilterMode(); showLoading();" />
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
            <div class="card-header">
              <div><div class="card-title">Pareto Top Failures</div><div class="card-sub" style="font-size:11px">Click a bar to see product breakdown</div></div>
            </div>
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

<div class="pb-modal" id="pbModal">
  <div class="pb-modal-box">
    <div class="pb-modal-hdr">
      <div class="pb-modal-title" id="pbModalTitle">Product Breakdown</div>
      <button type="button" class="pb-modal-close" onclick="closeProductBreakdown()">&#10005;</button>
    </div>
    <div id="pbModalBody"></div>
  </div>
</div>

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

/* ---- Custom / Shift Mode Toggle ---- */
function pad2(n){ return String(n).padStart(2,'0'); }
function dstr(d){ return d.getFullYear()+'-'+pad2(d.getMonth()+1)+'-'+pad2(d.getDate()); }

function setFilterMode(mode){
  document.getElementById('modeBtnCustom').classList.toggle('active', mode==='custom');
  document.getElementById('modeBtnShift').classList.toggle('active', mode==='shift');
  document.getElementById('customFields').style.display = mode==='custom' ? 'flex' : 'none';
  document.getElementById('shiftFields').style.display = mode==='shift' ? 'flex' : 'none';
  window.__filterMode = mode;
}

function syncFilterMode(){
  if(window.__filterMode !== 'custom'){
    var d = document.getElementById('shiftDateInput').value;
    var s = document.getElementById('shiftSelect').value;
    var baseDate = d ? new Date(d + 'T00:00:00') : new Date();
    var nextDate = new Date(baseDate); nextDate.setDate(nextDate.getDate()+1);

    var fromEl = document.getElementById('<%=txtFrom.ClientID%>');
    var toEl = document.getElementById('<%=txtTo.ClientID%>');
    var fromTimeEl = document.getElementById('<%=txtFromTime.ClientID%>');
    var toTimeEl = document.getElementById('<%=txtToTime.ClientID%>');

    if(s === '1'){
      fromEl.value = dstr(baseDate); fromTimeEl.value = '06:00:00';
      toEl.value = dstr(baseDate); toTimeEl.value = '15:00:00';
    } else if(s === '2'){
      fromEl.value = dstr(baseDate); fromTimeEl.value = '15:00:00';
      toEl.value = dstr(baseDate); toTimeEl.value = '23:30:00';
    } else if(s === '3'){
      fromEl.value = dstr(baseDate); fromTimeEl.value = '23:30:00';
      toEl.value = dstr(nextDate); toTimeEl.value = '06:00:00';
    }
  }
}

/* ---- Pareto bar click: product breakdown ---- */
var pProductBreakdown = <%=ParetoProductBreakdownJson%>;
function showProductBreakdown(idx){
  var label = (pLabels && pLabels[idx]) ? pLabels[idx] : '';
  document.getElementById('pbModalTitle').textContent = 'Product Breakdown — ' + label;
  var items = (pProductBreakdown && pProductBreakdown[idx]) ? pProductBreakdown[idx] : [];
  var body = document.getElementById('pbModalBody');
  if(items.length === 0){
    body.innerHTML = '<div style="padding:12px 0;color:var(--t2);font-size:13px">No product data available.</div>';
  } else {
    body.innerHTML = items.map(function(it){
      return '<div class="pb-row"><span>'+it.product+'</span><span class="pb-qty">'+it.qty+'</span></div>';
    }).join('');
  }
  document.getElementById('pbModal').classList.add('open');
}
function closeProductBreakdown(){
  document.getElementById('pbModal').classList.remove('open');
}

window.addEventListener('load',function(){
  hideLoading();
  fillKpiBars();
  var shiftDateEl = document.getElementById('shiftDateInput');
  if(shiftDateEl && !shiftDateEl.value){ shiftDateEl.value = dstr(new Date()); }
  setFilterMode('shift');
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
  var pb = document.getElementById('pbModal');
  if(pb){
    pb.addEventListener('click', function(e){ if(e.target === pb) closeProductBreakdown(); });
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
      closeProductBreakdown();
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
                onClick: function (evt, elements) {
                    if (!elements || elements.length === 0) return;
                    var el = elements.find(function (e) { return e.datasetIndex === 0; }) || elements[0];
                    if (el) showProductBreakdown(el.index);
                },
                onHover: function (evt, elements) {
                    evt.native.target.style.cursor = elements.length ? 'pointer' : 'default';
                },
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
