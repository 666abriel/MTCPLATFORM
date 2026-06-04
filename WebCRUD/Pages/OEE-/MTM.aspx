<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="MTM.aspx.vb" Inherits="WebCRUD.MTM" %>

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

    <meta charset="UTF-8"/>
    <meta name="viewport" content="width=device-width,initial-scale=1.0"/>
    <title>MTM Master — DRIVE Dashboard</title>
    <link rel="preconnect" href="https://fonts.googleapis.com"/>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet"/>
    <style>
        :root{--accent:#6366f1;--green:#10b981;--rose:#f43f5e;--amber:#f59e0b;--ff:'Inter',system-ui,sans-serif;--r-sm:8px;--r-md:12px;--r-lg:16px}
        [data-theme="dark"]{--bg:#080c14;--s:#111827;--s2:#1e293b;--b:rgba(255,255,255,.07);--b2:rgba(255,255,255,.12);--t1:#f1f5f9;--t2:#94a3b8;--t3:#475569}
        [data-theme="light"]{--bg:#f0f4f8;--s:#ffffff;--s2:#f8fafc;--b:rgba(0,0,0,.07);--b2:rgba(0,0,0,.12);--t1:#0f172a;--t2:#475569;--t3:#94a3b8}
        *,*::before,*::after{box-sizing:border-box;margin:0;padding:0}
        body{font-family:var(--ff);font-size:13px;background:var(--bg);color:var(--t1);min-height:100vh;transition:background .2s,color .2s}

        /* TOPBAR */
        .topbar{position:sticky;top:0;z-index:100;height:56px;display:flex;align-items:center;justify-content:space-between;padding:0 24px;background:var(--s);border-bottom:1px solid var(--b)}
        .tb-brand{display:flex;align-items:center;gap:12px}
        .tb-logo{width:36px;height:36px;border-radius:10px;background:linear-gradient(135deg,#6366f1,#8b5cf6);display:flex;align-items:center;justify-content:center;font-weight:700;color:#fff;font-size:14px}
        .tb-title{font-size:15px;font-weight:600}
        .tb-sub{font-size:11px;color:var(--t3)}
        .tb-right{display:flex;align-items:center;gap:8px}
        .tb-nav{display:flex;gap:2px}
        .tb-nav a{padding:6px 14px;border-radius:var(--r-sm);font-size:12px;font-weight:500;color:var(--t2);text-decoration:none;transition:all .15s}
        .tb-nav a:hover{background:var(--s2);color:var(--t1)}
        .tb-nav a.on{background:var(--accent);color:#fff}
        .btn-icon{width:34px;height:34px;border-radius:var(--r-sm);border:1px solid var(--b2);background:transparent;color:var(--t2);cursor:pointer;display:flex;align-items:center;justify-content:center;font-size:15px;transition:all .15s}
        .btn-icon:hover{background:var(--s2);color:var(--t1)}

        /* LAYOUT */
        .wrap{max-width:1400px;margin:0 auto;padding:24px}
        .page-hd{margin-bottom:20px;display:flex;align-items:center;justify-content:space-between;flex-wrap:wrap;gap:10px}
        .page-hd h1{font-size:18px;font-weight:700}
        .page-hd p{font-size:12px;color:var(--t2);margin-top:2px}

        /* CARDS */
        .card{background:var(--s);border:1px solid var(--b);border-radius:var(--r-lg);overflow:hidden;margin-bottom:16px}
        .card-header{padding:13px 18px;border-bottom:1px solid var(--b);display:flex;align-items:center;justify-content:space-between;flex-wrap:wrap;gap:8px}
        .card-title{font-size:13px;font-weight:600;color:var(--t1)}
        .card-sub{font-size:11px;color:var(--t3)}
        .card-body{padding:16px 18px}

        /* FILTER BAR */
        .filter-bar{display:flex;align-items:center;gap:8px;flex-wrap:wrap;padding:12px 18px;border-bottom:1px solid var(--b)}
        .fsel{padding:6px 10px;border-radius:var(--r-sm);border:1px solid var(--b2);background:var(--s2);color:var(--t1);font-size:12px;font-family:var(--ff);cursor:pointer;outline:none;min-width:140px}
        .fsel:focus{border-color:var(--accent)}
        .finput{padding:6px 10px;border-radius:var(--r-sm);border:1px solid var(--b2);background:var(--s2);color:var(--t1);font-size:12px;font-family:var(--ff);outline:none;width:200px}
        .finput:focus{border-color:var(--accent)}
        .flabel{font-size:10px;font-weight:600;color:var(--t3);text-transform:uppercase;letter-spacing:.5px;white-space:nowrap}
        .ml-auto{margin-left:auto}
        .stat-badge{padding:4px 10px;border-radius:20px;font-size:11px;font-weight:600;background:rgba(99,102,241,.15);color:#818cf8}

        /* BUTTONS */
        .btn{padding:7px 14px;border-radius:var(--r-sm);font-size:12px;font-weight:600;cursor:pointer;border:none;font-family:var(--ff);transition:opacity .15s;white-space:nowrap}
        .btn:hover{opacity:.85}
        .btn-primary{background:var(--accent);color:#fff}
        .btn-success{background:#059669;color:#fff}
        .btn-danger{background:#dc2626;color:#fff}
        .btn-outline{background:transparent;border:1px solid var(--b2);color:var(--t2)}
        .btn-outline:hover{background:var(--s2);color:var(--t1);opacity:1}
        .btn-sm{padding:4px 10px;font-size:11px}
        .btn-calc{padding:10px 28px;border-radius:var(--r-md);font-size:13px;font-weight:600;cursor:pointer;border:none;background:linear-gradient(135deg,var(--accent),#8b5cf6);color:#fff;font-family:var(--ff);transition:opacity .15s}
        .btn-calc:hover{opacity:.9}

        /* TABLE */
        .tbl-wrap{overflow-x:auto;max-height:520px;overflow-y:auto}
        table{width:100%;border-collapse:collapse;font-size:12px}
        thead th{position:sticky;top:0;background:var(--s2);padding:9px 12px;text-align:left;font-size:10px;font-weight:600;color:var(--t3);text-transform:uppercase;letter-spacing:.4px;border-bottom:1px solid var(--b);white-space:nowrap;z-index:1}
        th.r,td.r{text-align:right}
        tbody tr{border-bottom:1px solid var(--b);transition:background .1s}
        tbody tr:hover{background:var(--s2)}
        tbody td{padding:8px 12px;color:var(--t2);vertical-align:middle}
        td.hi{color:var(--t1);font-weight:500}
        td.mono{font-family:monospace;color:var(--t1);font-weight:600}

        /* INLINE EDIT INPUT */
        .edit-input{width:100%;padding:4px 7px;border-radius:5px;border:1px solid var(--accent);background:var(--s2);color:var(--t1);font-size:12px;font-family:var(--ff);outline:none}
        .row-edit td{background:rgba(99,102,241,.06) !important}

        /* BADGE */
        .badge{display:inline-block;padding:2px 8px;border-radius:6px;font-size:10px;font-weight:600}
        .bg{background:rgba(16,185,129,.15);color:#34d399}
        .br{background:rgba(244,63,94,.15);color:#fb7185}
        .ba{background:rgba(245,158,11,.15);color:#fbbf24}

        /* MODAL */
        .modal-overlay{display:none;position:fixed;inset:0;background:rgba(0,0,0,.6);z-index:500;align-items:center;justify-content:center}
        .modal-overlay.show{display:flex}
        .modal{background:var(--s);border:1px solid var(--b2);border-radius:var(--r-lg);padding:24px;width:480px;max-width:95vw}
        .modal h3{font-size:15px;font-weight:600;margin-bottom:16px}
        .form-row{display:grid;grid-template-columns:1fr 1fr;gap:12px;margin-bottom:12px}
        .form-row.full{grid-template-columns:1fr}
        .form-group label{display:block;font-size:10px;font-weight:600;color:var(--t3);text-transform:uppercase;letter-spacing:.5px;margin-bottom:5px}
        .form-group input,.form-group select{width:100%;padding:7px 10px;border-radius:var(--r-sm);border:1px solid var(--b2);background:var(--s2);color:var(--t1);font-size:12px;font-family:var(--ff);outline:none;transition:border .15s}
        .form-group input:focus,.form-group select:focus{border-color:var(--accent)}
        .modal-footer{display:flex;justify-content:flex-end;gap:8px;margin-top:18px;padding-top:14px;border-top:1px solid var(--b)}

        /* UPLOAD SECTION */
        .upload-section{background:var(--s);border:1px solid var(--b);border-radius:var(--r-lg);padding:20px;margin-bottom:16px}
        .upload-section h3{font-size:13px;font-weight:600;margin-bottom:12px}
        .drop-zone{border:2px dashed var(--b2);border-radius:var(--r-md);padding:18px;text-align:center;cursor:pointer;transition:all .2s;margin-bottom:10px}
        .drop-zone:hover,.drop-zone.drag{border-color:var(--accent);background:rgba(99,102,241,.05)}
        .dz-icon{font-size:24px;margin-bottom:5px}
        .dz-txt{font-size:12px;color:var(--t2)}
        .dz-hint{font-size:10px;color:var(--t3);margin-top:2px}
        .file-chosen{font-size:11px;color:var(--accent);font-weight:500;margin-bottom:8px;min-height:18px}
        .upload-rule{font-size:11px;color:var(--t2);margin-bottom:12px;line-height:1.6;padding:10px 12px;background:var(--s2);border-radius:var(--r-sm)}
        .upload-rule strong{color:var(--t1)}

        /* STATUS */
        .status-bar{padding:10px 14px;border-radius:var(--r-sm);font-size:12px;font-weight:500;margin-bottom:14px;display:flex;align-items:center;gap:8px;border:1px solid transparent}
        .ok{background:rgba(16,185,129,.1);color:#34d399;border-color:rgba(16,185,129,.2)}
        .err{background:rgba(244,63,94,.1);color:#fb7185;border-color:rgba(244,63,94,.2)}

        /* SPINNER */
        #loadingOverlay{position:fixed;top:0;left:0;width:100%;height:100%;background:rgba(0,0,0,.6);z-index:9999;display:none;pointer-events:all}
        .loader{border:6px solid #f3f3f3;border-top:6px solid var(--accent);border-radius:50%;width:52px;height:52px;animation:spin 1s linear infinite;position:absolute;top:50%;left:50%;transform:translate(-50%,-50%)}
        @keyframes spin{0%{transform:translate(-50%,-50%) rotate(0deg)}100%{transform:translate(-50%,-50%) rotate(360deg)}}

        .header-frame{width:100%;border:none;display:block;margin:0;padding:0;vertical-align:top;line-height:0;height:75px}

        /* Missing DMH panel */
        .missing-panel{background:rgba(244,63,94,.08);border:1px solid rgba(244,63,94,.3);border-radius:var(--r-lg);overflow:hidden;margin-bottom:16px}
        .missing-header{padding:12px 18px;display:flex;align-items:center;justify-content:space-between;border-bottom:1px solid rgba(244,63,94,.2);cursor:pointer;user-select:none}
        .missing-header:hover{background:rgba(244,63,94,.06)}
        .missing-title{display:flex;align-items:center;gap:10px;font-size:13px;font-weight:600;color:#fb7185}
        .missing-badge{background:rgba(244,63,94,.2);color:#fb7185;padding:2px 8px;border-radius:10px;font-size:11px;font-weight:700}
        .missing-body{padding:0}
        .missing-tbl-wrap{max-height:360px;overflow-y:auto}
        .missing-tbl{width:100%;border-collapse:collapse;font-size:12px}
        .missing-tbl thead th{position:sticky;top:0;z-index:2;background:rgba(244,63,94,.12);color:#fb7185;font-size:10px;font-weight:600;padding:8px 14px;text-transform:uppercase;letter-spacing:.4px;border-bottom:1px solid rgba(244,63,94,.2);white-space:nowrap}
        .missing-tbl thead th.r{text-align:right}
        .missing-tbl tbody td{padding:8px 14px;border-bottom:1px solid var(--b);color:var(--t2);vertical-align:middle}
        .missing-tbl tbody tr:hover{background:rgba(244,63,94,.04)}
        .missing-tbl tbody td.st{color:var(--t1);font-weight:500;max-width:300px}
        .missing-tbl tbody td.ref{font-family:monospace;color:#fbbf24;white-space:nowrap}
        .missing-tbl tbody td.r{text-align:right}
        .missing-tbl tbody td.dim{color:var(--t3)}
        .missing-footer{padding:9px 14px;display:flex;align-items:center;justify-content:space-between;border-top:1px solid rgba(244,63,94,.15);background:rgba(244,63,94,.04)}
        .missing-hint{font-size:11px;color:#fb7185;opacity:.8}
        .chevron{transition:transform .2s;font-size:12px}
        .chevron.open{transform:rotate(180deg)}
        .btn-export-csv{padding:5px 12px;border-radius:6px;border:1px solid rgba(244,63,94,.4);background:transparent;color:#fb7185;font-size:11px;font-weight:600;cursor:pointer;font-family:var(--ff);transition:all .15s}
        .btn-export-csv:hover{background:rgba(244,63,94,.15)}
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
            <a href="Upload.aspx">Upload</a>
            <a href="MTM.aspx" class="on">MTM</a>
        </nav>
    </div>
</div>

<div class="wrap">
<form id="frmMTM" runat="server" enctype="multipart/form-data">

    <asp:Label ID="lblMsg" runat="server" Visible="false"/>

    <div class="page-hd">
        <div>
            <h1>MTM Master Data</h1>
            <p>Direct Man Hours per station per product reference. Used to calculate DMH in UT uploads.</p>
        </div>
        <div style="display:flex;gap:8px">
            <button type="button" class="btn btn-outline" onclick="showAddModal()">+ Add Row</button>
        </div>
    </div>


    <!-- ── MISSING DMH INDICATOR ── -->
    <asp:Panel ID="pnlMissing" runat="server" Visible="false">
        <div class="missing-panel">
            <div class="missing-header" onclick="toggleMissing()">
                <div class="missing-title">
                    <span>⚠️</span>
                    <span>Missing DMH — WeeklyUT tidak dapat nilai DMH dari MasterMTM</span>
                    <span class="missing-badge"><asp:Label ID="lblMissingCount" runat="server" Text="0"/> belum ada di MTM</span>
                </div>
                <span class="chevron open" id="missingChevron">▼</span>
            </div>
            <div id="missingBody" class="missing-body">
                <div class="missing-tbl-wrap">
                    <table class="missing-tbl" id="tblMissing">
                        <thead>
                            <tr>
                                <th>#</th>
                                <th>Station</th>
                                <th>Product Ref</th>
                                <th class="r">Rows Affected</th>
                                <th class="r">Year</th>
                                <th class="r">Week</th>
                            </tr>
                        </thead>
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
                <div class="missing-footer">
                    <span class="missing-hint">⚠ Tambahkan Product Ref ini ke MasterMTM lalu jalankan ulang upload UT untuk mengisi DMH.</span>
                    <button type="button" class="btn-export-csv" onclick="exportMissingCSV()">⬇ Export CSV</button>
                </div>
            </div>
        </div>
    </asp:Panel>

    <!-- ── UPLOAD SECTION ── -->
    <div class="upload-section">
        <h3>Upload MTM File (Excel)</h3>
        <div class="upload-rule">
            <strong>Required columns:</strong> Line · MC · Station Desc · Ref (Product Reference) · UT (DMH) or UT (scd)<br>
            Upload akan <strong>UPSERT</strong> — data baru ditambah, yang sudah ada diupdate.
        </div>
        <div style="display:flex;gap:12px;align-items:flex-start;flex-wrap:wrap">
            <div style="flex:1;min-width:240px">
                <div class="drop-zone" id="dzMTM" onclick="document.getElementById('<%= fuMTM.ClientID %>').click()">
                    <div class="dz-icon">📂</div>
                    <div class="dz-txt">Click or drag MTM .xlsx here</div>
                    <div class="dz-hint">Excel .xlsx · max 20MB</div>
                    <asp:FileUpload ID="fuMTM" runat="server" Style="display:none;position:absolute;width:0;height:0" accept=".xlsx" onchange="picked(this,'fnMTM')"/>
                </div>
                <div class="file-chosen" id="fnMTM">No file selected</div>
            </div>
            <div style="display:flex;flex-direction:column;gap:8px;padding-top:4px">
                <asp:Button ID="btnUploadMTM" runat="server" Text="Upload &amp; Upsert" CssClass="btn btn-primary" OnClick="btnUploadMTM_Click" OnClientClick="showLoading();"/>
            </div>
        </div>
    </div>

    <!-- ── FILTER + SEARCH BAR ── -->
    <div class="card">
        <div class="filter-bar">
            <span class="flabel">Line</span>
            <asp:DropDownList ID="ddlFilterLine" runat="server" CssClass="fsel" AutoPostBack="true" OnSelectedIndexChanged="ApplyFilter"/>
            <span class="flabel">Station</span>
            <asp:DropDownList ID="ddlFilterStation" runat="server" CssClass="fsel" AutoPostBack="true" OnSelectedIndexChanged="ApplyFilter"/>
            <span class="flabel">MC</span>
            <asp:DropDownList ID="ddlFilterMC" runat="server" CssClass="fsel" AutoPostBack="true" OnSelectedIndexChanged="ApplyFilter"/>
            <span class="flabel">Search</span>
            <asp:TextBox ID="txtSearch" runat="server" CssClass="finput" placeholder="Product ref / station..." AutoPostBack="true" OnTextChanged="ApplyFilter"/>
            <asp:Button ID="btnClearFilter" runat="server" Text="Clear" CssClass="btn btn-outline btn-sm" OnClick="btnClearFilter_Click"/>
            <span class="ml-auto">
                <span class="stat-badge" id="rowCount"><asp:Label ID="lblCount" runat="server" Text="0 rows"/></span>
            </span>
        </div>

        <!-- TABLE -->
        <div class="tbl-wrap">
            <asp:GridView ID="gvMTM" runat="server"
                AutoGenerateColumns="false"
                GridLines="None"
                DataKeyNames="MTMID"
                OnRowCommand="gvMTM_RowCommand"
                EmptyDataText="No MTM data. Upload a file or add rows manually.">
                <Columns>
                    <asp:BoundField DataField="MTMID"       HeaderText="#"           ItemStyle-CssClass="dim"/>
                    <asp:BoundField DataField="LineName"    HeaderText="Line"        ItemStyle-CssClass="hi"/>
                    <asp:BoundField DataField="MC"          HeaderText="MC"/>
                    <asp:BoundField DataField="StationDesc" HeaderText="Station"     ItemStyle-CssClass="hi"/>
                    <asp:BoundField DataField="ProductRef"  HeaderText="Product Ref" ItemStyle-CssClass="mono"/>
                    <asp:BoundField DataField="DMH"         HeaderText="UT (DMH)"   DataFormatString="{0:N6}" ItemStyle-CssClass="r"/>
                    <asp:BoundField DataField="DMH_Hours"   HeaderText="UT (DMH/mil)"     DataFormatString="{0:N4}" ItemStyle-CssClass="r"/>
                    <asp:BoundField DataField="UpdatedDate" HeaderText="Updated"     DataFormatString="{0:dd/MM/yy}" ItemStyle-CssClass="dim"/>
                    <asp:BoundField DataField="UpdatedBy"   HeaderText="By"          ItemStyle-CssClass="dim"/>
                    <asp:TemplateField HeaderText="Actions" ItemStyle-Width="100px">
                        <ItemTemplate>
                            <button type="button" class="btn btn-outline btn-sm"
                                onclick="showEditModal(<%# Eval("MTMID") %>,'<%# Server.HtmlEncode(Eval("LineName").ToString()) %>','<%# Server.HtmlEncode(Eval("MC").ToString()) %>','<%# Server.HtmlEncode(Eval("StationDesc").ToString()) %>','<%# Server.HtmlEncode(Eval("ProductRef").ToString()) %>',<%# Eval("DMH") %>)">
                                Edit
                            </button>
                            <asp:LinkButton runat="server" CssClass="btn btn-danger btn-sm"
                                CommandName="DeleteRow" CommandArgument='<%# Eval("MTMID") %>'
                                OnClientClick="return confirm('Delete this row?')"
                                Text="Del"/>
                        </ItemTemplate>
                    </asp:TemplateField>
                </Columns>
            </asp:GridView>
        </div>
    </div>

    <!-- HIDDEN for CRUD -->
    <asp:HiddenField ID="hfEditID"      runat="server"/>
    <asp:HiddenField ID="hfAction"      runat="server"/>
    <asp:HiddenField ID="hfEditLine"    runat="server"/>
    <asp:HiddenField ID="hfEditMC"      runat="server"/>
    <asp:HiddenField ID="hfEditStation" runat="server"/>
    <asp:HiddenField ID="hfEditRef"     runat="server"/>
    <asp:HiddenField ID="hfEditDMH"     runat="server"/>
    <asp:Button ID="btnSaveModal" runat="server" Style="display:none" OnClick="btnSaveModal_Click"/>

</form>
</div>

<!-- ═══ ADD / EDIT MODAL ═══ -->
<div class="modal-overlay" id="modalOverlay">
    <div class="modal">
        <h3 id="modalTitle">Add MTM Row</h3>
        <div class="form-row">
            <div class="form-group">
                <label>Line Name *</label>
                <input type="text" id="mLine" placeholder="ATV320C 1st Line"/>
            </div>
            <div class="form-group">
                <label>MC</label>
                <input type="text" id="mMC" placeholder="HIPOT"/>
            </div>
        </div>
        <div class="form-row">
            <div class="form-group">
                <label>Station Desc *</label>
                <input type="text" id="mStation" placeholder="ATV32C_1 Hipot Test"/>
            </div>
            <div class="form-group">
                <label>Product Ref *</label>
                <input type="text" id="mRef" placeholder="ATV320U11M2C"/>
            </div>
        </div>
        <div class="form-row">
            <div class="form-group">
                <label>DMH (seconds) *</label>
                <input type="number" id="mDMH" placeholder="329.931494" step="0.000001"/>
            </div>
            <div class="form-group">
                <label>DMH (hours) — preview</label>
                <input type="text" id="mDMHHours" readonly style="opacity:.6"/>
            </div>
        </div>
        <div class="modal-footer">
            <button type="button" class="btn btn-outline" onclick="closeModal()">Cancel</button>
            <button type="button" class="btn btn-primary" onclick="saveModal()">Save</button>
        </div>
    </div>
</div>

<div id="loadingOverlay"><div class="loader"></div></div>

<script src="../../Assets/js/bootstrap.bundle.min.js"></script>
<script>
window.addEventListener('load', function () {
    var headerFrame = document.getElementById('headerFrame');
    if (headerFrame && headerFrame.contentWindow) {
        headerFrame.contentWindow.postMessage({ type: 'setHeaderInfo', title: 'MTM Master Data', icon: 'fas fa-table' }, '*');
    }
});
</script>
<script>
// ── THEME ──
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

// ── FILE PICK ──
function picked(inp, id) {
    const el = document.getElementById(id);
    if (el && inp.files[0]) el.textContent = '📎 ' + inp.files[0].name;
}

// Drag & drop MTM
const dzMTM = document.getElementById('dzMTM');
if (dzMTM) {
    dzMTM.addEventListener('dragover', e => { e.preventDefault(); dzMTM.classList.add('drag'); });
    dzMTM.addEventListener('dragleave', () => dzMTM.classList.remove('drag'));
    dzMTM.addEventListener('drop', e => {
        e.preventDefault(); dzMTM.classList.remove('drag');
        const inp = dzMTM.querySelector('input[type=file]');
        const disp = document.getElementById('fnMTM');
        if (inp && e.dataTransfer.files[0]) {
            const dt = new DataTransfer(); dt.items.add(e.dataTransfer.files[0]); inp.files = dt.files;
            if (disp) disp.textContent = '📎 ' + e.dataTransfer.files[0].name;
        }
    });
}

// ── LOADING ──
function showLoading() { document.getElementById('loadingOverlay').style.display = 'block'; }
function hideLoading() { document.getElementById('loadingOverlay').style.display = 'none'; }

// ── MODAL ──
let editID = 0;

function showAddModal() {
    editID = 0;
    document.getElementById('modalTitle').textContent = 'Add MTM Row';
    document.getElementById('mLine').value    = '';
    document.getElementById('mMC').value      = '';
    document.getElementById('mStation').value = '';
    document.getElementById('mRef').value     = '';
    document.getElementById('mDMH').value     = '';
    document.getElementById('mDMHHours').value= '';
    document.getElementById('modalOverlay').classList.add('show');
    document.getElementById('mLine').focus();
}

function showEditModal(id, line, mc, station, ref, dmh) {
    editID = id;
    document.getElementById('modalTitle').textContent = 'Edit MTM Row';
    document.getElementById('mLine').value    = line;
    document.getElementById('mMC').value      = mc;
    document.getElementById('mStation').value = station;
    document.getElementById('mRef').value     = ref;
    document.getElementById('mDMH').value     = dmh;
    document.getElementById('mDMHHours').value= (dmh / 3600).toFixed(6);
    document.getElementById('modalOverlay').classList.add('show');
}

function closeModal() { document.getElementById('modalOverlay').classList.remove('show'); }

document.getElementById('mDMH').addEventListener('input', function () {
    const v = parseFloat(this.value);
    document.getElementById('mDMHHours').value = isNaN(v) ? '' : (v / 3600).toFixed(6);
});

function saveModal() {
    const line    = document.getElementById('mLine').value.trim();
    const station = document.getElementById('mStation').value.trim();
    const ref     = document.getElementById('mRef').value.trim();
    const dmh     = document.getElementById('mDMH').value.trim();
    if (!line || !station || !ref || !dmh) { alert('Line, Station, Product Ref, and DMH are required.'); return; }

    document.getElementById('<%= hfEditID.ClientID %>').value      = editID;
    document.getElementById('<%= hfAction.ClientID %>').value      = editID === 0 ? 'add' : 'edit';
    document.getElementById('<%= hfEditLine.ClientID %>').value    = line;
    document.getElementById('<%= hfEditMC.ClientID %>').value      = document.getElementById('mMC').value.trim();
    document.getElementById('<%= hfEditStation.ClientID %>').value = station;
    document.getElementById('<%= hfEditRef.ClientID %>').value     = ref;
    document.getElementById('<%= hfEditDMH.ClientID %>').value     = dmh;

    closeModal();
    showLoading();
    document.getElementById('<%= btnSaveModal.ClientID %>').click();
}

// Close modal on overlay click
document.getElementById('modalOverlay').addEventListener('click', function (e) {
    if (e.target === this) closeModal();
});
</script>

<script>
    function toggleMissing() {
        const body = document.getElementById('missingBody');
        const chev = document.getElementById('missingChevron');
        const isOpen = body.style.display !== 'none';
        body.style.display = isOpen ? 'none' : '';
        chev.classList.toggle('open', !isOpen);
    }

    function exportMissingCSV() {
        const tbl = document.getElementById('tblMissing');
        if (!tbl) {
            alert('No data to export');
            return;
        }

        const rows = tbl.querySelectorAll('tr');
        if (rows.length < 2) {
            alert('No data to export');
            return;
        }

        const csvRows = [];

        /* ===== Header ===== */
        const headers = Array.from(rows[0].querySelectorAll('th'))
            .map(th => `"${th.textContent.trim()}"`);
        csvRows.push(headers.join(','));

        /* ===== Data rows ===== */
        for (let i = 1; i < rows.length; i++) {
            const tds = rows[i].querySelectorAll('td');
            if (!tds.length) continue;

            const row = Array.from(tds)
                .map(td => `"${td.textContent.trim().replace(/"/g, '""')}"`);
            csvRows.push(row.join(','));
        }

        /* ===== IMPORTANT FIX ===== */
        const csvContent = csvRows.join('\r\n'); // ✅ newline per row

        const blob = new Blob(
            ['\uFEFF' + csvContent],   // BOM biar Excel aman
            { type: 'text/csv;charset=utf-8;' }
        );

        const url = URL.createObjectURL(blob);
        const a = document.createElement('a');
        a.href = url;
        a.download = 'missing_dm_' + new Date().toISOString().slice(0, 10) + '.csv';
        document.body.appendChild(a);
        a.click();

        setTimeout(() => {
            document.body.removeChild(a);
            URL.revokeObjectURL(url);
        }, 300);
    }
</script>
    </body>
</html>

