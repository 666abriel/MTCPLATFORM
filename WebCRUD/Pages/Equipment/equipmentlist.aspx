<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="equipmentlist.aspx.vb"
    Inherits="WebCRUD.equipmentlist" ClientIDMode="Static"
    MaintainScrollPositionOnPostBack="true"
    EnableEventValidation="false" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>Equipment List</title>
    <%-- ANTI-FLASH --%>
    <script>
        (function () { var t = localStorage.getItem('mfg-theme') || 'light'; var h = document.documentElement; h.setAttribute('data-theme', t); h.style.background = t === 'dark' ? '#0a0f1e' : '#f0f4f8'; h.style.colorScheme = t === 'dark' ? 'dark' : 'light'; })();
    </script>
    <link href="../../Assets/css/bootstrap.min.css" rel="stylesheet" />
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" />
    <link rel="preconnect" href="https://fonts.googleapis.com" />
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin="true" />
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@300;400;500;600;700&family=JetBrains+Mono:wght@400;500&display=swap" rel="stylesheet" />
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons/font/bootstrap-icons.css" />
    <link rel="stylesheet" href="../../Assets/css/mfg-theme.css" />
    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/xlsx/0.18.5/xlsx.full.min.js"></script>

    <style>
        html,body{transition:background .25s,color .25s!important}

        /* ── LS HERO (CONSISTENT WITH OTHER PAGES) ── */
        .ls-hero{
            background:var(--bg-dark-hdr);
            border-radius:var(--r-lg);
            padding:14px 22px;
            border:1px solid rgba(129,140,248,.2);
            display:flex;
            align-items:center;
            justify-content:space-between;
            gap:16px;
            flex-wrap:wrap;
            position:relative;
            overflow:hidden;
            margin-bottom:12px;
        }

        .ls-hero::before{
            content:'';
            position:absolute;
            inset:0;
            pointer-events:none;
            background:radial-gradient(
                ellipse 55% 110% at 90% 50%,
                rgba(129,140,248,.08),
                transparent 70%
            );
        }

        .ls-hero-left{
            display:flex;
            flex-direction:column;
            gap:2px;
            position:relative;
            z-index:1;
        }

        /* Tag kecil atas */
        .ls-hero-tag{
            font-size:9px;
            font-weight:700;
            letter-spacing:2.5px;
            text-transform:uppercase;
            color:#a5b4fc;
            font-family:'JetBrains Mono', monospace;
        }

        /* Title besar */
        .ls-hero-title{
            font:var(--font-disp);
            font-size:clamp(36px,2.5vw,22px);
            font-weight:800;
            color:#fff;
            letter-spacing:-.5px;
            line-height:1;
            margin-top:10px;
        }

        /* Gradient highlight */
        .ls-hero-title span{
            background:linear-gradient(90deg,#818cf8,#a78bfa);
            -webkit-background-clip:text;
            -webkit-text-fill-color:transparent;
        }

        /* area jam + user */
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

        /* kanan hero */
        .ls-hero .breadcrumb-actions{
            position:relative;
            z-index:1;
            display:flex;
            align-items:center;
            gap:8px;
            flex-wrap:wrap;
        }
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


        /* ── FILTER CARD ── */
        .filter-card{background:var(--bg-surface);border:1px solid var(--border);border-radius:var(--r-md);padding:14px 16px;margin-bottom:12px;box-shadow:var(--sh-sm);}
        .filter-row{display:flex;gap:10px;align-items:flex-end;flex-wrap:wrap;}
        .fg{display:flex;flex-direction:column;gap:4px;flex:1;min-width:130px;}
        .fg.fg-xs{max-width:120px;} .fg.fg-sm{max-width:170px;} .fg.fg-auto{flex:0 0 auto;}
        .flabel{font-size:10.5px;font-weight:700;color:var(--tx-muted);text-transform:uppercase;letter-spacing:.06em;}
        .fctrl{padding:7px 10px;font-size:12.5px;font-family:var(--font);border:1px solid var(--border);border-radius:var(--r-sm);background:var(--bg-surface2);color:var(--tx-pri);width:100%;outline:none;transition:border-color .18s,box-shadow .18s;}
        .fctrl:focus{border-color:var(--accent);box-shadow:0 0 0 3px rgba(0,212,170,.10);}
        [data-theme="dark"] .fctrl{background:var(--bg-surface2);color:var(--tx-pri);}
        [data-theme="dark"] .fctrl option{background:#1a2235;}

        /* ── CAT TABS ── */
        .cat-tabs{display:flex;gap:4px;flex-wrap:wrap;margin-bottom:12px;background:var(--bg-surface2);border:1px solid var(--border);border-radius:var(--r-md);padding:5px;}
        .cat-tab{padding:6px 14px;border-radius:var(--r-sm);border:none;cursor:pointer;font-size:12px;font-weight:600;font-family:var(--font);color:var(--tx-sec);background:transparent;transition:all .18s;white-space:nowrap;display:inline-flex;align-items:center;gap:6px;}
        .cat-tab:hover{background:var(--border);color:var(--tx-pri);}
        .cat-tab.active{background:var(--tx-pri);color:#fff;box-shadow:var(--sh-sm);}
        [data-theme="dark"] .cat-tab.active{background:var(--accent);color:#0f172a;}
        .tab-cnt{font-size:10px;font-weight:700;padding:1px 6px;border-radius:100px;background:rgba(255,255,255,.18);min-width:18px;text-align:center;}
        .cat-tab:not(.active) .tab-cnt{background:var(--border);color:var(--tx-muted);}

        /* ── SUMMARY ── */
        .chips-row{display:flex;gap:8px;flex-wrap:wrap;margin-bottom:10px;}
        .chip{background:var(--bg-surface2);border:1px solid var(--border);border-radius:var(--r-sm);padding:6px 14px;font-size:11px;font-weight:600;color:var(--tx-sec);display:inline-flex;align-items:center;gap:6px;transition:background .25s,border .25s;}
        .chip-val{font-size:15px;font-weight:700;color:var(--tx-pri);}
        .chip-acc{border-color:rgba(0,212,170,.3);} .chip-acc .chip-val{color:var(--accent);}

        /* ── TABLE ── */
        .tbl-card{background:var(--bg-surface);border:1px solid var(--border);border-radius:var(--r-md);box-shadow:var(--sh-sm);overflow:hidden;}
        .tbl-wrap{overflow-x:auto;max-height:62vh;}
        .eq-tbl{width:100%;border-collapse:collapse;font-size:12px;}
        .eq-tbl thead th{background:var(--thead-bg)!important;color:var(--tx-sec);font-weight:700;font-size:10.5px;text-transform:uppercase;letter-spacing:.05em;padding:10px 13px;white-space:nowrap;position:sticky;top:0;z-index:5;border-bottom:2px solid var(--border);text-align:center;}
        .eq-tbl tbody tr{border-bottom:1px solid var(--border);transition:background .12s;}
        .eq-tbl tbody tr:nth-child(odd){background:var(--stripe);}
        .eq-tbl tbody tr:hover{background:var(--row-hover)!important;}
        .eq-tbl tbody td{padding:8px 13px;color:var(--tx-pri);vertical-align:middle;text-align:center;}
        .eq-tbl td.tl{text-align:left;}
        .mono{font-family:var(--font-mono);font-size:11px;} .dim{color:var(--tx-muted);font-size:11px;}
        .ellip{max-width:140px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;}

        /* ── CAT BADGES ── */
        .cbadge{display:inline-flex;align-items:center;gap:4px;padding:3px 9px;border-radius:100px;font-size:11px;font-weight:700;white-space:nowrap;}
        .cb-eq{background:rgba(0,151,255,.12);color:#0097ff;} .cb-pc{background:rgba(139,92,246,.12);color:#8b5cf6;}
        .cb-rob{background:rgba(245,158,11,.12);color:#f59e0b;} .cb-isd{background:rgba(0,212,170,.12);color:var(--accent);}
        .cb-pr{background:rgba(239,68,68,.12);color:var(--danger);} .cb-oth{background:rgba(148,163,184,.12);color:var(--tx-sec);}

        /* ══ MODAL OVERLAY ══ */
        .mfg-modal{
            background:rgba(10,15,30,.62);backdrop-filter:blur(7px);-webkit-backdrop-filter:blur(7px);
            position:fixed;inset:0;z-index:-1;display:flex;align-items:center;justify-content:center;
            opacity:0;pointer-events:none;
            transition:opacity .2s ease;
        }
        .mfg-modal.open{opacity:1;z-index:9100;pointer-events:auto;}
        /* box always visible inside overlay — no opacity flicker */
        .mbox{
            background:var(--bg-surface);border:1px solid var(--border);border-radius:var(--r-lg);
            box-shadow:var(--sh-lg);width:96%;max-width:680px;max-height:90vh;overflow-y:auto;
            padding:22px 26px;
            transform:translateY(10px);transition:transform .2s ease;
        }
        .mfg-modal.open .mbox{transform:translateY(0);}
        .mbox-wide{max-width:980px;}

        /* ── MODAL HEADER ── */
        .mhdr{display:flex;align-items:center;justify-content:space-between;border-bottom:1px solid var(--border);padding-bottom:12px;margin-bottom:18px;}
        .mhdr-l{display:flex;align-items:center;gap:10px;}
        .mhdr-ic{width:34px;height:34px;border-radius:8px;display:flex;align-items:center;justify-content:center;font-size:15px;flex-shrink:0;}
        .ic-green{background:rgba(0,212,170,.12);color:var(--accent);}
        .ic-amber{background:rgba(245,158,11,.12);color:#f59e0b;}
        .ic-blue {background:rgba(0,151,255,.12);color:var(--accent-2);}
        .ic-gray {background:rgba(148,163,184,.12);color:var(--tx-sec);}
        .mhdr h4{margin:0;font-size:15px;font-weight:700;color:var(--tx-pri);}
        .mhdr .msub{font-size:11px;color:var(--tx-muted);margin-top:1px;}
        .mbtn-x{background:none;border:none;cursor:pointer;color:var(--tx-muted);font-size:18px;padding:2px 6px;border-radius:6px;transition:all .15s;line-height:1;}
        .mbtn-x:hover{color:var(--tx-pri);background:var(--bg-surface2);}
        .mftr{border-top:1px solid var(--border);padding-top:14px;margin-top:18px;display:flex;justify-content:flex-end;gap:8px;}

        /* ── FORM GRID ── */
        .fgrid{display:grid;grid-template-columns:1fr 1fr;gap:14px;}
        .fgrid .fcol2{grid-column:1/-1;}
        .fld label{display:block;font-size:10.5px;font-weight:700;color:var(--tx-muted);text-transform:uppercase;letter-spacing:.06em;margin-bottom:5px;}
        .fld label.req::after{content:" *";color:var(--danger);}
        .fld input,.fld select,.fld textarea{width:100%;padding:8px 11px;border:1px solid var(--border);border-radius:var(--r-sm);background:var(--bg-surface2);color:var(--tx-pri);font-size:13px;font-family:var(--font);outline:none;transition:border-color .18s,box-shadow .18s;}
        .fld input:focus,.fld select:focus,.fld textarea:focus{border-color:var(--accent);box-shadow:0 0 0 3px rgba(0,212,170,.10);}
        .fld select:disabled{opacity:.45;cursor:not-allowed;}
        .fld textarea{min-height:64px;resize:vertical;}
        [data-theme="dark"] .fld input,[data-theme="dark"] .fld select,[data-theme="dark"] .fld textarea{background:var(--bg-surface2);}
        [data-theme="dark"] .fld select option{background:#1a2235;}
        .fld .hint{font-size:10.5px;color:var(--tx-muted);margin-top:3px;}
        .fld .err{font-size:10.5px;color:var(--danger);margin-top:3px;display:none;}
        .fld .loading-opt{font-size:11px;color:var(--accent);margin-top:3px;display:none;}

        /* ── HISTORY TABLE ── */
        .hist-tbl{width:100%;font-size:11px;border-collapse:collapse;}
        .hist-tbl th{background:var(--bg-surface2);color:var(--tx-muted);font-size:10px;text-transform:uppercase;letter-spacing:.05em;padding:8px 10px;border-bottom:1px solid var(--border);position:sticky;top:0;white-space:nowrap;}
        .hist-tbl td{padding:7px 10px;border-bottom:1px solid var(--border);color:var(--tx-pri);vertical-align:top;}
        .hist-tbl tr:last-child td{border-bottom:none;}
        .hist-scroll{max-height:52vh;overflow-y:auto;border:1px solid var(--border);border-radius:var(--r-sm);}
        .hbadge{padding:2px 8px;border-radius:100px;font-size:10px;font-weight:700;}
        .hb-add{background:rgba(0,212,170,.12);color:var(--accent);}
        .hb-edit{background:rgba(0,151,255,.12);color:var(--accent-2);}
        .hb-delete{background:rgba(239,68,68,.12);color:var(--danger);}
        .hist-empty{text-align:center;padding:28px;color:var(--tx-muted);font-size:13px;}

        /* ── HISTORY FILTER BAR ── */
        .hist-filter-bar{display:flex;flex-direction:column;gap:8px;margin-bottom:10px;}
        .hist-filter-search{position:relative;display:flex;align-items:center;}
        .hist-filter-ico{position:absolute;left:10px;color:var(--tx-muted);font-size:13px;pointer-events:none;}
        .hist-filter-search input{width:100%;padding:8px 10px 8px 32px;font-size:12.5px;border:1px solid var(--border);border-radius:var(--r-sm);background:var(--bg-surface2);color:var(--tx-pri);outline:none;font-family:var(--font);transition:border-color .18s,box-shadow .18s;}
        .hist-filter-search input:focus{border-color:var(--accent);box-shadow:0 0 0 3px rgba(0,212,170,.1);}
        .hist-filter-dates{display:flex;align-items:center;gap:8px;flex-wrap:wrap;}
        .hist-date-lbl{font-size:11px;font-weight:700;color:var(--tx-muted);text-transform:uppercase;letter-spacing:.05em;white-space:nowrap;display:flex;align-items:center;gap:4px;}
        .hist-filter-dates input[type=date]{padding:6px 10px;font-size:12px;border:1px solid var(--border);border-radius:var(--r-sm);background:var(--bg-surface2);color:var(--tx-pri);outline:none;font-family:var(--font);transition:border-color .18s;flex:1;min-width:130px;}
        .hist-filter-dates input[type=date]:focus{border-color:var(--accent);box-shadow:0 0 0 3px rgba(0,212,170,.1);}
        [data-theme="dark"] .hist-filter-dates input[type=date]{background:var(--bg-surface2);color-scheme:dark;}
        .hist-date-clear{background:none;border:1px solid var(--border);color:var(--tx-muted);border-radius:var(--r-sm);padding:5px 9px;cursor:pointer;font-size:13px;transition:all .15s;}
        .hist-date-clear:hover{border-color:var(--danger);color:var(--danger);background:rgba(239,68,68,.08);}
        [data-theme="dark"] .hist-filter-search input,[data-theme="dark"] .hist-filter-dates input{background:var(--bg-surface2);}

        /* ── CATEGORIES LIST ── */
        .cat-list{display:flex;flex-direction:column;gap:6px;max-height:320px;overflow-y:auto;margin-bottom:14px;}
        .cat-item{display:flex;align-items:center;justify-content:space-between;background:var(--bg-surface2);border:1px solid var(--border);border-radius:var(--r-sm);padding:9px 13px;transition:border-color .15s;}
        .cat-item:hover{border-color:var(--border);} .cat-item-n{font-size:13px;font-weight:600;color:var(--tx-pri);display:flex;align-items:center;gap:8px;}
        .cat-del{background:none;border:none;color:var(--tx-muted);cursor:pointer;font-size:14px;padding:3px 7px;border-radius:5px;transition:all .15s;}
        .cat-del:hover{color:var(--danger);background:rgba(239,68,68,.1);}
        .add-cat-row{display:flex;gap:8px;align-items:center;}
        .add-cat-row input{flex:1;padding:8px 11px;font-size:13px;border:1px solid var(--border);border-radius:var(--r-sm);background:var(--bg-surface2);color:var(--tx-pri);outline:none;font-family:var(--font);transition:border-color .18s;}
        .add-cat-row input:focus{border-color:var(--accent);box-shadow:0 0 0 3px rgba(0,212,170,.1);}
        [data-theme="dark"] .add-cat-row input{background:var(--bg-surface2);}
        .cat-msg{font-size:12px;margin-top:8px;min-height:16px;transition:color .2s;}
        .cat-msg.ok{color:var(--accent);} .cat-msg.err{color:var(--danger);}

        /* ── EMPTY STATE ── */
        .empty-row td{padding:44px 20px!important;text-align:center;color:var(--tx-muted);}
        .empty-row i{font-size:30px;display:block;margin-bottom:8px;opacity:.3;}

        @media(max-width:768px){.fgrid{grid-template-columns:1fr;}.filter-row{flex-direction:column;}.fg,.fg.fg-xs,.fg.fg-sm{max-width:none;flex:1 1 100%;}}
    </style>
</head>
<body>
<form id="form1" runat="server">
    <asp:ScriptManager ID="ScriptManager1" runat="server" EnablePageMethods="true" />
    <iframe src="../../Controls/header.aspx" class="header-frame" id="headerFrame" style="display:none;"></iframe>

    <!-- ══ TOAST ══ -->
    <div class="toast-container">
        <div id="successToast" class="toast toast-success" role="alert" aria-live="assertive" aria-atomic="true">
            <div class="toast-header"><i class="fas fa-check-circle text-success me-2"></i><strong class="me-auto">Success</strong><button type="button" class="btn-close" data-bs-dismiss="toast"></button></div>
            <div class="toast-body" id="successMessage"></div>
        </div>
        <div id="errorToast" class="toast toast-error" role="alert" aria-live="assertive" aria-atomic="true">
            <div class="toast-header"><i class="fas fa-exclamation-circle text-danger me-2"></i><strong class="me-auto">Error</strong><button type="button" class="btn-close" data-bs-dismiss="toast"></button></div>
            <div class="toast-body" id="errorMessage"></div>
        </div>
    </div>

    <!-- ══ MODAL: ADD ══ -->
    <div class="mfg-modal" id="modalAdd">
        <div class="mbox" onclick="event.stopPropagation()">
            <div class="mhdr">
                <div class="mhdr-l">
                    <div class="mhdr-ic ic-green"><i class="bi bi-plus-circle-fill"></i></div>
                    <div><h4>Add Equipment</h4><div class="msub">Fill all required fields</div></div>
                </div>
                <button class="mbtn-x" type="button" onclick="M.closeAdd()"><i class="bi bi-x-lg"></i></button>
            </div>
            <div class="fgrid">
                <div class="fld">
                    <label class="req">Line</label>
                    <asp:DropDownList ID="ddlAddLine" runat="server" onchange="onLineChange('add')">
                        <asp:ListItem Value="">-- Select Line --</asp:ListItem>
                    </asp:DropDownList>
                </div>
                <div class="fld">
                    <label class="req">Station</label>
                    <asp:DropDownList ID="ddlAddStation" runat="server" Enabled="false">
                        <asp:ListItem Value="">-- Select Station --</asp:ListItem>
                    </asp:DropDownList>
                    <div class="hint" id="hintAddSt">Select a line first</div>
                    <div class="loading-opt" id="loadAddSt"><i class="bi bi-arrow-repeat"></i> Loading stations...</div>
                </div>
                <div class="fld">
                    <label class="req">Category</label>
                    <asp:DropDownList ID="ddlAddCategory" runat="server">
                        <asp:ListItem Value="">-- Select --</asp:ListItem>
                    </asp:DropDownList>
                </div>
                <div class="fld">
                    <label class="req">Name</label>
                    <asp:TextBox ID="txtAddName" runat="server" placeholder="Equipment name" />
                </div>
                <div class="fld"><label>Brand</label><asp:TextBox ID="txtAddBrand" runat="server" placeholder="e.g. Omron" /></div>
                <div class="fld"><label>Model</label><asp:TextBox ID="txtAddModel" runat="server" placeholder="e.g. R88M-1M750" /></div>
                <div class="fld"><label>Asset No.</label><asp:TextBox ID="txtAddAssetNo" runat="server" placeholder="e.g. AST-001" /></div>
                <div class="fld"><label>Amount</label><asp:TextBox ID="txtAddAmount" runat="server" TextMode="Number" placeholder="1" /></div>
                <div class="fld"><label>Remark</label><asp:TextBox ID="txtAddRemark" runat="server" placeholder="e.g. Active / Standby" /></div>
                <div class="fld fcol2"><label>Note</label><asp:TextBox ID="txtAddNote" runat="server" TextMode="MultiLine" placeholder="Additional notes..." /></div>
            </div>
            <div class="mftr">
                <button type="button" class="btn btn-secondary" onclick="M.closeAdd()"><i class="bi bi-x"></i> Cancel</button>
                <asp:Button ID="btnAdd" runat="server" Text="Add Equipment" CssClass="btn btn-success" OnClick="btnAdd_Click" UseSubmitBehavior="false" />
            </div>

        </div>
    </div>

    <!-- ══ MODAL: EDIT ══ -->
    <div class="mfg-modal" id="modalEdit">
        <div class="mbox" onclick="event.stopPropagation()">
            <div class="mhdr">
                <div class="mhdr-l">
                    <div class="mhdr-ic ic-amber"><i class="bi bi-pencil-fill"></i></div>
                    <div><h4>Edit Equipment</h4><div class="msub" id="editSub">Editing record</div></div>
                </div>
                <button class="mbtn-x" type="button" onclick="M.closeEdit()"><i class="bi bi-x-lg"></i></button>
            </div>
            <div class="fgrid">
                <div class="fld">
                    <label class="req">Line</label>
                    <asp:DropDownList ID="ddlEditLine" runat="server" onchange="onLineChange('edit')">
                        <asp:ListItem Value="">-- Select Line --</asp:ListItem>
                    </asp:DropDownList>
                </div>
                <div class="fld">
                    <label class="req">Station</label>
                    <asp:DropDownList ID="ddlEditStation" runat="server">
                        <asp:ListItem Value="">-- Select Station --</asp:ListItem>
                    </asp:DropDownList>
                    <div class="loading-opt" id="loadEditSt"><i class="bi bi-arrow-repeat"></i> Loading stations...</div>
                </div>
                <div class="fld">
                    <label class="req">Category</label>
                    <asp:DropDownList ID="ddlEditCategory" runat="server">
                        <asp:ListItem Value="">-- Select --</asp:ListItem>
                    </asp:DropDownList>
                </div>
                <div class="fld"><label class="req">Name</label><asp:TextBox ID="txtEditName" runat="server" placeholder="Equipment name" /></div>
                <div class="fld"><label>Brand</label><asp:TextBox ID="txtEditBrand" runat="server" placeholder="e.g. Omron" /></div>
                <div class="fld"><label>Model</label><asp:TextBox ID="txtEditModel" runat="server" placeholder="e.g. R88M-1M750" /></div>
                <div class="fld"><label>Asset No.</label><asp:TextBox ID="txtEditAssetNo" runat="server" placeholder="e.g. AST-001" /></div>
                <div class="fld"><label>Amount</label><asp:TextBox ID="txtEditAmount" runat="server" TextMode="Number" placeholder="1" /></div>
                <div class="fld"><label>Remark</label><asp:TextBox ID="txtEditRemark" runat="server" placeholder="e.g. Active / Standby" /></div>
                <div class="fld fcol2"><label>Note</label><asp:TextBox ID="txtEditNote" runat="server" TextMode="MultiLine" placeholder="Additional notes..." /></div>
            </div>
            <asp:HiddenField ID="hfEditId" runat="server" Value="" />
            <div class="mftr">
                <button type="button" class="btn btn-secondary" onclick="M.closeEdit()"><i class="bi bi-x"></i> Cancel</button>
                <asp:Button ID="btnEdit" runat="server" Text="Save Changes" CssClass="btn btn-warning" OnClick="btnEdit_Click" />
            </div>
        </div>
    </div>

    <!-- ══ MODAL: HISTORY — pure client-side, loaded via PageMethod ══ -->
    <div class="mfg-modal" id="modalHistory">
        <div class="mbox mbox-wide" onclick="event.stopPropagation()">
            <div class="mhdr">
                <div class="mhdr-l">
                    <div class="mhdr-ic ic-gray"><i class="bi bi-clock-history"></i></div>
                    <div><h4>Change Log</h4><div class="msub" id="histSub">Loading...</div></div>
                </div>
                <button class="mbtn-x" type="button" onclick="M.close('modalHistory')"><i class="bi bi-x-lg"></i></button>
            </div>
            <!-- Filter bar: keyword + date range -->
            <div class="hist-filter-bar">
                <div class="hist-filter-search">
                    <i class="bi bi-search hist-filter-ico"></i>
                    <input type="text" id="histSearchInput" placeholder="Filter by user, field, value..." oninput="histFilter()" />
                </div>
                <div class="hist-filter-dates">
                    <span class="hist-date-lbl"><i class="bi bi-calendar3"></i> From</span>
                    <input type="date" id="histDateFrom" onchange="histFilter()" />
                    <span class="hist-date-lbl">To</span>
                    <input type="date" id="histDateTo" onchange="histFilter()" />
                    <button type="button" class="hist-date-clear" onclick="clearHistFilter()" title="Clear filters">
                        <i class="bi bi-x-circle"></i>
                    </button>
                </div>
            </div>
            <div class="hist-scroll" id="histScroll">
                <table class="hist-tbl" id="histTable">
                    <thead>
                        <tr>
                            <th>Date/Time</th><th>User</th><th>Action</th>
                            <th>Equipment</th><th>Field</th><th>Old Value</th><th>New Value</th>
                        </tr>
                    </thead>
                    <tbody id="histBody">
                        <tr><td colspan="7" class="hist-empty"><i class="bi bi-hourglass-split"></i> Loading history...</td></tr>
                    </tbody>
                </table>
            </div>
            <div class="mftr">
                <button type="button" class="btn btn-export btn-sm" onclick="exportHistory()">
                    <i class="bi bi-file-earmark-excel"></i> Export Excel
                </button>
                <button type="button" class="btn btn-secondary" onclick="M.close('modalHistory')">Close</button>
            </div>
        </div>
    </div>

    <!-- ══ MODAL: CATEGORIES — pure client-side ══ -->
    <div class="mfg-modal" id="modalCat">
        <div class="mbox" onclick="event.stopPropagation()" style="max-width:460px;">
            <div class="mhdr">
                <div class="mhdr-l">
                    <div class="mhdr-ic ic-blue"><i class="bi bi-tag-fill"></i></div>
                    <div><h4>Manage Categories</h4><div class="msub">Add or remove equipment categories</div></div>
                </div>
                <button class="mbtn-x" type="button" onclick="M.close('modalCat')"><i class="bi bi-x-lg"></i></button>
            </div>
            <div class="cat-list" id="catList">
                <div style="text-align:center;padding:20px;color:var(--tx-muted);font-size:13px;">
                    <i class="bi bi-hourglass-split"></i> Loading...
                </div>
            </div>
            <div class="add-cat-row">
                <input type="text" id="newCatInput" placeholder="New category name..." maxlength="100"
                    onkeydown="if(event.key==='Enter'){event.preventDefault();addCat();}" />
                <button type="button" class="btn btn-success btn-sm" onclick="addCat()">
                    <i class="bi bi-plus"></i> Add
                </button>
            </div>
            <div class="cat-msg" id="catMsg"></div>
            <div class="mftr">
                <button type="button" class="btn btn-secondary" onclick="M.close('modalCat')">Close</button>
            </div>
        </div>
    </div>

    <!-- ══ MAIN ══ -->
    <div class="content-wrapper">
        <div class="container-fluid">

            <!-- Hero -->
            <div class="ls-hero">
                <div class="ls-hero-left">
                    <div class="ls-hero-tag">Manufacturing · Equipment</div>
                    <div class="ls-hero-title">
                        Equipment <span>List</span>
                    </div>
                    <div id="eqHeroTime">Ready</div>
                </div>

                <div class="breadcrumb-actions">
                    <asp:Button ID="btnOpenAdd" runat="server" Text="+ Add Equipment"
                        CssClass="btn btn-success" OnClick="btnOpenAdd_Click" />
                    <button type="button" class="btn btn-primary" onclick="M.openHistory()">
                        <i class="bi bi-clock-history"></i> Change Log
                    </button>
                    <button type="button" class="btn btn-primary" onclick="M.openCat()">
                        <i class="bi bi-tag"></i> Categories
                    </button>
                    <button type="button" class="btn btn-export btn-sm" onclick="exportTable()">
                        <i class="bi bi-file-earmark-excel"></i> Export
                    </button>
                </div>
            </div>

            <!-- Summary -->
            <asp:UpdatePanel ID="upSummary" runat="server" UpdateMode="Conditional">
                <ContentTemplate>
                    <div class="chips-row">
                        <div class="chip chip-acc">
                            <span>Total</span>
                            <span class="chip-val"><asp:Literal ID="litTotal" runat="server" Text="0" /></span>
                        </div>
                        <asp:Repeater ID="rptChips" runat="server">
                            <ItemTemplate>
                                <div class="chip">
                                    <%# CatBadgeSmall(Eval("category").ToString()) %>
                                    <span><%# HtmlEnc(Eval("category")) %></span>
                                    <span class="chip-val"><%# Eval("cnt") %></span>
                                </div>
                            </ItemTemplate>
                        </asp:Repeater>
                    </div>
                </ContentTemplate>
            </asp:UpdatePanel>

            <!-- Filter -->
            <div class="filter-card">
                <asp:UpdatePanel ID="upFilter" runat="server" UpdateMode="Conditional">
                    <ContentTemplate>
                        <div class="filter-row">
                            <div class="fg">
                                <span class="flabel">Search</span>
                                <asp:TextBox ID="txtSearch" runat="server" CssClass="fctrl"
                                    placeholder="Name, Brand, Model, Asset No..."
                                    onkeydown="if(event.key==='Enter'){event.preventDefault();document.getElementById('btnSearch').click();}" />
                            </div>
                            <div class="fg fg-sm">
                                <span class="flabel">Line</span>
                                <asp:DropDownList ID="ddlFltLine" runat="server" CssClass="fctrl"
                                    AutoPostBack="true" OnSelectedIndexChanged="ddlFltLine_Changed">
                                    <asp:ListItem Value="">All Lines</asp:ListItem>
                                </asp:DropDownList>
                            </div>
                            <div class="fg fg-sm">
                                <span class="flabel">Station</span>
                                <asp:DropDownList ID="ddlFltStation" runat="server" CssClass="fctrl">
                                    <asp:ListItem Value="">All Stations</asp:ListItem>
                                </asp:DropDownList>
                            </div>
                            <div class="fg fg-auto" style="align-self:flex-end;display:flex;gap:6px;">
                                <asp:Button ID="btnSearch" runat="server" Text="Search"
                                    CssClass="btn btn-primary btn-sm" OnClick="ApplyFilter" />
                                <asp:Button ID="btnClear" runat="server" Text="Clear"
                                    CssClass="btn btn-secondary btn-sm" OnClick="ClearFilter"
                                    CausesValidation="false" />
                            </div>
                        </div>
                    </ContentTemplate>
                </asp:UpdatePanel>
            </div>

            <!-- Grid UpdatePanel -->
            <asp:UpdatePanel ID="upGrid" runat="server" UpdateMode="Conditional">
                <ContentTemplate>

                    <!-- Dynamic Category Tabs -->
                    <asp:PlaceHolder ID="phTabs" runat="server" />

                    <div class="tbl-card">
                        <div class="tbl-wrap">
                            <table class="eq-tbl" id="eqTable">
                                <thead>
                                    <tr>
                                        <th>#</th><th>Line</th><th>Station</th><th>Category</th>
                                        <th class="tl">Name</th><th>Brand</th><th>Model</th>
                                        <th>Asset No.</th><th>Qty</th><th>Remark</th><th>Note</th><th>Actions</th>
                                    </tr>
                                </thead>
                                <tbody id="eqBody">
                                    <asp:Repeater ID="rptEquip" runat="server" OnItemCommand="rptEquip_Command">
                                        <ItemTemplate>
                                            <tr data-cat='<%# HtmlAttr(Eval("category")) %>'>
                                                <td class="dim"><%# Container.ItemIndex + 1 %></td>
                                                <td style="font-weight:600;"><%# HtmlEnc(Eval("line")) %></td>
                                                <td><%# HtmlEnc(Eval("station")) %></td>
                                                <td><%# CatBadge(Eval("category").ToString()) %></td>
                                                <td class="tl" style="font-weight:500;" title='<%# HtmlAttr(Eval("name")) %>'><%# HtmlEnc(Eval("name")) %></td>
                                                <td><%# HtmlEnc(Eval("brand")) %></td>
                                                <td class="mono ellip" title='<%# HtmlAttr(Eval("model")) %>'><%# HtmlEnc(Eval("model")) %></td>
                                                <td class="mono"><%# HtmlEnc(Eval("asset_no")) %></td>
                                                <td style="font-weight:700;color:var(--accent);"><%# Eval("amount") %></td>
                                                <td><%# HtmlEnc(Eval("remark")) %></td>
                                                <td class="dim ellip" title='<%# HtmlAttr(Eval("note")) %>'><%# HtmlEnc(Eval("note")) %></td>
                                                <td>
                                                    <div class="action-buttons">
                                                        <asp:LinkButton ID="lbEdit" runat="server" CommandName="EDIT"
                                                            CommandArgument='<%# Eval("equip_id") %>'
                                                            CssClass="btn btn-warning btn-sm" title="Edit">
                                                            <i class="bi bi-pencil"></i>
                                                        </asp:LinkButton>
                                                        <asp:LinkButton ID="lbDel" runat="server" CommandName="DELETE"
                                                            CommandArgument='<%# Eval("equip_id") %>'
                                                            CssClass="btn btn-danger btn-sm" title="Delete"
                                                            OnClientClick="return confirm('Delete this equipment record?');">
                                                            <i class="bi bi-trash"></i>
                                                        </asp:LinkButton>
                                                    </div>
                                                </td>
                                            </tr>
                                        </ItemTemplate>
                                        <FooterTemplate>
                                            <asp:PlaceHolder ID="phEmpty" runat="server">
                                                <asp:Literal ID="litEmpty" runat="server" />
                                            </asp:PlaceHolder>
                                        </FooterTemplate>
                                    </asp:Repeater>
                                </tbody>
                            </table>
                        </div>
                    </div>

                    <!-- Server state -->
                    <asp:HiddenField ID="hfModalTarget" runat="server" Value="" />
                    <asp:HiddenField ID="hfToast"       runat="server" Value="" />
                    <asp:HiddenField ID="hfToastMsg"    runat="server" Value="" />
                    <asp:HiddenField ID="hfActiveTab"   runat="server" Value="All" />
                    <asp:HiddenField ID="hfEditName"    runat="server" Value="" />

                </ContentTemplate>
                <Triggers>
                    <asp:AsyncPostBackTrigger ControlID="btnOpenAdd" EventName="Click" />
                    
                    <asp:AsyncPostBackTrigger ControlID="btnEdit"    EventName="Click" />
                    <asp:AsyncPostBackTrigger ControlID="btnSearch"  EventName="Click" />
                    <asp:AsyncPostBackTrigger ControlID="btnClear"   EventName="Click" />
                    <asp:AsyncPostBackTrigger ControlID="ddlFltLine" EventName="SelectedIndexChanged" />
                </Triggers>
                
                <Triggers>
                    <asp:PostBackTrigger ControlID="btnAdd" />
                </Triggers>

            </asp:UpdatePanel>

        </div>
    </div>
</form>

<script src="../../Assets/js/bootstrap.bundle.min.js"></script>
<script>
    /* ════════════════════════════════════════
       THEME
    ════════════════════════════════════════ */
    var THEME_KEY = 'mfg-theme';
    function applyTheme(t) {
        var h = document.documentElement;
        h.setAttribute('data-theme', t);
        h.style.background = t === 'dark' ? '#0a0f1e' : '#f0f4f8';
        h.style.colorScheme = t === 'dark' ? 'dark' : 'light';
        localStorage.setItem(THEME_KEY, t);
    }
    try { var _bc = new BroadcastChannel('mfg-theme-channel'); _bc.onmessage = function (e) { if (e.data && e.data.theme) applyTheme(e.data.theme); }; } catch (e) { }
    window.addEventListener('message', function (e) { if (e.data && e.data.type === 'themeChange') applyTheme(e.data.theme); });

    window.addEventListener('message', function (e) {

        if (e.data && e.data.type === 'setUserInfo') {

            var el = document.getElementById('eqHeroTime');

            if (el) {
                el.setAttribute('data-user', e.data.user);
                el.setAttribute('data-role', e.data.role);
            }
        }

    });
    function tickHero() {

        var el = document.getElementById('eqHeroTime');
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

    window.addEventListener('storage', function (e) { if (e.key === THEME_KEY && e.newValue) applyTheme(e.newValue); });

    /* ════════════════════════════════════════
       MODAL MANAGER  (M namespace)
    ════════════════════════════════════════ */
    var M = (function () {

        function open(id) {
            var el = document.getElementById(id);
            if (el) el.classList.add('open');
        }

        function close(id) {
            var el = document.getElementById(id);
            if (el) el.classList.remove('open');
        }

        // ── Close Add + reset all Add form fields ──
        function closeAdd() {
            close('modalAdd');
            // Reset line DDL
            var lineDdl = document.getElementById('ddlAddLine');
            if (lineDdl) lineDdl.value = '';
            // Reset & disable station DDL — IMPORTANT: reset to only blank option
            // so no invalid postback value is submitted
            var stDdl = document.getElementById('ddlAddStation');
            if (stDdl) {
                stDdl.innerHTML = '<option value="">-- Select Station --</option>';
                //stDdl.disabled = true;
                stDdl.value = '';
            }
            // Reset hint
            var hint = document.getElementById('hintAddSt');
            if (hint) hint.style.display = 'block';
            // Reset category
            var catDdl = document.getElementById('ddlAddCategory');
            if (catDdl) catDdl.value = '';
            // Reset text fields
            var txtIds = ['txtAddName', 'txtAddBrand', 'txtAddModel', 'txtAddAssetNo',
                'txtAddAmount', 'txtAddRemark', 'txtAddNote'];
            txtIds.forEach(function (id) {
                var el = document.getElementById(id);
                if (el) el.value = '';
            });
        }

        // ── Close Edit + reset all Edit form fields ──
        function closeEdit() {
            close('modalEdit');
            // Reset line DDL
            var lineDdl = document.getElementById('ddlEditLine');
            if (lineDdl) lineDdl.value = '';
            // Reset & disable station DDL — clear client-added options
            var stDdl = document.getElementById('ddlEditStation');
            if (stDdl) {
                stDdl.innerHTML = '<option value="">-- Select Station --</option>';
                stDdl.disabled = false;
                stDdl.value = '';
            }
            // Reset category
            var catDdl = document.getElementById('ddlEditCategory');
            if (catDdl) catDdl.value = '';
            // Reset text fields
            var txtIds = ['txtEditName', 'txtEditBrand', 'txtEditModel', 'txtEditAssetNo',
                'txtEditAmount', 'txtEditRemark', 'txtEditNote'];
            txtIds.forEach(function (id) {
                var el = document.getElementById(id);
                if (el) el.value = '';
            });
            // Clear edit ID
            var hfId = document.getElementById('hfEditId');
            if (hfId) hfId.value = '';
            var sub = document.getElementById('editSub');
            if (sub) sub.textContent = 'Editing record';
        }

        function openHistory() {
            open('modalHistory');
            loadHistoryData();
        }

        function openCat() {
            open('modalCat');
            loadCatData();
        }

        return {
            open: open, close: close, closeAdd: closeAdd, closeEdit: closeEdit,
            openHistory: openHistory, openCat: openCat
        };
    })();

    // 🔥 Pastikan dropdown tidak disabled saat submit
    document.addEventListener('submit', function () {
        var add = document.getElementById('ddlAddStation');
        var edit = document.getElementById('ddlEditStation');

        if (add) add.disabled = false;
        if (edit) edit.disabled = false;
    });

    // ESC closes topmost open modal with proper reset
    document.addEventListener('keydown', function (e) {
        if (e.key !== 'Escape') return;
        var opens = document.querySelectorAll('.mfg-modal.open');
        if (!opens.length) return;
        var id = opens[opens.length - 1].id;
        if (id === 'modalAdd') M.closeAdd();
        else if (id === 'modalEdit') M.closeEdit();
        else M.close(id);
    });
    // Backdrop click with proper reset
    document.addEventListener('click', function (e) {
        if (!e.target.classList || !e.target.classList.contains('mfg-modal') || !e.target.classList.contains('open')) return;
        var id = e.target.id;
        if (id === 'modalAdd') M.closeAdd();
        else if (id === 'modalEdit') M.closeEdit();
        else M.close(id);
    });

    /* ════════════════════════════════════════
       AFTER UPDATEPANEL
       CRITICAL: never re-open history/cat here.
       Only open Add/Edit based on hfModalTarget.
    ════════════════════════════════════════ */
    function afterUpdate() {
        applyTheme(localStorage.getItem(THEME_KEY) || 'light');

        // Toast
        var hT = document.getElementById('hfToast');
        var hM = document.getElementById('hfToastMsg');
        if (hT && hT.value && hM && hM.value) {
            showToast(hT.value, hM.value);
            hT.value = ''; hM.value = '';
        }

        // Modal: open only Add or Edit (never History or Cat)
        var hTarget = document.getElementById('hfModalTarget');
        if (hTarget && hTarget.value) {
            var target = hTarget.value;
            hTarget.value = '';  // clear immediately
            if (target === 'modalAdd' || target === 'modalEdit') {
                M.open(target);
            }
        }

        // Edit subtitle
        var hName = document.getElementById('hfEditName');
        var sub = document.getElementById('editSub');
        if (hName && sub && hName.value) sub.textContent = 'Editing: ' + hName.value;

        // Tab restore
        var hTab = document.getElementById('hfActiveTab');
        if (hTab && hTab.value) {
            _activeTab = hTab.value;
            document.querySelectorAll('.cat-tab').forEach(function (b) {
                b.classList.toggle('active', b.getAttribute('data-cat') === _activeTab);
            });
        }
        filterTab();
    }

    document.addEventListener('DOMContentLoaded', function () {
        if (typeof Sys !== 'undefined')
            Sys.WebForms.PageRequestManager.getInstance().add_endRequest(afterUpdate);
        afterUpdate();
    });

    /* ════════════════════════════════════════
       STATION DDL — via PageMethod (AJAX, zero postback)
       Always resets to single blank option first so no
       client-populated value survives to confuse event validation.
    ════════════════════════════════════════ */
    function onLineChange(mode) {
        var prefix = mode === 'edit' ? 'Edit' : 'Add';
        var lineDdl = document.getElementById('ddl' + prefix + 'Line');
        var stDdl = document.getElementById('ddl' + prefix + 'Station');
        var hintEl = mode === 'add' ? document.getElementById('hintAddSt') : null;
        var loadEl = document.getElementById('load' + prefix + 'St');

        var line = lineDdl ? lineDdl.value : '';

        // Always reset station to single blank option first
        if (stDdl) {
            stDdl.innerHTML = '<option value="">-- Select Station --</option>';
            stDdl.value = '';
            //stDdl.disabled = true;
        }
        if (hintEl) hintEl.style.display = line ? 'none' : 'block';
        if (!line) return;

        if (loadEl) loadEl.style.display = 'block';

        PageMethods.GetStations(line, function (result) {
            if (loadEl) loadEl.style.display = 'none';
            if (!stDdl || !result) return;
            result.forEach(function (st) {
                var opt = document.createElement('option');
                opt.value = st;
                opt.textContent = st;
                stDdl.appendChild(opt);
            });
            stDdl.disabled = false;
        }, function (err) {
            if (loadEl) loadEl.style.display = 'none';
            showToast('error', 'Failed to load stations. Check network or server.');
            console.error('GetStations error:', err);
        });
    }

    /* ════════════════════════════════════════
       CATEGORY TABS
    ════════════════════════════════════════ */
    var _activeTab = 'All';
    function switchTab(cat, btn) {
        _activeTab = cat;
        document.querySelectorAll('.cat-tab').forEach(function (b) { b.classList.remove('active'); });
        if (btn) btn.classList.add('active');
        var hf = document.getElementById('hfActiveTab');
        if (hf) hf.value = cat;
        filterTab();
    }
    function filterTab() {
        var rows = document.querySelectorAll('#eqBody tr[data-cat]');
        var vis = 0;
        rows.forEach(function (r) {
            var show = (_activeTab === 'All' || r.getAttribute('data-cat') === _activeTab);
            r.style.display = show ? '' : 'none';
            if (show) vis++;
        });
        updateTabCounts();
    }
    function updateTabCounts() {
        var counts = {};
        var total = 0;
        document.querySelectorAll('#eqBody tr[data-cat]').forEach(function (r) {
            var c = r.getAttribute('data-cat') || '';
            counts[c] = (counts[c] || 0) + 1;
            total++;
        });
        var elAll = document.getElementById('tc-All');
        if (elAll) elAll.textContent = total;
        Object.keys(counts).forEach(function (c) {
            var el = document.getElementById('tc-' + c.replace(/\s+/g, '_'));
            if (el) el.textContent = counts[c];
        });
    }

    /* ════════════════════════════════════════
       HISTORY — PageMethod only, no postback
    ════════════════════════════════════════ */
    var _histData = [];
    function loadHistoryData() {
        document.getElementById('histBody').innerHTML =
            '<tr><td colspan="7" class="hist-empty"><i class="bi bi-hourglass-split"></i> Loading...</td></tr>';
        document.getElementById('histSub').textContent = 'Loading...';

        PageMethods.GetHistory(function (data) {
            _histData = data || [];
            var sub = document.getElementById('histSub');
            if (sub) sub.textContent = _histData.length + ' record(s)';
            renderHistory(_histData);
        }, function (err) {
            document.getElementById('histBody').innerHTML =
                '<tr><td colspan="7" class="hist-empty" style="color:var(--danger);">Error loading history.</td></tr>';
            console.error('GetHistory error:', err);
        });
    }

    function renderHistory(rows) {
        var tb = document.getElementById('histBody');
        if (!rows || rows.length === 0) {
            tb.innerHTML = '<tr><td colspan="7" class="hist-empty"><i class="bi bi-inbox"></i> No change history found.</td></tr>';
            return;
        }
        var html = '';
        rows.forEach(function (r) {
            var actCls = r.action === 'ADD' ? 'hb-add' : r.action === 'DELETE' ? 'hb-delete' : 'hb-edit';
            var dt = r.dt ? formatDt(r.dt) : '';
            html += '<tr>'
                + '<td class="mono" style="white-space:nowrap;">' + esc(dt) + '</td>'
                + '<td>' + esc(r.user) + '</td>'
                + '<td><span class="hbadge ' + actCls + '">' + esc(r.action) + '</span></td>'
                + '<td style="font-weight:600;max-width:130px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;" title="' + esc(r.equip) + '">' + esc(r.equip) + '</td>'
                + '<td style="font-weight:600;">' + esc(r.field) + '</td>'
                + '<td style="color:var(--danger);max-width:120px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;" title="' + esc(r.oldVal) + '">' + esc(r.oldVal) + '</td>'
                + '<td style="color:var(--accent);max-width:120px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;" title="' + esc(r.newVal) + '">' + esc(r.newVal) + '</td>'
                + '</tr>';
        });
        tb.innerHTML = html;
    }

    function histFilter() {
        var kw = (document.getElementById('histSearchInput').value || '').toLowerCase();
        var dateFrom = document.getElementById('histDateFrom').value;  // "2026-03-02"
        var dateTo = document.getElementById('histDateTo').value;    // "2026-03-18"

        var filtered = _histData.filter(function (r) {
            // 1. Keyword filter
            if (kw && !(r.user + r.equip + r.field + r.oldVal + r.newVal + r.action).toLowerCase().includes(kw))
                return false;
            // 2. Date range — string prefix comparison (YYYY-MM-DD), no timezone issues
            if (dateFrom || dateTo) {
                var rowDate = (r.dt || '').toString().substring(0, 10); // "2026-03-31"
                if (!rowDate || rowDate.length < 10) return true;
                if (dateFrom && rowDate < dateFrom) return false;
                if (dateTo && rowDate > dateTo) return false;
            }
            return true;
        });
        renderHistory(filtered);
        var sub = document.getElementById('histSub');
        if (sub) sub.textContent = filtered.length + ' / ' + _histData.length + ' record(s)';
    }

    /* ════════════════════════════════════════
       CATEGORIES — PageMethod only
    ════════════════════════════════════════ */
    var _catIcons = {
        'Equipment': 'bi-tools', 'PC': 'bi-pc-display', 'Robot Solder': 'bi-robot',
        'ISD': 'bi-camera', 'Printer': 'bi-printer'
    };
    var _catCss = {
        'Equipment': 'cb-eq', 'PC': 'cb-pc', 'Robot Solder': 'cb-rob', 'ISD': 'cb-isd',
        'Printer': 'cb-pr'
    };

    function loadCatData() {
        document.getElementById('catList').innerHTML =
            '<div style="text-align:center;padding:20px;color:var(--tx-muted);"><i class="bi bi-hourglass-split"></i> Loading...</div>';
        PageMethods.GetCategories(function (cats) {
            renderCatList(cats);
            // Also refresh DDLs in Add/Edit modals
            refreshCatDDLs(cats);
        }, function (err) {
            document.getElementById('catList').innerHTML =
                '<div style="color:var(--danger);padding:12px;">Error loading categories.</div>';
        });
    }

    function renderCatList(cats) {
        var el = document.getElementById('catList');
        if (!cats || cats.length === 0) {
            el.innerHTML = '<div style="color:var(--tx-muted);text-align:center;padding:20px;">No categories yet.</div>';
            return;
        }
        var html = '';
        cats.forEach(function (c) {
            var ico = _catIcons[c] || 'bi-box';
            var css = _catCss[c] || 'cb-oth';
            html += '<div class="cat-item">'
                + '<span class="cat-item-n">'
                + '<span class="cbadge ' + css + '" style="padding:2px 6px;font-size:10px;"><i class="bi ' + ico + '"></i></span>'
                + esc(c)
                + '</span>'
                + '<button type="button" class="cat-del" onclick="delCat(' + JSON.stringify(c) + ')" title="Delete">'
                + '<i class="bi bi-trash"></i>'
                + '</button></div>';
        });
        el.innerHTML = html;
    }

    function refreshCatDDLs(cats) {
        ['ddlAddCategory', 'ddlEditCategory'].forEach(function (id) {
            var ddl = document.getElementById(id);
            if (!ddl) return;
            var saved = ddl.value;
            // Rebuild options
            ddl.innerHTML = '<option value="">-- Select --</option>';
            cats.forEach(function (c) {
                var opt = document.createElement('option');
                opt.value = c; opt.textContent = c;
                ddl.appendChild(opt);
            });
            if (saved && ddl.querySelector('option[value="' + saved + '"]')) ddl.value = saved;
        });
    }

    function addCat() {
        var inp = document.getElementById('newCatInput');
        var msg = document.getElementById('catMsg');
        var name = (inp.value || '').trim();
        if (!name) { showCatMsg('err', 'Enter a category name.'); return; }
        inp.disabled = true;
        PageMethods.AddCategory(name, function (res) {
            inp.disabled = false; inp.value = '';
            if (res.startsWith('OK:')) {
                showCatMsg('ok', 'Category "' + name + '" added.');
                loadCatData();
            } else {
                showCatMsg('err', res.replace('ERR:', ''));
            }
        }, function () { inp.disabled = false; showCatMsg('err', 'Error adding category.'); });
    }

    function delCat(name) {
        if (!confirm('Delete category "' + name + '"?')) return;
        PageMethods.DeleteCategory(name, function (res) {
            if (res.startsWith('OK:')) {
                showCatMsg('ok', 'Category "' + name + '" deleted.');
                loadCatData();
            } else {
                showCatMsg('err', res.replace('ERR:', ''));
            }
        }, function () { showCatMsg('err', 'Error deleting category.'); });
    }

    function showCatMsg(type, text) {
        var el = document.getElementById('catMsg');
        if (!el) return;
        el.textContent = text;
        el.className = 'cat-msg ' + type;
        clearTimeout(el._timer);
        el._timer = setTimeout(function () { el.textContent = ''; el.className = 'cat-msg'; }, 4000);
    }

    /* ════════════════════════════════════════
       TOAST
    ════════════════════════════════════════ */
    function showToast(type, msg) {
        var el = document.getElementById(type === 'success' ? 'successToast' : 'errorToast');
        var mg = document.getElementById(type === 'success' ? 'successMessage' : 'errorMessage');
        if (!el || !mg) return;
        mg.textContent = msg;
        if (typeof bootstrap !== 'undefined') new bootstrap.Toast(el, { autohide: true, delay: 3500 }).show();
    }
    window.showToast = showToast;

    /* ════════════════════════════════════════
       EXPORT EXCEL
    ════════════════════════════════════════ */
    function exportTable() {
        if (typeof XLSX === 'undefined') { showToast('error', 'XLSX not loaded.'); return; }
        var tbl = document.getElementById('eqTable');
        if (!tbl) return;
        var clone = tbl.cloneNode(true);
        clone.querySelectorAll('tr[data-cat]').forEach(function (r) {
            if (_activeTab !== 'All' && r.getAttribute('data-cat') !== _activeTab) r.remove();
        });
        clone.querySelectorAll('tr').forEach(function (tr) {
            var last = tr.querySelector('th:last-child,td:last-child'); if (last) last.remove();
        });
        var wb = XLSX.utils.book_new();
        var ws = XLSX.utils.table_to_sheet(clone);
        ws['!cols'] = [4, 12, 12, 14, 22, 14, 18, 14, 6, 14, 22].map(function (w) { return { wch: w }; });
        XLSX.utils.book_append_sheet(wb, ws, _activeTab === 'All' ? 'Equipment' : _activeTab);
        XLSX.writeFile(wb, 'EquipmentList_' + _activeTab + '_' + new Date().toISOString().slice(0, 10) + '.xlsx');
    }

    function clearHistFilter() {
        document.getElementById('histSearchInput').value = '';
        document.getElementById('histDateFrom').value = '';
        document.getElementById('histDateTo').value = '';
        renderHistory(_histData);
        var sub = document.getElementById('histSub');
        if (sub) sub.textContent = _histData.length + ' record(s)';
    }

    function exportHistory() {
        if (typeof XLSX === 'undefined') return;
        if (!_histData || !_histData.length) { showToast('error', 'No history data loaded.'); return; }
        var tbl = document.getElementById('histTable');
        if (!tbl) return;
        var wb = XLSX.utils.book_new();
        var ws = XLSX.utils.table_to_sheet(tbl);
        XLSX.utils.book_append_sheet(wb, ws, 'ChangeLog');
        XLSX.writeFile(wb, 'ChangeLog_' + new Date().toISOString().slice(0, 10) + '.xlsx');
    }

    /* ════════════════════════════════════════
       UTILS
    ════════════════════════════════════════ */
    function formatDt(s) {
        if (!s) return '';
        // Fix: replace space with T for ISO 8601 compatibility (Safari/Firefox)
        var fixed = s.toString().replace(' ', 'T');
        var d = new Date(fixed);
        if (isNaN(d.getTime())) return s; // fallback: show raw string
        return d.toLocaleDateString('en-GB', { day: '2-digit', month: 'short', year: 'numeric' })
            + ' ' + d.toLocaleTimeString('en-GB', { hour: '2-digit', minute: '2-digit', second: '2-digit' });
    }

    function esc(s) {
        return (s || '').toString()
            .replace(/&/g, '&amp;').replace(/</g, '&lt;')
            .replace(/>/g, '&gt;').replace(/"/g, '&quot;');
    }

    window.addEventListener('load', function () {
        var hf = document.getElementById('headerFrame');
        if (hf && hf.contentWindow)
            hf.contentWindow.postMessage({ type: 'setHeaderInfo', title: 'Equipment List', icon: 'bi bi-tools' }, '*');
        afterUpdate();
    });
</script>
</body>
</html>
