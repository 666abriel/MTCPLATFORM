<%@ Page Language="vb" AutoEventWireup="false" %>
<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>No Access</title>
    <script>
        (function () {
            var t = localStorage.getItem('mfg-theme') || 'light';
            document.documentElement.setAttribute('data-theme', t);
            document.documentElement.style.background = t === 'dark' ? '#0a0f1e' : '#f0f4f8';
        })();
    </script>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons/font/bootstrap-icons.css"/>
    <link rel="stylesheet" href="../../Assets/css/mfg-theme.css"/>
    <style>
        html,body{margin:0;height:100%;display:flex;align-items:center;justify-content:center;
          background:var(--bg-page,#f0f4f8);}
        .na-wrap{text-align:center;padding:40px;}
        .na-icon{font-size:56px;color:var(--tx-muted,#94a3b8);margin-bottom:16px;}
        .na-title{font-size:22px;font-weight:700;color:var(--tx-pri,#1e293b);margin-bottom:8px;}
        .na-sub{font-size:13px;color:var(--tx-muted,#94a3b8);max-width:360px;margin:0 auto;}
    </style>
</head>
<body>
    <div class="na-wrap">
        <div class="na-icon"><i class="bi bi-shield-lock"></i></div>
        <div class="na-title">No Pages Allowed</div>
        <div class="na-sub">Your account does not have access to any page. Please contact your Administrator to configure Tab Access Settings.</div>
    </div>
    <script>
        window.addEventListener('message', function(e){
            if(e.data&&e.data.theme){
                document.documentElement.setAttribute('data-theme',e.data.theme);
                document.documentElement.style.background=e.data.theme==='dark'?'#0a0f1e':'#f0f4f8';
            }
        });
        try{new BroadcastChannel('mfg-theme-channel').onmessage=function(e){if(e.data&&e.data.theme){document.documentElement.setAttribute('data-theme',e.data.theme);}};}catch(x){}
    </script>
</body>
</html>
