<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="preventivemaintenance.aspx.vb"
    Inherits="WebCRUD.preventivemaintenance" ClientIDMode="Static"
    EnableEventValidation="false" %>
<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
<title>Preventive Maintenance</title>
<script>(function () { var t = localStorage.getItem('mfg-theme') || 'light'; var h = document.documentElement; h.setAttribute('data-theme', t); h.style.background = t === 'dark' ? '#0a0f1e' : '#f0f4f8'; h.style.colorScheme = t === 'dark' ? 'dark' : 'light'; })();</script>
<link href="../../Assets/css/bootstrap.min.css" rel="stylesheet" />
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" />
<link rel="preconnect" href="https://fonts.googleapis.com" />
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin="true" />
<link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@300;400;500;600;700&family=JetBrains+Mono:wght@400;500&display=swap" rel="stylesheet" />
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons/font/bootstrap-icons.css" />
<link rel="stylesheet" href="../../Assets/css/mfg-theme.css" />
<script src="https://cdnjs.cloudflare.com/ajax/libs/xlsx/0.18.5/xlsx.full.min.js"></script>
<style>
html,body{transition:background .25s,color .25s!important;}

/* ── LS HERO ── */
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

.ls-hero-tag{
    font-size:9px;
    font-weight:700;
    letter-spacing:2.5px;
    text-transform:uppercase;
    color:#a5b4fc;
    font-family:'JetBrains Mono', monospace;
}

.ls-hero-title{
    font:var(--font-disp);
    font-size:clamp(36px,2.5vw,22px);
    font-weight:800;
    color:#fff;
    letter-spacing:-.5px;
    line-height:1;
    margin-top:10px;
}

