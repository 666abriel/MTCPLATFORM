<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="user.aspx.vb"
    Inherits="WebCRUD.user" ClientIDMode="Static"
    EnableEventValidation="false" MaintainScrollPositionOnPostBack="true" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>User Management</title>
    <script>
        (function () {
            var t = localStorage.getItem('mfg-theme') || 'light';
            var h = document.documentElement;
            h.setAttribute('data-theme', t);
            h.style.background = t === 'dark' ? '#0a0f1e' : '#f0f4f8';
            h.style.colorScheme = t === 'dark' ? 'dark' : 'light';
        })();
    </script>
    <link href="../../Assets/css/bootstrap.min.css" rel="stylesheet" />
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" />
    <link rel="preconnect" href="https://fonts.googleapis.com" />
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin="true" />
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@300;400;500;600;700&family=JetBrains+Mono:wght@400;500&display=swap" rel="stylesheet" />
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons/font/bootstrap-icons.css" />
    <link rel="stylesheet" href="../../Assets/css/mfg-theme.css" />
    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/xlsx/0.18.5/xlsx.full.min.js"></script>
    <style>
        html, body { transition: background .25s ease, color .25s ease !important; }

        /* add form slide panel */
        .add-panel {
            background: var(--bg-surface);
            border: 1px solid var(--border);
            border-radius: var(--r-md);
            box-shadow: var(--sh-sm);
            margin-bottom: 12px;
            overflow: hidden;
            max-height: 0; opacity: 0;
            transition: max-height .35s cubic-bezier(.4,0,.2,1), opacity .25s ease;
        }
        .add-panel.open { max-height: 280px; opacity: 1; }
        .add-panel-hdr {
            padding: 11px 16px; border-bottom: 1px solid var(--border);
            display: flex; align-items: center; justify-content: space-between;
        }
        .add-panel-title {
            font-size: 13.5px; font-weight: 700; color: var(--tx-pri);
            display: flex; align-items: center; gap: 8px;
        }
        .add-panel-title i { color: var(--accent); }
        .add-panel-body { padding: 16px; }
        .mbtn-x {
            background: none; border: none; cursor: pointer;
            color: var(--tx-muted); font-size: 17px; padding: 2px 6px;
            border-radius: 6px; transition: all .15s; line-height: 1;
        }
        .mbtn-x:hover { color: var(--tx-pri); background: var(--bg-surface2); }

        /* form grid */
        .user-fgrid {
            display: grid;
            grid-template-columns: 1fr 1fr 1fr 1fr;
            gap: 12px; align-items: end;
        }
        @media(max-width:900px){ .user-fgrid { grid-template-columns: 1fr 1fr; } }
        @media(max-width:600px){ .user-fgrid { grid-template-columns: 1fr; } }
        .fld label {
            display: block; font-size: 10.5px; font-weight: 700;
            color: var(--tx-muted); text-transform: uppercase;
            letter-spacing: .06em; margin-bottom: 5px;
        }
        .fld input, .fld select {
            width: 100%; padding: 8px 11px;
            border: 1px solid var(--border); border-radius: var(--r-sm);
            background: var(--bg-surface2); color: var(--tx-pri);
            font-size: 13px; font-family: var(--font);
            outline: none; transition: border-color .18s, box-shadow .18s;
        }
        .fld input:focus, .fld select:focus {
            border-color: var(--accent); box-shadow: 0 0 0 3px rgba(0,212,170,.1);
        }
        [data-theme="dark"] .fld input, [data-theme="dark"] .fld select { background: var(--bg-surface2); }
        [data-theme="dark"] .fld select option { background: #1a2235; }

        /* role badge */
        .role-badge {
            display: inline-flex; align-items: center; gap: 4px;
            padding: 3px 9px; border-radius: 100px;
            font-size: 11px; font-weight: 700; white-space: nowrap;
        }
        .rb-admin  { background: rgba(239,68,68,.12);  color: var(--danger); }
        .rb-eng    { background: rgba(0,151,255,.12);   color: var(--accent-2); }
        .rb-tech   { background: rgba(245,158,11,.12);  color: #f59e0b; }
        .rb-op     { background: rgba(148,163,184,.12); color: var(--tx-sec); }
        .rb-method { background: rgba(139,92,246,.12);  color: #8b5cf6; }
        .rb-quality{ background: rgba(0,212,170,.12);   color: var(--accent); }

        /* table */
        .tbl-wrap { overflow-x: auto; max-height: 65vh; }
        .eq-tbl { width: 100%; border-collapse: collapse; font-size: 12px; }
        .eq-tbl thead th {
            background: var(--thead-bg) !important;
            color: var(--tx-muted); font-weight: 700; font-size: 10.5px;
            text-transform: uppercase; letter-spacing: .05em;
            padding: 10px 12px; white-space: nowrap;
            position: sticky; top: 0; z-index: 5;
            border-bottom: 2px solid var(--border); text-align: center;
        }
        .eq-tbl tbody td {
            padding: 9px 12px; border-bottom: 1px solid var(--border);
            color: var(--tx-pri); vertical-align: middle; text-align: center;
        }
        .eq-tbl tbody tr:nth-child(odd) { background: var(--stripe); }
        .eq-tbl tbody tr:hover { background: var(--row-hover) !important; }
        .eq-tbl tbody tr:last-child td { border-bottom: none; }
        .action-buttons { display: flex; gap: 4px; justify-content: center; }

        /* inline edit inputs */
        .eq-tbl input.form-control-sm, .eq-tbl select.form-select-sm {
            padding: 5px 8px; font-size: 12px; border-radius: var(--r-sm);
            border: 1px solid var(--border); background: var(--bg-surface2);
            color: var(--tx-pri); width: 100%; min-width: 110px; outline: none;
        }
        .eq-tbl input.form-control-sm:focus, .eq-tbl select.form-select-sm:focus {
            border-color: var(--accent); box-shadow: 0 0 0 2px rgba(0,212,170,.1);
        }

        /* password cell mask */
        .pw-mask { font-family: var(--font-mono); letter-spacing: 2px; color: var(--tx-muted); }
    </style>
</head>
<body>
<form id="form1" runat="server">
    <asp:ScriptManager ID="ScriptManager1" runat="server"></asp:ScriptManager>
    <iframe src="../../Controls/header.aspx" class="header-frame" id="headerFrame"></iframe>

    <!-- TOAST -->
    <div class="toast-container">
        <div id="successToast" class="toast toast-success" role="alert" aria-live="assertive" aria-atomic="true">
            <div class="toast-header"><i class="fas fa-check-circle text-success me-2"></i><strong class="me-auto">Success</strong><button type="button" class="btn-close" data-bs-dismiss="toast"></button></div>
            <div class="toast-body" id="successMessage">Operation completed successfully!</div>
        </div>
        <div id="errorToast" class="toast toast-error" role="alert" aria-live="assertive" aria-atomic="true">
            <div class="toast-header"><i class="fas fa-exclamation-circle text-danger me-2"></i><strong class="me-auto">Error</strong><button type="button" class="btn-close" data-bs-dismiss="toast"></button></div>
            <div class="toast-body" id="errorMessage">An error occurred!</div>
        </div>
    </div>

    <div class="content-wrapper">
        <div class="container-fluid">

            <!-- Breadcrumb -->
            <div class="breadcrumb-card">
                <div class="breadcrumb-wrapper">
                    <nav aria-label="breadcrumb">
                        <ol class="breadcrumb">
                            <li class="breadcrumb-item"><a href="../Home/home.aspx"><i class="bi bi-house-fill"></i> Home</a></li>
                            <li class="breadcrumb-item active">User Management</li>
                        </ol>
                    </nav>
                </div>
                <div class="breadcrumb-actions">
                    <button type="button" class="btn btn-success" onclick="toggleAddPanel()">
                        <i class="bi bi-person-plus-fill"></i> Add User
                    </button>
                    
                </div>
            </div>

            <!-- ADD USER PANEL (slide in) -->
            <div class="add-panel" id="addPanel">
                <div class="add-panel-hdr">
                    <div class="add-panel-title"><i class="bi bi-person-plus-fill"></i> Add New User</div>
                    <button type="button" class="mbtn-x" onclick="closeAddPanel()"><i class="bi bi-x-lg"></i></button>
                </div>
                <div class="add-panel-body">
                    <div class="user-fgrid">
                        <div class="fld">
                            <label>Full Name</label>
                            <asp:TextBox ID="txtName" runat="server" placeholder="Enter full name" />
                        </div>
                        <div class="fld">
                            <label>Username (SESA ID)</label>
                            <asp:TextBox ID="txtUsername" runat="server" placeholder="e.g. SESA123456" />
                        </div>
                        <div class="fld">
                            <label>Role</label>
                            <asp:DropDownList ID="ddlRole" runat="server">
                                <asp:ListItem Value="">-- Select Role --</asp:ListItem>
                                <asp:ListItem Value="1">Administrator</asp:ListItem>
                                <asp:ListItem Value="2">Engineer</asp:ListItem>
                                <asp:ListItem Value="3">Technician</asp:ListItem>
                                <asp:ListItem Value="4">Operator</asp:ListItem>
                                <asp:ListItem Value="5">Method</asp:ListItem>
                                <asp:ListItem Value="6">Quality</asp:ListItem>
                                <asp:ListItem Value="7">MTC Engineer</asp:ListItem>
                            </asp:DropDownList>
                        </div>
                        <div class="fld">
                            <label>Password</label>
                            <asp:TextBox ID="txtPassword" runat="server" TextMode="Password" placeholder="Enter password" />
                        </div>
                    </div>
                    <div style="margin-top:14px;display:flex;gap:8px;justify-content:flex-end;border-top:1px solid var(--border);padding-top:12px;">
                        <button type="button" class="btn btn-secondary" onclick="closeAddPanel()"><i class="bi bi-x"></i> Cancel</button>
                        <asp:Button ID="btnAdd" runat="server" Text="Add User" CssClass="btn btn-success" OnClick="btnAdd_Click" />
                        <asp:Button ID="btnClear" runat="server" Text="Clear" CssClass="btn btn-secondary" OnClick="btnClear_Click" CausesValidation="false" />
                    </div>
                </div>
            </div>

            <!-- USER TABLE -->
            <div class="content-card mt-3">
                <div class="table-toolbar">
                    <div class="table-toolbar-title"><h3 class="content-card-title" style="margin-bottom: 0;"><i class="bi bi-people-fill"></i> User List</h3></div>
                    <div class="table-toolbar-actions">
                        <button type="button" class="btn btn-export btn-sm" onclick="exportGridToExcel('gvUsers','UserList')">
                            <i class="bi bi-file-earmark-excel"></i> Export
                        </button>
                    </div>
                </div>
                <div class="gridview-container">
                    <asp:GridView ID="gvUsers" runat="server"
                        CssClass="table table-striped table-bordered table-hover" Width="100%"
                        AutoGenerateColumns="False"
                        DataKeyNames="ID"
                        OnRowEditing="gvUsers_RowEditing"
                        OnRowCancelingEdit="gvUsers_RowCancelingEdit"
                        OnRowUpdating="gvUsers_RowUpdating"
                        OnRowDeleting="gvUsers_RowDeleting"
                        OnRowDataBound="gvUsers_RowDataBound"
                        OnPreRender="gvUsers_PreRender"
                        UseAccessibleHeader="true"
                        EmptyDataText="No users found.">
                        <Columns>
                            <asp:TemplateField HeaderText="Name" ItemStyle-CssClass="tl">
                                <ItemTemplate><%# Eval("Name") %></ItemTemplate>
                                <EditItemTemplate>
                                    <asp:TextBox ID="txtEditName" runat="server" CssClass="form-control-sm"
                                        Text='<%# Bind("Name") %>' MaxLength="100" />
                                </EditItemTemplate>
                            </asp:TemplateField>

                            <asp:BoundField DataField="username" HeaderText="Username" ReadOnly="True" />

                            <asp:TemplateField HeaderText="Role">
                                <ItemTemplate><%# GetRoleText(Eval("Level_ID")) %></ItemTemplate>
                                <EditItemTemplate>
                                    <asp:DropDownList ID="ddlEditRole" runat="server" CssClass="form-select-sm" />
                                </EditItemTemplate>
                            </asp:TemplateField>

                            <asp:TemplateField HeaderText="Password">
                                <ItemTemplate><span class="pw-mask">••••••••</span></ItemTemplate>
                                <EditItemTemplate>
                                    <asp:TextBox ID="txtEditPassword" runat="server"
                                        CssClass="form-control-sm" TextMode="Password"
                                        MaxLength="100" placeholder="Leave blank = no change" />
                                </EditItemTemplate>
                            </asp:TemplateField>

                            <asp:TemplateField HeaderText="Actions" ItemStyle-Width="180px">
                                <ItemTemplate>
                                    <div class="action-buttons">
                                        <asp:Button ID="btnEdit" runat="server" Text="Edit"
                                            CommandName="Edit" CssClass="btn btn-warning btn-sm" CausesValidation="false" />
                                        <asp:Button ID="btnDelete" runat="server" Text="Del"
                                            CommandName="Delete" CssClass="btn btn-danger btn-sm"
                                            OnClientClick="return confirm('Delete this user?');" CausesValidation="false" />
                                    </div>
                                </ItemTemplate>
                                <EditItemTemplate>
                                    <div class="action-buttons">
                                        <asp:Button ID="btnUpdate" runat="server" Text="Save"
                                            CommandName="Update" CssClass="btn btn-success btn-sm" CausesValidation="false" />
                                        <asp:Button ID="btnCancelEdit" runat="server" Text="✕"
                                            CommandName="Cancel" CssClass="btn btn-secondary btn-sm" CausesValidation="false" />
                                    </div>
                                </EditItemTemplate>
                            </asp:TemplateField>
                        </Columns>
                    </asp:GridView>
                </div>
            </div>

        </div>
    </div>
</form>

<script src="../../Assets/js/bootstrap.bundle.min.js"></script>
<script>
    /* ── THEME ── */
    var THEME_KEY = 'mfg-theme';
    function applyTheme(t) {
        var h = document.documentElement;
        h.setAttribute('data-theme', t);
        h.style.background = t === 'dark' ? '#0a0f1e' : '#f0f4f8';
        h.style.colorScheme = t === 'dark' ? 'dark' : 'light';
        localStorage.setItem(THEME_KEY, t);
    }
    try { var _bc = new BroadcastChannel('mfg-theme-channel'); _bc.onmessage = function (e) { if (e.data && e.data.theme) applyTheme(e.data.theme); }; } catch (e) { }
    window.addEventListener('message', function (e) { if (e.data && e.data.type === 'themeChange') applyTheme(e.data.theme); });
    window.addEventListener('storage', function (e) { if (e.key === THEME_KEY && e.newValue) applyTheme(e.newValue); });

    /* ── HEADER ── */
    window.addEventListener('load', function () {
        var hf = document.getElementById('headerFrame');
        if (hf && hf.contentWindow)
            hf.contentWindow.postMessage({ type: 'setHeaderInfo', title: 'User Management', icon: 'bi bi-people-fill' }, '*');
        updateRowCount();
    });

    /* ── ADD PANEL ── */
    function toggleAddPanel() {
        var p = document.getElementById('addPanel');
        p.classList.contains('open') ? closeAddPanel() : p.classList.add('open');
    }
    function closeAddPanel() {
        document.getElementById('addPanel').classList.remove('open');
    }

    /* ── ROW COUNT ── */
    function updateRowCount() {
        var el = document.getElementById('userRowCount');
        var tbl = document.querySelector('#gvUsers tbody');
        if (el && tbl) el.textContent = tbl.querySelectorAll('tr').length + ' user(s)';
    }

    /* ── TOAST ── */
    function showToast(type, msg) {
        var el = document.getElementById(type === 'success' ? 'successToast' : 'errorToast');
        var mg = document.getElementById(type === 'success' ? 'successMessage' : 'errorMessage');
        if (!el || !mg) return; mg.textContent = msg;
        if (typeof bootstrap !== 'undefined') new bootstrap.Toast(el, { autohide: true, delay: 3500 }).show();
    }
    window.showToast = showToast;

    /* ── EXPORT ── */
    function exportGridToExcel(id, name) {
        if (typeof XLSX === 'undefined') { showToast('error', 'XLSX not loaded.'); return; }
        var el = document.getElementById(id);
        var tbl = el ? (el.tagName === 'TABLE' ? el : el.querySelector('table')) : null;
        if (!tbl) { showToast('error', 'Table not found.'); return; }
        var clone = tbl.cloneNode(true);
        /* mask passwords in export */
        clone.querySelectorAll('.pw-mask').forEach(function (c) { c.textContent = '********'; });
        var wb = XLSX.utils.book_new();
        XLSX.utils.book_append_sheet(wb, XLSX.utils.table_to_sheet(clone), 'Users');
        XLSX.writeFile(wb, name + '_' + new Date().toISOString().slice(0, 10) + '.xlsx');
    }
</script>
</body>
</html>
