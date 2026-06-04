<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="login.aspx.vb" Inherits="WebCRUD.login" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>MES — Sign In</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />

    <link rel="preconnect" href="https://fonts.googleapis.com" />
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin="true" />
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@300;400;500;600;700&family=JetBrains+Mono:wght@400;500;600&family=Syne:wght@700;800&display=swap" rel="stylesheet" />
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:ital,wght@0,200..800;1,200..800&family=Poppins:ital,wght@0,100;0,200;0,300;0,400;0,500;0,600;0,700;0,800;0,900;1,100;1,200;1,300;1,400;1,500;1,600;1,700;1,800;1,900&family=Roboto:ital,wght@0,100..900;1,100..900&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" />
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons/font/bootstrap-icons.css" />

    <style>
        /* ══ RESET ══ */
        *, *::before, *::after { margin: 0; padding: 0; box-sizing: border-box; }

        :root {
            --font:      'Poppins', sans-serif;
            --font-mono: 'JetBrains Mono', monospace;
            --font-disp: 'Plus Jakarta', sans-serif;
            --accent:    #00d4aa;
            --accent-2:  #0097ff;
            --accent-d:  #00b391;
            --danger:    #ef4444;
            --bg:        #060c18;
            --surface:   rgba(15, 23, 42, 0.85);
            --border:    rgba(0, 212, 170, 0.18);
            --border-2:  rgba(255,255,255,.07);
            --text:      #e2e8f0;
            --text-2:    #64748b;
            --radius:    14px;
        }

        html, body {
            min-height: 100vh; width: 100%;
            background: var(--bg);
            font-family: var(--font);
            color: var(--text);
            overflow: hidden;
        }
        form { margin: 0 !important; padding: 0 !important; border: none !important; }

        /* ══ ANIMATED CANVAS BACKGROUND ══ */
        #bgCanvas {
            position: fixed; inset: 0;
            z-index: 0; pointer-events: none;
        }

        /* ══ GRID OVERLAY ══ */
        .grid-overlay {
            position: fixed; inset: 0; z-index: 1; pointer-events: none;
            background-image:
                linear-gradient(rgba(0,212,170,.035) 1px, transparent 1px),
                linear-gradient(90deg, rgba(0,212,170,.035) 1px, transparent 1px);
            background-size: 48px 48px;
            mask-image: radial-gradient(ellipse at center, rgba(0,0,0,.4) 0%, transparent 75%);
        }

        /* ══ FULL-SCREEN LAYOUT ══ */
        .login-layout {
            position: relative; z-index: 10;
            min-height: 100vh;
            display: flex;
        }

        /* LEFT PANEL — Brand / Info */
        .brand-panel {
            flex: 1; display: flex; flex-direction: column;
            justify-content: center; align-items: flex-start;
            padding: 60px 64px;
            position: relative; overflow: hidden;
        }

        .brand-panel::before {
            content: '';
            position: absolute; inset: 0;
            background: linear-gradient(135deg, rgba(0,212,170,.04) 0%, transparent 60%);
            pointer-events: none;
        }

        .brand-logo-wrap {
            display: flex; align-items: center; gap: 16px;
            margin-bottom: 36px;
            animation: slideRight .7s cubic-bezier(.22,1,.36,1) both;
        }
        .brand-logo-box {
            width: 250px; height: 100px;
            background: linear-gradient(135deg, var(--accent), var(--accent-2));
            border-radius: 13px;
            display: flex; align-items: center; justify-content: center;
            font-size: 24px; color: #0f172a;
            box-shadow: 0 0 0 1px rgba(0,212,170,.3), 0 8px 24px rgba(0,212,170,.25);
        }
        .brand-name {
            font-family: var(--font-disp);
            font-size: 22px; font-weight: 800;
            color: #fff; letter-spacing: -.3px; line-height: 1.1;
        }
        .brand-name span { color: var(--accent); }
        .brand-tagline {
            font-family: var(--font-mono);
            font-size: 10px; color: var(--text-2);
            letter-spacing: 2px; text-transform: uppercase;
        }

        .brand-headline {
            animation: slideRight .7s .1s cubic-bezier(.22,1,.36,1) both;
        }
        .brand-headline h1 {
            font-family: var(--font-disp);
            font-size: clamp(36px, 4vw, 56px);
            font-weight: 800;
            color: #fff;
            line-height: 1.05;
            letter-spacing: -1.5px;
            margin-bottom: 20px;
        }
        .brand-headline h1 .hl {
            background: linear-gradient(90deg, var(--accent), var(--accent-2));
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
        }
        .brand-headline p {
            font-size: 15px; color: var(--text-2);
            line-height: 1.7; max-width: 420px;
        }

        /* Stat chips */
        .brand-stats {
            display: flex; gap: 16px; margin-top: 52px; flex-wrap: wrap;
            animation: slideRight .7s .2s cubic-bezier(.22,1,.36,1) both;
        }
        .stat-chip {
            padding: 10px 18px;
            border: 1px solid var(--border);
            border-radius: 100px;
            background: rgba(0,212,170,.05);
            display: flex; align-items: center; gap: 8px;
            backdrop-filter: blur(8px);
        }
        .stat-dot {
            width: 7px; height: 7px; border-radius: 50%;
            background: var(--accent);
            box-shadow: 0 0 6px var(--accent);
            animation: pulse-dot 2s ease-in-out infinite;
        }
        .stat-text { font-size: 12px; color: var(--text-2); font-weight: 500; }
        .stat-text strong { color: var(--text); }

        @keyframes pulse-dot {
            0%, 100% { opacity: 1; transform: scale(1); }
            50% { opacity: .5; transform: scale(.8); }
        }

        /* RIGHT PANEL — Login form */
        .form-panel {
            width: 460px; flex-shrink: 0;
            display: flex; align-items: center; justify-content: center;
            padding: 40px 48px;
            background: rgba(6,12,24,.6);
            border-left: 1px solid var(--border);
            backdrop-filter: blur(24px);
            -webkit-backdrop-filter: blur(24px);
            position: relative;
            animation: slideUp .65s cubic-bezier(.22,1,.36,1) both;
        }
        .form-panel::before {
            content: '';
            position: absolute; top: 0; left: 0; right: 0; height: 1px;
            background: linear-gradient(90deg, transparent, var(--accent), var(--accent-2), transparent);
            opacity: .4;
        }

        .form-inner { width: 100%; max-width: 380px; }

        .form-header { margin-bottom: 36px; }
        .form-greeting {
            font-size: 12px; font-weight: 500;
            color: var(--accent); letter-spacing: 2px;
            text-transform: uppercase; font-family: var(--font-mono);
            margin-bottom: 8px;
        }
        .form-title {
            font-family: var(--font-disp);
            font-size: 30px; font-weight: 800;
            color: #fff; letter-spacing: -.5px;
            line-height: 1.1; margin-bottom: 8px;
        }
        .form-sub { font-size: 13.5px; color: var(--text-2); }

        /* Error panel */
        .error-box {
            background: rgba(239,68,68,.1);
            border: 1px solid rgba(239,68,68,.3);
            border-radius: 10px;
            padding: 12px 16px;
            display: flex; align-items: flex-start; gap: 10px;
            margin-bottom: 20px;
            animation: shake .35s cubic-bezier(.36,.07,.19,.97) both;
        }
        .error-box i { color: var(--danger); font-size: 15px; margin-top: 1px; flex-shrink: 0; }
        .error-box span { font-size: 13px; color: #fca5a5; line-height: 1.4; }
        @keyframes shake {
            10%, 90% { transform: translateX(-2px); }
            20%, 80% { transform: translateX(4px); }
            30%, 50%, 70% { transform: translateX(-6px); }
            40%, 60% { transform: translateX(6px); }
        }

        /* Form groups */
        .fgroup {
            margin-bottom: 18px;
            position: relative;
        }
        .fgroup label {
            display: block; font-size: 11.5px; font-weight: 600;
            color: var(--text-2); margin-bottom: 7px;
            text-transform: uppercase; letter-spacing: 1px;
        }
        .input-wrap { position: relative; }
        .input-icon {
            position: absolute; left: 14px; top: 50%; transform: translateY(-50%);
            color: var(--text-2); font-size: 14px;
            transition: color .2s; pointer-events: none; z-index: 2;
        }
        .fgroup input {
            width: 100%;
            padding: 12px 14px 12px 42px;
            border: 1px solid var(--border-2);
            border-radius: 10px;
            background: rgba(15,23,42,.7);
            color: var(--text);
            font-family: var(--font); font-size: 14px;
            transition: border-color .2s, box-shadow .2s, background .2s;
            outline: none;
        }
        .fgroup input::placeholder { color: var(--text-2); opacity: .6; }
        .fgroup input:focus {
            border-color: var(--accent);
            box-shadow: 0 0 0 3px rgba(0,212,170,.12);
            background: rgba(15,23,42,.9);
        }
        .fgroup input:focus + .focus-bar { transform: scaleX(1); }
        .fgroup input:focus ~ .input-icon { color: var(--accent); }

        .focus-bar {
            position: absolute; bottom: -1px; left: 10%; right: 10%;
            height: 2px;
            background: linear-gradient(90deg, var(--accent), var(--accent-2));
            border-radius: 2px;
            transform: scaleX(0);
            transition: transform .25s cubic-bezier(.4,0,.2,1);
        }

        /* Eye toggle */
        .eye-toggle {
            position: absolute; right: 13px; top: 50%;
            transform: translateY(-50%);
            cursor: pointer; color: var(--text-2);
            font-size: 15px; transition: color .2s;
            z-index: 2; background: none; border: none; padding: 2px;
        }
        .eye-toggle:hover { color: var(--accent); }

        /* Remember me */
        .remember-row {
            display: flex; align-items: center; gap: 9px;
            margin-bottom: 28px;
        }
        .remember-row input[type=checkbox] {
            width: 16px; height: 16px;
            accent-color: var(--accent);
            cursor: pointer;
        }
        .remember-row label {
            font-size: 13px; color: var(--text-2);
            cursor: pointer; user-select: none;
        }

        /* Submit button */
        .btn-login {
            width: 100%;
            padding: 13px 20px;
            border-radius: 10px; border: none;
            background: linear-gradient(135deg, var(--accent) 0%, var(--accent-2) 100%);
            color: #0f172a;
            font-family: var(--font); font-size: 14px; font-weight: 700;
            cursor: pointer;
            display: flex; align-items: center; justify-content: center; gap: 8px;
            position: relative; overflow: hidden;
            transition: transform .15s, box-shadow .2s, opacity .2s;
            box-shadow: 0 4px 20px rgba(0,212,170,.3);
        }
        .btn-login::before {
            content: '';
            position: absolute; inset: 0;
            background: linear-gradient(135deg, rgba(255,255,255,.15) 0%, transparent 60%);
            opacity: 0; transition: opacity .2s;
        }
        .btn-login:hover { transform: translateY(-1px); box-shadow: 0 8px 28px rgba(0,212,170,.4); }
        .btn-login:hover::before { opacity: 1; }
        .btn-login:active { transform: translateY(0); box-shadow: 0 2px 10px rgba(0,212,170,.2); }
        .btn-login:disabled { opacity: .6; cursor: not-allowed; transform: none; }

        /* Loading spinner inside button */
        .spin {
            display: none; width: 16px; height: 16px;
            border: 2px solid rgba(15,23,42,.3);
            border-top-color: #0f172a;
            border-radius: 50%;
            animation: spin .6s linear infinite;
        }
        @keyframes spin { to { transform: rotate(360deg); } }

        /* Footer */
        .form-footer {
            margin-top: 28px; text-align: center;
            font-size: 11.5px; color: var(--text-2);
            font-family: var(--font-mono); letter-spacing: .5px;
        }
        .form-footer .dot { margin: 0 6px; color: var(--accent); }

        /* ══ KEYFRAMES ══ */
        @keyframes slideRight {
            from { opacity: 0; transform: translateX(-28px); }
            to   { opacity: 1; transform: translateX(0); }
        }
        @keyframes slideUp {
            from { opacity: 0; transform: translateY(24px); }
            to   { opacity: 1; transform: translateY(0); }
        }

        /* ══ RESPONSIVE ══ */
        @media (max-width: 860px) {
            .brand-panel { display: none; }
            .form-panel {
                width: 100%; border-left: none;
                padding: 40px 28px;
            }
        }
    </style>
</head>

<body>
    <!-- ANIMATED BACKGROUND CANVAS -->
    <canvas id="bgCanvas"></canvas>
    <div class="grid-overlay"></div>

    <form id="form1" runat="server">
        <div class="login-layout">

            <!-- ══ LEFT: BRAND PANEL ══ -->
            <div class="brand-panel">
                <div class="brand-logo-wrap">
                    <div class="brand-logo-box">
                        <img src="../../Assets/images/sch-white-crop.png" style="height: 60px;"/>
                    </div>
                    <div>
                        <div class="brand-name">Test and Maintenance<span>.</span></div>
                        <div class="brand-tagline">Industrial MES Platform</div>
                    </div>
                </div>

                <div class="brand-headline">
                    <h1>Smart Factory<br/>Control <span class="hl">Center</span></h1>
                    <p>Real-time visibility into your manufacturing operations. Monitor OEE, manage assets, trace products end-to-end — all in one platform.</p>
                </div>

                <div class="brand-stats">
                    <div class="stat-chip">
                        <div class="stat-dot"></div>
                        <span class="stat-text"><strong>Live</strong> OEE Monitoring</span>
                    </div>
                    <div class="stat-chip">
                        <div class="stat-dot" style="animation-delay:.4s;background:var(--accent-2);box-shadow:0 0 6px var(--accent-2)"></div>
                        <span class="stat-text"><strong>E2E</strong> Traceability</span>
                    </div>
                    <div class="stat-chip">
                        <div class="stat-dot" style="animation-delay:.8s;background:#a855f7;box-shadow:0 0 6px #a855f7"></div>
                        <span class="stat-text"><strong>Smart</strong> Jig Management</span>
                    </div>
                </div>
            </div>

            <!-- ══ RIGHT: FORM PANEL ══ -->
            <div class="form-panel">
                <div class="form-inner">

                    <div class="form-header">
                        <div class="form-greeting">Welcome back</div>
                        <div class="form-title">Sign in</div>
                        <div class="form-sub">Enter your credentials to access the platform</div>
                    </div>

                    <!-- Error panel (server-controlled) -->
                    <asp:Panel ID="pnlError" runat="server" Visible="false" CssClass="error-box">
                        <i class="bi bi-exclamation-circle-fill"></i>
                        <span><asp:Literal ID="litError" runat="server" /></span>
                    </asp:Panel>

                    <!-- Username -->
                    <div class="fgroup">
                        <label for="txtUsername">User ID</label>
                        <div class="input-wrap">
                            <i class="bi bi-person input-icon"></i>
                            <asp:TextBox ID="txtUsername" runat="server"
                                CssClass=""
                                placeholder="Enter your user ID"
                                autocomplete="username"
                                style="width:100%;padding:12px 14px 12px 42px;border:1px solid rgba(255,255,255,.07);border-radius:10px;background:rgba(15,23,42,.7);color:#e2e8f0;font-family:'DM Sans',sans-serif;font-size:14px;outline:none;transition:border-color .2s,box-shadow .2s;" />
                            <div class="focus-bar"></div>
                        </div>
                    </div>

                    <!-- Password -->
                    <div class="fgroup">
                        <label for="txtPassword">Password</label>
                        <div class="input-wrap">
                            <i class="bi bi-lock input-icon"></i>
                            <asp:TextBox ID="txtPassword" runat="server"
                                TextMode="Password"
                                placeholder="Enter your password"
                                autocomplete="current-password"
                                style="width:100%;padding:12px 42px 12px 42px;border:1px solid rgba(255,255,255,.07);border-radius:10px;background:rgba(15,23,42,.7);color:#e2e8f0;font-family:'DM Sans',sans-serif;font-size:14px;outline:none;transition:border-color .2s,box-shadow .2s;" />
                            <button type="button" class="eye-toggle" id="eyeToggle" onclick="toggleEye()" tabindex="-1">
                                <i class="bi bi-eye" id="eyeIcon"></i>
                            </button>
                            <div class="focus-bar"></div>
                        </div>
                    </div>

                    <!-- Remember me -->
                    <div class="remember-row">
                        <asp:CheckBox ID="chkRememberMe" runat="server" />
                        <label for="chkRememberMe">Keep me signed in</label>
                    </div>

                    <!-- Login button -->
                    <asp:Button ID="btnLogin" runat="server"
                        Text="Sign In"
                        CssClass="btn-login"
                        OnClick="btnLogin_Click"
                        
                        UseSubmitBehavior="true" />

                    <div class="form-footer">
                        Schneider Electric MES
                        <span class="dot">·</span>
                        v1.0
                        <span class="dot">·</span>
                        <span id="footerYear"></span>
                    </div>

                </div>
            </div>

        </div>
    </form>

    <script>
        /* ══ FOOTER YEAR ══ */
        document.getElementById('footerYear').textContent = new Date().getFullYear();

        /* ══ EYE TOGGLE ══ */
        function toggleEye() {
            var pwd = document.querySelector('#<%=txtPassword.ClientID %>') ||
                      document.querySelector('input[type=password]') ||
                      document.querySelector('input[name$="txtPassword"]');
            var icon = document.getElementById('eyeIcon');
            if (!pwd) return;
            if (pwd.type === 'password') {
                pwd.type = 'text';
                icon.className = 'bi bi-eye-slash';
            } else {
                pwd.type = 'password';
                icon.className = 'bi bi-eye';
            }
        }

        /* ══ BUTTON LOADING STATE ══ */
        function startLogin() {
            var btn = document.getElementById('<%=btnLogin.ClientID%>');
            if (btn) {
                btn.innerHTML = '<div class="spin" style="display:inline-block;"></div> Signing in…';
                btn.disabled = true;
            }
        }

        /* ══ INPUT FOCUS EFFECTS ══ */
        document.addEventListener('DOMContentLoaded', function () {
            document.querySelectorAll('.fgroup input').forEach(function (inp) {
                inp.addEventListener('focus', function () {
                    this.style.borderColor = '#00d4aa';
                    this.style.boxShadow = '0 0 0 3px rgba(0,212,170,.12)';
                    var icon = this.parentNode.querySelector('.input-icon');
                    if (icon) icon.style.color = '#00d4aa';
                });
                inp.addEventListener('blur', function () {
                    this.style.borderColor = 'rgba(255,255,255,.07)';
                    this.style.boxShadow = 'none';
                    var icon = this.parentNode.querySelector('.input-icon');
                    if (icon) icon.style.color = '#64748b';
                });
            });

            /* ASP.NET renders the TextBox without a class — apply styles via JS too */
            document.querySelectorAll('input[type=text], input[type=password]').forEach(function (inp) {
                inp.style.cssText = 'width:100%;border:1px solid rgba(255,255,255,.07);border-radius:10px;background:rgba(15,23,42,.7);color:#e2e8f0;font-family:\'DM Sans\',sans-serif;font-size:14px;outline:none;transition:border-color .2s,box-shadow .2s;';
                if (inp.type === 'password') {
                    inp.style.padding = '12px 42px 12px 42px';
                } else {
                    inp.style.padding = '12px 14px 12px 42px';
                }
            });
        });

        /* ══ ANIMATED BACKGROUND — Particle + Circuit Lines ══ */
        (function () {
            var canvas = document.getElementById('bgCanvas');
            var ctx = canvas.getContext('2d');
            var W, H, particles, lines, nodes;
            var RAF;
            var mouse = { x: -9999, y: -9999 };

            function resize() {
                W = canvas.width = window.innerWidth;
                H = canvas.height = window.innerHeight;
            }

            /* ── Particle class ── */
            function Particle() { this.reset(); }
            Particle.prototype.reset = function () {
                this.x = Math.random() * W;
                this.y = Math.random() * H;
                this.r = Math.random() * 1.5 + 0.3;
                this.vx = (Math.random() - .5) * .25;
                this.vy = (Math.random() - .5) * .25;
                this.a = Math.random() * .5 + .15;
                this.color = Math.random() > .7 ? '#0097ff' : '#00d4aa';
            };
            Particle.prototype.update = function () {
                this.x += this.vx;
                this.y += this.vy;
                /* Mouse repulsion */
                var dx = this.x - mouse.x, dy = this.y - mouse.y;
                var dist = Math.sqrt(dx * dx + dy * dy);
                if (dist < 80) {
                    this.x += (dx / dist) * 1.2;
                    this.y += (dy / dist) * 1.2;
                }
                if (this.x < -10) this.x = W + 10;
                if (this.x > W + 10) this.x = -10;
                if (this.y < -10) this.y = H + 10;
                if (this.y > H + 10) this.y = -10;
            };
            Particle.prototype.draw = function () {
                ctx.beginPath();
                ctx.arc(this.x, this.y, this.r, 0, Math.PI * 2);
                ctx.fillStyle = this.color;
                ctx.globalAlpha = this.a;
                ctx.fill();
            };

            /* ── Circuit node ── */
            function Node() {
                this.x = Math.random() * W;
                this.y = Math.random() * H;
                this.size = Math.random() * 3 + 2;
                this.pulse = Math.random() * Math.PI * 2;
                this.speed = Math.random() * .02 + .01;
                this.color = Math.random() > .5 ? '#00d4aa' : '#0097ff';
            }
            Node.prototype.update = function () {
                this.pulse += this.speed;
            };
            Node.prototype.draw = function () {
                var s = this.size + Math.sin(this.pulse) * 1.5;
                /* Outer glow */
                var grad = ctx.createRadialGradient(this.x, this.y, 0, this.x, this.y, s * 4);
                grad.addColorStop(0, this.color.replace(')', ',.18)').replace('rgb', 'rgba'));
                grad.addColorStop(1, 'transparent');
                ctx.beginPath();
                ctx.arc(this.x, this.y, s * 4, 0, Math.PI * 2);
                ctx.fillStyle = grad;
                ctx.globalAlpha = 1;
                ctx.fill();
                /* Core dot */
                ctx.beginPath();
                ctx.arc(this.x, this.y, s * .5, 0, Math.PI * 2);
                ctx.fillStyle = this.color;
                ctx.globalAlpha = .9;
                ctx.fill();
            };

            /* ── Flowing line ── */
            function Line() { this.reset(); }
            Line.prototype.reset = function () {
                this.x1 = Math.random() * W;
                this.y1 = Math.random() * H;
                var angle = Math.random() * Math.PI * 2;
                var len = Math.random() * 120 + 40;
                this.x2 = this.x1 + Math.cos(angle) * len;
                this.y2 = this.y1 + Math.sin(angle) * len;
                this.progress = 0;
                this.speed = Math.random() * .003 + .001;
                this.color = Math.random() > .6 ? '#00d4aa' : '#0097ff';
                this.alpha = Math.random() * .18 + .05;
                this.life = 0;
                this.maxLife = Math.random() * 200 + 100;
            };
            Line.prototype.update = function () {
                this.life++;
                this.progress = Math.min(1, this.life / (this.maxLife * .4));
                if (this.life > this.maxLife) this.reset();
            };
            Line.prototype.draw = function () {
                var fade = this.life > this.maxLife * .7
                    ? 1 - (this.life - this.maxLife * .7) / (this.maxLife * .3)
                    : 1;
                var px = this.x1 + (this.x2 - this.x1) * this.progress;
                var py = this.y1 + (this.y2 - this.y1) * this.progress;
                ctx.beginPath();
                ctx.moveTo(this.x1, this.y1);
                ctx.lineTo(px, py);
                ctx.strokeStyle = this.color;
                ctx.lineWidth = .8;
                ctx.globalAlpha = this.alpha * fade;
                ctx.stroke();

                /* Traveling dot at tip */
                ctx.beginPath();
                ctx.arc(px, py, 1.5, 0, Math.PI * 2);
                ctx.fillStyle = this.color;
                ctx.globalAlpha = .7 * fade;
                ctx.fill();
            };

            /* ── Connection lines between nearby particles ── */
            function drawConnections() {
                var maxDist = 120;
                for (var i = 0; i < particles.length; i++) {
                    for (var j = i + 1; j < particles.length; j++) {
                        var dx = particles[i].x - particles[j].x;
                        var dy = particles[i].y - particles[j].y;
                        var d = Math.sqrt(dx * dx + dy * dy);
                        if (d < maxDist) {
                            ctx.beginPath();
                            ctx.moveTo(particles[i].x, particles[i].y);
                            ctx.lineTo(particles[j].x, particles[j].y);
                            ctx.strokeStyle = 'rgba(0,212,170,' + (.08 * (1 - d / maxDist)) + ')';
                            ctx.lineWidth = .5;
                            ctx.globalAlpha = 1;
                            ctx.stroke();
                        }
                    }
                }
            }

            /* ── ORBIT RINGS ── */
            var orbits = [
                { cx: 0.12, cy: 0.88, r: 180, speed: .0003, phase: 0, col: 'rgba(0,212,170,.06)' },
                { cx: 0.9, cy: 0.1, r: 220, speed: -.0002, phase: 1, col: 'rgba(0,151,255,.05)' },
                { cx: 0.5, cy: 0.5, r: 340, speed: .00015, phase: 2, col: 'rgba(0,212,170,.03)' },
            ];
            function drawOrbits(time) {
                orbits.forEach(function (o) {
                    o.phase += o.speed;
                    ctx.beginPath();
                    ctx.ellipse(o.cx * W, o.cy * H, o.r, o.r * .45, o.phase, 0, Math.PI * 2);
                    ctx.strokeStyle = o.col;
                    ctx.lineWidth = 1;
                    ctx.globalAlpha = 1;
                    ctx.stroke();
                    /* Dot on orbit */
                    var dotX = o.cx * W + Math.cos(o.phase * 15) * o.r;
                    var dotY = o.cy * H + Math.sin(o.phase * 15) * o.r * .45;
                    ctx.beginPath();
                    ctx.arc(dotX, dotY, 2.5, 0, Math.PI * 2);
                    ctx.fillStyle = o.col.replace('.', ',1)').replace('rgba(', 'rgb(').split(',1)')[0] + ')';
                    ctx.globalAlpha = .6;
                    ctx.fill();
                });
            }

            function init() {
                resize();
                particles = [];
                for (var i = 0; i < 70; i++) particles.push(new Particle());
                lines = [];
                for (var j = 0; j < 25; j++) {
                    var l = new Line();
                    l.life = Math.random() * l.maxLife;
                    lines.push(l);
                }
                nodes = [];
                for (var k = 0; k < 10; k++) nodes.push(new Node());
            }

            function animate() {
                ctx.clearRect(0, 0, W, H);

                /* Deep bg gradient */
                var bg = ctx.createRadialGradient(W * .5, H * .5, 0, W * .5, H * .5, W * .7);
                bg.addColorStop(0, 'rgba(10,18,40,.98)');
                bg.addColorStop(1, 'rgba(6,12,24,1)');
                ctx.fillStyle = bg;
                ctx.globalAlpha = 1;
                ctx.fillRect(0, 0, W, H);

                drawOrbits();
                drawConnections();

                lines.forEach(function (l) { l.update(); l.draw(); });
                particles.forEach(function (p) { p.update(); p.draw(); });
                nodes.forEach(function (n) { n.update(); n.draw(); });

                ctx.globalAlpha = 1;
                RAF = requestAnimationFrame(animate);
            }

            window.addEventListener('resize', function () {
                resize();
                init();
            });
            window.addEventListener('mousemove', function (e) {
                mouse.x = e.clientX;
                mouse.y = e.clientY;
            });

            init();
            animate();
        })();
    </script>
</body>
</html>