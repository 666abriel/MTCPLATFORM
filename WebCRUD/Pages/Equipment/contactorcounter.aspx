<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="contactorcounter.aspx.vb"
    Inherits="WebCRUD.ContactorCounter" ClientIDMode="Static" EnableEventValidation="false" %>
<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
<title>Contactor Counter</title>
<script>(function () { var t = localStorage.getItem('mfg-theme') || 'light', h = document.documentElement; h.setAttribute('data-theme', t); h.style.background = t === 'dark' ? '#0a0f1e' : '#f0f4f8'; h.style.colorScheme = t === 'dark' ? 'dark' : 'light'; })();</script>
<link href="../../Assets/css/bootstrap.min.css" rel="stylesheet"/>
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons/font/bootstrap-icons.css"/>
<link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700;800&family=JetBrains+Mono:wght@400;500&display=swap" rel="stylesheet"/>
<link rel="stylesheet" href="../../Assets/css/mfg-theme.css"/><style>
/* ── BASE ─────────────────────────────────────────── */
*,*::before,*::after{box-sizing:border-box}
html,body{font-family:'Poppins',sans-serif!important;transition:background .25s,color .25s!important}
:root{--font:'Poppins',sans-serif;--font-mono:'JetBrains Mono',monospace}
.hw{padding:12px 14px 24px}
@keyframes ccBlink{0%,100%{opacity:1}50%{opacity:.12}}
@keyframes ccScan{0%{transform:translateX(-100%)}100%{transform:translateX(100%)}}
@keyframes ccMIn{from{transform:translateY(20px) scale(.95);opacity:0}to{transform:none;opacity:1}}
@keyframes ccCP{0%,100%{box-shadow:0 0 0 0 rgba(239,68,68,.15)}50%{box-shadow:0 0 0 5px rgba(239,68,68,0)}}
@keyframes ccOP{0%,100%{box-shadow:0 0 0 0 rgba(124,58,237,.2)}50%{box-shadow:0 0 0 6px rgba(124,58,237,0)}}
@keyframes ccSpin{to{transform:rotate(360deg)}}
@keyframes unitIn{from{opacity:0;transform:translateY(14px) scale(.88)}to{opacity:1;transform:none}}
/* Small text white override */
.small-lbl{color:rgba(255,255,255,.85)!important;font-weight:500}
/* ── STRIP ────────────────────────────────────────── */
.cc-strip{background:var(--bg-dark-hdr);border-radius:var(--r-lg);padding:14px 20px;border:1px solid rgba(0,212,170,.15);display:flex;align-items:center;justify-content:space-between;gap:16px;flex-wrap:wrap;position:relative;overflow:hidden;margin-bottom:10px}
.cc-strip::before{content:'';position:absolute;inset:0;pointer-events:none;background:radial-gradient(ellipse 60% 100% at 90% 50%,rgba(0,212,170,.06),transparent 70%)}
.cc-sl{display:flex;flex-direction:column;gap:2px;position:relative;z-index:1}
.cc-tag{font-size:9px;font-weight:700;letter-spacing:2.5px;text-transform:uppercase;color:var(--accent);font-family:var(--font-mono)}
.cc-title{font-size:clamp(36px,2.5vw,22px);font-weight:800;color:#fff;letter-spacing:-.5px;line-height:1;margin-top:10px;}
.cc-title span{background:linear-gradient(90deg,var(--accent),var(--accent-2));-webkit-background-clip:text;-webkit-text-fill-color:transparent}
.cc-clock{font-size:10px;color:rgba(255,255,255,.6);font-family:var(--font-mono);margin-top:2px}
.cc-live{display:inline-block;width:6px;height:6px;border-radius:50%;background:var(--accent);margin-right:4px;animation:ccBlink 2s ease-in-out infinite}
.cc-pills{display:flex;gap:8px;flex-wrap:wrap;position:relative;z-index:1}
.cc-pill{background:rgba(255,255,255,.05);border:1px solid rgba(255,255,255,.09);border-radius:var(--r-md);padding:8px 14px;text-align:center;min-width:80px;backdrop-filter:blur(6px);transition:all .2s}
.cc-pill.clk{cursor:pointer}.cc-pill.clk:hover{transform:translateY(-1px);box-shadow:0 4px 14px rgba(0,0,0,.3)}
.cc-pv{font-size:20px;font-weight:700;line-height:1;font-family:var(--font-mono)}
.cc-pl{font-size:8.5px;color:rgba(255,255,255,.75);text-transform:uppercase;letter-spacing:.8px;margin-top:2px;font-weight:500}
.cc-pv.c0{color:var(--accent)}.cc-pv.cG{color:#10b981}.cc-pv.cW{color:#f59e0b}.cc-pv.cC{color:#ef4444}
.cc-chip{display:inline-flex;align-items:center;gap:4px;font-size:10px;color:rgba(255,255,255,.65);background:rgba(255,255,255,.07);padding:1px 8px;border-radius:100px;font-family:var(--font-mono)}
.cc-chip.polling i{animation:ccSpin .6s linear infinite}
/* ── TOOLBAR ──────────────────────────────────────── */
.cc-tb{display:flex;align-items:center;justify-content:space-between;gap:10px;flex-wrap:wrap;background:var(--bg-surface);border:1px solid var(--border);border-radius:var(--r-md);padding:7px 12px;margin-bottom:10px}
.cc-tb-l{display:flex;align-items:center;gap:7px;flex:1;flex-wrap:wrap}
.cc-tb-r{display:flex;align-items:center;gap:6px;flex-shrink:0}
.cc-search{display:flex;align-items:center;gap:7px;background:var(--bg-surface2);border:1px solid var(--border);border-radius:var(--r-sm);padding:4px 10px;min-width:220px;transition:border-color .2s,box-shadow .2s}
.cc-search:focus-within{border-color:var(--accent);box-shadow:0 0 0 3px rgba(0,212,170,.1)}
.cc-search i{color:var(--tx-muted);font-size:12px}
.cc-search input{border:none;outline:none;background:transparent;font-family:'Poppins',sans-serif;font-size:12px;color:var(--tx-pri);width:100%}
.cc-search input::placeholder{color:rgba(255,255,255,.35)}
[data-theme="light"] .cc-search input::placeholder{color:var(--tx-muted)}
.cc-sel{background:var(--bg-surface2);border:1px solid var(--border);border-radius:var(--r-sm);padding:4px 26px 4px 10px;font-size:12px;color:var(--tx-pri);font-family:'Poppins',sans-serif;cursor:pointer;outline:none;appearance:none;background-image:url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='12' height='12' fill='%2364748b' viewBox='0 0 16 16'%3E%3Cpath d='M7.247 11.14 2.451 5.658C1.885 5.013 2.345 4 3.204 4h9.592a1 1 0 0 1 .753 1.659l-4.796 5.48a1 1 0 0 1-1.506 0z'/%3E%3C/svg%3E");background-repeat:no-repeat;background-position:calc(100% - 7px) center}
.cc-btn{display:inline-flex;align-items:center;gap:5px;background:var(--bg-surface2);border:1px solid var(--border);border-radius:var(--r-sm);padding:5px 11px;font-size:11.5px;font-weight:600;color:var(--tx-sec);cursor:pointer;font-family:'Poppins',sans-serif;white-space:nowrap;transition:all .15s}
.cc-btn:hover{background:var(--row-hover)}.cc-btn.active{background:rgba(0,212,170,.15);border-color:rgba(0,212,170,.35);color:var(--accent)}.cc-btn.done{background:rgba(0,212,170,.2)!important;border-color:rgba(0,212,170,.5)!important;color:var(--accent)!important;font-weight:700!important}
.cc-sep{width:1px;height:18px;background:var(--border);flex-shrink:0}
.cc-eo{display:none}.cc-tb.tb-edit .cc-eo{display:inline-flex}
.cc-perm{background:rgba(245,158,11,.08);border:1px solid rgba(245,158,11,.3);border-radius:var(--r-sm);padding:4px 12px;font-size:11px;color:#f59e0b;display:flex;align-items:center;gap:6px;font-weight:500}
/* ── DASHBOARD CANVAS ────────────────────────────── */
.dash-outer{overflow:auto;border:1px solid var(--border);border-radius:var(--r-lg);background:var(--bg-surface);min-height:400px;position:relative;scrollbar-width:thin;scrollbar-color:#334155 transparent}
.dash-canvas{position:relative;min-width:900px;min-height:400px;padding:40px;transform-origin:0 0;background-image:radial-gradient(circle,rgba(71,85,105,.2) 1px,transparent 1px);background-size:24px 24px;background-position:12px 12px}
[data-theme="light"] .dash-canvas{background-image:radial-gradient(circle,rgba(148,163,184,.15) 1px,transparent 1px)}
.dash-canvas.edit-mode{background-image:radial-gradient(circle,rgba(0,212,170,.28) 1.5px,transparent 1.5px)}
.dash-svg{position:absolute;top:0;left:0;pointer-events:none;overflow:visible}
/* ── LINE CARD ON CANVAS ─────────────────────────── */
.lc{position:absolute;width:210px;cursor:pointer;border-radius:var(--r-lg);border:2px solid var(--border);background:var(--bg-surface2);box-shadow:0 4px 16px rgba(0,0,0,.25);display:flex;flex-direction:column;overflow:hidden;transition:box-shadow .2s;user-select:none;animation:unitIn .3s ease backwards}
.lc:hover{box-shadow:0 6px 24px rgba(0,0,0,.35);transform:translateY(-2px)}
.lc.st-good    {border-color:rgba(16,185,129,.6)}
.lc.st-warning {border-color:rgba(245,158,11,.6)}
.lc.st-critical{border-color:rgba(239,68,68,.8);animation:unitIn .3s ease backwards,ccCP 2s ease-in-out infinite .3s}
.lc.st-overdue {border-color:rgba(124,58,237,.8);animation:unitIn .3s ease backwards,ccOP 1.5s ease-in-out infinite .3s}
.lc.dragging{cursor:grabbing!important;z-index:200;box-shadow:0 14px 40px rgba(0,0,0,.55);transform:scale(1.04)}
.dash-canvas.edit-mode .lc:not(.dragging){cursor:grab}
.dash-canvas.edit-mode .lc::before{content:'⠿';position:absolute;top:7px;right:9px;font-size:16px;color:var(--accent);cursor:grab;z-index:10;opacity:.8}
.lc-hdr{display:flex;align-items:center;gap:8px;padding:10px 12px 8px;border-bottom:1px solid var(--border)}
.lc-ico{width:30px;height:30px;border-radius:7px;display:flex;align-items:center;justify-content:center;font-size:14px;flex-shrink:0}
.lc.st-good    .lc-ico{background:rgba(16,185,129,.12);color:#10b981}
.lc.st-warning .lc-ico{background:rgba(245,158,11,.12);color:#f59e0b}
.lc.st-critical .lc-ico{background:rgba(239,68,68,.12);color:#ef4444}
.lc.st-overdue  .lc-ico{background:rgba(124,58,237,.12);color:#7c3aed;animation:ccBlink 1s ease-in-out infinite}
.lc-name{flex:1;font-size:13px;font-weight:700;color:var(--tx-pri);overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
.lc-cnt{background:var(--bg-surface);border:1px solid var(--border);border-radius:100px;font-size:9.5px;font-weight:700;padding:2px 7px;color:rgba(255,255,255,.8);font-family:var(--font-mono);flex-shrink:0}
[data-theme="light"] .lc-cnt{color:var(--tx-sec)}
.lc-sr-row{display:flex;gap:4px;padding:7px 12px;flex-wrap:wrap}
.lc-sr{display:inline-flex;align-items:center;gap:3px;font-size:10px;font-weight:600;padding:2px 7px;border-radius:100px}
.lc-sr.good    {background:rgba(16,185,129,.12);color:#10b981;border:1px solid rgba(16,185,129,.2)}
.lc-sr.warning {background:rgba(245,158,11,.12);color:#f59e0b;border:1px solid rgba(245,158,11,.2)}
.lc-sr.critical{background:rgba(239,68,68,.12);color:#ef4444;border:1px solid rgba(239,68,68,.2)}
.lc-sr.overdue {background:rgba(124,58,237,.12);color:#7c3aed;border:1px solid rgba(124,58,237,.2)}
.lc-tags{padding:0 12px 8px;display:flex;flex-wrap:wrap;gap:4px;min-height:26px}
.lc-tag{font-size:9.5px;font-weight:600;padding:1px 7px;border-radius:4px;font-family:var(--font-mono);color:rgba(255,255,255,.88);border:1px solid rgba(255,255,255,.12)}
[data-theme="light"] .lc-tag{color:var(--tx-sec);border-color:var(--border)}
.lc-tag.good    {background:rgba(16,185,129,.18);border-color:rgba(16,185,129,.3)}
.lc-tag.warning {background:rgba(245,158,11,.18);border-color:rgba(245,158,11,.3)}
.lc-tag.critical{background:rgba(239,68,68,.18);border-color:rgba(239,68,68,.3)}
.lc-tag.overdue {background:rgba(124,58,237,.18);border-color:rgba(124,58,237,.3)}
.lc-foot{display:flex;align-items:center;justify-content:flex-end;padding:6px 12px;border-top:1px solid var(--border);background:var(--bg-surface)}
.lc-view{font-size:11px;font-weight:600;color:var(--accent);display:flex;align-items:center;gap:4px;transition:gap .15s}
.lc-view:hover{gap:7px}
/* ── STATION CANVAS MODAL z:2000 ─────────────────── */
.m2-bg{display:none;position:fixed;inset:0;background:rgba(0,0,0,.6);z-index:2000;align-items:center;justify-content:center;backdrop-filter:blur(5px);padding:16px}
.m2-bg.active{display:flex}
.m2{background:var(--bg-surface);border:1px solid var(--border);border-radius:var(--r-lg);box-shadow:0 28px 80px rgba(0,0,0,.45);width:min(98vw,1280px);height:min(92vh,860px);display:flex;flex-direction:column;overflow:hidden;animation:ccMIn .25s cubic-bezier(0.23,1,0.32,1)}
.m2-hdr{background:linear-gradient(135deg,#0d1117,#161b22);padding:12px 18px;display:flex;align-items:center;gap:12px;flex-shrink:0;position:relative;overflow:hidden}
.m2-hdr::after{content:'';position:absolute;bottom:0;left:-100%;right:-100%;height:2px;background:linear-gradient(90deg,transparent,var(--accent),transparent);animation:ccScan 3.5s ease-in-out infinite}
.m2-hdr.alert::after{background:linear-gradient(90deg,transparent,#ef4444,transparent);animation:ccScan 1.8s ease-in-out infinite}
.m2-ico{width:40px;height:40px;border-radius:9px;flex-shrink:0;display:flex;align-items:center;justify-content:center;font-size:18px}
.m2-ico.sg{background:rgba(16,185,129,.15);color:#10b981}.m2-ico.sw{background:rgba(245,158,11,.15);color:#f59e0b}
.m2-ico.sc,.m2-ico.so{background:rgba(239,68,68,.15);color:#ef4444;animation:ccBlink 1.5s ease-in-out infinite}
.m2-info{flex:1;min-width:0}
.m2-name{font-size:18px;font-weight:800;color:#f1f5f9;letter-spacing:-.3px;line-height:1}
.m2-sub{font-size:10.5px;color:rgba(255,255,255,.55);margin-top:3px;font-family:var(--font-mono)}
.m2-kpi{display:flex;gap:12px;flex-shrink:0}
.kpi{text-align:center;min-width:40px}.kpi-v{font-size:17px;font-weight:700;font-family:var(--font-mono);line-height:1}.kpi-l{font-size:8px;text-transform:uppercase;letter-spacing:.7px;color:rgba(255,255,255,.55);margin-top:2px;font-weight:500}
.m2-x{display:inline-flex;align-items:center;justify-content:center;width:34px;height:34px;background:rgba(255,255,255,.07);border:1px solid rgba(255,255,255,.12);border-radius:7px;cursor:pointer;color:#94a3b8;font-size:16px;transition:all .15s;flex-shrink:0}
.m2-x:hover{background:rgba(239,68,68,.2);border-color:rgba(239,68,68,.4);color:#ef4444}
.m2-tb{display:flex;align-items:center;gap:5px;flex-wrap:wrap;padding:7px 14px;border-bottom:1px solid rgba(255,255,255,.06);background:rgba(0,0,0,.12);flex-shrink:0}
[data-theme="light"] .m2-tb{background:rgba(0,0,0,.03);border-bottom-color:var(--border)}
.tb-sep{width:1px;height:16px;background:rgba(255,255,255,.12);margin:0 2px;flex-shrink:0}[data-theme="light"] .tb-sep{background:var(--border)}
.tb-btn{display:inline-flex;align-items:center;gap:4px;background:rgba(255,255,255,.06);border:1px solid rgba(255,255,255,.12);border-radius:5px;padding:4px 10px;font-size:11px;font-weight:600;color:rgba(255,255,255,.8);cursor:pointer;font-family:'Poppins',sans-serif;transition:all .15s;white-space:nowrap}
.tb-btn:hover{background:rgba(255,255,255,.12);color:#fff}.tb-btn.on{background:rgba(0,212,170,.15);border-color:rgba(0,212,170,.35);color:var(--accent)}.tb-btn.done{background:rgba(0,212,170,.2)!important;border-color:rgba(0,212,170,.5)!important;color:var(--accent)!important;font-weight:700!important}
.tb-mono{font-family:monospace;letter-spacing:.5px}
[data-theme="light"] .tb-btn{background:var(--bg-surface2);border-color:var(--border);color:var(--tx-sec)}[data-theme="light"] .tb-btn.on{background:rgba(0,212,170,.08);border-color:var(--accent);color:var(--accent)}
.tb-eo{display:none!important}.m2-tb.edit .tb-eo{display:inline-flex!important}
.m2-hint{display:none;align-items:center;gap:8px;background:rgba(0,212,170,.07);border-bottom:1px solid rgba(0,212,170,.18);padding:5px 14px;font-size:11.5px;color:var(--accent);flex-shrink:0}
.m2-hint.on{display:flex}
.m2-co{flex:1;overflow:auto;position:relative;scrollbar-width:thin;scrollbar-color:#334155 transparent}
.m2-canvas{position:relative;min-width:700px;min-height:500px;padding:30px;transform-origin:0 0;background-image:radial-gradient(circle,rgba(71,85,105,.25) 1px,transparent 1px);background-size:20px 20px;background-position:10px 10px}
[data-theme="light"] .m2-canvas{background-image:radial-gradient(circle,rgba(148,163,184,.18) 1px,transparent 1px)}
.m2-canvas.edit-mode{background-image:radial-gradient(circle,rgba(0,212,170,.28) 1.5px,transparent 1.5px)}
.m2-svg{position:absolute;top:0;left:0;pointer-events:none;overflow:visible}
.m2-zr{display:flex;align-items:center;justify-content:space-between;padding:6px 16px;border-top:1px solid var(--border);background:var(--bg-surface2);flex-shrink:0}
.m2-zi{font-size:10px;color:rgba(255,255,255,.6);font-family:var(--font-mono)}[data-theme="light"] .m2-zi{color:var(--tx-muted)}
.m2-zc{display:flex;align-items:center;gap:2px;background:var(--bg-surface);border:1px solid var(--border);border-radius:8px;padding:3px 5px}
.m2-zb{width:26px;height:26px;display:flex;align-items:center;justify-content:center;border:none;background:none;cursor:pointer;font-size:14px;color:var(--tx-sec);border-radius:5px;transition:background .12s,color .12s;font-weight:700;line-height:1}
.m2-zb:hover{background:var(--row-hover);color:var(--accent)}
.m2-zl{font-size:11px;font-weight:700;color:rgba(255,255,255,.75);font-family:monospace;min-width:38px;text-align:center}
[data-theme="light"] .m2-zl{color:var(--tx-sec)}
/* ── STATION UNIT (theme-reversed) ───────────────── */
.su{position:absolute;display:flex;flex-direction:column;align-items:center;gap:5px;cursor:pointer;width:115px;user-select:none;-webkit-user-select:none}
.su.entering{animation:unitIn .35s ease backwards}
.su:hover .su-box{transform:scale(1.04)}
.su.drag-on{cursor:grabbing!important;z-index:200;filter:drop-shadow(0 10px 24px rgba(0,0,0,.5))!important}
.m2-canvas.edit-mode .su:not(.drag-on){cursor:grab}
/* DARK → panel is LIGHT */
.su-box{width:115px;height:138px;border-radius:9px;border:2px solid #8fa0b0;position:relative;overflow:hidden;transition:transform .18s,box-shadow .2s;background:linear-gradient(170deg,#dde8f2,#c2d2e0);box-shadow:3px 4px 14px rgba(0,0,0,.4),inset 0 1px 0 rgba(255,255,255,.6)}
[data-theme="light"] .su-box{background:linear-gradient(170deg,#1e293b,#0f172a);border-color:#334155;box-shadow:0 4px 14px rgba(0,0,0,.4)}
.su.st-good     .su-box{border-color:rgba(16,185,129,.7)}.su.st-warning .su-box{border-color:rgba(245,158,11,.7)}
.su.st-critical .su-box{border-color:rgba(239,68,68,.85);animation:ccCP 2s infinite}.su.st-overdue .su-box{border-color:rgba(124,58,237,.85);animation:ccOP 1.5s infinite}
.su-hdr{height:22px;border-bottom:1px solid rgba(0,0,0,.12);display:flex;align-items:center;padding:0 7px;gap:4px;background:rgba(0,0,0,.06)}
[data-theme="light"] .su-hdr{background:rgba(255,255,255,.05);border-color:rgba(255,255,255,.06)}
.su-dot{width:7px;height:7px;border-radius:50%;flex-shrink:0}
.su.st-good     .su-dot{background:#10b981;box-shadow:0 0 5px #10b981}.su.st-warning  .su-dot{background:#f59e0b;box-shadow:0 0 5px #f59e0b}
.su.st-critical .su-dot{background:#ef4444;box-shadow:0 0 5px #ef4444;animation:ccBlink 1s ease-in-out infinite}
.su.st-overdue  .su-dot{background:#7c3aed;box-shadow:0 0 5px #7c3aed;animation:ccBlink .6s ease-in-out infinite}
.su-lbl{font-size:7px;font-weight:700;color:rgba(0,0,0,.45);font-family:'Poppins',sans-serif;overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
[data-theme="light"] .su-lbl{color:rgba(255,255,255,.5)}
.su-rail{position:absolute;left:8px;right:8px;top:30px;height:6px;background:linear-gradient(180deg,#6b7280,#4b5563);border-radius:2px}
.su-dots{position:absolute;left:8px;right:8px;top:38px;display:flex;flex-wrap:wrap;gap:3px}
.su-dot2{width:12px;height:20px;border-radius:3px;flex-shrink:0}
.su-dot2.good    {background:#10b981;box-shadow:0 0 4px rgba(16,185,129,.5)}.su-dot2.warning {background:#f59e0b;box-shadow:0 0 4px rgba(245,158,11,.4)}
.su-dot2.critical{background:#ef4444;box-shadow:0 0 5px rgba(239,68,68,.5);animation:ccBlink 1s ease-in-out infinite}
.su-dot2.overdue {background:#7c3aed;box-shadow:0 0 5px rgba(124,58,237,.5);animation:ccBlink .6s ease-in-out infinite}
.su-btm{position:absolute;bottom:7px;left:8px;right:8px;display:flex;justify-content:space-between}
.su-cnt{font-size:8px;color:rgba(0,0,0,.5);font-family:'Poppins',sans-serif;font-weight:600}[data-theme="light"] .su-cnt{color:rgba(255,255,255,.6)}
.su-fl{font-size:7.5px;color:rgba(0,0,0,.38);font-family:'Poppins',sans-serif}[data-theme="light"] .su-fl{color:rgba(255,255,255,.35)}
.su-stat{display:flex;align-items:center;gap:3px;font-size:8px;font-weight:700;font-family:'Poppins',sans-serif}
.su.st-good .su-stat{color:#10b981}.su.st-warning .su-stat{color:#f59e0b}.su.st-critical .su-stat,.su.st-overdue .su-stat{color:#ef4444}
.su-sdot{width:7px;height:7px;border-radius:50%;flex-shrink:0}
.su.st-good     .su-sdot{background:#10b981;box-shadow:0 0 4px #10b981}.su.st-warning  .su-sdot{background:#f59e0b;box-shadow:0 0 4px #f59e0b}
.su.st-critical .su-sdot{background:#ef4444;box-shadow:0 0 5px #ef4444;animation:ccBlink 1s ease-in-out infinite}
.su.st-overdue  .su-sdot{background:#7c3aed;animation:ccBlink .6s ease-in-out infinite}
.su-name{font-size:9.5px;font-weight:700;color:var(--tx-pri);text-align:center;font-family:'Poppins',sans-serif;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;max-width:113px}
/* ── PANEL CABINET z:3000 (theme-reversed) ───────── */
.m3-bg{display:none;position:fixed;inset:0;background:rgba(0,0,0,.55);z-index:3000;align-items:center;justify-content:center;backdrop-filter:blur(4px);padding:16px}
.m3-bg.active{display:flex}
.m3{background:var(--bg-surface);border:1px solid var(--border);border-radius:var(--r-lg);box-shadow:0 28px 80px rgba(0,0,0,.45);width:min(98vw,1280px);height:min(90vh,840px);display:flex;flex-direction:column;overflow:hidden;animation:ccMIn .22s ease}
.m3-hdr{background:linear-gradient(135deg,#0d1117,#161b22);padding:11px 18px;display:flex;align-items:center;gap:10px;flex-shrink:0;position:relative;overflow:hidden}
.m3-hdr::after{content:'';position:absolute;bottom:0;left:-100%;right:-100%;height:2px;background:linear-gradient(90deg,transparent,var(--accent),transparent);animation:ccScan 3.5s ease-in-out infinite}
.m3-hdr.alert::after{background:linear-gradient(90deg,transparent,#ef4444,transparent);animation:ccScan 1.8s ease-in-out infinite}
.m3-ico{width:38px;height:38px;border-radius:8px;flex-shrink:0;display:flex;align-items:center;justify-content:center;font-size:17px;background:rgba(0,212,170,.15);color:var(--accent)}
.m3-info{flex:1;min-width:0}
.m3-name{font-size:17px;font-weight:800;color:#f1f5f9;letter-spacing:-.3px;line-height:1}
.m3-sub{font-size:10.5px;color:rgba(255,255,255,.55);margin-top:3px;font-family:var(--font-mono)}
.m3-kpi{display:flex;gap:10px;flex-shrink:0}
.m3-btns{display:flex;gap:6px;flex-shrink:0}
.m3-btn{display:inline-flex;align-items:center;gap:4px;background:rgba(255,255,255,.07);border:1px solid rgba(255,255,255,.12);border-radius:6px;cursor:pointer;color:rgba(255,255,255,.8);font-size:11.5px;font-weight:600;padding:5px 10px;transition:all .15s;font-family:'Poppins',sans-serif;white-space:nowrap}
.m3-btn:hover{background:rgba(255,255,255,.12);color:#fff}.m3-btn.on{background:rgba(0,212,170,.2);border-color:rgba(0,212,170,.4);color:var(--accent)}
/* Cabinet interior - DARK→LIGHT, LIGHT→DARK */
.m3-body{flex:1;overflow-y:auto;overflow-x:hidden;padding:16px 20px;scrollbar-width:thin;scrollbar-color:#94a3b8 transparent}
.m3-body{background:linear-gradient(180deg,#e2ecf5,#d4e3ef)}
[data-theme="light"] .m3-body{background:linear-gradient(180deg,#0f172a,#1a2234)}
.m3-inner{background:rgba(0,0,0,.04);border:2px solid rgba(0,0,0,.08);border-radius:7px;padding:14px 10px;position:relative;margin-bottom:8px}
[data-theme="light"] .m3-inner{background:rgba(255,255,255,.03);border-color:rgba(255,255,255,.05)}
.m3-inner-lbl{position:absolute;top:-10px;left:14px;font-size:8px;font-weight:700;letter-spacing:1.5px;color:rgba(0,0,0,.25);background:#e2ecf5;padding:0 6px;font-family:'Poppins',sans-serif}
[data-theme="light"] .m3-inner-lbl{color:rgba(255,255,255,.18);background:#0f172a}
.m3-rail{display:flex;flex-wrap:wrap;gap:10px;margin-bottom:22px;align-items:flex-end;position:relative;padding-top:6px}
.m3-rail::before{content:'';position:absolute;left:-5px;right:-5px;top:83px;height:9px;background:linear-gradient(180deg,#96a8ba,#7a8a9a);border-radius:3px;z-index:0;box-shadow:0 2px 5px rgba(0,0,0,.25)}
[data-theme="light"] .m3-rail::before{background:linear-gradient(180deg,#475569,#334155)}
.m3-body.edit-mode .m3-rail::before{background:linear-gradient(180deg,rgba(0,212,170,.7),rgba(0,212,170,.4))}
.m3-foot{padding:7px 18px;border-top:1px solid var(--border);display:flex;align-items:center;justify-content:space-between;font-size:10.5px;color:rgba(255,255,255,.6);flex-shrink:0;background:var(--bg-surface2);font-family:var(--font-mono)}
[data-theme="light"] .m3-foot{color:var(--tx-muted)}
/* ── CONTACTOR UNIT ───────────────────────────────── */
.ck{display:flex;flex-direction:column;align-items:center;gap:4px;cursor:pointer;position:relative;z-index:1;padding-top:4px}
.ck:hover .ck-sw{transform:scale(1.08);filter:brightness(1.1)}
.ck-sw{width:84px;height:172px;transition:transform .2s,filter .2s}
.m3-body.edit-mode .ck{cursor:grab}
.m3-body.edit-mode .ck::after{content:'⠿';position:absolute;top:-4px;left:50%;transform:translateX(-50%);font-size:18px;color:var(--accent);z-index:10;cursor:grab;line-height:1}
.ck.drag-on{opacity:.25;transform:scale(.92)}
.ck.drag-over .ck-sw{transform:scale(1.14) translateY(-4px);filter:brightness(1.18)}
.ck.drag-over::before{content:'';position:absolute;left:-4px;top:0;bottom:0;width:3px;background:var(--accent);border-radius:2px}
.ck-prog{width:82px;height:5px;background:rgba(0,0,0,.12);border-radius:100px;overflow:hidden}
[data-theme="light"] .ck-prog{background:rgba(255,255,255,.1)}
.ck-fill{height:100%;border-radius:100px;transition:width .7s cubic-bezier(0.23,1,0.32,1),background .4s}
.ck-name{font-size:9px;font-weight:600;color:rgba(255,255,255,.92);text-align:center;font-family:'Poppins',sans-serif;max-width:82px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
[data-theme="light"] .ck-name{color:rgba(255,255,255,.88)}
.ck-cnt2{font-size:8px;color:rgba(255,255,255,.65);text-align:center;font-family:var(--font-mono)}
[data-theme="light"] .ck-cnt2{color:rgba(255,255,255,.5)}
.ck-dup{position:absolute;top:4px;right:-4px;background:#ef4444;color:#fff;font-size:7px;font-weight:800;padding:2px 5px;border-radius:4px;z-index:20}
.ck-pm{position:absolute;top:20px;right:-4px;background:#64748b;color:#fff;font-size:7px;font-weight:700;padding:2px 5px;border-radius:4px;z-index:20}
/* ── SVG CONTACTOR CLASSES (theme-reversed) ──────── */
.ci-body{fill:#c4d0dc;stroke:#8fa0b2;stroke-width:1.5px}[data-theme="light"] .ci-body{fill:#2d3748;stroke:#4a5568}
.ci-top {fill:#aabcca;stroke:#8598a6;stroke-width:.8px}[data-theme="light"] .ci-top {fill:#374151;stroke:#4b5563}
.ci-lug {fill:#90a2b0;stroke:#7a8e9c;stroke-width:.7px}[data-theme="light"] .ci-lug {fill:#3f4f60;stroke:#5a6a7a}
.ci-sc  {fill:#6e8090;stroke:#9ab0c0;stroke-width:.5px}[data-theme="light"] .ci-sc  {fill:#64748b;stroke:#94a3b8}
.ci-sl  {stroke:#405060;stroke-width:1.5px;stroke-linecap:round}[data-theme="light"] .ci-sl  {stroke:#94a3b8}
.ci-pl  {font-size:5.5px;fill:#1a2e3e;font-family:'Poppins',sans-serif;font-weight:700}[data-theme="light"] .ci-pl  {fill:#cbd5e1}
.ci-gr  {fill:#9ab0be;opacity:.35}[data-theme="light"] .ci-gr  {fill:#1e293b}
.ci-cw  {fill:#0a1520}
.ci-fc  {fill:#88a0b0}[data-theme="light"] .ci-fc  {fill:#7a8898}
.ci-br  {fill:#ecf2f7}
.ci-bs  {fill:rgba(255,255,255,.6)}
.ci-ax  {fill:#a8bac8;stroke:#8898a6;stroke-width:.7px}[data-theme="light"] .ci-ax  {fill:#3f4f60;stroke:#5a6a7a}
.ci-al  {font-size:4px;fill:#203040;font-family:'Poppins',sans-serif;font-weight:700}[data-theme="light"] .ci-al  {fill:#94a3b8}
.ci-pt  {fill:#1a56db}
.ci-ptx {font-size:6px;fill:#fff;font-family:'Poppins',sans-serif;font-weight:700}
.ci-co  {fill:#b0c2d0;stroke:#8898a6;stroke-width:.7px}[data-theme="light"] .ci-co  {fill:#1e293b;stroke:#334155}
.ci-cw2 {stroke:#304050;stroke-width:1.5px;stroke-linecap:round}[data-theme="light"] .ci-cw2 {stroke:#334155}
.ci-cl  {font-size:4.5px;fill:#203040;font-family:'Poppins',sans-serif;font-weight:700}[data-theme="light"] .ci-cl  {fill:#94a3b8}
.ci-pk  {fill:#c0d0de}[data-theme="light"] .ci-pk  {fill:#1e293b}
/* Bridge animations */
.ctk-bridges{animation:ctkB 3.5s ease-in-out infinite}
@keyframes ctkB{0%,18%{transform:translateY(0)}25%{transform:translateY(-5px)}38%{transform:translateY(-5px)}45%,100%{transform:translateY(0)}}
.ck:nth-child(2n) .ctk-bridges{animation-delay:.9s}.ck:nth-child(3n) .ctk-bridges{animation-delay:1.8s}
.ck:nth-child(4n) .ctk-bridges{animation-delay:2.7s}.ck:nth-child(5n) .ctk-bridges{animation-delay:.45s}
.ck-led{animation:ledG 2.5s ease-in-out infinite}
@keyframes ledG{0%,100%{filter:drop-shadow(0 0 4px #10b981)}50%{filter:drop-shadow(0 0 11px #10b981)}}
.ck.st-warning  .ck-led{animation:ledW 1.4s ease-in-out infinite}@keyframes ledW{0%,100%{filter:drop-shadow(0 0 5px #f59e0b)}50%{filter:drop-shadow(0 0 14px #f59e0b)}}
.ck.st-critical .ck-led{animation:ledC .65s ease-in-out infinite}.ck.st-critical .ctk-bridges{animation-duration:1s}
@keyframes ledC{0%,100%{filter:drop-shadow(0 0 7px #ef4444);opacity:1}50%{filter:drop-shadow(0 0 18px #ef4444);opacity:.15}}
.ck.st-overdue  .ck-led{animation:ledO .4s ease-in-out infinite}.ck.st-overdue .ctk-bridges{animation-duration:.6s}
@keyframes ledO{0%,100%{filter:drop-shadow(0 0 9px #7c3aed);opacity:1}50%{filter:drop-shadow(0 0 22px #7c3aed);opacity:.1}}
/* ── DETAIL POPUP z:4000 ──────────────────────────── */
.m4-bg{display:none;position:fixed;inset:0;background:rgba(0,0,0,.5);z-index:4000;align-items:center;justify-content:center;backdrop-filter:blur(4px);padding:16px}
.m4-bg.active{display:flex}
.m4{background:var(--bg-surface);border:1px solid var(--border);border-radius:var(--r-lg);box-shadow:0 24px 70px rgba(0,0,0,.4);width:min(96vw,820px);max-height:90vh;display:flex;flex-direction:column;overflow:hidden;animation:ccMIn .2s ease}
.m4-hdr{display:flex;align-items:center;gap:10px;padding:12px 18px;border-bottom:1px solid var(--border);background:var(--bg-surface2);flex-shrink:0}
.m4-ico{width:36px;height:36px;border-radius:8px;display:flex;align-items:center;justify-content:center;font-size:16px;flex-shrink:0}
.m4-ico.sg{background:rgba(16,185,129,.1);color:#10b981}.m4-ico.sw{background:rgba(245,158,11,.1);color:#f59e0b}
.m4-ico.sc,.m4-ico.so{background:rgba(239,68,68,.1);color:#ef4444}
.m4-name{font-size:15px;font-weight:700;color:var(--tx-pri);flex:1;font-family:'Poppins',sans-serif}
.m4-badge{display:inline-flex;align-items:center;gap:3px;padding:3px 10px;border-radius:100px;font-size:10px;font-weight:700;font-family:'Poppins',sans-serif}
.m4-badge.sg{background:rgba(16,185,129,.1);color:#10b981;border:1px solid rgba(16,185,129,.25)}
.m4-badge.sw{background:rgba(245,158,11,.1);color:#f59e0b;border:1px solid rgba(245,158,11,.25)}
.m4-badge.sc{background:rgba(239,68,68,.1);color:#ef4444;border:1px solid rgba(239,68,68,.3)}
.m4-badge.so{background:rgba(124,58,237,.1);color:#7c3aed;border:1px solid rgba(124,58,237,.3)}
.m4-x{background:none;border:none;cursor:pointer;color:var(--tx-muted);font-size:18px;padding:4px 7px;border-radius:var(--r-sm);line-height:1;transition:color .15s,background .15s}
.m4-x:hover{color:var(--danger);background:rgba(239,68,68,.08)}
.m4-body{overflow-y:auto;flex:1;padding:16px 18px;display:flex;flex-direction:column;gap:14px;scrollbar-width:thin;scrollbar-color:#334155 transparent}
.m4-top{display:grid;grid-template-columns:260px 1fr;gap:16px;align-items:start}
@media(max-width:620px){.m4-top{grid-template-columns:1fr}}
.m4-gw{display:flex;flex-direction:column;align-items:center;gap:4px}
.m4-alert{background:rgba(239,68,68,.1);border:1px solid rgba(239,68,68,.3);border-radius:var(--r-sm);padding:8px 12px;display:flex;align-items:center;gap:8px;font-size:11.5px;font-weight:600;color:#ef4444;font-family:'Poppins',sans-serif}
.m4-dtbl{width:100%;font-size:12px;border-collapse:collapse;font-family:'Poppins',sans-serif}
.m4-dtbl td{padding:6px 0;border-bottom:1px solid var(--border);vertical-align:top}
.m4-dtbl tr:last-child td{border-bottom:none}
.m4-dtbl td:first-child{color:rgba(255,255,255,.55);font-size:10px;text-transform:uppercase;letter-spacing:.5px;font-weight:700;width:115px;padding-right:8px;padding-top:8px}
[data-theme="light"] .m4-dtbl td:first-child{color:var(--tx-muted)}
.m4-dtbl td:last-child{color:var(--tx-pri);font-family:var(--font-mono);font-size:11.5px;font-weight:500;word-break:break-all}
.m4-pm{background:var(--bg-surface2);border:1px solid var(--border);border-radius:var(--r-md);overflow:hidden}
.m4-pmh{padding:10px 14px;border-bottom:1px solid var(--border);font-size:11px;font-weight:700;text-transform:uppercase;letter-spacing:.7px;color:rgba(255,255,255,.7);display:flex;align-items:center;gap:6px;font-family:'Poppins',sans-serif}
[data-theme="light"] .m4-pmh{color:var(--tx-muted)}
.m4-pmh i{color:var(--accent)}
.m4-pmtbl{width:100%;border-collapse:collapse;font-size:12px;font-family:'Poppins',sans-serif}
.m4-pmtbl th{background:var(--thead-bg);color:rgba(255,255,255,.7);font-size:10px;font-weight:700;text-transform:uppercase;padding:7px 12px;border-bottom:2px solid var(--border);text-align:left;white-space:nowrap;position:sticky;top:0}
[data-theme="light"] .m4-pmtbl th{color:var(--tx-muted)}
.m4-pmtbl td{padding:7px 12px;border-bottom:1px solid var(--border);color:var(--tx-pri)}
.m4-pmtbl tr:last-child td{border-bottom:none}.m4-pmtbl tr:hover{background:var(--row-hover)}
.m4-pme{text-align:center;padding:24px;color:rgba(255,255,255,.45);font-size:12px;font-family:'Poppins',sans-serif}
[data-theme="light"] .m4-pme{color:var(--tx-muted)}
.cc-mono{font-family:var(--font-mono);font-size:11.5px;font-weight:500}
/* Toast */
.toast-box{position:fixed;bottom:20px;right:20px;z-index:9999;padding:10px 18px;border-radius:8px;font-size:12px;font-weight:600;font-family:'Poppins',sans-serif;box-shadow:0 6px 24px rgba(0,0,0,.3);transition:opacity .3s;max-width:320px;display:none}
.toast-box.ok{background:#10b981;color:#fff}.toast-box.err{background:#ef4444;color:#fff}.toast-box.warn{background:#f59e0b;color:#0f172a}
.cc-err-box{background:rgba(239,68,68,.07);border:1px solid rgba(239,68,68,.28);border-radius:var(--r-md);padding:12px 16px;color:var(--danger);font-size:13px;font-weight:600;display:flex;align-items:flex-start;gap:10px;margin-bottom:12px}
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
</style></head>
<body>
<form id="form1" runat="server">
<asp:ScriptManager ID="SM1" runat="server" EnablePageMethods="true"/>
<iframe src="../../Controls/header.aspx" class="header-frame" id="headerFrame" style="display:none;"></iframe>
<asp:HiddenField ID="hfData" runat="server"/>
<span id="srvTotal"    style="display:none"><asp:Literal ID="litTotal"    runat="server">0</asp:Literal></span>
<span id="srvGood"     style="display:none"><asp:Literal ID="litGood"     runat="server">0</asp:Literal></span>
<span id="srvWarning"  style="display:none"><asp:Literal ID="litWarning"  runat="server">0</asp:Literal></span>
<span id="srvCritical" style="display:none"><asp:Literal ID="litCritical" runat="server">0</asp:Literal></span>
<span id="srvLines"    style="display:none"><asp:Literal ID="litLines"    runat="server">0</asp:Literal></span>

<div class="hw">
  <!-- STRIP -->
  <div class="cc-strip">
    <div class="cc-sl">
      <div class="cc-tag">IIOT — Manufacturing</div>
      <div class="cc-title">Contactor <span>Counter</span></div>
      <div id="dbgHeroTime">Ready</div>
    </div>
    <div class="cc-pills">
      <div class="cc-pill"><div class="cc-pv c0" id="uiLines">0</div><div class="cc-pl">Lines</div></div>
      <div class="cc-pill"><div class="cc-pv c0" id="uiTotal">0</div><div class="cc-pl">Total</div></div>
      <div class="cc-pill clk" onclick="fStat(event,'good')"><div class="cc-pv cG" id="uiGood">0</div><div class="cc-pl">Good</div></div>
      <div class="cc-pill clk" onclick="fStat(event,'warning')"><div class="cc-pv cW" id="uiWarning">0</div><div class="cc-pl">Warning</div></div>
      <div class="cc-pill clk" onclick="fStat(event,'critical')"><div class="cc-pv cC" id="uiCritical">0</div><div class="cc-pl">Need PM</div></div>
    </div>
  </div>
<asp:Panel ID="pnlError" runat="server" Visible="false">
  <div class="hw" style="padding-bottom:0"><div class="cc-err-box"><i class="bi bi-exclamation-triangle-fill"></i><div><strong>Database Error</strong><br/><asp:Literal ID="litErrMsg" runat="server"/></div></div></div>
</asp:Panel>
  <!-- TOOLBAR -->
  <div class="cc-tb" id="ccTb">
    <div class="cc-tb-l">
      <div class="cc-search"><i class="bi bi-search"></i><input type="text" id="ccQ" placeholder="Search line, station, PSN..." oninput="ccFilter()"/></div>
      <select class="cc-sel" id="ccStat" onchange="ccFilter()"><option value="">All Status</option><option value="good">Good</option><option value="warning">Warning</option><option value="critical">Critical</option><option value="overdue">Overdue</option></select>
      <span class="cc-sep cc-eo"></span>
      <button type="button" class="cc-btn done cc-eo" onclick="dToggleEdit()" id="dashDoneBtn">✓ Done Editing</button>
      <button type="button" class="cc-btn cc-eo" style="font-family:monospace;letter-spacing:.5px" onclick="dPreset('ih')">I→</button>
      <button type="button" class="cc-btn cc-eo" style="font-family:monospace;letter-spacing:.5px" onclick="dPreset('iv')">I↓</button>
      <button type="button" class="cc-btn cc-eo" style="font-family:monospace;letter-spacing:.5px" onclick="dPreset('grid')">⊞ Grid</button>
      <button type="button" class="cc-btn cc-eo on" id="dConnBtn" onclick="dToggleConn()"><i class="bi bi-bezier2"></i> Lines</button>
    </div>
    <div class="cc-tb-r">
      <div class="cc-perm" id="permBanner" style="display:none"><i class="bi bi-lock-fill"></i> View only — Admin/Engineer can edit</div>
      <button type="button" class="cc-btn" id="dashEditBtn" onclick="dToggleEdit()" style="display:none"><i class="bi bi-pencil-square"></i> Edit Layout</button>
      <button type="button" class="cc-btn" onclick="dZoomOut()"><i class="bi bi-dash"></i></button>
      <span id="dZoomLbl" style="font-size:11px;font-weight:700;color:rgba(255,255,255,.75);font-family:monospace;min-width:38px;text-align:center">100%</span>
      <button type="button" class="cc-btn" onclick="dZoomIn()"><i class="bi bi-plus"></i></button>
    </div>
  </div>
  <!-- DASHBOARD CANVAS -->
  <div class="dash-outer" id="dashOuter">
    <div class="dash-canvas" id="dashCanvas">
      <svg class="dash-svg" id="dashSvg" xmlns="http://www.w3.org/2000/svg">
        <defs>
          <marker id="dG" markerWidth="9" markerHeight="7" refX="8" refY="3.5" orient="auto" markerUnits="strokeWidth"><polygon points="0,0 9,3.5 0,7" fill="#10b981" opacity=".85"/></marker>
          <marker id="dW" markerWidth="9" markerHeight="7" refX="8" refY="3.5" orient="auto" markerUnits="strokeWidth"><polygon points="0,0 9,3.5 0,7" fill="#f59e0b" opacity=".85"/></marker>
          <marker id="dR" markerWidth="9" markerHeight="7" refX="8" refY="3.5" orient="auto" markerUnits="strokeWidth"><polygon points="0,0 9,3.5 0,7" fill="#ef4444" opacity=".85"/></marker>
        </defs>
      </svg>
    </div>
  </div>
</div>
<!-- STATION CANVAS z:2000 -->
<div class="m2-bg" id="m2Bg">
  <div class="m2">
    <div class="m2-hdr" id="m2Hdr">
      <div class="m2-ico sg" id="m2Ico"><i class="bi bi-diagram-3-fill"></i></div>
      <div class="m2-info"><div class="m2-name" id="m2Name">—</div><div class="m2-sub" id="m2Sub">—</div></div>
      <div class="m2-kpi">
        <div class="kpi"><div class="kpi-v" id="m2KT" style="color:var(--accent-2)">0</div><div class="kpi-l" style="color:rgba(255,255,255,.55)">Total</div></div>
        <div class="kpi"><div class="kpi-v" id="m2KG" style="color:#10b981">0</div><div class="kpi-l" style="color:rgba(255,255,255,.55)">Good</div></div>
        <div class="kpi"><div class="kpi-v" id="m2KW" style="color:#f59e0b">0</div><div class="kpi-l" style="color:rgba(255,255,255,.55)">Warn</div></div>
        <div class="kpi"><div class="kpi-v" id="m2KC" style="color:#ef4444">0</div><div class="kpi-l" style="color:rgba(255,255,255,.55)">Crit</div></div>
      </div>
      <button type="button" class="m2-x" onclick="m2Close()"><i class="bi bi-x-lg"></i></button>
    </div>
    <div class="m2-tb" id="m2Tb">
      <button type="button" class="tb-btn" id="m2EditBtn" onclick="m2ToggleEdit()" style="display:none"><i class="bi bi-pencil-square"></i> <span id="m2EditLbl">Edit</span></button>
      <button type="button" class="tb-btn on" id="m2ConnBtn" onclick="m2ToggleConn()"><i class="bi bi-bezier2"></i> Lines</button>
      <span class="tb-sep tb-eo"></span>
      <button type="button" class="tb-btn tb-mono tb-eo" data-cp="ih" onclick="m2Preset('ih')">I↔</button>
      <button type="button" class="tb-btn tb-mono tb-eo" data-cp="iv" onclick="m2Preset('iv')">I↕</button>
      <button type="button" class="tb-btn tb-mono tb-eo" data-cp="l"  onclick="m2Preset('l')">L</button>
      <button type="button" class="tb-btn tb-mono tb-eo" data-cp="u"  onclick="m2Preset('u')">U</button>
      <span class="tb-sep tb-eo"></span>
      <button type="button" class="tb-btn tb-eo" onclick="m2Rot90()"><i class="bi bi-arrow-clockwise"></i> 90°</button>
      <button type="button" class="tb-btn on tb-eo" id="m2SnapBtn" onclick="m2ToggleSnap()"><i class="bi bi-grid-3x3"></i> Snap</button>
      <button type="button" class="tb-btn tb-eo" onclick="m2Reset()"><i class="bi bi-arrow-counterclockwise"></i></button>
      <button type="button" class="tb-btn done tb-eo" onclick="m2ToggleEdit()">✓ Done</button>
    </div>
    <div class="m2-hint" id="m2Hint"><i class="bi bi-arrows-move"></i> Drag stations to reposition · <span id="m2SnapHint">Snap 20px active</span> <span style="color:#f59e0b;font-size:10px;margin-left:8px">Saved to database</span></div>
    <div class="m2-co" id="m2CO">
      <div class="m2-canvas" id="m2Canvas">
        <svg class="m2-svg" id="m2Svg" xmlns="http://www.w3.org/2000/svg">
          <defs>
            <marker id="sG" markerWidth="9" markerHeight="7" refX="8" refY="3.5" orient="auto" markerUnits="strokeWidth"><polygon points="0,0 9,3.5 0,7" fill="#10b981" opacity=".9"/></marker>
            <marker id="sW" markerWidth="9" markerHeight="7" refX="8" refY="3.5" orient="auto" markerUnits="strokeWidth"><polygon points="0,0 9,3.5 0,7" fill="#f59e0b" opacity=".9"/></marker>
            <marker id="sR" markerWidth="9" markerHeight="7" refX="8" refY="3.5" orient="auto" markerUnits="strokeWidth"><polygon points="0,0 9,3.5 0,7" fill="#ef4444" opacity=".9"/></marker>
          </defs>
        </svg>
      </div>
    </div>
    <div class="m2-zr">
      <div class="m2-zi"><span id="m2Foot"><i class="bi bi-diagram-3"></i> —</span></div>
      <div class="m2-zc">
        <button type="button" class="m2-zb" onclick="m2ZOut()"><i class="bi bi-dash-lg"></i></button>
        <span class="m2-zl" id="m2ZLbl">100%</span>
        <span style="width:1px;height:16px;background:var(--border);margin:0 2px"></span>
        <button type="button" class="m2-zb" onclick="m2ZIn()"><i class="bi bi-plus-lg"></i></button>
        <span style="width:1px;height:16px;background:var(--border);margin:0 2px"></span>
        <button type="button" class="m2-zb" onclick="m2ZReset()" style="font-size:12px"><i class="bi bi-fullscreen-exit"></i></button>
      </div>
    </div>
  </div>
</div>
<!-- PANEL CABINET z:3000 -->
<div class="m3-bg" id="m3Bg">
  <div class="m3">
    <div class="m3-hdr" id="m3Hdr">
      <div class="m3-ico"><i class="bi bi-boxes"></i></div>
      <div class="m3-info"><div class="m3-name" id="m3Name">—</div><div class="m3-sub" id="m3Sub">—</div></div>
      <div class="m3-kpi">
        <div class="kpi"><div class="kpi-v" id="m3ST" style="color:var(--accent-2)">0</div><div class="kpi-l" style="color:rgba(255,255,255,.55)">Total</div></div>
        <div class="kpi"><div class="kpi-v" id="m3SG" style="color:#10b981">0</div><div class="kpi-l" style="color:rgba(255,255,255,.55)">Good</div></div>
        <div class="kpi"><div class="kpi-v" id="m3SW" style="color:#f59e0b">0</div><div class="kpi-l" style="color:rgba(255,255,255,.55)">Warn</div></div>
        <div class="kpi"><div class="kpi-v" id="m3SC" style="color:#ef4444">0</div><div class="kpi-l" style="color:rgba(255,255,255,.55)">PM!</div></div>
      </div>
      <div class="m3-btns">
        <button type="button" class="m3-btn" id="m3EditBtn" onclick="m3ToggleEdit()" style="display:none"><i class="bi bi-pencil-square"></i> <span id="m3EditLbl">Edit Order</span></button>
        <button type="button" class="m3-btn" onclick="m3Close()"><i class="bi bi-x-lg"></i></button>
      </div>
    </div>
    <div class="m3-body" id="m3Body"></div>
    <div class="m3-foot"><span><i class="bi bi-lightning-charge-fill" style="color:var(--accent)"></i> <span id="m3FootStn">—</span></span><span id="m3FootTime">—</span></div>
  </div>
</div>
<!-- DETAIL POPUP z:4000 -->
<div class="m4-bg" id="m4Bg">
  <div class="m4">
    <div class="m4-hdr">
      <div class="m4-ico sg" id="m4Ico"><i class="bi bi-lightning-fill"></i></div>
      <div class="m4-name" id="m4Name">—</div>
      <span class="m4-badge sg" id="m4Badge">GOOD</span>
      <button type="button" class="m4-x" onclick="m4Close()"><i class="bi bi-x-lg"></i></button>
    </div>
    <div class="m4-body">
      <div id="m4Alert"></div>
      <div class="m4-top">
        <div class="m4-gw"><div id="m4Gauge"></div><div id="m4GaugeSub" style="font-size:11px;color:rgba(255,255,255,.55);font-family:var(--font-mono);text-align:center;margin-top:4px"></div></div>
        <table class="m4-dtbl" id="m4Tbl"></table>
      </div>
      <div class="m4-pm">
        <div class="m4-pmh"><i class="bi bi-clock-history"></i> PM History (Last 10)</div>
        <div id="m4PMBody"><div class="m4-pme"><i class="bi bi-hourglass" style="display:block;font-size:24px;margin-bottom:8px;opacity:.3"></i>Loading...</div></div>
      </div>
    </div>
  </div>
</div>
</form>
<div class="toast-box" id="ccToast"></div>
<script src="../../Assets/js/bootstrap.bundle.min.js"></script>
<script>
    /*================================================================
      Contactor Counter v3 – Complete Client JS
      • Poppins font · White small text · English
      • Dashboard canvas (draggable line cards, SQL-persisted)
      • Station canvas (SQL-persisted, admin/engineer only)
      • Panel cabinet (drag-to-reorder, SQL-persisted)
      • BUG FIX: contactor detail always opens on click
      • Speedometer gauge  · Realistic animated SVG contactor
    ================================================================*/
    /* ── THEME ─────────────────────────── */
    var TK = 'mfg-theme';
    function _th(t) { var h = document.documentElement; if (h.getAttribute('data-theme') === t) return; h.setAttribute('data-theme', t); h.style.background = t === 'dark' ? '#0a0f1e' : '#f0f4f8'; h.style.colorScheme = t === 'dark' ? 'dark' : 'light'; }
    try { new BroadcastChannel('mfg-theme-channel').onmessage = function (e) { if (e.data && e.data.theme) _th(e.data.theme); }; } catch (e) { }
    window.addEventListener('storage', function (e) { if (e.key === TK && e.newValue) _th(e.newValue); });
    window.addEventListener('message', function (e) { if (e.data && e.data.type === 'themeChange' && e.data.theme) _th(e.data.theme); });
    window.addEventListener('load', function () { var f = document.getElementById('headerFrame'); if (f && f.contentWindow) f.contentWindow.postMessage({ type: 'setHeaderInfo', title: 'Contactor Counter', icon: 'fas fa-bolt' }, '*'); });
    window.addEventListener('message', function (e) {

        if (e.data && e.data.type === 'setUserInfo') {

            var el = document.getElementById('dbgHeroTime');

            if (el) {
                el.setAttribute('data-user', e.data.user);
                el.setAttribute('data-role', e.data.role);
            }
        }

    });


    /* ── Hero clock ── */
    function tickHero() {

        var el = document.getElementById('dbgHeroTime');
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
    /* ── GLOBAL STATE ──────────────────── */
    var CC = { items: [], layout: { line: [], station: [], panel: [] }, canEdit: false, selLine: null, selStn: null, selPSN: null };
    var DASH = { edit: false, conn: true, zoom: 1, drag: { on: false } };
    var M2 = { edit: false, conn: true, snap: 20, zoom: 1, drag: { on: false } };
    var M3 = { edit: false, dragPSN: null, locId: '' };
    var SC = { good: '#10b981', warning: '#f59e0b', critical: '#ef4444', overdue: '#7c3aed' };
    var SL = { good: 'GOOD', warning: 'WARNING', critical: 'CRITICAL', overdue: 'OVERDUE' };
    const LW = 210, LH = 130, LPX = 50, LPY = 50, LMW = 260, LMH = 170;
    const UW = 130, UH = 178, UPX = 50, UPY = 50;
    /* ── HELPERS ───────────────────────── */
    function $(id) { return document.getElementById(id); }
    function _e(s) { if (s == null) return ''; return String(s).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;'); }
    function _lineSt(items) { if (items.some(function (i) { return i.status === 'overdue'; })) return 'overdue'; if (items.some(function (i) { return i.status === 'critical'; })) return 'critical'; if (items.some(function (i) { return i.status === 'warning'; })) return 'warning'; return 'good'; }
    function _grp(arr, key) { var g = {}; arr.forEach(function (x) { var v = x[key] || '?'; if (!g[v]) g[v] = []; g[v].push(x); }); return g; }
    function _now() { var n = new Date(), P = function (x) { return String(x).padStart(2, '0') }; return P(n.getHours()) + ':' + P(n.getMinutes()) + ':' + P(n.getSeconds()); }
    function _ctr(id, target) { var el = $(id); if (!el) return; var c = parseInt(el.textContent, 10) || 0; if (c === target) return; var dir = target > c ? 1 : -1, step = Math.max(1, Math.ceil(Math.abs(target - c) / 10)), n = 0, t = setInterval(function () { c = Math.min(Math.max(c + dir * step, Math.min(c, target)), Math.max(c, target)); el.textContent = c; if (c === target || ++n > 25) clearInterval(t); }, 28); }
    function _svgEl(tag) { return document.createElementNS('http://www.w3.org/2000/svg', tag); }
    function _dr(l, v) { return '<tr><td>' + l + '</td><td>' + v + '</td></tr>'; }
    function _bezier(p1, p2) { var a = Math.atan2(p2.y - p1.y, p2.x - p1.x), d = Math.hypot(p2.x - p1.x, p2.y - p1.y), t = Math.min(d * .35, 60); return 'M ' + p1.x + ',' + p1.y + ' C ' + (p1.x + Math.cos(a) * t) + ',' + (p1.y + Math.sin(a) * t) + ' ' + (p2.x - Math.cos(a) * t) + ',' + (p2.y - Math.sin(a) * t) + ' ' + p2.x + ',' + p2.y; }
    /* Toast */
    function _toast(msg, type) { var t = $('ccToast'); if (!t) return; t.textContent = msg; t.className = 'toast-box ' + (type || 'ok'); t.style.display = 'block'; setTimeout(function () { t.style.opacity = '0'; setTimeout(function () { t.style.display = 'none'; t.style.opacity = '1'; }, 300); }, 2800); }
    /* Layout map helper */
    function _lmap(type, parent) { var m = {}; ((CC.layout && CC.layout[type]) || []).forEach(function (l) { if (l.p === parent) m[l.k] = { x: l.x, y: l.y, s: l.s }; }); return m; }
    /* ── INIT ──────────────────────────── */
    function init() {
        var hf = $('hfData'); if (hf && hf.value) { try { var d = JSON.parse(hf.value); CC.items = d.items || []; CC.layout = d.layout || { line: [], station: [], panel: [] }; CC.canEdit = !!d.canEdit; } catch (e) { } }
        function srv(id) { var el = $(id); return el ? parseInt(el.innerText.trim(), 10) || 0 : 0; }
        _ctr('uiLines', srv('srvLines')); _ctr('uiTotal', srv('srvTotal'));
        _ctr('uiGood', srv('srvGood')); _ctr('uiWarning', srv('srvWarning')); _ctr('uiCritical', srv('srvCritical'));
        $('uiTime').textContent = _now(); $('uiPS').textContent = 'live';
        /* Role UI */
        var eb = $('dashEditBtn'), pb = $('permBanner'), m2e = $('m2EditBtn'), m3e = $('m3EditBtn');
        if (CC.canEdit) { if (eb) eb.style.display = ''; if (pb) pb.style.display = 'none'; }
        else { if (eb) eb.style.display = 'none'; if (pb) pb.style.display = ''; }
        if (m2e) m2e.style.display = CC.canEdit ? '' : 'none';
        if (m3e) m3e.style.display = CC.canEdit ? '' : 'none';
        _renderDash();
        /* Wheel zoom */
        var co = $('dashOuter'); if (co) co.addEventListener('wheel', function (e) { if (e.ctrlKey || e.metaKey) { e.preventDefault(); e.deltaY < 0 ? dZoomIn() : dZoomOut(); } }, { passive: false });
        var m2co = $('m2CO'); if (m2co) m2co.addEventListener('wheel', function (e) { if (e.ctrlKey || e.metaKey) { e.preventDefault(); e.deltaY < 0 ? m2ZIn() : m2ZOut(); } }, { passive: false });
        _restoreState();
        startPoll();
    }
    /* ── POLLING ───────────────────────── */
    function startPoll() { setInterval(poll, 10000); }
    function poll() {
        var chip = $('ccChip'); if (chip) chip.classList.add('polling');
        if (typeof PageMethods !== 'undefined' && PageMethods.GetData) PageMethods.GetData(_pollOk, _pollErr);
        else fetch(window.location.pathname + '/GetData', { method: 'POST', headers: { 'Content-Type': 'application/json; charset=utf-8' }, body: '{}' }).then(function (r) { return r.json(); }).then(function (d) { _pollOk(d.d); }).catch(_pollErr);
    }
    function _pollOk(json) {
        var chip = $('ccChip'); if (chip) chip.classList.remove('polling');
        if (!json) return; var d; try { d = JSON.parse(json); } catch (e) { return; } if (d.error) return;
        var s = d._s || {};
        _ctr('uiLines', s.lines || 0); _ctr('uiTotal', s.total || 0); _ctr('uiGood', s.good || 0);
        _ctr('uiWarning', s.warning || 0); _ctr('uiCritical', (s.critical || 0) + (s.overdue || 0));
        $('uiTime').textContent = d._t || _now(); $('uiPS').textContent = 'live';
        CC.items = d.items || [];
        _updateDashCards();
        if (CC.selLine) { var gr = _grp(CC.items, 'line'); if (gr[CC.selLine]) _m2Kpi(gr[CC.selLine]); }
        if (CC.selStn && !M3.edit) { var si = CC.items.filter(function (x) { return x.line === CC.selLine && x.station === CC.selStn; }); if (si.length) _m3Stats(si); }
    }
    function _pollErr() { var c = $('ccChip'); if (c) c.classList.remove('polling'); }
    /* ── SQL SAVE ──────────────────────── */
    var _saving = false;
    function _sql(items, msg) {
        if (!CC.canEdit) { _toast('Permission denied', 'err'); return; }
        if (_saving) return; _saving = true;
        var json = JSON.stringify(items);
        function done(r) { _saving = false; if (r && r.ok) _toast(msg || 'Saved', 'ok'); else if (r && r.error === 'permission') _toast('Admin/Engineer only', 'err'); else if (r && r.error) _toast('Save error', 'err'); }
        if (typeof PageMethods !== 'undefined' && PageMethods.SaveLayoutPositions) {
            PageMethods.SaveLayoutPositions(json, function (res) { try { done(JSON.parse(res || '{}')); } catch (e) { done({ ok: true }); } }, function () { _saving = false; _toast('Save failed', 'err'); });
        } else {
            fetch(window.location.pathname + '/SaveLayoutPositions', { method: 'POST', headers: { 'Content-Type': 'application/json; charset=utf-8' }, body: JSON.stringify({ layoutJson: json }) })
                .then(function (r) { return r.json(); }).then(function (d) { done(d.d ? JSON.parse(d.d || '{}') : d); }).catch(function () { _saving = false; _toast('Network error', 'err'); });
        }
    }
    function _saveDash() { var items = Array.from(document.querySelectorAll('#dashCanvas .lc')).map(function (c, i) { return { type: 'line', key: c.dataset.line, parent: '', x: parseInt(c.style.left) || 50, y: parseInt(c.style.top) || 50, sort: i }; }); _sql(items, 'Line layout saved'); }
    function _saveStn(ln) { var items = Array.from(document.querySelectorAll('#m2Canvas .su')).map(function (c, i) { return { type: 'station', key: c.dataset.stn, parent: ln || '', x: parseInt(c.style.left) || 50, y: parseInt(c.style.top) || 50, sort: i }; }); _sql(items, 'Station layout saved'); }
    function _savePanel(locId) { var items = Array.from(document.querySelectorAll('#m3Body .ck')).map(function (c, i) { return { type: 'panel', key: c.dataset.psn, parent: locId || '', x: 0, y: 0, sort: i }; }); _sql(items, 'Panel order saved'); }
    /* ════ DASHBOARD CANVAS ════════════════════════════ */
    function _renderDash() {
        var canvas = $('dashCanvas'); if (!canvas) return;
        Array.from(canvas.querySelectorAll('.lc')).forEach(function (el) { el.remove(); });
        var byLine = _grp(CC.items, 'line'), lines = Object.keys(byLine);
        if (!lines.length) { canvas.innerHTML += '<div style="position:absolute;top:50%;left:50%;transform:translate(-50%,-50%);text-align:center;color:rgba(255,255,255,.3);font-size:14px;font-weight:600"><i class="bi bi-lightning-charge" style="font-size:48px;display:block;margin-bottom:12px;opacity:.25"></i>No data</div>'; return; }
        var posMap = _lmap('line', '');
        /* Sort by saved sort order */
        lines.sort(function (a, b) { var pa = posMap[a] ? posMap[a].s : 99, pb = posMap[b] ? posMap[b].s : 99; return pa - pb; });
        lines.forEach(function (ln, i) {
            var items = byLine[ln]; var p = posMap[ln] || _autoPos(i, lines.length);
            var tmp = document.createElement('div'); tmp.innerHTML = _buildLc(ln, items, p.x, p.y, i);
            var card = tmp.firstChild; card.style.animationDelay = (i * 0.06) + 's'; canvas.appendChild(card);
            _dashDragInit(card);
            card.addEventListener('click', function (e) { if (DASH.edit) return; e.stopPropagation(); m2Open(ln); });
        });
        _resizeDash(); _dashConn();
    }
    function _autoPos(i, total) { var cols = Math.max(3, Math.ceil(Math.sqrt(total))); return { x: LPX + (i % cols) * LMW, y: LPY + Math.floor(i / cols) * LMH }; }
    function _buildLc(ln, items, x, y, i) {
        var st = _lineSt(items);
        var good = items.filter(function (i) { return i.status === 'good'; }).length;
        var warn = items.filter(function (i) { return i.status === 'warning'; }).length;
        var crit = items.filter(function (i) { return i.status === 'critical'; }).length;
        var over = items.filter(function (i) { return i.status === 'overdue'; }).length;
        var stMap = {}; items.forEach(function (it) { var cs = it.status; if (!stMap[it.station] || cs === 'overdue' || (cs === 'critical' && stMap[it.station] !== 'overdue') || (cs === 'warning' && stMap[it.station] === 'good')) stMap[it.station] = cs; });
        var tags = Object.keys(stMap).slice(0, 5).map(function (s) { return '<span class="lc-tag ' + stMap[s] + '">' + _e(s) + '</span>'; }).join('');
        if (Object.keys(stMap).length > 5) tags += '<span class="lc-tag">+' + (Object.keys(stMap).length - 5) + '</span>';
        return '<div class="lc st-' + st + '" data-line="' + _e(ln) + '" style="left:' + x + 'px;top:' + y + 'px;">'
            + '<div class="lc-hdr"><div class="lc-ico"><i class="bi bi-diagram-3-fill"></i></div>'
            + '<div class="lc-name">' + _e(ln) + '</div><div class="lc-cnt">' + items.length + ' Ctk</div></div>'
            + '<div class="lc-sr-row">'
            + (good > 0 ? '<span class="lc-sr good"><i class="bi bi-check-circle-fill"></i>' + good + '</span>' : '')
            + (warn > 0 ? '<span class="lc-sr warning"><i class="bi bi-exclamation-circle-fill"></i>' + warn + '</span>' : '')
            + (crit > 0 ? '<span class="lc-sr critical"><i class="bi bi-x-circle-fill"></i>' + crit + '</span>' : '')
            + (over > 0 ? '<span class="lc-sr overdue"><i class="bi bi-exclamation-octagon-fill"></i>' + over + '</span>' : '')
            + '</div><div class="lc-tags">' + tags + '</div>'
            + '<div class="lc-foot"><span class="lc-view"><i class="bi bi-boxes"></i> View Panels <i class="bi bi-arrow-right-short"></i></span></div>'
            + '</div>';
    }
    function _updateDashCards() {
        var byLine = _grp(CC.items, 'line');
        document.querySelectorAll('#dashCanvas .lc').forEach(function (c) {
            var ln = c.dataset.line, items = byLine[ln] || [], st = _lineSt(items);
            c.className = 'lc st-' + st;
            var good = items.filter(function (i) { return i.status === 'good'; }).length;
            var warn = items.filter(function (i) { return i.status === 'warning'; }).length;
            var crit = items.filter(function (i) { return i.status === 'critical'; }).length;
            var over = items.filter(function (i) { return i.status === 'overdue'; }).length;
            var sr = c.querySelector('.lc-sr-row');
            if (sr) sr.innerHTML = (good > 0 ? '<span class="lc-sr good"><i class="bi bi-check-circle-fill"></i>' + good + '</span>' : '') + (warn > 0 ? '<span class="lc-sr warning"><i class="bi bi-exclamation-circle-fill"></i>' + warn + '</span>' : '') + (crit > 0 ? '<span class="lc-sr critical"><i class="bi bi-x-circle-fill"></i>' + crit + '</span>' : '') + (over > 0 ? '<span class="lc-sr overdue"><i class="bi bi-exclamation-octagon-fill"></i>' + over + '</span>' : '');
        });
        _dashConn(); ccFilter();
    }
    function ccFilter() {
        var q = ($('ccQ').value || '').toLowerCase().trim(), stat = $('ccStat').value || '';
        var byLine = _grp(CC.items, 'line');
        document.querySelectorAll('#dashCanvas .lc').forEach(function (c) {
            var ln = c.dataset.line, items = byLine[ln] || [], st = _lineSt(items);
            var okQ = !q || ln.toLowerCase().indexOf(q) >= 0 || items.some(function (i) { return i.station.toLowerCase().indexOf(q) >= 0 || i.psn.toLowerCase().indexOf(q) >= 0; });
            var okS = !stat || (stat === 'critical' && (st === 'critical' || st === 'overdue')) || st === stat;
            c.style.opacity = (okQ && okS) ? '1' : '.15'; c.style.pointerEvents = (okQ && okS) ? '' : 'none';
        });
    }
    function fStat(e, s) { $('ccStat').value = s; ccFilter(); }
    /* Dash edit */
    function dToggleEdit() {
        if (!CC.canEdit) { _toast('Only Admin/Engineer can edit layout', 'err'); return; }
        DASH.edit = !DASH.edit;
        var canvas = $('dashCanvas'), tb = $('ccTb'), btn = $('dashEditBtn');
        canvas && canvas.classList.toggle('edit-mode', DASH.edit);
        tb && tb.classList.toggle('tb-edit', DASH.edit);
        if (btn) { btn.classList.toggle('active', DASH.edit); btn.innerHTML = DASH.edit ? '<i class="bi bi-check-lg"></i> Done' : '<i class="bi bi-pencil-square"></i> Edit Layout'; }
        var done = $('dashDoneBtn'); if (done) done.style.display = DASH.edit ? '' : 'none';
        if (!DASH.edit) _saveDash();
    }
    function dToggleConn() { DASH.conn = !DASH.conn; var b = $('dConnBtn'); if (b) b.classList.toggle('on', DASH.conn); if (DASH.conn) _dashConn(); else { var svg = $('dashSvg'); if (svg) { Array.from(svg.children).forEach(function (ch) { if (ch.tagName.toLowerCase() !== 'defs') svg.removeChild(ch); }); } } }
    function dPreset(t) {
        if (!CC.canEdit) { _toast('Only Admin/Engineer can edit layout', 'err'); return; }
        var cards = Array.from(document.querySelectorAll('#dashCanvas .lc')), n = cards.length; if (!n) return;
        if (t === 'ih') cards.forEach(function (c, i) { c.style.left = (LPX + i * LMW) + 'px'; c.style.top = LPY + 'px'; });
        else if (t === 'iv') cards.forEach(function (c, i) { c.style.left = LPX + 'px'; c.style.top = (LPY + i * LMH) + 'px'; });
        else { var cols = Math.max(3, Math.ceil(Math.sqrt(n))); cards.forEach(function (c, i) { c.style.left = (LPX + (i % cols) * LMW) + 'px'; c.style.top = (LPY + Math.floor(i / cols) * LMH) + 'px'; }); }
        _resizeDash(); _dashConn(); if (CC.canEdit && DASH.edit) _saveDash();
    }
    /* Dash drag */
    function _dashDragInit(el) {
        el.addEventListener('mousedown', function (e) { if (!DASH.edit || e.button !== 0) return; if (e.target.classList.contains('lc-view')) return; e.preventDefault(); e.stopPropagation(); DASH.drag = { on: true, el: el, sx: e.clientX, sy: e.clientY, ox: parseInt(el.style.left) || 0, oy: parseInt(el.style.top) || 0 }; el.classList.add('dragging'); });
        el.addEventListener('touchstart', function (e) { if (!DASH.edit) return; e.preventDefault(); var t = e.touches[0]; DASH.drag = { on: true, el: el, sx: t.clientX, sy: t.clientY, ox: parseInt(el.style.left) || 0, oy: parseInt(el.style.top) || 0 }; el.classList.add('dragging'); }, { passive: false });
    }
    document.addEventListener('mousemove', function (e) { if (DASH.drag.on) _dMove(e.clientX, e.clientY); if (M2.drag.on) _m2Move(e.clientX, e.clientY); });
    document.addEventListener('mouseup', function () { if (DASH.drag.on) { DASH.drag.el.classList.remove('dragging'); DASH.drag.on = false; if (CC.canEdit && DASH.edit) _saveDash(); } if (M2.drag.on) { M2.drag.el.classList.remove('drag-on'); M2.drag.on = false; if (CC.canEdit && M2.edit) _saveStn(CC.selLine); } });
    document.addEventListener('touchmove', function (e) { if (DASH.drag.on) { e.preventDefault(); _dMove(e.touches[0].clientX, e.touches[0].clientY); } if (M2.drag.on) { e.preventDefault(); _m2Move(e.touches[0].clientX, e.touches[0].clientY); } }, { passive: false });
    document.addEventListener('touchend', function () { if (DASH.drag.on) { DASH.drag.el.classList.remove('dragging'); DASH.drag.on = false; if (CC.canEdit && DASH.edit) _saveDash(); } if (M2.drag.on) { M2.drag.el.classList.remove('drag-on'); M2.drag.on = false; if (CC.canEdit && M2.edit) _saveStn(CC.selLine); } });
    function _dMove(cx, cy) { if (!DASH.drag.on) return; var dx = (cx - DASH.drag.sx) / DASH.zoom, dy = (cy - DASH.drag.sy) / DASH.zoom; DASH.drag.el.style.left = Math.max(0, DASH.drag.ox + dx) + 'px'; DASH.drag.el.style.top = Math.max(0, DASH.drag.oy + dy) + 'px'; _resizeDash(); _dashConn(); }
    function _resizeDash() {
        var cards = document.querySelectorAll('#dashCanvas .lc'); if (!cards.length) return;
        var mx = 0, my = 0; cards.forEach(function (c) { mx = Math.max(mx, (parseInt(c.style.left) || 0) + LW + 40); my = Math.max(my, (parseInt(c.style.top) || 0) + LH + 40); });
        var c = $('dashCanvas'); if (c) { c.style.minWidth = Math.max(900, mx) + 'px'; c.style.minHeight = Math.max(400, my) + 'px'; }
        var svg = $('dashSvg'); if (svg && c) { svg.setAttribute('width', c.scrollWidth); svg.setAttribute('height', c.scrollHeight); }
    }
    function _dashConn() {
        var svg = $('dashSvg'); if (!svg || !DASH.conn) return;
        Array.from(svg.children).forEach(function (ch) { if (ch.tagName.toLowerCase() !== 'defs') svg.removeChild(ch); });
        var c = $('dashCanvas'); if (c) { svg.setAttribute('width', c.scrollWidth); svg.setAttribute('height', c.scrollHeight); svg.setAttribute('viewBox', '0 0 ' + c.scrollWidth + ' ' + c.scrollHeight); }
        var cards = Array.from(document.querySelectorAll('#dashCanvas .lc')); if (cards.length < 2) return;
        for (var i = 0; i < cards.length - 1; i++) {
            var a = cards[i], b = cards[i + 1];
            var p1 = { x: (parseInt(a.style.left) || 0) + LW, y: (parseInt(a.style.top) || 0) + LH / 2 };
            var p2 = { x: (parseInt(b.style.left) || 0), y: (parseInt(b.style.top) || 0) + LH / 2 };
            var stA = a.className.includes('st-critical') || a.className.includes('st-overdue') ? 'critical' : a.className.includes('st-warning') ? 'warning' : 'good';
            var stB = b.className.includes('st-critical') || b.className.includes('st-overdue') ? 'critical' : b.className.includes('st-warning') ? 'warning' : 'good';
            var wst = stA === 'critical' || stB === 'critical' ? 'critical' : stA === 'warning' || stB === 'warning' ? 'warning' : 'good';
            var clr = SC[wst], mid = wst === 'critical' ? 'dR' : wst === 'warning' ? 'dW' : 'dG';
            var bez = _bezier(p1, p2);
            var path = _svgEl('path'); path.setAttribute('d', bez); path.setAttribute('stroke', clr); path.setAttribute('stroke-width', '2'); path.setAttribute('stroke-opacity', '.55'); path.setAttribute('fill', 'none'); path.setAttribute('stroke-linecap', 'round'); path.setAttribute('marker-end', 'url(#' + mid + ')'); svg.appendChild(path);
            var dot = _svgEl('circle'); dot.setAttribute('cx', p1.x); dot.setAttribute('cy', p1.y); dot.setAttribute('r', '4'); dot.setAttribute('fill', clr); dot.setAttribute('fill-opacity', '.7'); svg.appendChild(dot);
        }
    }
    /* Dash zoom */
    function dZoomIn() { DASH.zoom = Math.min(2.5, +(DASH.zoom + .15).toFixed(2)); _applyDZ(); }
    function dZoomOut() { DASH.zoom = Math.max(.3, +(DASH.zoom - .15).toFixed(2)); _applyDZ(); }
    function _applyDZ() { var c = $('dashCanvas'); if (c) { c.style.transform = 'scale(' + DASH.zoom + ')'; c.style.transformOrigin = '0 0'; } var l = $('dZoomLbl'); if (l) l.textContent = Math.round(DASH.zoom * 100) + '%'; }
    /* ════ STATION CANVAS MODAL ════════════════════════ */
    function m2Open(ln) {
        CC.selLine = ln; var items = CC.items.filter(function (i) { return i.line === ln; }), st = _lineSt(items);
        var hdr = $('m2Hdr'); if (hdr) hdr.classList.toggle('alert', st === 'critical' || st === 'overdue');
        var ico = $('m2Ico'); if (ico) ico.className = 'm2-ico s' + st.charAt(0);
        $('m2Name').textContent = ln; $('m2Sub').textContent = items.length + ' Contactors · ' + Object.keys(_grp(items, 'station')).length + ' Stations';
        $('m2Foot').innerHTML = '<i class="bi bi-diagram-3"></i> ' + _e(ln);
        _m2Kpi(items); M2.zoom = 1; _applyM2Z(); _renderM2(ln, items);
        $('m2Bg').classList.add('active'); document.body.style.overflow = 'hidden'; _saveState();
    }
    function m2Close() { CC.selLine = null; if (M2.edit) m2ToggleEdit(); $('m2Bg').classList.remove('active'); document.body.style.overflow = ''; _saveState(); }
    function _m2Kpi(items) { $('m2KT').textContent = items.length; $('m2KG').textContent = items.filter(function (i) { return i.status === 'good'; }).length; $('m2KW').textContent = items.filter(function (i) { return i.status === 'warning'; }).length; $('m2KC').textContent = items.filter(function (i) { return i.status === 'critical' || i.status === 'overdue'; }).length; }
    $('m2Bg').addEventListener('click', function (e) { if (e.target === this) m2Close(); });
    function _renderM2(ln, items) {
        var canvas = $('m2Canvas'); if (!canvas) return;
        Array.from(canvas.querySelectorAll('.su')).forEach(function (el) { el.remove(); });
        var byStn = _grp(items, 'station'), stns = Object.keys(byStn).sort();
        var pm = _lmap('station', ln);
        stns.forEach(function (stn, i) {
            var si = byStn[stn]; var p = pm[stn] || { x: UPX + i * UW, y: UPY };
            var tmp = document.createElement('div'); tmp.innerHTML = _buildSu(stn, si, i, p.x, p.y);
            var unit = tmp.firstChild; unit.style.animationDelay = (i * .07) + 's'; canvas.appendChild(unit);
            _m2DragInit(unit); unit.addEventListener('click', function (e) { if (M2.edit) return; e.stopPropagation(); m3Open(ln, stn); });
        });
        _resizeM2(); _m2Conn(); _setCp(pm && Object.keys(pm).length ? 'custom' : 'ih');
    }
    function _buildSu(stn, items, idx, x, y) {
        var st = _lineSt(items), dots = items.slice(0, 18).map(function (i) { return '<div class="su-dot2 ' + i.status + '"></div>'; }).join('');
        var loc = items[0] || {};
        return '<div class="su st-' + st + ' entering" style="left:' + x + 'px;top:' + y + 'px;" data-stn="' + _e(stn) + '" title="' + _e(stn) + '">'
            + '<div class="su-box"><div class="su-hdr"><div class="su-dot"></div><div class="su-lbl">' + _e(stn) + '</div></div>'
            + '<div class="su-rail"></div><div class="su-dots">' + dots + '</div>'
            + '<div class="su-btm"><span class="su-cnt">' + items.length + ' CTK</span><span class="su-fl">' + _e(loc.floor || '') + '</span></div></div>'
            + '<div class="su-stat"><span class="su-sdot"></span><span>' + SL[st] + '</span></div>'
            + '<div class="su-name">' + _e(stn) + '</div></div>';
    }
    /* M2 presets */
    function _pH(n) { var p = []; for (var i = 0; i < n; i++)p.push({ x: UPX + i * UW, y: UPY }); return p; }
    function _pV(n) { var p = []; for (var i = 0; i < n; i++)p.push({ x: UPX, y: UPY + i * UH }); return p; }
    function _pL(n) { var h = Math.ceil(n / 2), p = []; for (var i = 0; i < n; i++) { if (i < h) p.push({ x: UPX + i * UW, y: UPY }); else p.push({ x: UPX + (h - 1) * UW, y: UPY + (i - h + 1) * UH }); } return p; }
    function _pU(n) { if (n < 4) return _pH(n); var sL = Math.max(2, Math.floor(n / 3)), sB = n - 2 * sL; if (sB < 1) { sL = Math.floor(n / 2); sB = n - 2 * sL; } if (sB < 1) sB = 1; var p = []; for (var i = 0; i < n; i++) { if (i < sL) p.push({ x: UPX, y: UPY + i * UH }); else if (i < sL + sB) p.push({ x: UPX + (i - sL + 1) * UW, y: UPY + (sL - 1) * UH }); else p.push({ x: UPX + (sB + 1) * UW, y: UPY + (n - 1 - i) * UH }); } return p; }
    function m2Preset(t) {
        if (!CC.canEdit) { _toast('Only Admin/Engineer can edit', 'err'); return; }
        var units = Array.from(document.querySelectorAll('#m2Canvas .su')), n = units.length; if (!n) return;
        var pos; if (t === 'ih') pos = _pH(n); else if (t === 'iv') pos = _pV(n); else if (t === 'l' && n >= 3) pos = _pL(n); else if (t === 'u' && n >= 4) pos = _pU(n); else { pos = _pH(n); t = 'ih'; }
        units.forEach(function (el, i) { if (pos[i]) { el.style.left = pos[i].x + 'px'; el.style.top = pos[i].y + 'px'; } });
        _resizeM2(); _m2Conn(); _saveStn(CC.selLine); _setCp(t);
    }
    function _setCp(t) { document.querySelectorAll('.tb-btn[data-cp]').forEach(function (b) { b.classList.toggle('on', b.dataset.cp === t); }); }
    function m2Rot90() {
        if (!CC.canEdit) return;
        var units = Array.from(document.querySelectorAll('#m2Canvas .su')); if (!units.length) return;
        var pos = units.map(function (el) { return { x: parseInt(el.style.left) || 0, y: parseInt(el.style.top) || 0 }; });
        var maxY = Math.max.apply(null, pos.map(function (p) { return p.y; }));
        units.forEach(function (el, i) { var p = pos[i]; var nx = maxY - p.y + UPX, ny = p.x; if (M2.snap > 0) { nx = Math.round(nx / M2.snap) * M2.snap; ny = Math.round(ny / M2.snap) * M2.snap; } el.style.left = Math.max(0, nx) + 'px'; el.style.top = Math.max(0, ny) + 'px'; });
        _resizeM2(); _m2Conn(); _saveStn(CC.selLine); _setCp('custom');
    }
    function _resizeM2() {
        var units = document.querySelectorAll('#m2Canvas .su'); if (!units.length) return;
        var mx = 0, my = 0; units.forEach(function (el) { mx = Math.max(mx, (parseInt(el.style.left) || 0) + UW); my = Math.max(my, (parseInt(el.style.top) || 0) + UH); });
        var c = $('m2Canvas'); if (c) { c.style.minWidth = (mx + UPX) + 'px'; c.style.minHeight = (my + UPY) + 'px'; }
        var svg = $('m2Svg'); if (svg && c) { svg.setAttribute('width', c.scrollWidth); svg.setAttribute('height', c.scrollHeight); }
    }
    function m2ToggleEdit() {
        if (!CC.canEdit) { _toast('Only Admin/Engineer can edit', 'err'); return; }
        M2.edit = !M2.edit; var c = $('m2Canvas'), tb = $('m2Tb'), hint = $('m2Hint'), btn = $('m2EditBtn'), lbl = $('m2EditLbl');
        if (M2.edit) { c && c.classList.add('edit-mode'); tb && tb.classList.add('edit'); hint && hint.classList.add('on'); btn && btn.classList.add('on'); lbl && (lbl.textContent = 'Editing…'); }
        else { c && c.classList.remove('edit-mode'); tb && tb.classList.remove('edit'); hint && hint.classList.remove('on'); btn && btn.classList.remove('on'); lbl && (lbl.textContent = 'Edit'); _saveStn(CC.selLine); }
    }
    function m2ToggleConn() { M2.conn = !M2.conn; var b = $('m2ConnBtn'); if (b) b.classList.toggle('on', M2.conn); var svg = $('m2Svg'); if (svg) svg.style.display = M2.conn ? '' : 'none'; if (M2.conn) _m2Conn(); }
    function m2ToggleSnap() { M2.snap = M2.snap > 0 ? 0 : 20; var b = $('m2SnapBtn'); if (b) b.classList.toggle('on', M2.snap > 0); var h = $('m2SnapHint'); if (h) h.textContent = M2.snap > 0 ? 'Snap 20px active' : 'Snap off'; }
    function m2Reset() { if (!CC.canEdit) return; m2Preset('ih'); }
    function _m2DragInit(el) {
        el.addEventListener('mousedown', function (e) { if (!M2.edit || e.button !== 0) return; e.preventDefault(); e.stopPropagation(); M2.drag = { on: true, el: el, sx: e.clientX, sy: e.clientY, ox: parseInt(el.style.left) || 0, oy: parseInt(el.style.top) || 0 }; el.classList.add('drag-on'); });
        el.addEventListener('touchstart', function (e) { if (!M2.edit) return; e.preventDefault(); var t = e.touches[0]; M2.drag = { on: true, el: el, sx: t.clientX, sy: t.clientY, ox: parseInt(el.style.left) || 0, oy: parseInt(el.style.top) || 0 }; el.classList.add('drag-on'); }, { passive: false });
    }
    function _m2Move(cx, cy) { if (!M2.drag.on) return; var dx = (cx - M2.drag.sx) / M2.zoom, dy = (cy - M2.drag.sy) / M2.zoom, nx = Math.max(0, M2.drag.ox + dx), ny = Math.max(0, M2.drag.oy + dy); if (M2.snap > 0) { nx = Math.round(nx / M2.snap) * M2.snap; ny = Math.round(ny / M2.snap) * M2.snap; } M2.drag.el.style.left = nx + 'px'; M2.drag.el.style.top = ny + 'px'; _resizeM2(); _m2Conn(); _setCp('custom'); }
    function m2ZIn() { M2.zoom = Math.min(3, +(M2.zoom + .15).toFixed(2)); _applyM2Z(); }
    function m2ZOut() { M2.zoom = Math.max(.25, +(M2.zoom - .15).toFixed(2)); _applyM2Z(); }
    function m2ZReset() { M2.zoom = 1; _applyM2Z(); }
    function _applyM2Z() { var c = $('m2Canvas'); if (c) { c.style.transform = 'scale(' + M2.zoom + ')'; c.style.transformOrigin = '0 0'; } var l = $('m2ZLbl'); if (l) l.textContent = Math.round(M2.zoom * 100) + '%'; }
    function _m2Conn() {
        if (!M2.conn) return; var svg = $('m2Svg'); if (!svg) return;
        Array.from(svg.children).forEach(function (ch) { if (ch.tagName.toLowerCase() !== 'defs') svg.removeChild(ch); });
        var c = $('m2Canvas'); if (c) { svg.setAttribute('width', c.scrollWidth); svg.setAttribute('height', c.scrollHeight); svg.setAttribute('viewBox', '0 0 ' + c.scrollWidth + ' ' + c.scrollHeight); }
        var units = Array.from(document.querySelectorAll('#m2Canvas .su')); if (units.length < 2) return;
        for (var i = 0; i < units.length - 1; i++) {
            var a = units[i], b = units[i + 1];
            var p1 = { x: (parseInt(a.style.left) || 0) + 57, y: (parseInt(a.style.top) || 0) + 70 };
            var p2 = { x: (parseInt(b.style.left) || 0) + 57, y: (parseInt(b.style.top) || 0) + 70 };
            var stA = a.className.includes('st-critical') || a.className.includes('st-overdue') ? 'critical' : a.className.includes('st-warning') ? 'warning' : 'good';
            var stB = b.className.includes('st-critical') || b.className.includes('st-overdue') ? 'critical' : b.className.includes('st-warning') ? 'warning' : 'good';
            var wst = stA === 'critical' || stB === 'critical' ? 'critical' : stA === 'warning' || stB === 'warning' ? 'warning' : 'good';
            var clr = SC[wst], mid = wst === 'critical' ? 'sR' : wst === 'warning' ? 'sW' : 'sG';
            var bez = _bezier(p1, p2);
            if (wst !== 'good') { var g = _svgEl('path'); g.setAttribute('d', bez); g.setAttribute('stroke', clr); g.setAttribute('stroke-width', '7'); g.setAttribute('stroke-opacity', '.1'); g.setAttribute('fill', 'none'); svg.appendChild(g); }
            var path = _svgEl('path'); path.setAttribute('d', bez); path.setAttribute('stroke', clr); path.setAttribute('stroke-width', wst !== 'good' ? '2.5' : '2'); path.setAttribute('stroke-opacity', wst === 'critical' ? '.85' : '.55'); path.setAttribute('fill', 'none'); path.setAttribute('stroke-linecap', 'round'); path.setAttribute('marker-end', 'url(#' + mid + ')');
            if (wst !== 'good') { path.setAttribute('stroke-dasharray', '8 4'); var an = _svgEl('animate'); an.setAttribute('attributeName', 'stroke-dashoffset'); an.setAttribute('values', '24;0'); an.setAttribute('dur', '0.8s'); an.setAttribute('repeatCount', 'indefinite'); path.appendChild(an); }
            svg.appendChild(path);
            var dot = _svgEl('circle'); dot.setAttribute('cx', p1.x); dot.setAttribute('cy', p1.y); dot.setAttribute('r', '4'); dot.setAttribute('fill', clr); dot.setAttribute('fill-opacity', '.75'); svg.appendChild(dot);
        }
    }
    /* ════ PANEL CABINET MODAL ═════════════════════════ */
    function m3Open(ln, stn) {
        CC.selStn = stn; var items = CC.items.filter(function (i) { return i.line === ln && i.station === stn; }), loc = items[0] || {};
        var st = _lineSt(items);
        var hdr = $('m3Hdr'); if (hdr) hdr.classList.toggle('alert', st === 'critical' || st === 'overdue');
        $('m3Name').textContent = stn; $('m3Sub').textContent = ln + ' · Floor: ' + (loc.floor || '?') + ' · Plant: ' + (loc.plant || '?');
        $('m3FootStn').textContent = stn; $('m3FootTime').textContent = _now();
        M3.locId = loc.lid || items.map(function (i) { return i.lid; }).find(Boolean) || '';
        _m3Stats(items); _m3Render(items, M3.locId);
        $('m3Bg').classList.add('active'); document.body.style.overflow = 'hidden'; _saveState();
    }
    function m3Close() { CC.selStn = null; M3.edit = false; $('m3Bg').classList.remove('active'); if (!$('m2Bg').classList.contains('active')) document.body.style.overflow = ''; _saveState(); }
    function _m3Stats(items) { $('m3ST').textContent = items.length; $('m3SG').textContent = items.filter(function (i) { return i.status === 'good'; }).length; $('m3SW').textContent = items.filter(function (i) { return i.status === 'warning'; }).length; $('m3SC').textContent = items.filter(function (i) { return i.status === 'critical' || i.status === 'overdue'; }).length; }
    function _m3Render(items, locId) {
        var body = $('m3Body'); if (!body) return;
        var pm = _lmap('panel', locId); var sorted;
        if (Object.keys(pm).length) {
            var imap = {}; items.forEach(function (i) { imap[i.psn] = i; });
            var ordered = Object.keys(pm).sort(function (a, b) { return pm[a].s - pm[b].s; }).map(function (k) { return imap[k]; }).filter(Boolean);
            var unordered = items.filter(function (i) { return !pm.hasOwnProperty(i.psn); });
            sorted = ordered.concat(unordered);
        } else { sorted = items.slice().sort(function (a, b) { var o = { overdue: 0, critical: 1, warning: 2, good: 3 }; return (o[a.status] || 3) - (o[b.status] || 3); }); }
        var perRail = 8, html = '<div class="m3-inner"><div class="m3-inner-lbl">PANEL INTERIOR</div>';
        for (var i = 0; i < sorted.length; i += perRail) { html += '<div class="m3-rail">'; sorted.slice(i, i + perRail).forEach(function (item) { html += _buildCk(item); }); html += '</div>'; }
        html += '</div>';
        if (!sorted.length) html = '<div style="text-align:center;padding:60px;color:rgba(255,255,255,.3)"><i class="bi bi-inbox" style="font-size:40px;display:block;margin-bottom:10px;opacity:.3"></i>No contactors found.</div>';
        body.innerHTML = html; body.dataset.locId = locId;
        /* ── BUG FIX: always attach click handlers ── */
        _initCkClicks();
        if (M3.edit) _initCkDrag();
    }
    /* ALWAYS attach click handlers (the bug fix) */
    function _initCkClicks() {
        document.querySelectorAll('#m3Body .ck').forEach(function (ck) {
            if (ck._click) return; ck._click = true;
            ck.addEventListener('click', function (e) {
                if (M3.edit) return;
                e.stopPropagation();
                var psn = ck.dataset.psn;
                if (!psn) { return; }
                var item = CC.items.find(function (i) { return i.psn === psn; });
                if (!item) { console.warn('PSN not found:', psn); return; }
                m4Open(psn);
            });
        });
    }
    /* Panel edit toggle */
    function m3ToggleEdit() {
        if (!CC.canEdit) { _toast('Only Admin/Engineer can edit', 'err'); return; }
        M3.edit = !M3.edit;
        var body = $('m3Body'); if (body) body.classList.toggle('edit-mode', M3.edit);
        var btn = $('m3EditBtn'), lbl = $('m3EditLbl');
        if (btn) { btn.classList.toggle('on', M3.edit); btn.querySelector('i').className = 'bi ' + (M3.edit ? 'bi-check-lg' : 'bi-pencil-square'); }
        if (lbl) lbl.textContent = M3.edit ? 'Done' : 'Edit Order';
        if (M3.edit) _initCkDrag(); else _savePanel(M3.locId);
    }
    /* Panel drag (reorder) */
    function _initCkDrag() {
        document.querySelectorAll('#m3Body .ck').forEach(function (ck) {
            if (ck._drag) return; ck._drag = true;
            ck.setAttribute('draggable', 'true');
            ck.addEventListener('dragstart', function (e) { if (!M3.edit) return; M3.dragPSN = ck.dataset.psn; ck.classList.add('drag-on'); e.dataTransfer.effectAllowed = 'move'; });
            ck.addEventListener('dragend', function () { ck.classList.remove('drag-on'); document.querySelectorAll('.drag-over').forEach(function (el) { el.classList.remove('drag-over'); }); });
            ck.addEventListener('dragover', function (e) { if (!M3.edit) return; e.preventDefault(); if (ck.dataset.psn !== M3.dragPSN) ck.classList.add('drag-over'); });
            ck.addEventListener('dragleave', function () { ck.classList.remove('drag-over'); });
            ck.addEventListener('drop', function (e) {
                e.preventDefault(); ck.classList.remove('drag-over');
                if (!M3.dragPSN || ck.dataset.psn === M3.dragPSN) return;
                var dragEl = document.querySelector('#m3Body .ck[data-psn="' + M3.dragPSN + '"]'); if (!dragEl) return;
                var par = ck.parentNode; var cks = Array.from(par.querySelectorAll('.ck'));
                var fi = cks.indexOf(dragEl), ti = cks.indexOf(ck);
                if (fi < ti) par.insertBefore(dragEl, ck.nextSibling); else par.insertBefore(dragEl, ck);
                _repackRails(); _savePanel(M3.locId);
            });
        });
    }
    function _repackRails() {
        var body = $('m3Body'); if (!body) return; var inner = body.querySelector('.m3-inner'); if (!inner) return;
        var allCk = Array.from(inner.querySelectorAll('.ck')); var lbl = inner.querySelector('.m3-inner-lbl'); inner.innerHTML = ''; if (lbl) inner.appendChild(lbl);
        var perRail = 8; for (var i = 0; i < allCk.length; i += perRail) { var row = document.createElement('div'); row.className = 'm3-rail'; allCk.slice(i, i + perRail).forEach(function (c) { row.appendChild(c); }); inner.appendChild(row); }
        if (M3.edit) _initCkDrag();
    }
    $('m3Bg').addEventListener('click', function (e) { if (e.target === this) m3Close(); });
    /* Build contactor unit */
    function _buildCk(item) {
        var st = item.status, c = SC[st];
        var pct = item.max > 0 ? Math.min(100, (item.cnt / item.max) * 100) : 0;
        var nm = item.name && item.name.length > 10 ? item.name.slice(0, 10) + '…' : (item.name || item.psn || '?');
        var dupB = item.dup ? '<span class="ck-dup">DUP PSN</span>' : '';
        var pmB = (item.hist && !item.dup) ? '<span class="ck-pm">PM\'d</span>' : '';
        return '<div class="ck st-' + st + '" data-psn="' + _e(item.psn) + '" title="' + _e(item.name) + ' · PSN:' + _e(item.psn) + '">'
            + dupB + pmB
            + '<div class="ck-sw">' + _ctkSVG(st, c, pct) + '</div>'
            + '<div class="ck-prog"><div class="ck-fill" style="width:' + pct.toFixed(1) + '%;background:' + c + '"></div></div>'
            + '<div class="ck-name">' + _e(nm) + '</div>'
            + '<div class="ck-cnt2">' + Number(item.cnt).toLocaleString() + '</div>'
            + '</div>';
    }
    /* Realistic animated SVG contactor */
    function _ctkSVG(st, lc, pct) {
        var pb = (pct / 100 * 74).toFixed(1);
        return '<svg viewBox="0 0 84 172" class="ctk-svg-inner" xmlns="http://www.w3.org/2000/svg">'
            + '<rect x="0" y="0" width="84" height="26" rx="5" class="ci-top"/><rect x="0" y="13" width="84" height="13" class="ci-top"/>'
            + '<rect x="5" y="-1" width="14" height="24" rx="3" class="ci-lug"/><rect x="35" y="-1" width="14" height="24" rx="3" class="ci-lug"/><rect x="63" y="-1" width="14" height="24" rx="3" class="ci-lug"/>'
            + '<circle cx="12" cy="11" r="5" class="ci-sc"/><line x1="7.5" y1="11" x2="16.5" y2="11" class="ci-sl"/>'
            + '<circle cx="42" cy="11" r="5" class="ci-sc"/><line x1="37.5" y1="11" x2="46.5" y2="11" class="ci-sl"/>'
            + '<circle cx="70" cy="11" r="5" class="ci-sc"/><line x1="65.5" y1="11" x2="74.5" y2="11" class="ci-sl"/>'
            + '<text x="12" y="23" text-anchor="middle" class="ci-pl">L1</text><text x="42" y="23" text-anchor="middle" class="ci-pl">L2</text><text x="70" y="23" text-anchor="middle" class="ci-pl">L3</text>'
            + '<rect x="0" y="24" width="84" height="130" rx="5" class="ci-body"/>'
            + '<rect x="1" y="28" width="4" height="120" rx="2" class="ci-gr"/><rect x="79" y="28" width="4" height="120" rx="2" class="ci-gr"/>'
            + '<rect x="70" y="32" width="12" height="52" rx="3" class="ci-ax"/><text x="76" y="44" text-anchor="middle" class="ci-al" transform="rotate(90,76,44)">AUX</text>'
            + '<rect x="5" y="30" width="63" height="62" rx="4" class="ci-cw"/><rect x="7" y="32" width="59" height="58" rx="3" class="ci-cw" opacity=".65"/>'
            + '<rect x="30" y="34" width="3" height="52" rx="1" class="ci-cw" opacity=".4"/><rect x="50" y="34" width="3" height="52" rx="1" class="ci-cw" opacity=".4"/>'
            + '<rect x="8" y="37" width="18" height="8" rx="2" class="ci-fc"/><rect x="34" y="37" width="13" height="8" rx="2" class="ci-fc"/><rect x="54" y="37" width="13" height="8" rx="2" class="ci-fc"/>'
            + '<rect x="14" y="45" width="4" height="14" rx="1.5" class="ci-cw" opacity=".4"/><rect x="38" y="45" width="4" height="14" rx="1.5" class="ci-cw" opacity=".4"/><rect x="58" y="45" width="4" height="14" rx="1.5" class="ci-cw" opacity=".4"/>'
            + '<g class="ctk-bridges">'
            + '<rect x="7" y="52" width="20" height="5" rx="2.5" class="ci-br"/><rect x="33" y="52" width="15" height="5" rx="2.5" class="ci-br"/><rect x="53" y="52" width="15" height="5" rx="2.5" class="ci-br"/>'
            + '<rect x="7" y="50" width="20" height="2" rx="1" class="ci-bs"/><rect x="33" y="50" width="15" height="2" rx="1" class="ci-bs"/><rect x="53" y="50" width="15" height="2" rx="1" class="ci-bs"/>'
            + '</g>'
            + '<rect x="8" y="62" width="18" height="8" rx="2" class="ci-fc"/><rect x="34" y="62" width="13" height="8" rx="2" class="ci-fc"/><rect x="54" y="62" width="13" height="8" rx="2" class="ci-fc"/>'
            + '<circle cx="36" cy="99" r="8" fill="' + lc + '" class="ck-led"/><circle cx="36" cy="99" r="4" fill="rgba(255,255,255,.35)"/>'
            + '<circle cx="36" cy="99" r="11" fill="none" stroke="' + lc + '" stroke-width="1.5" opacity=".35"/>'
            + '<rect x="5" y="108" width="57" height="16" rx="3" class="ci-pt"/><text x="33.5" y="119" text-anchor="middle" class="ci-ptx">LC1-D · 3P</text>'
            + '<circle cx="68" cy="116" r="4" fill="' + lc + '" opacity=".75"/>'
            + '<rect x="4" y="127" width="76" height="25" rx="4" class="ci-co"/><rect x="8" y="131" width="68" height="16" rx="3" class="ci-cw"/>'
            + '<line x1="12" y1="136" x2="76" y2="136" class="ci-cw2"/><line x1="12" y1="140" x2="76" y2="140" class="ci-cw2"/><line x1="12" y1="144" x2="76" y2="144" class="ci-cw2"/>'
            + '<circle cx="14" cy="148" r="4.5" class="ci-ax"/><circle cx="70" cy="148" r="4.5" class="ci-ax"/>'
            + '<text x="14" y="151" text-anchor="middle" class="ci-cl">A1</text><text x="70" y="151" text-anchor="middle" class="ci-cl">A2</text>'
            + '<rect x="0" y="152" width="84" height="24" rx="5" class="ci-top"/><rect x="0" y="152" width="84" height="12" class="ci-top"/>'
            + '<rect x="5" y="150" width="14" height="24" rx="3" class="ci-lug"/><rect x="35" y="150" width="14" height="24" rx="3" class="ci-lug"/><rect x="63" y="150" width="14" height="24" rx="3" class="ci-lug"/>'
            + '<circle cx="12" cy="161" r="5" class="ci-sc"/><line x1="7.5" y1="161" x2="16.5" y2="161" class="ci-sl"/>'
            + '<circle cx="42" cy="161" r="5" class="ci-sc"/><line x1="37.5" y1="161" x2="46.5" y2="161" class="ci-sl"/>'
            + '<circle cx="70" cy="161" r="5" class="ci-sc"/><line x1="65.5" y1="161" x2="74.5" y2="161" class="ci-sl"/>'
            + '<text x="12" y="152" text-anchor="middle" class="ci-pl">T1</text><text x="42" y="152" text-anchor="middle" class="ci-pl">T2</text><text x="70" y="152" text-anchor="middle" class="ci-pl">T3</text>'
            + '<rect x="5" y="168" width="74" height="4" rx="2" class="ci-pk"/>'
            + '<rect x="5" y="168" width="' + pb + '" height="4" rx="2" fill="' + lc + '" opacity=".85"/>'
            + '</svg>';
    }
    /* ════ DETAIL POPUP ════════════════════════════════ */
    function m4Open(psn) {
        var item = CC.items.find(function (i) { return i.psn === psn; });
        if (!item) { _toast('Contactor data not found', 'err'); return; }
        CC.selPSN = psn; var st = item.status, c = SC[st];
        var ico = $('m4Ico'); if (ico) ico.className = 'm4-ico s' + st.charAt(0);
        $('m4Name').textContent = item.name || item.psn;
        var badge = $('m4Badge'); if (badge) { badge.className = 'm4-badge s' + st.charAt(0); badge.textContent = SL[st]; }
        /* Alert */
        var alert = $('m4Alert');
        if (alert) alert.innerHTML = item.dup
            ? '<div class="m4-alert"><i class="bi bi-exclamation-triangle-fill"></i> DUPLICATE PSN — assigned to multiple locations. Data integrity issue!</div>'
            : (item.hist ? '<div class="m4-alert" style="background:rgba(100,116,139,.1);border-color:rgba(100,116,139,.3);color:rgba(255,255,255,.6)"><i class="bi bi-info-circle-fill"></i> This PSN appears in PM history (previously maintained).</div>' : '');
        /* Speedometer gauge */
        var pct = item.max > 0 ? Math.min(100, (item.cnt / item.max) * 100) : 0;
        $('m4Gauge').innerHTML = _speedometer(pct, item.cnt, item.max, st, c);
        $('m4GaugeSub').textContent = Number(item.cnt).toLocaleString() + ' / ' + Number(item.max).toLocaleString() + ' operations';
        /* Detail table */
        $('m4Tbl').innerHTML =
            _dr('PSN', '<span class="cc-mono">' + _e(item.psn) + '</span>')
            + _dr('Type / Ref', _e(item.tid) + (item.ref ? ' / <span style="color:var(--accent)">' + _e(item.ref) + '</span>' : ''))
            + _dr('Spec', _e(item.spec) || '—')
            + _dr('Group', _e(item.grp) || '—')
            + _dr('Counter', '<span style="color:' + c + ';font-weight:700">' + Number(item.cnt).toLocaleString() + ' / ' + Number(item.max).toLocaleString() + '</span>')
            + _dr('Usage', '<span style="color:' + c + ';font-weight:700">' + pct.toFixed(1) + '%</span>')
            + _dr('Line · Station', _e(item.line) + ' · ' + _e(item.station))
            + _dr('Floor · Plant', _e(item.floor) + (item.plant ? ' · ' + _e(item.plant) : ''))
            + _dr('PLC Address', '<span class="cc-mono">' + (_e(item.addr) || '—') + '</span>')
            + _dr('PLC Status', _e(item.plcS) || '—')
            + _dr('Install Date', _e(item.inst) || '—')
            + _dr('Last PM', _e(item.lpm) + (item.lpmBy ? ' by <strong>' + _e(item.lpmBy) + '</strong>' : ''));
        $('m4PMBody').innerHTML = '<div class="m4-pme"><i class="bi bi-hourglass" style="display:block;font-size:24px;margin-bottom:8px;opacity:.3"></i>Loading...</div>';
        $('m4Bg').classList.add('active'); document.body.style.overflow = 'hidden';
        /* Load PM history */
        _loadPMH(item.lid, item.psn);
    }
    function m4Close() { CC.selPSN = null; $('m4Bg').classList.remove('active'); if (!$('m2Bg').classList.contains('active') && !$('m3Bg').classList.contains('active')) document.body.style.overflow = ''; }
    function _loadPMH(lid, psn) {
        if (typeof PageMethods !== 'undefined' && PageMethods.GetPMHistory) { PageMethods.GetPMHistory(lid, psn, _renderPMH, function () { _renderPMH('[]'); }); }
        else { fetch(window.location.pathname + '/GetPMHistory', { method: 'POST', headers: { 'Content-Type': 'application/json; charset=utf-8' }, body: JSON.stringify({ locationId: lid, psn: psn }) }).then(function (r) { return r.json(); }).then(function (d) { _renderPMH(d.d || '[]'); }).catch(function () { _renderPMH('[]'); }); }
    }
    function _renderPMH(json) {
        var body = $('m4PMBody'); if (!body) return;
        var hist; try { hist = JSON.parse(json || '[]'); } catch (e) { hist = []; }
        if (!hist.length) { body.innerHTML = '<div class="m4-pme"><i class="bi bi-inbox" style="display:block;font-size:24px;margin-bottom:8px;opacity:.3"></i>No PM history found.</div>'; return; }
        var html = '<table class="m4-pmtbl"><thead><tr><th>#</th><th>PM Date</th><th>PM By</th><th>Counter at PM</th><th>Ref</th></tr></thead><tbody>';
        hist.forEach(function (h, i) { html += '<tr><td style="color:rgba(255,255,255,.5);font-size:10px">' + (i + 1) + '</td><td class="cc-mono" style="font-size:11px">' + _e(h.pmDate) + '</td><td style="font-size:11.5px;font-weight:600">' + _e(h.pmBy || '—') + '</td><td class="cc-mono" style="color:var(--accent-2)">' + Number(h.counted || 0).toLocaleString() + '</td><td style="font-size:11px">' + _e(h.ref || h.name || '—') + '</td></tr>'; });
        html += '</tbody></table>'; body.innerHTML = html;
    }
    $('m4Bg').addEventListener('click', function (e) { if (e.target === this) m4Close(); });
    /* Speedometer gauge */
    function _speedometer(pct, cnt, max, st, color) {
        var cx = 125, cy = 130, Rbg = 95, Rv = 83, Rt = 93;
        var a0 = -135, aTotal = 270;
        function pt(r, deg) { var rad = (deg - 90) * Math.PI / 180; return [cx + r * Math.cos(rad), cy + r * Math.sin(rad)]; }
        function arc(r, a1, a2, stroke, sw, op) {
            if (a2 <= a1 + .5) return ''; var p1 = pt(r, a1), p2 = pt(r, a2), la = (a2 - a1) > 180 ? 1 : 0;
            return '<path d="M' + p1[0].toFixed(2) + ',' + p1[1].toFixed(2) + ' A' + r + ',' + r + ' 0 ' + la + ',1 ' + p2[0].toFixed(2) + ',' + p2[1].toFixed(2) + '" fill="none" stroke="' + stroke + '" stroke-width="' + sw + '" stroke-linecap="round" opacity="' + (op || 1) + '"/>';
        }
        var a75 = a0 + aTotal * .75, a90 = a0 + aTotal * .9, aEnd = a0 + aTotal, aVal = a0 + aTotal * Math.min(1, pct / 100);
        var S = '<svg viewBox="0 0 250 195" xmlns="http://www.w3.org/2000/svg" style="width:100%;max-height:195px">';
        S += arc(Rbg, a0, a75, '#10b981', 20, .22) + arc(Rbg, a75, a90, '#f59e0b', 20, .22) + arc(Rbg, a90, aEnd, '#ef4444', 20, .22);
        S += arc(Rv, a0, aVal, color, 15, .95);
        [[0, ''], [25, ''], [50, '50%'], [75, '75%'], [90, '90%'], [100, '100%']].forEach(function (tv) {
            var ta = a0 + aTotal * (tv[0] / 100); var isMaj = tv[0] === 0 || tv[0] === 50 || tv[0] === 75 || tv[0] === 90 || tv[0] === 100;
            var tc = tv[0] >= 90 ? '#ef4444' : tv[0] >= 75 ? '#f59e0b' : '#64748b';
            var p1 = pt(Rt - 20, ta), p2 = pt(Rt - (isMaj ? 2 : 8), ta);
            S += '<line x1="' + p1[0].toFixed(2) + '" y1="' + p1[1].toFixed(2) + '" x2="' + p2[0].toFixed(2) + '" y2="' + p2[1].toFixed(2) + '" stroke="' + tc + '" stroke-width="' + (isMaj ? 2.5 : 1.5) + '"/>';
            if (tv[1]) { var lp = pt(Rt - 30, ta); S += '<text x="' + lp[0].toFixed(2) + '" y="' + lp[1].toFixed(2) + '" text-anchor="middle" dominant-baseline="middle" font-size="9" fill="' + tc + '" font-family="Poppins,sans-serif">' + tv[1] + '</text>'; }
        });
        var nRad = (aVal - 90) * Math.PI / 180;
        var ntip = [cx + 78 * Math.cos(nRad), cy + 78 * Math.sin(nRad)];
        var nb1 = [cx + 9 * Math.cos(nRad + Math.PI / 2), cy + 9 * Math.sin(nRad + Math.PI / 2)];
        var nb2 = [cx + 9 * Math.cos(nRad - Math.PI / 2), cy + 9 * Math.sin(nRad - Math.PI / 2)];
        S += '<polygon points="' + ntip[0].toFixed(2) + ',' + ntip[1].toFixed(2) + ' ' + nb1[0].toFixed(2) + ',' + nb1[1].toFixed(2) + ' ' + nb2[0].toFixed(2) + ',' + nb2[1].toFixed(2) + '" fill="white" stroke="rgba(0,0,0,.2)" stroke-width=".5" opacity=".92"/>';
        S += '<circle cx="' + cx + '" cy="' + cy + '" r="12" fill="' + color + '" stroke="rgba(255,255,255,.8)" stroke-width="2.5"/>';
        S += '<circle cx="' + cx + '" cy="' + cy + '" r="5" fill="rgba(255,255,255,.35)"/>';
        var p75 = pt(Rbg, a75), p90 = pt(Rbg, a90);
        S += '<circle cx="' + p75[0].toFixed(2) + '" cy="' + p75[1].toFixed(2) + '" r="3.5" fill="#f59e0b" opacity=".9"/>';
        S += '<circle cx="' + p90[0].toFixed(2) + '" cy="' + p90[1].toFixed(2) + '" r="3.5" fill="#ef4444" opacity=".9"/>';
        S += '<text x="' + cx + '" y="' + (cy + 24) + '" text-anchor="middle" font-size="32" font-weight="800" font-family="Poppins,sans-serif" fill="' + color + '">' + pct.toFixed(1) + '%</text>';
        S += '<text x="' + cx + '" y="' + (cy + 45) + '" text-anchor="middle" font-size="11" font-family="Poppins,sans-serif" fill="rgba(255,255,255,.55)">' + Number(cnt).toLocaleString() + ' / ' + Number(max).toLocaleString() + '</text>';
        var sl = { good: '● GOOD', warning: '⚠ WARNING', critical: '✕ CRITICAL', overdue: '!! OVERDUE' };
        S += '<text x="' + cx + '" y="' + (cy + 62) + '" text-anchor="middle" font-size="10" font-weight="700" font-family="Poppins,sans-serif" fill="' + color + '">' + sl[st] + '</text>';
        S += '</svg>'; return S;
    }
    /* ── KEY EVENTS ──────────────────── */
    document.addEventListener('keydown', function (e) {
        if (e.key === 'Escape') {
            if ($('m4Bg').classList.contains('active')) m4Close();
            else if ($('m3Bg').classList.contains('active')) m3Close();
            else if ($('m2Bg').classList.contains('active')) m2Close();
        }
    });
    /* ── STATE ───────────────────────── */
    function _saveState() { try { localStorage.setItem('cc3_state', JSON.stringify({ line: CC.selLine, stn: CC.selStn })); } catch (e) { } }
    function _restoreState() { try { var s = JSON.parse(localStorage.getItem('cc3_state') || '{}'); if (s.line && CC.items.some(function (i) { return i.line === s.line; })) { m2Open(s.line); if (s.stn && CC.items.some(function (i) { return i.line === s.line && i.station === s.stn; })) m3Open(s.line, s.stn); } } catch (e) { } }
    /* ── BOOT ────────────────────────── */
    init();
</script>
</body>
</html>