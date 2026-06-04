<%@ Page Language="VB" AutoEventWireup="false" CodeFile="Upload.aspx.vb" Inherits="Upload" %>
<!DOCTYPE html>
<html lang="en" data-theme="dark">
<head runat="server">
<meta charset="UTF-8"/><meta name="viewport" content="width=device-width,initial-scale=1.0"/>
<title>Upload — DRIVE Dashboard</title>
<style>
:root{--accent:#4f6ef7;--accent2:#34d399;--accent3:#f59e0b;--accent4:#f87171;--radius-sm:6px;--radius-md:10px;--radius-lg:14px}
[data-theme="dark"]{--bg-page:#0b0e18;--bg-card:#111827;--bg-card2:#1a2235;--bg-hover:#1e293b;--border:#1f2d45;--border2:#243352;--text-pri:#e2e8f0;--text-sec:#94a3b8;--text-muted:#475569;--shadow:0 1px 3px rgba(0,0,0,.5)}
[data-theme="light"]{--bg-page:#f1f5f9;--bg-card:#ffffff;--bg-card2:#f8fafc;--bg-hover:#f1f5f9;--border:#e2e8f0;--border2:#cbd5e1;--text-pri:#0f172a;--text-sec:#475569;--text-muted:#94a3b8;--shadow:0 1px 3px rgba(0,0,0,.08)}
*,*::before,*::after{box-sizing:border-box;margin:0;padding:0}
body{font-family:'Inter',-apple-system,sans-serif;font-size:13px;background:var(--bg-page);color:var(--text-pri)}
.topbar{position:sticky;top:0;z-index:100;display:flex;align-items:center;justify-content:space-between;padding:0 24px;height:52px;background:var(--bg-card);border-bottom:1px solid var(--border);box-shadow:var(--shadow)}
.topbar-brand{display:flex;align-items:center;gap:10px}
.logo-icon{width:32px;height:32px;border-radius:var(--radius-sm);background:var(--accent);display:flex;align-items:center;justify-content:center;font-size:14px;color:#fff;font-weight:700}
.brand-name{font-size:14px;font-weight:600}
.topbar-right{display:flex;align-items:center;gap:8px}
.topbar-nav{display:flex;gap:4px;margin-right:12px}
.topbar-nav a{padding:5px 12px;border-radius:var(--radius-sm);font-size:12px;font-weight:500;color:var(--text-sec);text-decoration:none;transition:all .15s}
.topbar-nav a:hover,.topbar-nav a.active{background:var(--accent);color:#fff}
.theme-btn{display:flex;align-items:center;gap:6px;padding:5px 12px;border-radius:var(--radius-sm);border:1px solid var(--border2);background:transparent;color:var(--text-sec);cursor:pointer;font-size:12px;font-weight:500;transition:all .15s}
.theme-btn:hover{background:var(--bg-hover)}
.container{max-width:1200px;margin:0 auto;padding:24px}
.page-title{font-size:18px;font-weight:600;margin-bottom:4px}
.page-sub{font-size:12px;color:var(--text-muted);margin-bottom:20px}
.week-bar{display:flex;align-items:center;gap:12px;flex-wrap:wrap;padding:12px 16px;background:var(--bg-card);border:1px solid var(--border);border-radius:var(--radius-md);margin-bottom:20px}
.week-bar label{font-size:11px;font-weight:600;color:var(--text-muted);text-transform:uppercase;letter-spacing:.5px}
.week-bar select{padding:6px 10px;border:1px solid var(--border2);border-radius:var(--radius-sm);background:var(--bg-card2);color:var(--text-pri);font-size:12px}
.upload-grid{display:grid;grid-template-columns:repeat(3,1fr);gap:16px;margin-bottom:20px}
@media(max-width:800px){.upload-grid{grid-template-columns:1fr}}
.upload-card{background:var(--bg-card);border:1px solid var(--border);border-radius:var(--radius-md);padding:18px}
.uc-head{display:flex;align-items:center;gap:10px;margin-bottom:14px}
.uc-icon{width:38px;height:38px;border-radius:var(--radius-sm);display:flex;align-items:center;justify-content:center;font-size:16px;font-weight:700;flex-shrink:0}
.uc-icon.spt{background:#1e3a5f;color:#93c5fd}
.uc-icon.ut{background:#14532d;color:#4ade80}
.uc-icon.andon{background:#7f1d1d;color:#fca5a5}
.uc-title{font-size:13px;font-weight:600}
.uc-sub{font-size:11px;color:var(--text-muted)}
.drop-zone{border:2px dashed var(--border2);border-radius:var(--radius-md);padding:20px 12px;text-align:center;cursor:pointer;transition:all .2s;margin-bottom:10px}
.drop-zone:hover{border-color:var(--accent);background:rgba(79,110,247,.05)}
.drop-zone.drag-over{border-color:var(--accent);background:rgba(79,110,247,.1)}
.dz-text{font-size:12px;color:var(--text-muted);margin-top:4px}
.file-name{font-size:11px;color:var(--accent);font-weight:500;min-height:18px;margin-bottom:8px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
.btn{padding:8px 16px;border-radius:var(--radius-sm);font-size:12px;font-weight:600;cursor:pointer;border:none;transition:opacity .15s;width:100%}
.btn:hover{opacity:.85}
.btn-primary{background:var(--accent);color:#fff}
.btn-success{background:#059669;color:#fff}
.btn-lg{padding:10px 24px;font-size:13px}
.action-bar{display:flex;justify-content:center;margin-bottom:24px}
.msg-ok{background:rgba(52,211,153,.15);color:#34d399;padding:10px 14px;border-radius:var(--radius-sm);font-size:12px;font-weight:500;margin-bottom:14px;border:1px solid rgba(52,211,153,.3)}
.msg-err{background:rgba(248,113,113,.15);color:#f87171;padding:10px 14px;border-radius:var(--radius-sm);font-size:12px;font-weight:500;margin-bottom:14px;border:1px solid rgba(248,113,113,.3)}
.db-warn{background:rgba(245,158,11,.15);color:#f59e0b;padding:10px 14px;border-radius:var(--radius-sm);font-size:12px;margin-bottom:14px;border:1px solid rgba(245,158,11,.3)}
.panel{background:var(--bg-card);border:1px solid var(--border);border-radius:var(--radius-md);overflow:hidden}
.panel-header{padding:11px 14px;border-bottom:1px solid var(--border);font-size:12px;font-weight:600}
table{width:100%;border-collapse:collapse;font-size:11px}
thead th{background:var(--bg-card2);padding:7px 10px;text-align:left;font-size:10px;font-weight:600;color:var(--text-muted);text-transform:uppercase;letter-spacing:.4px;border-bottom:1px solid var(--border);white-space:nowrap}
tbody tr{border-bottom:1px solid var(--border)}
tbody tr:hover{background:var(--bg-hover)}
tbody td{padding:7px 10px;color:var(--text-sec)}
.badge{display:inline-block;padding:2px 7px;border-radius:4px;font-size:10px;font-weight:600}
.bg{background:rgba(74,222,128,.15);color:#4ade80}
.br{background:rgba(248,113,113,.15);color:#f87171}
.rules{background:var(--bg-card);border:1px solid var(--border);border-radius:var(--radius-md);padding:16px;margin-bottom:20px}
.rules h4{font-size:12px;font-weight:600;margin-bottom:10px}
.rule{display:flex;gap:8px;margin-bottom:7px;font-size:12px;color:var(--text-sec)}
.rule strong{color:var(--text-pri)}
</style>
</head>
<body>
<div class="topbar">
  <div class="topbar-brand">
    <div class="logo-icon">OE</div>
    <div><div class="brand-name">DRIVE Production</div></div>
  </div>
  <div class="topbar-right">
    <nav class="topbar-nav">
      <a href="Dashboard.aspx">Dashboard</a>
      <a href="Upload.aspx" class="active">Upload</a>
      <a href="Report.aspx">Report</a>
    </nav>
    <button class="theme-btn" onclick="toggleTheme()" id="themeBtn">
      <span id="themeIcon">☀️</span><span id="themeLabel">Light</span>
    </button>
  </div>
</div>

<div class="container">
<form id="frmUpload" runat="server" enctype="multipart/form-data">

  <div class="page-title">Upload Weekly Data</div>
  <div class="page-sub">Upload SPT (LDS), UT (iTAC), and Andon files weekly. Data is stored in DB_Drive1 and OEE is recalculated automatically.</div>

  <asp:Label ID="lblMsg" runat="server" Visible="false" />

  <div class="week-bar">
    <label>Year</label>
    <asp:DropDownList ID="ddlYear" runat="server" />
    <label>Week</label>
    <asp:DropDownList ID="ddlWeek" runat="server" />
    <span style="font-size:11px;color:var(--text-muted)">Files will be tagged to the selected year/week</span>
  </div>

  <div class="rules">
    <h4>File Column Requirements</h4>
    <div class="rule"><strong>SPT (LDS):</strong> Year, Month, Weeknum, Shift, Line Name, SPT, DT, UT, Good Parts, Bad Parts</div>
    <div class="rule"><strong>UT (iTAC):</strong> Year, Month, Week, DMH, Station desc., State (Pass/Fail), Serial no.</div>
    <div class="rule"><strong>Andon:</strong> Year, Month, Week, Node Name, Issue, BD (hours), Shift, TSDate, Comment Act</div>
  </div>

  <div class="upload-grid">
    <div class="upload-card">
      <div class="uc-head">
        <div class="uc-icon spt">SPT</div>
        <div><div class="uc-title">Scheduled Production Time</div><div class="uc-sub">Source: LDS</div></div>
      </div>
      <div class="drop-zone" id="dzSPT" onclick="document.getElementById('<%= fuSPT.ClientID %>').click()">
        <div style="font-size:24px">📂</div>
        <div class="dz-text">Click or drag .xlsx here</div>
        <asp:FileUpload ID="fuSPT" runat="server" Style="display:none" accept=".xlsx" onchange="showFile(this,'fnSPT')"/>
      </div>
      <div class="file-name" id="fnSPT">No file selected</div>
      <asp:Button ID="btnSPT" runat="server" Text="Upload SPT" CssClass="btn btn-primary" OnClick="btnSPT_Click"/>
    </div>

    <div class="upload-card">
      <div class="uc-head">
        <div class="uc-icon ut">UT</div>
        <div><div class="uc-title">Unit Test (iTAC)</div><div class="uc-sub">Source: iTAC MES</div></div>
      </div>
      <div class="drop-zone" id="dzUT" onclick="document.getElementById('<%= fuUT.ClientID %>').click()">
        <div style="font-size:24px">📂</div>
        <div class="dz-text">Click or drag .xlsx here</div>
        <asp:FileUpload ID="fuUT" runat="server" Style="display:none" accept=".xlsx" onchange="showFile(this,'fnUT')"/>
      </div>
      <div class="file-name" id="fnUT">No file selected</div>
      <asp:Button ID="btnUT" runat="server" Text="Upload UT" CssClass="btn btn-primary" OnClick="btnUT_Click"/>
    </div>

    <div class="upload-card">
      <div class="uc-head">
        <div class="uc-icon andon">AN</div>
        <div><div class="uc-title">Andon Downtime</div><div class="uc-sub">Source: Andon system</div></div>
      </div>
      <div class="drop-zone" id="dzAndon" onclick="document.getElementById('<%= fuAndon.ClientID %>').click()">
        <div style="font-size:24px">📂</div>
        <div class="dz-text">Click or drag .xlsx here</div>
        <asp:FileUpload ID="fuAndon" runat="server" Style="display:none" accept=".xlsx" onchange="showFile(this,'fnAndon')"/>
      </div>
      <div class="file-name" id="fnAndon">No file selected</div>
      <asp:Button ID="btnAndon" runat="server" Text="Upload Andon" CssClass="btn btn-primary" OnClick="btnAndon_Click"/>
    </div>
  </div>

  <div class="action-bar">
    <asp:Button ID="btnCalc" runat="server" Text="⟳  Calculate OEE After Upload"
      CssClass="btn btn-success btn-lg" Style="width:auto;min-width:260px" OnClick="btnCalc_Click"/>
  </div>

  <div class="panel">
    <div class="panel-header">Upload History (Last 25)</div>
    <asp:GridView ID="gvLog" runat="server" AutoGenerateColumns="false" GridLines="None" EmptyDataText="No uploads yet.">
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
      </Columns>
    </asp:GridView>
  </div>

</form>
</div>
<script>
let isDark=true;
function toggleTheme(){isDark=!isDark;document.documentElement.setAttribute('data-theme',isDark?'dark':'light');document.getElementById('themeIcon').textContent=isDark?'☀️':'🌙';document.getElementById('themeLabel').textContent=isDark?'Light':'Dark';}
function showFile(inp,id){const el=document.getElementById(id);if(el&&inp.files[0])el.textContent='📎 '+inp.files[0].name;}
['dzSPT','dzUT','dzAndon'].forEach(id=>{
  const z=document.getElementById(id);if(!z)return;
  z.addEventListener('dragover',e=>{e.preventDefault();z.classList.add('drag-over');});
  z.addEventListener('dragleave',()=>z.classList.remove('drag-over'));
  z.addEventListener('drop',e=>{
    e.preventDefault();z.classList.remove('drag-over');
    const inp=z.querySelector('input[type=file]');const disp=z.nextElementSibling;
    if(inp&&e.dataTransfer.files[0]){
      const dt=new DataTransfer();dt.items.add(e.dataTransfer.files[0]);inp.files=dt.files;
      disp.textContent='📎 '+e.dataTransfer.files[0].name;
    }
  });
});
</script>
</body>
</html>
