<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="MTMDaily.aspx.vb" Inherits="WebCRUD.MTMDaily" %>
<!DOCTYPE html>
<html lang="en" id="htmlRoot" data-theme="dark">
<head runat="server">
<script>(function () { var t = localStorage.getItem('mfg-theme') || 'dark'; document.documentElement.setAttribute('data-theme', t); document.documentElement.style.background = t === 'dark' ? '#0a0a0a' : '#edf1f7'; })();</script>
<meta charset="UTF-8"/><meta name="viewport" content="width=device-width,initial-scale=1"/>
<title>MTM Master — OEE Dashboard</title>
<link rel="preconnect" href="https://fonts.googleapis.com"/>
<link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet"/>
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css"/>
<link rel="stylesheet" type="text/css" href="../../Assets/css/mfg-theme.css"/>
</head>
<body class="mfg-oee mfg-mtm">
<iframe src="../../Controls/header.aspx" class="hdr" id="hdrF" style="display:none;"></iframe>

<div class="mtm-page-wrap">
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
        <i class="bi bi-exclamation-triangle-fill" style="color:var(--oee-danger)"></i>
        <span>Missing DMH — Daily_UT / WeeklyUT rows without DMH</span>
        <span class="mp-badge">
          <asp:Label ID="lblMissingCount" runat="server" Text="0"/> product ref(s)
        </span>
      </div>
      <i class="bi bi-chevron-up chevron open" id="mpChev"></i>
    </div>
    <div id="mpBody" class="mp-body">
      <div class="mp-tbl-wrap">
        <table class="mp-tbl" id="tblMissing">
          <thead><tr>
            <th>#</th><th>Station</th><th>Product Ref</th>
            <th class="tr">Rows</th><th class="tr">Year</th><th class="tr">WK</th>
          </tr></thead>
          <asp:Repeater ID="rptMissing" runat="server">
            <HeaderTemplate><tbody></HeaderTemplate>
            <ItemTemplate>
              <tr>
                <td class="dim"><%# Container.ItemIndex + 1 %></td>
                <td class="st"><%# Eval("StationDesc") %></td>
                <td class="ref"><%# Eval("ProductID") %></td>
                <td class="tr"><%# Eval("TotalRows") %></td>
                <td class="tr dim"><%# Eval("YearNum") %></td>
                <td class="tr dim"><%# Eval("WeekNum") %></td>
              </tr>
            </ItemTemplate>
            <FooterTemplate></tbody></FooterTemplate>
          </asp:Repeater>
        </table>
      </div>
      <div class="mp-footer">
        <span class="mp-hint">Add the Product Ref to MasterMTM, then re-upload or run sp_Daily_UpdateUTDMH.</span>
        <button type="button" class="btn-csv" onclick="exportCSV()"><i class="bi bi-filetype-csv"></i> Export CSV</button>
      </div>
    </div>
  </div>
  </asp:Panel>

  <!-- UPLOAD SECTION -->
  <div class="upload-section">
      <div class="upload-hd">
        <h3><i class="bi bi-file-earmark-spreadsheet" style="color:var(--accent);margin-right:6px"></i>Upload MTM File (Excel)</h3>
        <button type="button" class="btn btn-secondary btn-sm" onclick="showAddModal()"><i class="bi bi-plus-lg"></i> Add Row</button>
      </div>
    
    
    <div class="upload-row">
      <div style="flex:1;min-width:220px">
        <div class="drop-zone" id="dzMTM" onclick="document.getElementById('<%= fuMTM.ClientID %>').click()">
          <div class="dz-icon"><i class="bi bi-cloud-arrow-up"></i></div>
          <div class="dz-txt">Click or drag MTM .xlsx here</div>
          <div class="dz-hint">Excel .xlsx &middot; max 20 MB</div>
          <asp:FileUpload ID="fuMTM" runat="server"
            Style="display:none;position:absolute;width:0;height:0"
            accept=".xlsx" onchange="picked(this,'fnMTM')"/>
        </div>
        <div class="file-chosen" id="fnMTM">No file selected</div>
      </div>
      <div class="upload-btns">
        <!-- -- DOWNLOAD TEMPLATE BUTTON -- -->
        <asp:LinkButton ID="btnDownloadTemplate" runat="server"
          Text="&lt;i class=&quot;bi bi-download&quot;&gt;&lt;/i&gt; Download Template"
          CssClass="btn btn-secondary"
          OnClick="btnDownloadTemplate_Click"
          ToolTip="Download Excel template with required columns and sample data"/>
        <!-- -- UPLOAD BUTTON -- -->
        <asp:LinkButton ID="btnUploadMTM" runat="server" Text="&lt;i class=&quot;bi bi-upload&quot;&gt;&lt;/i&gt; Upload &amp; Upsert"
          CssClass="btn btn-success" OnClick="btnUploadMTM_Click"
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
      <asp:TextBox ID="txtSearch" runat="server" CssClass="form-control"
        placeholder="Station / product ref…"
        AutoPostBack="true" OnTextChanged="ApplyFilter"/>
      <asp:Button ID="btnClearFilter" runat="server" Text="Clear"
        CssClass="btn btn-secondary btn-sm" OnClick="btnClearFilter_Click"/>
      <span class="ml-auto">
        <span class="fpill-lbl"><asp:Label ID="lblCount" runat="server" Text="0 rows"/></span>
      </span>
    </div>
    <div class="card-body-0 tbl-wrap">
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
              <button type="button" class="btn btn-secondary btn-sm"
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
      <button type="button" class="btn btn-secondary" onclick="closeModal()">Cancel</button>
      <button type="button" class="btn btn-success"  onclick="saveModal()">Save</button>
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
    function picked(inp, id) {
        var el = document.getElementById(id);
        if (el && inp.files[0]) el.innerHTML = '<i class="bi bi-file-earmark-check"></i> ' + inp.files[0].name;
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
                if (disp) disp.innerHTML = '<i class="bi bi-file-earmark-check"></i> ' + e.dataTransfer.files[0].name;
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
        document.documentElement.style.background = t === 'dark' ? '#0a0a0a' : '#edf1f7';
        localStorage.setItem('mfg-theme', t);
    }
    try { var bc = new BroadcastChannel('mfg-theme-channel'); bc.onmessage = function (e) { if (e.data && e.data.theme) applyTheme(e.data.theme); }; } catch (e) { }
    window.addEventListener('message', function (e) { if (e.data && e.data.type === 'themeChange') applyTheme(e.data.theme); });
    window.addEventListener('storage', function (e) { if (e.key === 'mfg-theme' && e.newValue) applyTheme(e.newValue); });
</script>
</body>
</html>
