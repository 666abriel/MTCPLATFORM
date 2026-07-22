<%@ Page Language="VB" AutoEventWireup="true" CodeBehind="WOProgress.aspx.vb" Inherits="WebCRUD.WOProgress" EnableEventValidation="false" %>
<!DOCTYPE html>
<html lang="en" id="htmlRoot" data-theme="dark">
<head runat="server">
<script>(function () { var t = localStorage.getItem('mfg-theme') || 'dark'; document.documentElement.setAttribute('data-theme', t); document.documentElement.style.background = t === 'dark' ? '#0a0a0a' : '#edf1f7'; })();</script>
<title>WO Progress</title>
<meta charset="utf-8" />
<meta name="viewport" content="width=device-width,initial-scale=1"/>
<link rel="preconnect" href="https://fonts.googleapis.com"/>
<link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet"/>
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" />
<link rel="stylesheet" href="../../Assets/css/mfg-theme.css" />
</head>
<body class="mfg-oee mfg-wo">
<iframe src="../../Controls/header.aspx" class="hdr-frame" id="headerFrame" style="display:none"></iframe>
<main>
<form id="form1" runat="server">

<div class="ls-hero">
    <div class="ls-hero-left">
        <div class="ls-hero-tag">Manufacturing · OEE</div>
        <div class="ls-hero-title">Production <span>Progress</span></div>
        <div id="dbgHeroTime">Ready</div>
    </div>
    <div class="breadcrumb-actions"></div>
    <span class="hero-meta" id="metaLbl"></span>
</div>

<div class="card mb14">
  <div class="card-body" style="padding-top:14px">
    <div class="fbar" style="border-bottom:none;margin-bottom:0;padding-bottom:0">
      <div style="display:flex;align-items:center;gap:5px">
        <span class="fb-lbl">Line</span>
        <asp:DropDownList ID="ddlLine" runat="server" CssClass="fsel" />
      </div>
      <div class="fb-sep"></div>
      <div style="display:flex;align-items:center;gap:5px">
        <span class="fb-lbl">Date</span>
        <input type="date" id="txtDate" runat="server" class="inp-date"/>
      </div>
      <div class="fb-sep"></div>
      <asp:Button ID="btnGet" runat="server" Text="Get Data" CssClass="btn btn-success btn-sml" OnClick="btnGet_Click" OnClientClick="showLoading();" />
    </div>
    <asp:Panel ID="pnlStatus" runat="server" Visible="false">
      <div id="divStatus" runat="server" style="margin-top:12px;padding:9px 14px;border-radius:var(--r-sm);font-size:12.5px;font-weight:600;background:rgba(14,165,233,.1);color:#0ea5e9;border:1px solid rgba(14,165,233,.25)">
        <asp:Label ID="lblStatus" runat="server" />
      </div>
    </asp:Panel>
  </div>
</div>

<asp:Panel ID="pnlWORunning" runat="server" Visible="false">
  <div class="card mb14">
    <div class="card-header"><div><div class="card-title">Running Work Orders</div></div></div>
    <div class="card-body">
      <div class="wo-grid">
        <asp:Repeater ID="rptWORunning" runat="server">
          <ItemTemplate>
            <div class="wo-card">
              <div class="wo-card-hdr">
                <div>
                  <div class="wo-card-no"><%# Eval("WONumber") %></div>
                  <div class="wo-card-part"><%# Eval("PartNumber") %></div>
                </div>
                <span class="badge <%# If(Eval("WOState").ToString()="Complete","b-blue","b-teal") %>"><%# Eval("WOState") %></span>
              </div>
              <div class="wo-qty-row">
                <div class="wo-qty-box"><div class="wo-qty-label">Finished</div><div class="wo-qty-value finished"><%# Eval("QtyFinished") %></div></div>
                <div class="wo-qty-box"><div class="wo-qty-label">On Progress</div><div class="wo-qty-value progress"><%# Eval("QtyOnProgress") %></div></div>
                <div class="wo-qty-box"><div class="wo-qty-label">Remaining</div><div class="wo-qty-value remaining"><%# Eval("QtyRemaining") %></div></div>
              </div>
              <div class="prog" style="margin-top:14px">
                <div class="prog-bar"><div class="prog-fill" style='width:<%# Eval("ProgressPct") %>%;background:var(--accent)'></div></div>
              </div>
            </div>
          </ItemTemplate>
        </asp:Repeater>
      </div>
    </div>
  </div>
</asp:Panel>

<asp:Panel ID="pnlFPY" runat="server" Visible="false">
  <div class="card mb14">
    <div class="card-header"><div><div class="card-title">FPY &amp; Yield per Station</div><div class="card-sub"><asp:Label ID="lblLineName" runat="server" /></div></div></div>
    <div class="card-body">
      <div class="fpy-grid">
        <asp:Repeater ID="rptFPY" runat="server">
          <ItemTemplate>
            <div class="fpy-card">
              <div class="fpy-card-top">
                <div class="fpy-card-icon"><i class="fas fa-microchip"></i></div>
                <div>
                  <div class="fpy-card-station"><%# Eval("StationDesc") %></div>
                  <div class="fpy-card-no"><%# Eval("StationNo") %></div>
                </div>
              </div>
              <div class="fpy-metric-row">
                <div class="fpy-metric-hdr">
                  <span class="fpy-metric-name">FPY</span>
                  <span class="fpy-metric-num <%# GetThresholdClass(Eval("FPY")) %>"><%# Eval("FPY") %>%</span>
                </div>
                <div class="fpy-bar-track"><div class="fpy-bar-fill <%# GetThresholdBarClass(Eval("FPY")) %>" style='width:<%# Eval("FPY") %>%'></div></div>
              </div>
              <div class="fpy-metric-row">
                <div class="fpy-metric-hdr">
                  <span class="fpy-metric-name">Yield</span>
                  <span class="fpy-metric-num <%# GetThresholdClass(Eval("Yield")) %>"><%# Eval("Yield") %>%</span>
                </div>
                <div class="fpy-bar-track"><div class="fpy-bar-fill <%# GetThresholdBarClass(Eval("Yield")) %>" style='width:<%# Eval("Yield") %>%'></div></div>
              </div>
            </div>
          </ItemTemplate>
        </asp:Repeater>
      </div>
    </div>
  </div>
