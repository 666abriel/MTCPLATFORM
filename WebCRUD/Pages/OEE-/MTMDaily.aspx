<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="MTMDaily.aspx.vb" Inherits="WebCRUD.MTMDaily" %>
<!DOCTYPE html>
<html lang="en" id="htmlRoot" data-theme="dark">
<head runat="server">
<script>(function () { var t = localStorage.getItem('mfg-theme') || 'dark'; document.documentElement.setAttribute('data-theme', t); document.documentElement.style.background = t === 'dark' ? '#07101f' : '#edf1f7'; })();</script>
<meta charset="UTF-8"/><meta name="viewport" content="width=device-width,initial-scale=1"/>
<title>MTM Master — OEE Dashboard</title>
<link rel="preconnect" href="https://fonts.googleapis.com"/>
<link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet"/>

<style>
:root{--ff:'Poppins',sans-serif;--r:10px;--r-sm:6px;--r-lg:14px;--bg0:#07101f;--bg1:#0b1929;--bg2:#0f2033;--bg3:#152840;--b1:rgba(0,200,150,.1);--b2:rgba(0,200,150,.22);--b3:rgba(0,200,150,.4);--t1:#ddeef8;--t2:#7aa8c8;--t3:#3d647e;--t4:#1e3a50;--accent:#00c896;--blue:#0ea5e9;--green:#22c55e;--warn:#f59e0b;--danger:#ef4444;--card-bg:rgba(11,25,41,.96);--card-border:rgba(0,200,150,.13);--hover:rgba(0,200,150,.07);--shadow:0 6px 28px rgba(0,0,0,.45);--bg-dark-hdr: linear-gradient(135deg,#0b2c1c 0%,#114231 52%,#0a2418 100%);}
[data-theme="light"]{--bg0:#edf1f7;--bg1:#f7fafd;--bg2:#fff;--bg3:#dde8f2;--b1:rgba(0,150,110,.08);--b2:rgba(0,150,110,.2);--b3:rgba(0,150,110,.38);--t1:#0a1e30;--t2:#2a5070;--t3:#6090b0;--t4:#c0d8ea;--accent:#009875;--blue:#0077bb;--green:#16a34a;--warn:#d97706;--danger:#dc2626;--card-bg:#fff;--card-border:rgba(0,150,110,.16);--hover:rgba(0,150,110,.05);--shadow:0 2px 18px rgba(0,60,40,.09);}
*,*::before,*::after{box-sizing:border-box;margin:0;padding:0;}
html,body{font-family:var(--ff);font-size:13px;background:var(--bg0);color:var(--t1);min-height:100vh;transition:background .3s,color .3s;}
a{text-decoration:none;color:inherit;}
::-webkit-scrollbar{width:4px;height:4px;}
::-webkit-scrollbar-thumb{background:var(--b3);border-radius:4px;}
.hdr{width:100%;border:none;display:block;height:73px;line-height:0;vertical-align:top;}
.topbar{display:flex;align-items:center;justify-content:space-between;padding:0 24px;height:48px;background:var(--bg1);border-bottom:1px solid var(--card-border);}
.tb-hd{font-size:14px;font-weight:600;color:var(--t1);}
.nav-link{padding:6px 12px;border-radius:var(--r-sm);font-size:12px;font-weight:500;color:var(--t3);transition:all .18s;}
.nav-link:hover{background:var(--hover);color:var(--t1);}
.nav-link.on{background:var(--bg3);color:var(--accent);font-weight:600;}
.wrap{max-width:1400px;margin:0 auto;padding:22px 24px 40px;}
.page-hd{display:flex;align-items:flex-start;justify-content:space-between;flex-wrap:wrap;gap:12px;margin-bottom:18px;}
.page-hd h1{font-size:18px;font-weight:700;}
.page-hd p{font-size:12px;color:var(--t2);margin-top:2px;line-height:1.6;}
.status-bar{padding:10px 16px;border-radius:var(--r);font-size:12px;font-weight:500;margin-bottom:14px;display:flex;align-items:center;gap:8px;border:1px solid transparent;}
.ok{background:rgba(0,200,150,.1);color:var(--accent);border-color:var(--b2);}
.err{background:rgba(239,68,68,.1);color:var(--danger);border-color:rgba(239,68,68,.25);}
.card{background:var(--card-bg);border:1px solid var(--card-border);border-radius:var(--r-lg);overflow:hidden;margin-bottom:16px;}
.card-header{padding:13px 18px;border-bottom:1px solid var(--card-border);display:flex;align-items:center;justify-content:space-between;flex-wrap:wrap;gap:8px;}
.card-title{font-size:13px;font-weight:600;}
.upload-section{background:var(--card-bg);border:1px solid var(--card-border);border-radius:var(--r-lg);padding:18px 20px;margin-bottom:16px;}
.upload-section h3{font-size:13px;font-weight:600;margin-bottom:4px;}
.upload-section .hint{font-size:11px;color:var(--t2);margin-bottom:12px;padding:9px 12px;background:var(--bg1);border-radius:var(--r-sm);line-height:1.6;}
.upload-section .hint strong{color:var(--t1);}
.upload-row{display:flex;gap:12px;align-items:flex-start;flex-wrap:wrap;}
.drop-zone{border:2px dashed var(--b2);border-radius:var(--r);padding:18px;text-align:center;cursor:pointer;transition:all .2s;position:relative;flex:1;min-width:200px;}
.drop-zone:hover,.drop-zone.drag{border-color:var(--accent);background:rgba(0,200,150,.04);}
.dz-icon{font-size:24px;margin-bottom:5px;}
.dz-txt{font-size:12px;color:var(--t2);}
.dz-hint{font-size:10px;color:var(--t3);margin-top:2px;}
.file-chosen{font-size:11px;color:var(--accent);font-weight:500;margin-top:7px;min-height:18px;}
.upload-btns{display:flex;flex-direction:column;gap:8px;padding-top:4px;}
.missing-panel{background:rgba(239,68,68,.06);border:1px solid rgba(239,68,68,.22);border-left:3px solid var(--danger);border-radius:var(--r-lg);overflow:hidden;margin-bottom:16px;}
.mp-header{padding:12px 18px;display:flex;align-items:center;justify-content:space-between;cursor:pointer;user-select:none;border-bottom:1px solid rgba(239,68,68,.15);}
.mp-header:hover{background:rgba(239,68,68,.05);}
.mp-title{display:flex;align-items:center;gap:10px;font-size:13px;font-weight:600;color:#fca5a5;}
.mp-badge{background:rgba(239,68,68,.18);color:var(--danger);padding:2px 9px;border-radius:12px;font-size:11px;font-weight:700;}
.mp-body{padding:0;}
.mp-tbl-wrap{max-height:340px;overflow-y:auto;}
.mp-tbl{width:100%;border-collapse:collapse;font-size:12px;}
.mp-tbl thead th{position:sticky;top:0;z-index:2;background:rgba(239,68,68,.1);color:#fca5a5;font-size:10px;font-weight:600;padding:8px 14px;text-transform:uppercase;letter-spacing:.3px;border-bottom:1px solid rgba(239,68,68,.18);white-space:nowrap;}
.mp-tbl thead th.r{text-align:right;}
.mp-tbl tbody td{padding:8px 14px;border-bottom:1px solid var(--card-border);color:var(--t2);}
.mp-tbl tbody tr:hover{background:rgba(239,68,68,.04);}
.mp-tbl tbody td.st{color:var(--t1);font-weight:500;}
.mp-tbl tbody td.ref{font-family:'Courier New',monospace;color:var(--warn);}
.mp-tbl tbody td.r{text-align:right;}
.mp-tbl tbody td.dim{color:var(--t3);}
.mp-footer{padding:9px 14px;display:flex;align-items:center;justify-content:space-between;border-top:1px solid rgba(239,68,68,.12);background:rgba(239,68,68,.03);}
.mp-hint{font-size:11px;color:var(--danger);opacity:.8;}
.btn-csv{padding:4px 12px;border-radius:6px;border:1px solid rgba(239,68,68,.35);background:transparent;color:var(--danger);font-size:11px;font-weight:600;cursor:pointer;font-family:var(--ff);transition:all .15s;}
.btn-csv:hover{background:rgba(239,68,68,.14);}
.chevron{transition:transform .2s;font-size:12px;color:var(--t3);}
.chevron.open{transform:rotate(180deg);}
.filter-bar{display:flex;align-items:center;gap:8px;flex-wrap:wrap;padding:12px 18px;border-bottom:1px solid var(--card-border);}
.fsel{padding:6px 10px;border-radius:var(--r-sm);border:1px solid var(--b2);background:var(--bg2);color:var(--t1);font-size:12px;font-family:var(--ff);cursor:pointer;outline:none;min-width:130px;}
.fsel:focus{border-color:var(--accent);}
.finput{padding:6px 10px;border-radius:var(--r-sm);border:1px solid var(--b2);background:var(--bg2);color:var(--t1);font-size:12px;font-family:var(--ff);outline:none;width:190px;}
.finput:focus{border-color:var(--accent);}
.flbl{font-size:10px;font-weight:600;color:var(--t3);text-transform:uppercase;letter-spacing:.5px;white-space:nowrap;}
.ml-auto{margin-left:auto;}
.stat-pill{padding:3px 10px;border-radius:20px;font-size:11px;font-weight:600;background:rgba(0,200,150,.12);color:var(--accent);}
.btn{padding:7px 14px;border-radius:var(--r-sm);font-size:12px;font-weight:600;cursor:pointer;border:none;font-family:var(--ff);transition:all .18s;white-space:nowrap;}
.btn:hover{opacity:.86;}
.btn-prim{background:var(--accent);color:#fff;}
.btn-danger{background:var(--danger);color:#fff;}
.btn-outline{background:transparent;border:1px solid var(--b2);color:var(--t2);}
.btn-outline:hover{background:var(--hover);color:var(--t1);opacity:1;}
.btn-sm{padding:4px 10px;font-size:11px;}
.tbl-wrap{overflow-x:auto;max-height:540px;overflow-y:auto;}
table{width:100%;border-collapse:collapse;font-size:12px;}
thead th{position:sticky;top:0;z-index:2;background:var(--bg1);color:var(--t3);font-size:10px;font-weight:600;letter-spacing:.3px;text-transform:uppercase;padding:9px 12px;border-bottom:1px solid var(--card-border);white-space:nowrap;}
thead th.r,tbody td.r{text-align:right;}
tbody tr{border-bottom:1px solid rgba(0,200,150,.04);transition:background .12s;}
tbody tr:hover{background:var(--hover);}
tbody td{padding:8px 12px;color:var(--t2);vertical-align:middle;}
tbody td.hi{color:var(--t1);font-weight:500;}
tbody td.mono{font-family:'Courier New',monospace;color:var(--accent);font-weight:600;}
tbody td.dim{color:var(--t3);font-size:11px;}
.badge{display:inline-block;padding:2px 8px;border-radius:20px;font-size:10.5px;font-weight:600;}
.bg{background:rgba(0,200,150,.14);color:var(--accent);}
.br{background:rgba(239,68,68,.14);color:var(--danger);}
.modal-overlay{display:none;position:fixed;inset:0;background:rgba(0,0,0,.65);z-index:500;align-items:center;justify-content:center;}
.modal-overlay.show{display:flex;}
.modal{background:var(--bg1);border:1px solid var(--card-border);border-radius:var(--r-lg);padding:24px;width:500px;max-width:96vw;box-shadow:var(--shadow);}
.modal h3{font-size:15px;font-weight:600;margin-bottom:18px;color:var(--t1);}
.frow{display:grid;grid-template-columns:1fr 1fr;gap:12px;margin-bottom:12px;}
.frow.full{grid-template-columns:1fr;}
.fg label{display:block;font-size:10px;font-weight:600;color:var(--t3);text-transform:uppercase;letter-spacing:.5px;margin-bottom:5px;}
.fg input,.fg select{width:100%;padding:7px 10px;border-radius:var(--r-sm);border:1px solid var(--b2);background:var(--bg2);color:var(--t1);font-size:12px;font-family:var(--ff);outline:none;transition:border .18s;}
.fg input:focus,.fg select:focus{border-color:var(--accent);}
.fg input[readonly]{opacity:.6;}
.modal-footer{display:flex;justify-content:flex-end;gap:8px;margin-top:18px;padding-top:14px;border-top:1px solid var(--card-border);}
#overlay{position:fixed;inset:0;background:rgba(0,0,0,.6);z-index:9999;display:none;}
.spinner{border:6px solid rgba(255,255,255,.1);border-top:6px solid var(--accent);border-radius:50%;width:52px;height:52px;animation:spin 1s linear infinite;position:absolute;top:50%;left:50%;transform:translate(-50%,-50%);}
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
@keyframes spin{to{transform:translate(-50%,-50%) rotate(360deg)}}
</style>
</head>
<body>
<iframe src="../../Controls/header.aspx" class="hdr" id="hdrF" style="display:none;"></iframe>

<div class="wrap">
    <!-- LS-HERO -->
<div class="ls-hero">
    <div class="ls-hero-left">
        <div class="ls-hero-tag">Manufacturing · OEE</div>
        <div class="ls-hero-title">MTM <span>Data</span></div>
        <div id="dbgHeroTime">Ready</div>
    </div>
    <div class="breadcrumb-actions">
        <a class="nav-link" href="OEEAutoSync.aspx">Dashboard</a>
        <a class="nav-link" style="display:none" href="UploadDaily.aspx">Upload</a>
        <a class="nav-link on" href="MTMDaily.aspx">MTM</a>
    </div>
</div>
<form id="fMTM" runat="server" enctype="multipart/form-data">

  <asp:Label ID="lblMsg" runat="server" Visible="false"/>

  <!-- MISSING DMH PANEL -->
  <asp:Panel ID="pnlMissing" runat="server" Visible="false">
  <div class="missing-panel">
    <div class="mp-header" onclick="toggleMissing(this)">
      <div class="mp-title">
        <span>⚠️</span>
        <span>Missing DMH — Daily_UT / WeeklyUT rows without DMH</span>
        <span class="mp-badge">
          <asp:Label ID="lblMissingCount" runat="server" Text="0"/> product ref(s)
        </span>
      </div>
      <span class="chevron open" id="mpChev">▼</span>
    </div>
    <div id="mpBody" class="mp-body">
      <div class="mp-tbl-wrap">
        <table class="mp-tbl" id="tblMissing">
          <thead><tr>
            <th>#</th><th>Station</th><th>Product Ref</th>
            <th class="r">Rows</th><th class="r">Year</th><th class="r">WK</th>
          </tr></thead>
          <asp:Repeater ID="rptMissing" runat="server">
            <HeaderTemplate><tbody></HeaderTemplate>
            <ItemTemplate>
              <tr>
                <td class="dim"><%# Container.ItemIndex + 1 %></td>
                <td class="st"><%# Eval("StationDesc") %></td>
                <td class="ref"><%# Eval("ProductID") %></td>
                <td class="r"><%# Eval("TotalRows") %></td>
                <td class="r dim"><%# Eval("YearNum") %></td>
                <td class="r dim"><%# Eval("WeekNum") %></td>
              </tr>
            </ItemTemplate>
            <FooterTemplate></tbody></FooterTemplate>
          </asp:Repeater>
        </table>
      </div>
      <div class="mp-footer">
        <span class="mp-hint">Add the Product Ref to MasterMTM, then re-upload or run sp_Daily_UpdateUTDMH.</span>
        <button type="button" class="btn-csv" onclick="exportCSV()">⬇ Export CSV</button>
      </div>
    </div>
  </div>
  </asp:Panel>

  <!-- UPLOAD SECTION -->
  <div class="upload-section">
      <div class="upload-row" style="padding-bottom:5px; align-items: center;">
        <h3 style="padding-top:8px">Upload MTM File (Excel)</h3>
        <button type="button" class="btn btn-outline" onclick="showAddModal()">+ Add Row</button>
      </div>
    
    
    <div class="upload-row">
      <div style="flex:1;min-width:220px">
        <div class="drop-zone" id="dzMTM" onclick="document.getElementById('<%= fuMTM.ClientID %>').click()">
          <div class="dz-icon">📂</div>
          <div class="dz-txt">Click or drag MTM .xlsx here</div>
          <div class="dz-hint">Excel .xlsx &middot; max 20 MB</div>
          <asp:FileUpload ID="fuMTM" runat="server"
            Style="display:none;position:absolute;width:0;height:0"
            accept=".xlsx" onchange="picked(this,'fnMTM')"/>
        </div>
        <div class="file-chosen" id="fnMTM">No file selected</div>
      </div>
      <div class="upload-btns">
        <!-- ── DOWNLOAD TEMPLATE BUTTON ── -->
        <asp:Button ID="btnDownloadTemplate" runat="server"
          Text="⬇ Download Template"
          CssClass="btn btn-outline"
          OnClick="btnDownloadTemplate_Click"
          ToolTip="Download Excel template with required columns and sample data"/>
        <!-- ── UPLOAD BUTTON ── -->
        <asp:Button ID="btnUploadMTM" runat="server" Text="Upload &amp; Upsert"
          CssClass="btn btn-prim" OnClick="btnUploadMTM_Click"
          OnClientClick="showOverlay();"/>
      </div>
    </div>
  </div>

  <!-- FILTER + TABLE -->
  <div class="card">
    <div class="filter-bar">
      <span class="flbl">Line</span>
      <asp:DropDownList ID="ddlFilterLine" runat="server" CssClass="fsel"
        AutoPostBack="true" OnSelectedIndexChanged="ApplyFilter"/>
      <span class="flbl">Station</span>
      <asp:DropDownList ID="ddlFilterStation" runat="server" CssClass="fsel"
        AutoPostBack="true" OnSelectedIndexChanged="ApplyFilter"/>
      <span class="flbl">MC</span>
      <asp:DropDownList ID="ddlFilterMC" runat="server" CssClass="fsel"
        AutoPostBack="true" OnSelectedIndexChanged="ApplyFilter"/>
      <span class="flbl">Search</span>
      <asp:TextBox ID="txtSearch" runat="server" CssClass="finput"
        placeholder="Station / product ref…"
        AutoPostBack="true" OnTextChanged="ApplyFilter"/>
      <asp:Button ID="btnClearFilter" runat="server" Text="Clear"
        CssClass="btn btn-outline btn-sm" OnClick="btnClearFilter_Click"/>
      <span class="ml-auto">
        <span class="stat-pill"><asp:Label ID="lblCount" runat="server" Text="0 rows"/></span>
      </span>
    </div>
    <div class="tbl-wrap">
      <asp:GridView ID="gvMTM" runat="server"
        AutoGenerateColumns="false" GridLines="None"
        DataKeyNames="MTMID"
        OnRowCommand="gvMTM_RowCommand"
        EmptyDataText="No MTM data — upload a file or add rows manually.">
        <Columns>
          <asp:BoundField DataField="MTMID"       HeaderText="#"           ItemStyle-CssClass="dim"/>
          <asp:BoundField DataField="LineName"    HeaderText="Line"        ItemStyle-CssClass="hi"/>
          <asp:BoundField DataField="MC"          HeaderText="MC"/>
          <asp:BoundField DataField="StationDesc" HeaderText="Station"     ItemStyle-CssClass="hi"/>
          <asp:BoundField DataField="ProductRef"  HeaderText="Product Ref" ItemStyle-CssClass="mono"/>
          <asp:BoundField DataField="DMH"         HeaderText="DMH (sec)"   DataFormatString="{0:N6}" ItemStyle-HorizontalAlign="Right"/>
          <asp:BoundField DataField="DMH_Hours"   HeaderText="DMH (hrs)"   DataFormatString="{0:N4}" ItemStyle-HorizontalAlign="Right"/>
          <asp:BoundField DataField="UpdatedDate" HeaderText="Updated"     DataFormatString="{0:dd/MM/yy}" ItemStyle-CssClass="dim"/>
          <asp:BoundField DataField="UpdatedBy"   HeaderText="By"          ItemStyle-CssClass="dim"/>
          <asp:TemplateField HeaderText="Actions" ItemStyle-Width="110px">
            <ItemTemplate>
              <button type="button" class="btn btn-outline btn-sm"
                onclick="showEditModal(<%# Eval("MTMID") %>,'<%# Server.HtmlEncode(Eval("LineName").ToString()) %>','<%# Server.HtmlEncode(Eval("MC").ToString()) %>','<%# Server.HtmlEncode(Eval("StationDesc").ToString()) %>','<%# Server.HtmlEncode(Eval("ProductRef").ToString()) %>',<%# Eval("DMH") %>)">
                Edit
              </button>
              <asp:LinkButton runat="server" CssClass="btn btn-danger btn-sm"
                CommandName="DeleteRow" CommandArgument='<%# Eval("MTMID") %>'
                OnClientClick="return confirm('Delete this MTM row?')"
                Text="Del"/>
            </ItemTemplate>
          </asp:TemplateField>
        </Columns>
      </asp:GridView>
    </div>
  </div>

  <!-- HIDDEN FIELDS -->
  <asp:HiddenField ID="hfEditID"      runat="server"/>
  <asp:HiddenField ID="hfAction"      runat="server"/>
  <asp:HiddenField ID="hfEditLine"    runat="server"/>
  <asp:HiddenField ID="hfEditMC"      runat="server"/>
  <asp:HiddenField ID="hfEditStation" runat="server"/>
  <asp:HiddenField ID="hfEditRef"     runat="server"/>
  <asp:HiddenField ID="hfEditDMH"     runat="server"/>
  <asp:Button ID="btnSaveModal" runat="server" Style="display:none"
    OnClick="btnSaveModal_Click"/>

</form>
</div>

<!-- MODAL -->
<div class="modal-overlay" id="modalOverlay">
  <div class="modal">
    <h3 id="modalTitle">Add MTM Row</h3>
    <div class="frow">
      <div class="fg"><label>Line Name *</label><input type="text" id="mLine" placeholder="ATV320C 1st Line"/></div>
      <div class="fg"><label>MC</label><input type="text" id="mMC" placeholder="HIPOT"/></div>
    </div>
    <div class="frow">
      <div class="fg"><label>Station Desc *</label><input type="text" id="mStation" placeholder="ATV32C_1 Hipot Test"/></div>
      <div class="fg"><label>Product Ref *</label><input type="text" id="mRef" placeholder="ATV320U11M2C"/></div>
    </div>
    <div class="frow">
      <div class="fg">
        <label>DMH (seconds) *</label>
        <input type="number" id="mDMH" placeholder="329.931494" step="0.000001"
          oninput="document.getElementById('mDMHH').value=(parseFloat(this.value)/3600||0).toFixed(6)"/>
      </div>
      <div class="fg">
        <label>DMH (hours) — preview</label>
        <input type="text" id="mDMHH" readonly/>
      </div>
    </div>
    <div class="modal-footer">
      <button type="button" class="btn btn-outline" onclick="closeModal()">Cancel</button>
      <button type="button" class="btn btn-prim"    onclick="saveModal()">Save</button>
    </div>
  </div>
</div>

<div id="overlay"><div class="spinner"></div></div>

<script>
    document.addEventListener('DOMContentLoaded', function () {
        restoreTheme();
        initDrop();
        window.addEventListener('load', function () {
            try {
                document.getElementById('hdrF').contentWindow.postMessage(
                    { type: 'setHeaderInfo', title: 'MTM Master Data', icon: 'fas fa-table' }, '*');
            }
            catch (e) { }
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
    function picked(inp, id) {
        var el = document.getElementById(id);
        if (el && inp.files[0]) el.textContent = '📎 ' + inp.files[0].name;
    }
    function initDrop() {
        var dz = document.getElementById('dzMTM');
        if (!dz) return;
        dz.addEventListener('dragover', function (e) { e.preventDefault(); dz.classList.add('drag'); });
        dz.addEventListener('dragleave', function () { dz.classList.remove('drag'); });
        dz.addEventListener('drop', function (e) {
            e.preventDefault(); dz.classList.remove('drag');
            var inp = dz.querySelector('input[type=file]');
            var disp = document.getElementById('fnMTM');
            if (inp && e.dataTransfer.files[0]) {
                var dt = new DataTransfer();
                dt.items.add(e.dataTransfer.files[0]);
                inp.files = dt.files;
                if (disp) disp.textContent = '📎 ' + e.dataTransfer.files[0].name;
            }
        });
    }
    function toggleMissing(hdr) {
        var body = document.getElementById('mpBody');
        var chev = document.getElementById('mpChev');
        var open = body.style.display !== 'none';
        body.style.display = open ? 'none' : '';
        chev.classList.toggle('open', !open);
    }
    function exportCSV() {
        var tbl = document.getElementById('tblMissing');
        if (!tbl) return;
        var rows = tbl.querySelectorAll('tr');
        var csv = Array.from(rows).map(function (tr) {
            return Array.from(tr.querySelectorAll('th,td'))
                .map(function (c) { return '"' + c.textContent.trim().replace(/"/g, '""') + '"'; })
                .join(',');
        }).join('\r\n');
        var blob = new Blob(['\uFEFF' + csv], { type: 'text/csv;charset=utf-8;' });
        var url = URL.createObjectURL(blob);
        var a = document.createElement('a');
        a.href = url;
        a.download = 'missing_dmh_' + new Date().toISOString().slice(0, 10) + '.csv';
        document.body.appendChild(a); a.click();
        setTimeout(function () { document.body.removeChild(a); URL.revokeObjectURL(url); }, 300);
    }
    var _editID = 0;
    function showAddModal() {
        _editID = 0;
        document.getElementById('modalTitle').textContent = 'Add MTM Row';
        ['mLine', 'mMC', 'mStation', 'mRef', 'mDMH', 'mDMHH'].forEach(function (id) {
            document.getElementById(id).value = '';
        });
        document.getElementById('modalOverlay').classList.add('show');
        document.getElementById('mLine').focus();
    }
    function showEditModal(id, line, mc, station, ref, dmh) {
        _editID = id;
        document.getElementById('modalTitle').textContent = 'Edit MTM Row';
        document.getElementById('mLine').value = line;
        document.getElementById('mMC').value = mc;
        document.getElementById('mStation').value = station;
        document.getElementById('mRef').value = ref;
        document.getElementById('mDMH').value = dmh;
        document.getElementById('mDMHH').value = (dmh / 3600).toFixed(6);
        document.getElementById('modalOverlay').classList.add('show');
    }
    function closeModal() { document.getElementById('modalOverlay').classList.remove('show'); }
    document.getElementById('modalOverlay').addEventListener('click', function (e) {
        if (e.target === document.getElementById('modalOverlay')) closeModal();
    });
    function saveModal() {
        var line = document.getElementById('mLine').value.trim();
        var station = document.getElementById('mStation').value.trim();
        var ref = document.getElementById('mRef').value.trim();
        var dmh = document.getElementById('mDMH').value.trim();
        if (!line || !station || !ref || !dmh) {
            alert('Line, Station, Product Ref, and DMH are required.'); return;
        }
        document.getElementById('<%= hfEditID.ClientID %>').value = _editID;
    document.getElementById('<%= hfAction.ClientID %>').value = _editID === 0 ? 'add' : 'edit';
    document.getElementById('<%= hfEditLine.ClientID %>').value = line;
    document.getElementById('<%= hfEditMC.ClientID %>').value = document.getElementById('mMC').value.trim();
    document.getElementById('<%= hfEditStation.ClientID %>').value = station;
    document.getElementById('<%= hfEditRef.ClientID %>').value = ref;
    document.getElementById('<%= hfEditDMH.ClientID %>').value = dmh;
    closeModal(); showOverlay();
    document.getElementById('<%= btnSaveModal.ClientID %>').click();
    }
    function showOverlay() { document.getElementById('overlay').style.display = 'block'; }
    function hideOverlay() { document.getElementById('overlay').style.display = 'none'; }
    function restoreTheme() { applyTheme(localStorage.getItem('mfg-theme') || 'dark'); }
    function applyTheme(t) {
        document.documentElement.setAttribute('data-theme', t);
        document.documentElement.style.background = t === 'dark' ? '#07101f' : '#edf1f7';
        localStorage.setItem('mfg-theme', t);
    }
    try { var bc = new BroadcastChannel('mfg-theme-channel'); bc.onmessage = function (e) { if (e.data && e.data.theme) applyTheme(e.data.theme); }; } catch (e) { }
    window.addEventListener('message', function (e) { if (e.data && e.data.type === 'themeChange') applyTheme(e.data.theme); });
    window.addEventListener('storage', function (e) { if (e.key === 'mfg-theme' && e.newValue) applyTheme(e.newValue); });
</script>
</body>
</html>