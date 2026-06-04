<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="tab.aspx.vb"
    Inherits="WebCRUD.tab" ClientIDMode="Static" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>Tab Access Settings</title>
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
    <style>
        html, body { transition: background .25s ease, color .25s ease !important; }

        /* layout */
        .tab-layout {
            display: grid;
            grid-template-columns: 300px 1fr;
            gap: 14px;
            align-items: start;
        }
        @media(max-width:768px){ .tab-layout { grid-template-columns: 1fr; } }

        /* role picker card */
        .role-card {
            background: var(--bg-surface);
            border: 1px solid var(--border);
            border-radius: var(--r-md);
            padding: 18px 16px;
            box-shadow: var(--sh-sm);
            position: sticky; top: 14px;
        }
        .role-card-title {
            font-size: 12px; font-weight: 700; color: var(--tx-muted);
            text-transform: uppercase; letter-spacing: .08em;
            margin-bottom: 10px; display: flex; align-items: center; gap: 6px;
        }
        .role-card-title i { color: var(--accent); }
        .role-select {
            width: 100%; padding: 9px 12px;
            border: 1px solid var(--border); border-radius: var(--r-sm);
            background: var(--bg-surface2); color: var(--tx-pri);
            font-size: 13px; font-family: var(--font);
            outline: none; transition: border-color .18s; margin-bottom: 12px;
        }
        .role-select:focus { border-color: var(--accent); box-shadow: 0 0 0 3px rgba(0,212,170,.1); }
        [data-theme="dark"] .role-select { background: var(--bg-surface2); }
        [data-theme="dark"] .role-select option { background: #1a2235; }

        /* selected role badge */
        .selected-role-badge {
            display: inline-flex; align-items: center; gap: 6px;
            background: rgba(0,212,170,.1); border: 1px solid rgba(0,212,170,.25);
            border-radius: var(--r-sm); padding: 6px 12px;
            font-size: 12px; font-weight: 700; color: var(--accent);
            margin-bottom: 14px; width: 100%;
        }

        /* info box */
        .role-info {
            background: rgba(0,151,255,.06);
            border: 1px solid rgba(0,151,255,.18);
            border-radius: var(--r-sm);
            padding: 10px 13px;
            font-size: 11.5px; color: var(--tx-muted);
            line-height: 1.5;
        }
        .role-info i { color: var(--accent-2); }
        .role-info b { color: var(--tx-pri); }

        /* pages table card */
        .pages-card {
            background: var(--bg-surface);
            border: 1px solid var(--border);
            border-radius: var(--r-md);
            box-shadow: var(--sh-sm);
            overflow: hidden;
        }
        .pages-card-hdr {
            padding: 11px 16px;
            border-bottom: 1px solid var(--border);
            display: flex; align-items: center; justify-content: space-between;
            flex-wrap: wrap; gap: 8px;
            position: sticky; top: 0; z-index: 5;
            background: var(--bg-surface);
        }
        .pages-card-title {
            font-size: 13px; font-weight: 700; color: var(--tx-pri);
            display: flex; align-items: center; gap: 7px;
        }
        .pages-card-title i { color: var(--accent); }
        .dirty-badge {
            display: none; font-size: 10.5px; font-weight: 700;
            background: rgba(245,158,11,.12); color: #f59e0b;
            border: 1px solid rgba(245,158,11,.25);
            border-radius: 100px; padding: 2px 9px;
        }
        .dirty-badge.show { display: inline-flex; align-items: center; gap: 4px; }

        /* access table */
        .access-tbl { width: 100%; border-collapse: collapse; font-size: 12.5px; }
        .access-tbl thead th {
            background: var(--thead-bg) !important;
            color: var(--tx-muted); font-size: 10.5px; font-weight: 700;
            text-transform: uppercase; letter-spacing: .05em;
            padding: 9px 14px; border-bottom: 2px solid var(--border);
        }
        .access-tbl tbody td {
            padding: 9px 14px;
            border-bottom: 1px solid var(--border);
            color: var(--tx-pri); vertical-align: middle;
        }
        .access-tbl tbody tr:last-child td { border-bottom: none; }
        .access-tbl tbody tr:hover { background: var(--row-hover); }
        .access-tbl tbody tr:nth-child(odd) { background: var(--stripe); }
        .access-tbl tbody tr:nth-child(odd):hover { background: var(--row-hover) !important; }
        .access-tbl td.center { text-align: center; }

        /* custom checkbox */
        .check-wrap { display: flex; align-items: center; justify-content: center; }
        .check-wrap input[type=checkbox] {
            width: 17px; height: 17px;
            accent-color: var(--accent);
            cursor: pointer;
        }
        .check-wrap input[type=checkbox]:disabled { cursor: not-allowed; opacity: .5; }

        /* lock tag */
        .lock-tag {
            display: inline-flex; align-items: center; gap: 4px;
            font-size: 10px; font-weight: 600;
            color: var(--tx-muted); font-family: var(--font-mono);
            background: var(--bg-surface2); border: 1px solid var(--border);
            border-radius: 4px; padding: 1px 6px; margin-left: 6px;
        }

        /* page-wrap spacing */
        .tab-wrap { padding: 14px; }
    </style>
</head>
<body>
<form id="form1" runat="server">
    <asp:ScriptManager ID="ScriptManager1" runat="server" EnablePageMethods="true"></asp:ScriptManager>
    <iframe src="../../Controls/header.aspx" class="header-frame" id="headerFrame"></iframe>

    <!-- TOAST -->
    <div class="toast-container">
        <div id="successToast" class="toast toast-success" role="alert" aria-live="assertive" aria-atomic="true">
            <div class="toast-header"><i class="fas fa-check-circle text-success me-2"></i><strong class="me-auto">Success</strong><button type="button" class="btn-close" data-bs-dismiss="toast"></button></div>
            <div class="toast-body" id="successMessage">Settings saved!</div>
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
                            <li class="breadcrumb-item active">Tab Access Settings</li>
                        </ol>
                    </nav>
                </div>
            </div>

            <!-- Main layout -->
            <div class="tab-layout">

                <!-- LEFT: Role Picker -->
                <div class="role-card">
                    <div class="role-card-title"><i class="bi bi-person-badge-fill"></i> Select Role</div>

                    <asp:DropDownList ID="ddlRoles" runat="server" CssClass="role-select" />

                    <div style="display:flex;gap:8px;margin-bottom:14px;">
                        <asp:Button ID="btnLoadRole" runat="server" Text="Load Role" CssClass="btn btn-primary btn-sm"
                            OnClick="btnLoadRole_Click"
                            OnClientClick="return confirmLeaveIfDirty();" />
                        <asp:Button ID="btnReload" runat="server" Text="Reload" CssClass="btn btn-secondary btn-sm"
                            OnClick="btnReload_Click"
                            OnClientClick="return confirmLeaveIfDirty();" />
                    </div>

                    <asp:Label ID="lblWho" runat="server" CssClass="selected-role-badge" />

                    <div class="role-info">
                        <i class="bi bi-shield-lock"></i>
                        <b>Tab</b> access is locked for <b>Administrator (Level 1)</b> — cannot be modified for security reasons.
                        <br /><br />
                        <i class="bi bi-exclamation-circle"></i>
                        Unsaved changes will be lost if you switch roles.
                    </div>
                </div>

                <!-- RIGHT: Pages Access Table -->
                <div class="pages-card">
                    <div class="pages-card-hdr">
                        <div class="pages-card-title">
                            <i class="bi bi-grid-3x3-gap-fill"></i> Page Access
                            <span class="dirty-badge" id="dirtyBadge">
                                <i class="bi bi-exclamation-circle"></i> Unsaved changes
                            </span>
                        </div>
                        <div style="display:flex;align-items:center;gap:8px;">
                            <asp:Button ID="btnSave" runat="server" Text="Save Settings" CssClass="btn btn-success btn-sm"
                                OnClick="btnSave_Click"
                                OnClientClick="document.getElementById('hfDirty').value='0';document.getElementById('dirtyBadge').classList.remove('show');" />
                        </div>
                    </div>

                    <div style="overflow-y:auto;max-height:65vh;">
                        <table class="access-tbl">
                            <thead>
                                <tr>
                                    <th style="width:70%;text-align:left;">Page / Module</th>
                                    <th style="width:30%;text-align:center;">Access</th>
                                </tr>
                            </thead>
                            <tbody id="tblBody">
                                <asp:Repeater ID="rptPages" runat="server">
                                    <ItemTemplate>
                                        <tr>
                                            <td>
                                                <asp:HiddenField ID="hfPageKey" runat="server" Value='<%# Eval("PageKey") %>' />
                                                <asp:Label ID="lblPageName" runat="server" Text='<%# Eval("PageName") %>' />
                                                <asp:Label ID="lblLock" runat="server"
                                                    CssClass="lock-tag" Visible='<%# Eval("Locked") %>'>
                                                    <i class="bi bi-lock-fill"></i> locked
                                                </asp:Label>
                                            </td>
                                            <td class="center">
                                                <div class="check-wrap">
                                                    <asp:CheckBox ID="chkAccess" runat="server"
                                                        Checked='<%# Eval("CanAccess") %>'
                                                        Enabled='<%# Not CBool(Eval("Locked")) %>' />
                                                </div>
                                            </td>
                                        </tr>
                                    </ItemTemplate>
                                </asp:Repeater>
                            </tbody>
                        </table>

                        <!-- Empty state -->
                        <asp:Label ID="lblNoData" runat="server" Visible="false">
                            <div style="text-align:center;padding:32px;color:var(--tx-muted);">
                                <i class="bi bi-grid-3x3-gap" style="font-size:28px;display:block;margin-bottom:8px;opacity:.35;"></i>
                                <p style="font-size:13px;">Select a role and click <strong>Load Role</strong> to view settings.</p>
                            </div>
                        </asp:Label>
                    </div>

                    <!-- Footer hint -->
                    <div style="padding:10px 16px;border-top:1px solid var(--border);font-size:11.5px;color:var(--tx-muted);">
                        <i class="bi bi-info-circle"></i>
                        Check pages that selected role can access. Click <strong>Save Settings</strong> to apply.
                    </div>
                </div>

            </div>

        </div>
    </div>

    <!-- Hidden state fields -->
    <asp:HiddenField ID="hfDirty" runat="server" Value="0" ClientIDMode="Static" />
    <asp:HiddenField ID="hfSelectedRole" runat="server" Value="" ClientIDMode="Static" />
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
            hf.contentWindow.postMessage({ type: 'setHeaderInfo', title: 'Tab Access Settings', icon: 'bi bi-grid-3x3-gap-fill' }, '*');
    });

    /* ── DIRTY FLAG — mark unsaved changes ── */
    document.addEventListener('change', function (e) {
        if (e.target && e.target.type === 'checkbox') {
            document.getElementById('hfDirty').value = '1';
            var badge = document.getElementById('dirtyBadge');
            if (badge) badge.classList.add('show');
        }
    });

    window.addEventListener('beforeunload', function (e) {
        if (document.getElementById('hfDirty').value === '1') {
            e.preventDefault(); e.returnValue = '';
        }
    });

    function confirmLeaveIfDirty() {
        if (document.getElementById('hfDirty').value === '1') {
            return confirm('Changes have not been saved. Continue without saving?');
        }
        return true;
    }

    /* ── TOAST ── */
    function showToast(type, msg) {
        var el = document.getElementById(type === 'success' ? 'successToast' : 'errorToast');
        var mg = document.getElementById(type === 'success' ? 'successMessage' : 'errorMessage');
        if (!el || !mg) return; mg.textContent = msg;
        if (typeof bootstrap !== 'undefined') new bootstrap.Toast(el, { autohide: true, delay: 3500 }).show();
    }
    window.showToast = showToast;
</script>
</body>
</html>
