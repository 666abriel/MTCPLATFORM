<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="techbot.aspx.vb" Inherits="WebCRUD.techbot" %>

<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>TechBot — Test & Maintenance Engineering AI</title>
    <link href="https://fonts.googleapis.com/css2?family=JetBrains+Mono:wght@300;400;500;700&family=Syne:wght@400;600;700;800&display=swap" rel="stylesheet" />
    <style>
        :root {
            --bg-primary: #0a0d14;
            --bg-secondary: #0f1420;
            --bg-panel: #131928;
            --bg-card: #1a2235;
            --bg-input: #111827;
            --accent-electric: #00d4ff;
            --accent-amber: #f59e0b;
            --accent-green: #10b981;
            --accent-red: #ef4444;
            --accent-purple: #8b5cf6;
            --text-primary: #e2e8f0;
            --text-secondary: #94a3b8;
            --text-muted: #475569;
            --border-subtle: #1e2d45;
            --border-active: #00d4ff40;
            --shadow-glow: 0 0 30px #00d4ff18;
            --shadow-card: 0 4px 24px #00000060;
            --radius: 10px;
            --radius-sm: 6px;
        }

        * { box-sizing: border-box; margin: 0; padding: 0; }

        body {
            background: var(--bg-primary);
            color: var(--text-primary);
            font-family: 'Syne', sans-serif;
            min-height: 100vh;
            display: flex;
            flex-direction: column;
            overflow: hidden;
        }

        /* ── Background grid ── */
        body::before {
            content: '';
            position: fixed; inset: 0;
            background-image:
                linear-gradient(rgba(0,212,255,0.03) 1px, transparent 1px),
                linear-gradient(90deg, rgba(0,212,255,0.03) 1px, transparent 1px);
            background-size: 40px 40px;
            pointer-events: none;
            z-index: 0;
        }

        /* ── TOP NAVBAR ── */
        .navbar {
            position: relative; z-index: 100;
            display: flex; align-items: center; justify-content: space-between;
            padding: 0 24px;
            height: 60px;
            background: var(--bg-secondary);
            border-bottom: 1px solid var(--border-subtle);
            box-shadow: 0 2px 20px #00000080;
        }

        .nav-brand {
            display: flex; align-items: center; gap: 12px;
        }
        .nav-logo {
            width: 34px; height: 34px;
            background: linear-gradient(135deg, #00d4ff, #0066ff);
            border-radius: 8px;
            display: flex; align-items: center; justify-content: center;
            font-size: 16px;
        }
        .nav-title { font-size: 16px; font-weight: 800; letter-spacing: 0.5px; }
        .nav-title span { color: var(--accent-electric); }
        .nav-subtitle {
            font-size: 10px; color: var(--text-muted);
            font-family: 'JetBrains Mono', monospace;
            letter-spacing: 1px; text-transform: uppercase;
        }

        .nav-status {
            display: flex; align-items: center; gap: 16px;
        }
        .status-badge {
            display: flex; align-items: center; gap: 6px;
            padding: 4px 12px;
            background: #10b98115;
            border: 1px solid #10b98130;
            border-radius: 20px;
            font-size: 11px; font-family: 'JetBrains Mono', monospace;
            color: var(--accent-green);
        }
        .status-dot {
            width: 6px; height: 6px; border-radius: 50%;
            background: var(--accent-green);
            animation: pulse-dot 2s infinite;
        }
        @keyframes pulse-dot {
            0%,100%{ opacity:1; transform:scale(1); }
            50%{ opacity:.5; transform:scale(1.3); }
        }

        .model-badge {
            font-size: 10px; font-family: 'JetBrains Mono', monospace;
            color: var(--text-muted);
            padding: 4px 10px;
            border: 1px solid var(--border-subtle);
            border-radius: 4px;
            background: var(--bg-panel);
        }

        /* ── MAIN LAYOUT ── */
        .main-layout {
            position: relative; z-index: 1;
            display: grid;
            grid-template-columns: 260px 1fr 280px;
            flex: 1;
            height: calc(100vh - 60px);
            overflow: hidden;
        }

        /* ── LEFT SIDEBAR ── */
        .sidebar-left {
            background: var(--bg-secondary);
            border-right: 1px solid var(--border-subtle);
            display: flex; flex-direction: column;
            overflow: hidden;
        }

        .sidebar-section {
            padding: 16px;
            border-bottom: 1px solid var(--border-subtle);
        }
        .sidebar-label {
            font-size: 9px; font-family: 'JetBrains Mono', monospace;
            text-transform: uppercase; letter-spacing: 2px;
            color: var(--text-muted);
            margin-bottom: 12px;
        }

        .upload-zone {
            border: 1.5px dashed var(--border-subtle);
            border-radius: var(--radius);
            padding: 20px 16px;
            text-align: center;
            cursor: pointer;
            transition: all .25s;
            background: var(--bg-panel);
        }
        .upload-zone:hover {
            border-color: var(--accent-electric);
            background: #00d4ff08;
            box-shadow: var(--shadow-glow);
        }
        .upload-icon { font-size: 28px; margin-bottom: 8px; }
        .upload-text { font-size: 11px; color: var(--text-secondary); line-height: 1.5; }
        .upload-text strong { color: var(--accent-electric); }

        #fileInput { display: none; }

        .doc-list {
            flex: 1; overflow-y: auto;
            padding: 8px;
        }
        .doc-item {
            display: flex; align-items: center; gap: 8px;
            padding: 8px 10px;
            border-radius: var(--radius-sm);
            background: var(--bg-card);
            border: 1px solid var(--border-subtle);
            margin-bottom: 6px;
            animation: slide-in .2s ease;
            transition: border-color .2s;
        }
        .doc-item:hover { border-color: var(--accent-electric); }
        @keyframes slide-in {
            from { opacity:0; transform:translateX(-8px); }
            to { opacity:1; transform:translateX(0); }
        }
        .doc-icon { font-size: 16px; flex-shrink: 0; }
        .doc-info { flex:1; min-width:0; }
        .doc-name { font-size: 11px; font-weight: 600; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
        .doc-meta { font-size: 9px; color: var(--text-muted); font-family: 'JetBrains Mono', monospace; margin-top: 2px; }
        .doc-status { font-size: 14px; }

        /* Quick Prompts */
        .quick-prompts { padding: 0 8px 8px; overflow-y: auto; flex: 1; }
        .qp-btn {
            width: 100%;
            text-align: left;
            padding: 9px 12px;
            margin-bottom: 5px;
            background: var(--bg-card);
            border: 1px solid var(--border-subtle);
            border-radius: var(--radius-sm);
            color: var(--text-secondary);
            font-size: 11px; font-family: 'Syne', sans-serif;
            cursor: pointer;
            transition: all .2s;
            line-height: 1.4;
        }
        .qp-btn:hover {
            border-color: var(--accent-amber);
            color: var(--accent-amber);
            background: #f59e0b0a;
        }
        .qp-cat {
            font-size: 9px; font-family: 'JetBrains Mono', monospace;
            text-transform: uppercase; letter-spacing: 1.5px;
            color: var(--text-muted);
            padding: 10px 12px 5px;
        }

        /* ── CHAT AREA ── */
        .chat-area {
            display: flex; flex-direction: column;
            background: var(--bg-primary);
        }

        .chat-messages {
            flex: 1;
            overflow-y: auto;
            padding: 24px;
            display: flex; flex-direction: column;
            gap: 20px;
            scroll-behavior: smooth;
        }
        .chat-messages::-webkit-scrollbar { width: 4px; }
        .chat-messages::-webkit-scrollbar-thumb { background: var(--border-subtle); border-radius: 2px; }

        /* Welcome screen */
        .welcome-screen {
            display: flex; flex-direction: column;
            align-items: center; justify-content: center;
            min-height: 300px; text-align: center; gap: 16px;
        }
        .welcome-logo {
            width: 72px; height: 72px;
            background: linear-gradient(135deg, #00d4ff20, #0066ff20);
            border: 1px solid #00d4ff30;
            border-radius: 20px;
            display: flex; align-items: center; justify-content: center;
            font-size: 32px;
            box-shadow: 0 0 40px #00d4ff18;
        }
        .welcome-title { font-size: 22px; font-weight: 800; }
        .welcome-title span { color: var(--accent-electric); }
        .welcome-desc { font-size: 13px; color: var(--text-secondary); max-width: 420px; line-height: 1.7; }
        .welcome-caps {
            display: flex; gap: 8px; flex-wrap: wrap; justify-content: center;
            margin-top: 8px;
        }
        .cap-tag {
            padding: 5px 14px;
            border-radius: 20px;
            font-size: 11px; font-family: 'JetBrains Mono', monospace;
            border: 1px solid;
        }
        .cap-tag.blue { border-color: #00d4ff40; color: var(--accent-electric); background: #00d4ff08; }
        .cap-tag.amber { border-color: #f59e0b40; color: var(--accent-amber); background: #f59e0b08; }
        .cap-tag.green { border-color: #10b98140; color: var(--accent-green); background: #10b98108; }

        /* Messages */
        .msg { display: flex; gap: 12px; animation: msg-in .25s ease; }
        @keyframes msg-in {
            from { opacity:0; transform:translateY(8px); }
            to { opacity:1; transform:translateY(0); }
        }
        .msg.user { flex-direction: row-reverse; }

        .msg-avatar {
            width: 34px; height: 34px; border-radius: 9px;
            display: flex; align-items: center; justify-content: center;
            font-size: 15px; flex-shrink: 0;
        }
        .msg.assistant .msg-avatar { background: linear-gradient(135deg, #00d4ff20, #0066ff30); border: 1px solid #00d4ff30; }
        .msg.user .msg-avatar { background: linear-gradient(135deg, #f59e0b20, #ef444420); border: 1px solid #f59e0b40; }

        .msg-body { max-width: 75%; display: flex; flex-direction: column; gap: 4px; }
        .msg.user .msg-body { align-items: flex-end; }

        .msg-meta { font-size: 9px; font-family: 'JetBrains Mono', monospace; color: var(--text-muted); }

        .msg-bubble {
            padding: 14px 16px;
            border-radius: 12px;
            font-size: 13px; line-height: 1.7;
            max-width: 100%;
        }
        .msg.assistant .msg-bubble {
            background: var(--bg-card);
            border: 1px solid var(--border-subtle);
            border-top-left-radius: 4px;
        }
        .msg.user .msg-bubble {
            background: linear-gradient(135deg, #00d4ff18, #0066ff18);
            border: 1px solid #00d4ff25;
            border-top-right-radius: 4px;
        }

        /* Formatted answer sections */
        .section-block {
            margin: 10px 0 6px;
            padding: 10px 12px;
            border-radius: var(--radius-sm);
            border-left: 3px solid;
            background: #ffffff05;
        }
        .section-block.analysis { border-color: var(--accent-electric); }
        .section-block.causes { border-color: var(--accent-amber); }
        .section-block.steps { border-color: var(--accent-green); }
        .section-block.solution { border-color: var(--accent-purple); }
        .section-block.warning { border-color: var(--accent-red); background: #ef444408; }

        .section-label {
            font-size: 9px; font-family: 'JetBrains Mono', monospace;
            text-transform: uppercase; letter-spacing: 1.5px;
            margin-bottom: 6px; font-weight: 700;
        }
        .section-block.analysis .section-label { color: var(--accent-electric); }
        .section-block.causes .section-label { color: var(--accent-amber); }
        .section-block.steps .section-label { color: var(--accent-green); }
        .section-block.solution .section-label { color: var(--accent-purple); }
        .section-block.warning .section-label { color: var(--accent-red); }

        .msg-bubble ul { padding-left: 16px; margin: 6px 0; }
        .msg-bubble li { margin: 4px 0; }
        .msg-bubble code {
            background: #00000040;
            padding: 1px 5px;
            border-radius: 3px;
            font-family: 'JetBrains Mono', monospace;
            font-size: 11px;
            color: var(--accent-electric);
        }
        .msg-bubble strong { color: var(--text-primary); }

        /* Typing indicator */
        .typing-indicator {
            display: none;
            align-items: center; gap: 8px;
            padding: 10px 16px;
            background: var(--bg-card);
            border: 1px solid var(--border-subtle);
            border-radius: 12px;
            border-top-left-radius: 4px;
            width: fit-content;
        }
        .typing-indicator.show { display: flex; }
        .typing-dot {
            width: 6px; height: 6px; border-radius: 50%;
            background: var(--accent-electric);
            animation: bounce 1.2s infinite;
        }
        .typing-dot:nth-child(2) { animation-delay: .2s; }
        .typing-dot:nth-child(3) { animation-delay: .4s; }
        @keyframes bounce {
            0%,80%,100%{ transform:translateY(0); opacity:.6; }
            40%{ transform:translateY(-5px); opacity:1; }
        }
        .typing-text { font-size: 11px; color: var(--text-muted); font-family: 'JetBrains Mono', monospace; }

        /* Chat Input */
        .chat-input-area {
            padding: 16px 24px;
            border-top: 1px solid var(--border-subtle);
            background: var(--bg-secondary);
        }

        .input-toolbar {
            display: flex; align-items: center; gap: 8px;
            margin-bottom: 10px;
        }
        .toolbar-btn {
            display: flex; align-items: center; gap: 5px;
            padding: 5px 10px;
            background: var(--bg-panel);
            border: 1px solid var(--border-subtle);
            border-radius: 6px;
            color: var(--text-muted);
            font-size: 10px; font-family: 'JetBrains Mono', monospace;
            cursor: pointer;
            transition: all .2s;
        }
        .toolbar-btn:hover { border-color: var(--accent-electric); color: var(--accent-electric); }

        .input-wrapper {
            display: flex; gap: 10px; align-items: flex-end;
        }
        .input-box {
            flex: 1;
            background: var(--bg-input);
            border: 1.5px solid var(--border-subtle);
            border-radius: var(--radius);
            padding: 12px 16px;
            color: var(--text-primary);
            font-size: 13px; font-family: 'Syne', sans-serif;
            resize: none; min-height: 48px; max-height: 140px;
            transition: border-color .2s, box-shadow .2s;
            outline: none;
        }
        .input-box:focus {
            border-color: var(--accent-electric);
            box-shadow: 0 0 0 3px #00d4ff12;
        }
        .input-box::placeholder { color: var(--text-muted); }

        .send-btn {
            width: 48px; height: 48px;
            background: linear-gradient(135deg, #00d4ff, #0066ff);
            border: none; border-radius: var(--radius);
            color: #fff; font-size: 18px;
            cursor: pointer; flex-shrink: 0;
            transition: all .2s;
            display: flex; align-items: center; justify-content: center;
        }
        .send-btn:hover { transform: scale(1.05); box-shadow: 0 4px 16px #00d4ff40; }
        .send-btn:active { transform: scale(.97); }
        .send-btn:disabled { opacity: .4; cursor: not-allowed; transform: none; }

        /* ── RIGHT SIDEBAR ── */
        .sidebar-right {
            background: var(--bg-secondary);
            border-left: 1px solid var(--border-subtle);
            display: flex; flex-direction: column;
            overflow: hidden;
        }

        /* Knowledge Base panel */
        .kb-panel {
            padding: 16px;
            border-bottom: 1px solid var(--border-subtle);
        }
        .kb-item {
            padding: 10px 12px;
            background: var(--bg-card);
            border: 1px solid var(--border-subtle);
            border-radius: var(--radius-sm);
            margin-bottom: 6px;
            transition: border-color .2s;
        }
        .kb-item:hover { border-color: var(--accent-electric); }
        .kb-item-head {
            display: flex; justify-content: space-between;
            font-size: 11px; font-weight: 600; margin-bottom: 4px;
        }
        .kb-item-tag {
            font-size: 9px; font-family: 'JetBrains Mono', monospace;
            padding: 2px 6px; border-radius: 3px;
        }
        .kb-item-tag.electrical { background: #00d4ff15; color: var(--accent-electric); }
        .kb-item-tag.test { background: #f59e0b15; color: var(--accent-amber); }
        .kb-item-tag.maint { background: #10b98115; color: var(--accent-green); }
        .kb-item-text { font-size: 10px; color: var(--text-secondary); line-height: 1.5; }

        /* Metrics */
        .metrics-grid {
            display: grid; grid-template-columns: 1fr 1fr;
            gap: 8px; padding: 16px;
        }
        .metric-card {
            background: var(--bg-card);
            border: 1px solid var(--border-subtle);
            border-radius: var(--radius-sm);
            padding: 12px;
            text-align: center;
        }
        .metric-val {
            font-size: 22px; font-weight: 800;
            font-family: 'JetBrains Mono', monospace;
            line-height: 1;
        }
        .metric-val.blue { color: var(--accent-electric); }
        .metric-val.amber { color: var(--accent-amber); }
        .metric-val.green { color: var(--accent-green); }
        .metric-val.purple { color: var(--accent-purple); }
        .metric-label { font-size: 9px; color: var(--text-muted); margin-top: 4px; text-transform: uppercase; letter-spacing: 1px; }

        /* History */
        .history-list { flex: 1; overflow-y: auto; padding: 8px; }
        .hist-item {
            padding: 9px 12px;
            border-radius: var(--radius-sm);
            border: 1px solid var(--border-subtle);
            margin-bottom: 5px;
            cursor: pointer;
            transition: all .2s;
        }
        .hist-item:hover { border-color: var(--accent-electric); background: var(--bg-card); }
        .hist-q { font-size: 11px; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
        .hist-time { font-size: 9px; color: var(--text-muted); font-family: 'JetBrains Mono', monospace; margin-top: 2px; }

        /* Scrollbar global */
        ::-webkit-scrollbar { width: 4px; height: 4px; }
        ::-webkit-scrollbar-track { background: transparent; }
        ::-webkit-scrollbar-thumb { background: var(--border-subtle); border-radius: 2px; }

        /* Hidden server controls */
        .server-hidden { display: none !important; }

        /* File badge */
        .file-context-badge {
            display: inline-flex; align-items: center; gap: 4px;
            padding: 3px 8px;
            background: #00d4ff12;
            border: 1px solid #00d4ff30;
            border-radius: 4px;
            font-size: 10px; font-family: 'JetBrains Mono', monospace;
            color: var(--accent-electric);
            margin-right: 4px; margin-bottom: 4px;
        }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <!-- Hidden server-side controls -->
        <asp:HiddenField ID="hfConversation" runat="server" />
        <asp:HiddenField ID="hfKnowledgeBase" runat="server" />
        <asp:HiddenField ID="hfDocumentContext" runat="server" />
        <asp:HiddenField ID="hfMessageCount" runat="server" Value="0" />
        <asp:HiddenField ID="hfDocCount" runat="server" Value="0" />
        <asp:Button ID="btnSendServer" runat="server" CssClass="server-hidden"
            OnClick="btnSend_Click" Text="Send" />
        <asp:Button ID="btnUploadServer" runat="server" CssClass="server-hidden"
            OnClick="btnUpload_Click" Text="Upload" />
        <asp:FileUpload ID="fuDocument" runat="server" CssClass="server-hidden" />

        <!-- NAVBAR -->
        <nav class="navbar">
            <div class="nav-brand">
                <div class="nav-logo">⚡</div>
                <div>
                    <div class="nav-title">Tech<span>Bot</span></div>
                    <div class="nav-subtitle">Test &amp; Maintenance Engineering AI</div>
                </div>
            </div>
            <div class="nav-status">
                <div class="model-badge">claude-sonnet-4 · Anthropic</div>
                <div class="status-badge">
                    <div class="status-dot"></div>
                    ONLINE
                </div>
            </div>
        </nav>

        <!-- MAIN -->
        <div class="main-layout">

            <!-- LEFT SIDEBAR -->
            <aside class="sidebar-left">
                <!-- Document Upload -->
                <div class="sidebar-section">
                    <div class="sidebar-label">📂 Document Knowledge Base</div>
                    <div class="upload-zone" onclick="triggerUpload()">
                        <div class="upload-icon">📄</div>
                        <div class="upload-text">
                            <strong>Drop or click to upload</strong><br />
                            PDF · DOCX · PNG · JPG · DWG
                        </div>
                    </div>
                    <input type="file" id="fileInput" accept=".pdf,.doc,.docx,.png,.jpg,.jpeg,.txt,.csv"
                        onchange="handleFileSelect(this)" multiple />
                </div>

                <!-- Uploaded docs list -->
                <div class="sidebar-section" style="padding:12px 16px 0; flex:0 0 auto;">
                    <div class="sidebar-label">📋 Loaded Documents</div>
                </div>
                <div class="doc-list" id="docList">
                    <!-- Dynamic via JS -->
                    <div style="padding:8px;text-align:center;font-size:11px;color:var(--text-muted)">
                        Belum ada dokumen dimuat
                    </div>
                </div>

                <!-- Quick Prompts -->
                <div class="sidebar-section" style="padding:12px 16px 0; flex:0 0 auto;">
                    <div class="sidebar-label">⚡ Quick Prompts</div>
                </div>
                <div class="quick-prompts">
                    <div class="qp-cat">Troubleshooting</div>
                    <button class="qp-btn" onclick="insertPrompt('Relay tidak aktif padahal supply sudah ada, apa penyebabnya?')">🔌 Relay tidak aktif (supply OK)</button>
                    <button class="qp-btn" onclick="insertPrompt('MCB trip berulang kali, bagaimana cara analisa penyebabnya?')">⚡ MCB trip berulang</button>
                    <button class="qp-btn" onclick="insertPrompt('Sensor tidak baca sinyal meskipun objek ada di depannya')">📡 Sensor tidak deteksi</button>
                    <button class="qp-btn" onclick="insertPrompt('Motor bergetar abnormal dan temperatur tinggi, apa yang harus dicek?')">🔧 Motor vibrasi &amp; overheating</button>

                    <div class="qp-cat">Test Engineering</div>
                    <button class="qp-btn" onclick="insertPrompt('Bagaimana prosedur ICT (In-Circuit Test) untuk PCB assembly?')">🖥️ Prosedur ICT test</button>
                    <button class="qp-btn" onclick="insertPrompt('Apa parameter penting dalam functional test untuk produk power supply?')">📊 Parameter functional test</button>
                    <button class="qp-btn" onclick="insertPrompt('Jelaskan metode Flying Probe testing dan kapan digunakan')">✈️ Flying Probe testing</button>

                    <div class="qp-cat">Electrical Analysis</div>
                    <button class="qp-btn" onclick="insertPrompt('Jelaskan cara membaca wiring diagram dan simbol-simbol standar IEC')">📐 Cara baca wiring diagram</button>
                    <button class="qp-btn" onclick="insertPrompt('Bagaimana cara troubleshoot PLC I/O yang tidak merespon?')">🤖 PLC I/O troubleshoot</button>
                    <button class="qp-btn" onclick="insertPrompt('Analisa kegagalan kapasitor pada PCB dan cara identifikasinya')">🔬 Analisa kapasitor fail</button>
                </div>
            </aside>

            <!-- CHAT AREA -->
            <main class="chat-area">
                <!-- Messages -->
                <div class="chat-messages" id="chatMessages">
                    <!-- File context badges -->
                    <div id="fileContextBadges" style="display:none;padding:0 0 4px;">
                        <div style="font-size:10px;color:var(--text-muted);margin-bottom:6px;font-family:'JetBrains Mono',monospace;">DOKUMEN AKTIF:</div>
                        <div id="badgeContainer"></div>
                    </div>

                    <!-- Welcome -->
                    <div class="welcome-screen" id="welcomeScreen">
                        <div class="welcome-logo">⚡</div>
                        <div>
                            <div class="welcome-title">Selamat Datang di <span>TechBot</span></div>
                            <div style="font-size:11px;color:var(--text-muted);font-family:'JetBrains Mono',monospace;margin-top:4px;letter-spacing:1px;">
                                TEST &amp; MAINTENANCE ENGINEERING AI ASSISTANT
                            </div>
                        </div>
                        <div class="welcome-desc">
                            Saya siap membantu analisis teknikal, troubleshooting elektrikal, 
                            interpretasi schematic/wiring diagram, dan memberikan rekomendasi 
                            solusi berbasis dokumen yang Anda upload.
                        </div>
                        <div class="welcome-caps">
                            <span class="cap-tag blue">⚡ Electrical Analysis</span>
                            <span class="cap-tag amber">🔧 Troubleshooting</span>
                            <span class="cap-tag green">📋 Test Engineering</span>
                            <span class="cap-tag blue">📐 Schematic Reading</span>
                            <span class="cap-tag amber">🔬 Failure Analysis</span>
                            <span class="cap-tag green">🤖 PLC / Control Systems</span>
                        </div>
                    </div>

                    <!-- Dynamic messages injected here by server + JS -->
                    <div id="dynamicMessages">
                        <asp:Literal ID="litMessages" runat="server"></asp:Literal>
                    </div>

                    <!-- Typing indicator -->
                    <div class="msg" id="typingRow" style="display:none;">
                        <div class="msg-avatar">🤖</div>
                        <div>
                            <div class="typing-indicator show">
                                <div class="typing-dot"></div>
                                <div class="typing-dot"></div>
                                <div class="typing-dot"></div>
                                <span class="typing-text">Analyzing...</span>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Input -->
                <div class="chat-input-area">
                    <div class="input-toolbar">
                        <button type="button" class="toolbar-btn" onclick="document.getElementById('fileInput').click()">
                            📎 Attach Doc
                        </button>
                        <button type="button" class="toolbar-btn" onclick="clearChat()">
                            🗑️ Clear Chat
                        </button>
                        <button type="button" class="toolbar-btn" onclick="exportChat()">
                            💾 Export
                        </button>
                        <div style="margin-left:auto;font-size:10px;color:var(--text-muted);font-family:'JetBrains Mono',monospace;">
                            <span id="charCount">0</span>/2000
                        </div>
                    </div>
                    <div class="input-wrapper">
                        <textarea class="input-box" id="userInput"
                            placeholder="Tanyakan masalah teknikal... (contoh: 'Relay K1 tidak aktif padahal coil voltage sudah 24VDC')"
                            maxlength="2000"
                            onkeydown="handleKeyDown(event)"
                            oninput="updateCharCount(this)"></textarea>
                        <button class="send-btn" id="sendBtn" onclick="sendMessage()" title="Kirim (Enter)">
                            ➤
                        </button>
                    </div>
                </div>
            </main>

            <!-- RIGHT SIDEBAR -->
            <aside class="sidebar-right">
                <!-- Metrics -->
                <div class="sidebar-section">
                    <div class="sidebar-label">📊 Session Metrics</div>
                    <div class="metrics-grid">
                        <div class="metric-card">
                            <div class="metric-val blue" id="metricMsgs">0</div>
                            <div class="metric-label">Messages</div>
                        </div>
                        <div class="metric-card">
                            <div class="metric-val amber" id="metricDocs">0</div>
                            <div class="metric-label">Documents</div>
                        </div>
                        <div class="metric-card">
                            <div class="metric-val green" id="metricTokens">~0</div>
                            <div class="metric-label">Est. Tokens</div>
                        </div>
                        <div class="metric-card">
                            <div class="metric-val purple" id="metricTime">0s</div>
                            <div class="metric-label">Last Resp.</div>
                        </div>
                    </div>
                </div>

                <!-- Active KB -->
                <div class="kb-panel">
                    <div class="sidebar-label">🧠 Knowledge Context</div>
                    <div class="kb-item">
                        <div class="kb-item-head">
                            Electrical Engineering Base
                            <span class="kb-item-tag electrical">BUILT-IN</span>
                        </div>
                        <div class="kb-item-text">IEC standards, circuit analysis, relay logic, PLC, motor drives, power electronics</div>
                    </div>
                    <div class="kb-item">
                        <div class="kb-item-head">
                            Test Engineering
                            <span class="kb-item-tag test">BUILT-IN</span>
                        </div>
                        <div class="kb-item-text">ICT, FCT, AOI, Flying Probe, boundary scan, test coverage analysis</div>
                    </div>
                    <div class="kb-item">
                        <div class="kb-item-head">
                            Maintenance Engineering
                            <span class="kb-item-tag maint">BUILT-IN</span>
                        </div>
                        <div class="kb-item-text">Predictive maintenance, failure analysis, FMEA, RCA, MTBF/MTTR</div>
                    </div>
                    <div id="dynamicKBItems"></div>
                </div>

                <!-- Chat History -->
                <div class="sidebar-section" style="padding:12px 16px 8px;">
                    <div class="sidebar-label">🕐 Recent Questions</div>
                </div>
                <div class="history-list" id="historyList">
                    <div style="padding:8px;text-align:center;font-size:11px;color:var(--text-muted)">
                        Belum ada riwayat
                    </div>
                </div>
            </aside>
        </div>
    </form>

    <script>
        // ── State ──────────────────────────────────────
        const state = {
            messages: [],      // {role, content, ts}
            documents: [],     // {name, size, type, content}
            msgCount: 0,
            docCount: 0,
            totalTokens: 0,
            isLoading: false,
            history: []
        };

        // ── System Prompt ──────────────────────────────
        const SYSTEM_PROMPT = `Kamu adalah AI chatbot expert di bidang Test Engineering dan Maintenance Engineering, dengan spesialisasi Electrical Engineering untuk produk elektronik di industri manufaktur.

Tugas utama kamu adalah:
1. Menganalisis dan mempelajari dokumen yang diberikan user (test specification, electrical drawing, schematic diagram, machine/product documentation, software documentation)
2. Menjawab pertanyaan teknis, memberikan solusi troubleshooting, dan rekomendasi tindakan perbaikan

Context Handling:
- Setiap kali user mengunggah dokumen, baca dan pahami secara menyeluruh
- Ekstrak informasi penting (fungsi sistem, alur kerja, komponen utama, parameter penting)
- Jika informasi kurang jelas atau ambigu, tanyakan klarifikasi ke user sebelum memberi jawaban

Capabilities:
- Menjelaskan konsep electrical engineering (basic hingga intermediate)
- Troubleshooting: fault finding pada rangkaian, analisis kegagalan komponen, interpretasi schematic dan wiring diagram
- Memberikan langkah-langkah solusi yang praktis dan aplikatif
- Menghubungkan informasi dari dokumen + pengetahuan umum (best practices industri)

Format jawaban WAJIB menggunakan struktur:
**[ANALISIS MASALAH]**
<jelaskan analisis singkat>

**[KEMUNGKINAN PENYEBAB]**
• <penyebab 1 — paling umum>
• <penyebab 2>
• <penyebab 3 — dst>

**[LANGKAH PENGECEKAN]**
1. <langkah 1>
2. <langkah 2>
3. <dst>

**[SOLUSI YANG DISARANKAN]**
<rekomendasi solusi konkret>

**[⚠️ SAFETY NOTE]** (tambahkan hanya jika ada aspek keselamatan terkait listrik/tegangan tinggi)
<catatan keselamatan>

Tone: Profesional, praktis, seperti senior engineer yang membantu teknisi di lapangan.
Bahasa: Bahasa Indonesia (boleh mix dengan istilah teknikal Inggris yang sudah umum).
Jika tidak yakin, katakan secara jujur dan beri opsi analisis.`;

        // ── Init ───────────────────────────────────────
        document.addEventListener('DOMContentLoaded', () => {
            const savedMsgs = document.getElementById('hfConversation').value;
            if (savedMsgs) {
                try {
                    state.messages = JSON.parse(savedMsgs);
                    state.msgCount = parseInt(document.getElementById('hfMessageCount').value) || 0;
                    state.docCount = parseInt(document.getElementById('hfDocCount').value) || 0;
                    updateMetrics();
                } catch (e) { }
            }
        });

        // ── File Upload ────────────────────────────────
        function triggerUpload() {
            document.getElementById('fileInput').click();
        }

        async function handleFileSelect(input) {
            const files = Array.from(input.files);
            for (const file of files) {
                await processFile(file);
            }
            input.value = '';
        }

        async function processFile(file) {
            const docItem = addDocToList(file, 'loading');
            try {
                const content = await readFileContent(file);
                state.documents.push({ name: file.name, size: file.size, type: file.type, content });
                state.docCount++;
                updateDocStatus(docItem, 'ready');
                addDocBadge(file.name);
                addDynamicKB(file.name);
                updateMetrics();
                addSystemMessage(`📄 Dokumen "${file.name}" berhasil dimuat. Saya siap menjawab pertanyaan berdasarkan dokumen ini.`);
            } catch (e) {
                updateDocStatus(docItem, 'error');
            }
        }

        function readFileContent(file) {
            return new Promise((resolve, reject) => {
                const reader = new FileReader();
                if (file.type.startsWith('image/')) {
                    reader.readAsDataURL(file);
                } else {
                    reader.readAsText(file);
                }
                reader.onload = e => resolve(e.target.result);
                reader.onerror = reject;
            });
        }

        function addDocToList(file, status) {
            const list = document.getElementById('docList');
            const empties = list.querySelectorAll('div[style]');
            empties.forEach(e => e.remove());

            const icons = { 'application/pdf': '📕', 'image': '🖼️', 'text': '📝' };
            const ext = file.name.split('.').pop().toLowerCase();
            const iconMap = { pdf: '📕', docx: '📘', doc: '📘', png: '🖼️', jpg: '🖼️', jpeg: '🖼️', txt: '📝', csv: '📊', dwg: '📐' };
            const icon = iconMap[ext] || '📄';

            const item = document.createElement('div');
            item.className = 'doc-item';
            item.innerHTML = `
            <div class="doc-icon">${icon}</div>
            <div class="doc-info">
                <div class="doc-name">${file.name}</div>
                <div class="doc-meta">${formatSize(file.size)}</div>
            </div>
            <div class="doc-status" id="status_${file.name.replace(/\W/g, '_')}">⏳</div>`;
            list.appendChild(item);
            return item;
        }

        function updateDocStatus(item, status) {
            const statusEl = item.querySelector('.doc-status');
            if (status === 'ready') statusEl.textContent = '✅';
            else if (status === 'error') statusEl.textContent = '❌';
        }

        function addDocBadge(name) {
            const container = document.getElementById('fileContextBadges');
            const badges = document.getElementById('badgeContainer');
            container.style.display = 'block';
            const badge = document.createElement('span');
            badge.className = 'file-context-badge';
            badge.textContent = '📄 ' + name;
            badges.appendChild(badge);
        }

        function addDynamicKB(name) {
            const kb = document.getElementById('dynamicKBItems');
            const item = document.createElement('div');
            item.className = 'kb-item';
            item.innerHTML = `
            <div class="kb-item-head">${name}<span class="kb-item-tag electrical">DOC</span></div>
            <div class="kb-item-text">Dokumen dimuat · Siap dianalisis</div>`;
            kb.appendChild(item);
        }

        function addSystemMessage(text) {
            renderMessage({ role: 'assistant', content: text, ts: now() });
            document.getElementById('welcomeScreen').style.display = 'none';
        }

        // ── Send Message ───────────────────────────────
        async function sendMessage() {
            const input = document.getElementById('userInput');
            const text = input.value.trim();
            if (!text || state.isLoading) return;

            input.value = '';
            updateCharCount(input);
            state.isLoading = true;
            setSendBtn(false);
            document.getElementById('welcomeScreen').style.display = 'none';

            // Render user message
            const userMsg = { role: 'user', content: text, ts: now() };
            state.messages.push(userMsg);
            renderMessage(userMsg);
            addToHistory(text);

            // Show typing
            showTyping(true);
            const t0 = Date.now();

            try {
                // Build messages for API
                const apiMessages = buildApiMessages(text);
                const response = await callClaudeAPI(apiMessages);
                const elapsed = ((Date.now() - t0) / 1000).toFixed(1);

                showTyping(false);
                const assistMsg = { role: 'assistant', content: response, ts: now() };
                state.messages.push(assistMsg);
                renderMessage(assistMsg);

                state.msgCount += 2;
                state.totalTokens += Math.round(text.length / 4) + Math.round(response.length / 4);
                document.getElementById('metricTime').textContent = elapsed + 's';
                updateMetrics();

                // Sync to server hidden fields
                document.getElementById('hfConversation').value = JSON.stringify(state.messages);
                document.getElementById('hfMessageCount').value = state.msgCount;
                document.getElementById('hfDocCount').value = state.docCount;

            } catch (e) {
                showTyping(false);
                renderMessage({ role: 'assistant', content: `⚠️ Error: ${e.message}`, ts: now() });
            }

            state.isLoading = false;
            setSendBtn(true);
            scrollToBottom();
        }

        function buildApiMessages(userText) {
            // Attach document context if any
            let contextText = '';
            if (state.documents.length > 0) {
                contextText = '\n\n[DOCUMENT CONTEXT]\n';
                state.documents.forEach(doc => {
                    const preview = typeof doc.content === 'string'
                        ? doc.content.substring(0, 3000)
                        : '[Image/Binary file]';
                    contextText += `\nFile: ${doc.name}\n---\n${preview}\n---\n`;
                });
            }

            // Build conversation history (last 10 pairs for context window efficiency)
            const histMsgs = state.messages.slice(-20).map(m => ({
                role: m.role,
                content: m.content
            }));

            // Inject doc context into first user message
            if (contextText && histMsgs.length > 0) {
                histMsgs[histMsgs.length - 1].content += contextText;
            }

            return histMsgs;
        }

        async function callClaudeAPI(messages) {
            const response = await fetch('ChatHandler.ashx', {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({
                    system: SYSTEM_PROMPT,
                    messages: messages
                })
            });

            const data = await response.json();

            // Cek error dari handler atau dari Anthropic
            if (!response.ok || data.error) {
                throw new Error(data.error || 'Server error ' + response.status);
            }

            return data.content?.[0]?.text || '(Tidak ada respons)';
        }

        // ── Render Message ─────────────────────────────
        function renderMessage(msg) {
            const container = document.getElementById('dynamicMessages');
            const div = document.createElement('div');
            div.className = `msg ${msg.role}`;

            const isBot = msg.role === 'assistant';
            div.innerHTML = `
            <div class="msg-avatar">${isBot ? '🤖' : '👨‍🔧'}</div>
            <div class="msg-body">
                <div class="msg-meta">${isBot ? 'TechBot · ' : 'You · '}${msg.ts}</div>
                <div class="msg-bubble">${formatContent(msg.content, isBot)}</div>
            </div>`;
            container.appendChild(div);
            scrollToBottom();
        }

        function formatContent(text, isBot) {
            if (!isBot) return escapeHtml(text);

            // Format structured sections
            let html = escapeHtml(text);

            // Bold markers
            html = html.replace(/\*\*\[([^\]]+)\]\*\*/g, (m, label) => {
                const cls = label.includes('ANALISIS') ? 'analysis'
                    : label.includes('PENYEBAB') ? 'causes'
                        : label.includes('LANGKAH') ? 'steps'
                            : label.includes('SOLUSI') ? 'solution'
                                : label.includes('SAFETY') ? 'warning' : 'analysis';
                return `</p><div class="section-block ${cls}"><div class="section-label">${label}</div><p>`;
            });

            // Bullet points
            html = html.replace(/^• (.+)$/gm, '<li>$1</li>');
            html = html.replace(/(<li>.*<\/li>)/s, '<ul>$1</ul>');

            // Numbered list
            html = html.replace(/^\d+\. (.+)$/gm, '<li>$1</li>');

            // Bold **text**
            html = html.replace(/\*\*([^*]+)\*\*/g, '<strong>$1</strong>');

            // Code `text`
            html = html.replace(/`([^`]+)`/g, '<code>$1</code>');

            // Line breaks
            html = html.replace(/\n/g, '<br>');

            return `<p>${html}</p>`;
        }

        function escapeHtml(s) {
            return String(s)
                .replace(/&/g, '&amp;').replace(/</g, '&lt;')
                .replace(/>/g, '&gt;').replace(/"/g, '&quot;');
        }

        // ── UI Helpers ─────────────────────────────────
        function showTyping(show) {
            document.getElementById('typingRow').style.display = show ? 'flex' : 'none';
            if (show) scrollToBottom();
        }

        function setSendBtn(enabled) {
            const btn = document.getElementById('sendBtn');
            btn.disabled = !enabled;
        }

        function scrollToBottom() {
            const c = document.getElementById('chatMessages');
            c.scrollTop = c.scrollHeight;
        }

        function handleKeyDown(e) {
            if (e.key === 'Enter' && !e.shiftKey) {
                e.preventDefault();
                sendMessage();
            }
        }

        function updateCharCount(el) {
            document.getElementById('charCount').textContent = el.value.length;
        }

        function insertPrompt(text) {
            const input = document.getElementById('userInput');
            input.value = text;
            updateCharCount(input);
            input.focus();
        }

        function addToHistory(text) {
            const list = document.getElementById('historyList');
            const empties = list.querySelectorAll('div[style]');
            empties.forEach(e => e.remove());

            const item = document.createElement('div');
            item.className = 'hist-item';
            item.innerHTML = `<div class="hist-q">${escapeHtml(text.substring(0, 60))}${text.length > 60 ? '...' : ''}</div>
            <div class="hist-time">${now()}</div>`;
            item.onclick = () => insertPrompt(text);
            list.insertBefore(item, list.firstChild);

            // Keep max 10
            const items = list.querySelectorAll('.hist-item');
            if (items.length > 10) items[items.length - 1].remove();
        }

        function updateMetrics() {
            document.getElementById('metricMsgs').textContent = state.msgCount;
            document.getElementById('metricDocs').textContent = state.docCount;
            document.getElementById('metricTokens').textContent = '~' + state.totalTokens;
        }

        function clearChat() {
            if (!confirm('Clear semua percakapan?')) return;
            state.messages = [];
            state.msgCount = 0;
            state.totalTokens = 0;
            document.getElementById('dynamicMessages').innerHTML = '';
            document.getElementById('welcomeScreen').style.display = 'flex';
            document.getElementById('historyList').innerHTML =
                '<div style="padding:8px;text-align:center;font-size:11px;color:var(--text-muted)">Belum ada riwayat</div>';
            updateMetrics();
            document.getElementById('hfConversation').value = '';
            document.getElementById('hfMessageCount').value = '0';
        }

        function exportChat() {
            if (state.messages.length === 0) { alert('Tidak ada percakapan untuk diekspor.'); return; }
            let txt = '=== TechBot — Test & Maintenance Engineering AI ===\n';
            txt += `Export: ${new Date().toLocaleString('id-ID')}\n\n`;
            state.messages.forEach(m => {
                txt += `[${m.role.toUpperCase()}] ${m.ts}\n${m.content}\n\n${'─'.repeat(60)}\n\n`;
            });
            const blob = new Blob([txt], { type: 'text/plain;charset=utf-8' });
            const a = document.createElement('a');
            a.href = URL.createObjectURL(blob);
            a.download = `TechBot_Chat_${Date.now()}.txt`;
            a.click();
        }

        function formatSize(bytes) {
            if (bytes < 1024) return bytes + ' B';
            if (bytes < 1048576) return (bytes / 1024).toFixed(1) + ' KB';
            return (bytes / 1048576).toFixed(1) + ' MB';
        }

        function now() {
            return new Date().toLocaleTimeString('id-ID', { hour: '2-digit', minute: '2-digit' });
        }
    </script>
</form>
</body>
</html>
