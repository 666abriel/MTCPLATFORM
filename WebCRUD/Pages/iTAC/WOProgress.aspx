<%@ Page Language="VB" AutoEventWireup="true" CodeBehind="WOProgress.aspx.vb" Inherits="WebCRUD.WOProgress" EnableEventValidation="false" %>
<!DOCTYPE html>
<html>
<head runat="server">
<title>WO Progress</title>
<meta charset="utf-8" />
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
.hero-meta{position:absolute;right:16px;bottom:10px;z-index:1;font-size:11px;color:#64748b;
  font-family:'JetBrains Mono',monospace;text-align:right;}


.filter-bar{display:flex;align-items:center;gap:16px;flex-wrap:wrap;
  background:var(--bg-surface2);border:1px solid var(--border);border-radius:100px;padding:8px 18px;margin-bottom:12px}
.filter-item{display:flex;align-items:center;gap:8px}
.filter-item label{font-size:10px;font-weight:700;color:var(--accent-d);text-transform:uppercase;
  letter-spacing:.06em;white-space:nowrap}
.filter-item select,.filter-item input{border:1px solid var(--border);border-radius:100px;padding:6px 12px;
  font-size:12.5px;background:var(--bg-surface);color:var(--tx-pri);height:32px}
.filter-item select:focus,.filter-item input:focus{outline:none;border-color:var(--accent)}
.filter-item input[type=date]{width:140px}
.filter-sep{width:1px;height:22px;background:var(--border)}
.btn-pill{padding:7px 20px;border:none;border-radius:100px;font-size:12.5px;font-weight:700;cursor:pointer;
  color:#fff;background:var(--accent);white-space:nowrap;transition:background .15s}
.btn-pill:hover{background:var(--accent-d)}

.status-banner{padding:9px 14px;border-radius:var(--r-sm);font-size:12.5px;font-weight:600;margin-top:12px}
.status-ok-banner{background:rgba(0,212,170,.1);color:#059669;border:1px solid rgba(0,212,170,.25)}
.status-err-banner{background:rgba(239,68,68,.1);color:#dc2626;border:1px solid rgba(239,68,68,.25)}
.status-inf-banner{background:rgba(59,130,246,.1);color:#2563eb;border:1px solid rgba(59,130,246,.25)}

.section-label{font-size:12.5px;font-weight:700;color:var(--tx-pri);margin-bottom:10px}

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
.status-complete{background:rgba(100,116,139,.15);color:#475569}

/* WO running cards */
.wo-grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(280px,1fr));gap:16px}
.wo-card{background:var(--bg-surface2);border:1px solid var(--border);border-radius:14px;padding:18px;position:relative;overflow:hidden}
.wo-card::before{content:'';position:absolute;top:0;left:0;right:0;height:3px;background:linear-gradient(90deg,var(--accent),#2563eb)}
.wo-card-hdr{display:flex;justify-content:space-between;align-items:flex-start;margin-bottom:14px}
.wo-card-no{font-family:'JetBrains Mono',monospace;font-weight:700;font-size:15px;color:var(--tx-pri)}
.wo-card-part{font-size:11px;color:var(--tx-sec);margin-top:2px}
.wo-qty-row{display:grid;grid-template-columns:repeat(3,1fr);gap:10px;margin-top:12px}
.wo-qty-box{text-align:center}
.wo-qty-label{font-size:9.5px;font-weight:700;color:var(--tx-sec);text-transform:uppercase;letter-spacing:.04em}
.wo-qty-value{font-family:'JetBrains Mono',monospace;font-size:20px;font-weight:800;margin-top:3px}
.wo-qty-value.finished{color:var(--accent-d)}
.wo-qty-value.progress{color:#f59e0b}
.wo-qty-value.remaining{color:#dc2626}
.progress-track{width:100%;height:7px;background:var(--border);border-radius:100px;overflow:hidden;margin-top:14px}
.progress-fill{height:100%;background:linear-gradient(90deg,var(--accent),var(--accent-d));border-radius:100px}

/* FPY grid */
.fpy-grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(240px,1fr));gap:14px}
.fpy-card{background:var(--bg-surface);border:1px solid var(--border);border-radius:14px;padding:18px;
  transition:transform .15s,box-shadow .15s}
.fpy-card:hover{transform:translateY(-2px);box-shadow:0 8px 24px rgba(0,0,0,.08)}
.fpy-card-top{display:flex;align-items:center;gap:10px;margin-bottom:16px}
.fpy-card-icon{width:34px;height:34px;border-radius:9px;background:rgba(129,140,248,.12);color:#6366f1;
  display:flex;align-items:center;justify-content:center;font-size:14px;flex-shrink:0}
.fpy-card-station{font-size:12.5px;font-weight:700;color:var(--tx-pri);line-height:1.25}
.fpy-card-no{font-size:9.5px;color:var(--tx-muted);font-family:'JetBrains Mono',monospace}
.fpy-metric-row{margin-bottom:12px}
.fpy-metric-row:last-child{margin-bottom:0}
.fpy-metric-hdr{display:flex;justify-content:space-between;align-items:baseline;margin-bottom:5px}
.fpy-metric-name{font-size:10px;font-weight:700;color:var(--tx-sec);text-transform:uppercase;letter-spacing:.05em}
.fpy-metric-num{font-family:'JetBrains Mono',monospace;font-size:17px;font-weight:800}
.fpy-bar-track{width:100%;height:6px;background:var(--border);border-radius:100px;overflow:hidden}
.fpy-bar-fill{height:100%;border-radius:100px;transition:width .3s}
.fpy-good{color:#059669}.fpy-bar-good{background:#00b894}
.fpy-warn{color:#d97706}.fpy-bar-warn{background:#f59e0b}
.fpy-bad{color:#dc2626}.fpy-bar-bad{background:#ef4444}

/* modal (fail detail) */
.detail-modal{background:rgba(15,23,42,.6);position:fixed;inset:0;z-index:9999;display:none;align-items:center;justify-content:center;padding:20px}
.detail-modal.open{display:flex}
.detail-modal-box{background:var(--bg-surface);border-radius:10px;width:96%;max-width:640px;max-height:80vh;overflow-y:auto;padding:20px 24px;box-shadow:0 20px 60px rgba(0,0,0,.3)}
.detail-modal-hdr{display:flex;justify-content:space-between;align-items:center;border-bottom:1px solid var(--border);padding-bottom:12px;margin-bottom:14px}
.detail-modal-close{background:none;border:none;font-size:20px;cursor:pointer;color:var(--tx-muted);padding:2px 8px;border-radius:6px}
.detail-modal-close:hover{color:#dc2626;background:rgba(239,68,68,.1)}

/* loading overlay */
.loading-overlay{position:fixed;inset:0;background:rgba(15,23,42,.55);z-index:99999;display:none;align-items:center;justify-content:center;flex-direction:column;gap:14px}
.loading-overlay.show{display:flex}
.loading-spinner{width:46px;height:46px;border:4px solid rgba(255,255,255,.25);border-top-color:var(--accent);border-radius:50%;animation:spin .8s linear infinite}
.loading-text{color:#fff;font-size:13px;font-weight:600;font-family:'JetBrains Mono',monospace}
@keyframes spin{to{transform:rotate(360deg)}}
</style>
</head>
<body>
<form id="form1" runat="server">
<iframe src="../../Controls/header.aspx" class="header-frame" id="headerFrame" style="display:none"></iframe>

<div class="content-wrapper">
<div class="container-fluid">

    <!-- LS-HERO -->
<div class="ls-hero">
    <div class="ls-hero-left">
        <div class="ls-hero-tag">Manufacturing · OEE</div>
        <div class="ls-hero-title">Production <span>Progress</span></div>
        <div id="dbgHeroTime">Ready</div>
    </div>
    <div class="breadcrumb-actions">

    </div>
    <span class="hero-meta" id="metaLbl"></span>
</div>

<div class="content-card">
  <div class="filter-bar">
    <div class="filter-item">
      <label>Line</label>
      <asp:DropDownList ID="ddlLine" runat="server" />
    </div>
    <div class="filter-sep"></div>
    <div class="filter-item">
      <label>Date</label>
      <input type="date" id="txtDate" runat="server" />
    </div>
    <div class="filter-sep"></div>
    <asp:Button ID="btnGet" runat="server" Text="Get Data" CssClass="btn-pill" OnClick="btnGet_Click" OnClientClick="showLoading();" />
  </div>
  <asp:Panel ID="pnlStatus" runat="server" Visible="false">
    <div id="divStatus" runat="server" class="status-banner status-inf-banner">
      <asp:Label ID="lblStatus" runat="server" />
    </div>
  </asp:Panel>
</div>

<asp:Panel ID="pnlWORunning" runat="server" Visible="false">
  <div class="content-card">
    <p class="section-label">Running Work Orders</p>
    <div class="wo-grid">
      <asp:Repeater ID="rptWORunning" runat="server">
        <ItemTemplate>
          <div class="wo-card">
            <div class="wo-card-hdr">
              <div>
                <div class="wo-card-no"><%# Eval("WONumber") %></div>
                <div class="wo-card-part"><%# Eval("PartNumber") %></div>
              </div>
              <span class="status-chip <%# If(Eval("WOState").ToString()="Complete","status-complete","status-ok") %>"><%# Eval("WOState") %></span>
            </div>
            <div class="wo-qty-row">
              <div class="wo-qty-box"><div class="wo-qty-label">Finished</div><div class="wo-qty-value finished"><%# Eval("QtyFinished") %></div></div>
              <div class="wo-qty-box"><div class="wo-qty-label">On Progress</div><div class="wo-qty-value progress"><%# Eval("QtyOnProgress") %></div></div>
              <div class="wo-qty-box"><div class="wo-qty-label">Remaining</div><div class="wo-qty-value remaining"><%# Eval("QtyRemaining") %></div></div>
            </div>
            <div class="progress-track"><div class="progress-fill" style='width:<%# Eval("ProgressPct") %>%'></div></div>
          </div>
        </ItemTemplate>
      </asp:Repeater>
    </div>
  </div>
</asp:Panel>

<asp:Panel ID="pnlFPY" runat="server" Visible="false">
  <div class="content-card">
    <p class="section-label">FPY & Yield per Station — <asp:Label ID="lblLineName" runat="server" /></p>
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
</asp:Panel>

<asp:Panel ID="pnlFailedSN" runat="server" Visible="false">
  <div class="content-card">
    <p class="section-label">Failed Serial Numbers — <asp:Label ID="lblFailedCount" runat="server" /></p>
    <div style="overflow-x:auto">
    <table class="mfg-tbl">
      <thead><tr><th>Serial Number</th><th>Station</th><th>Work Order</th><th>Part Number</th><th>Customer PN</th><th>Cycle Time</th><th>Date Time</th></tr></thead>
      <tbody>
        <asp:Repeater ID="rptFailedSN" runat="server" OnItemCommand="rptFailedSN_ItemCommand">
          <ItemTemplate>
            <tr>
              <td class="mono">
                <asp:LinkButton runat="server" CommandName="Detail"
                  CommandArgument='<%# Eval("SerialNumber") & "|" & Eval("StationNo") %>'
                  CssClass="lnk-mfg" OnClientClick="showLoading();"><%# Eval("SerialNumber") %></asp:LinkButton>
              </td>
              <td><%# Eval("StationDesc") %></td>
              <td class="mono"><%# Eval("WorkOrder") %></td>
              <td><%# Eval("PartNumber") %></td>
              <td><%# Eval("CustomerPartNumber") %></td>
              <td class="mono"><%# Eval("CycleTime") %></td>
              <td class="mono"><%# Eval("BookDateTime") %></td>
            </tr>
          </ItemTemplate>
        </asp:Repeater>
      </tbody>
    </table>
    </div>
  </div>
</asp:Panel>

<asp:Panel ID="pnlDetail" runat="server" Visible="false" CssClass="detail-modal">
  <div class="detail-modal-box">
    <div class="detail-modal-hdr">
      <p class="section-label" style="margin:0">Failure Detail — <asp:Label ID="lblDetailSN" runat="server" CssClass="lnk-mfg" /></p>
      <button type="button" class="detail-modal-close" onclick="closeDetailModal()">&times;</button>
    </div>
    <table class="mfg-tbl">
      <thead><tr><th>#</th><th>Failure Code</th><th>Failure Description</th></tr></thead>
      <tbody>
        <asp:Repeater ID="rptFailDetail" runat="server">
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
</asp:Panel>

<div id="loadingOverlay" class="loading-overlay">
  <div class="loading-spinner"></div>
  <div class="loading-text">Loading data...</div>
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

    function showLoading() {
        var o = document.getElementById('loadingOverlay');
        if (o) o.classList.add('show');
    }
    function closeDetailModal() {
        var m = document.getElementById('<%=pnlDetail.ClientID%>');
        if (m) m.classList.remove('open');
    }
    window.addEventListener('load', function () {
        var m = document.getElementById('<%=pnlDetail.ClientID%>');
    if (m) {
        m.classList.add('open');
        m.addEventListener('click', function (e) { if (e.target === m) closeDetailModal(); });
    }
});
    document.addEventListener('keydown', function (e) {
        if (e.key === 'Escape') closeDetailModal();
    });
</script>

</div>
</div>
</form>
</body>
</html>
