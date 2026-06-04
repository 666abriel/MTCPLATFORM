<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="home.aspx.vb"
    Inherits="WebCRUD.home1" ClientIDMode="Static" EnableEventValidation="false" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>Home</title>
    <script>(function () { var t = localStorage.getItem('mfg-theme') || 'light'; var h = document.documentElement; h.setAttribute('data-theme', t); h.style.background = t === 'dark' ? '#0a0f1e' : '#f0f4f8'; h.style.colorScheme = t === 'dark' ? 'dark' : 'light'; })();</script>
    <link href="../../Assets/css/bootstrap.min.css" rel="stylesheet" />
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" />
    <link rel="preconnect" href="https://fonts.googleapis.com" />
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin="true" />
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@300;400;500;600;700&family=Syne:wght@700;800&family=JetBrains+Mono:wght@400;500&display=swap" rel="stylesheet" />
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@300;400;500;600;700&family=JetBrains+Mono:wght@400;500;600&family=Syne:wght@700;800&display=swap" rel="stylesheet" />
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:ital,wght@0,200..800;1,200..800&family=Poppins:ital,wght@0,100;0,200;0,300;0,400;0,500;0,600;0,700;0,800;0,900;1,100;1,200;1,300;1,400;1,500;1,600;1,700;1,800;1,900&family=Roboto:ital,wght@0,100..900;1,100..900&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons/font/bootstrap-icons.css" />
    <link rel="stylesheet" href="../../Assets/css/mfg-theme.css" />
    <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.1/dist/chart.umd.min.js"></script>

    <style>
        html,body{transition:background .25s,color .25s!important;font-family:var(--font);}

        /* ══ LAYOUT ══ */
        .hw{padding:14px 14px 20px;}
        .g2{display:grid;grid-template-columns:1fr 1fr;gap:14px;}
        .g3{display:grid;grid-template-columns:1fr 1fr 1fr;gap:14px;}
        .g31{display:grid;grid-template-columns:2fr 1fr;gap:14px;}
        .g13{display:grid;grid-template-columns:1fr 2fr;gap:14px;}
        .g4{display:grid;grid-template-columns:repeat(4,1fr);gap:10px;}
        @media(max-width:1100px){.g3{grid-template-columns:1fr 1fr;}.g4{grid-template-columns:repeat(2,1fr);}}
        @media(max-width:900px){.g2,.g3,.g31,.g13{grid-template-columns:1fr;}.g4{grid-template-columns:repeat(2,1fr);}}
        @media(max-width:520px){.g4{grid-template-columns:1fr 1fr;}}
        .sec{margin-bottom:14px;}

        /* ══ CARD BASE ══ */
        .card{background:var(--bg-surface);border:1px solid var(--border);
            border-radius:var(--r-md);box-shadow:var(--sh-sm);
            transition:background .25s,border .25s;}
        .card-p{padding:14px 16px;}
        .card-hdr{display:flex;align-items:center;justify-content:space-between;
            padding:11px 16px;border-bottom:1px solid var(--border);}
        .card-hdr-title{font-size:13px;font-weight:700;color:var(--tx-pri);
            display:flex;align-items:center;gap:7px;flex-wrap:wrap;}
        .card-hdr-title i{color:var(--accent);}
        .card-link{font-size:11.5px;color:var(--accent);text-decoration:none;
            font-weight:600;display:flex;align-items:center;gap:3px;flex-shrink:0;}
        .card-link:hover{opacity:.75;text-decoration:none;}

        /* ══ HERO ══ */
        .hero{
            background:var(--bg-dark-hdr);border-radius:var(--r-lg);
            padding:22px 28px 20px;margin-bottom:14px;
            border:1px solid rgba(0,212,170,.15);position:relative;overflow:hidden;
        }
        .hero::before{content:'';position:absolute;inset:0;pointer-events:none;
            background:radial-gradient(ellipse 55% 90% at 85% 50%,rgba(0,212,170,.07) 0%,transparent 70%),
                       radial-gradient(ellipse 35% 60% at 10% 80%,rgba(0,151,255,.05) 0%,transparent 60%);}
        .hero-inner{display:flex;align-items:flex-start;justify-content:space-between;gap:20px;flex-wrap:wrap;}
        .hero-left{flex:1;min-width:220px;position:relative;z-index:1;}
        .hero-tag{font-size:10px;font-weight:700;letter-spacing:2.5px;text-transform:uppercase;
            color:var(--accent);font-family:var(--font-mono);margin-bottom:5px;}
        .hero-title{font-family:'Syne',sans-serif;font-size:clamp(20px,3vw,30px);
            font-weight:800;color:#fff;line-height:1.1;margin-bottom:6px;letter-spacing:-.5px;}
        .hero-title span{background:linear-gradient(90deg,var(--accent),var(--accent-2));
            -webkit-background-clip:text;-webkit-text-fill-color:transparent;}
        .hero-sub{font-size:12.5px;color:#64748b;line-height:1.6;}
        .hero-live{display:inline-flex;align-items:center;gap:6px;margin-top:10px;
            background:rgba(0,212,170,.1);border:1px solid rgba(0,212,170,.2);
            border-radius:100px;padding:3px 10px;font-size:11px;font-weight:600;color:var(--accent);}
        .hero-live::before{content:'';width:6px;height:6px;border-radius:50%;
            background:var(--accent);animation:blink 2s ease-in-out infinite;}
        @keyframes blink{0%,100%{opacity:1;}50%{opacity:.3;}}
        .hero-right{display:flex;gap:10px;flex-wrap:wrap;position:relative;z-index:1;}
        .h-stat{background:rgba(255,255,255,.05);border:1px solid rgba(255,255,255,.09);
            border-radius:var(--r-md);padding:12px 16px;text-align:center;min-width:88px;
            backdrop-filter:blur(6px);}
        .h-stat-v{font-size:22px;font-weight:700;line-height:1;font-family:var(--font-mono);}
        .h-stat-v.c1{color:var(--accent);}
        .h-stat-v.c2{color:var(--accent-2);}
        .h-stat-v.c3{color:#f59e0b;}
        .h-stat-l{font-size:9.5px;color:#475569;text-transform:uppercase;letter-spacing:.8px;margin-top:3px;}

        /* ══ SYS BAR ══ */
        .sysbar{display:flex;flex-wrap:wrap;gap:12px;align-items:center;
            background:var(--bg-surface);border:1px solid var(--border);
            border-radius:var(--r-md);padding:8px 16px;margin-bottom:14px;
            font-size:11.5px;color:var(--tx-muted);box-shadow:var(--sh-sm);}
        .sysbar-i{display:flex;align-items:center;gap:5px;}
        .sysbar-i strong{color:var(--tx-pri);font-weight:600;}
        .sysbar-sep{width:1px;height:14px;background:var(--border);}

        /* ══ KPI STRIP ══ */
        .kpi-strip{margin-bottom:14px;}
        .kpi{background:var(--bg-surface);border:1px solid var(--border);border-radius:var(--r-md);
            padding:13px 15px;box-shadow:var(--sh-sm);display:flex;align-items:center;gap:12px;
            transition:transform .18s,box-shadow .18s,background .25s,border .25s;}
        .kpi:hover{transform:translateY(-2px);box-shadow:var(--sh-md);}
        .kpi-ico{width:38px;height:38px;border-radius:9px;flex-shrink:0;
            display:flex;align-items:center;justify-content:center;font-size:17px;}
        .ki-g{background:rgba(0,212,170,.12);color:var(--accent);}
        .ki-b{background:rgba(0,151,255,.12);color:var(--accent-2);}
        .ki-a{background:rgba(245,158,11,.12);color:#f59e0b;}
        .ki-r{background:rgba(239,68,68,.12);color:var(--danger);}
        .ki-p{background:rgba(139,92,246,.12);color:#8b5cf6;}
        .kpi-body{flex:1;min-width:0;}
        .kpi-val{font-size:22px;font-weight:700;color:var(--tx-pri);
            font-family:var(--font-mono);line-height:1;}
        .kpi-lbl{font-size:11px;color:var(--tx-muted);margin-top:2px;white-space:nowrap;
            overflow:hidden;text-overflow:ellipsis;}

        /* ══ OEE TABLE ══ */
        .oee-tbl{width:100%;border-collapse:collapse;font-size:11.5px;}
        .oee-tbl thead th{background:var(--thead-bg)!important;color:var(--tx-muted);
            font-size:10px;font-weight:700;text-transform:uppercase;letter-spacing:.05em;
            padding:8px 10px;border-bottom:2px solid var(--border);text-align:left;
            position:sticky;top:0;z-index:2;white-space:nowrap;}
        .oee-tbl tbody td{padding:7px 10px;border-bottom:1px solid var(--border);
            color:var(--tx-pri);vertical-align:middle;}
        .oee-tbl tbody tr:last-child td{border-bottom:none;}
        .oee-tbl tbody tr:hover{background:var(--row-hover);}
        .oee-tbl tbody tr:nth-child(odd){background:var(--stripe);}
        .oee-pill{display:inline-block;padding:2px 8px;border-radius:100px;
            font-size:11px;font-weight:700;min-width:46px;text-align:center;}
        .oee-hi{background:rgba(0,212,170,.15);color:var(--accent);}
        .oee-md{background:rgba(245,158,11,.15);color:#f59e0b;}
        .oee-lo{background:rgba(239,68,68,.15);color:var(--danger);}
        .oee-na{background:var(--bg-surface2);color:var(--tx-muted);}
        .tbl-scroll{overflow-y:auto;max-height:280px;}

        /* ══ OEE BAR ══ */
        .oee-bar-row{display:flex;align-items:center;gap:8px;margin-bottom:7px;
            font-size:11.5px;}
        .oee-bar-name{width:130px;flex-shrink:0;color:var(--tx-pri);
            font-weight:500;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;}
        .oee-bar-track{flex:1;height:10px;background:var(--border);border-radius:100px;overflow:hidden;}
        .oee-bar-fill{height:100%;border-radius:100px;transition:width .6s ease;}
        .oee-bar-val{width:40px;text-align:right;font-family:var(--font-mono);
            font-size:11px;font-weight:700;flex-shrink:0;}

        /* ══ ACTIVITY ══ */
        .act-list{overflow-y:auto;max-height:250px;}
        .act-item{display:flex;align-items:flex-start;gap:10px;
            padding:9px 16px;border-bottom:1px solid var(--border);transition:background .12s;}
        .act-item:last-child{border-bottom:none;}
        .act-item:hover{background:var(--row-hover);}
        .act-dot{width:26px;height:26px;border-radius:50%;flex-shrink:0;
            display:flex;align-items:center;justify-content:center;font-size:11px;margin-top:1px;}
        .ad-add{background:rgba(0,212,170,.12);color:var(--accent);}
        .ad-edit{background:rgba(0,151,255,.12);color:var(--accent-2);}
        .ad-delete{background:rgba(239,68,68,.12);color:var(--danger);}
        .act-body{flex:1;min-width:0;}
        .act-title{font-size:12px;font-weight:600;color:var(--tx-pri);
            white-space:nowrap;overflow:hidden;text-overflow:ellipsis;}
        .act-meta{font-size:10.5px;color:var(--tx-muted);margin-top:1px;}
        .act-time{font-size:10px;color:var(--tx-muted);
            font-family:var(--font-mono);white-space:nowrap;flex-shrink:0;margin-top:2px;}

        /* ══ ANDON TOP ISSUES ══ */
        .issue-row{display:flex;align-items:center;gap:10px;margin-bottom:10px;}
        .issue-row:last-child{margin-bottom:0;}
        .issue-rank{width:20px;height:20px;border-radius:50%;background:var(--bg-surface2);
            border:1px solid var(--border);font-size:10px;font-weight:700;color:var(--tx-muted);
            display:flex;align-items:center;justify-content:center;flex-shrink:0;}
        .issue-rank.top{background:var(--danger);border-color:var(--danger);color:#fff;}
        .issue-name{flex:1;font-size:12px;font-weight:500;color:var(--tx-pri);
            overflow:hidden;text-overflow:ellipsis;white-space:nowrap;}
        .issue-bd{font-family:var(--font-mono);font-size:12px;font-weight:700;
            color:var(--danger);flex-shrink:0;}
        .issue-ev{font-size:10.5px;color:var(--tx-muted);flex-shrink:0;margin-left:4px;}
        .issue-bar-track{flex:0 0 80px;height:5px;background:var(--border);
            border-radius:100px;overflow:hidden;}
        .issue-bar-fill{height:100%;background:var(--danger);border-radius:100px;}

        /* ══ QUICK LIST ══ */
        .quick-list{display:flex;flex-direction:column;gap:2px;}
        .q-link{display:flex;align-items:center;gap:9px;padding:8px 11px;
            border-radius:var(--r-sm);text-decoration:none;color:var(--tx-pri);
            font-size:12px;font-weight:500;transition:background .15s;}
        .q-link:hover{background:var(--row-hover);text-decoration:none;color:var(--tx-pri);}
        .q-link i{font-size:14px;width:20px;text-align:center;flex-shrink:0;}

        /* ══ EQUIP CATS ══ */
        .eq-cats{display:flex;flex-direction:column;gap:6px;padding:12px 16px;}
        .eq-cat-row{display:flex;align-items:center;gap:8px;}
        .eq-cat-name{font-size:12px;font-weight:500;color:var(--tx-pri);width:110px;flex-shrink:0;
            overflow:hidden;text-overflow:ellipsis;white-space:nowrap;}
        .eq-cat-bar{flex:1;height:8px;background:var(--border);border-radius:100px;overflow:hidden;}
        .eq-cat-fill{height:100%;border-radius:100px;background:var(--accent);}
        .eq-cat-val{font-family:var(--font-mono);font-size:12px;font-weight:700;
            color:var(--accent);width:24px;text-align:right;flex-shrink:0;}

        /* ══ WEEK BADGE ══ */
        .wk-badge{font-size:10px;font-weight:700;font-family:var(--font-mono);
            background:rgba(0,212,170,.1);color:var(--accent);
            border-radius:100px;padding:2px 8px;}

        /* ══ EMPTY / SKELETON ══ */
        .empty{text-align:center;padding:28px;color:var(--tx-muted);}
        .empty i{font-size:26px;display:block;margin-bottom:7px;opacity:.3;}
        .empty p{font-size:12.5px;}
        .sk{background:linear-gradient(90deg,var(--bg-surface2) 25%,var(--border) 50%,var(--bg-surface2) 75%);
            background-size:200% 100%;animation:shim 1.4s infinite;border-radius:6px;}
        @keyframes shim{0%{background-position:200% 0}100%{background-position:-200% 0}}

        /* ══════════════════════════════════════════
           EXTERNAL LINKS PANEL
        ══════════════════════════════════════════ */
        .ext-grid{
            display:grid;
            grid-template-columns:repeat(auto-fill,minmax(108px,1fr));
            gap:10px;padding:14px 16px;
        }
        .ext-card{
            display:flex;flex-direction:column;align-items:center;gap:7px;
            padding:14px 8px 12px;border-radius:var(--r-md);
            background:var(--bg-surface2);border:1.5px solid var(--border);
            text-decoration:none;color:var(--tx-pri);
            transition:transform .18s,box-shadow .18s,border-color .18s;
            cursor:pointer;position:relative;overflow:hidden;
        }
        .ext-card::before{
            content:'';position:absolute;inset:0;opacity:0;
            background:linear-gradient(135deg,var(--ext-a,.08) 0%,transparent 60%);
            transition:opacity .2s;
        }
        .ext-card:hover{
            transform:translateY(-3px);box-shadow:0 8px 24px rgba(0,0,0,.12);
            border-color:var(--ext-c,var(--accent));text-decoration:none;color:var(--tx-pri);
        }
        .ext-card:hover::before{opacity:1;}
        .ext-card-ico{
            width:42px;height:42px;border-radius:12px;
            display:flex;align-items:center;justify-content:center;font-size:20px;
            background:var(--ext-bg,rgba(0,212,170,.12));color:var(--ext-c,var(--accent));
            flex-shrink:0;
        }
        .ext-card-name{
            font-size:11px;font-weight:600;text-align:center;
            overflow:hidden;text-overflow:ellipsis;white-space:nowrap;
            width:100%;color:var(--tx-pri);line-height:1.3;
        }
        .ext-card-url{
            font-size:9.5px;color:var(--tx-muted);text-overflow:ellipsis;
            overflow:hidden;white-space:nowrap;width:100%;text-align:center;
        }
        /* Add button */
        .ext-add{
            display:flex;flex-direction:column;align-items:center;gap:7px;
            padding:14px 8px 12px;border-radius:var(--r-md);
            border:2px dashed var(--border);background:transparent;
            cursor:pointer;color:var(--tx-muted);transition:all .18s;
            font-family:var(--font);
        }
        .ext-add:hover{border-color:var(--accent);color:var(--accent);background:rgba(0,212,170,.04);}
        .ext-add-ico{width:42px;height:42px;border-radius:12px;
            display:flex;align-items:center;justify-content:center;font-size:22px;}
        .ext-add span{font-size:11px;font-weight:600;}

        /* Edit mode overlay on card */
        .ext-card .ext-edit-overlay{
            position:absolute;top:4px;right:4px;
            display:flex;gap:2px;opacity:0;transition:opacity .15s;
        }
        .ext-card:hover .ext-edit-overlay{opacity:1;}
        .ext-edit-btn{
            width:20px;height:20px;border-radius:5px;border:none;
            display:flex;align-items:center;justify-content:center;font-size:10px;
            cursor:pointer;transition:background .12s;
        }
        .ext-edit-btn.edit{background:rgba(0,151,255,.15);color:var(--accent-2);}
        .ext-edit-btn.edit:hover{background:rgba(0,151,255,.3);}
        .ext-edit-btn.del{background:rgba(239,68,68,.15);color:var(--danger);}
        .ext-edit-btn.del:hover{background:rgba(239,68,68,.3);}

        /* ══════════════════════════════════════════
           MODAL — Manage External Links
        ══════════════════════════════════════════ */
        .ml-overlay{
            position:fixed;inset:0;z-index:9000;
            background:rgba(0,0,0,.55);backdrop-filter:blur(5px);
            display:flex;align-items:center;justify-content:center;
            padding:16px;opacity:0;transition:opacity .22s;pointer-events:none;
        }
        .ml-overlay.open{opacity:1;pointer-events:all;}
        .ml-box{
            background:var(--bg-surface);border:1px solid var(--border);
            border-radius:var(--r-lg);box-shadow:0 24px 60px rgba(0,0,0,.25);
            width:100%;max-width:520px;max-height:88vh;
            display:flex;flex-direction:column;
            transform:translateY(20px) scale(.97);transition:transform .22s;
        }
        .ml-overlay.open .ml-box{transform:translateY(0) scale(1);}
        .ml-hdr{
            display:flex;align-items:center;justify-content:space-between;
            padding:14px 18px;border-bottom:1px solid var(--border);flex-shrink:0;
        }
        .ml-title{font-size:14px;font-weight:700;color:var(--tx-pri);
            display:flex;align-items:center;gap:8px;}
        .ml-title i{color:var(--accent);}
        .ml-close{background:none;border:none;color:var(--tx-muted);font-size:18px;
            cursor:pointer;padding:0;line-height:1;transition:color .15s;}
        .ml-close:hover{color:var(--tx-pri);}
        .ml-body{overflow-y:auto;flex:1;padding:14px 18px;}

        /* link list in modal */
        .ml-list{display:flex;flex-direction:column;gap:6px;margin-bottom:14px;}
        .ml-item{
            display:flex;align-items:center;gap:8px;
            background:var(--bg-surface2);border:1px solid var(--border);
            border-radius:var(--r-sm);padding:8px 10px;
        }
        .ml-item-ico{width:30px;height:30px;border-radius:8px;
            display:flex;align-items:center;justify-content:center;font-size:15px;
            background:rgba(0,212,170,.1);color:var(--accent);flex-shrink:0;}
        .ml-item-info{flex:1;min-width:0;}
        .ml-item-title{font-size:12px;font-weight:600;color:var(--tx-pri);
            overflow:hidden;text-overflow:ellipsis;white-space:nowrap;}
        .ml-item-url{font-size:10.5px;color:var(--tx-muted);overflow:hidden;
            text-overflow:ellipsis;white-space:nowrap;}
        .ml-item-actions{display:flex;gap:4px;flex-shrink:0;}
        .ml-act{background:none;border:1px solid var(--border);border-radius:5px;
            padding:3px 7px;font-size:11px;cursor:pointer;color:var(--tx-muted);
            transition:all .15s;display:flex;align-items:center;gap:3px;}
        .ml-act:hover{color:var(--tx-pri);border-color:var(--tx-muted);}
        .ml-act.up-btn:hover,.ml-act.dn-btn:hover{color:var(--accent-2);border-color:var(--accent-2);}
        .ml-act.del-btn:hover{color:var(--danger);border-color:var(--danger);}

        /* form in modal */
        .ml-form{border-top:1px solid var(--border);padding-top:14px;}
        .ml-form-title{font-size:12px;font-weight:700;color:var(--tx-pri);
            margin-bottom:10px;display:flex;align-items:center;gap:6px;}
        .ml-form-title i{color:var(--accent);}
        .ml-row{display:grid;grid-template-columns:1fr 1fr;gap:8px;margin-bottom:8px;}
        .ml-row.full{grid-template-columns:1fr;}
        .ml-label{font-size:10.5px;color:var(--tx-muted);font-weight:600;
            text-transform:uppercase;letter-spacing:.5px;margin-bottom:3px;}
        .ml-inp{
            width:100%;background:var(--bg-surface2);border:1px solid var(--border);
            border-radius:var(--r-sm);padding:7px 10px;color:var(--tx-pri);
            font-size:12px;font-family:var(--font);transition:border .15s;
            box-sizing:border-box;
        }
        .ml-inp:focus{outline:none;border-color:var(--accent);
            box-shadow:0 0 0 3px rgba(0,212,170,.12);}

        /* icon picker */
        .icon-picker{display:flex;flex-wrap:wrap;gap:5px;max-height:130px;overflow-y:auto;
            background:var(--bg-surface2);border:1px solid var(--border);
            border-radius:var(--r-sm);padding:8px;}
        .icon-opt{
            width:30px;height:30px;border-radius:6px;border:1.5px solid var(--border);
            display:flex;align-items:center;justify-content:center;font-size:14px;
            cursor:pointer;color:var(--tx-muted);background:transparent;
            transition:all .12s;title:attr(data-icon);
        }
        .icon-opt:hover{border-color:var(--accent);color:var(--accent);background:rgba(0,212,170,.08);}
        .icon-opt.selected{border-color:var(--accent);color:var(--accent);
            background:rgba(0,212,170,.15);}

        .ml-footer{
            padding:12px 18px;border-top:1px solid var(--border);
            display:flex;align-items:center;justify-content:space-between;flex-shrink:0;
        }
        .ml-hint{font-size:11px;color:var(--tx-muted);}
        .ml-btns{display:flex;gap:8px;}
        .btn-sm-sec{
            background:var(--bg-surface2);border:1px solid var(--border);
            border-radius:var(--r-sm);padding:7px 14px;font-size:12px;font-weight:600;
            cursor:pointer;color:var(--tx-pri);font-family:var(--font);transition:all .15s;
        }
        .btn-sm-sec:hover{border-color:var(--tx-muted);}
        .btn-sm-pri{
            background:var(--accent);border:1px solid var(--accent);
            border-radius:var(--r-sm);padding:7px 16px;font-size:12px;font-weight:700;
            cursor:pointer;color:#000;font-family:var(--font);
            display:flex;align-items:center;gap:5px;transition:all .15s;
        }
        .btn-sm-pri:hover{opacity:.88;}
        .btn-sm-pri:disabled{opacity:.4;cursor:not-allowed;}
        .btn-sm-add{
            background:rgba(0,212,170,.1);border:1px solid rgba(0,212,170,.25);
            border-radius:var(--r-sm);padding:7px 14px;font-size:12px;font-weight:600;
            cursor:pointer;color:var(--accent);font-family:var(--font);
            display:flex;align-items:center;gap:5px;transition:all .15s;width:100%;
            justify-content:center;margin-top:10px;
        }
        .btn-sm-add:hover{background:rgba(0,212,170,.18);}

        /* color swatches for link card accent */
        .color-opts{display:flex;gap:5px;flex-wrap:wrap;}
        .color-swatch{width:22px;height:22px;border-radius:50%;cursor:pointer;
            border:2px solid transparent;transition:transform .12s,border .12s;}
        .color-swatch:hover{transform:scale(1.15);}
        .color-swatch.selected{border-color:var(--tx-pri);transform:scale(1.15);}

        /* status badge */
        .ml-status{
            display:none;font-size:11.5px;font-weight:600;padding:6px 12px;
            border-radius:var(--r-sm);margin-top:8px;
        }
        .ml-status.ok{background:rgba(0,212,170,.1);color:var(--accent);display:block;}
        .ml-status.err{background:rgba(239,68,68,.1);color:var(--danger);display:block;}
    </style>
</head>
<body>
<form id="form1" runat="server">
    <asp:ScriptManager ID="ScriptManager1" runat="server" EnablePageMethods="true" />
    <iframe src="../../Controls/header.aspx" class="header-frame" id="headerFrame"></iframe>

    <!-- TOAST -->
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

    <!-- SERVER DATA -->
    <asp:HiddenField ID="hfUser"         runat="server" Value="" />
    <asp:HiddenField ID="hfConn"         runat="server" Value="0" />
    <asp:HiddenField ID="hfErrMsg"       runat="server" Value="" />
    <asp:HiddenField ID="hfIsAdmin"      runat="server" Value="0" />
    <asp:HiddenField ID="hfEquipKPI"     runat="server" Value="{&quot;total&quot;:0,&quot;lines&quot;:0}" />
    <asp:HiddenField ID="hfEquipCats"    runat="server" Value="[]" />
    <asp:HiddenField ID="hfActivity"     runat="server" Value="[]" />
    <asp:HiddenField ID="hfChangeCnt"    runat="server" Value="{&quot;today&quot;:0,&quot;w7&quot;:0}" />
    <asp:HiddenField ID="hfOEESummary"   runat="server" Value="[]" />
    <asp:HiddenField ID="hfOEEWeek"      runat="server" Value="" />
    <asp:HiddenField ID="hfAndonSummary" runat="server" Value="{&quot;bd&quot;:0,&quot;ev&quot;:0,&quot;issues&quot;:[]}" />
    <asp:HiddenField ID="hfAndonWeek"    runat="server" Value="" />

    <div class="hw">

        <!-- ══ HERO ══ -->
        <div class="hero">
            <div class="hero-inner">
                <div class="hero-left">
                    <div class="hero-tag">Manufacturing Execution System</div>
                    <div><img src="../../Assets/images/sch-white-crop.png" style="height: 130px; padding-top: 20px"/></div>
                    <!-- <div class="hero-title">Smart Factory<br/><span>Control Center</span></div> -->
                    <div class="hero-sub">Real-time visibility into your production operations — OEE, assets, traceability.</div>
                    <div class="hero-live" id="heroStatus">System Online</div>
                </div>
                <div class="hero-right">
                    <div class="h-stat"><div class="h-stat-v c1" id="hEquip">—</div><div class="h-stat-l">Equipment</div></div>
                    <div class="h-stat"><div class="h-stat-v c2" id="hChgToday">—</div><div class="h-stat-l">Changes Today</div></div>
                    <div class="h-stat"><div class="h-stat-v c3" id="hUser" style="font-size:14px;padding-top:4px;">—</div><div class="h-stat-l">Logged In</div></div>
                </div>
            </div>
        </div>

        <!-- ══ SYS BAR ══ -->
        <div class="sysbar">
            <div class="sysbar-i"><i class="bi bi-clock"></i> <span id="sTime">—</span></div>
            <div class="sysbar-sep"></div>
            <div class="sysbar-i"><i class="bi bi-person-check"></i> User: <strong id="sUser">—</strong></div>
            <div class="sysbar-sep"></div>
            <div class="sysbar-i"><i class="bi bi-database"></i> <strong>DB_Drive1</strong></div>
            <div class="sysbar-sep"></div>
            <div class="sysbar-i"><i class="bi bi-server"></i> <strong>10.155.128.50</strong></div>
            <div class="sysbar-sep"></div>
            <div class="sysbar-i"><i class="bi bi-wifi"></i> Status: <strong id="sStatus" style="color:var(--tx-muted);">—</strong></div>
            <div class="sysbar-sep"></div>
            <div class="sysbar-i"><i class="bi bi-calendar3"></i> <span id="sDate">—</span></div>
        </div>

        <!-- ══ KPI STRIP ══ -->
        <div class="kpi-strip g4 sec">
            <div class="kpi">
                <div class="kpi-ico ki-g"><i class="bi bi-gear-wide-connected"></i></div>
                <div class="kpi-body"><div class="kpi-val" id="kEquip">—</div><div class="kpi-lbl">Total Equipment</div></div>
            </div>
            <div class="kpi">
                <div class="kpi-ico ki-b"><i class="bi bi-diagram-3"></i></div>
                <div class="kpi-body"><div class="kpi-val" id="kLines">—</div><div class="kpi-lbl">Lines Covered</div></div>
            </div>
            <div class="kpi">
                <div class="kpi-ico ki-a"><i class="bi bi-clock-history"></i></div>
                <div class="kpi-body"><div class="kpi-val" id="kChgToday">—</div><div class="kpi-lbl">Changes Today</div></div>
            </div>
            <div class="kpi">
                <div class="kpi-ico ki-p"><i class="bi bi-activity"></i></div>
                <div class="kpi-body"><div class="kpi-val" id="kChg7">—</div><div class="kpi-lbl">Changes (7 days)</div></div>
            </div>
        </div>

        <!-- ══ ROW 1: EXTERNAL LINKS ══ -->
        <div class="sec">
            <div class="card">
                <div class="card-hdr">
                    <div class="card-hdr-title">
                        <i class="bi bi-link-45deg"></i>
                        External Links
                        <span id="extLinkCount" style="font-size:10.5px;font-weight:500;
                            color:var(--tx-muted);margin-left:2px;"></span>
                    </div>
                    <button onclick="openExtModal(); return false;" class="card-link"
                        style="background:none;border:none;cursor:pointer;padding:0;"
                        title="Manage external links">
                        <i class="bi bi-pencil-square"></i> Manage
                    </button>
                </div>
                <div class="ext-grid" id="extLinksGrid">
                    <!-- Skeleton -->
                    <div class="sk" style="height:84px;border-radius:10px;"></div>
                    <div class="sk" style="height:84px;border-radius:10px;"></div>
                    <div class="sk" style="height:84px;border-radius:10px;"></div>
                    <div class="sk" style="height:84px;border-radius:10px;"></div>
                </div>
            </div>
        </div>

        <!-- ══ ROW 2: OEE by Line + Andon Summary ══ -->
        <div class="sec g31">

            <!-- OEE by Line -->
            <div class="card">
                <div class="card-hdr">
                    <div class="card-hdr-title">
                        <i class="bi bi-graph-up-arrow"></i> OEE by Line
                        <span class="wk-badge" id="oeeWkBadge">WK—</span>
                        <span style="font-size:11px;font-weight:500;color:var(--tx-muted);" id="oeeStatLines"></span>
                        <span style="font-size:11px;font-weight:500;color:var(--tx-muted);" id="oeeStatActive"></span>
                        <span style="font-size:11px;font-weight:700;color:var(--accent);" id="oeeStatAvg"></span>
                    </div>
                    <a href="../OEE-/Dashboard.aspx" target="mainFrame" class="card-link">
                        Full Dashboard <i class="bi bi-arrow-right"></i>
                    </a>
                </div>
                <div class="card-p" id="oeeContent">
                    <div class="sk" style="height:14px;margin-bottom:8px;"></div>
                    <div class="sk" style="height:14px;margin-bottom:8px;width:85%;"></div>
                    <div class="sk" style="height:14px;width:70%;"></div>
                </div>
            </div>

            <!-- Andon summary -->
            <div class="card">
                <div class="card-hdr">
                    <div class="card-hdr-title">
                        <i class="bi bi-exclamation-triangle-fill" style="color:var(--danger);"></i>
                        Top Breakdowns
                        <span class="wk-badge" id="andonWkBadge">WK—</span>
                    </div>
                    <a href="../OEE-/Dashboard.aspx" target="mainFrame" class="card-link">
                        Andon <i class="bi bi-arrow-right"></i>
                    </a>
                </div>
                <div style="display:grid;grid-template-columns:1fr 1fr;gap:1px;border-bottom:1px solid var(--border);">
                    <div style="padding:10px 14px;border-right:1px solid var(--border);">
                        <div style="font-size:19px;font-weight:700;font-family:var(--font-mono);color:var(--danger);" id="andonBD">—h</div>
                        <div style="font-size:10.5px;color:var(--tx-muted);">Total BD Hours</div>
                    </div>
                    <div style="padding:10px 14px;">
                        <div style="font-size:19px;font-weight:700;font-family:var(--font-mono);color:var(--tx-pri);" id="andonEV">—</div>
                        <div style="font-size:10.5px;color:var(--tx-muted);">Total Events</div>
                    </div>
                </div>
                <div class="card-p" id="andonIssues">
                    <div class="sk" style="height:12px;margin-bottom:8px;"></div>
                    <div class="sk" style="height:12px;margin-bottom:8px;width:80%;"></div>
                    <div class="sk" style="height:12px;width:60%;"></div>
                </div>
            </div>
        </div>

        <!-- ══ ROW 3: Activity + Equipment Cats + Quick Access ══ -->
        <div class="sec g3">

            <!-- Recent Activity -->
            <div class="card">
                <div class="card-hdr">
                    <div class="card-hdr-title"><i class="bi bi-clock-history"></i> Recent Activity</div>
                    <span style="font-size:10.5px;color:var(--tx-muted);">Last 15 changes</span>
                </div>
                <div class="act-list" id="actList">
                    <div style="padding:16px;display:flex;flex-direction:column;gap:8px;">
                        <div class="sk" style="height:32px;border-radius:8px;"></div>
                        <div class="sk" style="height:32px;border-radius:8px;"></div>
                        <div class="sk" style="height:32px;border-radius:8px;"></div>
                    </div>
                </div>
            </div>

            <!-- Equipment by category -->
            <div class="card">
                <div class="card-hdr">
                    <div class="card-hdr-title"><i class="bi bi-gear-wide-connected"></i> Equipment</div>
                    <a href="../Equipment/equipmentlist.aspx" target="mainFrame" class="card-link">
                        View All <i class="bi bi-arrow-right"></i>
                    </a>
                </div>
                <div class="eq-cats" id="equipCats">
                    <div class="sk" style="height:12px;margin-bottom:8px;"></div>
                    <div class="sk" style="height:12px;margin-bottom:8px;width:75%;"></div>
                    <div class="sk" style="height:12px;width:50%;"></div>
                </div>
            </div>

            <!-- Quick Access -->
            <div class="card" style="display:flex;flex-direction:column;max-height:380px;">
                <div class="card-hdr" style="flex-shrink:0;">
                    <div class="card-hdr-title"><i class="bi bi-lightning-fill"></i> Quick Access</div>
                </div>
                <div class="quick-list" style="overflow-y:auto;flex:1;padding:6px 4px;">
                    <a class="q-link" href="../OEE-/Dashboard.aspx" target="mainFrame">
                        <i class="bi bi-graph-up-arrow" style="color:var(--accent);"></i> OEE Dashboard
                    </a>
                    <a class="q-link" href="../ISDList/isdlist.aspx" target="mainFrame">
                        <i class="bi bi-display" style="color:var(--accent);"></i> ISD List
                    </a>
                    <a class="q-link" href="../Equipment/DoorLockDashboard.aspx" target="mainFrame">
                        <i class="bi bi-list-task" style="color:var(--accent);"></i> Panel Lock Status
                    </a>

                </div>
            </div>
        </div>

        <!-- ══ ROW 4: OEE Table + Andon Detail + System Info ══ -->
        <div class="sec g31">

            <!-- OEE Detail Table -->
            <div class="card">
                <div class="card-hdr">
                    <div class="card-hdr-title">
                        <i class="bi bi-table"></i> OEE Detail by Line
                        <span class="wk-badge" id="oeeWkBadge2">WK—</span>
                    </div>
                    <a href="../OEE-/Dashboard.aspx" target="mainFrame" class="card-link">
                        Full Report <i class="bi bi-arrow-right"></i>
                    </a>
                </div>
                <div class="tbl-scroll">
                    <table class="oee-tbl">
                        <thead>
                            <tr>
                                <th>Line</th>
                                <th style="text-align:center;">OEE</th>
                                <th style="text-align:center;">Avail</th>
                                <th style="text-align:center;">Perf</th>
                                <th style="text-align:center;">Quality</th>
                                <th style="text-align:center;">Sta.</th>
                            </tr>
                        </thead>
                        <tbody id="oeeTableBody">
                            <tr><td colspan="6" style="padding:24px;text-align:center;color:var(--tx-muted);">
                                <i class="bi bi-hourglass-split"></i> Loading OEE data...
                            </td></tr>
                        </tbody>
                    </table>
                </div>
            </div>

            <!-- Andon Detail + System Info -->
            <div style="display:flex;flex-direction:column;gap:14px;">

                <!-- Top Issues Full List -->
                <div class="card" style="flex:1;">
                    <div class="card-hdr">
                        <div class="card-hdr-title" style="font-size:12.5px;">
                            <i class="bi bi-bar-chart-fill" style="color:var(--danger);"></i>
                            Breakdown by Issue
                        </div>
                    </div>
                    <div style="padding:12px 14px;" id="andonIssuesFull">
                        <div class="sk" style="height:10px;margin-bottom:8px;"></div>
                        <div class="sk" style="height:10px;margin-bottom:8px;width:80%;"></div>
                        <div class="sk" style="height:10px;width:55%;"></div>
                    </div>
                </div>

            </div>
        </div>

    </div><!-- /hw -->
</form>

<!-- ══════════════════════════════════════════
     MANAGE EXTERNAL LINKS MODAL
══════════════════════════════════════════ -->
<div id="extModal" class="ml-overlay" onclick="if(event.target===this)closeExtModal()">
    <div class="ml-box">
        <div class="ml-hdr">
            <div class="ml-title">
                <i class="bi bi-link-45deg"></i>
                Manage External Links
            </div>
            <button class="ml-close" onclick="closeExtModal()">
                <i class="bi bi-x-lg"></i>
            </button>
        </div>
        <div class="ml-body">

            <!-- Current links list -->
            <div id="mlList" class="ml-list"></div>

            <!-- Add / Edit form -->
            <div class="ml-form">
                <div class="ml-form-title">
                    <i class="bi bi-plus-circle-fill"></i>
                    <span id="mlFormTitle">Add New Link</span>
                </div>

                <div class="ml-row">
                    <div>
                        <div class="ml-label">Title *</div>
                        <input class="ml-inp" id="mlTitle" type="text" placeholder="e.g. Confluence" maxlength="100" />
                    </div>
                    <div>
                        <div class="ml-label">URL *</div>
                        <input class="ml-inp" id="mlUrl" type="url" placeholder="https://..." maxlength="500" />
                    </div>
                </div>

                <div class="ml-row full" style="margin-bottom:6px;">
                    <div class="ml-label">Icon</div>
                    <div class="icon-picker" id="iconPicker"></div>
                </div>

                <div class="ml-row full" style="margin-bottom:6px;">
                    <div class="ml-label">Color</div>
                    <div class="color-opts" id="colorOpts"></div>
                </div>

                <div id="mlStatus" class="ml-status"></div>

                <button class="btn-sm-add" id="mlAddBtn" onclick="mlAddOrUpdate()">
                    <i class="bi bi-plus-lg"></i> <span id="mlAddBtnTxt">Add Link</span>
                </button>
            </div>
        </div>

        <div class="ml-footer">
            <div class="ml-hint" id="mlHint">Changes are saved to database</div>
            <div class="ml-btns">
                <button class="btn-sm-sec" onclick="closeExtModal()">Cancel</button>
                <button class="btn-sm-pri" id="mlSaveBtn" onclick="mlSaveAll()">
                    <i class="bi bi-cloud-check"></i> Save to DB
                </button>
            </div>
        </div>
    </div>
</div>

<script src="../../Assets/js/bootstrap.bundle.min.js"></script>
<script>
    /* ════════════════════════════════════════
       THEME
    ════════════════════════════════════════ */
    var THEME_KEY = 'mfg-theme';
    function applyTheme(t) { var h = document.documentElement; h.setAttribute('data-theme', t); h.style.background = t === 'dark' ? '#0a0f1e' : '#f0f4f8'; h.style.colorScheme = t === 'dark' ? 'dark' : 'light'; localStorage.setItem(THEME_KEY, t); }
    try { var _bc = new BroadcastChannel('mfg-theme-channel'); _bc.onmessage = function (e) { if (e.data && e.data.theme) applyTheme(e.data.theme); }; } catch (e) { }
    window.addEventListener('message', function (e) { if (e.data && e.data.type === 'themeChange') applyTheme(e.data.theme); });
    window.addEventListener('storage', function (e) { if (e.key === THEME_KEY && e.newValue) applyTheme(e.newValue); });

    /* ════════════════════════════════════════
       CLOCK
    ════════════════════════════════════════ */
    function tick() {
        var n = new Date();
        var p = function (x) { return String(x).padStart(2, '0'); };
        var days = ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'];
        var months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
        var t = document.getElementById('sTime'); var d = document.getElementById('sDate');
        if (t) t.textContent = p(n.getHours()) + ':' + p(n.getMinutes()) + ':' + p(n.getSeconds());
        if (d) d.textContent = days[n.getDay()] + ', ' + n.getDate() + ' ' + months[n.getMonth()] + ' ' + n.getFullYear();
    }
    tick(); setInterval(tick, 1000);

    /* ════════════════════════════════════════
       UTILS
    ════════════════════════════════════════ */
    function esc(s) { return (s || '').toString().replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;'); }
    function pct(v) { return parseFloat(v) || 0; }
    function oeeColor(v) { var n = pct(v); return n <= 0 ? 'var(--tx-muted)' : n >= 80 ? 'var(--accent)' : n >= 60 ? '#f59e0b' : 'var(--danger)'; }
    function safeJson(s, def) { try { return JSON.parse(s); } catch (e) { return def; } }
    function setText(id, v) { var e = document.getElementById(id); if (e) e.textContent = v; }
    function pad2(n) { return n && n.length === 1 ? '0' + n : n || '—'; }

    /* ════════════════════════════════════════
       PAGE INIT
    ════════════════════════════════════════ */
    window.addEventListener('load', function () {
        var hf = document.getElementById('headerFrame');
        if (hf && hf.contentWindow) hf.contentWindow.postMessage({ type: 'setHeaderInfo', title: 'Home', icon: 'bi bi-house-fill' }, '*');

        var user = document.getElementById('hfUser').value || '—';
        var conn = document.getElementById('hfConn').value === '1';
        var eqKPI = safeJson(document.getElementById('hfEquipKPI').value, { total: 0, lines: 0 });
        var eqCats = safeJson(document.getElementById('hfEquipCats').value, []);
        var act = safeJson(document.getElementById('hfActivity').value, []);
        var chg = safeJson(document.getElementById('hfChangeCnt').value, { today: 0, w7: 0 });
        var oee = safeJson(document.getElementById('hfOEESummary').value, []);
        var oeeWk = document.getElementById('hfOEEWeek').value || '—';
        var andon = safeJson(document.getElementById('hfAndonSummary').value, { bd: 0, ev: 0, issues: [] });
        var andonWk = document.getElementById('hfAndonWeek').value || '—';

        /* sysbar */
        setText('sUser', user);
        var ss = document.getElementById('sStatus');
        if (ss) { ss.textContent = conn ? 'Connected' : 'Offline'; ss.style.color = conn ? 'var(--accent)' : 'var(--danger)'; }
        var hs = document.getElementById('heroStatus');
        if (hs) { hs.textContent = conn ? 'System Online' : 'DB Offline'; if (!conn) { hs.style.background = 'rgba(239,68,68,.1)'; hs.style.borderColor = 'rgba(239,68,68,.3)'; hs.style.color = 'var(--danger)'; } }

        /* hero */
        setText('hUser', user);
        setText('hEquip', eqKPI.total || 0);
        setText('hChgToday', chg.today || 0);

        /* KPI strip */
        setText('kEquip', eqKPI.total || 0);
        setText('kLines', eqKPI.lines || 0);
        setText('kChgToday', chg.today || 0);
        setText('kChg7', chg.w7 || 0);

        /* badges */
        setText('oeeWkBadge', 'WK' + pad2(oeeWk));
        setText('andonWkBadge', 'WK' + pad2(andonWk));

        renderOEE(oee);
        renderAndon(andon);
        renderActivity(act);
        renderEquipCats(eqCats, eqKPI.total || 1);

        /* External links — load from PageMethods then fall back to localStorage */
        loadExtLinks();
    });

    /* ════════════════════════════════════════
       OEE BARS
    ════════════════════════════════════════ */
    function renderOEE(rows) {
        var el = document.getElementById('oeeContent');
        if (!el) return;
        if (!rows || !rows.length) {
            el.innerHTML = '<div class="empty"><i class="bi bi-graph-up"></i><p>No OEE data available.</p></div>';
            renderOEETable([]);
            return;
        }
        var sorted = rows.slice().sort(function (a, b) { return (parseFloat(b.oee) || 0) - (parseFloat(a.oee) || 0); });
        var html = '';
        sorted.slice(0, 8).forEach(function (r) {
            var o = pct(r.oee); var color = oeeColor(o); var w = Math.min(100, o);
            html += '<div class="oee-bar-row">'
                + '<div class="oee-bar-name" title="' + esc(r.line) + '">' + esc(r.line) + '</div>'
                + '<div class="oee-bar-track"><div class="oee-bar-fill" style="width:' + w + '%;background:' + color + ';"></div></div>'
                + '<div class="oee-bar-val" style="color:' + color + '">' + (o > 0 ? o.toFixed(1) + '%' : 'N/A') + '</div>'
                + '</div>';
        });
        var active = rows.filter(function (r) { return parseFloat(r.oee) > 0; });
        var avg = active.length ? active.reduce(function (s, r) { return s + parseFloat(r.oee || 0); }, 0) / active.length : 0;
        el.innerHTML = html;
        setText('oeeStatLines', 'Lines: ' + rows.length);
        var s1 = document.getElementById('oeeStatActive'); if (s1) s1.textContent = ' · Active: ' + active.length;
        var s2 = document.getElementById('oeeStatAvg'); if (s2) s2.textContent = ' · Avg ' + avg.toFixed(1) + '%';
        renderOEETable(rows);
    }

    function renderOEETable(rows) {
        var tb = document.getElementById('oeeTableBody');
        var b2 = document.getElementById('oeeWkBadge2');
        if (b2) b2.textContent = document.getElementById('oeeWkBadge').textContent;
        if (!tb) return;
        if (!rows || !rows.length) {
            tb.innerHTML = '<tr><td colspan="6" class="empty"><i class="bi bi-inbox"></i><p>No OEE data.</p></td></tr>';
            return;
        }
        var sorted = rows.slice().sort(function (a, b) { return (parseFloat(b.oee) || 0) - (parseFloat(a.oee) || 0); });
        tb.innerHTML = sorted.map(function (r) {
            function pill(v) {
                var n = pct(v);
                var cls = n <= 0 ? 'oee-na' : n >= 80 ? 'oee-hi' : n >= 60 ? 'oee-md' : 'oee-lo';
                return '<span class="oee-pill ' + cls + '">' + (n > 0 ? n.toFixed(1) + '%' : '—') + '</span>';
            }
            return '<tr>'
                + '<td style="font-weight:500;max-width:150px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;" title="' + esc(r.line) + '">' + esc(r.line) + '</td>'
                + '<td style="text-align:center;">' + pill(r.oee) + '</td>'
                + '<td style="text-align:center;">' + pill(r.avail) + '</td>'
                + '<td style="text-align:center;">' + pill(r.perf) + '</td>'
                + '<td style="text-align:center;">' + pill(r.qual) + '</td>'
                + '<td style="text-align:center;font-size:11px;color:var(--tx-muted);">' + esc(r.stations) + '</td>'
                + '</tr>';
        }).join('');
    }

    /* ════════════════════════════════════════
       ANDON
    ════════════════════════════════════════ */
    function renderAndon(data) {
        setText('andonBD', (parseFloat(data.bd) || 0).toFixed(1) + 'h');
        setText('andonEV', data.ev || 0);
        var issues = data.issues || [];
        var maxBD = issues.length ? Math.max.apply(null, issues.map(function (x) { return parseFloat(x.bd) || 0; })) : 0;
        function issueRows(list, limit) {
            if (!list || !list.length) return '<div class="empty"><i class="bi bi-check-circle"></i><p>No breakdown data.</p></div>';
            return list.slice(0, limit || 99).map(function (iss, i) {
                var bd = parseFloat(iss.bd) || 0; var w = maxBD > 0 ? Math.round((bd / maxBD) * 100) : 0;
                return '<div class="issue-row">'
                    + '<div class="issue-rank' + (i < 1 ? ' top' : '') + '">' + (i + 1) + '</div>'
                    + '<div class="issue-name" title="' + esc(iss.issue) + '">' + esc(iss.issue) + '</div>'
                    + '<div class="issue-bd">' + bd.toFixed(1) + 'h</div>'
                    + '<div class="issue-ev">' + esc(iss.ev) + 'ev</div>'
                    + '<div class="issue-bar-track"><div class="issue-bar-fill" style="width:' + w + '%"></div></div>'
                    + '</div>';
            }).join('');
        }
        var elTop = document.getElementById('andonIssues'); if (elTop) elTop.innerHTML = issueRows(issues, 5);
        var elFull = document.getElementById('andonIssuesFull'); if (elFull) elFull.innerHTML = issueRows(issues, 10);
        var sis = document.getElementById('sysInfoStatus');
        if (sis) {
            var conn = document.getElementById('hfConn').value === '1';
            sis.textContent = conn ? 'Connected' : 'Offline';
            sis.style.color = conn ? 'var(--accent)' : 'var(--danger)';
        }
    }

    /* ════════════════════════════════════════
       ACTIVITY
    ════════════════════════════════════════ */
    function renderActivity(rows) {
        var el = document.getElementById('actList');
        if (!el) return;
        if (!rows || !rows.length) {
            el.innerHTML = '<div class="empty"><i class="bi bi-inbox"></i><p>No recent activity.</p></div>';
            return;
        }
        var iconMap = { ADD: 'bi-plus-circle-fill ad-add', EDIT: 'bi-pencil-fill ad-edit', DELETE: 'bi-trash-fill ad-delete' };
        el.innerHTML = rows.map(function (r) {
            var ic = (iconMap[r.act] || 'bi-circle-fill ad-edit').split(' ');
            var dt = r.dt ? new Date(r.dt) : null;
            var ts = dt ? dt.toLocaleDateString() + ' ' + dt.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' }) : '';
            return '<div class="act-item">'
                + '<div class="act-dot ' + ic[1] + '"><i class="bi ' + ic[0] + '"></i></div>'
                + '<div class="act-body">'
                + '<div class="act-title">' + esc(r.nm || r.product_id || '—') + '</div>'
                + '<div class="act-meta">' + esc(r.act) + ' · ' + esc(r.field) + ' · ' + esc(r.user) + '</div>'
                + '</div>'
                + '<div class="act-time">' + esc(ts) + '</div>'
                + '</div>';
        }).join('');
    }

    /* ════════════════════════════════════════
       EQUIP CATS
    ════════════════════════════════════════ */
    function renderEquipCats(cats, total) {
        var el = document.getElementById('equipCats');
        if (!el) return;
        if (!cats || !cats.length) {
            el.innerHTML = '<div class="empty"><i class="bi bi-inbox"></i><p>No equipment data.</p></div>';
            return;
        }
        var catColors = ['#00d4aa', '#0097ff', '#f59e0b', '#8b5cf6', '#ef4444', '#10b981'];
        var html = cats.map(function (c, i) {
            var w = total > 0 ? Math.round((c.cnt / total) * 100) : 0;
            var col = catColors[i % catColors.length];
            return '<div class="eq-cat-row">'
                + '<div class="eq-cat-name">' + esc(c.cat) + '</div>'
                + '<div class="eq-cat-bar"><div class="eq-cat-fill" style="width:' + w + '%;background:' + col + ';"></div></div>'
                + '<div class="eq-cat-val" style="color:' + col + '">' + c.cnt + '</div>'
                + '</div>';
        }).join('');
        html += '<div style="margin-top:8px;padding-top:8px;border-top:1px solid var(--border);'
            + 'font-size:11.5px;color:var(--tx-muted);display:flex;justify-content:space-between;">'
            + '<span>Total equipment</span><strong style="color:var(--accent)">' + total + '</strong></div>';
        el.innerHTML = html;
    }

    /* ════════════════════════════════════════════════════════════
       EXTERNAL LINKS
    ════════════════════════════════════════════════════════════ */

    var EXT_LS_KEY = 'mfg-ext-links';
    var extLinks = [];            /* working copy */
    var mlEditIdx = -1;           /* -1 = add mode, N = edit mode */

    /* palette of accent colors for cards */
    var EXT_COLORS = [
        { hex: '#00d4aa', bg: 'rgba(0,212,170,.12)' },
        { hex: '#0097ff', bg: 'rgba(0,151,255,.12)' },
        { hex: '#f59e0b', bg: 'rgba(245,158,11,.12)' },
        { hex: '#8b5cf6', bg: 'rgba(139,92,246,.12)' },
        { hex: '#ef4444', bg: 'rgba(239,68,68,.12)' },
        { hex: '#10b981', bg: 'rgba(16,185,129,.12)' },
        { hex: '#f97316', bg: 'rgba(249,115,22,.12)' },
        { hex: '#06b6d4', bg: 'rgba(6,182,212,.12)' }
    ];

    /* icons to show in picker */
    var EXT_ICONS = [
        'bi-globe2', 'bi-link-45deg', 'bi-box-arrow-up-right',
        'bi-kanban', 'bi-trello', 'bi-slack', 'bi-github', 'bi-git',
        'bi-google', 'bi-microsoft', 'bi-youtube', 'bi-linkedin',
        'bi-calendar3', 'bi-clipboard-check', 'bi-bar-chart-fill',
        'bi-database', 'bi-server', 'bi-cpu', 'bi-display', 'bi-laptop',
        'bi-file-earmark-text', 'bi-folder2', 'bi-cloud', 'bi-cloud-upload',
        'bi-people', 'bi-building', 'bi-briefcase', 'bi-gear',
        'bi-tools', 'bi-wrench', 'bi-bug', 'bi-code-slash',
        'bi-book', 'bi-journal-text', 'bi-chat-dots', 'bi-envelope',
        'bi-bell', 'bi-trophy', 'bi-star', 'bi-heart'
    ];

    var mlSelectedIcon = 'bi-globe2';
    var mlSelectedColor = 0;  /* index into EXT_COLORS */

    /* ── LOAD ── */
    function loadExtLinks() {
        try {
            PageMethods.GetExtLinks(function (data) {
                if (data && data.length > 0) {
                    extLinks = data.map(function (d, i) {
                        return {
                            title: d.title,
                            url: d.url,
                            icon: d.icon || 'bi-globe2',
                            colorIdx: i % EXT_COLORS.length
                        };
                    });
                    localStorage.setItem(EXT_LS_KEY, JSON.stringify(extLinks));
                } else {
                    extLinks = lsLoad();
                }
                renderExtLinks();
            }, function () {
                extLinks = lsLoad();
                renderExtLinks();
            });
        } catch (e) {
            extLinks = lsLoad();
            renderExtLinks();
        }
    }

    function lsLoad() {
        try { var s = localStorage.getItem(EXT_LS_KEY); return s ? JSON.parse(s) : []; } catch (e) { return []; }
    }

    /* ── RENDER CARDS ── */
    function renderExtLinks() {
        var el = document.getElementById('extLinksGrid');
        if (!el) return;

        var cnt = document.getElementById('extLinkCount');
        if (cnt) cnt.textContent = extLinks.length ? '(' + extLinks.length + ')' : '';

        if (!extLinks.length) {
            el.innerHTML = '<div style="grid-column:1/-1;padding:28px;text-align:center;color:var(--tx-muted);">'
                + '<i class="bi bi-link-45deg" style="font-size:30px;display:block;margin-bottom:8px;opacity:.2;"></i>'
                + '<div style="font-size:12.5px;">No external links yet.</div>'
                + '<div style="font-size:11.5px;margin-top:4px;">Click <strong>Manage</strong> to add links to external websites.</div>'
                + '</div>';
            return;
        }

        var html = extLinks.map(function (lk, i) {
            var ci = (lk.colorIdx !== undefined) ? lk.colorIdx % EXT_COLORS.length : i % EXT_COLORS.length;
            var col = EXT_COLORS[ci];
            var safeUrl = (lk.url || '#').replace(/"/g, '%22');
            return '<a href="' + safeUrl + '" target="_blank" rel="noopener noreferrer" class="ext-card"'
                + ' style="--ext-c:' + col.hex + ';--ext-bg:' + col.bg + ';--ext-a:' + col.bg + '">'
                + '<div class="ext-card-ico"><i class="bi ' + esc(lk.icon || 'bi-globe2') + '"></i></div>'
                + '<div class="ext-card-name" title="' + esc(lk.title) + '">' + esc(lk.title) + '</div>'
                + '<div class="ext-card-url">' + esc(friendlyUrl(lk.url)) + '</div>'
                + '</a>';
        }).join('');

        el.innerHTML = html;
    }

    function friendlyUrl(url) {
        try {
            var u = new URL(url);
            return u.hostname.replace(/^www\./, '');
        } catch (e) { return url || ''; }
    }

    /* ════════════════════════════════════════
       MODAL OPEN / CLOSE
    ════════════════════════════════════════ */
    function openExtModal() {
        buildIconPicker();
        buildColorPicker();
        mlEditIdx = -1;
        mlResetForm();
        mlRenderList();
        var m = document.getElementById('extModal');
        m.style.display = 'flex';
        requestAnimationFrame(function () { m.classList.add('open'); });
    }

    function closeExtModal() {
        var m = document.getElementById('extModal');
        m.classList.remove('open');
        setTimeout(function () { m.style.display = 'none'; }, 250);
    }

    /* ── BUILD ICON PICKER ── */
    function buildIconPicker() {
        var el = document.getElementById('iconPicker');
        if (!el || el.children.length > 0) return; /* only build once */
        el.innerHTML = EXT_ICONS.map(function (ic) {
            return '<div class="icon-opt' + (ic === mlSelectedIcon ? ' selected' : '') + '"'
                + ' data-icon="' + ic + '" title="' + ic + '" onclick="mlSelectIcon(this)">'
                + '<i class="bi ' + ic + '"></i></div>';
        }).join('');
    }

    function mlSelectIcon(el) {
        document.querySelectorAll('.icon-opt').forEach(function (e) { e.classList.remove('selected'); });
        el.classList.add('selected');
        mlSelectedIcon = el.dataset.icon;
    }

    /* ── BUILD COLOR PICKER ── */
    function buildColorPicker() {
        var el = document.getElementById('colorOpts');
        if (!el || el.children.length > 0) return;
        el.innerHTML = EXT_COLORS.map(function (c, i) {
            return '<div class="color-swatch' + (i === mlSelectedColor ? ' selected' : '') + '"'
                + ' style="background:' + c.hex + '"'
                + ' title="' + c.hex + '" onclick="mlSelectColor(' + i + ',this)"></div>';
        }).join('');
    }

    function mlSelectColor(idx, el) {
        document.querySelectorAll('.color-swatch').forEach(function (e) { e.classList.remove('selected'); });
        el.classList.add('selected');
        mlSelectedColor = idx;
    }

    /* ── RENDER LIST ── */
    function mlRenderList() {
        var el = document.getElementById('mlList');
        if (!el) return;
        if (!extLinks.length) {
            el.innerHTML = '<div style="font-size:12px;color:var(--tx-muted);padding:4px 0 8px;">No links yet — add one below.</div>';
            return;
        }
        el.innerHTML = extLinks.map(function (lk, i) {
            var ci = (lk.colorIdx !== undefined) ? lk.colorIdx % EXT_COLORS.length : i % EXT_COLORS.length;
            var col = EXT_COLORS[ci].hex;
            return '<div class="ml-item" id="mli-' + i + '">'
                + '<div class="ml-item-ico" style="background:' + EXT_COLORS[ci].bg + ';color:' + col + '">'
                + '<i class="bi ' + esc(lk.icon) + '"></i></div>'
                + '<div class="ml-item-info">'
                + '<div class="ml-item-title">' + esc(lk.title) + '</div>'
                + '<div class="ml-item-url">' + esc(lk.url) + '</div>'
                + '</div>'
                + '<div class="ml-item-actions">'
                + (i > 0 ? '<button class="ml-act up-btn" title="Move up" onclick="mlMove(' + i + ',-1)"><i class="bi bi-arrow-up"></i></button>' : '')
                + (i < extLinks.length - 1 ? '<button class="ml-act dn-btn" title="Move down" onclick="mlMove(' + i + ',1)"><i class="bi bi-arrow-down"></i></button>' : '')
                + '<button class="ml-act" title="Edit" onclick="mlStartEdit(' + i + ')" style="color:var(--accent-2);"><i class="bi bi-pencil"></i></button>'
                + '<button class="ml-act del-btn" title="Remove" onclick="mlDelete(' + i + ')"><i class="bi bi-trash3"></i></button>'
                + '</div>'
                + '</div>';
        }).join('');
    }

    /* ── FORM RESET ── */
    function mlResetForm() {
        document.getElementById('mlTitle').value = '';
        document.getElementById('mlUrl').value = '';
        mlSelectedIcon = 'bi-globe2';
        mlSelectedColor = 0;
        document.querySelectorAll('.icon-opt').forEach(function (e) {
            e.classList.toggle('selected', e.dataset.icon === 'bi-globe2');
        });
        document.querySelectorAll('.color-swatch').forEach(function (e, i) {
            e.classList.toggle('selected', i === 0);
        });
        setText('mlFormTitle', 'Add New Link');
        setText('mlAddBtnTxt', 'Add Link');
        document.getElementById('mlAddBtn').querySelector('i').className = 'bi bi-plus-lg';
        mlEditIdx = -1;
        var st = document.getElementById('mlStatus');
        st.className = 'ml-status';
        st.textContent = '';
    }

    /* ── ADD / UPDATE ── */
    function mlAddOrUpdate() {
        var title = (document.getElementById('mlTitle').value || '').trim();
        var url = (document.getElementById('mlUrl').value || '').trim();
        if (!title) { mlShowStatus('err', 'Title is required.'); return; }
        if (!url) { mlShowStatus('err', 'URL is required.'); return; }
        if (!/^https?:\/\//i.test(url)) url = 'https://' + url;

        var obj = { title: title, url: url, icon: mlSelectedIcon, colorIdx: mlSelectedColor };

        if (mlEditIdx >= 0 && mlEditIdx < extLinks.length) {
            extLinks[mlEditIdx] = obj;
            mlShowStatus('ok', 'Link updated. Click "Save to DB" to persist.');
        } else {
            extLinks.push(obj);
            mlShowStatus('ok', 'Link added. Click "Save to DB" to persist.');
        }

        mlResetForm();
        mlRenderList();
    }

    /* ── START EDIT ── */
    function mlStartEdit(idx) {
        mlEditIdx = idx;
        var lk = extLinks[idx];
        document.getElementById('mlTitle').value = lk.title || '';
        document.getElementById('mlUrl').value = lk.url || '';
        mlSelectedIcon = lk.icon || 'bi-globe2';
        mlSelectedColor = (lk.colorIdx !== undefined) ? lk.colorIdx : idx % EXT_COLORS.length;
        document.querySelectorAll('.icon-opt').forEach(function (e) {
            e.classList.toggle('selected', e.dataset.icon === mlSelectedIcon);
        });
        document.querySelectorAll('.color-swatch').forEach(function (e, i) {
            e.classList.toggle('selected', i === mlSelectedColor);
        });
        setText('mlFormTitle', 'Edit Link');
        setText('mlAddBtnTxt', 'Update Link');
        document.getElementById('mlAddBtn').querySelector('i').className = 'bi bi-check2';
        document.getElementById('mlTitle').focus();
        var st = document.getElementById('mlStatus');
        st.className = 'ml-status';
        st.textContent = '';
    }

    /* ── DELETE ── */
    function mlDelete(idx) {
        extLinks.splice(idx, 1);
        if (mlEditIdx === idx) mlResetForm();
        else if (mlEditIdx > idx) mlEditIdx--;
        mlRenderList();
    }

    /* ── MOVE ── */
    function mlMove(idx, dir) {
        var ni = idx + dir;
        if (ni < 0 || ni >= extLinks.length) return;
        var tmp = extLinks[idx]; extLinks[idx] = extLinks[ni]; extLinks[ni] = tmp;
        mlRenderList();
    }

    /* ── SAVE TO DB ── */
    function mlSaveAll() {
        var btn = document.getElementById('mlSaveBtn');
        btn.disabled = true;
        btn.innerHTML = '<i class="bi bi-hourglass-split"></i> Saving…';

        var json = JSON.stringify(extLinks.map(function (l) {
            return { title: l.title, url: l.url, icon: l.icon || 'bi-globe2' };
        }));

        try {
            PageMethods.SaveExtLinks(json, function (res) {
                btn.disabled = false;
                btn.innerHTML = '<i class="bi bi-cloud-check"></i> Save to DB';
                if (res === 'OK') {
                    localStorage.setItem(EXT_LS_KEY, JSON.stringify(extLinks));
                    renderExtLinks();
                    mlShowStatus('ok', 'Saved to database successfully!');
                    showToast('success', 'External links saved.');
                    setTimeout(closeExtModal, 900);
                } else {
                    /* DB error — still save to localStorage */
                    localStorage.setItem(EXT_LS_KEY, JSON.stringify(extLinks));
                    renderExtLinks();
                    mlShowStatus('err', 'DB error: ' + res + '. Saved to browser only.');
                }
            }, function (err) {
                btn.disabled = false;
                btn.innerHTML = '<i class="bi bi-cloud-check"></i> Save to DB';
                /* PageMethods unavailable — fallback to localStorage only */
                localStorage.setItem(EXT_LS_KEY, JSON.stringify(extLinks));
                renderExtLinks();
                mlShowStatus('err', 'Could not reach server. Saved to browser cache.');
            });
        } catch (e) {
            btn.disabled = false;
            btn.innerHTML = '<i class="bi bi-cloud-check"></i> Save to DB';
            localStorage.setItem(EXT_LS_KEY, JSON.stringify(extLinks));
            renderExtLinks();
            mlShowStatus('err', 'Saved to browser cache (PageMethods unavailable).');
        }
    }

    function mlShowStatus(type, msg) {
        var el = document.getElementById('mlStatus');
        el.className = 'ml-status ' + type;
        el.textContent = msg;
    }

    /* ════════════════════════════════════════
       TOASTS
    ════════════════════════════════════════ */
    function showToast(type, msg) {
        var el = document.getElementById(type === 'success' ? 'successToast' : 'errorToast');
        var mg = document.getElementById(type === 'success' ? 'successMessage' : 'errorMessage');
        if (!el || !mg) return;
        mg.textContent = msg;
        if (typeof bootstrap !== 'undefined') new bootstrap.Toast(el, { autohide: true, delay: 3500 }).show();
    }
    window.showToast = showToast;
</script>
</body>
</html>