.ls-hero-title span{
    background:linear-gradient(90deg,#818cf8,#a78bfa);
    -webkit-background-clip:text;
    -webkit-text-fill-color:transparent;
}

.ls-hero .breadcrumb-actions{
    position:relative;
    z-index:1;
    display:flex;
    align-items:center;
    gap:8px;
    flex-wrap:wrap;
}

/* live badge */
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


.slide-panel{background:var(--bg-surface);border:1px solid var(--border);border-radius:var(--r-md);box-shadow:var(--sh-sm);margin-bottom:12px;overflow:hidden;max-height:0;opacity:0;transition:max-height .38s cubic-bezier(.4,0,.2,1),opacity .28s ease;}
.slide-panel.open{max-height:1100px;opacity:1;}
.panel-hdr{display:flex;align-items:center;justify-content:space-between;padding:12px 16px;border-bottom:1px solid var(--border);}
.panel-title{font-size:13.5px;font-weight:700;color:var(--tx-pri);display:flex;align-items:center;gap:8px;}
.panel-title i{color:var(--accent);}
.panel-body{padding:16px;}
.mbtn-x{background:none;border:none;cursor:pointer;color:var(--tx-muted);font-size:17px;padding:3px 7px;border-radius:6px;transition:all .15s;line-height:1;}
.mbtn-x:hover{color:var(--tx-pri);background:var(--bg-surface2);}
.fgrid{display:grid;grid-template-columns:1fr 1fr;gap:14px;}
.fgrid.g3{grid-template-columns:1fr 1fr 1fr;}
.fgrid .fcol2{grid-column:1/-1;}
@media(max-width:768px){.fgrid,.fgrid.g3{grid-template-columns:1fr;}}
.fld label{display:block;font-size:10.5px;font-weight:700;color:var(--tx-muted);text-transform:uppercase;letter-spacing:.06em;margin-bottom:5px;}
.fld label.req::after{content:" *";color:var(--danger);}
.fld input,.fld select,.fld textarea{width:100%;padding:8px 11px;border:1px solid var(--border);border-radius:var(--r-sm);background:var(--bg-surface2);color:var(--tx-pri);font-size:13px;font-family:var(--font);outline:none;transition:border-color .18s,box-shadow .18s;}
.fld input:focus,.fld select:focus,.fld textarea:focus{border-color:var(--accent);box-shadow:0 0 0 3px rgba(0,212,170,.1);}
[data-theme="dark"] .fld input,[data-theme="dark"] .fld select,[data-theme="dark"] .fld textarea{background:var(--bg-surface2);}
[data-theme="dark"] .fld select option{background:#1a2235;}
.fld textarea{resize:vertical;min-height:60px;}
.form-footer{display:flex;gap:8px;justify-content:flex-end;margin-top:14px;padding-top:12px;border-top:1px solid var(--border);}
/* station hint */
.sta-hint{font-size:11px;color:var(--tx-muted);margin-top:4px;display:flex;align-items:center;gap:4px;}
/* filter */
.filter-card{background:var(--bg-surface);border:1px solid var(--border);border-radius:var(--r-md);padding:12px 16px;margin-bottom:12px;box-shadow:var(--sh-sm);}
.filter-row{display:flex;gap:10px;align-items:flex-end;flex-wrap:wrap;}
.fg{display:flex;flex-direction:column;gap:4px;flex:1;min-width:130px;}
.fg.sm{max-width:180px;} .fg.auto{flex:0 0 auto;}
.flabel{font-size:10.5px;font-weight:700;color:var(--tx-muted);text-transform:uppercase;letter-spacing:.06em;}
.fctrl{padding:7px 10px;font-size:12.5px;font-family:var(--font);border:1px solid var(--border);border-radius:var(--r-sm);background:var(--bg-surface2);color:var(--tx-pri);width:100%;outline:none;transition:border-color .18s;}
.fctrl:focus{border-color:var(--accent);}
[data-theme="dark"] .fctrl option{background:var(--bg-surface2);}
/* cards */
.pm-grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(340px,1fr));gap:14px;}
@media(max-width:600px){.pm-grid{grid-template-columns:1fr;}}
.pm-card{background:var(--bg-surface);border:1px solid var(--border);border-radius:var(--r-md);box-shadow:var(--sh-sm);overflow:hidden;transition:transform .18s,box-shadow .18s,border-color .18s,background .25s;}
.pm-card:hover{transform:translateY(-2px);box-shadow:var(--sh-md);}
.pm-card.overdue{border-color:rgba(239,68,68,.45);box-shadow:0 0 0 1px rgba(239,68,68,.15),var(--sh-sm);}
.pm-card.due-soon{border-color:rgba(245,158,11,.45);}
.pm-card.ok{border-color:rgba(0,212,170,.3);}
.pm-card-hdr{padding:12px 14px;display:flex;align-items:flex-start;justify-content:space-between;gap:8px;border-bottom:1px solid var(--border);}
.pm-card-info{flex:1;min-width:0;}
.pm-card-name{font-size:14px;font-weight:700;color:var(--tx-pri);white-space:nowrap;overflow:hidden;text-overflow:ellipsis;}
.pm-card-sub{font-size:11.5px;color:var(--tx-muted);margin-top:2px;display:flex;align-items:center;gap:6px;flex-wrap:wrap;}
.pm-card-tag{font-family:var(--font-mono);font-size:10px;background:var(--bg-surface2);color:var(--tx-sec);border:1px solid var(--border);border-radius:4px;padding:1px 6px;}
.pm-status-badge{display:inline-flex;align-items:center;gap:5px;padding:3px 9px;border-radius:100px;font-size:11px;font-weight:700;white-space:nowrap;flex-shrink:0;}
.badge-overdue{background:rgba(239,68,68,.12);color:var(--danger);}
.badge-soon{background:rgba(245,158,11,.12);color:#f59e0b;}
.badge-ok{background:rgba(0,212,170,.12);color:var(--accent);}
.badge-new{background:rgba(0,151,255,.12);color:var(--accent-2);}
.pm-card-body{padding:12px 14px;display:flex;flex-direction:column;gap:8px;}
.pm-row{display:flex;align-items:flex-start;gap:8px;font-size:12px;}
.pm-row-lbl{color:var(--tx-muted);width:90px;flex-shrink:0;font-size:11px;font-weight:600;text-transform:uppercase;letter-spacing:.04em;padding-top:1px;}
.pm-row-val{color:var(--tx-pri);font-weight:500;flex:1;}
.pm-row-val.mono{font-family:var(--font-mono);font-size:12px;}
.pm-progress{height:5px;background:var(--border);border-radius:100px;overflow:hidden;margin-top:2px;}
.pm-prog-fill{height:100%;border-radius:100px;transition:width .4s ease;}
.pm-card-ftr{padding:10px 14px;border-top:1px solid var(--border);display:flex;gap:6px;justify-content:flex-end;align-items:center;}
.btn-dopm{background:linear-gradient(135deg,var(--accent),var(--accent-2));color:#0f172a;border:none;border-radius:var(--r-sm);padding:7px 14px;font-size:12.5px;font-weight:700;font-family:var(--font);cursor:pointer;display:inline-flex;align-items:center;gap:6px;transition:opacity .18s,transform .18s;box-shadow:0 2px 8px rgba(0,212,170,.3);}
.btn-dopm:hover{opacity:.9;transform:translateY(-1px);}
.btn-hist{background:none;border:1px solid var(--border);color:var(--tx-sec);border-radius:var(--r-sm);padding:6px 12px;font-size:12px;font-weight:600;font-family:var(--font);cursor:pointer;display:inline-flex;align-items:center;gap:5px;transition:all .15s;}
.btn-hist:hover{border-color:var(--accent-2);color:var(--accent-2);}
.btn-del-sm{background:none;border:1px solid var(--border);color:var(--tx-muted);border-radius:var(--r-sm);padding:6px 9px;font-size:13px;cursor:pointer;transition:all .15s;}
.btn-del-sm:hover{border-color:var(--danger);color:var(--danger);background:rgba(239,68,68,.06);}
/* modal */
.mfg-modal{background:rgba(10,15,30,.65);backdrop-filter:blur(8px);opacity:0;position:fixed;inset:0;z-index:-1;display:flex;align-items:center;justify-content:center;pointer-events:none;transition:opacity .22s;}
.mfg-modal.open{opacity:1;z-index:9100;pointer-events:auto;cursor:default;}
.mbox{background:var(--bg-surface);border:1px solid var(--border);border-radius:var(--r-lg);box-shadow:var(--sh-lg);width:96%;max-width:760px;max-height:92vh;overflow-y:auto;padding:22px 26px;transform:translateY(12px);transition:transform .22s;cursor:default;}
.mfg-modal.open .mbox{transform:translateY(0);}
.mbox.wide{max-width:980px;}
.mhdr{display:flex;align-items:center;justify-content:space-between;border-bottom:1px solid var(--border);padding-bottom:12px;margin-bottom:16px;}
.mhdr-l{display:flex;align-items:center;gap:10px;}
.mhdr-ic{width:34px;height:34px;border-radius:9px;display:flex;align-items:center;justify-content:center;font-size:16px;}
.mhdr h4{margin:0;font-size:15px;font-weight:700;color:var(--tx-pri);}
.mftr{border-top:1px solid var(--border);padding-top:14px;margin-top:16px;display:flex;justify-content:flex-end;gap:8px;}
/* camera */
.cam-section{margin-bottom:0;}
.cam-lbl{font-size:11px;font-weight:700;color:var(--tx-muted);text-transform:uppercase;letter-spacing:.06em;margin-bottom:6px;display:flex;align-items:center;justify-content:space-between;}
.cam-lbl i{color:var(--accent);}
.cam-lbl-left{display:flex;align-items:center;gap:6px;}
.cam-wrap{position:relative;border:2px dashed var(--border);border-radius:var(--r-md);overflow:hidden;background:var(--bg-surface2);min-height:160px;display:flex;align-items:center;justify-content:center;flex-direction:column;transition:border-color .18s;}
.cam-wrap.active{border-color:var(--accent);border-style:solid;}
video.cam-video{width:100%;max-height:220px;object-fit:cover;display:none;}
video.cam-video.on{display:block;}
canvas.cam-canvas{display:none;}
/* multi-photo strip */
.img-strip{display:flex;gap:6px;flex-wrap:wrap;padding:8px;min-height:48px;}
.img-strip-item{position:relative;width:80px;height:80px;border-radius:var(--r-sm);overflow:hidden;border:2px solid var(--border);cursor:pointer;flex-shrink:0;transition:border-color .15s;}
.img-strip-item:hover{border-color:var(--accent);}
.img-strip-item img{width:100%;height:100%;object-fit:cover;}
.img-strip-del{position:absolute;top:2px;right:2px;background:rgba(239,68,68,.9);border:none;border-radius:50%;width:18px;height:18px;font-size:10px;color:#fff;cursor:pointer;display:flex;align-items:center;justify-content:center;line-height:1;}
.img-strip-add{width:80px;height:80px;border:2px dashed var(--border);border-radius:var(--r-sm);display:flex;align-items:center;justify-content:center;flex-direction:column;cursor:pointer!important;color:var(--tx-muted);font-size:11px;gap:3px;transition:all .15s;flex-shrink:0;position:relative;z-index:2;}
.img-strip-add:hover{border-color:var(--accent);color:var(--accent);}
.img-strip-add i{font-size:20px;}
.cam-btns{display:flex;gap:6px;padding:6px 8px;background:var(--bg-surface2);border-top:1px solid var(--border);}
.cam-btn{flex:1;padding:6px;font-size:12px;font-weight:600;font-family:var(--font);border:none;border-radius:var(--r-sm);cursor:pointer!important;display:flex;align-items:center;justify-content:center;gap:5px;transition:all .15s;position:relative;z-index:2;}
.cam-btn.start{background:var(--accent);color:#0f172a;}
.cam-btn.start:hover{opacity:.88;}
.cam-btn.capture{background:var(--accent-2);color:#fff;}
.cam-btn.capture:hover{opacity:.88;}
.cam-btn.stop{background:var(--danger);color:#fff;}
.cam-btn.stop:hover{opacity:.88;}
.cam-btn.upload{background:var(--bg-surface);color:var(--tx-sec);border:1px solid var(--border);}
.cam-btn.upload:hover{border-color:var(--accent);color:var(--accent);}
.cam-btn:disabled{opacity:.45;cursor:not-allowed;}
.cam-count{font-size:10.5px;color:var(--tx-muted);padding:3px 8px;text-align:center;}
/* history */
.hist-tbl{width:100%;border-collapse:collapse;font-size:12px;}
.hist-tbl thead th{background:var(--thead-bg)!important;color:var(--tx-muted);font-size:10.5px;font-weight:700;text-transform:uppercase;letter-spacing:.05em;padding:9px 12px;border-bottom:2px solid var(--border);text-align:left;position:sticky;top:0;z-index:2;}
.hist-tbl tbody td{padding:8px 12px;border-bottom:1px solid var(--border);color:var(--tx-pri);vertical-align:middle;}
.hist-tbl tbody tr:last-child td{border-bottom:none;}
.hist-tbl tbody tr:hover{background:var(--row-hover);}
.hist-tbl tbody tr:nth-child(odd){background:var(--stripe);}
.status-pill{display:inline-block;padding:2px 9px;border-radius:100px;font-size:11px;font-weight:700;}
.sp-done{background:rgba(0,212,170,.12);color:var(--accent);}
.sp-defer{background:rgba(245,158,11,.12);color:#f59e0b;}
.sp-issue{background:rgba(239,68,68,.12);color:var(--danger);}
.img-view-btn{background:none;border:1px solid var(--border);border-radius:5px;cursor:pointer;color:var(--tx-muted);padding:4px 8px;font-size:11px;transition:all .15s;display:inline-flex;align-items:center;gap:4px;}
.img-view-btn:hover{border-color:var(--accent-2);color:var(--accent-2);}
/* lightbox / image viewer */
.lb-overlay{position:fixed;inset:0;background:rgba(0,0,0,.92);z-index:9999;display:none;flex-direction:column;align-items:center;justify-content:center;cursor:default;}
.lb-overlay.show{display:flex;}
.lb-main{max-width:90vw;max-height:80vh;border-radius:var(--r-md);box-shadow:0 20px 60px rgba(0,0,0,.8);object-fit:contain;}
.lb-strip{display:flex;gap:8px;margin-top:12px;flex-wrap:wrap;justify-content:center;}
.lb-thumb{width:56px;height:56px;border-radius:6px;object-fit:cover;cursor:pointer;border:2px solid transparent;opacity:.65;transition:all .15s;}
.lb-thumb.active{border-color:var(--accent);opacity:1;}
.lb-close{position:fixed;top:14px;right:18px;background:rgba(255,255,255,.1);border:1px solid rgba(255,255,255,.2);color:#fff;border-radius:50%;width:36px;height:36px;font-size:18px;cursor:pointer;display:flex;align-items:center;justify-content:center;z-index:10000;}
.lb-close:hover{background:var(--danger);border-color:var(--danger);}
.lb-nav{position:fixed;top:50%;transform:translateY(-50%);background:rgba(255,255,255,.1);border:1px solid rgba(255,255,255,.2);color:#fff;border-radius:50%;width:40px;height:40px;font-size:20px;cursor:pointer;display:flex;align-items:center;justify-content:center;z-index:10000;}
.lb-nav:hover{background:rgba(255,255,255,.25);}
.lb-prev{left:16px;}
.lb-next{right:16px;}
/* stats */
.stats-bar{display:flex;gap:10px;margin-bottom:14px;flex-wrap:wrap;}
.stat-chip{background:var(--bg-surface);border:1px solid var(--border);border-radius:var(--r-md);padding:10px 16px;display:flex;align-items:center;gap:10px;box-shadow:var(--sh-sm);flex:1;min-width:120px;}
.stat-ico{width:32px;height:32px;border-radius:8px;display:flex;align-items:center;justify-content:center;font-size:15px;flex-shrink:0;}
.stat-val{font-size:20px;font-weight:700;font-family:var(--font-mono);color:var(--tx-pri);line-height:1;}
.stat-lbl{font-size:10.5px;color:var(--tx-muted);}
.empty-state{text-align:center;padding:48px 24px;color:var(--tx-muted);}
.empty-state i{font-size:40px;display:block;margin-bottom:12px;opacity:.25;}
.empty-state h5{font-size:15px;font-weight:700;color:var(--tx-sec);margin-bottom:6px;}
.empty-state p{font-size:13px;}
/* ── LOADING STATES ── */
.spinner{display:inline-block;width:20px;height:20px;border:2.5px solid var(--border);
  border-top-color:var(--accent);border-radius:50%;animation:spin .7s linear infinite;}
.spinner-lg{width:36px;height:36px;border-width:3px;}
@keyframes spin{to{transform:rotate(360deg);}}
.loading-row td{text-align:center;padding:28px!important;color:var(--tx-muted);}
.loading-overlay{position:fixed;inset:0;background:rgba(10,15,30,.55);
  backdrop-filter:blur(4px);z-index:9200;display:none;
  align-items:center;justify-content:center;flex-direction:column;gap:12px;}
.loading-overlay.show{display:flex;}
.loading-card{background:var(--bg-surface);border:1px solid var(--border);
  border-radius:var(--r-md);padding:20px 28px;display:flex;align-items:center;gap:14px;
  box-shadow:var(--sh-lg);}
.loading-text{font-size:13px;font-weight:600;color:var(--tx-pri);}
.sk-row{height:36px;background:linear-gradient(90deg,var(--bg-surface2) 25%,var(--border) 50%,var(--bg-surface2) 75%);
  background-size:200% 100%;animation:shim 1.3s infinite;border-radius:6px;margin-bottom:6px;}
@keyframes shim{0%{background-position:200% 0}100%{background-position:-200% 0}}
.lb-loading{position:absolute;inset:0;background:rgba(0,0,0,.5);
  display:none;align-items:center;justify-content:center;border-radius:var(--r-md);}
.lb-loading.show{display:flex;}
/* live camera in PM modal */
.live-cam-wrap{border:2px dashed var(--border);border-radius:var(--r-md);background:var(--bg-surface2);min-height:140px;height:200px;position:relative;overflow:hidden;}
.live-cam-wrap video{width:100%;max-height:200px;object-fit:cover;display:none;position:relative;z-index:1;}
.live-cam-wrap video.on{display:block;}
/* placeholder: centered, pointer-events:none so it NEVER blocks clicks */
.live-cam-placeholder{position:absolute;inset:0;display:flex;flex-direction:column;
  align-items:center;justify-content:center;text-align:center;padding:12px;
  color:var(--tx-muted);pointer-events:none;z-index:0;}
.live-cam-placeholder i{font-size:28px;display:block;margin-bottom:6px;opacity:.35;}
.live-cam-placeholder p{font-size:11.5px;}
</style>
</head>
<body>
<form id="form1" runat="server">
<asp:ScriptManager ID="SM1" runat="server" EnablePageMethods="true" />
<iframe src="../../Controls/header.aspx" class="header-frame" id="hdrFrame" style="display:none;"></iframe>

<!-- TOAST -->
<div class="toast-container">
  <div id="toastOK" class="toast toast-success" role="alert" aria-live="assertive" aria-atomic="true">
    <div class="toast-header"><i class="fas fa-check-circle text-success me-2"></i><strong class="me-auto">Success</strong><button type="button" class="btn-close" data-bs-dismiss="toast"></button></div>
    <div class="toast-body" id="toastOKMsg"></div>
  </div>
  <div id="toastERR" class="toast toast-error" role="alert" aria-live="assertive" aria-atomic="true">
    <div class="toast-header"><i class="fas fa-exclamation-circle text-danger me-2"></i><strong class="me-auto">Error</strong><button type="button" class="btn-close" data-bs-dismiss="toast"></button></div>
    <div class="toast-body" id="toastERRMsg"></div>
  </div>
</div>

<!-- HIDDEN FIELDS (all outside UpdatePanel to avoid loss) -->
<asp:HiddenField ID="hfUser"         runat="server" Value="" />
<asp:HiddenField ID="hfIsAdmin"      runat="server" Value="0" />
<asp:HiddenField ID="hfData"         runat="server" Value="[]" />
<asp:HiddenField ID="hfLines"        runat="server" Value="[]" />
<asp:HiddenField ID="hfLineStation"  runat="server" Value="[]" />
<asp:HiddenField ID="hfCategories"   runat="server" Value="[]" />
<asp:HiddenField ID="hfError"        runat="server" Value="" />
<asp:HiddenField ID="hfToast"        runat="server" Value="" />
<asp:HiddenField ID="hfDoPMId"       runat="server" Value="" />
<asp:HiddenField ID="hfDeleteId"     runat="server" Value="" />
<asp:HiddenField ID="hfAddLine"      runat="server" Value="" />
<asp:HiddenField ID="hfAddStation"   runat="server" Value="" />
<!-- Multi-image: JSON arrays -->
<asp:HiddenField ID="hfImgsBefore"   runat="server" Value="[]" />
<asp:HiddenField ID="hfImgsAfter"    runat="server" Value="[]" />
<!-- Hidden form buttons -->
<asp:Button ID="btnAddEquip"     runat="server" Style="display:none;" OnClick="btnAddEquip_Click" />
<asp:Button ID="btnDoPM"         runat="server" Style="display:none;" OnClick="btnDoPM_Click" />
<asp:Button ID="btnDeleteEquip"  runat="server" Style="display:none;" OnClick="btnDeleteEquip_Click" />

<!-- hfHistoryId OUTSIDE UpdatePanel so it persists through async postback -->
<asp:HiddenField ID="hfHistoryId" runat="server" Value="" />
<!-- UpdatePanel for History (async — no page reload) -->
<asp:UpdatePanel ID="upHistory" runat="server" UpdateMode="Conditional">
  <ContentTemplate>
    <asp:HiddenField ID="hfHistoryData" runat="server" Value="" />
    <asp:Button ID="btnLoadHistory" runat="server" Style="display:none;" OnClick="btnLoadHistory_Click" />
  </ContentTemplate>
  <Triggers>
    <asp:AsyncPostBackTrigger ControlID="btnLoadHistory" EventName="Click" />
  </Triggers>
</asp:UpdatePanel>

<!-- hfViewImages populated by PageMethods.GetImages -->

<div class="content-wrapper">
<div class="container-fluid">

    <div class="ls-hero">
        <div class="ls-hero-left">
            <div class="ls-hero-tag">Manufacturing · Maintenance</div>
            <div class="ls-hero-title">
                Preventive <span>Maintenance</span>
            </div>
            <div id="pmHeroTime">Ready</div>
        </div>

        <div class="breadcrumb-actions">
            <button type="button" class="btn btn-success" onclick="toggleAddPanel()">
              <i class="bi bi-plus-circle-fill"></i> Add Equipment
            </button>
            <button type="button" class="btn btn-export btn-sm" onclick="exportExcel()">
              <i class="bi bi-file-earmark-excel"></i> Export
            </button>
        </div>
    </div>

<!-- ADD PANEL — Line/Station populated client-side, NO AutoPostBack, NO modal close -->
<div class="slide-panel" id="addPanel">
  <div class="panel-hdr">
    <div class="panel-title"><i class="bi bi-plus-circle-fill"></i> Add PM Equipment</div>
    <button type="button" class="mbtn-x" onclick="closeAddPanel()"><i class="bi bi-x-lg"></i></button>
  </div>
  <div class="panel-body">
    <div class="fgrid">
      <div class="fld">
        <label class="req">Line</label>
        <select id="selAddLine" class="fctrl" onchange="addOnLineChange()">
          <option value="">-- Select Line --</option>
        </select>
      </div>
      <div class="fld">
        <label class="req">Station</label>
        <select id="selAddStation" class="fctrl" disabled>
          <option value="">-- Select Station --</option>
        </select>
        <div class="sta-hint" id="staHint"><i class="bi bi-arrow-left"></i> Select a line first</div>
      </div>
      <div class="fld">
        <label class="req">Equipment Name</label>
        <asp:TextBox ID="txtAddName" runat="server" placeholder="e.g. Robot Solder Fuji" />
      </div>
      <div class="fld">
        <label>Asset / Tag No.</label>
        <asp:TextBox ID="txtAddTag" runat="server" placeholder="e.g. RSF-001" />
      </div>
      <div class="fld">
        <label>Category</label>
        <asp:DropDownList ID="ddlAddCategory" runat="server" CssClass="fctrl">
          <asp:ListItem Value="">-- Select Category --</asp:ListItem>
        </asp:DropDownList>
      </div>
      <div class="fld">
        <label class="req">PM Interval (days)</label>
        <asp:TextBox ID="txtAddInterval" runat="server" TextMode="Number" Text="30" />
      </div>
      <div class="fld">
        <label>Last PM Date</label>
        <asp:TextBox ID="txtAddLastPM" runat="server" TextMode="Date" />
      </div>
      <div class="fld">
        <label>Default PIC</label>
        <asp:TextBox ID="txtAddPIC" runat="server" placeholder="Technician name" />
      </div>
      <div class="fld fcol2">
        <label>Remarks</label>
        <asp:TextBox ID="txtAddRemarks" runat="server" TextMode="MultiLine" Rows="2" placeholder="Optional notes..." />
      </div>
    </div>
    <div class="form-footer">
      <button type="button" class="btn btn-secondary" onclick="closeAddPanel()"><i class="bi bi-x"></i> Cancel</button>
      <button type="button" class="btn btn-success" onclick="submitAdd()"><i class="bi bi-check2-circle"></i> Save Equipment</button>
    </div>
  </div>
</div>

<!-- STATS -->
<div class="stats-bar" id="statsBar"></div>

<!-- FILTER -->
<div class="filter-card">
  <div class="filter-row">
    <div class="fg sm">
      <span class="flabel">Line</span>
      <select class="fctrl" id="filterLine" onchange="applyFilter()"><option value="">All Lines</option></select>
    </div>
    <div class="fg sm">
      <span class="flabel">Category</span>
      <select class="fctrl" id="filterCat" onchange="applyFilter()"><option value="">All Categories</option></select>
    </div>
    <div class="fg sm">
      <span class="flabel">Status</span>
      <select class="fctrl" id="filterStatus" onchange="applyFilter()">
        <option value="">All Status</option>
        <option value="overdue">Overdue</option>
        <option value="soon">Due Soon (≤7 days)</option>
        <option value="ok">OK</option>
      </select>
    </div>
    <div class="fg">
      <span class="flabel">Search</span>
      <input type="text" class="fctrl" id="filterSearch" placeholder="Equipment name, station, PIC..." oninput="applyFilter()" />
    </div>
    <div class="fg auto" style="align-self:flex-end;">
      <button type="button" class="btn btn-secondary btn-sm" onclick="clearFilter()"><i class="bi bi-x-circle"></i> Clear</button>
    </div>
  </div>
</div>

<!-- PM CARDS -->
<div class="pm-grid" id="pmGrid">
  <div style="grid-column:1/-1;">
    <div class="empty-state"><i class="bi bi-gear-wide-connected"></i><h5>Loading...</h5></div>
  </div>
</div>

</div></div>

<!-- ══ DO PM MODAL ══ -->
<div class="mfg-modal" id="modalDoPM">
  <div class="mbox" onclick="event.stopPropagation()">
    <div class="mhdr">
      <div class="mhdr-l">
        <div class="mhdr-ic" style="background:rgba(0,212,170,.12);color:var(--accent);"><i class="bi bi-tools"></i></div>
        <div>
          <h4 id="doPMTitle">Do PM</h4>
          <div style="font-size:11.5px;color:var(--tx-muted);" id="doPMSub"></div>
        </div>
      </div>
      <button class="mbtn-x" type="button" onclick="closeDoPM()"><i class="bi bi-x-lg"></i></button>
    </div>

    <div class="fgrid" style="margin-bottom:16px;">
      <div class="fld">
        <label class="req">PIC (Person In Charge)</label>
        <asp:TextBox ID="txtPMPic" runat="server" placeholder="Your name" />
      </div>
      <div class="fld">
        <label class="req">PM Status</label>
        <asp:DropDownList ID="ddlPMStatus" runat="server">
          <asp:ListItem Value="DONE">✅ Done — PM Completed</asp:ListItem>
          <asp:ListItem Value="DEFER">⏳ Deferred — Postponed</asp:ListItem>
          <asp:ListItem Value="ISSUE">⚠ Issue Found</asp:ListItem>
        </asp:DropDownList>
      </div>
      <div class="fld">
        <label>Condition Before PM</label>
        <asp:TextBox ID="txtCondBefore" runat="server" TextMode="MultiLine" Rows="2" placeholder="Equipment condition before PM..." />
      </div>
      <div class="fld">
        <label>Condition After PM</label>
        <asp:TextBox ID="txtCondAfter" runat="server" TextMode="MultiLine" Rows="2" placeholder="Equipment condition after PM..." />
      </div>
      <div class="fld fcol2">
        <label>Notes / Findings</label>
        <asp:TextBox ID="txtPMNotes" runat="server" TextMode="MultiLine" Rows="2" placeholder="Additional findings or actions taken..." />
      </div>
    </div>

    <!-- MULTI-PHOTO SECTION -->
    <div style="display:grid;grid-template-columns:1fr 1fr;gap:16px;">
      <!-- BEFORE -->
      <div class="cam-section">
        <div class="cam-lbl">
          <div class="cam-lbl-left"><i class="bi bi-camera-video"></i> Photos BEFORE PM</div>
          <span id="cntBefore" style="font-size:10.5px;color:var(--tx-muted);">0 photo(s)</span>
        </div>
        <div class="live-cam-wrap" id="liveWrapBefore">
          <video id="liveVideoBefore" class="cam-video" autoplay playsinline muted></video>
          <div class="live-cam-placeholder" id="livePlacBeforeE">
            <i class="bi bi-camera"></i><p>Camera preview</p>
          </div>
        </div>
        <canvas id="liveCvsBefore" style="display:none;"></canvas>
        <div class="cam-btns">
          <button type="button" class="cam-btn start"   id="btnLiveBeforeStart"   onclick="camStart('before')"><i class="bi bi-camera-video"></i></button>
          <button type="button" class="cam-btn capture" id="btnLiveBeforeCapture" onclick="camCapture('before')" disabled><i class="bi bi-record-circle"></i> Capture</button>
          <button type="button" class="cam-btn stop"    id="btnLiveBeforeStop"    onclick="camStop('before')" style="display:none;"><i class="bi bi-stop-circle"></i></button>
          <button type="button" class="cam-btn upload"  onclick="document.getElementById('upBefore').click()"><i class="bi bi-upload"></i> Upload</button>
        </div>
        <input type="file" id="upBefore" accept="image/*" multiple style="display:none;" onchange="handleUpload(event,'before')" />
        <!-- Thumbnail strip -->
        <div class="img-strip" id="stripBefore">
          <div class="img-strip-add" onclick="document.getElementById('upBefore').click()">
            <i class="bi bi-plus-circle"></i><span>Add</span>
          </div>
        </div>
        <div class="cam-count" id="camInfoBefore">No photos — add using camera or upload</div>
      </div>

      <!-- AFTER -->
      <div class="cam-section">
        <div class="cam-lbl">
          <div class="cam-lbl-left"><i class="bi bi-camera-video"></i> Photos AFTER PM</div>
          <span id="cntAfter" style="font-size:10.5px;color:var(--tx-muted);">0 photo(s)</span>
        </div>
        <div class="live-cam-wrap" id="liveWrapAfter">
          <video id="liveVideoAfter" class="cam-video" autoplay playsinline muted></video>
          <div class="live-cam-placeholder" id="livePlacAfterE">
            <i class="bi bi-camera"></i><p>Camera preview</p>
          </div>
        </div>
        <canvas id="liveCvsAfter" style="display:none;"></canvas>
        <div class="cam-btns">
          <button type="button" class="cam-btn start"   id="btnLiveAfterStart"   onclick="camStart('after')"><i class="bi bi-camera-video"></i></button>
          <button type="button" class="cam-btn capture" id="btnLiveAfterCapture" onclick="camCapture('after')" disabled><i class="bi bi-record-circle"></i> Capture</button>
          <button type="button" class="cam-btn stop"    id="btnLiveAfterStop"    onclick="camStop('after')" style="display:none;"><i class="bi bi-stop-circle"></i></button>
          <button type="button" class="cam-btn upload"  onclick="document.getElementById('upAfter').click()"><i class="bi bi-upload"></i> Upload</button>
        </div>
        <input type="file" id="upAfter" accept="image/*" multiple style="display:none;" onchange="handleUpload(event,'after')" />
        <div class="img-strip" id="stripAfter">
          <div class="img-strip-add" onclick="document.getElementById('upAfter').click()">
            <i class="bi bi-plus-circle"></i><span>Add</span>
          </div>
        </div>
        <div class="cam-count" id="camInfoAfter">No photos — add using camera or upload</div>
      </div>
    </div>

    <div class="mftr">
      <button type="button" class="btn btn-secondary" onclick="closeDoPM()"><i class="bi bi-x"></i> Cancel</button>
      <button type="button" class="btn btn-success" onclick="submitDoPM()">
        <i class="bi bi-check2-all"></i> Submit PM Record
      </button>
    </div>
  </div>
</div>

<!-- ══ HISTORY MODAL ══ -->
<div class="mfg-modal" id="modalHistory">
  <div class="mbox wide" onclick="event.stopPropagation()">
    <div class="mhdr">
      <div class="mhdr-l">
        <div class="mhdr-ic" style="background:rgba(0,151,255,.12);color:var(--accent-2);"><i class="bi bi-clock-history"></i></div>
        <div>
          <h4>PM History</h4>
          <div style="font-size:11.5px;color:var(--tx-muted);" id="histSub"></div>
        </div>
      </div>
      <button class="mbtn-x" type="button" onclick="closeModal('modalHistory')"><i class="bi bi-x-lg"></i></button>
    </div>
    <div style="overflow-x:auto;max-height:55vh;border:1px solid var(--border);border-radius:var(--r-sm);">
      <table class="hist-tbl">
        <thead>
          <tr>
            <th>#</th><th>Date/Time</th><th>PIC</th><th>Status</th>
            <th>Before Cond.</th><th>After Cond.</th><th>Notes</th><th>Photos</th>
          </tr>
        </thead>
        <tbody id="histBody">
          <tr><td colspan="8" style="text-align:center;padding:20px;color:var(--tx-muted);">Loading...</td></tr>
        </tbody>
      </table>
    </div>
    <div class="mftr">
      <button type="button" class="btn btn-export btn-sm" onclick="exportHistoryExcel()">
        <i class="bi bi-file-earmark-excel"></i> Export Excel
      </button>
      <button type="button" class="btn btn-secondary" onclick="closeModal('modalHistory')">Close</button>
    </div>
  </div>
</div>

<!-- ══ LIGHTBOX ══ -->
<div class="lb-overlay" id="lbOverlay" onclick="lbBackdropClick(event);">
  <button class="lb-close" onclick="lbForceClose()"><i class="bi bi-x-lg"></i></button>
  <button class="lb-nav lb-prev" type="button" onclick="lbNav(-1);event.stopPropagation()"><i class="bi bi-chevron-left"></i></button>
  <button class="lb-nav lb-next" type="button" onclick="lbNav(1);event.stopPropagation()"><i class="bi bi-chevron-right"></i></button>
  <img id="lbMain" class="lb-main" src="" alt="" onclick="event.stopPropagation()" />
  <div class="lb-strip" id="lbStrip"></div>
</div>

<!-- GLOBAL LOADING OVERLAY -->
<div class="loading-overlay" id="globalLoading">
  <div class="loading-card">
    <div class="spinner spinner-lg"></div>
    <div class="loading-text" id="globalLoadingText">Loading...</div>
  </div>
</div>

</form>
<script src="../../Assets/js/bootstrap.bundle.min.js"></script>
<script>
    /* ── THEME ── */
    var TK = 'mfg-theme';
    function applyTheme(t) { var h = document.documentElement; h.setAttribute('data-theme', t); h.style.background = t === 'dark' ? '#0a0f1e' : '#f0f4f8'; h.style.colorScheme = t === 'dark' ? 'dark' : 'light'; localStorage.setItem(TK, t); }
    try { var _bc = new BroadcastChannel('mfg-theme-channel'); _bc.onmessage = function (e) { if (e.data && e.data.theme) applyTheme(e.data.theme); }; } catch (e) { }
    window.addEventListener('message', function (e) { if (e.data && e.data.type === 'themeChange') applyTheme(e.data.theme); });
    window.addEventListener('storage', function (e) { if (e.key === TK && e.newValue) applyTheme(e.newValue); });


    window.addEventListener('message', function (e) {

        if (e.data && e.data.type === 'setUserInfo') {

            var el = document.getElementById('pmHeroTime');

            if (el) {
                el.setAttribute('data-user', e.data.user);
                el.setAttribute('data-role', e.data.role);
            }
        }

    });
    function tickHero() {

        var el = document.getElementById('pmHeroTime');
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

    /* ── UTILS ── */
    function esc(s) { return (s || '').toString().replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;'); }
    function gid(id) { return document.getElementById(id); }
    function showToast(type, msg) { var el = gid(type === 'success' ? 'toastOK' : 'toastERR'); var mg = gid(type === 'success' ? 'toastOKMsg' : 'toastERRMsg'); if (!el || !mg) return; mg.textContent = msg; if (typeof bootstrap !== 'undefined') new bootstrap.Toast(el, { autohide: true, delay: 3500 }).show(); }
    window.showToast = showToast;
    function safeJson(s, d) { try { return JSON.parse(s); } catch (e) { return d; } }
    function fmtDate(s) { if (!s || s === 'null') return '—'; try { var d = new Date(s); return d.toLocaleDateString('en-GB', { day: '2-digit', month: 'short', year: 'numeric' }); } catch (e) { return s; } }
    function fmtSize(kb) { if (!kb || kb === 0) return ''; if (kb < 1024) return kb + 'KB'; return (kb / 1024).toFixed(1) + 'MB'; }

    /* ── DATA ── */
    var _data = [], _lines = [], _lineStation = [], _cats = [], _user = '', _isAdmin = false;

    /* ── INIT ── */
    document.addEventListener('DOMContentLoaded', function () {
        _user = gid('hfUser').value || '';
        _isAdmin = gid('hfIsAdmin').value === '1';
        _data = safeJson(gid('hfData').value, []);
        _lines = safeJson(gid('hfLines').value, []);
        _lineStation = safeJson(gid('hfLineStation').value, []);
        _cats = safeJson(gid('hfCategories').value, []);

        var t = gid('hfToast').value; if (t) { var p = t.split('|'); showToast(p[0], p[1] || ''); }
        var err = gid('hfError').value; if (err) showToast('error', 'DB: ' + err);

        // Populate filter line
        var fl = gid('filterLine');
        _lines.forEach(function (l) { var o = document.createElement('option'); o.value = l; o.textContent = l; fl.appendChild(o); });

        // Populate filter category
        var fc = gid('filterCat');
        _cats.forEach(function (c) { var o = document.createElement('option'); o.value = c; o.textContent = c; fc.appendChild(o); });

        // Populate add panel line DDL (client-side, NO postback)
        var al = gid('selAddLine');
        var lines = [...new Set(_lineStation.map(function (x) { return x.line; }))];
        lines.forEach(function (l) { var o = document.createElement('option'); o.value = l; o.textContent = l; al.appendChild(o); });

        // Categories populated server-side in DropDownList

        // Default PIC
        var pic = gid('txtPMPic'); if (pic && _user) pic.value = _user;

        // AJAX re-render after UpdatePanel
        var _pendingPostback = '';
        if (typeof Sys !== 'undefined') {
            var _prm = Sys.WebForms.PageRequestManager.getInstance();
            _prm.add_initializeRequest(function (s, args) {
                _pendingPostback = args.get_postBackElement() ? args.get_postBackElement().id : '';
                showGlobalLoading(_pendingPostback === 'btnLoadHistory' ? 'Loading history...'
                    : _pendingPostback === 'btnGetImages' ? 'Loading images...'
                        : _pendingPostback === 'btnDoPM' ? 'Saving PM record...'
                            : _pendingPostback === 'btnAddEquip' ? 'Adding equipment...'
                                : _pendingPostback === 'btnDeleteEquip' ? 'Removing...'
                                    : 'Processing...');
            });
            _prm.add_endRequest(function () {
                hideGlobalLoading();
                applyTheme(localStorage.getItem(TK) || 'light');
                if (_pendingPostback === 'btnLoadHistory') {
                    var h = gid('hfHistoryData');
                    if (h && h.value && h.value !== '[]') {
                        renderHistory();
                    } else {
                        var tb = gid('histBody');
                        if (tb) tb.innerHTML = '<tr><td colspan="8" style="text-align:center;padding:20px;'
                            + 'color:var(--tx-muted);">No PM history yet for this equipment.</td></tr>';
                    }
                }
                _pendingPostback = '';
            });
        }

        renderStats();
        renderGrid(_data);

        window.addEventListener('load', function () {
            var hf = gid('hdrFrame');
            if (hf && hf.contentWindow) hf.contentWindow.postMessage({ type: 'setHeaderInfo', title: 'Preventive Maintenance', icon: 'bi bi-journal-check' }, '*');
        });
    });

    /* ── ADD PANEL LINE→STATION (pure client-side, no postback, panel stays open) ── */
    function addOnLineChange() {
        var line = gid('selAddLine').value;
        var sta = gid('selAddStation');
        var hint = gid('staHint');
        sta.innerHTML = '<option value="">-- Select Station --</option>';
        if (!line) { sta.disabled = true; if (hint) hint.style.display = 'flex'; return; }
        if (hint) hint.style.display = 'none';
        var stations = _lineStation.filter(function (x) { return x.line === line; }).map(function (x) { return x.station; });
        stations.forEach(function (s) { var o = document.createElement('option'); o.value = s; o.textContent = s; sta.appendChild(o); });
        sta.disabled = false;
    }

    /* ── STATS ── */
    function renderStats() {
        var total = _data.length;
        var ov = _data.filter(function (r) { return parseInt(r.days) < 0; }).length;
        var so = _data.filter(function (r) { var d = parseInt(r.days); return d >= 0 && d <= 7; }).length;
        var ok = total - ov - so;
        var sb = gid('statsBar'); if (!sb) return;
        sb.innerHTML = sc('bi-gear-wide-connected', 'rgba(0,151,255,.12)', 'var(--accent-2)', total, 'Total') +
            sc('bi-exclamation-triangle-fill', 'rgba(239,68,68,.12)', 'var(--danger)', ov, 'Overdue') +
            sc('bi-clock-history', 'rgba(245,158,11,.12)', '#f59e0b', so, 'Due Soon') +
            sc('bi-check-circle-fill', 'rgba(0,212,170,.12)', 'var(--accent)', ok, 'On Track');
    }
    function sc(i, bg, c, v, l) { return '<div class="stat-chip"><div class="stat-ico" style="background:' + bg + ';color:' + c + '"><i class="bi ' + i + '"></i></div><div><div class="stat-val" style="color:' + c + '">' + v + '</div><div class="stat-lbl">' + l + '</div></div></div>'; }

    /* ── RENDER CARDS ── */
    function renderGrid(rows) {
        var g = gid('pmGrid'); if (!g) return;
        if (!rows || !rows.length) { g.innerHTML = '<div style="grid-column:1/-1"><div class="empty-state"><i class="bi bi-gear-wide-connected"></i><h5>No equipment found</h5><p>Add equipment using <strong>Add Equipment</strong> button.</p></div></div>'; return; }
        g.innerHTML = rows.map(pmCard).join('');
    }
    function pmCard(r) {
        var days = parseInt(r.days || 0);
        var cls = days < 0 ? 'overdue' : days <= 7 ? 'due-soon' : 'ok';
        var badge = days < 0 ? '<span class="pm-status-badge badge-overdue"><i class="bi bi-exclamation-circle-fill"></i> OVERDUE ' + Math.abs(days) + 'd</span>' :
            days <= 7 ? '<span class="pm-status-badge badge-soon"><i class="bi bi-clock"></i> DUE ' + days + 'd</span>' :
                (!r.last || r.last === 'null') ? '<span class="pm-status-badge badge-new"><i class="bi bi-star"></i> NEW</span>' :
                    '<span class="pm-status-badge badge-ok"><i class="bi bi-check-circle-fill"></i> OK ' + days + 'd</span>';
        var intv = parseInt(r.intv || 30);
        var pct = days < 0 ? 0 : Math.min(100, Math.round((days / intv) * 100));
        var pCol = days < 0 ? 'var(--danger)' : days <= 7 ? '#f59e0b' : 'var(--accent)';
        var delBtn = _isAdmin ? '<button type="button" class="btn-del-sm" onclick="deleteEquip(' + r.id + ')" title="Remove"><i class="bi bi-trash"></i></button>' : '';
        var catBadge = r.cat && r.cat !== 'null' ? '<span style="font-size:10px;padding:1px 6px;border-radius:4px;background:rgba(0,151,255,.1);color:var(--accent-2);font-family:var(--font-mono);">' + esc(r.cat) + '</span>' : '';
        return '<div class="pm-card ' + cls + '">'
            + '<div class="pm-card-hdr"><div class="pm-card-info">'
            + '<div class="pm-card-name">' + esc(r.name) + '</div>'
            + '<div class="pm-card-sub"><i class="bi bi-diagram-3" style="color:var(--accent-2);"></i>' + esc(r.line) + ' › ' + esc(r.station)
            + (r.tag && r.tag !== 'null' ? '<span class="pm-card-tag">' + esc(r.tag) + '</span>' : '') + catBadge + '</div></div>'
            + badge + '</div>'
            + '<div class="pm-card-body">'
            + '<div class="pm-row"><span class="pm-row-lbl">Last PM</span><span class="pm-row-val mono">' + fmtDate(r.last) + '</span></div>'
            + '<div class="pm-row"><span class="pm-row-lbl">Next PM</span><span class="pm-row-val mono" style="color:' + (days < 0 ? 'var(--danger)' : days <= 7 ? '#f59e0b' : 'var(--tx-pri)') + '">' + fmtDate(r.next) + '</span></div>'
            + '<div class="pm-row"><span class="pm-row-lbl">Interval</span><span class="pm-row-val">Every ' + esc(r.intv) + ' days</span></div>'
            + '<div class="pm-row"><span class="pm-row-lbl">PIC</span><span class="pm-row-val">' + (r.pic && r.pic !== 'null' ? esc(r.pic) : '—') + '</span></div>'
            + '<div class="pm-row"><span class="pm-row-lbl">Total PM</span><span class="pm-row-val">' + esc(r.total) + ' time(s)</span></div>'
            + (r.remarks && r.remarks !== 'null' ? '<div class="pm-row"><span class="pm-row-lbl">Remarks</span><span class="pm-row-val" style="font-size:11px;color:var(--tx-muted);">' + esc(r.remarks) + '</span></div>' : '')
            + '<div><div class="pm-progress"><div class="pm-prog-fill" style="width:' + pct + '%;background:' + pCol + ';"></div></div></div>'
            + '</div>'
            + '<div class="pm-card-ftr">'
            + '<button type="button" class="btn-hist" onclick="openHistory(' + r.id + ',\'' + esc(r.name) + '\')"><i class="bi bi-clock-history"></i> History</button>'
            + '<div style="flex:1;"></div>' + delBtn
            + '<button type="button" class="btn-dopm" onclick="openDoPM(' + r.id + ',\'' + esc(r.name) + '\',\'' + esc(r.line) + ' › ' + esc(r.station) + '\')"><i class="bi bi-tools"></i> DO PM</button>'
            + '</div></div>';
    }

    /* ── FILTER ── */
    function applyFilter() {
        var line = gid('filterLine').value, cat = gid('filterCat').value;
        var status = gid('filterStatus').value, q = (gid('filterSearch').value || '').toLowerCase();
        renderGrid(_data.filter(function (r) {
            if (line && r.line !== line) return false;
            if (cat && (r.cat || '') !== cat) return false;
            if (status) { var d = parseInt(r.days || 0); if (status === 'overdue' && d >= 0) return false; if (status === 'soon' && (d < 0 || d > 7)) return false; if (status === 'ok' && d < 0) return false; }
            if (q && (r.name + r.station + r.line + (r.pic || '') + (r.tag || '') + (r.cat || '')).toLowerCase().indexOf(q) < 0) return false;
            return true;
        }));
    }
    function clearFilter() { gid('filterLine').value = ''; gid('filterCat').value = ''; gid('filterStatus').value = ''; gid('filterSearch').value = ''; renderGrid(_data); }

    /* ── ADD PANEL ── */
    function toggleAddPanel() { var p = gid('addPanel'); p.classList.contains('open') ? closeAddPanel() : p.classList.add('open'); }
    function closeAddPanel() {
        gid('addPanel').classList.remove('open');
        // Reset line/station selects
        gid('selAddLine').value = '';
        gid('selAddStation').innerHTML = '<option value="">-- Select Station --</option>';
        gid('selAddStation').disabled = true;
        var h = gid('staHint'); if (h) h.style.display = 'flex';
    }
    function submitAdd() {
        var line = gid('selAddLine').value;
        var sta = gid('selAddStation').value;
        var nm = gid('txtAddName').value.trim();
        if (!line) { showToast('error', 'Please select a Line.'); return; }
        if (!sta) { showToast('error', 'Please select a Station.'); return; }
        if (!nm) { showToast('error', 'Equipment Name is required.'); return; }
        // Set hidden fields that VB will read
        gid('hfAddLine').value = line;
        gid('hfAddStation').value = sta;
        gid('btnAddEquip').click();
    }

    /* ── DO PM MODAL ── */
    var _photoBefore = [], _photoAfter = [];
    var _camStream = { before: null, after: null };
    var MAX_W = 900, MAX_H = 900, JPEG_Q = 0.75;

    function openDoPM(id, name, sub) {
        gid('hfDoPMId').value = id;
        gid('doPMTitle').textContent = 'DO PM — ' + name;
        gid('doPMSub').textContent = sub;
        _photoBefore = []; _photoAfter = [];
        renderStrip('before'); renderStrip('after');
        camStop('before'); camStop('after');
        var pic = gid('txtPMPic'); if (pic && _user) pic.value = _user;
        gid('txtCondBefore').value = ''; gid('txtCondAfter').value = ''; gid('txtPMNotes').value = '';
        gid('ddlPMStatus').value = 'DONE';
        openModal('modalDoPM');
    }
    function closeDoPM() { camStop('before'); camStop('after'); closeModal('modalDoPM'); }

    function submitDoPM() {
        var pic = gid('txtPMPic').value.trim();
        if (!pic) { showToast('error', 'PIC name is required.'); return; }
        // Serialize photo arrays to JSON
        gid('hfImgsBefore').value = JSON.stringify(_photoBefore.map(function (p) { return { d: p.data, s: p.size }; }));
        gid('hfImgsAfter').value = JSON.stringify(_photoAfter.map(function (p) { return { d: p.data, s: p.size }; }));
        camStop('before'); camStop('after');
        gid('btnDoPM').click();
    }

    /* ── CAMERA ENGINE ── */
    function cap(s) { return s.charAt(0).toUpperCase() + s.slice(1); }
    function getPhotoArr(w) { return w === 'before' ? _photoBefore : _photoAfter; }

    function camStart(which) {
        if (!navigator.mediaDevices || !navigator.mediaDevices.getUserMedia) { showToast('error', 'Camera not available on this browser/device.'); return; }
        // MUTEX: stop the other camera first
        var other = which === 'before' ? 'after' : 'before';
        camStop(other);

        navigator.mediaDevices.getUserMedia({ video: { facingMode: { ideal: 'environment' }, width: { ideal: 1280 }, height: { ideal: 720 } }, audio: false })
            .then(function (stream) {
                _camStream[which] = stream;
                var vid = gid('liveVideo' + cap(which));
                if (!vid) { showToast('error', 'Video element not found.'); stream.getTracks().forEach(function (t) { t.stop(); }); return; }
                vid.srcObject = stream;
                vid.play().catch(function () { });
                vid.classList.add('on');
                var pl = gid('livePlac' + cap(which) + 'E');  // livePlacBeforeE / livePlaceAfterE
                if (pl) pl.style.display = 'none';
                var capBtn = gid('btnLive' + cap(which) + 'Capture'); if (capBtn) capBtn.disabled = false;
                var stopBtn = gid('btnLive' + cap(which) + 'Stop'); if (stopBtn) stopBtn.style.display = 'flex';
                var startBtn = gid('btnLive' + cap(which) + 'Start'); if (startBtn) startBtn.disabled = true;
            }).catch(function (err) {
                var msg = err.name === 'NotAllowedError' ? 'Camera permission denied. Please allow camera access.' :
                    err.name === 'NotFoundError' ? 'No camera device found.' :
                        'Camera error: ' + err.message;
                showToast('error', msg);
            });
    }

    function camStop(which) {
        if (_camStream[which]) { _camStream[which].getTracks().forEach(function (t) { t.stop(); }); _camStream[which] = null; }
        var vid = gid('liveVideo' + cap(which)); if (vid) { vid.srcObject = null; vid.classList.remove('on'); }
        var stopBtn = gid('btnLive' + cap(which) + 'Stop'); if (stopBtn) stopBtn.style.display = 'none';
        var startBtn = gid('btnLive' + cap(which) + 'Start'); if (startBtn) startBtn.disabled = false;
        var capBtn = gid('btnLive' + cap(which) + 'Capture'); if (capBtn) capBtn.disabled = true;
        var pl = gid('livePlac' + cap(which) + 'E'); if (pl) pl.style.display = '';
    }

    function camCapture(which) {
        var vid = gid('liveVideo' + cap(which));
        if (!vid || !vid.srcObject) { showToast('error', 'Camera not active.'); return; }
        var cvs = gid('liveCvs' + cap(which));
        var ctx = cvs.getContext('2d');
        var sw = vid.videoWidth || 640, sh = vid.videoHeight || 480;
        var scale = Math.min(1, MAX_W / sw, MAX_H / sh);
        cvs.width = Math.round(sw * scale); cvs.height = Math.round(sh * scale);
        ctx.drawImage(vid, 0, 0, cvs.width, cvs.height);
        var b64 = cvs.toDataURL('image/jpeg', JPEG_Q);
        var raw = b64.split(',')[1];
        var sizeKB = Math.round(raw.length * 0.75 / 1024);
        addPhoto(which, raw, sizeKB, b64);
        showToast('success', 'Photo captured!');
    }

    function handleUpload(event, which) {
        var files = Array.from(event.target.files);
        if (!files.length) return;
        var done = 0;
        files.forEach(function (file) {
            if (!file.type.startsWith('image/')) { showToast('error', file.name + ' is not an image.'); return; }
            var reader = new FileReader();
            reader.onload = function (e) {
                var img = new Image();
                img.onload = function () {
                    var cvs = document.createElement('canvas');
                    var scale = Math.min(1, MAX_W / img.width, MAX_H / img.height);
                    cvs.width = Math.round(img.width * scale); cvs.height = Math.round(img.height * scale);
                    cvs.getContext('2d').drawImage(img, 0, 0, cvs.width, cvs.height);
                    var b64 = cvs.toDataURL('image/jpeg', JPEG_Q);
                    var raw = b64.split(',')[1];
                    var sizeKB = Math.round(raw.length * 0.75 / 1024);
                    addPhoto(which, raw, sizeKB, b64);
                    done++; if (done === files.length) showToast('success', done + ' photo(s) added.');
                };
                img.src = e.target.result;
            };
            reader.readAsDataURL(file);
        });
        event.target.value = '';
    }

    function addPhoto(which, rawB64, sizeKB, previewSrc) {
        var arr = getPhotoArr(which);
        arr.push({ data: rawB64, size: sizeKB, preview: previewSrc || 'data:image/jpeg;base64,' + rawB64 });
        renderStrip(which);
    }

    function removePhoto(which, idx) {
        var arr = getPhotoArr(which);
        arr.splice(idx, 1);
        renderStrip(which);
    }

    function renderStrip(which) {
        var arr = getPhotoArr(which);
        var strip = gid('strip' + cap(which));
        var cnt = gid('cnt' + cap(which));
        var info = gid('camInfo' + cap(which));
        if (cnt) cnt.textContent = arr.length + ' photo(s)';
        if (info) info.textContent = arr.length === 0 ? 'No photos — add using camera or upload' : arr.length + ' photo(s) captured';
        if (!strip) return;
        var html = '';
        arr.forEach(function (p, i) {
            html += '<div class="img-strip-item" onclick="previewLocal(\'' + which + '\',' + i + ')">'
                + '<img src="' + p.preview + '" alt="photo ' + (i + 1) + '" />'
                + '<button type="button" class="img-strip-del" onclick="event.stopPropagation();removePhoto(\'' + which + '\',' + i + ')" title="Remove"><i class="bi bi-x"></i></button>'
                + '</div>';
        });
        // Add button
        var addId = which === 'before' ? 'upBefore' : 'upAfter';
        html += '<div class="img-strip-add" onclick="document.getElementById(\'' + addId + '\').click()"><i class="bi bi-plus-circle"></i><span>Add</span></div>';
        strip.innerHTML = html;
    }

    // Preview local (not from server)
    var _lbImages = [], _lbIdx = 0, _lbJustOpened = false;
    function previewLocal(which, idx) {
        var arr = getPhotoArr(which);
        _lbImages = arr.map(function (p) { return p.preview; });
        _lbIdx = idx;
        lbOpen();
    }

    /* ── DELETE ── */
    function deleteEquip(id) {
        if (!confirm('Remove this equipment from PM schedule?')) return;
        gid('hfDeleteId').value = id;
        gid('btnDeleteEquip').click();
    }

    /* ── HISTORY ── */
    function openHistory(id, name) {
        lbClose();
        gid('hfHistoryId').value = id;
        gid('histSub').textContent = name;
        gid('histBody').innerHTML =
            '<tr class="loading-row"><td colspan="8">'
            + '<div style="display:flex;align-items:center;gap:10px;justify-content:center;">'
            + '<div class="spinner"></div><span>Loading PM history...</span></div></td></tr>';
        openModal('modalHistory');
        gid('btnLoadHistory').click();
    }
    function renderHistory() {
        var rows = safeJson(gid('hfHistoryData').value, []);
        var tb = gid('histBody'); if (!tb) return;
        if (!rows.length) { tb.innerHTML = '<tr><td colspan="8" style="text-align:center;padding:20px;color:var(--tx-muted);">No PM history yet.</td></tr>'; return; }
        tb.innerHTML = rows.map(function (r, i) {
            var spCls = r.st === 'DONE' ? 'sp-done' : r.st === 'DEFER' ? 'sp-defer' : 'sp-issue';
            var nb = parseInt(r.nb || 0), na = parseInt(r.na || 0);
            var befBtn = nb > 0 ? '<button type="button" class="img-view-btn" onclick="event.stopPropagation();viewImgs(' + r.lid + ',\'before\');"><i class="bi bi-image"></i> ' + nb + ' Before</button>' : '<span style="color:var(--tx-muted);font-size:11px;">—</span>';
            var aftBtn = na > 0 ? '<button type="button" class="img-view-btn" onclick="event.stopPropagation();viewImgs(' + r.lid + ',\'after\');"> <i class="bi bi-image"></i> ' + na + ' After</button>' : '<span style="color:var(--tx-muted);font-size:11px;">—</span>';
            return '<tr>'
                + '<td style="color:var(--tx-muted);font-family:var(--font-mono);font-size:11px;">' + (rows.length - i) + '</td>'
                + '<td style="white-space:nowrap;font-size:11.5px;">' + esc(r.dt) + '</td>'
                + '<td><strong>' + esc(r.pic) + '</strong></td>'
                + '<td><span class="status-pill ' + spCls + '">' + esc(r.st) + '</span></td>'
                + '<td style="font-size:11.5px;max-width:140px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;" title="' + esc(r.cb) + '">' + esc(r.cb || '—') + '</td>'
                + '<td style="font-size:11.5px;max-width:140px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;" title="' + esc(r.ca) + '">' + esc(r.ca || '—') + '</td>'
                + '<td style="font-size:11.5px;max-width:140px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;" title="' + esc(r.no) + '">' + esc(r.no || '—') + '</td>'
                + '<td><div style="display:flex;gap:5px;flex-wrap:wrap;">' + befBtn + aftBtn + '</div></td>'
                + '</tr>';
        }).join('');
    }

    /* ── VIEW IMAGES FROM SERVER ── */
    function viewImgs(logId, which) {
        // Prevent double-click
        if (gid('lbOverlay') && gid('lbOverlay').classList.contains('show')) return;
        showGlobalLoading('Loading images...');
        PageMethods.GetImages(parseInt(logId), which,
            function (result) {
                hideGlobalLoading();
                try {
                    var imgs = JSON.parse(result);
                    if (!imgs || !imgs.length) { showToast('error', 'No images found.'); return; }
                    _lbImages = imgs.map(function (x) { return 'data:image/jpeg;base64,' + x.d; });
                    _lbIdx = 0;
                    lbOpen();
                } catch (ex) { showToast('error', 'Error: ' + ex.message); }
            },
            function (err) {
                hideGlobalLoading();
                showToast('error', 'Server error loading images.');
            }
        );
    }


    /* ── LIGHTBOX ── */
    function lbOpen() {
        var lb = gid('lbOverlay'); var main = gid('lbMain'); var strip = gid('lbStrip');
        if (!lb || !main || !_lbImages.length) return;
        _lbJustOpened = true;
        setTimeout(function () { _lbJustOpened = false; }, 400);
        lb.classList.add('show');
        main.style.opacity = '0';
        main.onload = function () {
            main.style.transition = 'opacity .25s';
            main.style.opacity = '1';
        };
        main.src = _lbImages[_lbIdx];
        strip.innerHTML = _lbImages.map(function (src, i) {
            return '<img class="lb-thumb' + (i === _lbIdx ? ' active' : '')
                + '" src="' + src + '" onclick="lbGoTo(' + i + ');event.stopPropagation();" alt="' + (i + 1) + '" />';
        }).join('');
    }
    function lbGoTo(idx) {
        _lbIdx = idx;
        var main = gid('lbMain');
        main.style.opacity = '0';
        main.onload = function () { main.style.transition = 'opacity .2s'; main.style.opacity = '1'; };
        main.src = _lbImages[idx];
        var thumbs = gid('lbStrip').querySelectorAll('.lb-thumb');
        thumbs.forEach(function (t, i) { t.classList.toggle('active', i === idx); });
    }
    function lbNav(dir) { lbGoTo((_lbIdx + dir + _lbImages.length) % _lbImages.length); }
    function lbBackdropClick(e) { if (e.target === gid('lbOverlay')) lbClose(); e.stopPropagation(); }
    function lbForceClose() { _lbJustOpened = false; lbClose(); }
    function lbClose() {
        if (_lbJustOpened) return;
        var lb = gid('lbOverlay');
        if (lb) lb.classList.remove('show');
        var m = gid('lbMain'); if (m) m.src = '';
        var s = gid('lbStrip'); if (s) s.innerHTML = '';
        _lbImages = []; _lbIdx = 0;
    }

    /* ── LOADING HELPERS ── */
    function showGlobalLoading(msg) {
        var ov = gid('globalLoading'), tx = gid('globalLoadingText');
        if (tx) tx.textContent = msg || 'Loading...';
        if (ov) ov.classList.add('show');
    }
    function hideGlobalLoading() { var ov = gid('globalLoading'); if (ov) ov.classList.remove('show'); }

    /* ── MODAL ── */
    function openModal(id) { var el = gid(id); if (el) el.classList.add('open'); }
    function closeModal(id) {
        var el = gid(id); if (!el) return;
        // If lightbox is open, only close the lightbox — don't close the modal behind it
        var lb = gid('lbOverlay');
        if (lb && lb.classList.contains('show')) { lbForceClose(); return; }
        if (id === 'modalHistory') {
            var tb = gid('histBody');
            if (tb) tb.innerHTML = '<tr><td colspan="8" style="text-align:center;padding:20px;color:var(--tx-muted);">Click History on any equipment to view.</td></tr>';
        }
        el.classList.remove('open');
    }
    window.addEventListener('beforeunload', function () { hideGlobalLoading(); });
    document.addEventListener('keydown', function (e) {
        var lbOpen = gid('lbOverlay') && gid('lbOverlay').classList.contains('show');
        if (e.key === 'Escape') {
            if (lbOpen) { lbForceClose(); return; }  // close lightbox first, modal stays open
            closeDoPM(); closeModal('modalHistory');
        }
        if (e.key === 'ArrowLeft' && lbOpen) lbNav(-1);
        if (e.key === 'ArrowRight' && lbOpen) lbNav(1);
    });
    document.addEventListener('click', function (e) {

        // ✅ JANGAN tutup apapun tepat setelah lightbox dibuka
        if (_lbJustOpened) return;

        // ✅ Kalau lightbox sedang tampil, biarkan user fokus ke lightbox
        var lb = gid('lbOverlay');
        if (lb && lb.classList.contains('show')) return;

        if (
            e.target.classList &&
            e.target.classList.contains('mfg-modal') &&
            e.target.classList.contains('open')
        ) {
            closeDoPM();
            closeModal(e.target.id);
        }
    });


    /* ── EXPORT HISTORY ── */
    function exportHistoryExcel() {
        if (typeof XLSX === 'undefined') { showToast('error', 'XLSX not loaded.'); return; }
        var rows = safeJson(gid('hfHistoryData').value, []);
        if (!rows || !rows.length) { showToast('error', 'No history data to export.'); return; }
        var name = gid('histSub').textContent || 'Equipment';
        var data = rows.map(function (r, i) {
            return {
                '#': rows.length - i,
                'Date/Time': r.dt,
                'PIC': r.pic,
                'Status': r.st,
                'Condition Before': r.cb || '',
                'Condition After': r.ca || '',
                'Notes': r.no || '',
                'Photos Before': parseInt(r.nb || 0),
                'Photos After': parseInt(r.na || 0)
            };
        });
        var wb = XLSX.utils.book_new();
        XLSX.utils.book_append_sheet(wb, XLSX.utils.json_to_sheet(data), 'PM History');
        XLSX.writeFile(wb, 'PM_History_' + name.replace(/[^a-zA-Z0-9]/g, '_') + '_' + new Date().toISOString().slice(0, 10) + '.xlsx');
    }

    /* ── EXPORT ── */
    function exportExcel() {
        if (typeof XLSX === 'undefined') { showToast('error', 'XLSX not loaded.'); return; }
        var rows = _data.map(function (r) { return { Line: r.line, Station: r.station, Equipment: r.name, Category: r.cat || '', Tag: r.tag || '', 'Last PM': r.last || '', 'Next PM': r.next || '', 'Interval(days)': r.intv, 'Days Remain': r.days, PIC: r.pic || '', 'Total PM': r.total }; });
        var wb = XLSX.utils.book_new();
        XLSX.utils.book_append_sheet(wb, XLSX.utils.json_to_sheet(rows), 'PM Schedule');
        XLSX.writeFile(wb, 'PM_' + new Date().toISOString().slice(0, 10) + '.xlsx');
    }
</script>
</body>
</html>