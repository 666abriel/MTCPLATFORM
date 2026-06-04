<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="changepassword.aspx.vb"
    Inherits="WebCRUD.changepassword" ClientIDMode="Static" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>Change Password</title>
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

        /* Password card */
        .pw-card {
            background: var(--bg-surface);
            border: 1px solid var(--border);
            border-radius: var(--r-lg);
            padding: 32px 36px;
            box-shadow: var(--sh-md);
            max-width: 480px;
            width: 100%;
            margin: 0 auto;
        }
        .pw-icon-wrap {
            width: 56px; height: 56px;
            background: linear-gradient(135deg, rgba(0,212,170,.15), rgba(0,151,255,.15));
            border: 1px solid rgba(0,212,170,.25);
            border-radius: var(--r-md);
            display: flex; align-items: center; justify-content: center;
            font-size: 24px; color: var(--accent);
            margin: 0 auto 20px;
        }
        .pw-title {
            font-size: 20px; font-weight: 700;
            color: var(--tx-pri); text-align: center; margin-bottom: 4px;
        }
        .pw-sub {
            font-size: 12.5px; color: var(--tx-muted);
            text-align: center; margin-bottom: 28px;
        }

        /* Input group with eye toggle */
        .pw-field { margin-bottom: 18px; }
        .pw-field label {
            display: block; font-size: 11.5px; font-weight: 700;
            color: var(--tx-muted); text-transform: uppercase;
            letter-spacing: .06em; margin-bottom: 6px;
        }
        .pw-input-wrap { position: relative; }
        .pw-input-wrap input {
            width: 100%; padding: 10px 42px 10px 14px;
            border: 1px solid var(--border); border-radius: var(--r-sm);
            background: var(--bg-surface2); color: var(--tx-pri);
            font-size: 13.5px; font-family: var(--font);
            outline: none; transition: border-color .18s, box-shadow .18s;
        }
        .pw-input-wrap input:focus {
            border-color: var(--accent);
            box-shadow: 0 0 0 3px rgba(0,212,170,.12);
        }
        .eye-btn {
            position: absolute; right: 12px; top: 50%;
            transform: translateY(-50%);
            background: none; border: none; cursor: pointer;
            color: var(--tx-muted); font-size: 15px; padding: 2px;
            transition: color .15s; z-index: 2;
        }
        .eye-btn:hover { color: var(--accent); }

        /* Strength bar */
        .strength-bar {
            height: 4px; background: var(--border);
            border-radius: 100px; overflow: hidden; margin-top: 6px;
        }
        .strength-fill {
            height: 100%; border-radius: 100px; width: 0;
            transition: width .3s, background .3s;
        }
        .strength-label {
            font-size: 10.5px; color: var(--tx-muted);
            margin-top: 4px; min-height: 14px;
        }

        /* Submit button */
        .btn-pw {
            width: 100%; padding: 11px 20px;
            background: linear-gradient(135deg, var(--accent), var(--accent-2));
            color: #0f172a; border: none; border-radius: var(--r-sm);
            font-size: 14px; font-weight: 700; font-family: var(--font);
            cursor: pointer; transition: opacity .18s, transform .18s, box-shadow .18s;
            box-shadow: 0 4px 16px rgba(0,212,170,.28);
            display: flex; align-items: center; justify-content: center; gap: 8px;
        }
        .btn-pw:hover { opacity: .9; transform: translateY(-1px); box-shadow: 0 6px 20px rgba(0,212,170,.35); }
        .btn-pw:disabled { opacity: .55; cursor: not-allowed; transform: none; }

        /* Page center layout */
        .pw-center {
            display: flex; align-items: flex-start;
            justify-content: center; padding: 24px 16px 40px;
        }

        /* Rule list */
        .pw-rules {
            background: var(--bg-surface2); border: 1px solid var(--border);
            border-radius: var(--r-sm); padding: 10px 14px;
            margin-bottom: 16px; font-size: 11.5px;
        }
        .pw-rule { display: flex; align-items: center; gap: 7px; color: var(--tx-muted); margin-bottom: 4px; }
        .pw-rule:last-child { margin-bottom: 0; }
        .pw-rule i { font-size: 12px; flex-shrink: 0; }
        .pw-rule.ok { color: var(--accent); }
        .pw-rule.fail { color: var(--danger); }
    </style>
