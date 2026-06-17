<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="header.aspx.vb" Inherits="WebCRUD.header1" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>Header</title>

    <%-- ANTI-FLASH --%>
    <script>
        (function () {
            var t = localStorage.getItem('mfg-theme') || 'light';
            var h = document.documentElement;
            h.setAttribute('data-theme', t);
            h.style.background = (t === 'dark') ? '#060c18' : '#0f172a';
            h.style.colorScheme = (t === 'dark') ? 'dark' : 'light';
        })();
    </script>

    <link href="../Assets/css/bootstrap.min.css" rel="stylesheet" />
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" />
    <link rel="preconnect" href="https://fonts.googleapis.com" />
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin="true" />
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@300;400;500;600;700&family=JetBrains+Mono:wght@400;500&display=swap" rel="stylesheet" />
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons/font/bootstrap-icons.css" />

    <style>
        :root {
            --font:      'DM Sans', sans-serif;
            --font-mono: 'JetBrains Mono', monospace;
            --accent:    #00d4aa;
            --accent-2:  #0097ff;
            --danger:    #ef4444;

            --hdr-bg:     linear-gradient(135deg, #0f172a 0%, #1a2744 60%, #0f172a 100%);
            --hdr-border: rgba(0,212,170,.2);
            --hdr-text:   #e2e8f0;
            --hdr-muted:  #64748b;
        }
        [data-theme="dark"] {
            --hdr-bg:     linear-gradient(135deg, #060c18 0%, #0a1628 60%, #060c18 100%);
            --hdr-border: rgba(0,212,170,.12);
        }

        *, *::before, *::after { margin: 0; padding: 0; box-sizing: border-box; }
        html { background: var(--hdr-bg); }
        body {
            font-family: var(--font);
            background: transparent; color: var(--hdr-text);
            margin: 0; padding: 0;
            transition: background .3s;
        }
        form { margin: 0 !important; padding: 0 !important; border: none !important; }

        /* ══ HEADER BAR ══ */
        .page-header {
            background: var(--hdr-bg);
            padding: 0 24px;
            height: 73px;
            border-bottom: 1px solid var(--hdr-border);
            box-shadow: 0 2px 20px rgba(0,0,0,.4);
            display: flex; align-items: center;
            position: relative; overflow: hidden;
            opacity: 0; transform: translateY(-4px);
            transition: opacity .2s, transform .2s, background .3s;
        }
        .page-header::before {
            content: '';
            position: absolute; top: 0; left: 0; right: 0; height: 1px;
            background: linear-gradient(90deg, transparent, var(--accent) 50%, transparent);
            opacity: .55;
        }
        .page-header.visible { opacity: 1; transform: translateY(0); }

        .hdr-content {
            display: flex; align-items: center;
            justify-content: space-between;
            gap: 16px; width: 100%;
        }

        /* Left: page icon + title */
        .hdr-left { display: flex; align-items: center; gap: 12px; }
        .page-icon-box {
            width: 32px; height: 32px;
            border-radius: 7px;
            background: linear-gradient(135deg, rgba(0,212,170,.15), rgba(0,151,255,.15));
            border: 1px solid rgba(0,212,170,.25);
            display: flex; align-items: center; justify-content: center;
            color: var(--accent); font-size: 14px;
            flex-shrink: 0;
        }
        .page-title {
            font-size: 15px; font-weight: 600;
            color: #fff; letter-spacing: .2px;
        }

        /* Right section */
        .hdr-right { display: flex; align-items: center; gap: 20px; }

        .datetime-wrap {
            display: flex; flex-direction: column; align-items: flex-end; gap: 0;
        }
        .time-val {
            font-family: var(--font-mono);
            font-size: 14px; font-weight: 600;
            color: #fff; letter-spacing: 1px; line-height: 1.2;
        }
        .date-val {
            font-size: 10.5px; color: var(--hdr-muted); font-weight: 400;
        }

        .v-sep {
            width: 1px; height: 32px;
            background: linear-gradient(180deg, transparent, rgba(255,255,255,.12), transparent);
        }

        .user-block { display: flex; align-items: center; gap: 10px; }
        .user-avatar {
            width: 34px; height: 34px;
            background: linear-gradient(135deg, var(--accent), var(--accent-2));
            border-radius: 50%;
            display: flex; align-items: center; justify-content: center;
            color: #0f172a; font-size: 14px; font-weight: 700;
            box-shadow: 0 2px 8px rgba(0,212,170,.25);
            flex-shrink: 0;
        }
        .user-info { display: flex; flex-direction: column; gap: 1px; }
        .user-name {
            font-size: 13px; font-weight: 600; color: #fff; line-height: 1.2;
        }
        .user-role {
            font-size: 9.5px; color: var(--accent);
            font-family: var(--font-mono); letter-spacing: .8px;
            text-transform: uppercase;
        }

        .btn-logout {
            padding: 6px 14px;
            border-radius: 7px;
            border: 1px solid rgba(255,255,255,.1);
            background: rgba(255,255,255,.05);
            color: var(--hdr-muted);
            cursor: pointer; font-size: 12px; font-weight: 500;
            font-family: var(--font);
            display: inline-flex; align-items: center; gap: 6px;
            text-decoration: none; transition: all .2s; white-space: nowrap;
            backdrop-filter: blur(4px);
        }
        .btn-logout:hover {
            background: rgba(239,68,68,.15);
            border-color: rgba(239,68,68,.4);
            color: #fca5a5;
            transform: translateY(-1px);
        }

        @media (max-width: 768px) {
            .page-header { padding: 0 14px; }
            .datetime-wrap, .user-info, .v-sep { display: none; }
            .hdr-right { gap: 10px; }
        }
    </style>
</head>

<body>
    <form id="form1" runat="server">
        <div class="page-header" id="pageHeader">
            <div class="hdr-content">

                <!-- Left: page icon + title -->
                <div class="hdr-left">
                    <div class="page-icon-box">
                        <i class="fas fa-sliders-h" id="pageIcon"></i>
                    </div>
                    <span class="page-title" id="pageTitle">Dashboard</span>
                </div>

                <!-- Right: clock + user + logout -->
                <div class="hdr-right">
                    <div class="datetime-wrap">
                        <span class="time-val" id="clockTime">00:00:00</span>
                        <span class="date-val" id="clockDate">Loading...</span>
                    </div>
                    <div class="v-sep"></div>
                    <div class="user-block">
                        <div class="user-avatar"><i class="fas fa-user"></i></div>
                        <div class="user-info">
                            <span class="user-name" id="userNameName" runat="server"></span>
                            <span class="user-role" id="userRole" runat="server"></span>
                        </div>
                    </div>
                    <asp:LinkButton ID="btnLogout" runat="server" CssClass="btn-logout"
                        OnClick="btnLogout_Click"
                        OnClientClick="return confirm('Are you sure you want to logout?');">
                        <i class="fas fa-sign-out-alt"></i> Logout
                    </asp:LinkButton>
                </div>

            </div>
        </div>
    </form>

    <script src="../Assets/js/bootstrap.bundle.min.js"></script>
    <script>
        var THEME_KEY = 'mfg-theme';

        /* Clock */
        function tickClock() {
            var now = new Date();
            var pad = function (n) { return String(n).padStart(2, '0'); };
            var days = ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'];
            var months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
            var t = document.getElementById('clockTime');
            var d = document.getElementById('clockDate');
            if (t) t.textContent = pad(now.getHours()) + ':' + pad(now.getMinutes()) + ':' + pad(now.getSeconds());
            if (d) d.textContent = days[now.getDay()] + ', ' + now.getDate() + ' ' + months[now.getMonth()] + ' ' + now.getFullYear();
        }
        tickClock();
        setInterval(tickClock, 1000);

        /* Fade-in */
        window.addEventListener('load', function () {
            requestAnimationFrame(function () {
                var h = document.getElementById('pageHeader');
                if (h) h.classList.add('visible');
            });
        });

        /* postMessage from child pages → update title/icon */
        window.addEventListener('message', function (e) {
            if (!e.data) return;
            if (e.data.type === 'setHeaderInfo') {
                var t = document.getElementById('pageTitle');
                var i = document.getElementById('pageIcon');
                if (t && e.data.title) t.textContent = e.data.title;
                if (i && e.data.icon) i.className = e.data.icon;
            }
            /* Theme broadcast from sidebar → re-apply here */
            if (e.data.type === 'themeChange') {
                applyThemeHere(e.data.theme);
            }
        });

        function applyThemeHere(t) {
            var h = document.documentElement;
            h.setAttribute('data-theme', t);
            h.style.background = (t === 'dark') ? '#060c18' : '#0f172a';
            h.style.colorScheme = (t === 'dark') ? 'dark' : 'light';
        }

        /* BroadcastChannel — instant same-origin cross-frame */
        try {
            var _hdrBc = new BroadcastChannel('mfg-theme-channel');
            _hdrBc.onmessage = function (e) {
                if (e.data && e.data.theme) applyThemeHere(e.data.theme);
            };
        } catch (e) { }

        /* postMessage fallback (from parent relay) */
        window.addEventListener('message', function (e) {
            if (e.data && e.data.type === 'themeChange') {
                applyThemeHere(e.data.theme);
            }
            /* If we're in a frame and parent has frames, relay to all siblings */
            if (e.data && e.data.type === 'setHeaderInfo') {
                var t = document.getElementById('pageTitle');
                var i = document.getElementById('pageIcon');
                if (t && e.data.title) t.textContent = e.data.title;
                if (i && e.data.icon) i.className = e.data.icon;
            }
        });

        /* localStorage sync (cross-tab) */
        window.addEventListener('storage', function (e) {
            if (e.key === THEME_KEY && e.newValue) applyThemeHere(e.newValue);
        });

        window.addEventListener('load', function () {

            var userName = document.getElementById('<%= userNameName.ClientID %>').innerText;
            var userRole = document.getElementById('<%= userRole.ClientID %>').innerText;

            if (window.parent) {
                window.parent.postMessage({
                    type: 'setUserInfo',
                    user: userName,
                    role: userRole
                }, '*');
            }

        });
    </script>
</body>
</html>
