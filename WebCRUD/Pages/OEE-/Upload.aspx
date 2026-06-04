<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="Upload.aspx.vb" Inherits="WebCRUD.Upload" %>

<!DOCTYPE html>
<html lang="en">
<head runat="server">
    <script>
        (function () {
            var t = localStorage.getItem('mfg-theme') || 'dark';
            document.documentElement.setAttribute('data-theme', t);
            document.documentElement.style.background = t === 'dark' ? '#080c14' : '#f0f4f8';
        })();
    </script>

<meta charset="UTF-8"/><meta name="viewport" content="width=device-width,initial-scale=1.0"/>
<title>Upload — DRIVE Dashboard</title>
<link rel="preconnect" href="https://fonts.googleapis.com"/>
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet"/>
<style>
:root{--accent:#6366f1;--green:#10b981;--rose:#f43f5e;--amber:#f59e0b;--ff:'Inter',system-ui,sans-serif;--r-sm:8px;--r-md:12px;--r-lg:16px}
[data-theme="dark"]{--bg:#080c14;--s:#111827;--s2:#1e293b;--b:rgba(255,255,255,.07);--b2:rgba(255,255,255,.12);--t1:#f1f5f9;--t2:#94a3b8;--t3:#475569}
[data-theme="light"]{--bg:#f0f4f8;--s:#ffffff;--s2:#f8fafc;--b:rgba(0,0,0,.07);--b2:rgba(0,0,0,.12);--t1:#0f172a;--t2:#475569;--t3:#94a3b8}
*,*::before,*::after{box-sizing:border-box;margin:0;padding:0}
body{font-family:var(--ff);font-size:13px;background:var(--bg);color:var(--t1);min-height:100vh;transition:background .2s,color .2s}
.topbar{position:sticky;top:0;z-index:100;height:56px;display:flex;align-items:center;justify-content:space-between;padding:0 24px;background:var(--s);border-bottom:1px solid var(--b)}
.tb-logo{width:36px;height:36px;border-radius:10px;background:linear-gradient(135deg,#6366f1,#8b5cf6);display:flex;align-items:center;justify-content:center;font-weight:700;color:#fff;font-size:14px}
.tb-brand{display:flex;align-items:center;gap:12px}
.tb-title{font-size:15px;font-weight:600}
.tb-sub{font-size:11px;color:var(--t3)}
.tb-right{display:flex;align-items:center;gap:8px}
.tb-nav{display:flex;gap:2px}
.tb-nav a{padding:6px 14px;border-radius:var(--r-sm);font-size:12px;font-weight:500;color:var(--t2);text-decoration:none;transition:all .15s}
.tb-nav a:hover{background:var(--s2);color:var(--t1)}
.tb-nav a.on{background:var(--accent);color:#fff}
.btn-icon{width:34px;height:34px;border-radius:var(--r-sm);border:1px solid var(--b2);background:transparent;color:var(--t2);cursor:pointer;display:flex;align-items:center;justify-content:center;font-size:15px;transition:all .15s}
.btn-icon:hover{background:var(--s2);color:var(--t1)}
.wrap{max-width:1100px;margin:0 auto;padding:28px 24px}
.page-hd{margin-bottom:24px}
.page-hd h1{font-size:20px;font-weight:700;margin-bottom:4px}
.page-hd p{font-size:12px;color:var(--t2);line-height:1.6}

/* WEEK BAR */
.week-bar{display:flex;align-items:center;margin-right:12px;flex-wrap:wrap;padding:18px 16px;background:var(--s);border:1px solid var(--b);border-radius:var(--r-md);gap:12px}
.wlabel{font-size:10px;font-weight:600;color:var(--t3);text-transform:uppercase;letter-spacing:.5px}
.week-bar select{padding:6px 10px;border:1px solid var(--b2);border-radius:var(--r-sm);background:var(--s2);color:var(--t1);font-size:12px;font-family:var(--ff);cursor:pointer;outline:none}

/* RULES */
.rules-box{background:var(--s);border:1px solid var(--b);border-radius:var(--r-md);padding:16px 20px;margin-bottom:22px}
.rules-box h3{font-size:12px;font-weight:600;margin-bottom:10px;color:var(--t1)}
.rule{display:flex;gap:10px;margin-bottom:7px;font-size:12px;color:var(--t2);line-height:1.5}
.rule-icon{font-size:14px;flex-shrink:0;margin-top:1px}
.rule strong{color:var(--t1)}

/* UPLOAD GRID */
.upload-grid{display:grid;grid-template-columns:repeat(3,1fr);gap:16px;margin-bottom:22px}
@media(max-width:800px){.upload-grid{grid-template-columns:1fr}}
.upload-card{background:var(--s);border:1px solid var(--b);border-radius:var(--r-lg);overflow:hidden;transition:border-color .15s}
.upload-card:hover{border-color:var(--b2)}
.uc-top{padding:16px 18px;border-bottom:1px solid var(--b)}
.uc-head{display:flex;align-items:center;gap:10px;margin-bottom:2px}
.uc-icon{width:36px;height:36px;border-radius:var(--r-sm);display:flex;align-items:center;justify-content:center;font-size:14px;font-weight:700;flex-shrink:0}
.spt-icon{background:rgba(99,102,241,.15);color:#818cf8}
.ut-icon{background:rgba(16,185,129,.15);color:#34d399}
.an-icon{background:rgba(244,63,94,.15);color:#fb7185}
.uc-name{font-size:13px;font-weight:600}
.uc-src{font-size:11px;color:var(--t3)}
.uc-body{padding:14px 18px}
.drop-zone{border:2px dashed var(--b2);border-radius:var(--r-md);padding:20px;text-align:center;cursor:pointer;transition:all .2s;margin-bottom:12px;position:relative}
.drop-zone:hover,.drop-zone.drag{border-color:var(--accent);background:rgba(99,102,241,.05)}
.dz-icon{font-size:26px;margin-bottom:6px}
.dz-txt{font-size:12px;color:var(--t2)}
.dz-hint{font-size:10px;color:var(--t3);margin-top:3px}
.file-chosen{font-size:11px;color:var(--accent);font-weight:500;margin-bottom:10px;min-height:18px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
.btn{padding:9px 16px;border-radius:var(--r-sm);font-size:12px;font-weight:600;cursor:pointer;border:none;width:100%;font-family:var(--ff);transition:opacity .15s}
.btn:hover{opacity:.88}
.btn:disabled{opacity:.4;cursor:not-allowed}
.btn-primary{background:var(--accent);color:#fff}
.btn-success{background:#059669;color:#fff}

/* STATUS BAR */
.status-bar{padding:11px 16px;border-radius:var(--r-md);font-size:12px;font-weight:500;margin-bottom:16px;display:flex;align-items:center;gap:8px;border:1px solid transparent}
.ok{background:rgba(16,185,129,.1);color:#34d399;border-color:rgba(16,185,129,.2)}
.err{background:rgba(244,63,94,.1);color:#fb7185;border-color:rgba(244,63,94,.2)}
.warn{background:rgba(245,158,11,.1);color:#fbbf24;border-color:rgba(245,158,11,.2)}

/* CALC BUTTON */
.calc-wrap{display:flex;justify-content:center;margin-bottom:28px}
.btn-calc{padding:11px 32px;border-radius:var(--r-md);font-size:13px;font-weight:600;cursor:pointer;border:none;background:linear-gradient(135deg,var(--accent),#8b5cf6);color:#fff;font-family:var(--ff);transition:opacity .15s;min-width:260px}
.btn-calc:hover{opacity:.9}

/* LOG TABLE */
.log-card{background:var(--s);border:1px solid var(--b);border-radius:var(--r-lg);overflow:hidden}
.log-header{padding:12px 18px;border-bottom:1px solid var(--b);font-size:13px;font-weight:600}
table{width:100%;border-collapse:collapse;font-size:12px}
thead th{background:var(--s2);padding:8px 12px;text-align:left;font-size:10px;font-weight:600;color:var(--t3);text-transform:uppercase;letter-spacing:.4px;border-bottom:1px solid var(--b);white-space:nowrap}
tbody tr{border-bottom:1px solid var(--b);transition:background .1s}
tbody tr:hover{background:var(--s2)}
tbody td{padding:8px 12px;color:var(--t2)}
.badge{display:inline-block;padding:2px 8px;border-radius:6px;font-size:10px;font-weight:600}
.bg{background:rgba(16,185,129,.15);color:#34d399}
.br{background:rgba(244,63,94,.15);color:#fb7185}
.dim{color:var(--t3)}

.header-frame {width: 100%; border: none; display: block; margin: 0; padding: 0; vertical-align: top; line-height: 0; height: 75px;}

/* SPINNER */
#loadingOverlay {
    position: fixed;
    top: 0;
    left: 0;
    width: 100%;
    height: 100%;
    background: rgba(0,0,0,0.6);
    z-index: 9999;
    display: none;
    pointer-events: all;
}
.loader {
    border: 8px solid #f3f3f3;
    border-top: 8px solid #3498db;
    border-radius: 50%;
    width: 60px;
    height: 60px;
    animation: spin 1s linear infinite;
    position: absolute;
    top: 50%;
    left: 50%;
    transform: translate(-50%, -50%);
}

@keyframes spin {
    0% { transform: translate(-50%, -50%) rotate(0deg); }
    100% { transform: translate(-50%, -50%) rotate(360deg); }
}
</style>
</head>
<body>
    <iframe src="../../Controls/header.aspx" class="header-frame" id="headerFrame"></iframe>
<div class="topbar">
  <div class="tb-brand">

  </div>
  <div class="tb-right">
    <nav class="tb-nav">
      <a href="Dashboard.aspx">Dashboard</a>
      <a href="Upload.aspx" class="on">Upload</a>
      <a href="MTM.aspx">MTM</a>
    </nav>
  </div>
</div>

<div class="wrap">
<form id="frmUpload" runat="server" enctype="multipart/form-data">

  <div class="page-hd">
    <h1>Weekly Data Upload</h1>
    <p>Upload SPT (LDS), UT (iTAC), and Andon (LDS) files every week.<br></p>
  </div>

  <asp:Label ID="lblMsg" runat="server" Visible="false"/>

  <!-- RULES -->
  <div class="rules-box">
    <h3>Required Column Headers (case-insensitive)</h3>
    <div class="rule"><span class="rule-icon">📗</span><div><strong>SPT (LDS):</strong> Year · Month · Weeknum · Shift · Line Name · SPT · DT · UT · Good Parts · Bad Parts</div></div>
    <div class="rule"><span class="rule-icon">📘</span><div><strong>UT (iTAC):</strong> Year · Month · Week · Station desc. · State (Pass/Fail) · Serial no. · Product ID<br></div></div>
    <div class="rule"><span class="rule-icon">📕</span><div><strong>Andon:</strong> Year · Month · Week · Node Name · Issue · BD · Shift · TSDate · Comment Act</div></div>
  </div>

  <!-- UPLOAD CARDS -->
  <div class="upload-grid">

    <!-- SPT -->
    <div class="upload-card">
      <div class="uc-top">
        <div class="uc-head"><div class="uc-icon spt-icon">SPT</div><div><div class="uc-name">Scheduled Production Time</div><div class="uc-src">Source: LDS system</div></div></div>
      </div>
      <div class="uc-body">
        <div class="drop-zone" id="dzSPT" onclick="document.getElementById('<%= fuSPT.ClientID %>').click()">
          <div class="dz-icon">📂</div>
          <div class="dz-txt">Click or drag &amp; drop</div>
          <div class="dz-hint">Excel .xlsx · max 50MB</div>
          <asp:FileUpload ID="fuSPT" runat="server" Style="display:none;position:absolute;width:0;height:0" accept=".xlsx" onchange="picked(this,'fnSPT')"/>
        </div>
        <div class="file-chosen" id="fnSPT">No file selected</div>
        <asp:Button ID="btnSPT" runat="server" Text="Upload SPT" CssClass="btn btn-primary" OnClick="btnSPT_Click" OnClientClick="showLoading();"/>
      </div>
    </div>

    <!-- UT -->
    <div class="upload-card">
      <div class="uc-top">
        <div class="uc-head"><div class="uc-icon ut-icon">UT</div><div><div class="uc-name">Unit Test — iTAC</div><div class="uc-src">Source: iTAC MES</div></div></div>
      </div>
      <div class="uc-body">
        <div class="drop-zone" id="dzUT" onclick="document.getElementById('<%= fuUT.ClientID %>').click()">
          <div class="dz-icon">📂</div>
          <div class="dz-txt">Click or drag &amp; drop</div>
          <div class="dz-hint">Excel .xlsx · max 50MB</div>
          <asp:FileUpload ID="fuUT" runat="server" Style="display:none;position:absolute;width:0;height:0" accept=".xlsx" onchange="picked(this,'fnUT')"/>
        </div>
        <div class="file-chosen" id="fnUT">No file selected</div>
        <asp:Button ID="btnUT" runat="server" Text="Upload UT" CssClass="btn btn-primary" OnClick="btnUT_Click" OnClientClick="showLoading();"/>
      </div>
    </div>

    <!-- ANDON -->
    <div class="upload-card">
      <div class="uc-top">
        <div class="uc-head"><div class="uc-icon an-icon">AN</div><div><div class="uc-name">Andon Downtime</div><div class="uc-src">Source: LDS system</div></div></div>
      </div>
      <div class="uc-body">
        <div class="drop-zone" id="dzAndon" onclick="document.getElementById('<%= fuAndon.ClientID %>').click()">
          <div class="dz-icon">📂</div>
          <div class="dz-txt">Click or drag &amp; drop</div>
          <div class="dz-hint">Excel .xlsx · max 50MB</div>
          <asp:FileUpload ID="fuAndon" runat="server" Style="display:none;position:absolute;width:0;height:0" accept=".xlsx" onchange="picked(this,'fnAndon')"/>
        </div>
        <div class="file-chosen" id="fnAndon">No file selected</div>
        <asp:Button ID="btnAndon" runat="server" Text="Upload Andon" CssClass="btn btn-primary" OnClick="btnAndon_Click" OnClientClick="showLoading();"/>
      </div>
    </div>

  </div>

  <!-- CALCULATE -->
  <div class="calc-wrap">
        <!-- WEEK SELECTOR -->
      <div class="week-bar">
        <span class="wlabel">Year</span>
        <asp:DropDownList ID="ddlYear" runat="server"/>
        <span class="wlabel">Week</span>
        <asp:DropDownList ID="ddlWeek" runat="server"/>
        <span style="font-size:11px;color:var(--t2);margin-left:4px">All uploaded files will be tagged to the selected year and week.</span>
      </div>

    <asp:Button ID="btnCalc" runat="server" Text="⟳  Calculate OEE for Selected Week"
      CssClass="btn-calc" OnClick="btnCalc_Click" OnClientClick="showLoading();"/>
  </div>

  <!-- LOG -->
  <div class="log-card">
    <div class="log-header">Upload History</div>
    <asp:GridView ID="gvLog" runat="server" AutoGenerateColumns="false" GridLines="None"
      EmptyDataText="No uploads yet.">
      <Columns>
        <asp:BoundField DataField="UploadDate"   HeaderText="Date"   DataFormatString="{0:dd/MM/yy HH:mm}"/>
        <asp:BoundField DataField="FileType"     HeaderText="Type"/>
        <asp:BoundField DataField="FileName"     HeaderText="File"/>
        <asp:BoundField DataField="YearNum"      HeaderText="Year"/>
        <asp:BoundField DataField="WeekNum"      HeaderText="WK"/>
        <asp:BoundField DataField="RowsInserted" HeaderText="Rows"/>
        <asp:TemplateField HeaderText="Status">
          <ItemTemplate>
            <span class='badge <%# If(Eval("Status").ToString()="Success","bg","br") %>'><%# Eval("Status") %></span>
          </ItemTemplate>
        </asp:TemplateField>
        <asp:BoundField DataField="UploadedBy" HeaderText="User"/>
      </Columns>
    </asp:GridView>
  </div>

    <!-- SPINNER -->
    <div id="loadingOverlay">
        <div class="loader"></div>
    </div>

</form>
</div>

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
    // ─── THEME ENGINE — driven by sidebar BroadcastChannel ───────────────
    var THEME_KEY    = 'mfg-theme';
    var CHANNEL_NAME = 'mfg-theme-channel';
    var dark = localStorage.getItem(THEME_KEY) !== 'light';

    function applyTheme(t) {
        dark = (t === 'dark');
        document.body.setAttribute('data-theme', t);
        document.documentElement.setAttribute('data-theme', t);
        document.documentElement.style.background = dark ? '#080c14' : '#f0f4f8';
        localStorage.setItem(THEME_KEY, t);
        if (typeof rebuildCharts === 'function') rebuildCharts();
    }

    // Init from localStorage
    applyTheme(localStorage.getItem(THEME_KEY) || 'dark');

    // BroadcastChannel — instant from sidebar
    try {
        var _dashBc = new BroadcastChannel(CHANNEL_NAME);
        _dashBc.onmessage = function(e) { if (e.data && e.data.theme) applyTheme(e.data.theme); };
    } catch(err) {}

    // postMessage fallback
    window.addEventListener('message', function(e) {
        if (e.data && e.data.type === 'themeChange') applyTheme(e.data.theme);
    });

    // localStorage cross-tab
    window.addEventListener('storage', function(e) {
        if (e.key === THEME_KEY && e.newValue) applyTheme(e.newValue);
    });

function picked(inp,id){
  const el=document.getElementById(id);
  if(el&&inp.files[0]) el.textContent='📎 '+inp.files[0].name;
}

// Drag & drop
['dzSPT','dzUT','dzAndon'].forEach(id=>{
  const z=document.getElementById(id); if(!z)return;
  z.addEventListener('dragover',e=>{e.preventDefault();z.classList.add('drag');});
  z.addEventListener('dragleave',()=>z.classList.remove('drag'));
  z.addEventListener('drop',e=>{
    e.preventDefault(); z.classList.remove('drag');
    const inp=z.querySelector('input[type=file]');
    const disp=z.parentElement.querySelector('.file-chosen');
    if(inp&&e.dataTransfer.files[0]){
      const dt=new DataTransfer(); dt.items.add(e.dataTransfer.files[0]); inp.files=dt.files;
      if(disp) disp.textContent='📎 '+e.dataTransfer.files[0].name;
    }
  });
});
</script>

<!-- SPINNER -->
<script>
    function showLoading() {
        document.getElementById('loadingOverlay').style.display = 'block';
    }
    function hideLoading() {
        document.getElementById('loadingOverlay').style.display = 'none';
    }

    // AUTO SHOW/HIDE for UpdatePanel postbacks
    Sys.WebForms.PageRequestManager.getInstance().add_beginRequest(function () {
        showLoading();
    });
    Sys.WebForms.PageRequestManager.getInstance().add_endRequest(function () {
        hideLoading();
    });
</script>
</body>
</html>
