<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="login.aspx.vb" Inherits="WebCRUD.login" EnableEventValidation="false" %>

<!DOCTYPE html>
<html lang="en">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Sign in &middot; Maintenance Platform</title>

    <link rel="preconnect" href="https://fonts.googleapis.com" />
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin="crossorigin" />
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&family=JetBrains+Mono:wght@400;500&display=swap" rel="stylesheet" />

    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        html, body { height: 100%; }
        body { font-family: 'Plus Jakarta Sans', sans-serif; background: #06120c; color: #0a2016; }
        .mono { font-family: 'JetBrains Mono', monospace; }
        a { text-decoration: none; }

        @keyframes floatBadge { 0%, 100% { transform: translateY(0); } 50% { transform: translateY(-6px); } }
        @keyframes drawIn { from { opacity: 0; transform: translateY(10px); } to { opacity: 1; transform: translateY(0); } }
        @keyframes shake { 10%, 90% { transform: translateX(-1px); } 20%, 80% { transform: translateX(2px); } 30%, 50%, 70% { transform: translateX(-4px); } 40%, 60% { transform: translateX(4px); } }

        .wrap { display: flex; width: 100%; min-height: 100vh; overflow: hidden; }

        /* ---------- LEFT PANEL ---------- */
        .panel {
            position: relative; flex: 1.2; min-width: 0;
            background: linear-gradient(155deg, #07150d 0%, #0b2417 52%, #082016 100%);
            overflow: hidden; display: flex; flex-direction: column; justify-content: space-between;
            padding: 44px 52px;
        }
        .panel canvas { position: absolute; inset: 0; width: 100%; height: 100%; display: block; }
        .panel .glow { position: absolute; inset: 0; pointer-events: none;
            background: radial-gradient(115% 80% at 25% 18%, rgba(52,211,153,0.10), transparent 58%); }

        .brand { position: relative; z-index: 3; display: flex; align-items: center; gap: 13px; }
        .brand .logo { width: 38px; height: 38px; border: 1.5px solid #34d399; border-radius: 11px;
            display: flex; align-items: center; justify-content: center; box-shadow: 0 0 26px rgba(52,211,153,0.3); }
        .brand .logo i { width: 14px; height: 14px; border: 1.5px solid #34d399; border-radius: 3px; transform: rotate(45deg); display: block; }
        .brand .name { color: #eafaf2; font-weight: 800; font-size: 16px; letter-spacing: 0.01em; line-height: 1.15; }
        .brand .sub { color: #34d399; font-size: 10px; letter-spacing: 0.22em; text-transform: uppercase; margin-top: 2px; }

        .center { position: relative; z-index: 3; max-width: 480px; }
        .status { color: #34d399; font-size: 11px; letter-spacing: 0.2em; text-transform: uppercase;
            margin-bottom: 18px; display: flex; align-items: center; gap: 9px; }
        .status .dot { width: 7px; height: 7px; border-radius: 50%; background: #34d399; box-shadow: 0 0 10px #34d399; }
        .center h2 { color: #f4fbf7; font-size: 40px; line-height: 1.1; font-weight: 800; letter-spacing: -0.025em; }
        .center p { color: #9fc4b2; font-size: 15px; line-height: 1.65; margin-top: 20px; max-width: 420px; }

        .feats { margin-top: 34px; display: flex; flex-direction: column; gap: 16px; }
        .feat { display: flex; align-items: center; gap: 14px; animation: drawIn .6s ease both; }
        .feat .ic { width: 38px; height: 38px; flex-shrink: 0; border-radius: 10px; background: rgba(52,211,153,0.1);
            border: 1px solid rgba(52,211,153,0.25); display: flex; align-items: center; justify-content: center;
            color: #34d399; font-size: 15px; }
        .feat .t { color: #eafaf2; font-weight: 600; font-size: 14.5px; }
        .feat .d { color: #86a896; font-size: 12.5px; margin-top: 2px; }

        .stats { position: relative; z-index: 3; display: flex; align-items: center; gap: 40px; }
        .stats .v { color: #f4fbf7; font-size: 24px; font-weight: 800; letter-spacing: -0.02em; }
        .stats .v span { color: #34d399; }
        .stats .k { color: #7e9c8c; font-size: 10.5px; text-transform: uppercase; letter-spacing: 0.12em; margin-top: 4px; }
        .stats .sep { width: 1px; height: 34px; background: rgba(255,255,255,0.1); }

        .badge { position: absolute; top: 44px; right: 44px; z-index: 3; animation: floatBadge 5s ease-in-out infinite; }
        .badge span { font-size: 10.5px; color: #bfe0d0; border: 1px solid rgba(52,211,153,0.28);
            background: rgba(11,36,23,0.55); border-radius: 8px; padding: 9px 13px; letter-spacing: 0.06em; }
        .badge span b { color: #34d399; }

        /* ---------- RIGHT FORM ---------- */
        .form { width: 500px; flex-shrink: 0; background: #ffffff; display: flex; align-items: center; justify-content: center; padding: 48px 60px; }
        .form-inner { width: 100%; max-width: 368px; }

        .dept { display: inline-flex; align-items: center; gap: 7px; font-size: 10.5px; letter-spacing: 0.16em;
            color: #0f9d63; text-transform: uppercase; margin-bottom: 18px; background: #eef7f1;
            border: 1px solid #d6ebdf; border-radius: 7px; padding: 6px 11px; }
        .form-inner h1 { color: #0a2016; font-size: 34px; font-weight: 1000; letter-spacing: -0.03em; line-height: 1.1; }
        .lead { color: #5e7568; font-size: 14.5px; margin-top: 14px; line-height: 1.55; }

        .err { display: flex; align-items: flex-start; gap: 10px; margin-top: 22px; padding: 12px 14px;
            background: #fdeeee; border: 1px solid #f4c9c9; border-radius: 11px; color: #b3261e;
            font-size: 13px; line-height: 1.45; animation: shake .4s ease; }
        .err .x { font-weight: 800; }

        .fields { margin-top: 30px; display: flex; flex-direction: column; gap: 18px; }
        .field { display: flex; flex-direction: column; gap: 8px; }
        .field .row { display: flex; align-items: center; justify-content: space-between; }
        .field label.lab { font-size: 12.5px; font-weight: 600; color: #374b40; letter-spacing: 0.01em; }
        .field a.link { font-size: 12px; color: #0f9d63; font-weight: 600; }

        .inbox { position: relative; display: flex; align-items: center; }
        .inp {
            width: 100%; background: #f5f8f6; border: 1.5px solid #e2e9e4; border-radius: 12px;
            padding: 14px 15px; color: #0a2016; font-size: 14.5px; font-family: 'Plus Jakarta Sans', sans-serif;
            outline: none; transition: border-color .2s, box-shadow .2s;
        }
        .inp.pw { padding-right: 50px; }
        .inp::placeholder { color: #9bafa3; }
        .inp:focus { border-color: #0f9d63; box-shadow: 0 0 0 3px rgba(15,157,99,0.14); }
        .toggle { position: absolute; right: 8px; background: none; border: none; cursor: pointer; padding: 8px;
            color: #6c8475; font-size: 11px; font-weight: 600; font-family: 'JetBrains Mono', monospace; }

        /* custom remember-me checkbox (asp:CheckBox => span > input + label) */
        .remember { margin-top: 2px; }
        .remember input[type="checkbox"] { position: absolute; opacity: 0; width: 0; height: 0; }
        .remember label { position: relative; padding-left: 28px; font-size: 13px; color: #5e7568; cursor: pointer; user-select: none; line-height: 18px; }
        .remember label::before { content: ""; position: absolute; left: 0; top: 0; width: 18px; height: 18px;
            border-radius: 5px; border: 1.5px solid #c4d2c9; background: #fff; transition: all .15s; }
        .remember label::after { content: ""; position: absolute; left: 6px; top: 2px; width: 5px; height: 10px;
            border: solid #fff; border-width: 0 2px 2px 0; transform: rotate(45deg) scale(0); transition: transform .15s; }
        .remember input[type="checkbox"]:checked + label::before { background: #0f9d63; border-color: #0f9d63; }
        .remember input[type="checkbox"]:checked + label::after { transform: rotate(45deg) scale(1); }

        .btn { margin-top: 8px; width: 100%; background: #0f9d63; color: #fff; border: none; border-radius: 12px;
            padding: 15px; font-size: 15px; font-weight: 700; font-family: 'Plus Jakarta Sans', sans-serif;
            letter-spacing: 0.01em; cursor: pointer; transition: transform .12s, box-shadow .2s, background .2s;
            box-shadow: 0 8px 26px rgba(15,157,99,0.32); display: flex; align-items: center; justify-content: center; gap: 9px; }
        .btn:hover { background: #0d8c58; }
        .btn:active { transform: scale(0.985); background: #0c8453; }

        .divider { display: flex; align-items: center; gap: 14px; margin: 26px 0; }
        .divider .l { flex: 1; height: 1px; background: #e7ede9; }
        .divider span { font-size: 11px; color: #9bafa3; font-family: 'JetBrains Mono', monospace; letter-spacing: 0.12em; }

        .sso { width: 100%; background: #fff; color: #1d3328; border: 1.5px solid #e2e9e4; border-radius: 12px;
            padding: 13px; font-size: 13.5px; font-weight: 600; font-family: 'Plus Jakarta Sans', sans-serif;
            cursor: pointer; display: flex; align-items: center; justify-content: center; gap: 10px; transition: border-color .2s, background .2s; }
        .sso:hover { border-color: #0f9d63; background: #f5fbf8; }
        .sso .g { font-family: 'JetBrains Mono', monospace; font-size: 13px; color: #0f9d63; }

        .foot { text-align: center; font-size: 13px; color: #5e7568; margin-top: 28px; }
        .foot a { color: #0f9d63; font-weight: 700; }

        @media (max-width: 900px) {
            .panel { display: none; }
            .form { width: 100%; }
        }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <div class="wrap">

            <!-- LEFT: dark green engineering animation -->
            <div class="panel">
                <canvas id="net"></canvas>
                <div class="glow"></div>

                <div class="brand">
   
                    <div class="brand-logo-box">
                        <img src="../../Assets/images/sch-logo-green.png" style="height: 40px; top:3px"/>
                    </div>
            
                    <div>
                        <div class="name">Maintenance Platform</div>
                        <div class="sub mono">Industrial MES</div>
                    </div>
                </div>

                <div class="center">
                    <div class="status mono"><span class="dot"></span> Manufacturing Execution System &middot; Online</div>
                    <h2>Real-time visibility<br />into your production<br />operations.</h2>
                    <p>OEE, asset status, and full traceability &mdash; a unified workspace for the Test &amp; Maintenance department.</p>

                    <div class="feats">
                        <div class="feat" style="animation-delay:.05s;">
                            <div class="ic mono">&#8892;</div>
                            <div><div class="t">Live OEE dashboards</div><div class="d">Availability, performance &amp; quality per line.</div></div>
                        </div>
                        <div class="feat" style="animation-delay:.15s;">
                            <div class="ic mono">&#8997;</div>
                            <div><div class="t">Equipment &amp; asset status</div><div class="d">Track breakdowns and preventive maintenance.</div></div>
                        </div>
                        <div class="feat" style="animation-delay:.25s;">
                            <div class="ic mono">&#9671;</div>
                            <div><div class="t">Full traceability</div><div class="d">Label database, audit logs &amp; access control.</div></div>
                        </div>
                    </div>
                </div>

                <div class="stats">
                    <div style="display:none;">
                        <div><div class="v">8</div><div class="k mono">Total equipment</div></div>
                        <div class="sep"></div>
                        <div><div class="v">5</div><div class="k mono">Lines covered</div></div>
                        <div class="sep"></div>
                        <div><div class="v">40.3<span>%</span></div><div class="k mono">Avg OEE</div></div>
                    </div>
                </div>

                <div class="badge"><span class="mono"><b>&#9679;</b> BUILD 3.3.1 &middot; STABLE</span></div>
            </div>

            <!-- RIGHT: white login form -->
            <div class="form">
                <div class="form-inner">

                    <div class="dept mono">Dept &middot; Test &amp; Maintenance</div>
                    <h1>Sign in to the<br />MES platform</h1>
                    <p class="lead">Enter your credentials to access the maintenance workspace.</p>

                    <asp:Panel ID="pnlError" runat="server" Visible="false" CssClass="err">
                        <span class="x">!</span>
                        <span><asp:Literal ID="litError" runat="server"></asp:Literal></span>
                    </asp:Panel>

                    <div class="fields">
                        <div class="field">
                            <label class="lab" for="txtUsername">User ID</label>
                            <div class="inbox">
                                <asp:TextBox ID="txtUsername" runat="server" CssClass="inp" ClientIDMode="Static"
                                    placeholder="e.g. jdoe" autocomplete="username"></asp:TextBox>
                            </div>
                        </div>

                        <div class="field">
                            <div class="row">
                                <label class="lab" for="txtPassword">Password</label>
                            </div>
                            <div class="inbox">
                                <asp:TextBox ID="txtPassword" runat="server" TextMode="Password" CssClass="inp pw"
                                    ClientIDMode="Static" placeholder="&#8226;&#8226;&#8226;&#8226;&#8226;&#8226;&#8226;&#8226;&#8226;&#8226;" autocomplete="current-password"></asp:TextBox>
                                <button type="button" class="toggle" onclick="togglePw(this)">SHOW</button>
                            </div>
                        </div>

                        <div class="remember">
                            <asp:CheckBox ID="chkRememberMe" runat="server" Text="Keep me signed in" />
                        </div>

                        <asp:Button ID="btnLogin" runat="server" Text="Sign in &#8594;" CssClass="btn" OnClick="btnLogin_Click" />
                    </div>

                    <div class="divider"><div class="l"></div><span>OR</span><div class="l"></div></div>

                    <button type="button" class="sso"><span class="g">{ }</span> Continue with SSO</button>


                </div>
            </div>

        </div>
    </form>

    <script>
        // ---------- password show / hide ----------
        function togglePw(btn) {
            var inp = document.getElementById('txtPassword');
            if (!inp) return;
            if (inp.type === 'password') { inp.type = 'text'; btn.textContent = 'HIDE'; }
            else { inp.type = 'password'; btn.textContent = 'SHOW'; }
        }

        // ---------- engineering network animation ----------
        (function () {
            var canvas = document.getElementById('net');
            if (!canvas) return;
            var ctx = canvas.getContext('2d');
            var W = 0, H = 0, dpr = Math.min(window.devicePixelRatio || 1, 2);
            var nodes = [], COUNT = 26, accent = '52,211,153', t0 = performance.now();

            function build() {
                nodes = [];
                for (var i = 0; i < COUNT; i++) {
                    nodes.push({
                        x: Math.random() * W, y: Math.random() * H,
                        vx: (Math.random() - 0.5) * 0.22, vy: (Math.random() - 0.5) * 0.22,
                        r: Math.random() * 1.6 + 1.2, hub: Math.random() < 0.22
                    });
                }
            }
            function resize() {
                var r = canvas.getBoundingClientRect();
                W = r.width; H = r.height;
                canvas.width = W * dpr; canvas.height = H * dpr;
                ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
                build();
            }
            window.addEventListener('resize', resize);

            function draw(now) {
                var t = (now - t0) / 1000;
                ctx.clearRect(0, 0, W, H);

                var grid = 46;
                ctx.lineWidth = 1;
                ctx.strokeStyle = 'rgba(52,211,153,0.05)';
                ctx.beginPath();
                for (var x = 0; x < W; x += grid) { ctx.moveTo(x, 0); ctx.lineTo(x, H); }
                for (var y = 0; y < H; y += grid) { ctx.moveTo(0, y); ctx.lineTo(W, y); }
                ctx.stroke();

                for (var n = 0; n < nodes.length; n++) {
                    var a = nodes[n];
                    a.x += a.vx; a.y += a.vy;
                    if (a.x < 0 || a.x > W) a.vx *= -1;
                    if (a.y < 0 || a.y > H) a.vy *= -1;
                }
                for (var i = 0; i < nodes.length; i++) {
                    for (var j = i + 1; j < nodes.length; j++) {
                        var p1 = nodes[i], p2 = nodes[j];
                        var dx = p1.x - p2.x, dy = p1.y - p2.y, d = Math.sqrt(dx * dx + dy * dy);
                        if (d < 165) {
                            var alpha = (1 - d / 165) * 0.5;
                            ctx.strokeStyle = 'rgba(' + accent + ',' + (alpha * 0.6) + ')';
                            ctx.lineWidth = 1;
                            ctx.beginPath(); ctx.moveTo(p1.x, p1.y); ctx.lineTo(p2.x, p2.y); ctx.stroke();
                            var pr = (t * 0.35 + (i + j) * 0.13) % 1;
                            var px = p1.x + (p2.x - p1.x) * pr, py = p1.y + (p2.y - p1.y) * pr;
                            ctx.fillStyle = 'rgba(' + accent + ',' + alpha + ')';
                            ctx.beginPath(); ctx.arc(px, py, 1.3, 0, Math.PI * 2); ctx.fill();
                        }
                    }
                }
                for (var k = 0; k < nodes.length; k++) {
                    var nd = nodes[k];
                    if (nd.hub) {
                        var pulse = (Math.sin(t * 2 + nd.x) + 1) / 2;
                        ctx.strokeStyle = 'rgba(' + accent + ',' + (0.18 + pulse * 0.22) + ')';
                        ctx.lineWidth = 1;
                        ctx.beginPath(); ctx.arc(nd.x, nd.y, 7 + pulse * 5, 0, Math.PI * 2); ctx.stroke();
                    }
                    ctx.fillStyle = nd.hub ? 'rgba(120,240,190,0.95)' : 'rgba(' + accent + ',0.8)';
                    ctx.beginPath(); ctx.arc(nd.x, nd.y, nd.r, 0, Math.PI * 2); ctx.fill();
                }
                requestAnimationFrame(draw);
            }
            resize();
            requestAnimationFrame(draw);
        })();
    </script>
</body>
</html>