</asp:Panel>

<asp:Panel ID="pnlFailedSN" runat="server" Visible="false">
  <div class="card mb14">
    <div class="card-header"><div><div class="card-title">Failed Serial Numbers</div><div class="card-sub"><asp:Label ID="lblFailedCount" runat="server" /></div></div></div>
    <div class="card-body-0 tbl-wrap">
    <table>
      <thead><tr><th>Serial Number</th><th>Station</th><th>Work Order</th><th>Part Number</th><th>Customer PN</th><th class="thr">Cycle Time</th><th>Date Time</th></tr></thead>
      <tbody>
        <asp:Repeater ID="rptFailedSN" runat="server" OnItemCommand="rptFailedSN_ItemCommand">
          <ItemTemplate>
            <tr>
              <td class="mono">
                <asp:LinkButton runat="server" CommandName="Detail"
                  CommandArgument='<%# Eval("SerialNumber") & "|" & Eval("StationNo") %>'
                  style="color:var(--accent);text-decoration:none;font-weight:600" OnClientClick="showLoading();"><%# Eval("SerialNumber") %></asp:LinkButton>
              </td>
              <td><%# Eval("StationDesc") %></td>
              <td class="mono dim"><%# Eval("WorkOrder") %></td>
              <td><%# Eval("PartNumber") %></td>
              <td class="dim"><%# Eval("CustomerPartNumber") %></td>
              <td class="mono tr"><%# Eval("CycleTime") %></td>
              <td class="mono dim"><%# Eval("BookDateTime") %></td>
            </tr>
          </ItemTemplate>
        </asp:Repeater>
      </tbody>
    </table>
    </div>
  </div>
</asp:Panel>

<asp:Panel ID="pnlDetail" runat="server" Visible="false" CssClass="modal">
  <div class="modal-inner" style="max-width:640px">
    <div class="modal-title">
      <div class="modal-title-left">Failure Detail — <asp:Label ID="lblDetailSN" runat="server" style="color:var(--accent)" /></div>
      <button type="button" class="modal-close-x" onclick="closeDetailModal()">&#10005;</button>
    </div>
    <div class="modal-body">
    <table>
      <thead><tr><th>#</th><th>Failure Code</th><th>Failure Description</th></tr></thead>
      <tbody>
        <asp:Repeater ID="rptFailDetail" runat="server">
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
  </div>
</asp:Panel>

<div class="mfg-loading" id="loadingOverlay">
  <div class="mfg-loading-inner">
    <div class="mfg-loading-dots"><span></span><span></span><span></span></div>
    <div class="mfg-loading-text">Loading data...</div>
  </div>
</div>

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

    function showLoading() {
        var o = document.getElementById('loadingOverlay');
        if (o) o.classList.add('show');
    }
    function hideLoading() {
        var o = document.getElementById('loadingOverlay');
        if (o) o.classList.remove('show');
    }
    function closeDetailModal() {
        var m = document.getElementById('<%=pnlDetail.ClientID%>');
        if (m) m.classList.remove('open');
    }

    /* -- THEME ENGINE (same pattern as OEE Dashboard) -- */
    function restoreTheme() { applyTheme(localStorage.getItem('mfg-theme') || 'dark'); }
    function applyTheme(t) {
        document.documentElement.setAttribute('data-theme', t);
        document.documentElement.style.background = t === 'dark' ? '#0a0a0a' : '#edf1f7';
        localStorage.setItem('mfg-theme', t);
    }
    function initThemeSync() {
        try { var bc = new BroadcastChannel('mfg-theme-channel'); bc.onmessage = function (e) { if (e.data && e.data.theme) applyTheme(e.data.theme); }; } catch (e) { }
        window.addEventListener('message', function (e) { if (e.data && e.data.type === 'themeChange') applyTheme(e.data.theme); });
        window.addEventListener('storage', function (e) { if (e.key === 'mfg-theme' && e.newValue) applyTheme(e.newValue); });
    }

    window.addEventListener('load', function () {
        restoreTheme();
        initThemeSync();
        hideLoading(); // hide spinner once the (possibly full) page load finishes
        var m = document.getElementById('<%=pnlDetail.ClientID%>');
        if (m) {
            m.classList.add('open');
            m.addEventListener('click', function (e) { if (e.target === m) closeDetailModal(); });
        }
        var headerFrame = document.getElementById('headerFrame');
        if (headerFrame && headerFrame.contentWindow) {
            headerFrame.contentWindow.postMessage({ type: 'setHeaderInfo', title: 'WO Progress', icon: 'fas fa-diagram-project' }, '*');
        }
    });
    document.addEventListener('keydown', function (e) {
        if (e.key === 'Escape') closeDetailModal();
    });
</script>

</form>
</main>
</body>
</html>
