<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="sidebar.aspx.vb" Inherits="WebCRUD.sidebar1" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>Sidebar</title>

    <%-- ANTI-FLASH: apply theme before ANY render --%>
    <script>
        (function () {
            var t = localStorage.getItem('mfg-theme') || 'light';
            var h = document.documentElement;
            h.setAttribute('data-theme', t);
            h.style.background = t === 'dark' ? '#06120c' : '#0a1f15';
        })();
    </script>

    <link href="../Assets/css/bootstrap.min.css" rel="stylesheet" />
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" />
    <link rel="preconnect" href="https://fonts.googleapis.com" />
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin="true" />
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&family=JetBrains+Mono:wght@400;500&display=swap" rel="stylesheet" />
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons/font/bootstrap-icons.css" />

    <style>
        /* ══ VARIABLES ══ */
        :root {
            --font:       'Plus Jakarta Sans', sans-serif;
            --font-mono:  'JetBrains Mono', monospace;
            --accent:     #34d399;
            --accent-d:   #0f9d63;
            --accent-2:   #10b981;

            --sb-bg:         #0a1f15;
            --sb-bg2:        #0e2a1c;
            --sb-border:     rgba(52,211,153,.15);
            --sb-text:       #6e8779;
            --sb-text-hover: #eafaf2;
            --sb-hover:      rgba(52,211,153,.08);
            --sb-active:     rgba(52,211,153,.13);
            --sb-divider:    rgba(52,211,153,.12);
            --sb-label:      #3a5044;
            --sb-sub-bg:     rgba(0,0,0,.25);
            --sb-footer-bg:  rgba(0,0,0,.3);

            --tog-bg:    #15301f;
            --tog-knob:  #4a6356;
            --tog-knob-on: #34d399;

            --sb-w:  80px;
            --sb-wx: 280px;
            --r:     8px;
            --r-md:  12px;
        }
        [data-theme="dark"] {
            --sb-bg:        #06120c;
            --sb-bg2:       #0a1c12;
            --sb-border:    rgba(52,211,153,.10);
            --sb-footer-bg: rgba(0,0,0,.4);
        }

        /* ══ BASE ══ */
        *, *::before, *::after { margin: 0; padding: 0; box-sizing: border-box; }
        html, body { height: 100%; overflow: hidden; }
        body { font-family: var(--font); background: transparent; color: #fff; }
        ul, li { list-style: none; margin: 0; padding: 0; }
        a { text-decoration: none; }

        /* ══ SIDEBAR SHELL ══ */
        html, body { transition: background .25s ease !important; }
        .sidebar {
            position: relative;
            width: var(--sb-w);
            height: 100vh;
            background: var(--sb-bg);
            display: flex;
            flex-direction: column;
            overflow: hidden;
            transition: width .4s cubic-bezier(.4,0,.2,1), background .25s ease;
            border-right: 1px solid var(--sb-border);
        }
        .sidebar:hover { width: var(--sb-wx); }

        /* Glow edge */
        .sidebar::after {
            content: '';
            position: absolute;
            top: 0; right: 0; bottom: 0; width: 1px;
            background: linear-gradient(180deg,
                transparent 0%,
                rgba(52,211,153,.35) 30%,
                rgba(16,185,129,.2) 70%,
                transparent 100%);
            pointer-events: none;
        }

        /* ══ HEADER / LOGO ══ */
        .sb-header {
            padding: 16px 15px;
            border-bottom: 1px solid var(--sb-border);
            display: flex;
            align-items: center;
            min-height: 68px;
            flex-shrink: 0;
            overflow: hidden;
            position: relative;
            background: rgba(0,0,0,.25);
        }
        .sb-header::before {
            content: '';
            position: absolute; top: 0; left: 0; right: 0; height: 1px;
            background: linear-gradient(90deg, transparent, rgba(52,211,153,.5), transparent);
        }
        .logo-wrap {
            display: flex; align-items: center; gap: 12px; white-space: nowrap;
        }
        .logo-icon-box {
            width: 40px; height: 40px;
            background: linear-gradient(135deg, var(--accent) 0%, var(--accent-d) 100%);
            border-radius: var(--r);
            display: flex; align-items: center; justify-content: center;
            font-size: 19px; color: #06120c;
            box-shadow: 0 2px 12px rgba(52,211,153,.35);
            flex-shrink: 0;
            transition: transform .25s;
        }
        .sidebar:hover .logo-icon-box { transform: rotate(-6deg) scale(1.06); }
        .logo-icon { width: 26px; height: 26px; object-fit: contain; }

        .logo-text {
            opacity: 0; transform: translateX(-10px);
            transition: opacity .22s .06s, transform .22s .06s;
            overflow: hidden;
        }
        .sidebar:hover .logo-text { opacity: 1; transform: translateX(0); }
        .logo-name {
            display: block; font-size: 13.5px; font-weight: 700;
            color: #fff; letter-spacing: .3px; line-height: 1.2;
        }
        .logo-sub {
            display: block; font-size: 9.5px; font-weight: 500;
            color: var(--accent); letter-spacing: 1.6px;
            text-transform: uppercase; font-family: var(--font-mono);
        }

        /* ══ NAV BODY ══ */
        .sb-body {
            flex: 1; overflow-y: auto; overflow-x: hidden;
            padding: 8px 0;
            scrollbar-width: thin;
            scrollbar-color: rgba(52,211,153,.2) transparent;
        }
        .sb-body::-webkit-scrollbar { width: 2px; }
        .sb-body::-webkit-scrollbar-thumb { background: rgba(52,211,153,.2); border-radius: 4px; }

        /* ══ NAV ITEMS ══ */
        .nav-link {
            display: flex; align-items: center; gap: 11px;
            padding: 9px 16px;
            margin: 1px 8px;
            border-radius: var(--r);
            color: var(--sb-text);
            font-size: 13px; font-weight: 400;
            transition: background .18s, color .18s;
            position: relative; white-space: nowrap; cursor: pointer;
        }
        .nav-link:hover {
            background: var(--sb-hover);
            color: var(--sb-text-hover);
        }
        .nav-link.active {
            background: var(--sb-active);
            color: #fff;
            font-weight: 600;
        }
        .nav-link.active::before {
            content: '';
            position: absolute; left: 0; top: 22%; bottom: 22%;
            width: 3px;
            background: var(--accent);
            border-radius: 0 3px 3px 0;
        }

        .nav-icon {
            width: 22px; height: 22px;
            display: flex; align-items: center; justify-content: center;
            font-size: 15px; flex-shrink: 0;
            color: var(--sb-text);
            transition: color .2s, transform .2s;
        }
        .nav-link:hover .nav-icon { color: var(--accent); transform: scale(1.12); }
        .nav-link.active .nav-icon { color: var(--accent); }

        .nav-text {
            font-size: 13px;
            opacity: 0; transform: translateX(-8px);
            transition: opacity .22s, transform .22s;
            overflow: hidden;
        }
        .sidebar:hover .nav-text { opacity: 1; transform: translateX(0); }

        .nav-chevron {
            margin-left: auto; font-size: 10px;
            color: var(--sb-label);
            transition: transform .25s;
            flex-shrink: 0;
            display: none;
        }
        .sidebar:hover .nav-chevron { display: block; }
        .nav-link.open .nav-chevron { transform: rotate(180deg); }

        /* Section labels */
        .menu-label {
            color: var(--sb-label);
            font-size: 9.5px; font-weight: 700;
            text-transform: uppercase; letter-spacing: 1.6px;
            padding: 14px 24px 5px;
            font-family: var(--font-mono);
            opacity: 0; transform: translateX(-6px);
            transition: opacity .22s, transform .22s;
            white-space: nowrap;
        }
        .sidebar:hover .menu-label { opacity: 1; transform: translateX(0); }

        /* Divider */
        .menu-divider {
            height: 1px;
            background: linear-gradient(90deg, transparent, var(--sb-divider) 50%, transparent);
            margin: 6px 10px;
        }

        /* Submenu */
        .submenu {
            display: none;
            background: var(--sb-sub-bg);
            border-left: 2px solid rgba(52,211,153,.2);
            margin: 0 8px 2px 18px;
            border-radius: 0 0 var(--r) var(--r);
            overflow: hidden;
        }
        .submenu.open { display: block; }
        .submenu .nav-link {
            padding: 7px 14px 7px 16px;
            margin: 0; border-radius: 0; font-size: 12.5px;
        }
        .submenu .nav-icon { font-size: 13px; width: 18px; height: 18px; }

        /* ══ FOOTER — THEME TOGGLE ══ */
        .sb-footer {
            padding: 12px 14px;
            background: var(--sb-footer-bg);
            border-top: 1px solid var(--sb-border);
            flex-shrink: 0;
            overflow: hidden;
        }

        .theme-row {
            display: flex; align-items: center; gap: 10px;
            cursor: pointer; user-select: none;
            padding: 7px 8px;
            border-radius: var(--r);
            transition: background .2s;
            position: relative;
            color: var(--sb-text);
font-size: 13px; font-weight: 400;
        }
        .theme-row:hover { background: var(--sb-hover); }

        /* Icon changes based on current theme */
        .theme-icon-wrap {
            width: 22px; height: 22px;
            display: flex; align-items: center; justify-content: center;
            font-size: 15px; flex-shrink: 0;
            color: var(--sb-text);
            transition: color .3s, transform .4s;
        }
        [data-theme="dark"] .theme-icon-wrap { color: var(--accent); }
        .theme-row:hover .theme-icon-wrap { transform: rotate(20deg); }

        .theme-label {
            font-size: 12px; font-weight: 500;
            color: var(--sb-text); flex: 1;
            white-space: nowrap;
            opacity: 0; transform: translateX(-6px);
            transition: opacity .22s, transform .22s, color .3s;
        }
        .sidebar:hover .theme-label { opacity: 1; transform: translateX(0); }
        [data-theme="dark"] .theme-label { color: var(--accent); }

        /* The toggle track */
        .tog-track {
            width: 38px; height: 21px;
            background: var(--tog-bg);
            border-radius: 100px;
            position: relative;
            border: 1px solid rgba(255,255,255,.08);
            flex-shrink: 0;
            transition: background .3s;
            opacity: 0;
            pointer-events: none;
        }
        .sidebar:hover .tog-track { opacity: 1; pointer-events: auto; }
        [data-theme="dark"] .tog-track { background: rgba(52,211,153,.15); }

        .tog-knob {
            width: 15px; height: 15px;
            background: var(--tog-knob);
            border-radius: 50%;
            position: absolute; top: 2px; left: 2px;
            transition: transform .3s cubic-bezier(.4,0,.2,1), background .3s;
            box-shadow: 0 1px 4px rgba(0,0,0,.4);
        }
        [data-theme="dark"] .tog-knob {
            transform: translateX(17px);
            background: var(--tog-knob-on);
        }

        /* Tooltip on collapsed */
        .theme-row[title]:not(:hover)::after { content: none; }

        /* ══ LOG OUT BUTTON ══ */
        .logout-btn {
            display: flex; align-items: center; gap: 11px;
            width: 100%;
            padding: 9px 8px;
            margin-bottom: 6px;
            border-radius: var(--r);
            color: #e8897f;
            font-family: var(--font);
            font-size: 13px; font-weight: 500;
            cursor: pointer; user-select: none;
            transition: background .18s, color .18s;
            position: relative;
        }
        .logout-btn:hover {
            background: rgba(229,72,58,.12);
            color: #ff6b5c;
        }
        .logout-btn .nav-icon { color: inherit; }
        .logout-btn:hover .nav-icon { transform: scale(1.1); }
        /* keep label hidden until expanded, like the nav items */
        .logout-btn .nav-text {
            opacity: 0; transform: translateX(-8px);
            transition: opacity .22s, transform .22s;
        }
        .sidebar:hover .logout-btn .nav-text { opacity: 1; transform: translateX(0); }

        /* thin separator between log out and theme toggle */
        .footer-divider {
            height: 1px;
            background: linear-gradient(90deg, transparent, var(--sb-divider) 50%, transparent);
            margin: 2px 4px 8px;
        }

        /* ══ SCROLLBAR for entire page ══ */
        ::-webkit-scrollbar { width: 3px; }
        ::-webkit-scrollbar-thumb { background: rgba(52,211,153,.2); }

        /* di dalam .logout-btn */
        .logout-btn {
            /* tambah ini */
            align-items: center;    /* sudah ada, pastikan tidak override */
            min-height: 38px;       /* ? fix: stabilkan tinggi */
            flex-shrink: 0;         /* ? fix: jangan collapse */
        }

        /* Fix icon transform — center vertically */
        .logout-btn .nav-icon {
            display: flex;
            align-items: center;
            justify-content: center;
            transform-origin: center center;   /* ? ini yang fix vertical shift */
            transition: color .18s, transform .2s;
        }

        .logout-btn:hover .nav-icon {
            transform: scale(1.1);   /* scale dari center, tidak ada vertical move */
            color: #ff6b5c;
        }

        .sb-footer {
            /* tambah */
            min-width: var(--sb-w);   /* ? prevent footer collapse saat animasi width */
        }

        .logout-btn .nav-text {
            /* sudah ada opacity/transform, tambah: */
            flex-shrink: 0;           /* ? prevent text dari squeezing icon */
            white-space: nowrap;
        }
    </style>

</head>

<body>
    <form id="form1" runat="server">
        <asp:Panel ID="pnlSidebar" runat="server">
            <div class="sidebar" id="sidebar">

                <!-- LOGO / HEADER -->
                <div class="sb-header">
                    <div class="logo-wrap" style="margin-left:5px">
                        <div class="logo-icon-box">
                            <img class="logo-icon" src="../Assets/images/sch-logo-white.png" alt="Logo"
                                 onerror="this.style.display='none';this.parentNode.innerHTML='<i class=\'bi bi-cpu\' style=\'font-size:19px;color:#06120c;\'></i>'" />
                        </div>
                        <div class="logo-text">
                            <span class="logo-name">Maintenance Platform</span>
                            <span class="logo-sub">Industrial MES</span>
                        </div>
                    </div>
                </div>

                <!-- NAV BODY -->
                <div class="sb-body" style="margin-left:5px">

                    <li id="liHome" runat="server">
                        <a class="nav-link" href="../Pages/Home/home.aspx" target="mainFrame" data-page="home">
                            <span class="nav-icon"><i class="bi bi-house"></i></span>
                            <span class="nav-text">Home</span>
                        </a>
                    </li>

                    <div class="menu-divider"></div>
                    <div class="menu-label">Operations</div>

                    <!-- Production Dashboard -->
                    <li id="liProductionDashboard" runat="server">
                        <a class="nav-link" href="javascript:void(0);" id="ProductionDashboardToggle" onclick="toggleSubmenu('ProductionDashboardSubmenu',this)">
                            <span class="nav-icon"><i class="bi bi-speedometer2"></i></span>
                            <span class="nav-text">Production Dashboard</span>
                            <i class="fas fa-chevron-down nav-chevron"></i>
                        </a>
                        <ul class="submenu" id="ProductionDashboardSubmenu">
                            <li id="liOEE" runat="server">
                                <a class="nav-link" href="../Pages/OEE-/OEEAutoSync.aspx" target="mainFrame" data-page="oee">
                                    <span class="nav-icon"><i class="bi bi-graph-up-arrow"></i></span>
                                    <span class="nav-text">OEE</span>
                                </a>
                            </li>

                            <li id="liiTACList" runat="server">
                                <a class="nav-link" href="../Pages/iTAC/iTACList.aspx" target="mainFrame" data-page="itaclist">
                                    <span class="nav-icon"><i class="bi bi-view-list"></i></span>
                                    <span class="nav-text">FPY</span>
                                </a>
                            </li>

                            <li id="liProductionProgress" runat="server">
                                <a class="nav-link" href="../Pages/iTAC/WOProgress.aspx" target="mainFrame" data-page="productionprogress">
                                    <span class="nav-icon"><i class="bi bi-kanban"></i></span>
                                    <span class="nav-text">Production Progress</span>
                                </a>
                            </li>
                        </ul>
                    </li>

                    <!-- Product Setting -->
                    <li id="liProductSetting" runat="server">
                        <a class="nav-link" href="javascript:void(0);" id="ProductSettingToggle" onclick="toggleSubmenu('ProductSettingSubmenu',this)">
                            <span class="nav-icon"><i class="bi bi-sliders"></i></span>
                            <span class="nav-text">Product Setting</span>
                            <i class="fas fa-chevron-down nav-chevron"></i>
                        </a>
                        <ul class="submenu" id="ProductSettingSubmenu">
                            <li id="liProductLine" runat="server">
                                <a class="nav-link" href="../Pages/ProductLine/productline.aspx" target="mainFrame" data-page="productline">
                                    <span class="nav-icon"><i class="bi bi-box2"></i></span>
                                    <span class="nav-text">Product Line</span>
                                </a>
                            </li>

                            <li id="liLabelSetting" runat="server">
                                <a class="nav-link" href="../Pages/LabelSetting/labelsetting.aspx" target="mainFrame" data-page="labelsetting">
                                    <span class="nav-icon"><i class="bi bi-sticky"></i></span>
                                    <span class="nav-text">Label Database Editor</span>
                                </a>
                            </li>

                            <li id="liBurnInControl" runat="server">
                                <a class="nav-link" href="../Pages/BurnIn/BurnInControl.aspx" target="mainFrame" data-page="burnincontrol">
                                    <span class="nav-icon"><i class="bi bi-fire"></i></span>
                                    <span class="nav-text">BurnIn Control</span>
                                </a>
                            </li>
                        </ul>
                    </li>

                    <!-- Traceability Status -->
                    <li id="liTraceability" runat="server">
                        <a class="nav-link" href="javascript:void(0);" id="traceabilityToggle" onclick="toggleSubmenu('traceabilitySubmenu',this)">
                            <span class="nav-icon"><i class="bi bi-signpost"></i></span>
                            <span class="nav-text">Traceability</span>
                            <i class="fas fa-chevron-down nav-chevron"></i>
                        </a>
                        <ul class="submenu" id="traceabilitySubmenu">
                            <li id="liE2ESetting" runat="server">
                                <a class="nav-link" href="../Pages/ProductLine/e2esetting.aspx" target="mainFrame" data-page="e2esetting">
                                    <span class="nav-icon"><i class="bi bi-list-task"></i></span>
                                    <span class="nav-text">E2E Setting</span>
                                </a>
                            </li>

                            <li id="liDebugTraceability" runat="server">
                                <a class="nav-link" href="../Pages/ProductLine/debugtraceability.aspx" target="mainFrame" data-page="debugtraceability">
                                    <span class="nav-icon"><i class="bi bi-bug"></i></span>
                                    <span class="nav-text">Debug Traceability</span>
                                </a>
                            </li>
                        </ul>
                    </li>

                    <!-- Equipment Status -->
                    <li id="liEquipmentStatus" runat="server">
                        <a class="nav-link" href="javascript:void(0);" id="equipmentToggle" onclick="toggleSubmenu('equipmentSubmenu',this)">
                            <span class="nav-icon"><i class="bi bi-nut"></i></span>
                            <span class="nav-text">Equipment Status</span>
                            <i class="fas fa-chevron-down nav-chevron"></i>
                        </a>
                        <ul class="submenu" id="equipmentSubmenu">
                            <li id="liEquipment" runat="server">
                                <a class="nav-link" href="../Pages/Equipment/equipmentlist.aspx" target="mainFrame" data-page="equipment">
                                    <span class="nav-icon"><i class="bi bi-tablet-landscape"></i></span>
                                    <span class="nav-text">Equipment List</span>
                                </a>
                            </li>
                            <li id="liDoorLock" runat="server">
                                <a class="nav-link" href="../Pages/Equipment/doorlockvisual.aspx" target="mainFrame" data-page="doorlock">
                                    <span class="nav-icon"><i class="bi bi-door-open"></i></span>
                                    <span class="nav-text">Panel Door Lock</span>
                                </a>
                            </li>
                            <li id="liContactorCounter" runat="server">
                                <a class="nav-link" href="../Pages/Equipment/contactorcounter.aspx" target="mainFrame" data-page="contactorcounter">
                                    <span class="nav-icon"><i class="bi bi-hdd-stack"></i></span>
                                    <span class="nav-text">Contactor Counter</span>
                                </a>
                            </li>
                            <li id="liPreventiveMaintenance" runat="server">
                                <a class="nav-link" href="../Pages/PM/preventivemaintenance.aspx" target="mainFrame" data-page="preventivemaintenance">
                                    <span class="nav-icon"><i class="bi bi-journal-check"></i></span>
                                    <span class="nav-text">Preventive Maintenance</span>
                                </a>
                            </li>
                            <li id="liPCPerformance" runat="server">
                                <a class="nav-link" href="../Pages/PCPerformance/pcperformance.aspx" target="mainFrame" data-page="pcperformance">
                                    <span class="nav-icon"><i class="bi bi-cpu"></i></span>
                                    <span class="nav-text">PC Performance</span>
                                </a>
                            </li>
                            <li id="liISDList" runat="server">
                                <a class="nav-link" href="../Pages/ISDList/isdlist.aspx" target="mainFrame" data-page="isdlist">
                                    <span class="nav-icon"><i class="fas fa-screwdriver"></i></span>
                                    <span class="nav-text">ISD List</span>
                                </a>
                            </li>
                        </ul>
                    </li>

                    <!-- Jig Dropdown -->
                    <li id="liJigDropdown" runat="server">
                        <a class="nav-link" href="javascript:void(0);" id="jigToggle" onclick="toggleSubmenu('jigSubmenu',this)">
                            <span class="nav-icon"><i class="bi bi-tools"></i></span>
                            <span class="nav-text">Jig</span>
                            <i class="fas fa-chevron-down nav-chevron"></i>
                        </a>
                        <ul class="submenu" id="jigSubmenu">
                            <li id="liJigListddl" runat="server">
                                <a class="nav-link" href="../Pages/Jig/jiglist.aspx" target="mainFrame" data-page="jiglist">
                                    <span class="nav-icon"><i class="bi bi-tools"></i></span>
                                    <span class="nav-text">Jig List</span>
                                </a>
                            </li>
                            <li id="liJigListMTCddl" runat="server">
                                <a class="nav-link" href="../Pages/Jig/jiglistmtc.aspx" target="mainFrame" data-page="jiglistmtc">
                                    <span class="nav-icon"><i class="bi bi-tools"></i></span>
                                    <span class="nav-text">Jig MTC</span>
                                </a>
                            </li>
                            <li id="liJigListOPddl" runat="server">
                                <a class="nav-link" href="../Pages/Jig/jiglistop.aspx" target="mainFrame" data-page="jiglistop">
                                    <span class="nav-icon"><i class="bi bi-tools"></i></span>
                                    <span class="nav-text">Jig PRD</span>
                                </a>
                            </li>
                        </ul>
                    </li>

                    <li id="liDBEditor" runat="server">
                        <a class="nav-link" href="../Pages/DBEditor/db_editor.aspx" target="mainFrame" data-page="dbeditor">
                            <span class="nav-icon"><i class="bi bi-database"></i></span>
                            <span class="nav-text">Database Editor</span>
                        </a>
                    </li>

                    <div class="menu-divider"></div>
                    <div class="menu-label">Account</div>

                    <li id="liChangePassword" runat="server">
                        <a class="nav-link" href="../Pages/User/changepassword.aspx" target="mainFrame" data-page="changepassword">
                            <span class="nav-icon"><i class="bi bi-person-lock"></i></span>
                            <span class="nav-text">Change Password</span>
                        </a>
                    </li>

                    <li id="liUsers" runat="server">
                        <a class="nav-link" href="../Pages/User/user.aspx" target="mainFrame" data-page="users">
                            <span class="nav-icon"><i class="bi bi-people"></i></span>
                            <span class="nav-text">Users</span>
                        </a>
                    </li>

                    <li id="liTabSetting" runat="server">
                        <a class="nav-link" href="../Pages/Tab/tab.aspx" target="mainFrame" data-page="tab">
                            <span class="nav-icon"><i class="bi bi-file-earmark-lock2"></i></span>
                            <span class="nav-text">Tab Access Settings</span>
                        </a>
                    </li>

                    <li id="liMapSetting" runat="server">
                        <a class="nav-link" href="../Pages/MapSetting/MapSetting.aspx" target="mainFrame" data-page="mapsetting">
                            <span class="nav-icon"><i class="bi bi-geo-alt"></i></span>
                            <span class="nav-text">Map Settings</span>
                        </a>
                    </li>

                    <div class="menu-divider"></div>

                </div><!-- /sb-body -->

                <!-- ══ FOOTER: THEME TOGGLE — single source of truth ══ -->
                <div class="sb-footer">

                    <div class="theme-row" onclick="toggleTheme()" id="themeRow" title="Toggle Light / Dark">
                        <div class="theme-icon-wrap" id="themeIconWrap">
                            <i class="bi bi-moon-stars-fill" id="themeIcon"></i>
                        </div>
                        <span class="theme-label" id="themeLabel">Dark Mode</span>
                        <div class="tog-track">
                            <div class="tog-knob" id="togKnob"></div>
                        </div>
                    </div>

                    <div class="footer-divider"></div>

                    <asp:LinkButton ID="btnLogout" runat="server" CssClass="logout-btn"
                        OnClick="btnLogout_Click" OnClientClick="return confirm('Are you sure you want to logout?');">
                        <span class="nav-icon"><i class="fas fa-sign-out-alt"></i></span>
                        <span class="nav-text">Log Out</span>
                    </asp:LinkButton>

                </div>

            </div><!-- /sidebar -->
        </asp:Panel>
    </form>

    <script>
        /* ══════════════════════════════════════════
           THEME ENGINE — SINGLE SOURCE OF TRUTH
           Broadcasts to ALL frames in parent window
        ══════════════════════════════════════════ */
        var THEME_KEY = 'mfg-theme';
        var CHANNEL_NAME = 'mfg-theme-channel';

        /* ── BroadcastChannel: instant cross-frame, same-origin ── */
        var _bc = null;
        try { _bc = new BroadcastChannel(CHANNEL_NAME); } catch (e) { }

        function applyTheme(t) {
            var h = document.documentElement;
            h.setAttribute('data-theme', t);
            h.style.background = (t === 'dark') ? '#06120c' : '#0a1f15';
            h.style.colorScheme = (t === 'dark') ? 'dark' : 'light';
            localStorage.setItem(THEME_KEY, t);

            /* Update toggle UI */
            var icon = document.getElementById('themeIcon');
            var label = document.getElementById('themeLabel');
            if (t === 'dark') {
                if (icon) icon.className = 'bi bi-moon-stars-fill';
                if (label) label.textContent = 'Dark Mode';
            } else {
                if (icon) icon.className = 'bi bi-sun-fill';
                if (label) label.textContent = 'Light Mode';
            }
        }

        function broadcastTheme(t) {
            applyTheme(t);

            var msg = { type: 'themeChange', theme: t };

            /* 1. BroadcastChannel — reaches ALL same-origin frames instantly */
            try { if (_bc) _bc.postMessage(msg); } catch (e) { }

            /* 2. postMessage to parent (main.aspx relay) */
            try {
                if (window.parent && window.parent !== window) {
                    window.parent.postMessage(msg, '*');
                }
            } catch (e) { }

            /* 3. postMessage to top (catches nested layouts) */
            try {
                if (window.top && window.top !== window && window.top !== window.parent) {
                    window.top.postMessage(msg, '*');
                }
            } catch (e) { }
        }

        function toggleTheme() {
            var cur = localStorage.getItem(THEME_KEY) || 'light';
            broadcastTheme(cur === 'dark' ? 'light' : 'dark');
        }

        /* Init */
        (function () {
            applyTheme(localStorage.getItem(THEME_KEY) || 'light');
        })();

        /* Sync from other tabs */
        window.addEventListener('storage', function (e) {
            if (e.key === THEME_KEY && e.newValue) applyTheme(e.newValue);
        });

        /* ══ Active link highlight ══ */
        document.addEventListener('DOMContentLoaded', function () {
            var links = document.querySelectorAll('.nav-link[data-page]');
            links.forEach(function (a) {
                a.addEventListener('click', function () {
                    document.querySelectorAll('.nav-link').forEach(function (x) { x.classList.remove('active'); });
                    this.classList.add('active');
                });
            });
        });

        /* ══ Submenu ══ */
        function toggleSubmenu(id, trigger) {
            var sidebar = document.getElementById('sidebar');
            if (!sidebar.matches(':hover')) return;
            var menu = document.getElementById(id);
            if (!menu) return;
            var isOpen = menu.classList.contains('open');
            document.querySelectorAll('.submenu.open').forEach(function (m) { m.classList.remove('open'); });
            document.querySelectorAll('.nav-link.open').forEach(function (l) { l.classList.remove('open'); });
            if (!isOpen) {
                menu.classList.add('open');
                if (trigger) trigger.classList.add('open');
            }
        }

        document.addEventListener('DOMContentLoaded', function () {
            var sb = document.getElementById('sidebar');
            sb.addEventListener('mouseleave', function () {
                document.querySelectorAll('.submenu.open').forEach(function (m) { m.classList.remove('open'); });
                document.querySelectorAll('.nav-link.open').forEach(function (l) { l.classList.remove('open'); });
            });
        });
    </script>

</body>
</html>
