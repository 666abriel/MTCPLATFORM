<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="DoorLockVisual.aspx.vb"
    Inherits="WebCRUD.DoorLockVisual" ClientIDMode="Static" EnableEventValidation="false" %>
<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
<title>Door Lock Visual Monitor</title>
<script>(function () { var t = localStorage.getItem('mfg-theme') || 'light', h = document.documentElement; h.setAttribute('data-theme', t); h.style.background = t === 'dark' ? '#0a0f1e' : '#f0f4f8'; h.style.colorScheme = t === 'dark' ? 'dark' : 'light'; })();</script>
<link href="../../Assets/css/bootstrap.min.css" rel="stylesheet"/>
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons/font/bootstrap-icons.css"/>
<link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@300;400;500;600;700&family=Syne:wght@700;800&family=JetBrains+Mono:wght@400;500&display=swap" rel="stylesheet"/>
<link href="https://fonts.googleapis.com/css2?family=Poppins:ital,wght@0,100;0,200;0,300;0,400;0,500;0,600;0,700;0,800;0,900;1,100;1,200;1,300;1,400;1,500;1,600;1,700;1,800;1,900&family=Roboto:ital,wght@0,100..900;1,100..900&display=swap" rel="stylesheet">
<link rel="stylesheet" href="../../Assets/css/mfg-theme.css"/>
<style>
/*══════════════════════════════════════════════════════════
  DLV v5 · Dashboard + Modal Detail + Hover Card + Zoom
══════════════════════════════════════════════════════════*/
*,*::before,*::after{box-sizing:border-box}
html,body{transition:background .25s,color .25s!important;font-family:var(--font)}
.hw{padding:12px 14px 24px}.sec{margin-bottom:12px}
.dlv-theme-btn{display:inline-flex;align-items:center;justify-content:center;width:32px;height:32px;background:var(--bg-surface2);border:1px solid var(--border);border-radius:var(--r-sm);cursor:pointer;color:var(--tx-sec);font-size:14px;transition:all .2s}
.dlv-theme-btn:hover{background:var(--accent);color:#0f172a;border-color:var(--accent);transform:rotate(22deg)}
[data-theme="dark"] .dlv-theme-btn{color:#f59e0b}[data-theme="dark"] .dlv-theme-btn:hover{background:#f59e0b;border-color:#f59e0b;color:#0f172a}
.dlv-refresh-chip{display:inline-flex;align-items:center;gap:5px;font-size:11.5px;color:var(--tx-muted);background:var(--bg-surface2);border:1px solid var(--border);padding:3px 10px;border-radius:100px}
.dlv-refresh-chip i{color:var(--accent)}.dlv-refresh-chip.polling i{animation:zSpin .6s linear infinite}
@keyframes zSpin{to{transform:rotate(360deg)}}

/*── STAT STRIP ───────────────────────────────────────────*/
.dlv-stat-strip{background:var(--bg-dark-hdr);border-radius:var(--r-lg);padding:14px 20px;border:1px solid rgba(0,212,170,.15);display:flex;align-items:center;justify-content:space-between;gap:16px;flex-wrap:wrap;position:relative;overflow:hidden}
.dlv-stat-strip::before{content:'';position:absolute;inset:0;pointer-events:none;background:radial-gradient(ellipse 60% 100% at 90% 50%,rgba(0,212,170,.06) 0%,transparent 70%)}
.dlv-strip-left{display:flex;flex-direction:column;gap:2px;position:relative;z-index:1}
.dlv-strip-tag{font-size:9px;font-weight:700;letter-spacing:2.5px;text-transform:uppercase;color:var(--accent);font-family:var(--font-mono)}
.dlv-strip-title{font-family:'Poppins',sans-serif;font-size:clamp(16px,2.5vw,22px);font-weight:800;color:#fff;letter-spacing:-.5px;line-height:1}
.dlv-strip-title span{background:linear-gradient(90deg,var(--accent),var(--accent-2));-webkit-background-clip:text;-webkit-text-fill-color:transparent}
.dlv-strip-clock{font-size:10.5px;color:#475569;font-family:var(--font-mono);letter-spacing:.5px;margin-top:2px}
.dlv-live-dot{display:inline-block;width:6px;height:6px;border-radius:50%;background:var(--accent);margin-right:4px;animation:zBlink 2s ease-in-out infinite}
.dlv-stats-row{display:flex;gap:8px;flex-wrap:wrap;position:relative;z-index:1}
.dlv-stat-pill{background:rgba(255,255,255,.05);border:1px solid rgba(255,255,255,.09);border-radius:var(--r-md);padding:8px 14px;text-align:center;min-width:76px;backdrop-filter:blur(6px);transition:border-color .2s,box-shadow .2s}
.dlv-stat-v{font-size:20px;font-weight:700;line-height:1;font-family:var(--font-mono)}.dlv-stat-v.c1{color:var(--accent)}.dlv-stat-v.c2{color:var(--accent-2)}
.dlv-stat-l{font-size:8.5px;color:#94a3b8;text-transform:uppercase;letter-spacing:.8px;margin-top:2px}
.dlv-stat-pill.is-clickable{cursor:pointer}.dlv-stat-pill.is-clickable:hover{transform:translateY(-1px);box-shadow:0 4px 14px rgba(239,68,68,.2)}
.dlv-stat-pill.has-open{border-color:rgba(239,68,68,.5)!important;animation:zPulse 2.5s ease-in-out infinite}
.dlv-open-hint{display:none;font-size:7.5px;color:rgba(239,68,68,.75);text-transform:uppercase;letter-spacing:.5px;margin-top:2px}
.dlv-stat-pill.has-open .dlv-open-hint{display:block}
@keyframes zPulse{0%,100%{box-shadow:0 0 0 0 rgba(239,68,68,.3)}50%{box-shadow:0 0 0 5px rgba(239,68,68,0)}}

/*── FILTER BAR ───────────────────────────────────────────*/
.dlv-filter-bar{display:flex;align-items:center;gap:10px;flex-wrap:wrap;background:var(--bg-surface);border:1px solid var(--border);border-radius:var(--r-md);padding:8px 14px}
.dlv-fb-left{display:flex;align-items:center;gap:8px;flex:1;min-width:200px}
.dlv-fb-right{display:flex;align-items:center;gap:8px;flex-shrink:0}
.dlv-filter-btn{display:inline-flex;align-items:center;gap:5px;background:var(--bg-surface2);border:1px solid var(--border);border-radius:var(--r-sm);padding:5px 11px;font-size:11.5px;font-weight:600;color:var(--tx-sec);cursor:pointer;font-family:var(--font);white-space:nowrap;transition:all .15s}
.dlv-filter-btn:hover{background:var(--row-hover);color:var(--tx-pri)}.dlv-filter-btn i{color:var(--accent)}
.dlv-fb-search{display:flex;align-items:center;gap:7px;flex:1;background:var(--bg-surface2);border:1px solid var(--border);border-radius:var(--r-sm);padding:5px 10px;transition:border-color .2s,box-shadow .2s}
.dlv-fb-search:focus-within{border-color:var(--accent);box-shadow:0 0 0 3px rgba(0,212,170,.1)}
.dlv-fb-search i{color:var(--tx-muted);font-size:12px;flex-shrink:0}
.dlv-fb-search input{border:none;outline:none;background:transparent;font-family:var(--font);font-size:12px;color:var(--tx-pri);width:100%}
.dlv-fb-search input::placeholder{color:var(--tx-muted)}
.dlv-fb-sel{background:var(--bg-surface2);border:1px solid var(--border);border-radius:var(--r-sm);padding:5px 28px 5px 10px;font-size:12px;color:var(--tx-pri);font-family:var(--font);cursor:pointer;outline:none;appearance:none;-webkit-appearance:none;background-image:url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='12' height='12' fill='%2364748b' viewBox='0 0 16 16'%3E%3Cpath d='M7.247 11.14 2.451 5.658C1.885 5.013 2.345 4 3.204 4h9.592a1 1 0 0 1 .753 1.659l-4.796 5.48a1 1 0 0 1-1.506 0z'/%3E%3C/svg%3E");background-repeat:no-repeat;background-position:calc(100% - 8px) center;transition:border-color .2s}
.dlv-fb-sel:focus{border-color:var(--accent)}

/*══ DASHBOARD CARDS ══════════════════════════════════════*/
.dlv-cards-grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(280px,1fr));gap:14px}
.dlv-card{background:var(--bg-surface);border:1px solid var(--border);border-radius:var(--r-lg);overflow:hidden;cursor:pointer;transition:transform .18s,box-shadow .18s,border-color .18s;display:flex;flex-direction:column;box-shadow:var(--sh-sm)}
.dlv-card:hover{transform:translateY(-2px);box-shadow:var(--sh-md)}
.dlv-card.has-open{border-left:3px solid var(--danger)!important}
.dlv-card.has-open:hover{box-shadow:0 6px 24px rgba(239,68,68,.12)}
/* card header */
.dlv-ch{display:flex;align-items:center;gap:10px;padding:13px 16px 11px;border-bottom:1px solid var(--border)}
.dlv-ch-icon{width:30px;height:30px;border-radius:7px;display:flex;align-items:center;justify-content:center;font-size:14px;flex-shrink:0;background:rgba(0,212,170,.1);color:var(--accent)}
.dlv-card.has-open .dlv-ch-icon{background:rgba(239,68,68,.1);color:var(--danger)}
.dlv-ch-name{flex:1;font-size:14px;font-weight:800;color:var(--tx-pri);font-family:'Poppins',sans-serif;letter-spacing:-.3px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
.dlv-ch-badge{display:inline-flex;align-items:center;gap:4px;font-size:10px;font-weight:700;padding:3px 9px;border-radius:100px;flex-shrink:0}
.dlv-ch-badge.ok{background:rgba(16,185,129,.12);color:var(--success);border:1px solid rgba(16,185,129,.25)}
.dlv-ch-badge.warn{background:rgba(239,68,68,.12);color:var(--danger);border:1px solid rgba(239,68,68,.3)}
/* card stats */
.dlv-cs{display:flex;border-bottom:1px solid var(--border)}
.dlv-cs-item{flex:1;text-align:center;padding:11px 6px;border-right:1px solid var(--border)}
.dlv-cs-item:last-child{border-right:none}
.dlv-cs-v{font-size:22px;font-weight:700;font-family:var(--font-mono);line-height:1;display:block}
.dlv-cs-l{font-size:8.5px;text-transform:uppercase;letter-spacing:.6px;color:var(--tx-muted);margin-top:3px;display:block;font-weight:600}
/* card tags */
.dlv-ct{flex:1;padding:10px 14px;display:flex;flex-wrap:wrap;gap:5px;align-content:flex-start;min-height:52px}
.dlv-tag{font-size:10.5px;font-weight:600;padding:2px 9px;border-radius:5px;white-space:nowrap;font-family:var(--font-mono);letter-spacing:.2px}
.dlv-tag.ok{background:rgba(0,212,170,.1);color:#0d9488;border:1px solid rgba(0,212,170,.2)}
[data-theme="dark"] .dlv-tag.ok{color:var(--accent)}
.dlv-tag.open{background:rgba(239,68,68,.1);color:var(--danger);border:1px solid rgba(239,68,68,.22)}
.dlv-tag.more{background:var(--bg-surface2);color:var(--tx-muted);border:1px solid var(--border)}
/* card footer */
.dlv-cf{padding:9px 16px;display:flex;align-items:center;justify-content:flex-end;border-top:1px solid var(--border);background:var(--bg-surface2)}
.dlv-cf-btn{display:inline-flex;align-items:center;gap:5px;font-size:11.5px;font-weight:600;color:var(--accent);cursor:pointer;font-family:var(--font);transition:gap .15s}
.dlv-cf-btn:hover{gap:8px}
.dlv-no-cards{grid-column:1/-1;text-align:center;padding:60px 24px;color:var(--tx-muted)}
.dlv-no-cards i{font-size:48px;display:block;margin-bottom:12px;opacity:.25}

/*══ LINE DETAIL MODAL ════════════════════════════════════*/
.dlv-modal-bg{display:none;position:fixed;inset:0;background:rgba(0,0,0,.55);z-index:2000;align-items:center;justify-content:center;backdrop-filter:blur(4px);padding:16px}
.dlv-modal-bg.active{display:flex}
.dlv-line-modal{background:var(--bg-surface);border:1px solid var(--border);border-radius:var(--r-lg);box-shadow:0 24px 80px rgba(0,0,0,.4);width:min(98vw,1260px);height:min(92vh,840px);display:flex;flex-direction:column;overflow:hidden;animation:zModalIn .24s cubic-bezier(0.23,1,0.32,1)}
@keyframes zModalIn{from{transform:translateY(20px) scale(.96);opacity:0}to{transform:none;opacity:1}}
/* Modal header */
.dlv-lm-hdr{background:linear-gradient(135deg,#0d1117,#161b22);padding:12px 18px;display:flex;align-items:center;gap:12px;flex-shrink:0;position:relative;overflow:hidden}
.dlv-lm-hdr::after{content:'';position:absolute;bottom:0;left:-100%;right:-100%;height:2px;background:linear-gradient(90deg,transparent,var(--accent),transparent);animation:zScan 3.5s ease-in-out infinite}
.dlv-lm-hdr.alert::after{background:linear-gradient(90deg,transparent,var(--danger),transparent);animation:zScan 1.8s ease-in-out infinite}
@keyframes zScan{0%{transform:translateX(-100%)}100%{transform:translateX(100%)}}
.dlv-lm-icon{width:38px;height:38px;border-radius:9px;flex-shrink:0;display:flex;align-items:center;justify-content:center;font-size:18px;background:rgba(0,212,170,.1);color:var(--accent);transition:background .4s,color .4s}
.dlv-lm-hdr.alert .dlv-lm-icon{background:rgba(239,68,68,.15);color:var(--danger);animation:zBlink 1.5s ease-in-out infinite}
.dlv-lm-info{flex:1;min-width:0}
.dlv-lm-name{font-family:'Poppins',sans-serif;font-size:18px;font-weight:800;color:#e2e8f0;letter-spacing:-.3px;line-height:1}
.dlv-lm-sub{font-size:10.5px;color:#64748b;margin-top:3px;font-family:var(--font-mono)}
.dlv-lm-kpis{display:flex;gap:12px;flex-shrink:0}
.dlv-lk{text-align:center;min-width:44px}.dlv-lk-v{font-size:18px;font-weight:700;font-family:var(--font-mono);line-height:1;transition:color .4s}.dlv-lk-l{font-size:8px;text-transform:uppercase;letter-spacing:.7px;color:#475569;margin-top:2px}
.dlv-lm-close{display:inline-flex;align-items:center;justify-content:center;width:34px;height:34px;background:rgba(255,255,255,.07);border:1px solid rgba(255,255,255,.12);border-radius:7px;cursor:pointer;color:#94a3b8;font-size:16px;transition:all .15s;flex-shrink:0;line-height:1}
.dlv-lm-close:hover{background:rgba(239,68,68,.2);border-color:rgba(239,68,68,.4);color:#ef4444}

/*── TOOLBAR ──────────────────────────────────────────────*/
.dlv-toolbar{display:flex;align-items:center;gap:5px;flex-wrap:wrap;padding:7px 14px;border-bottom:1px solid rgba(255,255,255,.06);background:rgba(0,0,0,.1);flex-shrink:0}
[data-theme="light"] .dlv-toolbar{background:rgba(0,0,0,.03);border-bottom-color:var(--border)}
.dlv-lt-sep{width:1px;height:16px;background:rgba(255,255,255,.1);margin:0 2px;flex-shrink:0}
[data-theme="light"] .dlv-lt-sep{background:var(--border)}
.dlv-tb-btn{display:inline-flex;align-items:center;gap:4px;background:rgba(255,255,255,.05);border:1px solid rgba(255,255,255,.1);border-radius:5px;padding:4px 10px;font-size:11px;font-weight:600;color:#94a3b8;cursor:pointer;font-family:var(--font);transition:all .15s;white-space:nowrap}
.dlv-tb-btn:hover{background:rgba(255,255,255,.1);color:#e2e8f0}
.dlv-tb-btn.active{background:rgba(0,212,170,.15);border-color:rgba(0,212,170,.35);color:var(--accent)}
.dlv-tb-btn.done{background:rgba(0,212,170,.2)!important;border-color:rgba(0,212,170,.5)!important;color:var(--accent)!important;font-weight:700!important}
[data-theme="light"] .dlv-tb-btn{background:var(--bg-surface2);border-color:var(--border);color:var(--tx-muted)}
[data-theme="light"] .dlv-tb-btn:hover{background:var(--row-hover);color:var(--tx-pri)}
[data-theme="light"] .dlv-tb-btn.active{background:rgba(0,212,170,.08);border-color:var(--accent);color:var(--accent)}
.dlv-tb-mono{font-family:monospace;letter-spacing:.5px}
/* edit-only items */
.dlv-edit-only{display:none!important}
.toolbar-edit .dlv-edit-only{display:inline-flex!important}
.toolbar-edit .dlv-hide-edit{display:none!important}
/* edit hint */
.dlv-edit-hint{display:none;align-items:center;gap:8px;background:rgba(0,212,170,.07);border-bottom:1px solid rgba(0,212,170,.18);padding:5px 14px;font-size:11.5px;color:var(--accent);flex-shrink:0}
.dlv-edit-hint.visible{display:flex}

/*── CANVAS OUTER ─────────────────────────────────────────*/
.dlv-canvas-outer{flex:1;overflow:auto;position:relative;scrollbar-width:thin;scrollbar-color:#334155 transparent}
.dlv-canvas-outer::-webkit-scrollbar{width:7px;height:7px}.dlv-canvas-outer::-webkit-scrollbar-thumb{background:#334155;border-radius:4px}
[data-theme="light"] .dlv-canvas-outer::-webkit-scrollbar-thumb{background:#cbd5e1}
.dlv-canvas{position:relative;min-width:700px;min-height:500px;padding:30px;transform-origin:0 0;
  background-image:radial-gradient(circle,rgba(71,85,105,.28) 1px,transparent 1px);background-size:20px 20px;background-position:10px 10px;transition:min-width .3s,min-height .3s}
[data-theme="light"] .dlv-canvas{background-image:radial-gradient(circle,rgba(148,163,184,.18) 1px,transparent 1px)}
.dlv-canvas.edit-mode{background-image:radial-gradient(circle,rgba(0,212,170,.3) 1.5px,transparent 1.5px)}
[data-theme="light"] .dlv-canvas.edit-mode{background-image:radial-gradient(circle,rgba(0,212,170,.2) 1.5px,transparent 1.5px)}
.dlv-svg{position:absolute;top:0;left:0;pointer-events:none;overflow:visible}

/*── ZOOM BAR ─────────────────────────────────────────────*/
.dlv-zoom-row{display:flex;align-items:center;justify-content:space-between;padding:6px 16px;border-top:1px solid var(--border);background:var(--bg-surface2);flex-shrink:0}
.dlv-zoom-info{font-size:10.5px;color:var(--tx-muted);font-family:var(--font-mono);display:flex;align-items:center;gap:8px}
.dlv-zoom-ctl{display:flex;align-items:center;gap:2px;background:var(--bg-surface);border:1px solid var(--border);border-radius:8px;padding:3px 5px}
.dlv-zoom-btn{width:26px;height:26px;display:flex;align-items:center;justify-content:center;border:none;background:none;cursor:pointer;font-size:14px;color:var(--tx-sec);border-radius:5px;transition:background .12s,color .12s;font-weight:700;line-height:1}
.dlv-zoom-btn:hover{background:var(--row-hover);color:var(--accent)}
.dlv-zoom-lbl{font-size:11px;font-weight:700;color:var(--tx-sec);font-family:monospace;min-width:38px;text-align:center;padding:0 2px}
.dlv-zoom-sep{width:1px;height:16px;background:var(--border);margin:0 2px}

/*══ PANEL UNIT ═══════════════════════════════════════════*/
.dlv-unit{position:absolute;display:flex;flex-direction:column;align-items:center;gap:5px;cursor:pointer;width:84px;user-select:none;-webkit-user-select:none;transition:filter .18s}
.dlv-unit.entering{animation:zUnitIn .38s ease backwards}
@keyframes zUnitIn{from{opacity:0;transform:translateY(16px) scale(.88)}to{opacity:1;transform:none}}
.dlv-unit:hover .dlv-unit-box{transform:scale(1.05)}
.dlv-unit.dragging{cursor:grabbing!important;z-index:200;filter:drop-shadow(0 10px 24px rgba(0,0,0,.55))!important}
.dlv-canvas.edit-mode .dlv-unit:not(.dragging){cursor:grab}
/* BOX */
.dlv-unit-box{position:relative;width:84px;height:118px;transition:transform .18s;overflow:visible}
/* Interior */
.dlv-unit-interior{position:absolute;inset:0;z-index:0;background:linear-gradient(180deg,#1e0606,#330c0c);border:1px solid #7f1d1d;border-radius:8px;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:3px;color:#ef4444;font-size:20px;opacity:0;transition:opacity .28s}
.dlv-unit.is-open .dlv-unit-interior{opacity:1}
.dlv-unit.is-open .dlv-unit-interior>i{animation:zBlink 1s ease-in-out infinite}
.dlv-unit-interior span{font-size:7px;font-weight:700;text-transform:uppercase;letter-spacing:.8px;font-family:var(--font-mono)}
/* Door */
.dlv-door-persp{position:absolute;inset:0;z-index:1;perspective:700px;perspective-origin:0% 50%;overflow:visible}
.dlv-door{position:absolute;inset:0;transform-origin:left center;transform:rotateY(0deg);transition:transform .6s cubic-bezier(0.23,1,0.32,1)}
@keyframes dlvDoorOpen{0%{transform:rotateY(0deg)}10%{transform:rotateY(-6deg)}100%{transform:rotateY(-72deg)}}
@keyframes dlvDoorClose{0%{transform:rotateY(-72deg)}65%{transform:rotateY(8deg)}83%{transform:rotateY(-3deg)}100%{transform:rotateY(0deg)}}
.dlv-unit.door-opening .dlv-door{animation:dlvDoorOpen .78s cubic-bezier(0.23,1,0.32,1) forwards}
.dlv-unit.door-closing .dlv-door{animation:dlvDoorClose .65s cubic-bezier(0.23,1,0.32,1) forwards}
.dlv-unit.is-open .dlv-door{transform:rotateY(-72deg);transition:none}
.dlv-unit.is-closed .dlv-door{transform:rotateY(0deg);transition:none}
.dlv-unit.door-opening .dlv-door,.dlv-unit.door-closing .dlv-door{transform:unset!important}
/* Door face */
.dlv-door-face{position:absolute;inset:0;border-radius:8px;background:linear-gradient(160deg,#3a4557,#1f2937);border:1px solid #4b5563;border-right:3px solid #6b7280;box-shadow:inset -5px 0 10px rgba(0,0,0,.4),3px 3px 10px rgba(0,0,0,.25);overflow:hidden}
[data-theme="light"] .dlv-door-face{background:linear-gradient(160deg,#4e5f72,#374151);border-color:#6b7280;border-right-color:#9ca3af}
.dlv-hinge{position:absolute;left:5px;width:9px;height:15px;background:linear-gradient(180deg,#9ca3af,#6b7280);border-radius:2px;box-shadow:0 1px 3px rgba(0,0,0,.5),inset 0 1px rgba(255,255,255,.15)}
.dlv-hinge.t{top:12px}.dlv-hinge.b{bottom:12px}
.dlv-handle{position:absolute;right:10px;top:50%;transform:translateY(-50%);width:7px;height:30px;background:linear-gradient(180deg,#d1d5db,#9ca3af);border-radius:3px;box-shadow:0 2px 5px rgba(0,0,0,.45)}
.dlv-nameplate{position:absolute;left:20px;right:20px;top:50%;transform:translateY(-50%);height:16px;background:rgba(0,0,0,.25);border-radius:2px;border:1px solid rgba(255,255,255,.07)}
/* Sequence number — bigger, top-right, high contrast */
.dlv-unit-seq{position:absolute;top:5px;right:6px;z-index:2;min-width:20px;height:20px;border-radius:5px;padding:0 4px;background:rgba(0,0,0,.7);border:1.5px solid rgba(255,255,255,.25);display:flex;align-items:center;justify-content:center;font-size:10px;font-weight:900;font-family:monospace;color:#f1f5f9}
/* LED */
.dlv-unit-led{display:flex;align-items:center;gap:4px;font-size:9px;font-weight:700;text-transform:uppercase;letter-spacing:.5px;font-family:var(--font-mono)}
.dlv-led-bulb{width:9px;height:9px;border-radius:50%;flex-shrink:0}
.dlv-unit.is-closed .dlv-led-bulb{background:#10b981;box-shadow:0 0 5px #10b981,0 0 10px rgba(16,185,129,.4)}
.dlv-unit.is-open .dlv-led-bulb{background:#ef4444;box-shadow:0 0 5px #ef4444,0 0 12px rgba(239,68,68,.5);animation:zLedPulse 1s ease-in-out infinite}
@keyframes zLedPulse{0%,100%{box-shadow:0 0 5px #ef4444,0 0 12px rgba(239,68,68,.5)}50%{box-shadow:0 0 2px #ef4444}}
.dlv-unit.is-closed .dlv-unit-led{color:var(--success)}.dlv-unit.is-open .dlv-unit-led{color:var(--danger)}
.dlv-unit-station{font-size:10px;font-weight:600;color:var(--tx-sec);text-align:center;max-width:90px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
.dlv-unit-pid{font-size:9px;font-family:var(--font-mono);color:var(--tx-muted);text-align:center;max-width:90px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap}

/*══ HOVER CARD (panel detail on hover) ═══════════════════*/
.dlv-hover-card{position:fixed;z-index:9999;background:var(--bg-surface);border:1px solid var(--border);border-radius:var(--r-md);box-shadow:0 8px 32px rgba(0,0,0,.28),0 2px 8px rgba(0,0,0,.12);width:240px;pointer-events:none;opacity:0;transform:translateY(6px) scale(.96);transition:opacity .14s ease,transform .14s ease;overflow:hidden}
.dlv-hover-card.active{opacity:1;transform:translateY(0) scale(1)}
/* Colored top bar by status */
.dlv-hc-bar{height:3px;width:100%}
.dlv-hc-bar.open{background:linear-gradient(90deg,#ef4444,#f97316)}
.dlv-hc-bar.closed{background:linear-gradient(90deg,#10b981,#06b6d4)}
.dlv-hc-hdr{display:flex;align-items:center;justify-content:space-between;padding:9px 12px 7px;gap:8px}
.dlv-hc-pid{font-family:var(--font-mono);font-size:12px;font-weight:800;color:var(--tx-pri);overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
.dlv-hc-badge{font-size:9.5px;font-weight:800;padding:2px 8px;border-radius:100px;flex-shrink:0;display:flex;align-items:center;gap:3px;letter-spacing:.3px}
.dlv-hc-badge.open{background:rgba(239,68,68,.12);color:var(--danger);border:1px solid rgba(239,68,68,.25)}
.dlv-hc-badge.closed{background:rgba(16,185,129,.1);color:var(--success);border:1px solid rgba(16,185,129,.25)}
.dlv-hc-body{padding:0 12px 10px}
.dlv-hc-divider{height:1px;background:var(--border);margin-bottom:8px}
.dlv-hc-row{display:flex;justify-content:space-between;align-items:baseline;padding:4px 0;gap:8px}
.dlv-hc-lbl{color:var(--tx-muted);font-size:9.5px;text-transform:uppercase;letter-spacing:.5px;font-weight:700;flex-shrink:0}
.dlv-hc-val{color:var(--tx-pri);font-family:var(--font-mono);font-size:11px;font-weight:600;text-align:right;word-break:break-all;max-width:140px}

/*── OPEN PANELS MODAL ────────────────────────────────────*/
.dlv-omodal-bg{display:none;position:fixed;inset:0;background:rgba(0,0,0,.55);z-index:4000;align-items:center;justify-content:center;backdrop-filter:blur(4px)}
.dlv-omodal-bg.active{display:flex}
.dlv-omodal{background:var(--bg-surface);border:1px solid var(--border);border-radius:var(--r-lg);box-shadow:var(--sh-lg);width:min(93vw,760px);max-height:85vh;display:flex;flex-direction:column;overflow:hidden;animation:zModalIn .22s ease}
.dlv-omodal-hdr{display:flex;align-items:center;justify-content:space-between;padding:14px 20px;border-bottom:1px solid var(--border);background:var(--bg-surface2);flex-shrink:0}
.dlv-omodal-title{font-size:14px;font-weight:700;display:flex;align-items:center;gap:8px}
.dlv-omodal-close{background:none;border:none;cursor:pointer;color:var(--tx-muted);font-size:15px;padding:4px 7px;border-radius:var(--r-sm);transition:color .15s,background .15s;line-height:1}
.dlv-omodal-close:hover{color:var(--danger);background:rgba(239,68,68,.08)}
.dlv-omodal-body{overflow-y:auto;flex:1;padding:16px 20px}
.dlv-tbl{width:100%;border-collapse:collapse;font-size:12.5px}
.dlv-tbl thead th{background:var(--thead-bg);color:var(--tx-muted);font-size:10px;font-weight:700;text-transform:uppercase;letter-spacing:.05em;padding:8px 12px;border-bottom:2px solid var(--border);text-align:left;white-space:nowrap;position:sticky;top:0;z-index:1}
.dlv-tbl tbody td{padding:8px 12px;border-bottom:1px solid var(--border);color:var(--tx-pri);vertical-align:middle}
.dlv-tbl tbody tr:last-child td{border-bottom:none}.dlv-tbl tbody tr:hover{background:var(--row-hover)}.dlv-tbl tbody tr.row-open td{background:rgba(239,68,68,.06)!important}
.dlv-line-tag{background:rgba(0,212,170,.1);color:var(--accent);padding:2px 7px;border-radius:4px;font-size:11px;font-weight:700;font-family:var(--font-mono)}
.dlv-pid{font-family:var(--font-mono);font-size:11.5px;font-weight:600}
.dlv-time{font-family:var(--font-mono);font-size:11px;color:var(--tx-sec)}
.dlv-no-data{text-align:center;padding:40px 20px;color:var(--tx-muted);font-size:13px}
.dlv-no-data i{font-size:32px;display:block;margin-bottom:8px;opacity:.35}
.dlv-error-box{background:rgba(239,68,68,.07);border:1px solid rgba(239,68,68,.28);border-radius:var(--r-md);padding:12px 16px;color:var(--danger);font-size:13px;font-weight:600;display:flex;align-items:flex-start;gap:10px;margin-bottom:12px}
@keyframes zBlink{0%,100%{opacity:1}50%{opacity:.2}}
@media(max-width:680px){.dlv-cards-grid{grid-template-columns:1fr}.dlv-lm-kpis{display:none}}
@media(max-width:480px){.hw{padding:8px}.dlv-canvas{padding:16px}}
</style>
</head>
<body>
<form id="form1" runat="server">
<asp:ScriptManager ID="ScriptManager1" runat="server" EnablePageMethods="true"/>
<iframe src="../../Controls/header.aspx" class="header-frame" id="headerFrame"></iframe>
<asp:HiddenField ID="hfLineData" runat="server"/>
<span id="srvL" style="display:none"><asp:Literal ID="litStatLines"  runat="server">0</asp:Literal></span>
<span id="srvP" style="display:none"><asp:Literal ID="litStatPanels" runat="server">0</asp:Literal></span>
<span id="srvO" style="display:none"><asp:Literal ID="litStatOpen"   runat="server">0</asp:Literal></span>
<span id="srvC" style="display:none"><asp:Literal ID="litStatClosed" runat="server">0</asp:Literal></span>
<asp:Literal ID="litLastRefresh" runat="server" Visible="false"/>
<div style="display:none"><asp:Literal ID="litLineCards" runat="server"/></div>
<asp:Panel ID="pnlError" runat="server" Visible="false">
  <div class="hw" style="padding-bottom:0"><div class="dlv-error-box"><i class="bi bi-exclamation-triangle-fill"></i><div><strong>Database Error</strong><br/><asp:Literal ID="litErrMsg" runat="server"/></div></div></div>
</asp:Panel>

<%-- ═══════ DASHBOARD ════════════════════════════════════ --%>
<div id="dlvDash" class="hw">
  <div class="dlv-stat-strip sec">
    <div class="dlv-strip-left">
      <div class="dlv-strip-tag">IIOT — Manufacturing</div>
      <div class="dlv-strip-title">Panel Lock <span>Status</span></div>
      <div class="dlv-strip-clock"><span class="dlv-live-dot"></span><span id="uiTime">--:--:--</span>&nbsp;·&nbsp;<span id="uiPS">init</span></div>
    </div>
    <div class="dlv-stats-row">
      <div class="dlv-stat-pill"><div class="dlv-stat-v c1" id="uiLines">0</div><div class="dlv-stat-l">Lines</div></div>
      <div class="dlv-stat-pill"><div class="dlv-stat-v c2" id="uiPanels">0</div><div class="dlv-stat-l">Panels</div></div>
      <div class="dlv-stat-pill"><div class="dlv-stat-v" style="color:var(--success)" id="uiClosed">0</div><div class="dlv-stat-l">Closed</div></div>
      <div class="dlv-stat-pill is-clickable" id="dlvOpenPill" onclick="dlvShowOpenModal()" tabindex="0" onkeypress="if(event.key==='Enter')dlvShowOpenModal()">
        <div class="dlv-stat-v" style="color:var(--danger)" id="uiOpen">0</div>
        <div class="dlv-stat-l">Open</div><div class="dlv-open-hint">▲ Detail</div>
      </div>
    </div>
  </div>
  <div class="dlv-filter-bar sec">
    <div class="dlv-fb-left">
      <button type="button" class="dlv-filter-btn"><i class="bi bi-funnel-fill"></i> FILTER</button>
      <div class="dlv-fb-search"><i class="bi bi-search"></i><input type="text" id="dlvFbQ" placeholder="Search Line, Station, Panel ID..." oninput="dlvFilter()"/></div>
    </div>
    <div class="dlv-fb-right">
      <select class="dlv-fb-sel" id="dlvFbLine" onchange="dlvFilter()"><option value="">All Line</option></select>
      <select class="dlv-fb-sel" id="dlvFbStat" onchange="dlvFilter()">
        <option value="">All Status</option><option value="open">OPEN</option><option value="closed">ALL CLOSED</option>
      </select>
    </div>
  </div>
  <div class="dlv-cards-grid" id="dlvGrid"></div>
</div>

<%-- ═══════ LINE DETAIL MODAL ════════════════════════════ --%>
<div class="dlv-modal-bg" id="dlvLineBg">
  <div class="dlv-line-modal" id="dlvLineModal">
    <%-- Header --%>
    <div class="dlv-lm-hdr" id="dlvLmHdr">
      <div class="dlv-lm-icon" id="dlvLmIcon"><i class="bi bi-cpu"></i></div>
      <div class="dlv-lm-info">
        <div class="dlv-lm-name" id="dlvLmName">—</div>
        <div class="dlv-lm-sub" id="dlvLmSub">— Units</div>
      </div>
      <div class="dlv-lm-kpis">
        <div class="dlv-lk"><div class="dlv-lk-v" id="lkT" style="color:var(--accent-2)">0</div><div class="dlv-lk-l">Total</div></div>
        <div class="dlv-lk"><div class="dlv-lk-v" id="lkC" style="color:var(--success)">0</div><div class="dlv-lk-l">Closed</div></div>
        <div class="dlv-lk"><div class="dlv-lk-v" id="lkO" style="color:var(--success)">0</div><div class="dlv-lk-l">Open</div></div>
      </div>
      <button type="button" class="dlv-lm-close" onclick="dlvCloseModal()" title="Tutup"><i class="bi bi-x-lg"></i></button>
    </div>
    <%-- Toolbar --%>
    <div class="dlv-toolbar" id="dlvToolbar">
      <button type="button" class="dlv-tb-btn" id="dlvEditBtn" onclick="dlvToggleEdit()"><i class="bi bi-pencil-square"></i> <span id="dlvEditLbl">Edit</span></button>
      <button type="button" class="dlv-tb-btn active" id="dlvConnBtn" onclick="dlvToggleConn()"><i class="bi bi-bezier2"></i> Lines</button>
      <span class="dlv-lt-sep dlv-edit-only"></span>
      <button type="button" class="dlv-tb-btn dlv-tb-mono dlv-edit-only" data-preset="i-h" onclick="dlvPreset('i-h')">I↔</button>
      <button type="button" class="dlv-tb-btn dlv-tb-mono dlv-edit-only" data-preset="i-v" onclick="dlvPreset('i-v')">I↕</button>
      <button type="button" class="dlv-tb-btn dlv-tb-mono dlv-edit-only" data-preset="l"   onclick="dlvPreset('l')">L</button>
      <button type="button" class="dlv-tb-btn dlv-tb-mono dlv-edit-only" data-preset="u"   onclick="dlvPreset('u')">U</button>
      <span class="dlv-lt-sep dlv-edit-only"></span>
      <button type="button" class="dlv-tb-btn dlv-edit-only" onclick="dlvRotate90()" title="Rotate 90° CW"><i class="bi bi-arrow-clockwise"></i> 90°</button>
      <button type="button" class="dlv-tb-btn active dlv-edit-only" id="dlvSnapBtn" onclick="dlvToggleSnap()"><i class="bi bi-grid-3x3"></i> Snap</button>
      <button type="button" class="dlv-tb-btn dlv-edit-only" onclick="dlvResetLayout()" title="Reset"><i class="bi bi-arrow-counterclockwise"></i></button>
      <button type="button" class="dlv-tb-btn done dlv-edit-only" onclick="dlvToggleEdit()">✓ Done</button>
    </div>
    <div class="dlv-edit-hint" id="dlvEditHint"><i class="bi bi-arrows-move"></i> Drag panel untuk reposisi &nbsp;·&nbsp; <span id="dlvSnapHint" style="font-size:10.5px;opacity:.65">Snap 20px active</span></div>
    <%-- Canvas --%>
    <div class="dlv-canvas-outer" id="dlvCanvasOuter">
      <div class="dlv-canvas" id="dlvCanvas">
        <svg class="dlv-svg" id="dlvSvg" xmlns="http://www.w3.org/2000/svg">
          <defs>
            <marker id="mG" markerWidth="9" markerHeight="7" refX="8" refY="3.5" orient="auto" markerUnits="strokeWidth"><polygon points="0,0 9,3.5 0,7" fill="#10b981" opacity=".9"/></marker>
            <marker id="mR" markerWidth="9" markerHeight="7" refX="8" refY="3.5" orient="auto" markerUnits="strokeWidth"><polygon points="0,0 9,3.5 0,7" fill="#ef4444" opacity=".9"/></marker>
          </defs>
        </svg>
        <%-- Panel units injected by JS --%>
      </div>
    </div>
    <%-- Zoom bar + footer --%>
    <div class="dlv-zoom-row">
      <div class="dlv-zoom-info">
        <span><i class="bi bi-diagram-3"></i> <span id="dlvCabLine">—</span></span>
        <span id="dlvCabTime"><i class="bi bi-clock"></i> --:--:--</span>
      </div>
      <div class="dlv-zoom-ctl">
        <button type="button" class="dlv-zoom-btn" onclick="dlvZoomOut()" title="Zoom out"><i class="bi bi-dash-lg"></i></button>
        <span class="dlv-zoom-lbl" id="dlvZoomLbl">100%</span>
        <span class="dlv-zoom-sep"></span>
        <button type="button" class="dlv-zoom-btn" onclick="dlvZoomIn()" title="Zoom in"><i class="bi bi-plus-lg"></i></button>
        <span class="dlv-zoom-sep"></span>
        <button type="button" class="dlv-zoom-btn" onclick="dlvZoomReset()" title="Reset zoom" style="font-size:12px"><i class="bi bi-fullscreen-exit"></i></button>
      </div>
    </div>
  </div>
</div>

<%-- ═══════ HOVER CARD (panel detail) ═══════════════════ --%>
<div class="dlv-hover-card" id="dlvHoverCard">
  <div class="dlv-hc-bar closed" id="dlvHcBar"></div>
  <div class="dlv-hc-hdr"><span class="dlv-hc-pid" id="dlvHcPid">—</span><span class="dlv-hc-badge closed" id="dlvHcBadge">CLOSED</span></div>
  <div class="dlv-hc-body"><div class="dlv-hc-divider"></div><div id="dlvHcRows"></div></div>
</div>

<%-- ═══════ OPEN PANELS MODAL ═════════════════════════════ --%>
<div class="dlv-omodal-bg" id="dlvOpenBg">
  <div class="dlv-omodal">
    <div class="dlv-omodal-hdr" style="background:rgba(239,68,68,.07);border-bottom:1px solid rgba(239,68,68,.2)">
      <div class="dlv-omodal-title" style="color:var(--danger)"><i class="bi bi-unlock-fill" style="animation:zBlink 1.2s ease-in-out infinite"></i> Panel Open Alert <span id="dlvOpenBadge" style="background:var(--danger);color:#fff;padding:2px 9px;border-radius:100px;font-size:10px;font-weight:700;margin-left:4px"></span></div>
      <button type="button" class="dlv-omodal-close" onclick="dlvCloseOpenModal()"><i class="bi bi-x-lg"></i></button>
    </div>
    <div class="dlv-omodal-body" id="dlvOpenBody"></div>
  </div>
</div>
</form>
<script src="../../Assets/js/bootstrap.bundle.min.js"></script>
<!-- HEADER -->
<script>
    window.addEventListener('load', function () {
        var headerFrame = document.getElementById('headerFrame');
        if (headerFrame && headerFrame.contentWindow) {
            headerFrame.contentWindow.postMessage({ type: 'setHeaderInfo', title: 'Panel Lock Status', icon: 'bi bi-list-task' }, '*');
        }
    });
</script>
<script>
    /*══════════════════════════════════════════════════════════
      DLV v5 · Client JS
      Dashboard → Line Modal → Canvas (I/L/U + drag + zoom)
      Panel hover → Hover Card (no sidebar, no fullscreen)
    ══════════════════════════════════════════════════════════*/

    /* ── 1. THEME ──────────────────────────────────────────*/
    var TK = 'mfg-theme';
    function _applyLocal(t) { var h = document.documentElement; if (h.getAttribute('data-theme') === t) return; h.setAttribute('data-theme', t); h.style.background = t === 'dark' ? '#0a0f1e' : '#f0f4f8'; h.style.colorScheme = t === 'dark' ? 'dark' : 'light'; var i = _$('dlvThmIcon'); if (i) i.className = t === 'dark' ? 'bi bi-sun-fill' : 'bi bi-moon-fill'; }
    function dlvApplyTheme(t) { _applyLocal(t); localStorage.setItem(TK, t); try { var f = _$('headerFrame'); if (f && f.contentWindow) f.contentWindow.postMessage({ type: 'themeChange', theme: t }, '*'); } catch (e) { } try { new BroadcastChannel('mfg-theme-channel').postMessage({ theme: t }); } catch (e) { } }
    function dlvToggleTheme() { dlvApplyTheme((localStorage.getItem(TK) || 'light') === 'dark' ? 'light' : 'dark'); }
    try { new BroadcastChannel('mfg-theme-channel').onmessage = function (e) { if (e.data && e.data.theme) _applyLocal(e.data.theme); }; } catch (e) { }
    window.addEventListener('storage', function (e) { if (e.key === TK && e.newValue) _applyLocal(e.newValue); });
    window.addEventListener('message', function (e) { if (e.data && e.data.type === 'themeChange' && e.data.theme) _applyLocal(e.data.theme); });
    (function () { var i = _$('dlvThmIcon'); if (i) i.className = (localStorage.getItem(TK) || 'light') === 'dark' ? 'bi bi-sun-fill' : 'bi bi-moon-fill'; })();

    /* ── 2. CLOCK ──────────────────────────────────────────*/
    (function tick() {
        var n = new Date(), p = function (x) { return String(x).padStart(2, '0') };
        var D = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'], M = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
        var cl = _$('dlvClock'), dt = _$('dlvDate'); if (cl) cl.textContent = p(n.getHours()) + ':' + p(n.getMinutes()) + ':' + p(n.getSeconds()); if (dt) dt.textContent = D[n.getDay()] + ', ' + n.getDate() + ' ' + M[n.getMonth()] + ' ' + n.getFullYear(); setTimeout(tick, 1000);
    })();

    /* ── 3. STATE ──────────────────────────────────────────*/
    var DLV = { lineData: {}, prevData: {}, selectedId: null, editMode: false, showConn: true, snapGrid: 20 };
    var DLV_ZOOM = 1, DLV_ZOOM_MIN = 0.25, DLV_ZOOM_MAX = 3, DLV_ZOOM_STEP = 0.15;

    /* ── 4. INIT ───────────────────────────────────────────*/
    function dlvInit() {
        var hf = _$('hfLineData');
        if (hf && hf.value && hf.value !== '{}') { try { DLV.lineData = JSON.parse(hf.value); } catch (e) { } }
        function srv(id) { var el = _$(id); return el ? parseInt(el.innerText.trim(), 10) || 0 : 0; }
        _$('uiLines').textContent = srv('srvL'); _$('uiPanels').textContent = srv('srvP');
        _$('uiOpen').textContent = srv('srvO'); _$('uiClosed').textContent = srv('srvC');
        _openPill(srv('srvO'));
        _$('uiTime').textContent = _now(); _$('uiPS').textContent = 'live';
        dlvRenderDash(); _populateSel(); _restoreState(); dlvStartPolling();
        /* Wheel zoom on canvas outer */
        var co = _$('dlvCanvasOuter');
        if (co) co.addEventListener('wheel', function (e) { if (e.ctrlKey || e.metaKey) { e.preventDefault(); if (e.deltaY < 0) dlvZoomIn(); else dlvZoomOut(); } }, { passive: false });
    }

    /* ── 5. POLLING ────────────────────────────────────────*/
    function dlvStartPolling() { setInterval(dlvPoll, 5000); }
    function dlvPoll() {
        var chip = _$('dlvChip'); if (chip) chip.classList.add('polling');
        if (typeof PageMethods !== 'undefined' && typeof PageMethods.GetPanelData === 'function') {
            PageMethods.GetPanelData(_pollOk, _pollErr);
        } else {
            fetch(window.location.pathname + '/GetPanelData', { method: 'POST', headers: { 'Content-Type': 'application/json; charset=utf-8' }, body: '{}' })
                .then(function (r) { return r.json(); }).then(function (d) { _pollOk(d.d); }).catch(_pollErr);
        }
    }
    function _pollOk(json) {
        var chip = _$('dlvChip'); if (chip) chip.classList.remove('polling');
        if (!json) return; var data; try { data = JSON.parse(json); } catch (e) { return; } if (data.error) return;
        var s = data._s || {};
        _ctr('uiLines', s.l || 0); _ctr('uiPanels', s.p || 0); _ctr('uiOpen', s.o || 0); _ctr('uiClosed', s.c || 0);
        _openPill(s.o || 0);
        var rt = _$('uiTime'); if (rt) rt.textContent = data._t || _now();
        var ps = _$('uiPS'); if (ps) ps.textContent = 'live';
        var nl = {}; Object.keys(data).forEach(function (k) { if (k[0] !== '_') nl[k] = data[k]; });
        DLV.prevData = DLV.lineData; DLV.lineData = nl;
        _dashSelective();
        if (DLV.selectedId && DLV.lineData[DLV.selectedId]) _cabSelective(DLV.selectedId);
    }
    function _pollErr() { var chip = _$('dlvChip'); if (chip) chip.classList.remove('polling'); var ps = _$('uiPS'); if (ps) ps.textContent = 'retry...'; }

    /* ── 6. DASHBOARD ──────────────────────────────────────*/
    function dlvRenderDash() {
        var g = _$('dlvGrid'); if (!g) return;
        var keys = Object.keys(DLV.lineData).sort();
        if (!keys.length) { g.innerHTML = '<div class="dlv-no-cards"><i class="bi bi-database-slash"></i><p>Tidak ada data.</p></div>'; return; }
        g.innerHTML = keys.map(function (s) { return _buildCard(s, DLV.lineData[s]); }).join('');
    }
    function _buildCard(sid, entry) {
        var P = entry.panels || [], name = entry.line || sid;
        var oc = P.filter(function (p) { return p.status === 1; }).length, ho = oc > 0;
        var tags = '', shown = 0, max = 10;
        P.forEach(function (p) { if (shown >= max) return; tags += '<span class="dlv-tag ' + (p.status === 1 ? 'open' : 'ok') + '">' + _e(p.station) + '</span>'; shown++; });
        if (P.length > shown) tags += '<span class="dlv-tag more">+' + (P.length - shown) + '</span>';
        return '<div class="dlv-card' + (ho ? ' has-open' : '') + '" data-dsid="' + _e(sid) + '"'
            + ' onclick="dlvOpenLine(\'' + sid + '\')" tabindex="0"'
            + ' onkeypress="if(event.key===\'Enter\')dlvOpenLine(\'' + sid + '\')">'
            + '<div class="dlv-ch">'
            + '<div class="dlv-ch-icon"><i class="bi bi-grid-3x3-gap-fill"></i></div>'
            + '<div class="dlv-ch-name">' + _e(name) + '</div>'
            + '<div class="dlv-ch-badge ' + (ho ? 'warn' : 'ok') + '">' + (ho ? '<i class="bi bi-unlock-fill"></i> OPEN' : '<i class="bi bi-lock-fill"></i> ALL CLOSED') + '</div>'
            + '</div>'
            + '<div class="dlv-cs">'
            + '<div class="dlv-cs-item"><span class="dlv-cs-v" style="color:var(--accent-2)">' + P.length + '</span><span class="dlv-cs-l">Panels</span></div>'
            + '<div class="dlv-cs-item"><span class="dlv-cs-v" style="color:var(--success)">' + (P.length - oc) + '</span><span class="dlv-cs-l">Closed</span></div>'
            + '<div class="dlv-cs-item"><span class="dlv-cs-v" style="color:' + (ho ? 'var(--danger)' : 'var(--tx-muted)') + '">' + oc + '</span><span class="dlv-cs-l">Open</span></div>'
            + '</div>'
            + '<div class="dlv-ct">' + tags + '</div>'
            + '<div class="dlv-cf"><span class="dlv-cf-btn"><i class="bi bi-plus-circle"></i> View Detail <i class="bi bi-arrow-right-short"></i></span></div>'
            + '</div>';
    }
    function _dashSelective() {
        var nk = Object.keys(DLV.lineData).sort().join(','), pk = Object.keys(DLV.prevData).sort().join(',');
        if (nk !== pk) { dlvRenderDash(); _populateSel(); return; }
        Object.keys(DLV.lineData).forEach(function (sid) {
            var c = document.querySelector('[data-dsid="' + sid + '"]'); if (!c) return;
            var P = DLV.lineData[sid].panels || [], oc = P.filter(function (p) { return p.status === 1; }).length, ho = oc > 0;
            if (ho) c.classList.add('has-open'); else c.classList.remove('has-open');
            var badge = c.querySelector('.dlv-ch-badge'); if (badge) { badge.className = 'dlv-ch-badge ' + (ho ? 'warn' : 'ok'); badge.innerHTML = ho ? '<i class="bi bi-unlock-fill"></i> OPEN' : '<i class="bi bi-lock-fill"></i> ALL CLOSED'; }
            var cvs = c.querySelectorAll('.dlv-cs-v');
            if (cvs[0]) cvs[0].textContent = P.length; if (cvs[1]) cvs[1].textContent = P.length - oc;
            if (cvs[2]) { cvs[2].textContent = oc; cvs[2].style.color = ho ? 'var(--danger)' : 'var(--tx-muted)'; }
            var tags = c.querySelectorAll('.dlv-tag:not(.more)'); P.forEach(function (p, i) { if (tags[i]) tags[i].className = 'dlv-tag ' + (p.status === 1 ? 'open' : 'ok'); });
        });
        dlvFilter();
    }
    function dlvFilter() {
        var q = (_$('dlvFbQ').value || '').toLowerCase().trim();
        var line = (_$('dlvFbLine').value || '').toLowerCase();
        var stat = _$('dlvFbStat').value || '';
        document.querySelectorAll('[data-dsid]').forEach(function (c) {
            var sid = c.dataset.dsid, e = DLV.lineData[sid] || {};
            var nm = (e.line || sid || '').toLowerCase(), P = e.panels || [];
            var oc = P.filter(function (p) { return p.status === 1; }).length, ho = oc > 0;
            var okQ = !q || nm.indexOf(q) >= 0 || P.some(function (p) { return (p.station || '').toLowerCase().indexOf(q) >= 0 || (p.panel_id || '').toLowerCase().indexOf(q) >= 0; });
            var okL = !line || nm === line;
            var okS = !stat || (stat === 'open' && ho) || (stat === 'closed' && !ho);
            c.style.display = (okQ && okL && okS) ? '' : 'none';
        });
    }
    function _populateSel() { var sel = _$('dlvFbLine'); if (!sel) return; var cv = sel.value, o = '<option value="">All Line</option>'; Object.keys(DLV.lineData).sort().forEach(function (s) { var n = DLV.lineData[s].line || s; o += '<option value="' + (n.toLowerCase()) + '">' + n + '</option>'; }); sel.innerHTML = o; sel.value = cv; }

    /* ── 7. OPEN/CLOSE MODAL ───────────────────────────────*/
    function dlvOpenLine(sid) {
        DLV.selectedId = sid;
        _renderModalHdr(sid);
        dlvRenderCabinet(sid);
        _$('dlvLineBg').classList.add('active');
        document.body.style.overflow = 'hidden';
        _saveState();
    }
    function dlvCloseModal() {
        DLV.selectedId = null; if (DLV.editMode) dlvToggleEdit();
        _hideHover();
        _$('dlvLineBg').classList.remove('active');
        document.body.style.overflow = ''; _saveState();
    }
    function _renderModalHdr(sid) {
        var e = DLV.lineData[sid] || {}, P = e.panels || [], nm = e.line || sid;
        var oc = P.filter(function (p) { return p.status === 1; }).length, ho = oc > 0;
        var hdr = _$('dlvLmHdr'); if (hdr) hdr.classList.toggle('alert', ho);
        var ico = _$('dlvLmIcon'); if (ico) ico.innerHTML = '<i class="bi ' + (ho ? 'bi-unlock-fill' : 'bi-cpu') + '"></i>';
        var n = _$('dlvLmName'); if (n) n.textContent = nm;
        _$('dlvCabLine').textContent = nm;
        _$('lkT').textContent = P.length; _$('lkC').textContent = P.length - oc;
        var lko = _$('lkO'); if (lko) { lko.textContent = oc; lko.style.color = ho ? 'var(--danger)' : 'var(--success)'; }
    }
    document.addEventListener('keydown', function (e) { if (e.key === 'Escape') { dlvCloseModal(); dlvCloseOpenModal(); } });
    _$('dlvLineBg').addEventListener('click', function (e) { if (e.target === this) dlvCloseModal(); });

    /* ── 8. CABINET RENDER ────────────────────────────────*/
    function dlvRenderCabinet(sid) {
        var entry = DLV.lineData[sid]; if (!entry) return;
        var P = entry.panels || [], nm = entry.line || sid;
        var saved = _loadLayout(sid);
        var pos = (saved && saved.length === P.length) ? saved : _pH(P.length);
        var pa = (saved && saved.length === P.length) ? 'custom' : 'i-h';
        var sub = _$('dlvLmSub'); if (sub) sub.textContent = P.length + ' Units · ' + (_PL[pa] || 'Custom');
        DLV_ZOOM = 1; _applyZoom();
        var canvas = _$('dlvCanvas'); if (!canvas) return;
        Array.from(canvas.querySelectorAll('.dlv-unit')).forEach(function (el) { el.remove(); });
        P.forEach(function (p, i) {
            var tmp = document.createElement('div'); tmp.innerHTML = _buildUnit(p, i, pos[i].x, pos[i].y, true);
            var unit = tmp.firstChild; unit.style.animationDelay = (i * 0.055) + 's';
            canvas.appendChild(unit); _initDrag(unit); _setupHover(unit);
        });
        _resizeCv(); dlvUpdateConn(); _setPreset(pa); _tickFoot();
    }
    function _buildUnit(p, idx, x, y, en) {
        var io = p.status === 1, sc = io ? 'is-open' : 'is-closed', ec = en ? ' entering' : '';
        return '<div class="dlv-unit ' + sc + ec + '" style="left:' + x + 'px;top:' + y + 'px;" data-idx="' + idx + '" data-pid="' + _e(p.panel_id) + '"'
            + ' title="' + _e(p.station) + ' — ' + (io ? 'OPEN' : 'CLOSED') + '">'
            + '<div class="dlv-unit-box">'
            + '<div class="dlv-unit-interior"><i class="bi bi-exclamation-triangle-fill"></i><span>OPEN</span></div>'
            + '<div class="dlv-door-persp"><div class="dlv-door"><div class="dlv-door-face">'
            + '<div class="dlv-hinge t"></div><div class="dlv-hinge b"></div><div class="dlv-handle"></div><div class="dlv-nameplate"></div>'
            + '<div class="dlv-unit-seq">' + (idx + 1) + '</div>'
            + '</div></div></div></div>'
            + '<div class="dlv-unit-led ' + (io ? 'dlv-led-open' : 'dlv-led-closed') + '"><span class="dlv-led-bulb"></span><span>' + (io ? 'OPEN' : 'CLOSED') + '</span></div>'
            + '<div class="dlv-unit-station">' + _e(p.station) + '</div>'
            + '<div class="dlv-unit-pid">' + _e(p.panel_id) + '</div>'
            + '</div>';
    }
    function _tickFoot() { var el = _$('dlvCabTime'); if (!el) return; el.innerHTML = '<i class="bi bi-clock"></i> ' + _now(); setTimeout(_tickFoot, 1000); }

    /* ── 9. SELECTIVE CABINET UPDATE ────────────────────*/
    function _cabSelective(sid) {
        var nE = DLV.lineData[sid], pE = DLV.prevData[sid]; if (!nE) return;
        var nP = nE.panels || [], pP = pE ? (pE.panels || []) : [];
        if (nP.length !== pP.length) { dlvRenderCabinet(sid); _renderModalHdr(sid); return; }
        var units = document.querySelectorAll('#dlvCanvas .dlv-unit'), chg = false, oc = 0;
        nP.forEach(function (p, i) {
            if (p.status === 1) oc++; var prev = pP[i]; if (!prev || prev.status === p.status) return;
            chg = true; var u = units[i]; if (!u) return;
            _animDoor(u, p.status === 1);
            var led = u.querySelector('.dlv-unit-led');
            if (led) { led.className = 'dlv-unit-led ' + (p.status === 1 ? 'dlv-led-open' : 'dlv-led-closed'); var t = led.querySelector('span:last-child'); if (t) t.textContent = p.status === 1 ? 'OPEN' : 'CLOSED'; }
        });
        if (chg) {
            var ho = oc > 0, cc = nP.length - oc;
            var hdr = _$('dlvLmHdr'); if (hdr) hdr.classList.toggle('alert', ho);
            var ico = _$('dlvLmIcon'); if (ico) ico.innerHTML = '<i class="bi ' + (ho ? 'bi-unlock-fill' : 'bi-cpu') + '"></i>';
            _$('lkC').textContent = cc; var lko = _$('lkO'); if (lko) { lko.textContent = oc; lko.style.color = ho ? 'var(--danger)' : 'var(--success)'; }
            dlvUpdateConn();
        }
    }

    /* ── 10. DOOR ANIMATION ──────────────────────────────*/
    function _animDoor(u, opening) {
        u.classList.remove('door-opening', 'door-closing', 'is-open', 'is-closed'); void u.offsetWidth;
        var aC = opening ? 'door-opening' : 'door-closing', fC = opening ? 'is-open' : 'is-closed', aN = opening ? 'dlvDoorOpen' : 'dlvDoorClose';
        u.classList.add(aC); var done = false;
        var finish = function () { if (done) return; done = true; u.removeEventListener('animationend', h); clearTimeout(t); u.classList.remove(aC); u.classList.add(fC); };
        var h = function (e) { if (e.animationName === aN) finish(); }; var t = setTimeout(finish, 900); u.addEventListener('animationend', h);
    }

    /* ── 11. HOVER CARD ──────────────────────────────────*/
    var _hvTimer = null;
    function _setupHover(unit) {
        unit.addEventListener('mouseenter', function (e) { if (DLV.editMode) return; _hvTimer = setTimeout(function () { _showHover(unit, e.clientX, e.clientY); }, 160); });
        unit.addEventListener('mousemove', function (e) { if (DLV.editMode) return; var hc = _$('dlvHoverCard'); if (hc && hc.classList.contains('active')) _posHover(hc, e.clientX, e.clientY); });
        unit.addEventListener('mouseleave', function () { clearTimeout(_hvTimer); _hideHover(); });
        /* touch: tap = show, tap outside = hide */
        unit.addEventListener('touchend', function (e) { if (DLV.editMode) return; e.preventDefault(); var hc = _$('dlvHoverCard'); if (hc && hc.classList.contains('active') && hc.dataset.unit === String(unit.dataset.idx)) { _hideHover(); return; } _showHover(unit, null, null); if (hc) hc.dataset.unit = unit.dataset.idx; });
    }
    function _showHover(unit, mx, my) {
        if (!DLV.selectedId || !DLV.lineData[DLV.selectedId]) return;
        var idx = parseInt(unit.dataset.idx, 10), P = DLV.lineData[DLV.selectedId].panels || [], p = P[idx]; if (!p) return;
        var io = p.status === 1, hc = _$('dlvHoverCard'); if (!hc) return;
        var bar = _$('dlvHcBar'), badge = _$('dlvHcBadge'), pid = _$('dlvHcPid'), rows = _$('dlvHcRows');
        if (bar) { bar.className = 'dlv-hc-bar ' + (io ? 'open' : 'closed'); }
        if (pid) pid.textContent = p.panel_id || '—';
        if (badge) { badge.className = 'dlv-hc-badge ' + (io ? 'open' : 'closed'); badge.innerHTML = (io ? '<i class="bi bi-unlock-fill"></i> OPEN' : '<i class="bi bi-lock-fill"></i> CLOSED'); }
        if (rows) rows.innerHTML =
            _hcr('Station', '<strong>' + _e(p.station) + '</strong>')
            + _hcr('Status', io ? '<span style="color:var(--danger);font-weight:800">OPEN</span>' : '<span style="color:var(--success);font-weight:800">CLOSED</span>')
            + _hcr('Last Opened', _e(p.opened))
            + _hcr('Last Closed', _e(p.closed));
        /* position */
        if (mx != null && my != null) { _posHover(hc, mx, my); }
        else { var r = unit.getBoundingClientRect(); _posHover(hc, r.right + 10, r.top); }
        hc.classList.add('active');
    }
    function _hideHover() { var hc = _$('dlvHoverCard'); if (hc) hc.classList.remove('active'); }
    function _posHover(hc, mx, my) { var w = 240, h = 180; var left = mx + 18, top = my + 10; if (left + w > window.innerWidth - 8) left = mx - w - 12; if (top + h > window.innerHeight - 8) top = my - h - 10; hc.style.left = Math.max(8, left) + 'px'; hc.style.top = Math.max(8, top) + 'px'; }
    function _hcr(label, val) { return '<div class="dlv-hc-row"><span class="dlv-hc-lbl">' + label + '</span><span class="dlv-hc-val">' + val + '</span></div>'; }
    /* Close hover on outside click */
    document.addEventListener('click', function (e) { var hc = _$('dlvHoverCard'); if (hc && !hc.contains(e.target) && !e.target.closest('.dlv-unit')) _hideHover(); });

    /* ── 12. CANVAS LAYOUT ───────────────────────────────*/
    var UW = 106, UH = 172, PX = 50, PY = 50;
    var _PL = { 'i-h': 'I-Line ↔', 'i-v': 'I-Line ↕', 'l': 'L-Line', 'u': 'U-Line', 'custom': 'Custom' };
    function _pH(n) { var p = []; for (var i = 0; i < n; i++)p.push({ x: PX + i * UW, y: PY }); return p; }
    function _pV(n) { var p = []; for (var i = 0; i < n; i++)p.push({ x: PX, y: PY + i * UH }); return p; }
    function _pL(n) { var h = Math.ceil(n / 2), p = []; for (var i = 0; i < n; i++) { if (i < h) p.push({ x: PX + i * UW, y: PY }); else p.push({ x: PX + (h - 1) * UW, y: PY + (i - h + 1) * UH }); } return p; }
    function _pU(n) { if (n < 4) return _pH(n); var sL = Math.max(2, Math.floor(n / 3)), sB = n - 2 * sL; if (sB < 1) { sL = Math.floor(n / 2); sB = n - 2 * sL; } if (sB < 1) sB = 1; var p = []; for (var i = 0; i < n; i++) { if (i < sL) p.push({ x: PX, y: PY + i * UH }); else if (i < sL + sB) p.push({ x: PX + (i - sL + 1) * UW, y: PY + (sL - 1) * UH }); else p.push({ x: PX + (sB + 1) * UW, y: PY + (n - 1 - i) * UH }); } return p; }
    function dlvPreset(type) {
        var units = document.querySelectorAll('#dlvCanvas .dlv-unit'), n = units.length; if (!n) return;
        var pos; if (type === 'i-h') pos = _pH(n); else if (type === 'i-v') pos = _pV(n); else if (type === 'l' && n >= 3) pos = _pL(n); else if (type === 'u' && n >= 4) pos = _pU(n); else { pos = _pH(n); type = 'i-h'; }
        units.forEach(function (el, i) { if (pos[i]) { el.style.left = pos[i].x + 'px'; el.style.top = pos[i].y + 'px'; } });
        _resizeCv(); dlvUpdateConn(); _saveLayout(DLV.selectedId); _setPreset(type);
    }
    function _setPreset(type) {
        document.querySelectorAll('.dlv-tb-btn[data-preset]').forEach(function (b) { b.classList.toggle('active', b.dataset.preset === type); });
        var sub = _$('dlvLmSub'); if (DLV.selectedId && DLV.lineData[DLV.selectedId] && sub) sub.textContent = (DLV.lineData[DLV.selectedId].panels || []).length + ' Units · ' + (_PL[type] || 'Custom');
    }
    function _resizeCv() {
        var units = document.querySelectorAll('#dlvCanvas .dlv-unit'); if (!units.length) return;
        var mx = 0, my = 0; units.forEach(function (el) { mx = Math.max(mx, (parseInt(el.style.left) || 0) + UW); my = Math.max(my, (parseInt(el.style.top) || 0) + UH); });
        var c = _$('dlvCanvas'); if (c) { c.style.minWidth = (mx + PX) + 'px'; c.style.minHeight = (my + PY) + 'px'; }
        var svg = _$('dlvSvg'); if (svg && c) { svg.setAttribute('width', c.scrollWidth); svg.setAttribute('height', c.scrollHeight); }
    }
    function dlvRotate90() {
        var units = Array.from(document.querySelectorAll('#dlvCanvas .dlv-unit')); if (!units.length) return;
        var pos = units.map(function (el) { return { x: parseInt(el.style.left) || 0, y: parseInt(el.style.top) || 0 }; });
        var maxY = Math.max.apply(null, pos.map(function (p) { return p.y; }));
        units.forEach(function (el, i) { var p = pos[i]; var nx = maxY - p.y + PX, ny = p.x; if (DLV.snapGrid > 0) { nx = Math.round(nx / DLV.snapGrid) * DLV.snapGrid; ny = Math.round(ny / DLV.snapGrid) * DLV.snapGrid; } el.style.left = Math.max(0, nx) + 'px'; el.style.top = Math.max(0, ny) + 'px'; });
        _resizeCv(); dlvUpdateConn(); _saveLayout(DLV.selectedId); _setPreset('custom');
    }

    /* ── 13. ZOOM ────────────────────────────────────────*/
    function dlvZoomIn() { DLV_ZOOM = Math.min(DLV_ZOOM_MAX, +(DLV_ZOOM + DLV_ZOOM_STEP).toFixed(2)); _applyZoom(); }
    function dlvZoomOut() { DLV_ZOOM = Math.max(DLV_ZOOM_MIN, +(DLV_ZOOM - DLV_ZOOM_STEP).toFixed(2)); _applyZoom(); }
    function dlvZoomReset() { DLV_ZOOM = 1; _applyZoom(); }
    function _applyZoom() {
        var c = _$('dlvCanvas'); if (c) { c.style.transform = 'scale(' + DLV_ZOOM + ')'; c.style.transformOrigin = '0 0'; }
        var lbl = _$('dlvZoomLbl'); if (lbl) lbl.textContent = Math.round(DLV_ZOOM * 100) + '%';
        /* drag delta needs zoom compensation — update global reference */
    }

    /* ── 14. EDIT MODE ───────────────────────────────────*/
    function dlvToggleEdit() {
        DLV.editMode = !DLV.editMode;
        var c = _$('dlvCanvas'), tb = _$('dlvToolbar'), hint = _$('dlvEditHint'), btn = _$('dlvEditBtn'), lbl = _$('dlvEditLbl');
        if (DLV.editMode) { if (c) c.classList.add('edit-mode'); if (tb) tb.classList.add('toolbar-edit'); if (hint) hint.classList.add('visible'); if (btn) btn.classList.add('active'); if (lbl) lbl.textContent = 'Editing…'; _hideHover(); }
        else { if (c) c.classList.remove('edit-mode'); if (tb) tb.classList.remove('toolbar-edit'); if (hint) hint.classList.remove('visible'); if (btn) btn.classList.remove('active'); if (lbl) lbl.textContent = 'Edit'; _saveLayout(DLV.selectedId); _saveState(); }
    }
    function dlvToggleConn() { DLV.showConn = !DLV.showConn; var b = _$('dlvConnBtn'); if (b) b.classList.toggle('active', DLV.showConn); var svg = _$('dlvSvg'); if (svg) svg.style.display = DLV.showConn ? '' : 'none'; if (DLV.showConn) dlvUpdateConn(); _saveState(); }
    function dlvToggleSnap() { DLV.snapGrid = DLV.snapGrid > 0 ? 0 : 20; var b = _$('dlvSnapBtn'); if (b) b.classList.toggle('active', DLV.snapGrid > 0); var h = _$('dlvSnapHint'); if (h) h.textContent = DLV.snapGrid > 0 ? 'Snap 20px aktif' : 'Snap off'; }
    function dlvResetLayout() { if (DLV.selectedId) localStorage.removeItem('dlv_pos_' + DLV.selectedId); dlvPreset('i-h'); }

    /* ── 15. DRAG ─────────────────────────────────────────*/
    var _drag = { on: false, el: null, sx: 0, sy: 0, ox: 0, oy: 0 };
    function _initDrag(el) {
        el.addEventListener('mousedown', function (e) { if (!DLV.editMode || e.button !== 0) return; e.preventDefault(); e.stopPropagation(); _startDrag(el, e.clientX, e.clientY); });
        el.addEventListener('touchstart', function (e) { if (!DLV.editMode) return; e.preventDefault(); var t = e.touches[0]; _startDrag(el, t.clientX, t.clientY); }, { passive: false });
    }
    function _startDrag(el, cx, cy) { _drag = { on: true, el: el, sx: cx, sy: cy, ox: parseInt(el.style.left) || 0, oy: parseInt(el.style.top) || 0 }; el.classList.add('dragging'); }
    document.addEventListener('mousemove', function (e) { if (!_drag.on) return; _doDrag(e.clientX, e.clientY); });
    document.addEventListener('mouseup', function () { if (!_drag.on) return; _drag.el.classList.remove('dragging'); _drag.on = false; _saveLayout(DLV.selectedId); });
    document.addEventListener('touchmove', function (e) { if (!_drag.on) return; e.preventDefault(); var t = e.touches[0]; _doDrag(t.clientX, t.clientY); }, { passive: false });
    document.addEventListener('touchend', function () { if (!_drag.on) return; _drag.el.classList.remove('dragging'); _drag.on = false; _saveLayout(DLV.selectedId); });
    function _doDrag(cx, cy) {
        if (!_drag.on) return;
        /* compensate for canvas zoom level */
        var dx = (cx - _drag.sx) / DLV_ZOOM, dy = (cy - _drag.sy) / DLV_ZOOM;
        var nx = Math.max(0, _drag.ox + dx), ny = Math.max(0, _drag.oy + dy);
        if (DLV.snapGrid > 0) { nx = Math.round(nx / DLV.snapGrid) * DLV.snapGrid; ny = Math.round(ny / DLV.snapGrid) * DLV.snapGrid; }
        _drag.el.style.left = nx + 'px'; _drag.el.style.top = ny + 'px';
        _resizeCv(); dlvUpdateConn(); _setPreset('custom');
    }

    /* ── 16. LAYOUT PERSISTENCE ──────────────────────────*/
    function _saveLayout(sid) { if (!sid) return; var u = document.querySelectorAll('#dlvCanvas .dlv-unit'), p = []; u.forEach(function (el) { p.push({ x: parseInt(el.style.left) || 0, y: parseInt(el.style.top) || 0 }); }); try { localStorage.setItem('dlv_pos_' + sid, JSON.stringify(p)); } catch (e) { } }
    function _loadLayout(sid) { try { var j = localStorage.getItem('dlv_pos_' + sid); if (!j) return null; var p = JSON.parse(j); return Array.isArray(p) && p.length ? p : null; } catch (e) { return null; } }
    function _saveState() { try { localStorage.setItem('dlv_app', JSON.stringify({ sid: DLV.selectedId, showConn: DLV.showConn, snapGrid: DLV.snapGrid })); } catch (e) { } }
    function _restoreState() { try { var s = JSON.parse(localStorage.getItem('dlv_app') || '{}'); DLV.showConn = s.showConn !== false; DLV.snapGrid = s.snapGrid != null ? s.snapGrid : 20; if (!DLV.showConn) { var b = _$('dlvConnBtn'); if (b) b.classList.remove('active'); } if (s.sid && DLV.lineData[s.sid]) dlvOpenLine(s.sid); } catch (e) { } }

    /* ── 17. SVG CONNECTIONS (no midpoint numbers) ────────*/
    function dlvUpdateConn() {
        if (!DLV.showConn) return;
        var svg = _$('dlvSvg'); if (!svg) return;
        Array.from(svg.children).forEach(function (c) { if (c.tagName.toLowerCase() !== 'defs') svg.removeChild(c); });
        var canvas = _$('dlvCanvas'); if (canvas) { var w = canvas.scrollWidth, h = canvas.scrollHeight; svg.setAttribute('width', w); svg.setAttribute('height', h); svg.setAttribute('viewBox', '0 0 ' + w + ' ' + h); }
        var units = Array.from(document.querySelectorAll('#dlvCanvas .dlv-unit')); if (units.length < 2) return;
        for (var i = 0; i < units.length - 1; i++) {
            var a = units[i], b = units[i + 1];
            var p1 = { x: (parseInt(a.style.left) || 0) + 42, y: (parseInt(a.style.top) || 0) + 59 };
            var p2 = { x: (parseInt(b.style.left) || 0) + 42, y: (parseInt(b.style.top) || 0) + 59 };
            var aO = a.classList.contains('is-open'), bO = b.classList.contains('is-open'), hot = aO || bO;
            var clr = hot ? '#ef4444' : '#10b981', sw = hot ? '3' : '2.2', opa = hot ? '.85' : '.55';
            var bez = _cubic(p1, p2);
            if (hot) { var glow = _se('path'); glow.setAttribute('d', bez.d); glow.setAttribute('stroke', '#ef4444'); glow.setAttribute('stroke-width', '7'); glow.setAttribute('stroke-opacity', '.1'); glow.setAttribute('fill', 'none'); glow.setAttribute('stroke-linecap', 'round'); svg.appendChild(glow); }
            var path = _se('path'); path.setAttribute('d', bez.d); path.setAttribute('stroke', clr); path.setAttribute('stroke-width', sw); path.setAttribute('stroke-opacity', opa); path.setAttribute('fill', 'none'); path.setAttribute('stroke-linecap', 'round'); path.setAttribute('marker-end', 'url(#m' + (hot ? 'R' : 'G') + ')');
            if (hot) { path.setAttribute('stroke-dasharray', '8 4'); var anim = _se('animate'); anim.setAttribute('attributeName', 'stroke-dashoffset'); anim.setAttribute('values', '24;0'); anim.setAttribute('dur', '0.7s'); anim.setAttribute('repeatCount', 'indefinite'); path.appendChild(anim); }
            svg.appendChild(path);
            var dot = _se('circle'); dot.setAttribute('cx', p1.x); dot.setAttribute('cy', p1.y); dot.setAttribute('r', '4.5'); dot.setAttribute('fill', clr); dot.setAttribute('fill-opacity', '.75'); svg.appendChild(dot);
        }
    }
    function _se(tag) { return document.createElementNS('http://www.w3.org/2000/svg', tag); }
    function _cubic(p1, p2) { var ang = Math.atan2(p2.y - p1.y, p2.x - p1.x), dist = Math.hypot(p2.x - p1.x, p2.y - p1.y), t = Math.min(dist * .38, 90); var c1 = { x: p1.x + Math.cos(ang) * t, y: p1.y + Math.sin(ang) * t }, c2 = { x: p2.x - Math.cos(ang) * t, y: p2.y - Math.sin(ang) * t }; return { d: 'M ' + p1.x + ',' + p1.y + ' C ' + c1.x + ',' + c1.y + ' ' + c2.x + ',' + c2.y + ' ' + p2.x + ',' + p2.y }; }

    /* ── 18. OPEN PANELS MODAL ───────────────────────────*/
    function dlvShowOpenModal() {
        var list = []; Object.keys(DLV.lineData).forEach(function (sid) { var e = DLV.lineData[sid]; (e.panels || []).forEach(function (p) { if (p.status === 1) list.push({ line: e.line || sid, station: p.station, panel_id: p.panel_id, opened: p.opened }); }); });
        var badge = _$('dlvOpenBadge'); if (badge) badge.textContent = list.length + ' panel';
        var html = '';
        if (!list.length) { html = '<div class="dlv-no-data"><i class="bi bi-check-circle" style="color:var(--success);opacity:1;font-size:36px"></i><p style="color:var(--success);font-weight:700;margin-top:6px">All panel closed.</p></div>'; }
        else { html = '<div style="overflow-x:auto"><table class="dlv-tbl"><thead><tr><th>Line</th><th>Station</th><th>Panel ID</th><th>Last Opened</th></tr></thead><tbody>'; list.forEach(function (p) { html += '<tr class="row-open"><td><span class="dlv-line-tag">' + _e(p.line) + '</span></td><td>' + _e(p.station) + '</td><td><span class="dlv-pid">' + _e(p.panel_id) + '</span></td><td class="dlv-time">' + _e(p.opened) + '</td></tr>'; }); html += '</tbody></table></div>'; }
        _$('dlvOpenBody').innerHTML = html; _$('dlvOpenBg').classList.add('active'); document.body.style.overflow = 'hidden';
    }
    function dlvCloseOpenModal() { _$('dlvOpenBg').classList.remove('active'); document.body.style.overflow = ''; }
    _$('dlvOpenBg').addEventListener('click', function (e) { if (e.target === this) dlvCloseOpenModal(); });

    /* ── 19. UTILS ────────────────────────────────────────*/
    function _ctr(id, target) { var el = _$(id); if (!el) return; var cur = parseInt(el.textContent, 10) || 0; if (cur === target) return; var dir = target > cur ? 1 : -1, step = Math.max(1, Math.ceil(Math.abs(target - cur) / 10)), n = 0, t = setInterval(function () { cur = Math.min(Math.max(cur + dir * step, Math.min(cur, target)), Math.max(cur, target)); el.textContent = cur; if (cur === target || ++n > 25) clearInterval(t); }, 28); }
    function _openPill(c) { var p = _$('dlvOpenPill'); if (p) { if (c > 0) p.classList.add('has-open'); else p.classList.remove('has-open'); } }
    function _now() { var n = new Date(), p = function (x) { return String(x).padStart(2, '0') }; return p(n.getHours()) + ':' + p(n.getMinutes()) + ':' + p(n.getSeconds()); }
    function _$(id) { return document.getElementById(id); }
    function _e(s) { if (s == null) return '-'; return String(s).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;'); }

    /* ── 20. BOOT ─────────────────────────────────────────*/
    dlvInit();
</script>
</body>
</html>
