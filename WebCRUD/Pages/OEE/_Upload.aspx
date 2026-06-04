<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="_Upload.aspx.vb" Inherits="WebCRUD._Upload" %>

<!DOCTYPE html>
<html lang="en">
<head runat="server">
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Upload Weekly Data - OEE Dashboard</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet"/>
    <style>
        :root {
            --primary:#0055A4; --secondary:#00A651; --warning:#F5A623;
            --danger:#D0021B; --bg:#F0F2F5; --card:#FFFFFF;
            --border:#E2E8F0; --text:#1A202C; --muted:#718096;
        }
        * { box-sizing:border-box; margin:0; padding:0; }
        body { font-family:'Inter',sans-serif; background:var(--bg); color:var(--text); }
        .topbar {
            background:var(--primary); color:#fff;
            display:flex; align-items:center; justify-content:space-between;
            padding:0 24px; height:56px; box-shadow:0 2px 8px rgba(0,0,0,.2);
        }
        .topbar-brand .logo { font-size:22px; font-weight:700; }
        .topbar-nav { display:flex; gap:4px; }
        .topbar-nav a {
            color:rgba(255,255,255,.8); text-decoration:none;
            padding:6px 14px; border-radius:6px; font-size:13px; font-weight:500;
        }
        .topbar-nav a:hover, .topbar-nav a.active { background:rgba(255,255,255,.2); color:#fff; }
        .container { max-width:1200px; margin:0 auto; padding:24px; }
        .page-title { font-size:20px; font-weight:700; margin-bottom:6px; }
        .page-sub   { font-size:13px; color:var(--muted); margin-bottom:24px; }

        /* WEEK SELECTOR */
        .week-bar {
            background:var(--card); border:1px solid var(--border);
            border-radius:10px; padding:16px 20px;
            display:flex; align-items:center; gap:16px; flex-wrap:wrap;
            margin-bottom:24px;
        }
        .week-bar label { font-size:13px; font-weight:500; color:var(--muted); }
        .week-bar select, .week-bar input {
            border:1px solid var(--border); border-radius:6px;
            padding:7px 10px; font-size:13px;
        }

        /* UPLOAD CARDS */
        .upload-grid { display:grid; grid-template-columns:repeat(3,1fr); gap:20px; margin-bottom:24px; }
        @media(max-width:900px){ .upload-grid { grid-template-columns:1fr; } }

        .upload-card {
            background:var(--card); border:1px solid var(--border);
            border-radius:10px; padding:20px;
        }
        .upload-card .uc-header {
            display:flex; align-items:center; gap:10px; margin-bottom:16px;
        }
        .uc-icon {
            width:40px; height:40px; border-radius:8px;
            display:flex; align-items:center; justify-content:center;
            font-size:18px;
        }
        .uc-icon.spt   { background:#EBF4FF; }
        .uc-icon.ut    { background:#F0FFF4; }
        .uc-icon.andon { background:#FFF5F5; }
        .uc-title { font-size:15px; font-weight:600; }
        .uc-sub   { font-size:12px; color:var(--muted); }

        .drop-zone {
            border:2px dashed var(--border); border-radius:8px;
            padding:24px 16px; text-align:center; cursor:pointer;
            transition:border-color .2s, background .2s;
            margin-bottom:12px;
        }
        .drop-zone:hover { border-color:var(--primary); background:#F0F7FF; }
        .drop-zone.dragging { border-color:var(--primary); background:#E6F0FF; }
        .drop-zone .dz-icon { font-size:28px; margin-bottom:8px; }
        .drop-zone .dz-text { font-size:13px; color:var(--muted); }
        .drop-zone .dz-hint { font-size:11px; color:#A0AEC0; margin-top:4px; }

        .file-name-display {
            font-size:12px; color:var(--primary); font-weight:500;
            min-height:20px; padding:4px 0;
            overflow:hidden; text-overflow:ellipsis; white-space:nowrap;
        }

        /* Progress */
        .progress-wrap { margin-top:8px; }
        .progress-bar  { height:6px; background:var(--border); border-radius:3px; }
        .progress-fill { height:6px; background:var(--secondary); border-radius:3px; width:0%; transition:width .3s; }
        .progress-text { font-size:11px; color:var(--muted); margin-top:4px; }

        /* BUTTONS */
        .btn {
            padding:9px 20px; border-radius:6px; font-size:13px; font-weight:600;
            cursor:pointer; border:none; transition:opacity .15s; width:100%;
        }
        .btn:hover { opacity:.85; }
        .btn-primary { background:var(--primary); color:#fff; }
        .btn-success { background:var(--secondary); color:#fff; }
        .btn-lg { padding:11px 24px; font-size:14px; }

        /* STATUS */
        .msg-success { background:#C6F6D5; color:#276749; padding:12px 16px; border-radius:6px; font-size:13px; font-weight:500; margin-bottom:16px; }
        .msg-error   { background:#FED7D7; color:#9B2C2C; padding:12px 16px; border-radius:6px; font-size:13px; font-weight:500; margin-bottom:16px; }
        .msg-info    { background:#EBF4FF; color:#2B6CB0; padding:12px 16px; border-radius:6px; font-size:13px; font-weight:500; margin-bottom:16px; }

        /* UPLOAD LOG */
        .log-card {
            background:var(--card); border:1px solid var(--border);
            border-radius:10px; overflow:hidden;
        }
        .log-card-header {
            padding:14px 20px; border-bottom:1px solid var(--border);
            font-size:14px; font-weight:600;
        }
        table { width:100%; border-collapse:collapse; font-size:13px; }
        thead th {
            background:#F7FAFC; padding:10px 14px;
            text-align:left; font-size:11px; font-weight:600;
            color:var(--muted); text-transform:uppercase;
            letter-spacing:.5px; border-bottom:1px solid var(--border);
        }
        tbody tr { border-bottom:1px solid var(--border); }
        tbody tr:hover { background:#F7FAFC; }
        tbody td { padding:10px 14px; }
        .badge { display:inline-block; padding:2px 8px; border-radius:999px; font-size:11px; font-weight:600; }
        .badge-green  { background:#C6F6D5; color:#276749; }
        .badge-red    { background:#FED7D7; color:#9B2C2C; }
        .badge-yellow { background:#FEFCBF; color:#744210; }

        /* RULES */
        .rules-card {
            background:var(--card); border:1px solid var(--border);
            border-radius:10px; padding:20px; margin-bottom:24px;
        }
        .rules-card h4 { font-size:14px; font-weight:600; margin-bottom:12px; }
        .rules-card .rule { display:flex; gap:10px; margin-bottom:8px; font-size:13px; }
        .rules-card .rule-icon { font-size:16px; flex-shrink:0; }
        .rules-card .rule-text { color:var(--muted); }
        .rules-card .rule-text strong { color:var(--text); }
    </style>
</head>
<body>

<div class="topbar">
    <div class="topbar-brand">
        <span class="logo">📊 OEE</span>
    </div>
    <div class="topbar-nav">
        <a href="_Default.aspx">Dashboard</a>
        <a href="_Upload.aspx" class="active">Upload Data</a>
        <a href="_Report.aspx">Weekly Report</a>
    </div>
</div>

<div class="container">
    <form id="frmUpload" runat="server" enctype="multipart/form-data">

        <div class="page-title">Upload Weekly Production Data</div>
        <div class="page-sub">Upload SPT, UT (iTAC), and Andon files for weekly OEE calculation</div>

        <!-- MESSAGES -->
        <asp:Label ID="lblMsg" runat="server" Visible="false" />

        <!-- WEEK SELECTOR -->
        <div class="week-bar">
            <label>Year</label>
            <asp:DropDownList ID="ddlYear" runat="server" />
            <label>Week Number</label>
            <asp:DropDownList ID="ddlWeek" runat="server" />
            <label style="font-size:12px;color:var(--muted)">
                Files will be tagged to the selected week
            </label>
        </div>

        <!-- UPLOAD RULES -->
        <div class="rules-card">
            <h4>📋 File Requirements</h4>
            <div class="rule">
                <span class="rule-icon">📗</span>
                <div class="rule-text"><strong>SPT (LDS):</strong> Excel .xlsx — columns: Year, Month, Weeknum, Shift, Line Name, SPT, DT, UT, Good Parts, Bad Parts</div>
            </div>
            <div class="rule">
                <span class="rule-icon">📘</span>
                <div class="rule-text"><strong>UT (iTAC):</strong> Excel .xlsx — columns: Year, Month, Week, DMH, Serial no., Station desc., State (Pass/Fail)</div>
            </div>
            <div class="rule">
                <span class="rule-icon">📕</span>
                <div class="rule-text"><strong>Andon:</strong> Excel .xlsx — columns: Year, Month, Week, Node Name, Issue, BD (hours), Period Norm</div>
            </div>
        </div>

        <!-- UPLOAD CARDS -->
        <div class="upload-grid">

            <!-- SPT -->
            <div class="upload-card">
                <div class="uc-header">
                    <div class="uc-icon spt">📗</div>
                    <div>
                        <div class="uc-title">SPT — Scheduled Production Time</div>
                        <div class="uc-sub">Source: LDS system</div>
                    </div>
                </div>
                <div class="drop-zone" id="dropSPT" onclick="document.getElementById('<%= fuSPT.ClientID %>').click()">
                    <div class="dz-icon">📂</div>
                    <div class="dz-text">Click or drag & drop</div>
                    <div class="dz-hint">Accepted: .xlsx</div>
                    <asp:FileUpload ID="fuSPT" runat="server" Style="display:none" accept=".xlsx"
                        onchange="showFileName(this,'fileSPT')" />
                </div>
                <div class="file-name-display" id="fileSPT">No file selected</div>
                <asp:Button ID="btnUploadSPT" runat="server" Text="Upload SPT File"
                    CssClass="btn btn-primary" OnClick="btnUploadSPT_Click" Style="margin-top:10px" />
            </div>

            <!-- UT -->
            <div class="upload-card">
                <div class="uc-header">
                    <div class="uc-icon ut">📘</div>
                    <div>
                        <div class="uc-title">UT — Unit Test (iTAC)</div>
                        <div class="uc-sub">Source: iTAC MES system</div>
                    </div>
                </div>
                <div class="drop-zone" id="dropUT" onclick="document.getElementById('<%= fuUT.ClientID %>').click()">
                    <div class="dz-icon">📂</div>
                    <div class="dz-text">Click or drag & drop</div>
                    <div class="dz-hint">Accepted: .xlsx</div>
                    <asp:FileUpload ID="fuUT" runat="server" Style="display:none" accept=".xlsx"
                        onchange="showFileName(this,'fileUT')" />
                </div>
                <div class="file-name-display" id="fileUT">No file selected</div>
                <asp:Button ID="btnUploadUT" runat="server" Text="Upload UT File"
                    CssClass="btn btn-primary" OnClick="btnUploadUT_Click" Style="margin-top:10px" />
            </div>

            <!-- ANDON -->
            <div class="upload-card">
                <div class="uc-header">
                    <div class="uc-icon andon">📕</div>
                    <div>
                        <div class="uc-title">Andon — Downtime Events</div>
                        <div class="uc-sub">Source: Andon system</div>
                    </div>
                </div>
                <div class="drop-zone" id="dropAndon" onclick="document.getElementById('<%= fuAndon.ClientID %>').click()">
                    <div class="dz-icon">📂</div>
                    <div class="dz-text">Click or drag & drop</div>
                    <div class="dz-hint">Accepted: .xlsx</div>
                    <asp:FileUpload ID="fuAndon" runat="server" Style="display:none" accept=".xlsx"
                        onchange="showFileName(this,'fileAndon')" />
                </div>
                <div class="file-name-display" id="fileAndon">No file selected</div>
                <asp:Button ID="btnUploadAndon" runat="server" Text="Upload Andon File"
                    CssClass="btn btn-primary" OnClick="btnUploadAndon_Click" Style="margin-top:10px" />
            </div>

        </div>

        <!-- BULK ACTION -->
        <div style="text-align:center; margin-bottom:24px;">
            <asp:Button ID="btnCalcOEE" runat="server" Text="⟳ Calculate OEE After Upload"
                CssClass="btn btn-success btn-lg" OnClick="btnCalcOEE_Click"
                Style="width:auto; min-width:280px;" />
        </div>

        <!-- UPLOAD LOG -->
        <div class="log-card">
            <div class="log-card-header">Recent Upload History (Last 20)</div>
            <asp:GridView ID="gvLog" runat="server"
                AutoGenerateColumns="false"
                GridLines="None"
                EmptyDataText="No uploads yet.">
                <Columns>
                    <asp:BoundField DataField="UploadDate"   HeaderText="Date"     DataFormatString="{0:dd/MM/yyyy HH:mm}" />
                    <asp:BoundField DataField="FileType"     HeaderText="Type"     />
                    <asp:BoundField DataField="FileName"     HeaderText="File"     />
                    <asp:BoundField DataField="YearNum"      HeaderText="Year"     />
                    <asp:BoundField DataField="WeekNum"      HeaderText="Week"     />
                    <asp:BoundField DataField="RowsInserted" HeaderText="Rows"     />
                    <asp:TemplateField HeaderText="Status">
                        <ItemTemplate>
                            <span class='badge <%# If(Eval("Status").ToString() = "Success", "badge-green", "badge-red") %>'>
                                <%# Eval("Status") %>
                            </span>
                        </ItemTemplate>
                    </asp:TemplateField>
                    <asp:BoundField DataField="UploadedBy"   HeaderText="By"       />
                </Columns>
            </asp:GridView>
        </div>

    </form>
</div>

<script>
function showFileName(input, displayId) {
    var el = document.getElementById(displayId);
    if (el && input.files && input.files.length > 0) {
        el.textContent = '📎 ' + input.files[0].name;
    }
}

// Drag and drop support
['dropSPT','dropUT','dropAndon'].forEach(function(id) {
    var zone = document.getElementById(id);
    if (!zone) return;
    zone.addEventListener('dragover', function(e) {
        e.preventDefault(); zone.classList.add('dragging');
    });
    zone.addEventListener('dragleave', function() {
        zone.classList.remove('dragging');
    });
    zone.addEventListener('drop', function(e) {
        e.preventDefault(); zone.classList.remove('dragging');
        var fileInput = zone.querySelector('input[type=file]');
        var display   = zone.nextElementSibling;
        if (fileInput && e.dataTransfer.files.length > 0) {
            var dt = new DataTransfer();
            dt.items.add(e.dataTransfer.files[0]);
            fileInput.files = dt.files;
            display.textContent = '📎 ' + e.dataTransfer.files[0].name;
        }
    });
});
</script>

</body>
</html>
