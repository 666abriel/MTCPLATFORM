<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="UploadDaily.aspx.vb" Inherits="WebCRUD.UploadDaily" %>
<!DOCTYPE html>
<html lang="en" id="htmlRoot" data-theme="dark">
<head runat="server">
<script>(function(){var t=localStorage.getItem('mfg-theme')||'dark';document.documentElement.setAttribute('data-theme',t);document.documentElement.style.background=t==='dark'?'#07101f':'#edf1f7';})();</script>
<meta charset="UTF-8"/><meta name="viewport" content="width=device-width,initial-scale=1"/>
<title>Upload Daily — OEE Dashboard</title>
<link rel="preconnect" href="https://fonts.googleapis.com"/>
<link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet"/>

<style>
/* ─── TOKENS ─── */
:root{
  --ff:'Poppins',sans-serif;
  --r:10px;--r-sm:6px;--r-lg:14px;
  --bg0:#07101f;--bg1:#0b1929;--bg2:#0f2033;--bg3:#152840;
  --b1:rgba(0,200,150,.1);--b2:rgba(0,200,150,.22);--b3:rgba(0,200,150,.4);
  --t1:#ddeef8;--t2:#7aa8c8;--t3:#3d647e;--t4:#1e3a50;
  --accent:#00c896;--blue:#0ea5e9;--green:#22c55e;--warn:#f59e0b;--danger:#ef4444;
  --card-bg:rgba(11,25,41,.96);--card-border:rgba(0,200,150,.13);
  --hover:rgba(0,200,150,.07);--shadow:0 6px 28px rgba(0,0,0,.45);--bg-dark-hdr: linear-gradient(135deg,#0b2c1c 0%,#114231 52%,#0a2418 100%);
}
[data-theme="light"]{
  --bg0:#edf1f7;--bg1:#f7fafd;--bg2:#fff;--bg3:#dde8f2;
  --b1:rgba(0,150,110,.08);--b2:rgba(0,150,110,.2);--b3:rgba(0,150,110,.38);
  --t1:#0a1e30;--t2:#2a5070;--t3:#6090b0;--t4:#c0d8ea;
  --accent:#009875;--blue:#0077bb;--green:#16a34a;--warn:#d97706;--danger:#dc2626;
  --card-bg:#fff;--card-border:rgba(0,150,110,.16);
  --hover:rgba(0,150,110,.05);--shadow:0 2px 18px rgba(0,60,40,.09);
}

/* ── LS-HERO ── */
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

/* ─── RESET ─── */
*,*::before,*::after{box-sizing:border-box;margin:0;padding:0;}
html,body{font-family:var(--ff);font-size:13px;background:var(--bg0);color:var(--t1);min-height:100vh;transition:background .3s,color .3s;}
a{text-decoration:none;color:inherit;}
::-webkit-scrollbar{width:4px;height:4px;}
::-webkit-scrollbar-thumb{background:var(--b3);border-radius:4px;}

/* ─── HEADER IFRAME ─── */
.hdr{width:100%;border:none;display:block;height:73px;line-height:0;vertical-align:top;}

/* ─── TOPBAR ─── */
.topbar{display:flex;align-items:center;justify-content:flex-end;
  padding:0 24px;height:48px;background:var(--bg1);border-bottom:1px solid var(--card-border);}
.nav-link{padding:6px 12px;border-radius:var(--r-sm);font-size:12px;font-weight:500;color:var(--t3);transition:all .18s;}
.nav-link:hover{background:var(--hover);color:var(--t1);}
.nav-link.on{background:var(--bg3);color:var(--accent);font-weight:600;}

/* ─── WRAP ─── */
.wrap{max-width:1100px;margin:0 auto;padding:24px 24px 40px;}

/* ─── PAGE HEADER ─── */
.page-hd{margin-bottom:20px;}
.page-hd h1{font-size:20px;font-weight:700;margin-bottom:4px;}
.page-hd p{font-size:12px;color:var(--t2);line-height:1.7;}

/* ─── STATUS BAR ─── */
.status-bar{padding:11px 16px;border-radius:var(--r);font-size:12px;font-weight:500;
  margin-bottom:16px;display:flex;align-items:center;gap:8px;border:1px solid transparent;}
.ok{background:rgba(0,200,150,.1);color:var(--accent);border-color:var(--b2);}
.err{background:rgba(239,68,68,.1);color:var(--danger);border-color:rgba(239,68,68,.25);}
.warn{background:rgba(245,158,11,.1);color:var(--warn);border-color:rgba(245,158,11,.25);}

/* ─── RULES BOX ─── */
.rules-box{background:var(--card-bg);border:1px solid var(--card-border);
  border-radius:var(--r-lg);padding:16px 20px;margin-bottom:22px;}
.rules-box h3{font-size:12px;font-weight:600;margin-bottom:10px;color:var(--t1);}
.rule{display:flex;gap:10px;margin-bottom:7px;font-size:12px;color:var(--t2);line-height:1.5;}
.rule-icon{font-size:14px;flex-shrink:0;margin-top:1px;}
.rule strong{color:var(--t1);}

/* ─── UPLOAD GRID ─── */
.upload-grid{display:grid;grid-template-columns:repeat(3,1fr);gap:16px;margin-bottom:22px;}
@media(max-width:800px){.upload-grid{grid-template-columns:1fr;}}

/* ─── UPLOAD CARD ─── */
.ucard{background:var(--card-bg);border:1px solid var(--card-border);
  border-radius:var(--r-lg);overflow:hidden;transition:border-color .18s;}
.ucard:hover{border-color:var(--b3);}
.uc-top{padding:15px 18px;border-bottom:1px solid var(--card-border);}
.uc-head{display:flex;align-items:center;gap:10px;margin-bottom:2px;}
.uc-badge{width:36px;height:36px;border-radius:var(--r-sm);display:flex;align-items:center;
  justify-content:center;font-size:12px;font-weight:700;flex-shrink:0;}
.spt-b{background:rgba(14,165,233,.15);color:#7dd3fc;}
.ut-b{background:rgba(0,200,150,.15);color:var(--accent);}
.an-b{background:rgba(239,68,68,.15);color:#fca5a5;}
.uc-name{font-size:13px;font-weight:600;color:var(--t1);}
.uc-src{font-size:11px;color:var(--t3);}
.uc-body{padding:14px 18px;}

/* ─── DROP ZONE ─── */
.drop-zone{border:2px dashed var(--b2);border-radius:var(--r);padding:20px;
  text-align:center;cursor:pointer;transition:all .2s;margin-bottom:10px;position:relative;}
.drop-zone:hover,.drop-zone.drag{border-color:var(--accent);background:rgba(0,200,150,.04);}
.dz-icon{font-size:26px;margin-bottom:6px;}
.dz-txt{font-size:12px;color:var(--t2);}
.dz-hint{font-size:10px;color:var(--t3);margin-top:3px;}
.file-chosen{font-size:11px;color:var(--accent);font-weight:500;
  margin-bottom:10px;min-height:18px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;}

/* ─── BUTTONS ─── */
.btn{padding:9px 16px;border-radius:var(--r-sm);font-size:12px;font-weight:600;
  cursor:pointer;border:none;width:100%;font-family:var(--ff);transition:all .18s;}
.btn:hover{opacity:.88;}
.btn:disabled{opacity:.4;cursor:not-allowed;}
.btn-prim{background:var(--accent);color:#fff;}
.btn-prim:hover{background:#00e8ad;opacity:1;}
.btn-blue{background:var(--blue);color:#fff;}
.btn-blue:hover{background:#38bcf4;opacity:1;}
.btn-outline{background:transparent;border:1px solid var(--b2);color:var(--t2);}
.btn-outline:hover{background:var(--hover);color:var(--t1);opacity:1;}

/* ─── CALCULATE SECTION ─── */
.calc-section{background:var(--card-bg);border:1px solid var(--card-border);
  border-radius:var(--r-lg);padding:20px 24px;margin-bottom:22px;}
.calc-section h3{font-size:13px;font-weight:600;color:var(--t1);margin-bottom:4px;}
.calc-section p{font-size:11px;color:var(--t3);margin-bottom:16px;}
.calc-row{display:flex;align-items:flex-end;gap:14px;flex-wrap:wrap;}
.calc-field{display:flex;flex-direction:column;gap:5px;}
.calc-lbl{font-size:10px;font-weight:600;color:var(--t3);text-transform:uppercase;letter-spacing:.5px;}
.inp-date{padding:7px 10px;border:1px solid var(--b2);border-radius:var(--r-sm);
  background:var(--bg2);color:var(--t1);font-size:12px;font-family:var(--ff);
  outline:none;cursor:pointer;width:150px;}
.inp-date:focus{border-color:var(--accent);}
.btn-calc{padding:9px 28px;border-radius:var(--r-sm);font-size:13px;font-weight:600;
  cursor:pointer;border:none;background:linear-gradient(135deg,var(--accent),var(--blue));
  color:#fff;font-family:var(--ff);transition:opacity .18s;white-space:nowrap;}
.btn-calc:hover{opacity:.9;}
.date-arrow{font-size:14px;color:var(--t3);margin-bottom:8px;}

/* ─── MIGRATE SECTION ─── */
.migrate-section{background:var(--card-bg);border:1px solid var(--b1);
  border-radius:var(--r-lg);padding:16px 20px;margin-bottom:22px;
  border-left:3px solid var(--warn);}
.migrate-section h3{font-size:12px;font-weight:600;color:var(--warn);margin-bottom:4px;
  display:flex;align-items:center;gap:6px;}
.migrate-section p{font-size:11px;color:var(--t2);margin-bottom:12px;line-height:1.6;}
.migrate-row{display:flex;align-items:flex-end;gap:12px;flex-wrap:wrap;}
.inp-yr{padding:6px 10px;border:1px solid var(--b2);border-radius:var(--r-sm);
  background:var(--bg2);color:var(--t1);font-size:12px;font-family:var(--ff);
  outline:none;width:90px;}
.inp-yr:focus{border-color:var(--warn);}
.btn-migrate{padding:8px 18px;border-radius:var(--r-sm);font-size:12px;font-weight:600;
  cursor:pointer;border:1px solid rgba(245,158,11,.4);
  background:rgba(245,158,11,.1);color:var(--warn);
  font-family:var(--ff);transition:all .18s;white-space:nowrap;}
.btn-migrate:hover{background:var(--warn);color:#fff;}

/* ─── LOG TABLE ─── */
.log-card{background:var(--card-bg);border:1px solid var(--card-border);
  border-radius:var(--r-lg);overflow:hidden;}
.log-hdr{padding:13px 18px;border-bottom:1px solid var(--card-border);
  font-size:13px;font-weight:600;display:flex;align-items:center;justify-content:space-between;}
.tbl-wrap{overflow-x:auto;max-height:380px;overflow-y:auto;}
table{width:100%;border-collapse:collapse;font-size:12px;}
thead th{position:sticky;top:0;z-index:2;background:var(--bg1);color:var(--t3);
  font-size:10px;font-weight:600;letter-spacing:.3px;text-transform:uppercase;
  padding:8px 12px;border-bottom:1px solid var(--card-border);white-space:nowrap;}
tbody tr{border-bottom:1px solid rgba(0,200,150,.04);transition:background .12s;}
tbody tr:hover{background:var(--hover);}
tbody td{padding:7px 12px;color:var(--t2);}
.td-hi{color:var(--t1)!important;font-weight:500;}
.td-dim{color:var(--t3)!important;font-size:11px;}
.badge{display:inline-block;padding:2px 8px;border-radius:20px;font-size:10.5px;font-weight:600;}
.bg{background:rgba(0,200,150,.14);color:var(--accent);}
.br{background:rgba(239,68,68,.14);color:var(--danger);}

/* ─── LOADING OVERLAY ─── */
#overlay{position:fixed;inset:0;background:rgba(0,0,0,.6);z-index:9999;display:none;pointer-events:all;}
.spinner{border:6px solid rgba(255,255,255,.1);border-top:6px solid var(--accent);border-radius:50%;
  width:52px;height:52px;animation:spin 1s linear infinite;
  position:absolute;top:50%;left:50%;transform:translate(-50%,-50%);}
@keyframes spin{to{transform:translate(-50%,-50%) rotate(360deg)}}
</style>
</head>
<body>
<iframe src="../../Controls/header.aspx" class="hdr" id="hdrF" style="display:none;"></iframe>

<div class="wrap">
<form id="fMain" runat="server" enctype="multipart/form-data">

  <!-- HIDDEN FIELDS FOR DATE INPUTS -->
  <asp:HiddenField ID="hfCalcFrom" runat="server"/>
  <asp:HiddenField ID="hfCalcTo"   runat="server"/>
  <asp:HiddenField ID="hfMigFrom"  runat="server"/>
  <asp:HiddenField ID="hfMigTo"    runat="server"/>

    <!-- LS-HERO -->
<div class="ls-hero">
    <div class="ls-hero-left">
        <div class="ls-hero-tag">Manufacturing · OEE</div>
        <div class="ls-hero-title">Upload <span>Data OEE</span></div>
        <div id="dbgHeroTime">Ready</div>
    </div>
    <div class="breadcrumb-actions">
        <a class="nav-link" href="OEEDailyDash.aspx">Dashboard</a>
        <a class="nav-link on" href="UploadDaily.aspx">Upload</a>
        <a class="nav-link" href="MTMDaily.aspx">MTM</a>
    </div>
</div>

  <asp:Label ID="lblMsg" runat="server" Visible="false"/>

  <!-- REQUIRED COLUMNS REFERENCE -->
  <div class="rules-box">
    <h3>File Format Reference (iTAC export — has header row)</h3>
    <div class="rule"><span class="rule-icon">📗</span><div>
      <strong>SPT (LDS) — header row:</strong>
      ShiftDate · Line Name · Shift · SPT (min) · DT (min) · UT (min) · Good Parts · Bad Parts · Product ID · Product Name · Product Family Name · Node · Production Order · Operators
    </div></div>
    <div class="rule"><span class="rule-icon">📘</span><div>
      <strong>UT (iTAC) — header row, positional mapping:</strong>
      Col 1=Serial no. · Col 4=Station desc. · Col 5=Product ID · Col 6=State ·
      Col 7=Created on · Col 8=Order no. · Col 9=Part no. (ProductName) ·
      Col 10=Station no. · Col 12=Cycle time
      <span style="color:var(--warn)"> — SPT/DT/UT auto-converted from minutes to hours</span>
    </div></div>
    <div class="rule"><span class="rule-icon">📕</span><div>
      <strong>Andon (LDS) — header row, Machine type only:</strong>
      TSDate · ANDON Type · Node Name · Issue · Shift · Period Norm (→ BD_Hours) ·
      Event State · Date Time Act · Date Time Norm · Comment Act · Comment Norm · User Name Norm
    </div></div>
  </div>

  <!-- UPLOAD CARDS -->
  <div class="upload-grid">

    <!-- SPT -->
    <div class="ucard">
      <div class="uc-top">
        <div class="uc-head">
          <div class="uc-badge spt-b">SPT</div>
          <div><div class="uc-name">Scheduled Production Time</div><div class="uc-src">Source: LDS · ShiftDate → TxDate · min → hours</div></div>
        </div>
      </div>
      <div class="uc-body">
        <div class="drop-zone" id="dzSPT" onclick="document.getElementById('<%= fuSPT.ClientID %>').click()">
          <div class="dz-icon">📂</div>
          <div class="dz-txt">Click or drag &amp; drop</div>
          <div class="dz-hint">Excel .xlsx · max 50 MB</div>
          <asp:FileUpload ID="fuSPT" runat="server"
            Style="display:none;position:absolute;width:0;height:0"
            accept=".xlsx" onchange="picked(this,'fnSPT')"/>
        </div>
        <div class="file-chosen" id="fnSPT">No file selected</div>
        <asp:Button ID="btnSPT" runat="server" Text="Upload SPT"
          CssClass="btn btn-prim" OnClick="btnSPT_Click"
          OnClientClick="showOverlay();"/>
      </div>
    </div>

    <!-- UT -->
    <div class="ucard">
      <div class="uc-top">
        <div class="uc-head">
          <div class="uc-badge ut-b">UT</div>
          <div><div class="uc-name">Unit Test — iTAC</div><div class="uc-src">Source: iTAC MES · Created on → TxDate</div></div>
        </div>
      </div>
      <div class="uc-body">
        <div class="drop-zone" id="dzUT" onclick="document.getElementById('<%= fuUT.ClientID %>').click()">
          <div class="dz-icon">📂</div>
          <div class="dz-txt">Click or drag &amp; drop</div>
          <div class="dz-hint">Excel .xlsx · max 50 MB · has header row</div>
          <asp:FileUpload ID="fuUT" runat="server"
            Style="display:none;position:absolute;width:0;height:0"
            accept=".xlsx" onchange="picked(this,'fnUT')"/>
        </div>
        <div class="file-chosen" id="fnUT">No file selected</div>
        <asp:Button ID="btnUT" runat="server" Text="Upload UT"
          CssClass="btn btn-prim" OnClick="btnUT_Click"
          OnClientClick="showOverlay();"/>
      </div>
    </div>

    <!-- ANDON -->
    <div class="ucard">
      <div class="uc-top">
        <div class="uc-head">
          <div class="uc-badge an-b">AN</div>
          <div><div class="uc-name">Andon Downtime</div><div class="uc-src">Source: LDS · TSDate → TxDate · Machine only</div></div>
        </div>
      </div>
      <div class="uc-body">
        <div class="drop-zone" id="dzAN" onclick="document.getElementById('<%= fuAndon.ClientID %>').click()">
          <div class="dz-icon">📂</div>
          <div class="dz-txt">Click or drag &amp; drop</div>
          <div class="dz-hint">Excel .xlsx · max 50 MB</div>
          <asp:FileUpload ID="fuAndon" runat="server"
            Style="display:none;position:absolute;width:0;height:0"
            accept=".xlsx" onchange="picked(this,'fnAN')"/>
        </div>
        <div class="file-chosen" id="fnAN">No file selected</div>
        <asp:Button ID="btnAndon" runat="server" Text="Upload Andon"
          CssClass="btn btn-prim" OnClick="btnAndon_Click"
          OnClientClick="showOverlay();"/>
      </div>
    </div>

  </div><!-- /upload-grid -->

  <!-- CALCULATE OEE -->
  <div class="calc-section">
    <h3>⟳ Calculate OEE for Date Range</h3>
    <p style="display :none">Runs <code style="color:var(--accent)">sp_Daily_CalcOEE</code> for every weekday in the selected range.
       Upload SPT, UT, and Andon files first, then calculate.</p>
    <div class="calc-row">
      <div class="calc-field">
        <span class="calc-lbl">From date</span>
        <input type="date" class="inp-date" id="inpCalcFrom"
          onchange="document.getElementById('<%= hfCalcFrom.ClientID %>').value=this.value"/>
      </div>
      <span class="date-arrow">→</span>
      <div class="calc-field">
        <span class="calc-lbl">To date</span>
        <input type="date" class="inp-date" id="inpCalcTo"
          onchange="document.getElementById('<%= hfCalcTo.ClientID %>').value=this.value"/>
      </div>
      <div class="calc-field">
        <span class="calc-lbl">&nbsp;</span>
        <asp:Button ID="btnCalc" runat="server"
          Text="Calculate OEE"
          CssClass="btn-calc"
          OnClick="btnCalc_Click"
          OnClientClick="syncDates();showOverlay();"/>
      </div>
    </div>
  </div>

  <!-- MIGRATE FROM WEEKLY -->
  <div class="migrate-section" style="display:none;">
    <h3>⚡ Migrate from Weekly Tables</h3>
    <p>Populates <strong>Daily_SPT</strong>, <strong>Daily_Andon</strong>, and <strong>Daily_UT</strong>
       from existing WeeklySPT / WeeklyAndon / tbl_UnitList records using their exact dates
       (ShiftDate, TSDate) and calculates OEE automatically.
       <br>Use this once to bootstrap historical data. Safe to re-run (duplicate guard enabled).</p>
    <div class="migrate-row">
      <div class="calc-field">
        <span class="calc-lbl">Year From</span>
        <input type="number" class="inp-yr" id="inpMigFrom" value="2024" min="2020" max="2030"
          onchange="document.getElementById('<%= hfMigFrom.ClientID %>').value=this.value"/>
      </div>
      <span class="date-arrow">→</span>
      <div class="calc-field">
        <span class="calc-lbl">Year To</span>
        <input type="number" class="inp-yr" id="inpMigTo" min="2020" max="2030"
          onchange="document.getElementById('<%= hfMigTo.ClientID %>').value=this.value"/>
      </div>
      <asp:Button ID="btnMigrate" runat="server"
        Text="Run Migration + Calc OEE"
        CssClass="btn-migrate"
        OnClick="btnMigrate_Click"
        OnClientClick="syncMigYears();if(!confirm('This will migrate all weekly data to daily tables. Continue?'))return false;showOverlay();"/>
    </div>
  </div>

  <!-- UPLOAD LOG -->
  <div class="log-card">
    <div class="log-hdr">
      <span>Upload History</span>
      <span style="font-size:11px;color:var(--t3)">Last 40 uploads</span>
    </div>
    <div class="tbl-wrap">
      <asp:GridView ID="gvLog" runat="server" AutoGenerateColumns="false"
        GridLines="None" EmptyDataText="No uploads yet.">
        <Columns>
          <asp:BoundField DataField="UploadDate"   HeaderText="Date"   DataFormatString="{0:dd/MM/yy HH:mm}"/>
          <asp:BoundField DataField="FileType"     HeaderText="Type"   ItemStyle-CssClass="td-hi"/>
          <asp:BoundField DataField="FileName"     HeaderText="File"/>
          <asp:BoundField DataField="YearNum"      HeaderText="Year"   ItemStyle-CssClass="td-dim"/>
          <asp:BoundField DataField="WeekNum"      HeaderText="WK"     ItemStyle-CssClass="td-dim"/>
          <asp:BoundField DataField="RowsInserted" HeaderText="Rows"   ItemStyle-HorizontalAlign="Right"/>
          <asp:TemplateField HeaderText="Status">
            <ItemTemplate>
              <span class='badge <%# If(Eval("Status").ToString()="Success","bg","br") %>'><%# Eval("Status") %></span>
            </ItemTemplate>
          </asp:TemplateField>
          <asp:BoundField DataField="UploadedBy" HeaderText="By" ItemStyle-CssClass="td-dim"/>
        </Columns>
      </asp:GridView>
    </div>
  </div>

</form>
</div>

<div id="overlay"><div class="spinner"></div></div>

<script>
/* ── INIT ─────────────────────────────────────────────── */
document.addEventListener('DOMContentLoaded', () => {
  restoreTheme();
  initDates();
  initDrop(['dzSPT','fnSPT'], ['dzUT','fnUT'], ['dzAN','fnAN']);
  window.addEventListener('load', () => {
    try {
      document.getElementById('hdrF').contentWindow.postMessage(
        {type:'setHeaderInfo', title:'Upload Daily', icon:'fas fa-upload'}, '*');
    } catch {}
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
    /* ── Hero clock ── */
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

/* ── DATE DEFAULTS ────────────────────────────────────── */
function initDates() {
  const now = new Date();
  const y   = now.getFullYear();
  const pad = n => String(n).padStart(2,'0');
  const iso = d => `${d.getFullYear()}-${pad(d.getMonth()+1)}-${pad(d.getDate())}`;

  const from = `${y}-01-01`;
  const to   = iso(now);

  document.getElementById('inpCalcFrom').value = from;
  document.getElementById('inpCalcTo').value   = to;
  document.getElementById('<%= hfCalcFrom.ClientID %>').value = from;
  document.getElementById('<%= hfCalcTo.ClientID %>').value   = to;

  document.getElementById('inpMigTo').value = y;
  document.getElementById('<%= hfMigTo.ClientID %>').value = y;
  document.getElementById('<%= hfMigFrom.ClientID %>').value =
    document.getElementById('inpMigFrom').value;
}

function syncDates() {
  document.getElementById('<%= hfCalcFrom.ClientID %>').value =
    document.getElementById('inpCalcFrom').value;
  document.getElementById('<%= hfCalcTo.ClientID %>').value =
    document.getElementById('inpCalcTo').value;
}
function syncMigYears() {
  document.getElementById('<%= hfMigFrom.ClientID %>').value =
    document.getElementById('inpMigFrom').value;
  document.getElementById('<%= hfMigTo.ClientID %>').value =
    document.getElementById('inpMigTo').value;
}

/* ── FILE PICK LABEL ─────────────────────────────────── */
function picked(inp, id) {
  const el = document.getElementById(id);
  if (el && inp.files[0]) el.textContent = '📎 ' + inp.files[0].name;
}

/* ── DRAG & DROP ─────────────────────────────────────── */
function initDrop(...pairs) {
  pairs.forEach(([dzId, lblId]) => {
    const dz = document.getElementById(dzId);
    if (!dz) return;
    dz.addEventListener('dragover', e => { e.preventDefault(); dz.classList.add('drag'); });
    dz.addEventListener('dragleave', () => dz.classList.remove('drag'));
    dz.addEventListener('drop', e => {
      e.preventDefault(); dz.classList.remove('drag');
      const inp  = dz.querySelector('input[type=file]');
      const disp = document.getElementById(lblId);
      if (inp && e.dataTransfer.files[0]) {
        const dt = new DataTransfer();
        dt.items.add(e.dataTransfer.files[0]);
        inp.files = dt.files;
        if (disp) disp.textContent = '📎 ' + e.dataTransfer.files[0].name;
      }
    });
  });
}

/* ── LOADING OVERLAY ─────────────────────────────────── */
function showOverlay() { document.getElementById('overlay').style.display = 'block'; }
function hideOverlay() { document.getElementById('overlay').style.display = 'none'; }

/* ── THEME ENGINE ────────────────────────────────────── */
function restoreTheme() { applyTheme(localStorage.getItem('mfg-theme') || 'dark'); }
function applyTheme(t) {
  document.documentElement.setAttribute('data-theme', t);
  document.documentElement.style.background = t==='dark' ? '#07101f' : '#edf1f7';
  localStorage.setItem('mfg-theme', t);
}
try { const bc=new BroadcastChannel('mfg-theme-channel'); bc.onmessage=e=>{if(e.data?.theme)applyTheme(e.data.theme);}; } catch{}
window.addEventListener('message', e=>{ if(e.data?.type==='themeChange') applyTheme(e.data.theme); });
window.addEventListener('storage', e=>{ if(e.key==='mfg-theme'&&e.newValue) applyTheme(e.newValue); });
</script>
</body>
</html>
