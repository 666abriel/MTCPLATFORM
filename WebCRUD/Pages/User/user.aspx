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
    <script src="https://cdnjs.cloudflare.com/ajax/libs/xlsx/0.18.5/xlsx.full.min.js"></script>
    <style>
        html,body{transition:background .25s,color .25s!important;}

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
        .ls-hero-title{font-size:clamp(36px,2.5vw,22px);font-weight:800;color:#fff;letter-spacing:-.5px;line-height:1;margin-top:10px;}
        .ls-hero-title span{background:linear-gradient(90deg,#818cf8,#a78bfa);
          -webkit-background-clip:text;-webkit-text-fill-color:transparent}
        .ls-hero-sub{font-size:11px;color:#64748b;margin-top:3px;font-family:'JetBrains Mono',monospace}
        .ls-hero .breadcrumb-actions{position:relative;z-index:1;display:flex;align-items:center;gap:8px;}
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

        /* ── ADD PANEL (slide) ── */
        .add-panel{background:var(--bg-surface);border:1px solid var(--border);
          border-radius:var(--r-md);box-shadow:var(--sh-sm);margin-bottom:12px;
          overflow:hidden;max-height:0;opacity:0;
          transition:max-height .35s cubic-bezier(.4,0,.2,1),opacity .25s ease;}
        .add-panel.open{max-height:300px;opacity:1;}
        .add-panel-hdr{padding:11px 16px;border-bottom:1px solid var(--border);
          display:flex;align-items:center;justify-content:space-between;}
        .add-panel-title{font-size:13.5px;font-weight:700;color:var(--tx-pri);
          display:flex;align-items:center;gap:8px;}
        .add-panel-title i{color:var(--accent);}
        .add-panel-body{padding:16px;}
        .mbtn-x{background:none;border:none;cursor:pointer;color:var(--tx-muted);
          font-size:17px;padding:2px 6px;border-radius:6px;transition:all .15s;line-height:1;}
        .mbtn-x:hover{color:var(--tx-pri);background:var(--bg-surface2);}

        /* ── ADD FORM GRID ── */
        .user-fgrid{display:grid;grid-template-columns:repeat(4,1fr);gap:12px;align-items:end;}
        @media(max-width:900px){.user-fgrid{grid-template-columns:1fr 1fr;}}
        @media(max-width:600px){.user-fgrid{grid-template-columns:1fr;}}
        .fld label{display:block;font-size:10.5px;font-weight:700;color:var(--tx-muted);
          text-transform:uppercase;letter-spacing:.06em;margin-bottom:5px;}
        .fld input,.fld select{width:100%;padding:8px 11px;border:1px solid var(--border);
          border-radius:var(--r-sm);background:var(--bg-surface2);color:var(--tx-pri);
          font-size:13px;font-family:var(--font);outline:none;
          transition:border-color .18s,box-shadow .18s;}
        .fld input:focus,.fld select:focus{border-color:var(--accent);box-shadow:0 0 0 3px rgba(0,212,170,.1);}
        [data-theme="dark"] .fld select option{background:#1a2235;}

        /* ── ROLE BADGE ── */
        .role-badge{display:inline-flex;align-items:center;gap:4px;padding:3px 9px;
          border-radius:100px;font-size:11px;font-weight:700;white-space:nowrap;}
        .rb-admin {background:rgba(239,68,68,.12); color:var(--danger);}
        .rb-eng   {background:rgba(0,151,255,.12);  color:var(--accent-2);}
        .rb-tech  {background:rgba(245,158,11,.12); color:#f59e0b;}
        .rb-op    {background:rgba(148,163,184,.12);color:var(--tx-sec);}
        .rb-method{background:rgba(139,92,246,.12); color:#8b5cf6;}
        .rb-quality{background:rgba(0,212,170,.12); color:var(--accent);}

        /* ── TABLE ── */
        .eq-tbl{width:100%;border-collapse:collapse;font-size:12px;}
        .eq-tbl thead th{background:var(--thead-bg)!important;color:var(--tx-muted);
          font-weight:700;font-size:10.5px;text-transform:uppercase;letter-spacing:.05em;
          padding:10px 12px;white-space:nowrap;position:sticky;top:0;z-index:5;
          border-bottom:2px solid var(--border);text-align:center;}
        .eq-tbl tbody td{padding:9px 12px;border-bottom:1px solid var(--border);
          color:var(--tx-pri);vertical-align:middle;text-align:center;}
        .eq-tbl tbody tr:nth-child(odd){background:var(--stripe);}
        .eq-tbl tbody tr:hover{background:var(--row-hover)!important;}
        .eq-tbl tbody tr:last-child td{border-bottom:none;}
        .action-buttons{display:flex;gap:4px;justify-content:center;}
        .eq-tbl input.form-control-sm,.eq-tbl select.form-select-sm{padding:5px 8px;font-size:12px;
          border-radius:var(--r-sm);border:1px solid var(--border);background:var(--bg-surface2);
          color:var(--tx-pri);width:100%;min-width:110px;outline:none;}
        .eq-tbl input.form-control-sm:focus,.eq-tbl select.form-select-sm:focus{border-color:var(--accent);box-shadow:0 0 0 2px rgba(0,212,170,.1);}
        .pw-mask{font-family:var(--font-mono);letter-spacing:2px;color:var(--tx-muted);}
    </style>
</head>
<body>
<form id="form1" runat="server">
    <asp:ScriptManager ID="ScriptManager1" runat="server"/>
    <iframe src="../../Controls/header.aspx" class="header-frame" id="headerFrame" style="display:none;"></iframe>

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

            <!-- LS-HERO -->
            <div class="ls-hero">
                <div class="ls-hero-left">
                    <div class="ls-hero-tag">Admin · Users</div>
                    <div class="ls-hero-title">User <span>Management</span></div>
                    <div id="cpHeroTime">Ready</div>
                </div>
                <div class="breadcrumb-actions">
                    <button type="button" class="btn-link-action btn-add" onclick="toggleAddPanel()">
                        <i class="bi bi-person-plus-fill"></i> Add User
                    </button>
                </div>
            </div>

            <!-- WORK INSTRUCTIONS -->
            <div class="accordion-card">
                <div class="accordion accordion-flush" id="instructionAccordion">
                    <div class="accordion-item">
                        <h2 class="accordion-header">
                            <button class="accordion-button collapsed" type="button"
                                data-bs-toggle="collapse" data-bs-target="#instructionCollapse"
                                aria-expanded="false" aria-controls="instructionCollapse">
                                <span class="accordion-icon"><i class="fas fa-info"></i></span>
                                Work Instructions
                            </button>
                        </h2>
                        <div id="instructionCollapse" class="accordion-collapse collapse"
                            data-bs-parent="#instructionAccordion">
                            <div class="accordion-body">
                                <span class="fw-bold">Step-by-step guide:</span>
                                <ul class="instruction-list">
                                    <li><span class="badge-info">Step 1</span> Click <strong>Add User</strong> to open the add form, fill in Name, Username, Role, and Password</li>
                                    <li><span class="badge-info">Step 2</span> Use <strong>Filter</strong> to search users by Name, Username, or Role</li>
                                    <li><span class="badge-info">Step 3</span> Click <strong>Edit</strong> on any row to modify user details inline</li>
                                    <li><span class="badge-info">Step 4</span> Click <strong>Save</strong> to confirm edits or <strong>✕</strong> to cancel</li>
                                    <li><span class="badge-info">Step 5</span> Click <strong>Del</strong> to delete a user (confirmation required)</li>
                                    <li><span class="badge-info">Note</span> Leave password blank when editing to keep existing password unchanged</li>
                                </ul>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- ADD USER PANEL -->
            <div class="add-panel" id="addPanel">
                <div class="add-panel-hdr">
                    <div class="add-panel-title"><i class="bi bi-person-plus-fill"></i> Add New User</div>
                    <button type="button" class="mbtn-x" onclick="closeAddPanel()"><i class="bi bi-x-lg"></i></button>
                </div>
                <div class="add-panel-body">
                    <div class="user-fgrid">
                        <div class="fld">
                            <label>Full Name</label>
                            <asp:TextBox ID="txtName" runat="server" placeholder="Enter full name"/>
                        </div>
                        <div class="fld">
                            <label>Username (SESA ID)</label>
                            <asp:TextBox ID="txtUsername" runat="server" placeholder="e.g. SESA123456"/>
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
                            <asp:TextBox ID="txtPassword" runat="server" TextMode="Password" placeholder="Enter password"/>
                        </div>
                    </div>
                    <div style="margin-top:14px;display:flex;gap:8px;justify-content:flex-end;border-top:1px solid var(--border);padding-top:12px;">
                        <button type="button" class="btn btn-secondary" onclick="closeAddPanel()">Cancel</button>
                        <asp:Button ID="btnClear" runat="server" Text="Clear" CssClass="btn btn-secondary" OnClick="btnClear_Click" CausesValidation="false"/>
                        <asp:Button ID="btnAdd" runat="server" Text="Add User" CssClass="btn btn-success" OnClick="btnAdd_Click"/>
                    </div>
                </div>
            </div>

            <!-- FILTER CARD -->
            <div class="content-card" style="margin-bottom:10px;">
                <div class="table-toolbar">
                    <div class="table-toolbar-title">
                        <h3 class="content-card-title"><i class="bi bi-search"></i> Filter Users</h3>
                    </div>
                </div>
                <div class="filter-section">
                    <div class="filter-group" style="flex:0 0 160px;">
                        <label>Filter by</label>
                        <asp:DropDownList ID="ddlFilterBy" runat="server" CssClass="form-select"
                            AutoPostBack="false">
                            <asp:ListItem Value="name">Name</asp:ListItem>
                            <asp:ListItem Value="username">Username</asp:ListItem>
                            <asp:ListItem Value="role">Role</asp:ListItem>
                        </asp:DropDownList>
                    </div>
                    <div class="filter-group" id="wrapKeyword">
                        <label>Keyword</label>
                        <asp:TextBox ID="txtFilterKeyword" runat="server" CssClass="form-control"
                            placeholder="Search..."/>
                    </div>
                    <div class="filter-group" id="wrapRole" style="display:none">
                        <label>Role</label>
                        <asp:DropDownList ID="ddlFilterRole" runat="server" CssClass="form-select">
                            <asp:ListItem Value="">-- All Roles --</asp:ListItem>
                            <asp:ListItem Value="1">Administrator</asp:ListItem>
                            <asp:ListItem Value="2">Engineer</asp:ListItem>
                            <asp:ListItem Value="3">Technician</asp:ListItem>
                            <asp:ListItem Value="4">Operator</asp:ListItem>
                            <asp:ListItem Value="5">Method</asp:ListItem>
                            <asp:ListItem Value="6">Quality</asp:ListItem>
                            <asp:ListItem Value="7">MTC Engineer</asp:ListItem>
                        </asp:DropDownList>
                    </div>
                    <div class="filter-group" style="flex:0 0 auto;align-self:flex-end;">
                        <asp:Button ID="btnFilter" runat="server" Text="Search"
                            CssClass="btn btn-primary" OnClick="btnFilter_Click"/>
                        <asp:Button ID="btnFilterClear" runat="server" Text="Clear"
                            CssClass="btn btn-secondary ms-2" OnClick="btnFilterClear_Click"
                            CausesValidation="false"/>
                    </div>
                </div>
            </div>

            <!-- USER TABLE -->
            <div class="content-card">
                <div class="table-toolbar">
                    <div class="table-toolbar-title">
                        <h3 class="content-card-title" style="margin-bottom:0">
                            <i class="bi bi-people-fill"></i> User List
                            <span id="userRowCount" style="font-size:11px;font-weight:400;color:var(--tx-muted);margin-left:6px;"></span>
                        </h3>
                    </div>
                    <div class="table-toolbar-actions">
                        <button type="button" class="btn btn-export btn-sm"
                            onclick="exportGridToExcel('gvUsers','UserList')">
                            <i class="bi bi-file-earmark-excel"></i> Export
                        </button>
                    </div>
                </div>
                <div class="gridview-container">
                    <asp:GridView ID="gvUsers" runat="server"
                        CssClass="table table-striped table-bordered table-hover" Width="100%"
                        AutoGenerateColumns="False" DataKeyNames="ID"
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
                                        Text='<%# Bind("Name") %>' MaxLength="100"/>
                                </EditItemTemplate>
                            </asp:TemplateField>

                            <asp:BoundField DataField="username" HeaderText="Username" ReadOnly="True"/>

                            <asp:TemplateField HeaderText="Role">
                                <ItemTemplate><%# GetRoleText(Eval("Level_ID")) %></ItemTemplate>
                                <EditItemTemplate>
                                    <asp:DropDownList ID="ddlEditRole" runat="server" CssClass="form-select-sm"/>
                                </EditItemTemplate>
                            </asp:TemplateField>

                            <asp:TemplateField HeaderText="Password">
                                <ItemTemplate><span class="pw-mask">••••••••</span></ItemTemplate>
                                <EditItemTemplate>
                                    <asp:TextBox ID="txtEditPassword" runat="server"
                                        CssClass="form-control-sm" TextMode="Password"
                                        MaxLength="100" placeholder="Blank = no change"/>
                                </EditItemTemplate>
                            </asp:TemplateField>

                            <asp:TemplateField HeaderText="Actions" ItemStyle-Width="170px">
                                <ItemTemplate>
                                    <div class="action-buttons">
                                        <asp:Button ID="btnEdit" runat="server" Text="Edit"
                                            CommandName="Edit" CssClass="btn btn-warning btn-sm" CausesValidation="false"/>
                                        <asp:Button ID="btnDelete" runat="server" Text="Del"
                                            CommandName="Delete" CssClass="btn btn-danger btn-sm"
                                            OnClientClick="return confirm('Delete this user?');" CausesValidation="false"/>
                                    </div>
                                </ItemTemplate>
                                <EditItemTemplate>
                                    <div class="action-buttons">
                                        <asp:Button ID="btnUpdate" runat="server" Text="Save"
                                            CommandName="Update" CssClass="btn btn-success btn-sm" CausesValidation="false"/>
                                        <asp:Button ID="btnCancelEdit" runat="server" Text="✕"
                                            CommandName="Cancel" CssClass="btn btn-secondary btn-sm" CausesValidation="false"/>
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
    var THEME_KEY = 'mfg-theme';
    function applyTheme(t) { var h = document.documentElement; h.setAttribute('data-theme', t); h.style.background = t === 'dark' ? '#0a0f1e' : '#f0f4f8'; h.style.colorScheme = t === 'dark' ? 'dark' : 'light'; localStorage.setItem(THEME_KEY, t); }
    try { var _bc = new BroadcastChannel('mfg-theme-channel'); _bc.onmessage = function (e) { if (e.data && e.data.theme) applyTheme(e.data.theme); }; } catch (e) { }
    window.addEventListener('message', function (e) { if (e.data && e.data.type === 'themeChange') applyTheme(e.data.theme); });
    window.addEventListener('storage', function (e) { if (e.key === THEME_KEY && e.newValue) applyTheme(e.newValue); });

    window.addEventListener('load', function () {
        var hf = document.getElementById('headerFrame');
        if (hf && hf.contentWindow) hf.contentWindow.postMessage({ type: 'setHeaderInfo', title: 'User Management', icon: 'bi bi-people-fill' }, '*');
        updateRowCount();
    });
    window.addEventListener('message', function (e) {

        if (e.data && e.data.type === 'setUserInfo') {

            var el = document.getElementById('cpHeroTime');

            if (el) {
                el.setAttribute('data-user', e.data.user);
                el.setAttribute('data-role', e.data.role);
            }
        }

    });


    function tickHero() {

        var el = document.getElementById('cpHeroTime');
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

    /* ── Add Panel ── */
    function toggleAddPanel() { var p = document.getElementById('addPanel'); p.classList.contains('open') ? closeAddPanel() : p.classList.add('open'); }
    function closeAddPanel() { document.getElementById('addPanel').classList.remove('open'); }

    /* ── Filter: toggle keyword vs role DDL ── */
    document.getElementById('ddlFilterBy').addEventListener('change', function () {
        var byRole = this.value === 'role';
        document.getElementById('wrapKeyword').style.display = byRole ? 'none' : '';
        document.getElementById('wrapRole').style.display = byRole ? '' : 'none';
    });

    /* ── Row count ── */
    function updateRowCount() {
        var el = document.getElementById('userRowCount');
        var tbl = document.querySelector('#gvUsers tbody');
        if (el && tbl) el.textContent = '(' + tbl.querySelectorAll('tr').length + ' user(s))';
    }

    /* ── Toast ── */
    function showToast(type, msg) { var el = document.getElementById(type === 'success' ? 'successToast' : 'errorToast'); var mg = document.getElementById(type === 'success' ? 'successMessage' : 'errorMessage'); if (!el || !mg) return; mg.textContent = msg; if (typeof bootstrap !== 'undefined') new bootstrap.Toast(el, { autohide: true, delay: 3500 }).show(); }
    window.showToast = showToast;

    /* ── Export ── */
    function exportGridToExcel(id, name) {
        if (typeof XLSX === 'undefined') { showToast('error', 'XLSX not loaded.'); return; }
        var el = document.getElementById(id);
        var tbl = el ? (el.tagName === 'TABLE' ? el : el.querySelector('table')) : null;
        if (!tbl) { showToast('error', 'Table not found.'); return; }
        var clone = tbl.cloneNode(true);
        clone.querySelectorAll('.pw-mask').forEach(function (c) { c.textContent = '********'; });
        var wb = XLSX.utils.book_new();
        XLSX.utils.book_append_sheet(wb, XLSX.utils.table_to_sheet(clone), 'Users');
        XLSX.writeFile(wb, name + '_' + new Date().toISOString().slice(0, 10) + '.xlsx');
    }
</script>
</body>
</html>
