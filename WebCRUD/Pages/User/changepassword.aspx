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

        /* ── PASSWORD CARD ── */
        .pw-wrap{display:flex;justify-content:center;padding:8px 0 20px;}
        .pw-card{background:var(--bg-surface);border:1px solid var(--border);
          border-radius:var(--r-lg);padding:32px 36px;box-shadow:var(--sh-md);
          max-width:480px;width:100%;}
        .pw-icon-wrap{width:52px;height:52px;
          background:linear-gradient(135deg,rgba(0,212,170,.15),rgba(0,151,255,.15));
          border:1px solid rgba(0,212,170,.25);border-radius:var(--r-md);
          display:flex;align-items:center;justify-content:center;
          font-size:22px;color:var(--accent);margin:0 auto 18px;}
        .pw-title{font-size:19px;font-weight:700;color:var(--tx-pri);text-align:center;margin-bottom:4px;}
        .pw-sub{font-size:12px;color:var(--tx-muted);text-align:center;margin-bottom:26px;}

        /* Input */
        .pw-field{margin-bottom:16px;}
        .pw-field label{display:block;font-size:10.5px;font-weight:700;color:var(--tx-muted);
          text-transform:uppercase;letter-spacing:.06em;margin-bottom:5px;}
        .pw-input-wrap{position:relative;}
        .pw-input-wrap input{width:100%;padding:10px 42px 10px 14px;
          border:1px solid var(--border);border-radius:var(--r-sm);
          background:var(--bg-surface2);color:var(--tx-pri);
          font-size:13px;font-family:var(--font);outline:none;
          transition:border-color .18s,box-shadow .18s;}
        .pw-input-wrap input:focus{border-color:var(--accent);box-shadow:0 0 0 3px rgba(0,212,170,.12);}
        .eye-btn{position:absolute;right:11px;top:50%;transform:translateY(-50%);
          background:none;border:none;cursor:pointer;color:var(--tx-muted);
          font-size:15px;padding:2px;transition:color .15s;z-index:2;}
        .eye-btn:hover{color:var(--accent);}

        /* Strength */
        .strength-bar{height:4px;background:var(--border);border-radius:100px;overflow:hidden;margin-top:6px;}
        .strength-fill{height:100%;border-radius:100px;width:0;transition:width .3s,background .3s;}
        .strength-label{font-size:10.5px;color:var(--tx-muted);margin-top:4px;min-height:14px;}

        /* Rules */
        .pw-rules{background:var(--bg-surface2);border:1px solid var(--border);
          border-radius:var(--r-sm);padding:10px 14px;margin-bottom:14px;font-size:11.5px;}
        .pw-rule{display:flex;align-items:center;gap:7px;color:var(--tx-muted);margin-bottom:4px;}
        .pw-rule:last-child{margin-bottom:0;}
        .pw-rule i{font-size:12px;flex-shrink:0;}
        .pw-rule.ok{color:var(--accent);}
        .pw-rule.fail{color:var(--danger);}

        /* Submit */
        .btn-pw{width:100%;padding:11px 20px;
          background:linear-gradient(135deg,var(--accent),var(--accent-2));
          color:#0f172a;border:none;border-radius:var(--r-sm);
          font-size:14px;font-weight:700;font-family:var(--font);cursor:pointer;
          transition:opacity .18s,transform .18s,box-shadow .18s;
          box-shadow:0 4px 16px rgba(0,212,170,.28);
          display:flex;align-items:center;justify-content:center;gap:8px;}
        .btn-pw:hover{opacity:.9;transform:translateY(-1px);box-shadow:0 6px 20px rgba(0,212,170,.35);}
        .btn-pw:disabled{opacity:.55;cursor:not-allowed;transform:none;}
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
            <div class="toast-body" id="successMessage">Password changed successfully!</div>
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
                    <div class="ls-hero-tag">Account · Security</div>
                    <div class="ls-hero-title">Change <span>Password</span></div>
                    <div id="cpHeroTime">Ready</div>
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
                                    <li><span class="badge-info">Step 1</span> Enter your <strong>Current Password</strong> to verify identity</li>
                                    <li><span class="badge-info">Step 2</span> Enter a <strong>New Password</strong> — check the strength indicator</li>
                                    <li><span class="badge-info">Step 3</span> <strong>Confirm</strong> the new password — both fields must match</li>
                                    <li><span class="badge-info">Step 4</span> Click <strong>Change Password</strong> to save</li>
                                    <li><span class="badge-info">Note</span> Password must be at least <strong>6 characters</strong></li>
                                </ul>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- PASSWORD CARD -->
            <div class="pw-wrap">
                <div class="pw-card">
                    <div class="pw-icon-wrap"><i class="bi bi-shield-lock-fill"></i></div>
                    <div class="pw-title">Change Password</div>
                    <div class="pw-sub">Keep your account secure with a strong password.</div>

                    <!-- Current Password -->
                    <div class="pw-field">
                        <label>Current Password</label>
                        <div class="pw-input-wrap">
                            <asp:TextBox ID="tbOld" runat="server" TextMode="Password" placeholder="Enter current password"/>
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
                                oninput="checkStrength(this.value);checkMatch();"/>
                            <button type="button" class="eye-btn" onclick="toggleEye('tbNew','eyeNew')">
                                <i id="eyeNew" class="bi bi-eye-slash"></i>
                            </button>
                        </div>
                        <div class="strength-bar"><div class="strength-fill" id="strengthFill"></div></div>
                        <div class="strength-label" id="strengthLabel"></div>
                    </div>

                    <!-- Confirm Password -->
                    <div class="pw-field">
                        <label>Confirm New Password</label>
                        <div class="pw-input-wrap">
                            <asp:TextBox ID="tbConfirm" runat="server" TextMode="Password"
                                placeholder="Repeat new password" oninput="checkMatch();"/>
                            <button type="button" class="eye-btn" onclick="toggleEye('tbConfirm','eyeConf')">
                                <i id="eyeConf" class="bi bi-eye-slash"></i>
                            </button>
                        </div>
                        <div class="strength-label" id="matchLabel"></div>
                    </div>

                    <!-- Rules -->
                    <div class="pw-rules" id="pwRules" style="display:none">
                        <div class="pw-rule" id="ruleLen"><i class="bi bi-circle"></i> At least 6 characters</div>
                        <div class="pw-rule" id="ruleMatch"><i class="bi bi-circle"></i> Passwords match</div>
                    </div>

                    <asp:Button ID="btnChange" runat="server" CssClass="btn-pw"
                        Text="Change Password" OnClick="btnChange_Click"/>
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
        if (hf && hf.contentWindow) hf.contentWindow.postMessage({ type: 'setHeaderInfo', title: 'Change Password', icon: 'bi bi-shield-lock-fill' }, '*');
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
    function toggleEye(inputId, iconId) { var inp = document.getElementById(inputId); var icon = document.getElementById(iconId); if (!inp) return; inp.type = inp.type === 'password' ? 'text' : 'password'; icon.className = inp.type === 'password' ? 'bi bi-eye-slash' : 'bi bi-eye'; }

    function checkStrength(val) {
        var fill = document.getElementById('strengthFill'), label = document.getElementById('strengthLabel'), rules = document.getElementById('pwRules');
        if (!fill) return;
        if (!val) { fill.style.width = '0'; fill.style.background = 'none'; label.textContent = ''; if (rules) rules.style.display = 'none'; return; }
        if (rules) rules.style.display = 'block';
        var score = 0;
        if (val.length >= 6) score++; if (val.length >= 10) score++;
        if (/[A-Z]/.test(val)) score++; if (/[0-9]/.test(val)) score++; if (/[^A-Za-z0-9]/.test(val)) score++;
        var pct = Math.min(100, score * 20);
        var color = score <= 1 ? '#ef4444' : score <= 2 ? '#f59e0b' : score <= 3 ? '#0097ff' : '#00d4aa';
        var text = score <= 1 ? 'Weak' : score <= 2 ? 'Fair' : score <= 3 ? 'Good' : score <= 4 ? 'Strong' : 'Very Strong';
        fill.style.width = pct + '%'; fill.style.background = color; label.textContent = text; label.style.color = color;
        setRule('ruleLen', val.length >= 6);
    }
    function setRule(id, ok) { var el = document.getElementById(id); if (!el) return; el.className = 'pw-rule ' + (ok ? 'ok' : 'fail'); el.querySelector('i').className = 'bi ' + (ok ? 'bi-check-circle-fill' : 'bi-x-circle-fill'); }
    function checkMatch() {
        var n = document.getElementById('tbNew'), c = document.getElementById('tbConfirm'), ml = document.getElementById('matchLabel');
        if (!n || !c || !ml) return;
        if (!c.value) { ml.textContent = ''; setRule('ruleMatch', false); return; }
        var ok = n.value === c.value;
        ml.textContent = ok ? '✓ Passwords match' : '✗ Passwords do not match';
        ml.style.color = ok ? 'var(--accent)' : 'var(--danger)';
        setRule('ruleMatch', ok);
    }

    function showToast(type, msg) { var el = document.getElementById(type === 'success' ? 'successToast' : 'errorToast'); var mg = document.getElementById(type === 'success' ? 'successMessage' : 'errorMessage'); if (!el || !mg) return; mg.textContent = msg; if (typeof bootstrap !== 'undefined') new bootstrap.Toast(el, { autohide: true, delay: 3500 }).show(); }
    window.showToast = showToast;
</script>
</body>
</html>