</head>
<body>
<form id="form1" runat="server">
    <asp:ScriptManager ID="ScriptManager1" runat="server"></asp:ScriptManager>
    <iframe src="../../Controls/header.aspx" class="header-frame" id="headerFrame"></iframe>

    <!-- TOAST -->
    <div class="toast-container">
        <div id="successToast" class="toast toast-success" role="alert" aria-live="assertive" aria-atomic="true">
            <div class="toast-header">
                <i class="fas fa-check-circle text-success me-2"></i>
                <strong class="me-auto">Success</strong>
                <button type="button" class="btn-close" data-bs-dismiss="toast"></button>
            </div>
            <div class="toast-body" id="successMessage">Password changed successfully!</div>
        </div>
        <div id="errorToast" class="toast toast-error" role="alert" aria-live="assertive" aria-atomic="true">
            <div class="toast-header">
                <i class="fas fa-exclamation-circle text-danger me-2"></i>
                <strong class="me-auto">Error</strong>
                <button type="button" class="btn-close" data-bs-dismiss="toast"></button>
            </div>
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
                            <li class="breadcrumb-item active">Change Password</li>
                        </ol>
                    </nav>
                </div>
            </div>

            <!-- Password Card -->
            <div class="pw-center">
                <div class="pw-card">
                    <div class="pw-icon-wrap">
                        <i class="bi bi-shield-lock-fill"></i>
                    </div>
                    <div class="pw-title">Change Password</div>
                    <div class="pw-sub">Keep your account secure by using a strong password.</div>

                    <!-- Old Password -->
                    <div class="pw-field">
                        <label>Current Password</label>
                        <div class="pw-input-wrap">
                            <asp:TextBox ID="tbOld" runat="server" TextMode="Password"
                                placeholder="Enter current password" />
                            <button type="button" class="eye-btn" onclick="toggleEye('tbOld','eyeOld')">
                                <i id="eyeOld" class="bi bi-eye-slash"></i>
                            </button>
                        </div>
                    </div>

                    <!-- New Password -->
                    <div class="pw-field">
                        <label>New Password</label>
                        <div class="pw-input-wrap">
                            <asp:TextBox ID="tbNew" runat="server" TextMode="Password"
                                placeholder="Enter new password"
                                oninput="checkStrength(this.value);checkMatch();" />
                            <button type="button" class="eye-btn" onclick="toggleEye('tbNew','eyeNew')">
                                <i id="eyeNew" class="bi bi-eye-slash"></i>
                            </button>
                        </div>
                        <div class="strength-bar">
                            <div class="strength-fill" id="strengthFill"></div>
                        </div>
                        <div class="strength-label" id="strengthLabel"></div>
                    </div>

                    <!-- Confirm Password -->
                    <div class="pw-field">
                        <label>Confirm New Password</label>
                        <div class="pw-input-wrap">
                            <asp:TextBox ID="tbConfirm" runat="server" TextMode="Password"
                                placeholder="Repeat new password"
                                oninput="checkMatch();" />
                            <button type="button" class="eye-btn" onclick="toggleEye('tbConfirm','eyeConf')">
                                <i id="eyeConf" class="bi bi-eye-slash"></i>
                            </button>
                        </div>
                        <div class="strength-label" id="matchLabel"></div>
                    </div>

                    <!-- Password rules -->
                    <div class="pw-rules" id="pwRules" style="display:none;">
                        <div class="pw-rule" id="ruleLen"><i class="bi bi-circle"></i> At least 6 characters</div>
                        <div class="pw-rule" id="ruleMatch"><i class="bi bi-circle"></i> Passwords match</div>
                    </div>

                    <!-- Submit -->
                    <asp:Button ID="btnChange" runat="server" CssClass="btn-pw"
                        Text="Change Password" OnClick="btnChange_Click" />
                </div>
            </div>

        </div>
    </div>

    <!-- PDF Modal -->
    <div id="pdfOverlay" style="display:none;position:fixed;inset:0;background:rgba(0,0,0,.85);z-index:9999;padding:40px;">
        <div style="background:white;width:100%;height:100%;border-radius:8px;overflow:hidden;">
            <embed id="pdfFrame" src="" type="application/pdf" style="width:100%;height:100%;" />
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
            hf.contentWindow.postMessage({ type: 'setHeaderInfo', title: 'Change Password', icon: 'bi bi-shield-lock-fill' }, '*');
    });

    /* ── EYE TOGGLE ── */
    function toggleEye(inputId, iconId) {
        var inp = document.getElementById(inputId);
        var icon = document.getElementById(iconId);
        if (!inp) return;
        inp.type = inp.type === 'password' ? 'text' : 'password';
        icon.className = inp.type === 'password' ? 'bi bi-eye-slash' : 'bi bi-eye';
    }

    /* ── STRENGTH METER ── */
    function checkStrength(val) {
        var fill = document.getElementById('strengthFill');
        var label = document.getElementById('strengthLabel');
        var rules = document.getElementById('pwRules');
        if (!fill) return;

        if (!val) {
            fill.style.width = '0'; fill.style.background = 'none';
            label.textContent = ''; if (rules) rules.style.display = 'none';
            return;
        }
        if (rules) rules.style.display = 'block';

        var score = 0;
        if (val.length >= 6) score++;
        if (val.length >= 10) score++;
        if (/[A-Z]/.test(val)) score++;
        if (/[0-9]/.test(val)) score++;
        if (/[^A-Za-z0-9]/.test(val)) score++;

        var pct = Math.min(100, score * 20);
        var color = score <= 1 ? '#ef4444' : score <= 2 ? '#f59e0b' : score <= 3 ? '#0097ff' : '#00d4aa';
        var text = score <= 1 ? 'Weak' : score <= 2 ? 'Fair' : score <= 3 ? 'Good' : score <= 4 ? 'Strong' : 'Very Strong';

        fill.style.width = pct + '%'; fill.style.background = color;
        label.textContent = text; label.style.color = color;

        setRule('ruleLen', val.length >= 6);
    }
    function setRule(id, ok) {
        var el = document.getElementById(id);
        if (!el) return;
        el.className = 'pw-rule ' + (ok ? 'ok' : 'fail');
        el.querySelector('i').className = 'bi ' + (ok ? 'bi-check-circle-fill' : 'bi-x-circle-fill');
    }
    function checkMatch() {
        var n = document.getElementById('tbNew');
        var c = document.getElementById('tbConfirm');
        var ml = document.getElementById('matchLabel');
        if (!n || !c || !ml) return;
        if (!c.value) { ml.textContent = ''; setRule('ruleMatch', false); return; }
        var ok = n.value === c.value;
        ml.textContent = ok ? '✓ Passwords match' : '✗ Passwords do not match';
        ml.style.color = ok ? 'var(--accent)' : 'var(--danger)';
        setRule('ruleMatch', ok);
    }

    /* ── TOAST ── */
    function showToast(type, msg) {
        var el = document.getElementById(type === 'success' ? 'successToast' : 'errorToast');
        var mg = document.getElementById(type === 'success' ? 'successMessage' : 'errorMessage');
        if (!el || !mg) return; mg.textContent = msg;
        if (typeof bootstrap !== 'undefined') new bootstrap.Toast(el, { autohide: true, delay: 3500 }).show();
    }
    window.showToast = showToast;

    /* ── PDF ── */
    function showPDF(src) {
        var f = document.getElementById('pdfFrame'); if (f) f.src = src || '';
        var o = document.getElementById('pdfOverlay'); if (o) o.style.display = 'block';
    }
    document.addEventListener('click', function (e) {
        if (e.target && e.target.id === 'pdfOverlay') e.target.style.display = 'none';
    });
    document.addEventListener('keydown', function (e) {
        if (e.key === 'Escape') { var o = document.getElementById('pdfOverlay'); if (o) o.style.display = 'none'; }
    });
</script>
</body>
</html>
