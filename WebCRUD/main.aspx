<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="main.aspx.vb" Inherits="WebCRUD.main" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>Maintenance Platform Dashboard</title>
    <link rel="icon" type="image/x-icon" href="Assets/images/sch-logo-green.ico" />
    <link href="Assets/css/bootstrap.min.css" rel="stylesheet" />
    <script src="https://cdn.tailwindcss.com"></script>
    <style>
        body, html {
            height: 100%;
            margin: 0;
            padding: 0;
            overflow: hidden;
            background: #f8fafc;
        }
    
        .main-container {
            display: flex;
            height: 100vh;
            width: 100vw;
        }
    
        .sidebar-frame {
            width: 80px;
            border: none;
            transition: width 0.5s cubic-bezier(0.4, 0, 0.2, 1);
            flex-shrink: 0;
            box-shadow: 2px 0 10px rgba(0, 0, 0, 0.1);
        }
    
        .sidebar-frame:hover {
            width: 280px;
            box-shadow: 4px 0 16px rgba(0,0,0,0.35);
        }
    
        .content-frame {
            flex: 1;
            border: none;
            background: white;
        }
    </style>
</head>
<body>
    <div class="main-container">
    <iframe id="sidebarFrame" src="Controls/sidebar.aspx" class="sidebar-frame"></iframe>
    <iframe src="Pages/Home/home.aspx" name="mainFrame" class="content-frame"></iframe>
    </div>

    <script>
        var sidebarState = {
            collapsed: false,
            activePage: 'home'
        };

        window.getSidebarState = function () {
            return sidebarState;
        };

        window.setSidebarState = function (state) {
            sidebarState = state;
        };

        window.addEventListener('message', function (event) {
            if (event.data && event.data.type === 'sidebarToggle') {
                var sidebarFrame = document.getElementById('sidebarFrame');
                if (event.data.collapsed) {
                    sidebarFrame.classList.add('collapsed');
                } else {
                    sidebarFrame.classList.remove('collapsed');
                }
            }
        });
    </script>

    
<script>
    (function () {
        var theme = localStorage.getItem("theme") || "light";
        document.documentElement.setAttribute("data-theme", theme);
    })();
</script>

</body>
</html>
