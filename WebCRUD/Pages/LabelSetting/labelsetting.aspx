<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="labelsetting.aspx.vb" Inherits="WebCRUD.labelsetting" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>Label Database Editor</title>

    <%-- ── ANTI-FLASH ── --%>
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
    <link href="https://cdnjs.cloudflare.com/ajax/libs/select2/4.0.13/css/select2.min.css" rel="stylesheet" />
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@300;400;500;600;700&family=JetBrains+Mono:wght@400;500;600&family=Syne:wght@700;800&display=swap" rel="stylesheet" />
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:ital,wght@0,200..800;1,200..800&family=Poppins:ital,wght@0,100;0,200;0,300;0,400;0,500;0,600;0,700;0,800;0,900;1,100;1,200;1,300;1,400;1,500;1,600;1,700;1,800;1,900&family=Roboto:ital,wght@0,100..900;1,100..900&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons/font/bootstrap-icons.css"/>
    <link rel="stylesheet" href="../../Assets/css/mfg-theme.css" />
    <style>
        html, body { transition: background .25s ease, color .25s ease !important; }
        .badge-invalid{
            background:rgba(239,68,68,.12);
            color:#ef4444;
            border:1px solid rgba(239,68,68,.3);
            padding:3px 8px;
            border-radius:6px;
            font-weight:700;
            font-size:11px;
        }

        .invalid-row{
            background:rgba(239,68,68,.08) !important;
        }

        .insert-row{
            background:rgba(16,185,129,.08) !important;
        }

        .update-row{
            background:rgba(59,130,246,.08) !important;
        }

        .badge-ins {
            background: rgba(16,185,129,.15);
            color: #10b981;
            border: 1px solid rgba(16,185,129,.4);
            padding:3px 8px;
            border-radius:6px;
            font-weight:700;
            font-size:11px;
        }

        .badge-upd {
            background: rgba(59,130,246,.15); /* 🔵 */
            color: #3b82f6;
            border: 1px solid rgba(59,130,246,.4);
            padding:3px 8px;
            border-radius:6px;
            font-weight:700;
            font-size:11px;
        }

        .badge-skip {
            background: rgba(234,179,8,.15); /* 🟡 */
            color: #eab308;
            border: 1px solid rgba(234,179,8,.4);
            padding:3px 8px;
            border-radius:6px;
            font-weight:700;
            font-size:11px;
        }

        .hero-live{display:inline-flex;align-items:center;gap:6px;margin-top:10px;
            background:rgba(0,212,170,.1);border:1px solid rgba(0,212,170,.2);
            border-radius:100px;padding:3px 10px;font-size:11px;font-weight:600;color:var(--accent);
        }
    </style>
    <%-- ── ADDED: Hero + E2E Changelog + PDF + Upload + Toggle styles ── --%>
    <style>
        .ls-hero{background:var(--bg-dark-hdr);border-radius:var(--r-lg);padding:14px 22px;
          border:1px solid rgba(129,140,248,.2);display:flex;align-items:center;
          justify-content:space-between;gap:16px;flex-wrap:wrap;position:relative;
          overflow:hidden;margin-bottom:10px}
        .ls-hero::before{content:'';position:absolute;inset:0;pointer-events:none;
          background:radial-gradient(ellipse 55% 110% at 90% 50%,rgba(129,140,248,.08),transparent 70%)}
        .ls-hero-left{display:flex;flex-direction:column;gap:2px;position:relative;z-index:1}
        .ls-hero-tag{font-size:9px;font-weight:700;letter-spacing:2.5px;text-transform:uppercase;
          color:#a5b4fc;font-family:'JetBrains Mono',monospace}
        .ls-hero-title{font:var(--font-disp);font-size:clamp(36px,2.5vw,22px);font-weight:800;color:#fff;letter-spacing:-.5px;line-height:1;margin-top:10px;}
        .ls-hero-title span{background:linear-gradient(90deg,#818cf8,#a78bfa);-webkit-background-clip:text;-webkit-text-fill-color:transparent}
        .ls-hero-sub{font-size:10px;color:rgba(255,255,255,.45);font-family:'JetBrains Mono',monospace;margin-top:2px}
        /* MFG-MODAL (e2esetting changelog) */
        .mfg-modal{background:rgba(10,15,30,.65);backdrop-filter:blur(7px);position:fixed;inset:0;z-index:-1;
          display:flex;align-items:center;justify-content:center;opacity:0;pointer-events:none;transition:opacity .2s;padding:16px}
        .mfg-modal.open{opacity:1;z-index:9200;pointer-events:auto}
        .mbox{background:var(--bg-surface,#fff);border:1px solid var(--border,#e2e8f0);border-radius:12px;
          box-shadow:0 24px 70px rgba(0,0,0,.35);width:96%;max-width:1060px;max-height:92vh;
          overflow-y:auto;padding:22px 26px;transform:translateY(12px);transition:transform .25s}
        .mfg-modal.open .mbox{transform:translateY(0)}
        .mhdr{display:flex;align-items:center;justify-content:space-between;border-bottom:1px solid var(--border,#e2e8f0);padding-bottom:12px;margin-bottom:18px}
        .mhdr-l{display:flex;align-items:center;gap:10px}
        .mhdr-ic{width:36px;height:36px;border-radius:9px;display:flex;align-items:center;justify-content:center;font-size:15px;background:rgba(129,140,248,.12);color:#818cf8}
        .mhdr h4{margin:0;font-size:15px;font-weight:700;color:var(--tx-pri,#1e293b)}
        .msub{font-size:11px;color:var(--tx-muted,#94a3b8);margin-top:1px}
        .mbtn-x{background:none;border:none;cursor:pointer;color:var(--tx-muted,#94a3b8);font-size:18px;padding:2px 6px;border-radius:6px;transition:all .15s;line-height:1}
        .mbtn-x:hover{color:#ef4444;background:rgba(239,68,68,.08)}
        .mftr{border-top:1px solid var(--border,#e2e8f0);padding-top:14px;margin-top:18px;display:flex;justify-content:flex-end;gap:8px;flex-wrap:wrap}
        .hist-tbl{width:100%;font-size:12px;border-collapse:collapse}
        .hist-tbl th{background:var(--thead-bg,#f8fafc);color:var(--tx-muted,#94a3b8);font-size:10.5px;font-weight:700;text-transform:uppercase;letter-spacing:.05em;padding:9px 12px;border-bottom:1px solid var(--border,#e2e8f0);position:sticky;top:0;white-space:nowrap}
        .hist-tbl td{padding:8px 12px;border-bottom:1px solid var(--border,#e2e8f0);color:var(--tx-pri,#1e293b);vertical-align:middle}
        .hist-tbl tr:last-child td{border-bottom:none}
        .hist-tbl tbody tr:hover{background:var(--row-hover,rgba(0,212,170,.04))!important}
        .hist-scroll{max-height:50vh;overflow-y:auto;border:1px solid var(--border,#e2e8f0);border-radius:8px}
        .hbadge{padding:3px 10px;border-radius:100px;font-size:10px;font-weight:700;display:inline-block}
        .hb-add{background:rgba(16,185,129,.12);color:#10b981;border:1px solid rgba(16,185,129,.25)}
        .hb-edit{background:rgba(0,151,255,.12);color:#0097ff;border:1px solid rgba(0,151,255,.25)}
        .hb-delete{background:rgba(239,68,68,.12);color:#ef4444;border:1px solid rgba(239,68,68,.25)}
        .hb-upload{background:rgba(129,140,248,.12);color:#818cf8;border:1px solid rgba(129,140,248,.25)}
        .hist-empty{text-align:center;padding:32px;color:var(--tx-muted,#94a3b8);font-size:13px}
        .ov-old{color:#ef4444;font-weight:500;max-width:130px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;display:block}
        .ov-new{color:#10b981;font-weight:500;max-width:130px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;display:block}
        .hist-fb{display:flex;flex-direction:column;gap:8px;margin-bottom:12px}
        .hist-fs{position:relative}
        .hist-fs-ico{position:absolute;left:11px;top:50%;transform:translateY(-50%);color:var(--tx-muted,#94a3b8);font-size:13px;pointer-events:none}
        .hist-fs input{width:100%;box-sizing:border-box;padding:9px 12px 9px 34px;font-size:13px;border:1px solid var(--border,#e2e8f0);border-radius:8px;background:var(--bg-surface2,#f8fafc);color:var(--tx-pri,#1e293b);outline:none;font-family:inherit;transition:border-color .18s}
        .hist-fs input:focus{border-color:#818cf8;box-shadow:0 0 0 3px rgba(129,140,248,.12)}
        .hist-fr{display:flex;align-items:center;gap:8px;flex-wrap:wrap}
        .hist-dl{font-size:11px;font-weight:700;color:var(--tx-muted,#94a3b8);text-transform:uppercase;letter-spacing:.05em;white-space:nowrap;display:flex;align-items:center;gap:4px}
        .hist-fr input[type=date]{padding:7px 10px;font-size:12px;border:1px solid var(--border,#e2e8f0);border-radius:8px;background:var(--bg-surface2,#f8fafc);color:var(--tx-pri,#1e293b);outline:none;font-family:inherit;flex:1;min-width:130px}
        .hist-fr input[type=date]:focus{border-color:#818cf8}
        [data-theme="dark"] .hist-fr input[type=date]{color-scheme:dark}
        .hist-act-sel{padding:7px 11px;font-size:12px;border:1px solid var(--border,#e2e8f0);border-radius:8px;background:var(--bg-surface2,#f8fafc);color:var(--tx-pri,#1e293b);outline:none;font-family:inherit;cursor:pointer}
        .hist-clr{background:none;border:1px solid var(--border,#e2e8f0);color:var(--tx-muted,#94a3b8);border-radius:8px;padding:6px 10px;cursor:pointer;font-size:13px;transition:all .15s;display:flex;align-items:center}
        .hist-clr:hover{border-color:#ef4444;color:#ef4444;background:rgba(239,68,68,.07)}
        .btn-exp-hist{background:rgba(16,185,129,.1);color:#10b981;border:1px solid rgba(16,185,129,.25);border-radius:8px;padding:8px 16px;font-size:12.5px;font-weight:600;font-family:inherit;cursor:pointer;display:inline-flex;align-items:center;gap:6px;transition:all .15s}
        .btn-exp-hist:hover{background:rgba(16,185,129,.2)}
        /* ── ADDED: Add Mode Toggle ── */
        .add-toggle{display:flex;background:var(--bg-surface2,#f8fafc);border:1px solid var(--border,#e2e8f0);
          border-radius:100px;padding:3px;gap:2px;margin-bottom:8px;width:fit-content;align-self:center}
        .add-tbtn{display:inline-flex;align-items:center;gap:6px;padding:8px 22px;border:none;
          border-radius:100px;font-size:12.5px;font-weight:600;cursor:pointer;
          color:var(--tx-muted,#94a3b8);background:transparent;transition:all .2s;
          white-space:nowrap;font-family:inherit}
        .add-tbtn.active{background:linear-gradient(135deg,#818cf8,#6366f1);color:#fff;
          box-shadow:0 3px 10px rgba(99,102,241,.28)}
        .add-tbtn:hover:not(.active){color:var(--tx-pri,#1e293b);background:var(--row-hover,rgba(0,0,0,.04))}
        /* Upload DDL row */
        .up-ddl-row{display:flex;gap:10px;flex-wrap:wrap;align-items:flex-end;margin-bottom:14px}
        .up-ddl-grp{display:flex;flex-direction:column;gap:4px;flex:1;min-width:160px}
        .up-ddl-grp label{font-size:11px;font-weight:600;color:var(--text-muted);text-transform:uppercase;letter-spacing:.5px}
        /* Upload actions bar */
        .up-action-bar{display:flex;align-items:center;justify-content:space-between;
          flex-wrap:wrap;gap:10px;margin-bottom:14px}
        .up-title{font-weight:700;font-size:14px;color:var(--text-primary);
          display:flex;align-items:center;gap:8px}
        .up-btns{display:flex;gap:8px;flex-wrap:wrap;align-items:center}
    </style>
    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/select2/4.0.13/js/select2.min.js"></script>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/xlsx/0.18.5/xlsx.full.min.js"></script>

    <!-- TOAST -->
    <script>
        function showToast(type, message) {
            function go() {
                var el = document.getElementById(type === 'success' ? 'successToast' : 'errorToast');
                var msg = document.getElementById(type === 'success' ? 'successMessage' : 'errorMessage');
                if (!el || !msg) return;
                msg.textContent = message;
                if (typeof bootstrap !== 'undefined') new bootstrap.Toast(el, { autohide: true, delay: 3500 }).show();
            }
            document.readyState === 'loading' ? document.addEventListener('DOMContentLoaded', go) : go();
        }
        window.showToast = showToast;
    </script>
</head>
<body>
    <form id="form1" runat="server">
        <asp:ScriptManager ID="ScriptManager1" runat="server" EnablePageMethods="true"></asp:ScriptManager>
        <iframe src="../../Controls/header.aspx" class="header-frame" id="headerFrame" style="display:none;"></iframe>
        
        <!-- TOAST -->
        <div class="toast-container">
            <div id="successToast" class="toast toast-success" role="alert" aria-live="assertive" aria-atomic="true">
                <div class="toast-header"><i class="fas fa-check-circle text-success me-2"></i><strong class="me-auto">Success</strong><button type="button" class="btn-close" data-bs-dismiss="toast" aria-label="Close"></button></div>
                <div class="toast-body" id="successMessage">Operation completed successfully!</div>
            </div>
            <div id="errorToast" class="toast toast-error" role="alert" aria-live="assertive" aria-atomic="true">
                <div class="toast-header"><i class="fas fa-exclamation-circle text-danger me-2"></i><strong class="me-auto">Error</strong><button type="button" class="btn-close" data-bs-dismiss="toast" aria-label="Close"></button></div>
                <div class="toast-body" id="errorMessage">An error occurred!</div>
            </div>
        </div>

        <div class="content-wrapper">
            <div class="container-fluid">

                <%-- ── HERO ── --%>
                <div class="ls-hero">
                    <div class="ls-hero-left">
                        <div class="ls-hero-tag">Manufacturing · Quality</div>
                        <div class="ls-hero-title">Label <span>Database Editor</span></div>
                        <div class="" id="lsHeroTime">Ready</div>
                    </div>
                    <div class="breadcrumb-actions">
                        <asp:LinkButton ID="btnAddNewLabel" runat="server" CssClass="btn-link-action btn-add" OnClick="btnAddNewLabel_Click">
                            <i class="fas fa-plus-circle"></i> Add New Label
                        </asp:LinkButton>
                        <asp:LinkButton ID="btnBackAdd" runat="server" CssClass="btn-link-action btn-add" OnClick="btnBackAdd_Click">
                            <i class="fas fa-plus-circle"></i> Edit Label
                        </asp:LinkButton>
                        <asp:HiddenField ID="hfModalOpen" runat="server" Value="0" />
                        <button type="button" class="btn btn-primary" onclick="openLblHistory()">
                            <i class="bi bi-clock-history"></i> Change Log
                        </button>
                        <button type="button" class="btn btn-primary" id="openModalStatus">
                            <i class="bi bi-bar-chart-steps"></i> Status Data Label
                        </button>
                        <asp:LinkButton ID="btnOpenStatus" runat="server" OnClick="btnOpenStatus_Click" Style="display:none" />
                        <asp:HiddenField ID="hfModalStatusOpen" runat="server" Value="0" />
                    </div>
                </div>

                <!-- INSTRUCTIONS -->
                <asp:Panel ID="pnlInstruction" runat="server">
                    <div class="accordion-card">
                        <div class="accordion accordion-flush" id="instructionAccordion">
                            <div class="accordion-item">
                                <h2 class="accordion-header">
                                    <button class="accordion-button collapsed" type="button" data-bs-toggle="collapse" data-bs-target="#instructionCollapse" aria-expanded="false">
                                        <span class="accordion-icon"><i class="fas fa-info"></i></span>
                                        Work Instructions
                                    </button>
                                </h2>
                                <div id="instructionCollapse" class="accordion-collapse collapse" data-bs-parent="#instructionAccordion">
                                    <div class="accordion-body">
                                        <div class="d-flex justify-content-between align-items-start">
                                            <span class="fw-bold">Step-by-step guide:</span>
                                            <button type="button" class="btn btn-primary btn-sm rounded-pill ms-3" onclick="showPDF()">
                                                <i class="bi bi-file-pdf"></i> Work Instructions
                                            </button>
                                        </div>
                                        <ul class="instruction-list">
                                            <li><span class="badge-info">Step 1</span> Click <strong>Add New Label</strong> — use manual entry or bulk <strong>Excel/CSV Upload</strong></li>
                                            <li><span class="badge-info">Step 2</span> Use <strong>Filter</strong> to select the label type</li>
                                            <li><span class="badge-info">Step 3</span> Click <strong>Next</strong> to view the data</li>
                                            <li><span class="badge-info">Step 4</span> Click <strong>Edit</strong> on the row you want to modify</li>
                                            <li><span class="badge-info">Step 5</span> Click <strong>Delete</strong> to remove a row</li>
                                            <li><span class="badge-info">Step 6</span> After editing, click <strong>Update</strong> or <strong>Cancel</strong></li>
                                            <li><span class="badge-info">Step 7</span> Fill in <strong>Reason</strong> and click <strong>Submit</strong> to save</li>
                                        </ul>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </asp:Panel>

                <%-- KEPT (hidden): old server-side changelog controls for VB compile --%>
                <div id="modalHistory" class="modal" style="display:none!important">
                    <div class="modal-inner" onclick="event.stopPropagation()" style="max-width:1100px;">
                        <div class="modal-title">
                            <div class="modal-title-left"><i class="bi bi-clock-history"></i> Change Log</div>
                            <button class="modal-close-x" type="button" onclick="modalClose('modalHistory')"><i class="bi bi-x-lg"></i></button>
                        </div>
                        <div class="modal-body">
                            <asp:UpdatePanel ID="upHistory" runat="server" UpdateMode="Conditional">
                                <ContentTemplate>
                                    <div class="filter-section mb-3" style="flex-wrap:wrap;">
                                        <div class="filter-group" style="min-width:140px;"><label>User ID</label><asp:TextBox ID="txtHistUserId" runat="server" CssClass="form-control" /></div>
                                        <div class="filter-group" style="min-width:140px;"><label>Product ID</label><asp:TextBox ID="txtHistProductId" runat="server" CssClass="form-control" /></div>
                                        <div class="filter-group" style="min-width:160px;"><label>Log Category</label>
                                            <asp:DropDownList ID="ddlHistCat" runat="server" CssClass="form-select" AppendDataBoundItems="true"><asp:ListItem Text="-- All --" Value=""></asp:ListItem></asp:DropDownList>
                                        </div>
                                        <div class="filter-group" style="min-width:260px;"><label>Date Range</label>
                                            <div class="input-group"><asp:TextBox ID="txtDateFrom" runat="server" CssClass="form-control" TextMode="Date" /><span class="input-group-text">—</span><asp:TextBox ID="txtDateTo" runat="server" CssClass="form-control" TextMode="Date" /></div>
                                        </div>
                                        <div class="filter-group" style="flex:0 0 auto;align-self:flex-end;">
                                            <asp:Button ID="btnSearchHistory" runat="server" CssClass="btn btn-primary" Text="Search" OnClick="btnSearchHistory_Click" />
                                            <asp:Button ID="btnClearHistory" runat="server" CssClass="btn btn-secondary ms-2" Text="Clear" OnClick="btnClearHistory_Click" />
                                        </div>
                                    </div>
                                    <div class="gridview-container" style="max-height:50vh">
                                        <asp:GridView ID="gvHistory" runat="server" CssClass="table table-striped table-bordered table-hover"
                                            AllowPaging="true" PageSize="20" AutoGenerateColumns="false"
                                            OnPageIndexChanging="gvHistory_PageIndexChanging" OnRowDataBound="gvHistory_RowDataBound" OnPreRender="gvHistory_PreRender">
                                            <Columns>
                                                <asp:BoundField DataField="dateAt"     HeaderText="Date/Time" DataFormatString="{0:yyyy-MM-dd HH:mm:ss}" />
                                                <asp:BoundField DataField="user_id"    HeaderText="User ID" />
                                                <asp:BoundField DataField="label_mode" HeaderText="Label" />
                                                <asp:BoundField DataField="product_id" HeaderText="Product ID" />
                                                <asp:BoundField DataField="histCat"    HeaderText="Category" />
                                                <asp:BoundField DataField="nameVal"    HeaderText="Field" />
                                                <asp:BoundField DataField="oldVal"     HeaderText="Old Value" />
                                                <asp:BoundField DataField="newVal"     HeaderText="New Value" />
                                                <asp:BoundField DataField="reason"     HeaderText="Reason" />
                                            </Columns>
                                            <PagerStyle CssClass="pagination" />
                                        </asp:GridView>
                                    </div>
                                </ContentTemplate>
                            </asp:UpdatePanel>
                        </div>
                    </div>
                </div>

                <!-- MODAL — STATUS DATA LABEL -->
                <div class="modal" id="modalStatus" runat="server">
                    <div class="modal-inner" onclick="event.stopPropagation()">
                        <div class="modal-title">
                            <div class="modal-title-left"><i class="bi bi-bar-chart-steps"></i> Status Data Label</div>
                            <button class="modal-close-x" type="button" onclick="modalClose('modalStatus')"><i class="bi bi-x-lg"></i></button>
                        </div>
                        <div class="filter-section">
                            <div class="filter-group"><label>Filter Product ID</label><asp:TextBox ID="txtStatusProductId" runat="server" CssClass="form-control" /></div>
                            <div class="filter-group" style="flex:0 0 auto;align-self:flex-end;"><asp:Button ID="btnSearchStatus" runat="server" Text="Search" CssClass="btn btn-primary" OnClick="btnSearchStatus_Click" /></div>
                        </div>
                        <div class="table-toolbar"><div class="table-toolbar-title"><i class="bi bi-table"></i> Label Status</div><div class="table-toolbar-actions"></div></div>
                        <div class="gridview-container" style="max-height:55vh">
                            <asp:UpdatePanel ID="updStatus" runat="server" UpdateMode="Conditional">
                                <ContentTemplate>
                                    <asp:GridView ID="gvStatus" runat="server" CssClass="table table-striped table-hover" AutoGenerateColumns="False" OnRowUpdating="gvStatus_RowUpdating" DataKeyNames="product_id">
                                        <Columns>
                                            <asp:BoundField DataField="product_id" HeaderText="Product ID" ReadOnly="true" />
                                            <asp:BoundField DataField="ref_name"   HeaderText="Ref Name"   ReadOnly="true" />
                                            <asp:TemplateField HeaderText="Product Line"><ItemTemplate><asp:CheckBox ID="chkLine" runat="server" CssClass="checkbox-green" Enabled="false" Checked='<%# Convert.ToInt32(Eval("product_line")) = 1 %>' /></ItemTemplate></asp:TemplateField>
                                            <asp:TemplateField HeaderText="Nameplate"><ItemTemplate><asp:CheckBox ID="chkNameplate" runat="server" CssClass="checkbox-green" Enabled="false" Checked='<%# Convert.ToInt32(Eval("status_nameplate")) = 1 %>' /></ItemTemplate></asp:TemplateField>
                                            <asp:TemplateField HeaderText="Packing"><ItemTemplate><asp:CheckBox ID="chkPacking" runat="server" CssClass="checkbox-green" Enabled="false" Checked='<%# Convert.ToInt32(Eval("status_packing")) = 1 %>' /></ItemTemplate></asp:TemplateField>
                                        </Columns>
                                    </asp:GridView>
                                </ContentTemplate>
                                <Triggers>
                                    <asp:AsyncPostBackTrigger ControlID="btnSearchStatus" EventName="Click" />
                                    <asp:AsyncPostBackTrigger ControlID="btnOpenStatus"   EventName="Click" />
                                </Triggers>
                            </asp:UpdatePanel>
                        </div>
                    </div>
                </div>

                <!-- MODAL — REASON -->
                <asp:UpdatePanel ID="upReason" runat="server" UpdateMode="Conditional">
                    <ContentTemplate>

                        <div class="modal" id="modalReason" runat="server">
                            <div class="modal-inner" onclick="event.stopPropagation()" style="max-width:480px;">

                                <div class="modal-title">
                                    <div class="modal-title-left">
                                        <i class="bi bi-chat-left-quote"></i> Reason for Change
                                    </div>
                                    <button class="modal-close-x" type="button" onclick="modalClose('modalReason')">
                                        <i class="bi bi-x-lg"></i>
                                    </button>
                                </div>

                                <div class="form-group">
                                    <label>Please describe the reason</label>
                                    <asp:TextBox ID="txtReason" runat="server"
                                        CssClass="form-control"
                                        TextMode="MultiLine"
                                        Rows="4"
                                        placeholder="Enter reason here...">
                                    </asp:TextBox>
                                </div>

                                <div class="modal-footer">
                                    <asp:Button ID="btnReasonSubmit"
                                        runat="server"
                                        Text="Submit"
                                        CssClass="btn btn-success"
                                        CausesValidation="False"
                                        UseSubmitBehavior="false"
                                        OnClick="btnReasonSubmit_Click" />

                                    <asp:Button ID="btnReasonCancel"
                                        runat="server"
                                        Text="Cancel"
                                        CssClass="btn btn-secondary"
                                        CausesValidation="False"
                                        UseSubmitBehavior="false"
                                        OnClick="btnReasonCancel_Click" />
                                </div>

                            </div>
                        </div>

                    </ContentTemplate>

                    <Triggers>
                        <asp:PostBackTrigger ControlID="btnReasonSubmit" />
                        <asp:PostBackTrigger ControlID="btnReasonCancel" />
                    </Triggers>
                </asp:UpdatePanel>


                <!-- PANEL EDIT LABEL -->
                <asp:Panel ID="pnlEditLabel" runat="server">
                    <div class="timeline-container">
                        <div class="timeline-step"><div class="step-circle active" id="step1Circle">1</div><span class="step-label active" id="step1Label">Choose Data</span></div>
                        <div class="step-line" id="stepLine"></div>
                        <div class="timeline-step"><div class="step-circle inactive" id="step2Circle">2</div><span class="step-label" id="step2Label">Edit Data</span></div>
                    </div>

                    <asp:Panel ID="pnlFilter" runat="server">
                        <div class="content-card">
                            <h3 class="content-card-title"><i class="fas fa-filter"></i> Database Selection</h3>
                            <div id="filterLabel" runat="server">
                                <div class="filter-section">
                                    <div class="filter-group"><label>Label Type</label>
                                        <asp:DropDownList ID="ddlTableLabel" runat="server" CssClass="form-select" AutoPostBack="true" OnSelectedIndexChanged="ddlTableLabel_SelectedIndexChanged">
                                            <asp:ListItem Value="edit_default" Selected="True">-- Select Label --</asp:ListItem>
                                            <asp:ListItem Value="edit_nameplate">Nameplate</asp:ListItem>
                                            <asp:ListItem Value="edit_packing">Packing</asp:ListItem>
                                        </asp:DropDownList>
                                    </div>
                                </div>
                                <div class="filter-section">
                                    <div class="filter-group"><label>Filter By</label>
                                        <asp:DropDownList ID="ddlFilterByLabel" runat="server" CssClass="form-select" AutoPostBack="true" OnSelectedIndexChanged="ddlFilterByLabel_SelectedIndexChanged">
                                            <asp:ListItem Value="editlabel_default" Selected="True">-- Select Filter --</asp:ListItem>
                                            <asp:ListItem Value="labelfilterby_line">Line</asp:ListItem>
                                            <asp:ListItem Value="labelfilterby_family">Family</asp:ListItem>
                                        </asp:DropDownList>
                                    </div>
                                </div>
                                <div id="labelfilterbyline" runat="server" visible="false">
                                    <div class="filter-section"><div class="filter-group"><label>Line</label>
                                        <asp:DropDownList ID="ddlLabelLine" runat="server" CssClass="form-select" AutoPostBack="true" Enabled="false" OnSelectedIndexChanged="ddlLabelLine_SelectedIndexChanged">
                                            <asp:ListItem Value="">-- Select Line --</asp:ListItem>
                                        </asp:DropDownList>
                                    </div></div>
                                </div>
                                <div id="labelfilterbyfamily" runat="server" visible="false">
                                    <div class="filter-section"><div class="filter-group"><label>Family</label>
                                        <asp:DropDownList ID="ddlLabelFamily" runat="server" CssClass="form-select" AutoPostBack="true" Enabled="false" OnSelectedIndexChanged="ddlLabelFamily_SelectedIndexChanged">
                                            <asp:ListItem Value="">-- Select Family --</asp:ListItem>
                                        </asp:DropDownList>
                                    </div></div>
                                </div>
                                <div class="filter-group">
                                    <asp:Button ID="btnNextLabel" runat="server" Text="Next →" CssClass="btn btn-success mt-3" OnClick="btnNextLabel_Click" />
                                </div>
                            </div>
                        </div>
                    </asp:Panel>

                    <asp:Panel ID="pnlGridLabel" runat="server" Visible="false">
                        <asp:Panel ID="pnlFilterInfo" runat="server" CssClass="filter-info-card">
                            <div class="filter-info-icon"><i class="bi bi-funnel-fill"></i></div>
                            <div class="filter-info-content">
                                <div class="filter-info-title">Active Filter Selection</div>
                                <div class="filter-info-details filter-info-info"><asp:Literal ID="liFilterInfo" runat="server"></asp:Literal></div>
                            </div>
                        </asp:Panel>
                        <asp:Panel ID="pnlSearchSerial" runat="server">
                            <div class="content-card">
                                <h3 class="content-card-title"><i class="bi bi-search"></i> Search</h3>
                                <asp:Panel ID="pnlSearch" runat="server" DefaultButton="btnSearchColumnLabel">
                                    <div class="filter-section">
                                        <div class="filter-group"><label>Column</label>
                                            <asp:DropDownList ID="ddlColumnFilterLabel" runat="server" CssClass="form-select" AppendDataBoundItems="true" AutoPostBack="true" OnSelectedIndexChanged="ddlColumnFilterLabel_SelectedIndexChanged">
                                                <asp:ListItem Value="">-- Select Column --</asp:ListItem>
                                            </asp:DropDownList>
                                        </div>
                                        <div class="filter-group"><label>Keyword</label><asp:TextBox ID="txtColumnSearch" runat="server" CssClass="form-control" placeholder="Search..."></asp:TextBox></div>
                                        <div class="filter-group" style="flex:0 0 auto;align-self:flex-end;">
                                            <asp:Button ID="btnSearchColumnLabel" runat="server" Text="Search" CssClass="btn btn-primary" OnClick="btnSearchColumnLabel_Click" />
                                            <asp:Button ID="btnClearSearch" runat="server" Text="Clear" CssClass="btn btn-secondary ms-2" OnClick="btnClearSearch_Click" CausesValidation="false" />
                                        </div>
                                    </div>
                                </asp:Panel>
                            </div>
                        </asp:Panel>
                        <div class="content-card">
                            <div class="table-toolbar">
                                <div class="table-toolbar-title"><i class="bi bi-grid-fill"></i> Parameter Data</div>
                                <div class="table-toolbar-actions">
                                    <button type="button" class="btn btn-export btn-sm" onclick="exportGridToExcel('gvResult','LabelData')"><i class="bi bi-file-earmark-excel"></i> Export Excel</button>
                                    <asp:Button ID="btnBack" runat="server" Text="← Back" CssClass="btn btn-secondary btn-sm" OnClick="btnBack_Click" />
                                </div>
                            </div>
                            <div class="gridview-container" id="gridScrollHost">
                                <asp:UpdatePanel ID="updGrid" runat="server" UpdateMode="Conditional" ChildrenAsTriggers="true">
                                    <ContentTemplate>
                                        <asp:GridView ID="gvResult" runat="server" CssClass="table table-striped table-bordered table-hover"
                                            EmptyDataText="No Data Available." AutoGenerateColumns="true"
                                            OnRowEditing="gvResult_RowEditing" OnRowCancelingEdit="gvResult_RowCancelingEdit"
                                            OnRowUpdating="gvResult_RowUpdating" OnRowDataBound="gvResult_RowDataBound" OnPreRender="gvResult_PreRender">
                                            <Columns>
                                                <asp:TemplateField HeaderText="Actions">
                                                    <ItemTemplate>
                                                        <div class="action-buttons">
                                                            <asp:Button ID="btnEdit"   runat="server" Text="Edit"   CommandName="Edit"   CssClass="btn btn-warning btn-sm" />
                                                            <asp:Button ID="btnDelete" runat="server" Text="Delete" CommandName="Delete" CssClass="btn btn-danger btn-sm" OnClientClick="return confirm('Are you sure you want to delete this row?');" />
                                                        </div>
                                                    </ItemTemplate>
                                                    <EditItemTemplate>
                                                        <div class="action-buttons">
                                                            <asp:Button ID="btnUpdate"     runat="server" Text="Update" CommandName="Update" CssClass="btn btn-success btn-sm" />
                                                            <asp:Button ID="btnCancelEdit" runat="server" Text="Cancel" CommandName="Cancel" CssClass="btn btn-secondary btn-sm" />
                                                        </div>
                                                    </EditItemTemplate>
                                                </asp:TemplateField>
                                            </Columns>
                                        </asp:GridView>
                                    </ContentTemplate>
                                </asp:UpdatePanel>
                            </div>
                        </div>
                    </asp:Panel>
                </asp:Panel>

                <!-- ═══════════════════════════════════
                     PANEL ADD NEW LABEL — with toggle
                ═══════════════════════════════════ -->
                <asp:Panel ID="pnlAddNewLabel" runat="server" Visible="false">
                    <div class="content-card">

                        <%-- TOGGLE: Single Product | Bulk Upload --%>
                        <div style="display:flex;justify-content:center;margin-bottom:20px;">
                            <div class="add-toggle">
                                <button type="button" class="add-tbtn active" id="addTabManual" onclick="switchAddMode('manual')">
                                    <i class="bi bi-input-cursor-text"></i> Single Product
                                </button>
                                <button type="button" class="add-tbtn" id="addTabBulk" onclick="switchAddMode('bulk')">
                                    <i class="bi bi-file-earmark-arrow-up"></i> Bulk Upload
                                </button>
                            </div>
                        </div>

                        <%-- ═══ SECTION: SINGLE PRODUCT ═══ --%>
                        <div id="sectionManual">
                            <div class="filter-section">
                                <div class="filter-group" style="min-width:220px;"><label>Label</label>
                                    <asp:DropDownList ID="ddlAddLabelMode" runat="server" CssClass="form-select" AutoPostBack="true" OnSelectedIndexChanged="ddlAddLabelMode_SelectedIndexChanged">
                                        <asp:ListItem Value="">-- Select Label --</asp:ListItem>
                                        <asp:ListItem Value="nameplate">Nameplate</asp:ListItem>
                                        <asp:ListItem Value="packing">Packing</asp:ListItem>
                                    </asp:DropDownList>
                                </div>
                                <div class="filter-group" style="min-width:260px;"><label>Table Database</label>
                                    <asp:DropDownList ID="ddlAddTable" runat="server" CssClass="form-select" AutoPostBack="false" Enabled="false">
                                        <asp:ListItem Value="">-- Select Table --</asp:ListItem>
                                    </asp:DropDownList>
                                </div>
                                <div class="filter-group" style="min-width:160px;"><label>Product ID</label>
                                    <asp:TextBox ID="txtAddProductId" runat="server" CssClass="form-control" placeholder="Required"></asp:TextBox>
                                </div>
                                <div class="filter-group" style="flex:0 0 auto;align-self:flex-end;">
                                    <asp:Button ID="btnCheckAdd"  runat="server" Text="Check"  CssClass="btn btn-primary"    OnClick="btnCheckAdd_Click" />
                                    <asp:Button ID="btnAddCancel" runat="server" Text="Cancel" CssClass="btn btn-secondary ms-2" CausesValidation="false" OnClick="btnAddCancel_Click" />
                                </div>
                            </div>
                            <asp:Label ID="lblAddWarning" runat="server" Visible="false" CssClass="text-danger d-block mt-1 mb-2" Style="font-weight:600;"></asp:Label>
                        </div><%-- /sectionManual --%>

                        <%-- ═══ SECTION: BULK UPLOAD (hidden by default) ═══ --%>
                        <div id="sectionBulk" style="display:none">

                            <%-- Action bar: title + buttons --%>
                            <div class="up-action-bar">
                                <div class="up-title">
                                    <i class="bi bi-file-earmark-arrow-up" style="color:var(--accent);font-size:18px;"></i>
                                    Excel / CSV → UPSERT
                                    <span style="font-size:11px;color:var(--text-muted);font-weight:400;">INSERT new · UPDATE existing</span>
                                </div>
                                <div class="up-btns">
                                    
                                    
                                    <label class="btn btn-upload btn-success btn-sm" style="cursor:pointer;margin:0;">
                                        <i class="bi bi-file-earmark-excel"></i> Upload Excel / CSV
                                        <input type="file" id="excelFileInput" accept=".xlsx,.xls,.csv" style="display:none;" onchange="handleExcelUpload(this)" />
                                    </label>
                                </div>
                            </div>

                            <%-- Label Type + Target Table DDL row --%>
                            <div class="up-ddl-row">
                                <div class="up-ddl-grp">
                                    <label>Label Type</label>
                                    <select id="upLabelSel" class="form-select form-select-sm" onchange="upOnLabelChange()">
                                        <option value="">-- Select Label --</option>
                                        <option value="nameplate">Nameplate</option>
                                        <option value="packing">Packing</option>
                                    </select>
                                </div>
                                <div class="up-ddl-grp">
                                    <label>Target Table Database</label>
                                    <select id="upTableSel" class="form-select form-select-sm" disabled>
                                        <option value="">-- Select Table --</option>
                                    </select>
                                </div>
                                <div style="display:flex;align-items:flex-end;padding-bottom:2px;flex-shrink:0">
                                    <button type="button" class="btn btn-secondary" onclick="downloadTemplate()">
                                        <i class="bi bi-download"></i> Download Template
                                    </button>
                                </div>
                            </div>

                            <%-- Drop zone --%>
                            <div class="upload-zone" id="uploadDropZone"
                                onclick="document.getElementById('excelFileInput').click()"
                                ondragover="event.preventDefault();this.classList.add('drag-over');"
                                ondragleave="this.classList.remove('drag-over');"
                                ondrop="event.preventDefault();this.classList.remove('drag-over');handleExcelDrop(event);">
                                <i class="bi bi-cloud-arrow-up"></i>
                                <div class="upload-zone-label">
                                    Drag &amp; drop your file here, or <strong>click to browse</strong><br/>
                                    <span style="font-size:11px;color:var(--text-muted);">Supports .xlsx &amp; .xls &amp; .csv &nbsp;·&nbsp; First row = column headers matching selected table</span>
                                </div>
                            </div>

                            <%-- Progress bar — HIDDEN by default, shown only during upload --%>
                            <div class="upload-progress" id="uploadProgress" style="display:none">
                                <div style="display:flex;justify-content:space-between;font-size:12px;color:var(--text-secondary);margin-bottom:4px;">
                                    <span id="uploadProgressLabel">Processing...</span>
                                    <span id="uploadProgressPct">0%</span>
                                </div>
                                <div class="upload-progress-bar">
                                    <div class="upload-progress-fill" id="uploadProgressFill" style="width:0%"></div>
                                </div>
                            </div>

                            <%-- Preview result area --%>
                            <div id="uploadResultArea" style="display:none;margin-top:14px;">
                                <div class="table-toolbar" style="margin-bottom:8px;">
                                    <div class="table-toolbar-title" style="font-size:13px;"><i class="bi bi-list-check"></i> Preview — Changes to Apply</div>
                                    <div class="table-toolbar-actions">
                                        <span id="uploadSummaryBadges" style="display:flex;gap:6px;align-items:center;"></span>
                                        <button type="button" class="btn btn-success btn-sm" onclick="applyExcelUpload()"><i class="bi bi-check-circle"></i> Apply to Database</button>
                                        <button type="button" class="btn btn-danger btn-sm" onclick="exportInvalidRows()"><i class="bi bi-exclamation-triangle"></i> Export Error</button>
                                        <button type="button" class="btn btn-secondary btn-sm" onclick="clearUpload()"><i class="bi bi-x"></i> Clear</button>
                                    </div>
                                </div>
                                <div class="gridview-container" style="max-height:45vh;">
                                    <table class="table table-striped table-hover" id="uploadPreviewTable" style="font-size:12px;">
                                        <thead id="uploadPreviewHead"></thead>
                                        <tbody id="uploadPreviewBody"></tbody>
                                    </table>
                                </div>
                            </div>

                        </div><%-- /sectionBulk --%>

                    </div><%-- /content-card --%>

                    <asp:Panel ID="pnlAddLabel" runat="server" Visible="false">
                        <div class="content-card">
                            <h3 class="content-card-title"><i class="bi bi-plus-circle-fill"></i> Add New Label</h3>
                            <asp:Panel ID="pnlAddFields" runat="server" Visible="false" CssClass="mt-3"></asp:Panel>
                            <div class="mt-2">
                                <asp:Button ID="btnAddSave" runat="server" Text="Save" CssClass="btn btn-success mt-3" Visible="false" OnClick="btnAddSave_Click" />
                            </div>
                        </div>
                    </asp:Panel>
                </asp:Panel>

        <%-- New client-side Change Log modal (e2esetting style) --%>
        <div class="mfg-modal" id="modalLblHistory">
            <div class="mbox" onclick="event.stopPropagation()">
                <div class="mhdr">
                    <div class="mhdr-l"><div class="mhdr-ic"><i class="bi bi-clock-history"></i></div>
                        <div><h4>Change Log</h4><div class="msub" id="histSub">Loading...</div></div>
                    </div>
                    <button class="mbtn-x" type="button" onclick="closeLblHistory()"><i class="bi bi-x-lg"></i></button>
                </div>
                <div class="hist-fb">
                    <div class="hist-fs"><i class="bi bi-search hist-fs-ico"></i>
                        <input type="text" id="histSearch" placeholder="Filter by user, label, field, value, reason..." oninput="histFilter()"/>
                    </div>
                    <div class="hist-fr">
                        <span class="hist-dl"><i class="bi bi-calendar3"></i> From</span>
                        <input type="date" id="histDateFrom" onchange="histFilter()"/>
                        <span class="hist-dl">To</span>
                        <input type="date" id="histDateTo" onchange="histFilter()"/>
                        <select id="histAction" class="hist-act-sel" onchange="histFilter()">
                            <option value="">All Actions</option>
                            <option value="addlabel">Add Label</option>
                            <option value="editlabel">Edit Label</option>
                            <option value="deletelabel">Delete Label</option>
                            <option value="bulkupload">Bulk Upload</option>
                        </select>
                        <button type="button" class="hist-clr" onclick="histClear()" title="Clear filters"><i class="bi bi-x-circle"></i></button>
                    </div>
                </div>
                <div class="hist-scroll">
                    <table class="hist-tbl" id="histTable">
                        <thead><tr><th>Date/Time</th><th>User</th><th>Action</th><th>Label</th><th>Product ID</th><th>Field</th><th>Old Value</th><th>New Value</th><th>Reason</th></tr></thead>
                        <tbody id="histBody"><tr><td colspan="9" class="hist-empty"><i class="bi bi-hourglass-split"></i> Loading...</td></tr></tbody>
                    </table>
                </div>
                <div class="mftr">
                    <button type="button" class="btn-exp-hist" onclick="histExport()"><i class="bi bi-file-earmark-excel"></i> Export Excel</button>
                    <button type="button" class="btn btn-secondary" onclick="closeLblHistory()">Close</button>
                </div>
            </div>
        </div>

        <%-- PDF overlay — iframe based --%>
        <div id="pdfOverlay" style="display:none; position:fixed; inset:0; background:rgba(0,0,0,0.82);z-index:9999; flex-direction:column;">
            <div style="background:#1e293b;padding:10px 16px;display:flex;justify-content:space-between;align-items:center;flex-shrink:0">
                <span style="color:#fff;font-weight:600;font-size:14px"><i class="bi bi-file-pdf me-2"></i>Work Instructions</span>
                <button onclick="closePDF()" style="background:none;border:none;color:#94a3b8;font-size:22px;cursor:pointer;line-height:1;padding:2px 6px;border-radius:5px">&times;</button>
            </div>
            <iframe id="pdfFrame" style="flex:1;border:none;width:100%;height:100%;background:#fff"></iframe>
        </div>

        <asp:HiddenField ID="hfUploadPayload" runat="server" />

    </form>

    <!-- HEADER MSG -->
    <script>

        /* ── HEADER MSG ── */
        window.addEventListener('load', function () {

            // set header title + icon
            var hf = document.getElementById('headerFrame');
            if (hf && hf.contentWindow) {
                hf.contentWindow.postMessage({
                    type: 'setHeaderInfo',
                    title: 'Label Database Editor',
                    icon: 'bi bi-sticky-fill'
                }, '*');
            }

            // start clock
            tickHero();
            setInterval(tickHero, 1000);
        });

        /* ── RECEIVE USER INFO FROM HEADER ── */
        window.addEventListener('message', function (e) {

            if (e.data && e.data.type === 'setUserInfo') {
                var el = document.getElementById('lsHeroTime');

                if (el) {
                    // ✅ simpan, jangan render dulu
                    el.setAttribute('data-user', e.data.user);
                    el.setAttribute('data-role', e.data.role);
                }
            }

        });

        /* ── HERO CLOCK (24 JAM + USER) ── */
        function tickHero() {

            var el = document.getElementById('lsHeroTime');
            if (!el) return;

            var n = new Date();
            var p = function (x) { return String(x).padStart(2, '0'); };

            // ✅ FORMAT 24 JAM
            var time =
                p(n.getHours()) + ':' +
                p(n.getMinutes()) + ':' +
                p(n.getSeconds());

            // ambil user & role
            var user = el.getAttribute('data-user') || '';
            var role = el.getAttribute('data-role') || '';

            // ✅ render final (clean & stabil)
            el.innerHTML =
                '<span class="hero-live">' + time + '</span>' +
                (user ? ' · <span style="color:#fff;font-size:11px;">' + user + '</span>' : '') +
            (role ? ' <span style="color:#10b981;font-size:11px;">(' + role + ')</span>' : '');
        }

    </script>

    <!-- THEME -->
    <script>
        function applyTheme(t) {
            var html = document.documentElement;
            html.setAttribute('data-theme', t);
            html.style.background = (t === 'dark') ? '#0a0f1e' : '#f0f4f8';
            html.style.colorScheme = (t === 'dark') ? 'dark' : 'light';
            localStorage.setItem('mfg-theme', t);
        }
        document.addEventListener('DOMContentLoaded', function () {
            var prm = Sys.WebForms.PageRequestManager.getInstance();
            prm.add_endRequest(function () {
                applyTheme(localStorage.getItem('mfg-theme') || 'light');
                updateTimeline();
            });
        });
        try { new BroadcastChannel('mfg-theme-channel').onmessage = function (e) { if (e.data && e.data.theme) applyTheme(e.data.theme); }; } catch (x) { }
        window.addEventListener('message', function (e) { if (e.data && e.data.type === 'themeChange') applyTheme(e.data.theme); });
        window.addEventListener('storage', function (e) { if (e.key === 'mfg-theme' && e.newValue) applyTheme(e.newValue); });
    </script>

    <!-- MODAL MANAGER -->
    <script>
        function modalOpen(id) { var el = document.getElementById(id); if (el) el.classList.add('open'); }
        function modalClose(id) {
            var el = document.getElementById(id);
            if (el) {
                el.classList.remove('open');
                if (id === 'modalStatus') {
                    var hf = document.getElementById('<%= hfModalStatusOpen.ClientID %>');
                    if (hf) hf.value = '0';
                }
            }
        }
        document.addEventListener('keydown', function (e) {
            if (e.key !== 'Escape') return;
            var nm = document.getElementById('modalLblHistory');
            if (nm && nm.classList.contains('open')) { closeLblHistory(); return; }
            var open = document.querySelectorAll('.modal.open');
            if (open.length) modalClose(open[open.length - 1].id);
        });
        document.addEventListener('click', function (e) {
            if (e.target.classList && e.target.classList.contains('modal') && e.target.classList.contains('open'))
                modalClose(e.target.id);
        });
    </script>

    <!-- STATUS MODAL -->
    <script>
        (function () {
            document.addEventListener('DOMContentLoaded', function () {
                var openBtn = document.getElementById('openModalStatus');
                var serverBtn = document.getElementById('<%= btnOpenStatus.ClientID %>');
                if (openBtn && serverBtn) {
                    openBtn.addEventListener('click', function (e) {
                        e.preventDefault();
                        document.getElementById('<%= hfModalStatusOpen.ClientID %>').value = '1';
                        serverBtn.click();
                    });
                }
                var prm = Sys.WebForms.PageRequestManager.getInstance();
                prm.add_endRequest(function () {
                    if (document.getElementById('<%= hfModalStatusOpen.ClientID %>').value === '1')
                        modalOpen('modalStatus');
                });
            });
        })();
    </script>

    <!-- TIMELINE -->
    <script>
        function updateTimeline() {
            var grid = document.getElementById('<%= pnlGridLabel.ClientID %>');
            var s1c = document.getElementById('step1Circle'), s2c = document.getElementById('step2Circle');
            var s1l = document.getElementById('step1Label'), s2l = document.getElementById('step2Label');
            var sl = document.getElementById('stepLine');
            if (!s1c) return;
            var vis = grid && grid.style.display !== 'none';
            s1c.className = vis ? 'step-circle inactive' : 'step-circle active';
            s2c.className = vis ? 'step-circle active' : 'step-circle inactive';
            s1l.className = vis ? 'step-label' : 'step-label active';
            s2l.className = vis ? 'step-label active' : 'step-label';
            sl.className = vis ? 'step-line active' : 'step-line';
        }
    </script>

    <!-- SCROLL PRESERVE -->
    <script>
        (function () {
            var prm = Sys.WebForms.PageRequestManager.getInstance();
            var host, last = 0;
            function getHost() { return host || (host = document.getElementById('gridScrollHost')); }
            prm.add_initializeRequest(function () { var h = getHost(); if (h) last = h.scrollTop; });
            prm.add_endRequest(function () { var h = getHost(); if (h) h.scrollTop = last; });
        })();
    </script>

    <!-- EXCEL EXPORT -->
    <script>
        function exportGridToExcel(gvId, filename) {
            var root = document.getElementById(gvId);
            var tbl = root ? (root.tagName === 'TABLE' ? root : root.querySelector('table')) : null;
            if (!tbl) {
                var all = document.querySelectorAll('.gridview-container table');
                for (var i = 0; i < all.length; i++) { if (all[i].offsetParent !== null) { tbl = all[i]; break; } }
            }
            if (!tbl) { alert('Table not found.'); return; }
            buildAndDownload(cloneForExport(tbl, true), filename);
        }
        function cloneForExport(tbl, stripFirst) {
            var clone = tbl.cloneNode(true);
            var origChks = tbl.querySelectorAll('input[type=checkbox]');
            var clnChks = clone.querySelectorAll('input[type=checkbox]');
            origChks.forEach(function (chk, idx) {
                var td = clnChks[idx] ? (clnChks[idx].closest('td') || clnChks[idx].closest('th')) : null;
                if (td) td.textContent = chk.checked ? '1' : '0';
            });
            if (stripFirst) {
                clone.querySelectorAll('tr').forEach(function (tr) {
                    var first = tr.querySelector('th:first-child,td:first-child');
                    if (first) first.remove();
                });
            }
            return clone;
        }
        function buildAndDownload(tableEl, filename) {
            var wb = XLSX.utils.book_new();
            var ws = XLSX.utils.table_to_sheet(tableEl);
            var range = XLSX.utils.decode_range(ws['!ref'] || 'A1');
            var cols = [];
            for (var c = range.s.c; c <= range.e.c; c++) {
                var mx = 10;
                for (var r = range.s.r; r <= range.e.r; r++) {
                    var cell = ws[XLSX.utils.encode_cell({ r: r, c: c })];
                    if (cell && cell.v) mx = Math.max(mx, String(cell.v).length + 2);
                }
                cols.push({ wch: Math.min(mx, 40) });
            }
            ws['!cols'] = cols;
            XLSX.utils.book_append_sheet(wb, ws, 'Data');
            XLSX.writeFile(wb, filename + '_' + new Date().toISOString().slice(0, 10) + '.xlsx');
        }
        function esc(s) { return String(s).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;'); }
        /* Progress bar helpers — bar only visible during processing */
        function setProgress(label, pct) {
            var p = document.getElementById('uploadProgress');
            if (p) p.style.display = 'block';
            var pl = document.getElementById('uploadProgressLabel');
            var pp = document.getElementById('uploadProgressPct');
            var pf = document.getElementById('uploadProgressFill');
            if (pl) pl.textContent = label;
            if (pp) pp.textContent = pct + '%';
            if (pf) pf.style.width = pct + '%';
        }
        function hideProgress() {
            var p = document.getElementById('uploadProgress');
            if (p) p.style.display = 'none';
        }
        function clearUpload() {
            _upRows = []; _upHeaders = []; _upPreviewData = [];
            var ra = document.getElementById('uploadResultArea'); if (ra) ra.style.display = 'none';
            var fi = document.getElementById('excelFileInput'); if (fi) fi.value = '';
            hideProgress();
        }
    </script>

    <script src="../../Assets/js/bootstrap.bundle.min.js"></script>

    <!-- MFG THEME ENGINE -->
    <script>
        var THEME_KEY = 'mfg-theme'; var CHANNEL_NAME = 'mfg-theme-channel';
        try { var _bc2 = new BroadcastChannel(CHANNEL_NAME); _bc2.onmessage = function (e) { if (e.data && e.data.theme) applyTheme(e.data.theme); }; } catch (err) { }
        window.addEventListener('message', function (e) { if (e.data && e.data.type === 'themeChange') applyTheme(e.data.theme); });
        window.addEventListener('storage', function (e) { if (e.key === THEME_KEY && e.newValue) applyTheme(e.newValue); });
        document.addEventListener('DOMContentLoaded', function () {
            if (typeof Sys !== 'undefined') {
                Sys.WebForms.PageRequestManager.getInstance().add_endRequest(function () { applyTheme(localStorage.getItem(THEME_KEY) || 'light'); });
            }
        });
    </script>

    <!-- ADDED: Toggle + Changelog + PDF + CSV Upload + UPSERT -->
    <script>
        /* ══ ADD MODE TOGGLE ═══════════════════════════════════════════════════ */
        function switchAddMode(m) {
            var sm = document.getElementById('sectionManual');
            var sb = document.getElementById('sectionBulk');
            var bm = document.getElementById('addTabManual');
            var bb = document.getElementById('addTabBulk');
            if (m === 'manual') {
                if (sm) sm.style.display = '';
                if (sb) sb.style.display = 'none';
                if (bm) bm.classList.add('active');
                if (bb) bb.classList.remove('active');
                clearUpload(); /* reset upload state when switching away */
            } else {
                if (sm) sm.style.display = 'none';
                if (sb) sb.style.display = '';
                if (bm) bm.classList.remove('active');
                if (bb) bb.classList.add('active');
            }
        }

        /* Reset toggle to "manual" when panel opens (after postback) */
        document.addEventListener('DOMContentLoaded', function () {
            var prm = Sys.WebForms.PageRequestManager.getInstance();
            prm.add_endRequest(function () {
                /* If Add panel is visible, restore manual tab as default */
                var pnl = document.getElementById('<%= pnlAddNewLabel.ClientID %>');
                if (pnl && pnl.style.display !== 'none') {
                    /* Don't reset if user is currently on bulk tab */
                    var bb = document.getElementById('addTabBulk');
                    if (bb && !bb.classList.contains('active')) switchAddMode('manual');
                }
            });
        });

        /* Redirect old server-side showModalHistory() → new client-side modal */
        function showModalHistory() { openLblHistory(); }

        /* ══ CHANGE LOG ═══════════════════════════════════════════════════════ */
        var _histData = [];
        function _esc2(s) { return (s || '').toString().replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;'); }
        function _fdt(s) { if (!s) return ''; var d = new Date(s.toString().replace(' ', 'T')); if (isNaN(d.getTime())) return s; return d.toLocaleDateString('en-GB', { day: '2-digit', month: 'short', year: 'numeric' }) + ' ' + d.toLocaleTimeString('en-GB', { hour: '2-digit', minute: '2-digit', second: '2-digit' }); }
        function openLblHistory() { var m = document.getElementById('modalLblHistory'); if (m) m.classList.add('open'); loadLblHistory(); }
        function closeLblHistory() { var m = document.getElementById('modalLblHistory'); if (m) m.classList.remove('open'); }
        document.addEventListener('click', function (e) { var m = document.getElementById('modalLblHistory'); if (m && m.classList.contains('open') && e.target === m) closeLblHistory(); });
        function loadLblHistory() {
            document.getElementById('histBody').innerHTML = '<tr><td colspan="9" class="hist-empty"><i class="bi bi-hourglass-split"></i> Loading...</td></tr>';
            document.getElementById('histSub').textContent = 'Loading...';
            if (typeof PageMethods === 'undefined' || !PageMethods.GetLabelHistory) {
                document.getElementById('histBody').innerHTML = '<tr><td colspan="9" class="hist-empty" style="color:#ef4444">PageMethods unavailable.</td></tr>'; return;
            }
            PageMethods.GetLabelHistory(function (data) {
                _histData = data || [];
                document.getElementById('histSub').textContent = _histData.length + ' record(s)';
                renderHist(_histData);
            }, function (err) { document.getElementById('histBody').innerHTML = '<tr><td colspan="9" class="hist-empty" style="color:#ef4444">Error: ' + (err.message || err) + '</td></tr>'; });
        }
        function renderHist(rows) {
            var tb = document.getElementById('histBody');
            if (!rows || !rows.length) { tb.innerHTML = '<tr><td colspan="9" class="hist-empty"><i class="bi bi-inbox"></i> No history found.</td></tr>'; return; }
            var html = '';
            rows.forEach(function (r) {
                var ac = r.action;
                var cls = ac === 'addlabel' ? 'hb-add' : ac === 'deletelabel' ? 'hb-delete' : ac === 'bulkupload' ? 'hb-upload' : 'hb-edit';
                var lbl = ac === 'addlabel' ? 'ADD' : ac === 'deletelabel' ? 'DELETE' : ac === 'bulkupload' ? 'UPLOAD' : 'EDIT';
                html += '<tr>'
                    + '<td style="white-space:nowrap;font-size:11px;font-family:monospace">' + _esc2(_fdt(r.dt)) + '</td>'
                    + '<td style="font-weight:600">' + _esc2(r.user) + '</td>'
                    + '<td><span class="hbadge ' + cls + '">' + lbl + '</span></td>'
                    + '<td style="font-size:11.5px;text-transform:capitalize">' + _esc2(r.label) + '</td>'
                    + '<td style="font-family:monospace;font-size:11px;font-weight:600">' + _esc2(r.recordId) + '</td>'
                    + '<td style="font-weight:700">' + _esc2(r.field) + '</td>'
                    + '<td><span class="ov-old" title="' + _esc2(r.oldVal) + '">' + _esc2(r.oldVal) + '</span></td>'
                    + '<td><span class="ov-new" title="' + _esc2(r.newVal) + '">' + _esc2(r.newVal) + '</span></td>'
                    + '<td style="font-size:11px;color:var(--tx-muted,#94a3b8)">' + _esc2(r.reason) + '</td>'
                    + '</tr>';
            });
            tb.innerHTML = html;
        }
        function histFilter() {
            var kw = (document.getElementById('histSearch').value || '').toLowerCase();
            var df = document.getElementById('histDateFrom').value;
            var dt2 = document.getElementById('histDateTo').value;
            var ac = (document.getElementById('histAction').value || '').toLowerCase();
            var f = _histData.filter(function (r) {
                if (kw && !(r.user + r.label + r.recordId + r.field + r.oldVal + r.newVal + r.reason + r.action).toLowerCase().includes(kw)) return false;
                if (ac && r.action !== ac) return false;
                if (df || dt2) { var rd = (r.dt || '').substring(0, 10); if (df && rd < df) return false; if (dt2 && rd > dt2) return false; }
                return true;
            });
            renderHist(f);
            document.getElementById('histSub').textContent = f.length + ' / ' + _histData.length + ' record(s)';
        }
        function histClear() {
            ['histSearch', 'histDateFrom', 'histDateTo'].forEach(function (id) { var e = document.getElementById(id); if (e) e.value = ''; });
            document.getElementById('histAction').value = '';
            renderHist(_histData);
            document.getElementById('histSub').textContent = _histData.length + ' record(s)';
        }
        function histExport() {
            if (typeof XLSX === 'undefined') return;
            var tbl = document.getElementById('histTable'); if (!tbl) return;
            var wb = XLSX.utils.book_new();
            XLSX.utils.book_append_sheet(wb, XLSX.utils.table_to_sheet(tbl), 'ChangeLog');
            XLSX.writeFile(wb, 'LabelDB_ChangeLog_' + new Date().toISOString().slice(0, 10) + '.xlsx');
        }

        /* ══ PDF FIX ══════════════════════════════════════════════════════════ */
        function showPDF() {
            var fr = document.getElementById('pdfFrame'), ov = document.getElementById('pdfOverlay');
            if (fr) fr.src = '../../Assets/pdf/OWS_LabelDatabase.pdf';
            if (ov) ov.style.display = 'flex';
        }
        function closePDF() {
            var fr = document.getElementById('pdfFrame'), ov = document.getElementById('pdfOverlay');
            if (ov) ov.style.display = 'none';
            if (fr) fr.src = '';
        }
        document.addEventListener('click', function (e) { if (e.target && e.target.id === 'pdfOverlay') closePDF(); });

        /* ══ BULK UPLOAD — Excel + CSV + DDL + UPSERT ═══════════════════════ */
        var UP_TABLES = {
            nameplate: ['dbo.tbl_lblNameplateATV', 'dbo.tbl_lblNameplateVFS', 'dbo.tbl_lblNameplateVFN', 'dbo.tbl_lblNameplateRS3'],
            packing: ['dbo.tbl_lblPackingATV', 'dbo.tbl_lblPackingVFS', 'dbo.tbl_lblPackingVFN', 'dbo.tbl_lblPackingRS3']
        };
        function upOnLabelChange() {
            var lv = document.getElementById('upLabelSel').value, ts = document.getElementById('upTableSel');
            ts.innerHTML = '<option value="">-- Select Table --</option>';
            if (!lv) { ts.disabled = true; return; }
            (UP_TABLES[lv] || []).forEach(function (t) { var o = document.createElement('option'); o.value = t; o.textContent = t.replace('dbo.', ''); ts.appendChild(o); });
            ts.disabled = false; clearUpload();
        }
        function downloadTemplate() {
            var lv = document.getElementById('upLabelSel').value, tv = document.getElementById('upTableSel').value;
            if (!lv) { alert('Please select a Label first.'); return; }
            if (!tv) { alert('Please select a Target Table first.'); return; }
            if (typeof PageMethods === 'undefined' || !PageMethods.GetTableColumns) { alert('PageMethods unavailable.'); return; }
            PageMethods.GetTableColumns(tv, function (json) {
                var cols = JSON.parse(json || '[]'); if (!cols.length) return;
                var wb = XLSX.utils.book_new(), ws = XLSX.utils.aoa_to_sheet([cols]);
                ws['!cols'] = cols.map(function (h) { return { wch: Math.max(h.length + 4, 16) }; });
                XLSX.utils.book_append_sheet(wb, ws, 'Template');
                XLSX.writeFile(wb, 'Template_' + lv + '_' + tv.replace('dbo.', '') + '.xlsx');
            }, function () { alert('Cannot retrieve columns.'); });
        }
        var _upRows = [], _upHeaders = [], _upPreviewData = [], _upPkCol = '';
        function handleExcelUpload(input) { if (input.files && input.files[0]) upReadFile(input.files[0]); }
        function handleExcelDrop(e) { if (e.dataTransfer.files[0]) upReadFile(e.dataTransfer.files[0]); }
        function upReadFile(file) {
            var ext = file.name.split('.').pop().toLowerCase();
            if (ext === 'csv') { upReadCSV(file); return; }
            if (ext !== 'xlsx' && ext !== 'xls') { alert('Upload .xlsx, .xls or .csv only'); return; }
            setProgress('Reading file...', 15);
            var reader = new FileReader();
            reader.onload = function (ev) {
                try {
                    setProgress('Parsing rows...', 40);
                    var data = new Uint8Array(ev.target.result), wb = XLSX.read(data, { type: 'array', cellDates: true });
                    var sheet = wb.Sheets[wb.SheetNames[0]], rows = XLSX.utils.sheet_to_json(sheet, { header: 1, defval: '' });
                    if (!rows || rows.length < 2) { hideProgress(); alert('File has no data rows.'); return; }
                    _upHeaders = rows[0].map(function (h) { return String(h).trim(); });
                    _upRows = [];
                    for (var i = 1; i < rows.length; i++) { var ra = rows[i]; if (!ra.some(function (c) { return c !== '' && c !== null && c !== undefined; })) continue; var obj = {}; _upHeaders.forEach(function (h, j) { obj[h] = ra[j] !== undefined ? ra[j] : ''; }); _upRows.push(obj); }
                    setProgress('Fetching database...', 65); upLoadDbAndPreview();
                } catch (err) { hideProgress(); alert('Error: ' + err.message); }
            };
            reader.readAsArrayBuffer(file);
        }
        function upReadCSV(file) {
            setProgress('Reading CSV...', 20);
            var reader = new FileReader();
            reader.onload = function (ev) {
                try {
                    var text = ev.target.result, lines = text.replace(/\r\n/g, '\n').replace(/\r/g, '\n').split('\n').filter(function (l) { return l.trim() !== ''; });
                    if (lines.length < 2) { hideProgress(); alert('CSV empty.'); return; }
                    function parseLine(line) { var r = [], cur = '', inQ = false; for (var i = 0; i < line.length; i++) { var ch = line[i]; if (ch === '"' && !inQ) { inQ = true; } else if (ch === '"' && inQ && line[i + 1] === '"') { cur += '"'; i++; } else if (ch === '"' && inQ) { inQ = false; } else if (ch === ',' && !inQ) { r.push(cur.trim()); cur = ''; } else { cur += ch; } } r.push(cur.trim()); return r; }
                    _upHeaders = parseLine(lines[0]); _upRows = [];
                    for (var i = 1; i < lines.length; i++) { var vals = parseLine(lines[i]); var obj = {}; _upHeaders.forEach(function (h, j) { obj[h] = vals[j] !== undefined ? vals[j] : ''; }); _upRows.push(obj); }
                    setProgress('Fetching database...', 65); upLoadDbAndPreview();
                } catch (err) { hideProgress(); alert('CSV error: ' + err.message); }
            };
            reader.readAsText(file, 'utf-8');
        }
        function upLoadDbAndPreview() {

            var tv = document.getElementById('upTableSel').value;

            if (!tv) {
                hideProgress();
                alert('Please select Target Table first.');
                return;
            }

            // ✅ 1. LOAD PRODUCT LINE DULU
            PageMethods.GetValidProductIDs(function (jsonPL) {

                var arr = JSON.parse(jsonPL || '[]');

                _validProducts = new Set(arr.map(x => String(x))); // ✅ ISI DI SINI

                // ✅ 2. BARU LOAD LABEL TABLE
                PageMethods.GetTableRows(tv, function (json) {

                    setProgress('Building preview...', 85);

                    var dbData = {};

                    try {
                        var rows = JSON.parse(json || '[]');

                        rows.forEach(function (r) {
                            var pk = String(r["product_id"] || r["Product id"] || '').trim();
                            if (pk) {
                                dbData[pk] = r;
                            }
                        });

                    } catch (e) {
                        console.error(e);
                    }

                    // ✅ 3. BARU MASUK PREVIEW
                    upBuildPreview(dbData);

                    setProgress('Done.', 100);
                    setTimeout(hideProgress, 600);

                });

            });
        }
        
        function upBuildPreview(dbData) {

            if (!_upHeaders || !_upHeaders.length) {
                alert('Header not detected');
                hideProgress();
                return;
            }

            if (!_validProducts || _validProducts.size === 0) {
                alert('ProductLine data not loaded');
                hideProgress();
                return;
            }

            _upPkCol = _upHeaders[0] || 'product_id';
            _upPreviewData = [];

            var insN = 0, updN = 0, skipN = 0, invalidN = 0;

            _upRows.forEach(function (exRow) {

                var pk = String(exRow[_upPkCol] || '').trim();
                var dbRow = dbData[pk];

                var action = '';
                var remark = '';
                var changed = {};

                // ✅ VALIDASI PRODUCT LINE
                if (!_validProducts.has(pk)) {
                    action = 'INVALID';
                    remark = 'Product not registered';
                    invalidN++;
                }

                else if (!dbRow) {
                    action = 'INSERT';
                    remark = 'Data valid';
                    insN++;
                }

                else {
                    var hasChange = false;

                    _upHeaders.forEach(function (col) {

                        var eV = String(exRow[col] || '').trim();
                        var dV = String(dbRow[col] || '').trim();

                        if (eV !== dV) {
                            changed[col] = { old: dV, nw: eV };
                            hasChange = true;
                        }
                    });

                    if (hasChange) {
                        action = 'UPDATE';
                        remark = 'Product already registered';
                        updN++;
                    } else {
                        action = 'SKIP';
                        remark = 'Product has no change';
                        skipN++;
                    }
                }

                _upPreviewData.push({
                    _action: action,
                    _pk: pk,
                    _remark: remark,
                    _changes: (action === 'UPDATE') ? changed : null,
                    data: exRow
                });

            });

            // ✅ BUILD HEADER (FIXED)
            var thead = document.getElementById('uploadPreviewHead');
            var tbody = document.getElementById('uploadPreviewBody');

            var thHtml = '<tr><th>Action</th><th>Remark</th><th>' + esc(_upPkCol) + '</th>';

            _upHeaders.forEach(function (h) {
                if (h !== _upPkCol) thHtml += '<th>' + esc(h) + '</th>';
            });

            thead.innerHTML = thHtml + '</tr>'; // ✅ FIX

            // ✅ BUILD ROW
            var trHtml = '';

            _upPreviewData.forEach(function (r) {

                var cls = '';
                var badge = '';

                if (r._action === 'INVALID') {
                    cls = 'invalid-row';
                    badge = '<span class="badge-invalid">INVALID</span>';
                } else if (r._action === 'INSERT') {
                    cls = 'insert-row';
                    badge = '<span class="badge-ins">INSERT</span>';
                } else if (r._action === 'UPDATE') {
                    cls = 'update-row';
                    badge = '<span class="badge-upd">UPDATE</span>';
                } else {
                    badge = '<span class="badge-skip">SKIP</span>';
                }

                trHtml += '<tr class="' + cls + '">';
                trHtml += '<td>' + badge + '</td>';
                trHtml += '<td><b>' + esc(r._remark) + '</b></td>';
                trHtml += '<td>' + esc(r._pk) + '</td>';

                _upHeaders.forEach(function (col) {

                    if (col === _upPkCol) return;

                    var val = r.data[col] || '';

                    if (r._changes && r._changes[col]) {
                        trHtml += '<td class="changed-cell" title="Old: ' +
                            esc(r._changes[col].old) + '">' +
                            esc(val) + '</td>';
                    } else {
                        trHtml += '<td>' + esc(val) + '</td>';
                    }
                });

                trHtml += '</tr>';
            });

            tbody.innerHTML = trHtml;

            // ✅ SUMMARY
            var sb = '';
            if (insN) sb += '<span class="badge-ins">+' + insN + '</span>';
            if (updN) sb += '<span class="badge-upd">' + updN + '</span>';
            if (skipN) sb += '<span class="badge-skip">' + skipN + '</span>';
            if (invalidN) sb += '<span class="badge-invalid">' + invalidN + '</span>';

            document.getElementById('uploadSummaryBadges').innerHTML = sb;
            document.getElementById('uploadResultArea').style.display = 'block';
        }
        
        function applyExcelUpload() {

            var invalidRows = _upPreviewData.filter(r => r._action === 'INVALID');

            if (invalidRows.length > 0) {
                showToast('error',
                    'Upload blocked!\n\n' +
                    'There are ' + invalidRows.length + ' invalid ProductID.\n' +
                    'Make sure all ProductID exist in ProductLine.'
                );
                return;
            }

            var toApply = _upPreviewData.filter(function (r) { return r._action !== 'SKIP'; });
            if (!toApply.length) { alert('No changes to apply.'); return; }
            var tv = document.getElementById('upTableSel').value, lv = document.getElementById('upLabelSel').value;
            if (!tv) { alert('Please select Target Table first.'); return; }
            var ins = toApply.filter(function (r) { return r._action === 'INSERT'; }).length, upd = toApply.filter(function (r) { return r._action === 'UPDATE'; }).length;
            if (!confirm('Apply ' + ins + ' insert(s) and ' + upd + ' update(s) to ' + tv.replace('dbo.', '') + '\n\nThis cannot be undone. Continue?')) return;
            if (typeof PageMethods === 'undefined' || !PageMethods.ApplyBulkUpsert) { alert('PageMethods unavailable.'); return; }
            showToast('success', 'Processing...');
            PageMethods.ApplyBulkUpsert(JSON.stringify({ label: lv, table: tv, pkCol: _upPkCol, rows: toApply }),
                function (res) {
                    var r = JSON.parse(res || '{}'); if (r.ok) {
                        if (r.ok) {

                            let msg =
                                'Inserted: ' + r.inserted +
                                ' | Updated: ' + r.updated +
                                ' | Skipped: ' + (r.skipped || 0);

                            if (r.skipped > 0 && r.skippedList) {
                                msg += '\n\n⚠ Skipped ProductID (not in ProductLine):\n' + r.skippedList.join(', ');
                            }

                            showToast('success', msg);

                            clearUpload();

                        } else {
                            showToast('error', r.error || 'Upsert failed.');
                        } clearUpload(); } else showToast('error', r.error || 'Upsert failed.'); },
                function (err) { showToast('error', 'Network error: ' + (err.message || err)); }
            );
        }

        function exportInvalidRows() {

            var invalid = _upPreviewData.filter(r => r._action === 'INVALID');

            if (!invalid.length) {
                alert('No invalid data.');
                return;
            }

            if (typeof XLSX === 'undefined') {
                alert('XLSX lib not loaded');
                return;
            }

            var data = [];
            var headers = _upHeaders.slice();

            data.push(headers);

            invalid.forEach(function (r) {
                var row = [];
                headers.forEach(function (h) {
                    row.push(r.data[h] || '');
                });
                data.push(row);
            });

            var wb = XLSX.utils.book_new();
            var ws = XLSX.utils.aoa_to_sheet(data);

            XLSX.utils.book_append_sheet(wb, ws, 'Invalid');

            XLSX.writeFile(wb, 'Invalid_ProductID_List.xlsx');
        }
    </script>

</body>
</html>