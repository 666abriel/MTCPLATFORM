<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="jigoperator.aspx.vb" Inherits="WebCRUD.jigoperator" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>Jig Dashboard</title>
    <link href="../Assets/css/bootstrap.min.css" rel="stylesheet" />
    <script src="https://cdn.tailwindcss.com"></script>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" />
    <link rel="preconnect" href="https://fonts.googleapis.com"/>
    <link rel="preconnect" href="https://fonts.gstatic.com" />
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet"/>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons/font/bootstrap-icons.css"/>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js" />

    <script>
        function showToast(type, message) {
            if (document.readyState === 'loading') {
                document.addEventListener('DOMContentLoaded', function () {
                    displayToast(type, message);
                });
            } else {
                displayToast(type, message);
            }
        }

        function displayToast(type, message) {
            var toastEl = type === 'success' ? document.getElementById('successToast') : document.getElementById('errorToast');
            var messageEl = type === 'success' ? document.getElementById('successMessage') : document.getElementById('errorMessage');

            if (toastEl && messageEl) {
                messageEl.textContent = message;

                if (typeof bootstrap !== 'undefined') {
                    var toast = new bootstrap.Toast(toastEl, {
                        autohide: true,
                        delay: 3000
                    });
                    toast.show();
                } else {
                    setTimeout(function () {
                        if (typeof bootstrap !== 'undefined') {
                            var toast = new bootstrap.Toast(toastEl, {
                                autohide: true,
                                delay: 3000
                            });
                            toast.show();
                        }
                    }, 100);
                }
            }
        }

        window.showToast = showToast;
    </script>

    <script type="text/javascript">
        function bindEnterKey() {
            var txt = document.getElementById("<%= txtJigInput.ClientID %>");
            var btn = document.getElementById("<%= btnSubmitJig.ClientID %>");

            if (!txt || !btn) return;

            // Hapus handler lama untuk mencegah duplikasi
            txt.onkeyup = null;

            txt.onkeyup = function (e) {
                if (e.key === "Enter") {
                    e.preventDefault();
                    btn.click();
                }
            };
        }

        // Pertama kali halaman siap
        document.addEventListener("DOMContentLoaded", function () {
            bindEnterKey();
        });

        // Setiap partial postback selesai (UpdatePanel)
        if (typeof(Sys) !== "undefined" && Sys.WebForms && Sys.WebForms.PageRequestManager) {
            Sys.WebForms.PageRequestManager.getInstance().add_endRequest(function () {
                bindEnterKey();
                // ekstra jaga-jaga: kosongkan jika server sudah menginstruksikan clear
                var txt = document.getElementById("<%= txtJigInput.ClientID %>");
                if (txt && txt.value && txt.getAttribute("data-must-clear") === "1") {
                    txt.value = "";
                    txt.removeAttribute("data-must-clear");
                }
            });
        }
    </script>

    <style>
        /* ===== Reset & Base ===== */
        * { margin: 0; padding: 0; box-sizing: border-box; }
        :root {
          --bg: #f8fafc;
          --card-bg: #ffffff;
          --text: #0f172a;
          --muted: #64748b;
          --primary: #0f172a;
          --primary-2: #1e293b;
          --success: #10b981;
          --danger: #ef4444;
          --border: #e2e8f0;
          --shadow: 0 1px 2px rgba(0,0,0,.05), 0 4px 12px rgba(0,0,0,.06);
        }

        html, body {
          height: 100%;
          background: var(--bg);
          font-family: 'Poppins', system-ui, -apple-system, Segoe UI, Roboto, 'Helvetica Neue', Arial, sans-serif;
          color: var(--text);
        }

        /* ===== Header iFrame ===== */
        .header-frame {
          width: 100%;
          height: 100%;
          border: none;
          display: block;
        }

        /* ===== Container spacing ===== */
        .container, .container-fluid {
          margin-top: 16px;
          padding-left: 12px;
          padding-right: 12px;
        }

        /* ===== Card / Panel input ===== */
        .jig-panel {
          background: var(--card-bg);
          border: 1px solid var(--border);
          border-radius: 12px;
          box-shadow: var(--shadow);
          padding: 16px;
          max-width: 560px;
          margin: 16px auto;
          transition: transform .2s ease, box-shadow .2s ease, opacity .25s ease;
        }
        .jig-panel:hover {
          transform: translateY(-1px);
          box-shadow: 0 6px 18px rgba(0,0,0,.08);
        }
        .jig-title {
          display: flex;
          align-items: center;
          gap: 8px;
          font-weight: 600;
          font-size: 16px;
          color: var(--text);
          margin-bottom: 12px;
        }
        .jig-title i { color: var(--success); }

        /* Form field */
        .jig-form-group { display: grid; gap: 8px; margin-bottom: 10px; }
        .jig-label {
          font-size: 13px;
          color: #475569;
          font-weight: 500;
        }
        .jig-input {
          width: 100%;
          padding: 10px 12px;
          font-size: 14px;
          color: var(--text);
          background: #fff;
          border: 1px solid var(--border);
          border-radius: 10px;
          transition: border-color .15s ease, box-shadow .15s ease, background .15s ease;
        }
        .jig-input::placeholder { color: #94a3b8; }
        .jig-input:focus {
          outline: none;
          border-color: var(--success);
          box-shadow: 0 0 0 3px rgba(16,185,129,.12);
          background: #fff;
        }

        /* Submit button */
        .jig-submit {
          display: inline-flex;
          align-items: center;
          justify-content: center;
          gap: 8px;
          width: 100%;
          height: 42px;
          padding: 10px 16px;
          font-size: 14px;
          font-weight: 600;
          color: #fff;
          background: var(--primary);
          border: 1px solid var(--primary);
          border-radius: 10px;
          cursor: pointer;
          transition: transform .12s ease, box-shadow .2s ease, background .15s ease, border-color .15s ease;
        }
        .jig-submit:hover {
          background: var(--primary-2);
          border-color: var(--primary-2);
          transform: translateY(-1px);
          box-shadow: 0 8px 18px rgba(0,0,0,.12);
        }
        .jig-submit:active { transform: translateY(0); }

        /* ===== Smooth transitions (no flick) ===== */
        .smooth-panel { opacity: 0; transition: opacity 220ms ease-in-out; }
        .smooth-panel.active { opacity: 1; }

        /* ===== TOAST ===== */
        .toast-container { position: fixed; top: 90px; right: 20px; z-index: 9999; }
        .toast { min-width: 300px; border: none; border-radius: 10px; box-shadow: 0 4px 12px rgba(0, 0, 0, 0.15); }
        .toast-success { background: white; border-left: 4px solid #10b981; }
        .toast-error { background: white; border-left: 4px solid #ef4444; }
        .toast-header { border-bottom: 1px solid #f1f5f9; padding: 10px 12px; }
        .toast-body { padding: 10px 12px; font-size: 13px; }

        /* ===== Utilities ===== */
        .max-w-560 { max-width: 560px; }
        .center { margin-left: auto; margin-right: auto; }

        /* ===== Responsive tweaks ===== */
        @media (max-width: 768px) {
          .container, .container-fluid { margin-top: 12px; padding-left: 10px; padding-right: 10px; }
          .jig-panel { margin: 12px auto; padding: 14px; }
          .toast { min-width: 260px; }
        }

        /* ===== Optional: focus ring for better accessibility ===== */
        :focus-visible {
          outline: 2px solid rgba(16,185,129,.65);
          outline-offset: 2px;
        }
        /* === FULL-PAGE CENTER LAYOUT === */
        .full-center-wrapper {
            min-height: calc(100vh - 210px);  /*kurangi tinggi header iframe */
            display: flex;
            align-items: center;     /* center vertical */
            justify-content: center; /* center horizontal */
            padding: 20px;
        }

        /* Panel */
        .jig-panel {
            background: #ffffff;
            padding: 20px;
            width: 100%;
            max-width: 480px;
            border: 1px solid #e2e8f0;
            border-radius: 14px;
            box-shadow: 0 6px 18px rgba(0,0,0,0.08);
            transition: opacity .25s ease, transform .25s ease;
        }

        /* Smooth fade-in */
        .smooth-panel {
            opacity: 0;
        }
        .smooth-panel.active {
            opacity: 1;
        }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <asp:ScriptManager ID="ScriptManager1" runat="server" EnablePageMethods="true"></asp:ScriptManager>
        <iframe src="../../Controls/header.aspx" class="header-frame" id="headerFrame"></iframe>

        <!-- TOAST -->
        <div class="toast-container">
            <div id="successToast" class="toast toast-success" role="alert" aria-live="assertive" aria-atomic="true">
                <div class="toast-header">
                    <i class="fas fa-check-circle text-success me-2"></i>
                    <strong class="me-auto">Success</strong>
                    <button type="button" class="btn-close" data-bs-dismiss="toast" aria-label="Close"></button>
                </div>
                <div class="toast-body" id="successMessage">
                    Operation completed successfully!
                </div>
            </div>

            <div id="errorToast" class="toast toast-error" role="alert" aria-live="assertive" aria-atomic="true">
                <div class="toast-header">
                    <i class="fas fa-exclamation-circle text-danger me-2"></i>
                    <strong class="me-auto">Error</strong>
                    <button type="button" class="btn-close" data-bs-dismiss="toast" aria-label="Close"></button>
                </div>
                <div class="toast-body" id="errorMessage">
                    An error occurred!
                </div>
            </div>
        </div>

        <asp:UpdatePanel ID="upJigOperator" runat="server" UpdateMode="Conditional">
            <ContentTemplate>

                <div class="full-center-wrapper">
                    <div class="jig-panel smooth-panel active">

                        <h3 class="jig-title">
                            <i class="fas fa-screwdriver-wrench"></i>
                            Update Broken Jig Status
                        </h3>

                        <label class="jig-label">Jig Number</label>
                        <asp:TextBox ID="txtJigInput" 
                                     runat="server" 
                                     CssClass="jig-input" 
                                     placeholder="Enter Jig Number"></asp:TextBox>

                        <asp:Button ID="btnSubmitJig" 
                                    runat="server" 
                                    Text="Submit" 
                                    CssClass="jig-submit mt-3"
                                    OnClick="btnSubmitJig_Click" />

                    </div>
                </div>

            </ContentTemplate>
        </asp:UpdatePanel>
        
    </form>

    <script src="../../Assets/js/bootstrap.bundle.min.js"></script>

    <!-- TOAST -->
    <script>
        document.addEventListener("DOMContentLoaded", function () {
            document.querySelectorAll('.toast').forEach(t => t.classList.remove('show'));
        });
    </script>

    <!-- HEADER -->
    <script>
        window.addEventListener('load', function () {
            var headerFrame = document.getElementById('headerFrame');
            if (headerFrame && headerFrame.contentWindow) {
                headerFrame.contentWindow.postMessage({ type: 'setHeaderInfo', title: 'Jig Dashboard', icon: 'fas fa-screwdriver' }, '*');
            }
        });
    </script>

    <!-- ENTER -->
    <script>
        document.addEventListener("DOMContentLoaded", function () {
            const txt = document.getElementById("<%= txtJigInput.ClientID %>");
        const btn = document.getElementById("<%= btnSubmitJig.ClientID %>");

        txt.addEventListener("keyup", function (event) {
            if (event.key === "Enter") {
                event.preventDefault();
                btn.click();
            }
        });
    });
    </script>


</body>
</html>
