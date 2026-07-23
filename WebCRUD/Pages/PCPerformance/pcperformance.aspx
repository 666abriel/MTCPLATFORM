<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="pcperformance.aspx.vb"
    Inherits="WebCRUD.PCPerformance" ClientIDMode="Static" EnableEventValidation="false" %>
<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
<title>PC Performance Monitor</title>
<script>(function () { var t = localStorage.getItem('mfg-theme') || 'light', h = document.documentElement; h.setAttribute('data-theme', t); h.style.background = t === 'dark' ? '#0a0f1e' : '#f0f4f8'; h.style.colorScheme = t === 'dark' ? 'dark' : 'light'; })();</script>
<link href="../../Assets/css/bootstrap.min.css" rel="stylesheet"/>
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons/font/bootstrap-icons.css"/>
<link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@300;400;500;600;700;800&family=Syne:wght@700;800&family=JetBrains+Mono:wght@400;500&display=swap" rel="stylesheet"/>
<link rel="stylesheet" href="../../Assets/css/mfg-theme.css"/>
<style>
/*══════════════════════════════════════════════════════════
  PC Performance Monitor v2
  Dashboard → Line Cards → Line Canvas → PC Detail
══════════════════════════════════════════════════════════*/
*,*::before,*::after{box-sizing:border-box}
html,body{transition:background .25s,color .25s!important;font-family:var(--font)}
.hw{padding:12px 14px 24px}.sec{margin-bottom:12px}
.pc-theme-btn{display:inline-flex;align-items:center;justify-content:center;width:32px;height:32px;background:var(--bg-surface2);border:1px solid var(--border);border-radius:var(--r-sm);cursor:pointer;color:var(--tx-sec);font-size:14px;transition:all .2s}
.pc-theme-btn:hover{background:var(--accent);color:#0f172a;border-color:var(--accent);transform:rotate(22deg)}
[data-theme="dark"] .pc-theme-btn{color:#f59e0b}[data-theme="dark"] .pc-theme-btn:hover{background:#f59e0b;border-color:#f59e0b;color:#0f172a}
.pc-chip{display:inline-flex;align-items:center;gap:5px;font-size:11.5px;color:var(--tx-muted);background:var(--bg-surface2);border:1px solid var(--border);padding:3px 10px;border-radius:100px}
.pc-chip i{color:var(--accent)}.pc-chip.polling i{animation:pcSpin .6s linear infinite}
@keyframes pcSpin{to{transform:rotate(360deg)}}
@keyframes pcBlink{0%,100%{opacity:1}50%{opacity:.2}}

/*── STAT STRIP ───────────────────────────────────────────*/
.pc-stat-strip{background:var(--bg-dark-hdr);border-radius:var(--r-lg);padding:14px 20px;border:1px solid rgba(0,212,170,.15);display:flex;align-items:center;justify-content:space-between;gap:16px;flex-wrap:wrap;position:relative;overflow:hidden}
.pc-stat-strip::before{content:'';position:absolute;inset:0;pointer-events:none;background:radial-gradient(ellipse 60% 100% at 90% 50%,rgba(0,212,170,.06) 0%,transparent 70%)}
.pc-strip-left{display:flex;flex-direction:column;gap:2px;position:relative;z-index:1}
.pc-strip-tag{font-size:9px;font-weight:700;letter-spacing:2.5px;text-transform:uppercase;color:var(--accent);font-family:var(--font-mono)}
.pc-strip-title{font-family:'Syne',sans-serif;font-size:clamp(16px,2.5vw,22px);font-weight:800;color:#fff;letter-spacing:-.5px;line-height:1}
.pc-strip-title span{background:linear-gradient(90deg,var(--accent),var(--accent-2));-webkit-background-clip:text;-webkit-text-fill-color:transparent}
.pc-strip-clock{font-size:10.5px;color:#475569;font-family:var(--font-mono);letter-spacing:.5px;margin-top:2px}
.pc-live-dot{display:inline-block;width:6px;height:6px;border-radius:50%;background:var(--accent);margin-right:4px;animation:pcBlink 2s ease-in-out infinite}
.pc-stats-row{display:flex;gap:8px;flex-wrap:wrap;position:relative;z-index:1}
.pc-stat-pill{background:rgba(255,255,255,.05);border:1px solid rgba(255,255,255,.09);border-radius:var(--r-md);padding:8px 14px;text-align:center;min-width:80px;backdrop-filter:blur(6px);transition:all .2s}
.pc-sv{font-size:20px;font-weight:700;line-height:1;font-family:var(--font-mono)}.pc-sv.c0{color:var(--accent)}.pc-sv.cH{color:#10b981}.pc-sv.cW{color:#f59e0b}.pc-sv.cC{color:#ef4444}
.pc-sl{font-size:8.5px;color:#94a3b8;text-transform:uppercase;letter-spacing:.8px;margin-top:2px}
.pc-stat-pill.clk{cursor:pointer}.pc-stat-pill.clk:hover{transform:translateY(-1px);box-shadow:0 4px 14px rgba(0,0,0,.3)}

/*── FILTER BAR ───────────────────────────────────────────*/
.pc-filter-bar{display:flex;align-items:center;gap:10px;flex-wrap:wrap;background:var(--bg-surface);border:1px solid var(--border);border-radius:var(--r-md);padding:8px 14px}
.pc-fb-left{display:flex;align-items:center;gap:8px;flex:1;min-width:200px}
.pc-fb-right{display:flex;align-items:center;gap:8px;flex-shrink:0}
.pc-fb-search{display:flex;align-items:center;gap:7px;flex:1;background:var(--bg-surface2);border:1px solid var(--border);border-radius:var(--r-sm);padding:5px 10px;transition:border-color .2s,box-shadow .2s}
.pc-fb-search:focus-within{border-color:var(--accent);box-shadow:0 0 0 3px rgba(0,212,170,.1)}
.pc-fb-search i{color:var(--tx-muted);font-size:12px;flex-shrink:0}
.pc-fb-search input{border:none;outline:none;background:transparent;font-family:var(--font);font-size:12px;color:var(--tx-pri);width:100%}
.pc-fb-search input::placeholder{color:var(--tx-muted)}
.pc-fb-sel{background:var(--bg-surface2);border:1px solid var(--border);border-radius:var(--r-sm);padding:5px 28px 5px 10px;font-size:12px;color:var(--tx-pri);font-family:var(--font);cursor:pointer;outline:none;appearance:none;-webkit-appearance:none;background-image:url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='12' height='12' fill='%2364748b' viewBox='0 0 16 16'%3E%3Cpath d='M7.247 11.14 2.451 5.658C1.885 5.013 2.345 4 3.204 4h9.592a1 1 0 0 1 .753 1.659l-4.796 5.48a1 1 0 0 1-1.506 0z'/%3E%3C/svg%3E");background-repeat:no-repeat;background-position:calc(100% - 8px) center}
.pc-fb-sel:focus{border-color:var(--accent)}
.pc-filter-btn{display:inline-flex;align-items:center;gap:5px;background:var(--bg-surface2);border:1px solid var(--border);border-radius:var(--r-sm);padding:5px 11px;font-size:11.5px;font-weight:600;color:var(--tx-sec);cursor:pointer;font-family:var(--font);white-space:nowrap}
.pc-filter-btn i{color:var(--accent)}

/*══ LINE CARDS (dashboard) ═══════════════════════════════*/
.pc-grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(280px,1fr));gap:14px}
.pcl-card{background:var(--bg-surface);border:1px solid var(--border);border-radius:var(--r-lg);overflow:hidden;cursor:pointer;transition:transform .18s,box-shadow .18s,border-color .18s;box-shadow:var(--sh-sm);display:flex;flex-direction:column}
.pcl-card:hover{transform:translateY(-2px);box-shadow:var(--sh-md)}
.pcl-card.st-healthy{border-top:3px solid #10b981}
.pcl-card.st-warning{border-top:3px solid #f59e0b}
.pcl-card.st-critical{border-left:3px solid #ef4444;animation:pcCritPulse 2.5s ease-in-out infinite}
.pcl-card.st-critical:hover{box-shadow:0 6px 24px rgba(239,68,68,.15)}
@keyframes pcCritPulse{0%,100%{box-shadow:0 0 0 0 rgba(239,68,68,.15)}50%{box-shadow:0 0 0 4px rgba(239,68,68,0)}}
/* Card header */
.pcl-hdr{display:flex;align-items:center;gap:10px;padding:13px 14px 11px;border-bottom:1px solid var(--border)}
.pcl-icon{width:32px;height:32px;border-radius:7px;display:flex;align-items:center;justify-content:center;font-size:15px;flex-shrink:0}
.pcl-card.st-healthy .pcl-icon{background:rgba(16,185,129,.1);color:#10b981}
.pcl-card.st-warning  .pcl-icon{background:rgba(245,158,11,.1);color:#f59e0b}
.pcl-card.st-critical .pcl-icon{background:rgba(239,68,68,.1);color:#ef4444}
.pcl-name{flex:1;font-size:15px;font-weight:800;color:var(--tx-pri);font-family:var(--font);overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
.pcl-count{background:var(--bg-surface2);border:1px solid var(--border);border-radius:100px;font-size:10.5px;font-weight:700;padding:2px 8px;color:var(--tx-sec);font-family:var(--font-mono);flex-shrink:0}
/* Status row */
.pcl-status-row{display:flex;gap:6px;padding:9px 14px;flex-wrap:wrap}
.pcl-sr{display:inline-flex;align-items:center;gap:4px;font-size:11px;font-weight:600;padding:2px 8px;border-radius:100px}
.pcl-sr.ok  {background:rgba(16,185,129,.1);color:#10b981;border:1px solid rgba(16,185,129,.2)}
.pcl-sr.warn{background:rgba(245,158,11,.1);color:#f59e0b;border:1px solid rgba(245,158,11,.2)}
.pcl-sr.crit{background:rgba(239,68,68,.1); color:#ef4444;border:1px solid rgba(239,68,68,.2)}
/* Station tags */
.pcl-stations{flex:1;padding:0 14px 10px;display:flex;flex-wrap:wrap;gap:5px;min-height:34px;align-content:flex-start}
.pctl-tag{font-size:10.5px;font-weight:600;padding:2px 9px;border-radius:5px;font-family:var(--font-mono);letter-spacing:.2px}
.pctl-tag.ok  {background:rgba(0,212,170,.1);color:#0d9488;border:1px solid rgba(0,212,170,.2)}
[data-theme="dark"] .pctl-tag.ok{color:var(--accent)}
.pctl-tag.warn{background:rgba(245,158,11,.1);color:#f59e0b;border:1px solid rgba(245,158,11,.2)}
.pctl-tag.crit{background:rgba(239,68,68,.1); color:#ef4444;border:1px solid rgba(239,68,68,.2)}
/* Card footer */
.pcl-footer{padding:9px 14px;border-top:1px solid var(--border);background:var(--bg-surface2);display:flex;justify-content:flex-end}
.pcl-vd{display:inline-flex;align-items:center;gap:5px;font-size:11.5px;font-weight:600;color:var(--accent);transition:gap .15s}
.pcl-vd:hover{gap:8px}
.pc-no-cards{grid-column:1/-1;text-align:center;padding:60px 24px;color:var(--tx-muted)}
.pc-no-cards i{font-size:48px;display:block;margin-bottom:12px;opacity:.25}
.pc-error-box{background:rgba(239,68,68,.07);border:1px solid rgba(239,68,68,.28);border-radius:var(--r-md);padding:12px 16px;color:var(--danger);font-size:13px;font-weight:600;display:flex;align-items:flex-start;gap:10px;margin-bottom:12px}

/*══ LINE CANVAS MODAL (z-index 2000) ═════════════════════*/
.pclm-bg{display:none;position:fixed;inset:0;background:rgba(0,0,0,.6);z-index:2000;align-items:center;justify-content:center;backdrop-filter:blur(5px);padding:16px}
.pclm-bg.active{display:flex}
.pclm{background:var(--bg-surface);border:1px solid var(--border);border-radius:var(--r-lg);box-shadow:0 28px 80px rgba(0,0,0,.45);width:min(98vw,1280px);height:min(93vh,860px);display:flex;flex-direction:column;overflow:hidden;animation:pcMIn .25s cubic-bezier(0.23,1,0.32,1)}
@keyframes pcMIn{from{transform:translateY(22px) scale(.96);opacity:0}to{transform:none;opacity:1}}
/* Line modal header */
.pclm-hdr{background:linear-gradient(135deg,#0d1117,#161b22);padding:12px 18px;display:flex;align-items:center;gap:12px;flex-shrink:0;position:relative;overflow:hidden}
.pclm-hdr::after{content:'';position:absolute;bottom:0;left:-100%;right:-100%;height:2px;background:linear-gradient(90deg,transparent,var(--accent),transparent);animation:pcScan 3.5s ease-in-out infinite}
.pclm-hdr.alert::after{background:linear-gradient(90deg,transparent,#ef4444,transparent);animation:pcScan 1.8s ease-in-out infinite}
@keyframes pcScan{0%{transform:translateX(-100%)}100%{transform:translateX(100%)}}
.pclm-hdr-icon{width:40px;height:40px;border-radius:9px;flex-shrink:0;display:flex;align-items:center;justify-content:center;font-size:18px;transition:background .4s,color .4s}
.pclm-hdr-icon.st-healthy{background:rgba(16,185,129,.15);color:#10b981}
.pclm-hdr-icon.st-warning{background:rgba(245,158,11,.15);color:#f59e0b}
.pclm-hdr-icon.st-critical{background:rgba(239,68,68,.15);color:#ef4444;animation:pcBlink 1.5s ease-in-out infinite}
.pclm-hdr-info{flex:1;min-width:0}
.pclm-hdr-name{font-family:var(--font),sans-serif;font-size:18px;font-weight:800;color:#e2e8f0;letter-spacing:-.3px;line-height:1}
.pclm-hdr-sub{font-size:10.5px;color:#cbd5e1;margin-top:3px;font-family:var(--font-mono)}
.pclm-hdr-kpis{display:flex;gap:12px;flex-shrink:0}
.pclmk{text-align:center;min-width:44px}.pclmk-v{font-size:17px;font-weight:700;font-family:var(--font-mono);line-height:1}.pclmk-l{font-size:8px;text-transform:uppercase;letter-spacing:.7px;color:#cbd5e1;margin-top:2px}
.pclm-close{display:inline-flex;align-items:center;justify-content:center;width:34px;height:34px;background:rgba(255,255,255,.07);border:1px solid rgba(255,255,255,.12);border-radius:7px;cursor:pointer;color:#94a3b8;font-size:16px;transition:all .15s;flex-shrink:0;line-height:1}
.pclm-close:hover{background:rgba(239,68,68,.2);border-color:rgba(239,68,68,.4);color:#ef4444}
/* Toolbar */
.pclm-toolbar{display:flex;align-items:center;gap:5px;flex-wrap:wrap;padding:7px 14px;border-bottom:1px solid rgba(255,255,255,.06);background:rgba(0,0,0,.1);flex-shrink:0}
[data-theme="light"] .pclm-toolbar{background:rgba(0,0,0,.03);border-bottom-color:var(--border)}
.pctb-sep{width:1px;height:16px;background:rgba(255,255,255,.1);margin:0 2px;flex-shrink:0}
[data-theme="light"] .pctb-sep{background:var(--border)}
.pctb-btn{display:inline-flex;align-items:center;gap:4px;background:rgba(255,255,255,.05);border:1px solid rgba(255,255,255,.1);border-radius:5px;padding:4px 10px;font-size:11px;font-weight:600;color:#94a3b8;cursor:pointer;font-family:var(--font);transition:all .15s;white-space:nowrap}
.pctb-btn:hover{background:rgba(255,255,255,.1);color:#e2e8f0}
.pctb-btn.active{background:rgba(0,212,170,.15);border-color:rgba(0,212,170,.35);color:var(--accent)}
.pctb-btn.done{background:rgba(0,212,170,.2)!important;border-color:rgba(0,212,170,.5)!important;color:var(--accent)!important;font-weight:700!important}
.pctb-mono{font-family:monospace;letter-spacing:.5px}
[data-theme="light"] .pctb-btn{background:var(--bg-surface2);border-color:var(--border);color:var(--tx-muted)}
[data-theme="light"] .pctb-btn:hover{background:var(--row-hover);color:var(--tx-pri)}
[data-theme="light"] .pctb-btn.active{background:rgba(0,212,170,.08);border-color:var(--accent);color:var(--accent)}
.pctb-edit-only{display:none!important}
.pclm-toolbar.tb-edit .pctb-edit-only{display:inline-flex!important}
.pclm-toolbar.tb-edit .pctb-hide-edit{display:none!important}
/* Edit hint */
.pclm-edit-hint{display:none;align-items:center;gap:8px;background:rgba(0,212,170,.07);border-bottom:1px solid rgba(0,212,170,.18);padding:5px 14px;font-size:11.5px;color:var(--accent);flex-shrink:0}
.pclm-edit-hint.visible{display:flex}
/* Canvas outer */
.pclm-canvas-outer{flex:1;overflow:auto;position:relative;scrollbar-width:thin;scrollbar-color:#334155 transparent}
.pclm-canvas-outer::-webkit-scrollbar{width:7px;height:7px}.pclm-canvas-outer::-webkit-scrollbar-thumb{background:#334155;border-radius:4px}
[data-theme="light"] .pclm-canvas-outer::-webkit-scrollbar-thumb{background:#cbd5e1}
.pclm-canvas{position:relative;min-width:700px;min-height:500px;padding:30px;transform-origin:0 0;background-image:radial-gradient(circle,rgba(71,85,105,.28) 1px,transparent 1px);background-size:20px 20px;background-position:10px 10px;transition:min-width .3s,min-height .3s}
[data-theme="light"] .pclm-canvas{background-image:radial-gradient(circle,rgba(148,163,184,.18) 1px,transparent 1px)}
.pclm-canvas.edit-mode{background-image:radial-gradient(circle,rgba(0,212,170,.3) 1.5px,transparent 1.5px)}
[data-theme="light"] .pclm-canvas.edit-mode{background-image:radial-gradient(circle,rgba(0,212,170,.2) 1.5px,transparent 1.5px)}
.pclm-svg{position:absolute;top:0;left:0;pointer-events:none;overflow:visible}
/* Zoom row */
.pclm-zoom-row{display:flex;align-items:center;justify-content:space-between;padding:6px 16px;border-top:1px solid var(--border);background:var(--bg-surface2);flex-shrink:0}
.pclm-zoom-info{font-size:10.5px;color:var(--tx-muted);font-family:var(--font-mono);display:flex;align-items:center;gap:8px}
.pclm-zoom-ctl{display:flex;align-items:center;gap:2px;background:var(--bg-surface);border:1px solid var(--border);border-radius:8px;padding:3px 5px}
.pclm-zoom-btn{width:26px;height:26px;display:flex;align-items:center;justify-content:center;border:none;background:none;cursor:pointer;font-size:14px;color:var(--tx-sec);border-radius:5px;transition:background .12s,color .12s;font-weight:700;line-height:1}
.pclm-zoom-btn:hover{background:var(--row-hover);color:var(--accent)}
.pclm-zoom-lbl{font-size:11px;font-weight:700;color:var(--tx-sec);font-family:monospace;min-width:38px;text-align:center;padding:0 2px}
.pclm-zoom-sep{width:1px;height:16px;background:var(--border);margin:0 2px}

/*══ PC UNIT IN CANVAS ════════════════════════════════════*/
.pcu{position:absolute;display:flex;flex-direction:column;align-items:center;gap:4px;cursor:pointer;width:90px;user-select:none;-webkit-user-select:none;transition:filter .18s}
.pcu.pcu-entering{animation:pcuIn .35s ease backwards}
@keyframes pcuIn{from{opacity:0;transform:translateY(14px) scale(.88)}to{opacity:1;transform:none}}
.pcu:hover .pcu-box{transform:scale(1.05)}
.pcu.pcu-dragging{cursor:grabbing!important;z-index:200;filter:drop-shadow(0 10px 24px rgba(0,0,0,.5))!important}
.pclm-canvas.edit-mode .pcu:not(.pcu-dragging){cursor:grab}
/* Box */
.pcu-box{width:120px;background:var(--bg-surface);border:2px solid var(--border);border-radius:10px;padding:8px 7px 7px;display:flex;flex-direction:column;gap:5px;transition:transform .18s,border-color .3s,box-shadow .3s;box-shadow:0 2px 8px rgba(0,0,0,.15)}
.pcu.st-healthy .pcu-box{border-color:rgba(16,185,129,.4);box-shadow:0 2px 8px rgba(16,185,129,.1)}
.pcu.st-warning  .pcu-box{border-color:rgba(245,158,11,.4);box-shadow:0 2px 8px rgba(245,158,11,.1)}
.pcu.st-critical .pcu-box{border-color:rgba(239,68,68,.7);box-shadow:0 2px 12px rgba(239,68,68,.2);animation:pcCritPulse 2s infinite}
/* Screen area */
.pcu-screen{display:flex;align-items:center;justify-content:center;height:46px;border-radius:7px;font-size:24px;transition:background .3s,color .3s}
.pcu.st-healthy .pcu-screen{background:rgba(16,185,129,.1);color:#10b981}
.pcu.st-warning  .pcu-screen{background:rgba(245,158,11,.1);color:#f59e0b}
.pcu.st-critical .pcu-screen{background:rgba(239,68,68,.1);color:#ef4444}
.pcu.st-critical .pcu-screen i{animation:pcBlink 1.5s ease-in-out infinite}
/* Mini metric bars */
.pcu-bars{display:flex;flex-direction:column;gap:2.5px}
.pcu-bar-row{display:flex;align-items:center;gap:3px}
.pcu-bar-lbl{font-size:7px;color:#64748b;width:22px;font-family:monospace;font-weight:700;flex-shrink:0}
.pcu-bar-wrap{flex:1;height:4px;background:rgba(51,65,85,.4);border-radius:100px;overflow:hidden}
[data-theme="light"] .pcu-bar-wrap{background:rgba(148,163,184,.25)}
.pcu-bar-fill{height:100%;border-radius:100px;transition:width .5s ease,background .3s}
/* LED + labels */
.pcu-led-row{display:flex;align-items:center;gap:3px;font-size:8px;font-weight:800;font-family:monospace;letter-spacing:.3px}
.pcu.st-healthy .pcu-led-row{color:#10b981}.pcu.st-warning .pcu-led-row{color:#f59e0b}.pcu.st-critical .pcu-led-row{color:#ef4444}
.pcu-led-dot{width:7px;height:7px;border-radius:50%;flex-shrink:0}
.pcu.st-healthy .pcu-led-dot{background:#10b981;box-shadow:0 0 4px #10b981}
.pcu.st-warning  .pcu-led-dot{background:#f59e0b;box-shadow:0 0 4px #f59e0b}
.pcu.st-critical .pcu-led-dot{background:#ef4444;box-shadow:0 0 5px #ef4444;animation:pcBlink 1s ease-in-out infinite}
.pcu-host{font-size:9px;font-weight:700;color:var(--tx-pri);text-align:center;font-family:monospace;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;max-width:88px}
.pcu-station{font-size:8px;color:var(--tx-muted);text-align:center;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;max-width:88px}

/*══ PC DETAIL MODAL (z-index 3000) ═══════════════════════*/
.pc-modal-bg{display:none;position:fixed;inset:0;background:rgba(0,0,0,.5);z-index:3000;align-items:center;justify-content:center;backdrop-filter:blur(4px);padding:16px}
.pc-modal-bg.active{display:flex}
.pc-modal{background:var(--bg-surface);border:1px solid var(--border);border-radius:var(--r-lg);box-shadow:0 28px 80px rgba(0,0,0,.45);width:min(98vw,1100px);height:min(93vh,800px);display:flex;flex-direction:column;overflow:hidden;animation:pcMIn .25s cubic-bezier(0.23,1,0.32,1)}
/* Modal header */
.pcm-hdr{background:linear-gradient(135deg,#0d1117,#161b22);padding:12px 18px;display:flex;align-items:center;gap:12px;flex-shrink:0;position:relative;overflow:hidden}
.pcm-hdr::after{content:'';position:absolute;bottom:0;left:-100%;right:-100%;height:2px;background:linear-gradient(90deg,transparent,var(--accent),transparent);animation:pcScan 3.5s ease-in-out infinite}
.pcm-hdr.alert::after{background:linear-gradient(90deg,transparent,#ef4444,transparent);animation:pcScan 1.8s ease-in-out infinite}
.pcm-hdr-icon{width:42px;height:42px;border-radius:10px;display:flex;align-items:center;justify-content:center;font-size:20px;flex-shrink:0;transition:background .4s,color .4s}
.pcm-hdr-icon.st-healthy{background:rgba(16,185,129,.15);color:#10b981}
.pcm-hdr-icon.st-warning{background:rgba(245,158,11,.15);color:#f59e0b}
.pcm-hdr-icon.st-critical{background:rgba(239,68,68,.15);color:#ef4444;animation:pcBlink 1.5s ease-in-out infinite}
.pcm-hdr-info{flex:1;min-width:0}
/* FIX: hostname bold, normal font */
.pcm-hdr-name{font-family:var(--font);font-size:18px;font-weight:800;color:#f1f5f9;letter-spacing:-.2px;line-height:1}
/* FIX: sub text bolder, white */
.pcm-hdr-sub{font-size:11px;color:#cbd5e1;font-weight:600;margin-top:3px;font-family:var(--font-mono)}
.pcm-hdr-badge{display:inline-flex;align-items:center;gap:4px;font-size:11px;font-weight:800;padding:4px 12px;border-radius:100px}
.pcm-hdr-badge.st-healthy{background:rgba(16,185,129,.15);color:#10b981;border:1px solid rgba(16,185,129,.3)}
.pcm-hdr-badge.st-warning{background:rgba(245,158,11,.15);color:#f59e0b;border:1px solid rgba(245,158,11,.3)}
.pcm-hdr-badge.st-critical{background:rgba(239,68,68,.15);color:#ef4444;border:1px solid rgba(239,68,68,.35)}
.pcm-close{display:inline-flex;align-items:center;justify-content:center;width:34px;height:34px;background:rgba(255,255,255,.07);border:1px solid rgba(255,255,255,.12);border-radius:7px;cursor:pointer;color:#94a3b8;font-size:16px;transition:all .15s;flex-shrink:0;line-height:1}
.pcm-close:hover{background:rgba(239,68,68,.2);border-color:rgba(239,68,68,.4);color:#ef4444}
.pcm-body{flex:1;overflow-y:auto;overflow-x:hidden;scrollbar-width:thin;scrollbar-color:#334155 transparent}
.pcm-body::-webkit-scrollbar{width:5px}.pcm-body::-webkit-scrollbar-thumb{background:#334155;border-radius:3px}
/* Gauges */
.pcm-gauges{display:grid;grid-template-columns:repeat(4,1fr);gap:0;border-bottom:1px solid var(--border)}
@media(max-width:600px){.pcm-gauges{grid-template-columns:repeat(2,1fr)}}
.pcg{padding:18px 12px 14px;display:flex;flex-direction:column;align-items:center;gap:8px;border-right:1px solid var(--border)}
.pcg:last-child{border-right:none}
.pcg-svg{width:110px;height:110px;overflow:visible}
.gauge-bg-arc{fill:none;stroke-width:9;stroke-linecap:round;stroke-dasharray:179.07 59.69}
[data-theme="dark"]  .gauge-bg-arc{stroke:rgba(51,65,85,.5)}
[data-theme="light"] .gauge-bg-arc{stroke:rgba(200,210,220,.5)}
.gauge-val-arc{fill:none;stroke-width:9;stroke-linecap:round;stroke-dasharray:0 238.76}
.gauge-vtext{font-size:16px;font-weight:900;font-family:monospace;dominant-baseline:middle}
.gauge-ltext{font-size:9px;dominant-baseline:middle}
[data-theme="dark"]  .gauge-ltext{fill:#64748b}
[data-theme="light"] .gauge-ltext{fill:#94a3b8}
.pcg-meta{display:flex;flex-direction:column;align-items:center;gap:2px;width:100%}
.pcg-name{font-size:11px;font-weight:700;text-transform:uppercase;letter-spacing:.8px;color:var(--tx-muted);display:flex;align-items:center;gap:5px}
.pcg-name i{font-size:13px}
.pcg-detail{font-size:10px;color:var(--tx-muted);font-family:var(--font-mono);text-align:center}
.pcg.st-critical .pcg-svg{filter:drop-shadow(0 0 8px rgba(239,68,68,.3))}
.pcg.st-warning  .pcg-svg{filter:drop-shadow(0 0 6px rgba(245,158,11,.2))}
/* Usage */
.pcm-usage{display:grid;grid-template-columns:1fr 1fr;gap:0;border-bottom:1px solid var(--border)}
@media(max-width:600px){.pcm-usage{grid-template-columns:1fr}}
.pcu-block{padding:14px 18px;border-right:1px solid var(--border)}
.pcu-block:last-child{border-right:none}
.pcu-title{font-size:10px;font-weight:700;text-transform:uppercase;letter-spacing:.7px;color:var(--tx-muted);margin-bottom:8px;display:flex;align-items:center;gap:6px}
.pcu-title i{color:var(--accent);font-size:13px}
.pcu-values{display:flex;justify-content:space-between;align-items:baseline;margin-bottom:6px}
.pcu-used{font-size:22px;font-weight:800;font-family:var(--font-mono);color:var(--tx-pri)}
.pcu-total{font-size:11px;color:var(--tx-muted);font-family:var(--font-mono)}
.pcu-bar-wrap-m{height:8px;background:var(--bg-surface2);border-radius:100px;overflow:hidden;margin-bottom:5px}
.pcu-bar-m{height:100%;border-radius:100px;transition:width .7s cubic-bezier(0.23,1,0.32,1),background .4s}
.pcu-pct{font-size:10.5px;font-weight:600;font-family:var(--font-mono);text-align:right}
/* Chart — TALLER */
.pcm-chart-wrap{padding:16px 18px}
.pcm-chart-title{font-size:11px;font-weight:700;text-transform:uppercase;letter-spacing:.8px;color:var(--tx-muted);margin-bottom:10px;display:flex;align-items:center;justify-content:space-between}
.pcm-chart-title span{display:flex;align-items:center;gap:6px}.pcm-chart-title i{color:var(--accent)}
.pcm-chart-hint{font-size:9.5px;color:var(--tx-muted);font-weight:400;font-family:var(--font-mono)}
.pcm-chart-svg-wrap{width:100%;overflow:hidden;border-radius:var(--r-sm);background:var(--bg-surface2);border:1px solid var(--border)}
.pcm-chart-svg{width:100%;height:200px;display:block}   /* ← increased from 120px */
.pcm-legend{display:flex;gap:14px;flex-wrap:wrap;margin-top:8px}
.pcm-leg-item{display:flex;align-items:center;gap:5px;font-size:10.5px;color:var(--tx-muted);font-family:var(--font-mono)}
.pcm-leg-dot{width:10px;height:10px;border-radius:50%;flex-shrink:0}
/* Footer */
.pcm-footer{padding:7px 18px;border-top:1px solid var(--border);display:flex;align-items:center;justify-content:space-between;font-size:10.5px;color:var(--tx-muted);flex-shrink:0;background:var(--bg-surface2);font-family:var(--font-mono)}

/*── ALERT MODAL ──────────────────────────────────────────*/
.pc-alert-modal-bg{display:none;position:fixed;inset:0;background:rgba(0,0,0,.55);z-index:4000;align-items:center;justify-content:center;backdrop-filter:blur(4px)}
.pc-alert-modal-bg.active{display:flex}
.pc-alert-modal{background:var(--bg-surface);border:1px solid var(--border);border-radius:var(--r-lg);box-shadow:var(--sh-lg);width:min(93vw,720px);max-height:85vh;display:flex;flex-direction:column;overflow:hidden;animation:pcMIn .22s ease}
.pcam-hdr{display:flex;align-items:center;justify-content:space-between;padding:14px 20px;border-bottom:1px solid var(--border);background:var(--bg-surface2)}
.pcam-close{background:none;border:none;cursor:pointer;color:var(--tx-muted);font-size:15px;padding:4px 7px;border-radius:var(--r-sm);line-height:1;transition:color .15s,background .15s}
.pcam-close:hover{color:var(--danger);background:rgba(239,68,68,.08)}
.pcam-body{overflow-y:auto;flex:1;padding:16px 20px}
.pca-tbl{width:100%;border-collapse:collapse;font-size:12.5px}
.pca-tbl thead th{background:var(--thead-bg);color:var(--tx-muted);font-size:10px;font-weight:700;text-transform:uppercase;letter-spacing:.05em;padding:8px 12px;border-bottom:2px solid var(--border);text-align:left;white-space:nowrap;position:sticky;top:0;z-index:1}
.pca-tbl tbody td{padding:8px 12px;border-bottom:1px solid var(--border);color:var(--tx-pri);vertical-align:middle}
.pca-tbl tbody tr:last-child td{border-bottom:none}.pca-tbl tbody tr:hover{background:var(--row-hover)}
.pca-tbl tbody tr.row-crit td{background:rgba(239,68,68,.06)!important}.pca-tbl tbody tr.row-warn td{background:rgba(245,158,11,.05)!important}
.pc-mono{font-family:var(--font-mono);font-size:11.5px;font-weight:600}
.pc-badge{display:inline-flex;align-items:center;gap:3px;padding:2px 8px;border-radius:100px;font-size:10px;font-weight:800}
.pc-badge.healthy{background:rgba(16,185,129,.1);color:#10b981;border:1px solid rgba(16,185,129,.2)}
.pc-badge.warning{background:rgba(245,158,11,.1);color:#f59e0b;border:1px solid rgba(245,158,11,.2)}
.pc-badge.critical{background:rgba(239,68,68,.1);color:#ef4444;border:1px solid rgba(239,68,68,.25)}
@media(max-width:680px){.pc-grid{grid-template-columns:1fr}}
@media(max-width:480px){.hw{padding:8px}.pclm-canvas{padding:16px}}
</style>
</head>
<body>
<form id="form1" runat="server">
<asp:ScriptManager ID="SM1" runat="server" EnablePageMethods="true"/>
<iframe src="../../Controls/header.aspx" class="header-frame" id="headerFrame" style="display:none"></iframe>
<asp:HiddenField ID="hfPCData" runat="server"/>
<span id="srvTotal"    style="display:none"><asp:Literal ID="litTotal"    runat="server">0</asp:Literal></span>
<span id="srvHealthy"  style="display:none"><asp:Literal ID="litHealthy"  runat="server">0</asp:Literal></span>
<span id="srvWarning"  style="display:none"><asp:Literal ID="litWarning"  runat="server">0</asp:Literal></span>
<span id="srvCritical" style="display:none"><asp:Literal ID="litCritical" runat="server">0</asp:Literal></span>
<asp:Panel ID="pnlError" runat="server" Visible="false">
  <div class="hw" style="padding-bottom:0"><div class="pc-error-box"><i class="bi bi-exclamation-triangle-fill"></i><div><strong>Database Error</strong><br/><asp:Literal ID="litErrMsg" runat="server"/></div></div></div>
</asp:Panel>

<%-- ═══════ DASHBOARD (Line Category View) ═══════════════ --%>
<div id="pcDash" class="hw">

        <!-- LS-HERO -->
<div class="ls-hero">
    <div class="ls-hero-left">
        <div class="ls-hero-tag">Manufacturing · IIOT</div>
        <div class="ls-hero-title">PC <span>Performance</span></div>
        <div id="dbgHeroTime">Ready</div>
    </div>
    <div class="breadcrumb-actions">
        <div class="pc-stat-pill"><div class="pc-sv c0" id="uiTotal">0</div><div class="pc-sl">Total</div></div>
        <div class="pc-stat-pill clk" onclick="pcFilterStatus('healthy')"><div class="pc-sv cH" id="uiHealthy">0</div><div class="pc-sl">Healthy</div></div>
        <div class="pc-stat-pill clk" onclick="pcFilterStatus('warning')"><div class="pc-sv cW" id="uiWarning">0</div><div class="pc-sl">Warning</div></div>
        <div class="pc-stat-pill clk" onclick="pcShowAlerts()"><div class="pc-sv cC" id="uiCritical">0</div><div class="pc-sl">Critical</div></div>
    </div>
</div>

  <div class="pc-filter-bar sec">
    <div class="pc-fb-left">
      <button type="button" class="pc-filter-btn"><i class="bi bi-funnel-fill"></i> FILTER</button>
      <div class="pc-fb-search"><i class="bi bi-search"></i><input type="text" id="pcFbQ" placeholder="Search line, station, hostname..." oninput="pcFilter()"/></div>
    </div>
    <div class="pc-fb-right">
      <select class="pc-fb-sel" id="pcFbStat" onchange="pcFilter()">
        <option value="">All Status</option><option value="healthy">Healthy</option><option value="warning">Warning</option><option value="critical">Critical</option>
      </select>
    </div>
  </div>
  <div class="pc-grid" id="pcGrid"></div>
</div>

<%-- ═══════ LINE CANVAS MODAL (z-index 2000) ══════════════ --%>
<div class="pclm-bg" id="pclmBg">
  <div class="pclm" id="pclmModal">
    <div class="pclm-hdr" id="pclmHdr">
      <div class="pclm-hdr-icon st-healthy" id="pclmIcon"><i class="bi bi-diagram-3-fill"></i></div>
      <div class="pclm-hdr-info">
        <div class="pclm-hdr-name" id="pclmName">—</div>
        <div class="pclm-hdr-sub" id="pclmSub">—</div>
      </div>
      <div class="pclm-hdr-kpis">
        <div class="pclmk"><div class="pclmk-v" id="lmkT" style="color:var(--accent-2)">0</div><div class="pclmk-l">Total</div></div>
        <div class="pclmk"><div class="pclmk-v" id="lmkH" style="color:#10b981">0</div><div class="pclmk-l">Healthy</div></div>
        <div class="pclmk"><div class="pclmk-v" id="lmkW" style="color:#f59e0b">0</div><div class="pclmk-l">Warn</div></div>
        <div class="pclmk"><div class="pclmk-v" id="lmkC" style="color:#ef4444">0</div><div class="pclmk-l">Crit</div></div>
      </div>
      <button type="button" class="pclm-close" onclick="pclmClose()"><i class="bi bi-x-lg"></i></button>
    </div>
    <div class="pclm-toolbar" id="pclmToolbar">
      <button type="button" class="pctb-btn" id="pclmEditBtn" onclick="pclmToggleEdit()"><i class="bi bi-pencil-square"></i> <span id="pclmEditLbl">Edit</span></button>
      <button type="button" class="pctb-btn active" id="pclmConnBtn" onclick="pclmToggleConn()"><i class="bi bi-bezier2"></i> Lines</button>
      <span class="pctb-sep pctb-edit-only"></span>
      <button type="button" class="pctb-btn pctb-mono pctb-edit-only" data-ppreset="i-h" onclick="pclmPreset('i-h')">I↔</button>
      <button type="button" class="pctb-btn pctb-mono pctb-edit-only" data-ppreset="i-v" onclick="pclmPreset('i-v')">I↕</button>
      <button type="button" class="pctb-btn pctb-mono pctb-edit-only" data-ppreset="l"   onclick="pclmPreset('l')">L</button>
      <button type="button" class="pctb-btn pctb-mono pctb-edit-only" data-ppreset="u"   onclick="pclmPreset('u')">U</button>
      <span class="pctb-sep pctb-edit-only"></span>
      <button type="button" class="pctb-btn pctb-edit-only" onclick="pclmRotate90()"><i class="bi bi-arrow-clockwise"></i> 90°</button>
      <button type="button" class="pctb-btn active pctb-edit-only" id="pclmSnapBtn" onclick="pclmToggleSnap()"><i class="bi bi-grid-3x3"></i> Snap</button>
      <button type="button" class="pctb-btn pctb-edit-only" onclick="pclmResetLayout()"><i class="bi bi-arrow-counterclockwise"></i></button>
      <button type="button" class="pctb-btn done pctb-edit-only" onclick="pclmToggleEdit()">✓ Done</button>
    </div>
    <div class="pclm-edit-hint" id="pclmEditHint"><i class="bi bi-arrows-move"></i> Drag PC untuk reposisi &nbsp;·&nbsp; <span id="pclmSnapHint" style="font-size:10.5px;opacity:.65">Snap 20px aktif</span></div>
    <div class="pclm-canvas-outer" id="pclmCanvasOuter">
      <div class="pclm-canvas" id="pclmCanvas">
        <svg class="pclm-svg" id="pclmSvg" xmlns="http://www.w3.org/2000/svg">
          <defs>
            <marker id="pmG" markerWidth="9" markerHeight="7" refX="8" refY="3.5" orient="auto" markerUnits="strokeWidth"><polygon points="0,0 9,3.5 0,7" fill="#10b981" opacity=".9"/></marker>
            <marker id="pmR" markerWidth="9" markerHeight="7" refX="8" refY="3.5" orient="auto" markerUnits="strokeWidth"><polygon points="0,0 9,3.5 0,7" fill="#ef4444" opacity=".9"/></marker>
            <marker id="pmW" markerWidth="9" markerHeight="7" refX="8" refY="3.5" orient="auto" markerUnits="strokeWidth"><polygon points="0,0 9,3.5 0,7" fill="#f59e0b" opacity=".9"/></marker>
          </defs>
        </svg>
      </div>
    </div>
    <div class="pclm-zoom-row">
      <div class="pclm-zoom-info"><span id="pclmFootLine"><i class="bi bi-diagram-3"></i> —</span></div>
      <div class="pclm-zoom-ctl">
        <button type="button" class="pclm-zoom-btn" onclick="pclmZoomOut()"><i class="bi bi-dash-lg"></i></button>
        <span class="pclm-zoom-lbl" id="pclmZoomLbl">100%</span>
        <span class="pclm-zoom-sep"></span>
        <button type="button" class="pclm-zoom-btn" onclick="pclmZoomIn()"><i class="bi bi-plus-lg"></i></button>
        <span class="pclm-zoom-sep"></span>
        <button type="button" class="pclm-zoom-btn" onclick="pclmZoomReset()" style="font-size:12px"><i class="bi bi-fullscreen-exit"></i></button>
      </div>
    </div>
  </div>
</div>

<%-- ═══════ PC DETAIL MODAL (z-index 3000) ════════════════ --%>
<div class="pc-modal-bg" id="pcModalBg">
  <div class="pc-modal">
    <div class="pcm-hdr" id="pcmHdr">
      <div class="pcm-hdr-icon st-healthy" id="pcmIcon"><i class="bi bi-pc-display-horizontal"></i></div>
      <div class="pcm-hdr-info">
        <div class="pcm-hdr-name" id="pcmName">—</div>
        <div class="pcm-hdr-sub"  id="pcmSub">—</div>
      </div>
      <span class="pcm-hdr-badge st-healthy" id="pcmBadge">HEALTHY</span>
      <button type="button" class="pcm-close" onclick="pcCloseModal()"><i class="bi bi-x-lg"></i></button>
    </div>
    <div class="pcm-body">
      <div class="pcm-gauges">
        <div class="pcg" id="pcg_cpu">
          <svg class="pcg-svg" viewBox="0 0 100 100"><circle cx="50" cy="50" r="38" class="gauge-bg-arc" transform="rotate(135 50 50)"/><circle cx="50" cy="50" r="38" class="gauge-val-arc" id="garc_cpu" stroke="#10b981" transform="rotate(135 50 50)"/><text id="gval_cpu" class="gauge-vtext" x="50" y="46" text-anchor="middle" fill="#10b981">--%</text><text class="gauge-ltext" x="50" y="63" text-anchor="middle">CPU</text></svg>
          <div class="pcg-meta"><div class="pcg-name"><i class="bi bi-cpu-fill"></i> CPU Usage</div><div class="pcg-detail" id="gdtl_cpu">-- / --%</div></div>
        </div>
        <div class="pcg" id="pcg_ram">
          <svg class="pcg-svg" viewBox="0 0 100 100"><circle cx="50" cy="50" r="38" class="gauge-bg-arc" transform="rotate(135 50 50)"/><circle cx="50" cy="50" r="38" class="gauge-val-arc" id="garc_ram" stroke="#8b5cf6" transform="rotate(135 50 50)"/><text id="gval_ram" class="gauge-vtext" x="50" y="46" text-anchor="middle" fill="#8b5cf6">--%</text><text class="gauge-ltext" x="50" y="63" text-anchor="middle">RAM</text></svg>
          <div class="pcg-meta"><div class="pcg-name"><i class="bi bi-memory"></i> RAM Usage</div><div class="pcg-detail" id="gdtl_ram">-- GB / -- GB</div></div>
        </div>
        <div class="pcg" id="pcg_disk">
          <svg class="pcg-svg" viewBox="0 0 100 100"><circle cx="50" cy="50" r="38" class="gauge-bg-arc" transform="rotate(135 50 50)"/><circle cx="50" cy="50" r="38" class="gauge-val-arc" id="garc_disk" stroke="#06b6d4" transform="rotate(135 50 50)"/><text id="gval_disk" class="gauge-vtext" x="50" y="46" text-anchor="middle" fill="#06b6d4">--%</text><text class="gauge-ltext" x="50" y="63" text-anchor="middle">Disk</text></svg>
          <div class="pcg-meta"><div class="pcg-name"><i class="bi bi-hdd-fill"></i> Disk Usage</div><div class="pcg-detail" id="gdtl_disk">-- GB / -- GB</div></div>
        </div>
        <div class="pcg" id="pcg_temp">
          <svg class="pcg-svg" viewBox="0 0 100 100"><circle cx="50" cy="50" r="38" class="gauge-bg-arc" transform="rotate(135 50 50)"/><circle cx="50" cy="50" r="38" class="gauge-val-arc" id="garc_temp" stroke="#f97316" transform="rotate(135 50 50)"/><text id="gval_temp" class="gauge-vtext" x="50" y="46" text-anchor="middle" fill="#f97316">--°</text><text class="gauge-ltext" x="50" y="63" text-anchor="middle">TEMP</text></svg>
          <div class="pcg-meta"><div class="pcg-name"><i class="bi bi-thermometer-half"></i> Temperature</div><div class="pcg-detail" id="gdtl_temp">--°C / --°C</div></div>
        </div>
      </div>
      <div class="pcm-usage">
        <div class="pcu-block"><div class="pcu-title"><i class="bi bi-memory"></i> Memory (RAM)</div>
          <div class="pcu-values"><span class="pcu-used" id="pcu_ram_used">-- GB</span><span class="pcu-total" id="pcu_ram_total">/ -- GB</span></div>
          <div class="pcu-bar-wrap-m"><div class="pcu-bar-m" id="pcu_ram_bar" style="width:0%;background:#8b5cf6"></div></div>
          <div class="pcu-pct" id="pcu_ram_pct">0%</div>
        </div>
        <div class="pcu-block"><div class="pcu-title"><i class="bi bi-hdd-fill"></i> Storage (Disk)</div>
          <div class="pcu-values"><span class="pcu-used" id="pcu_disk_used">-- GB</span><span class="pcu-total" id="pcu_disk_total">/ -- GB</span></div>
          <div class="pcu-bar-wrap-m"><div class="pcu-bar-m" id="pcu_disk_bar" style="width:0%;background:#06b6d4"></div></div>
          <div class="pcu-pct" id="pcu_disk_pct">0%</div>
        </div>
      </div>
      <div class="pcm-chart-wrap">
        <div class="pcm-chart-title">
          <span><i class="bi bi-graph-up"></i> Resource Trend (last <span id="pcHistCount">0</span> readings)</span>
          <span class="pcm-chart-hint">Polling every 5 s</span>
        </div>
        <div class="pcm-chart-svg-wrap"><svg class="pcm-chart-svg" id="pcHistSvg" viewBox="0 0 500 200" preserveAspectRatio="none"></svg></div>
        <div class="pcm-legend">
          <div class="pcm-leg-item"><span class="pcm-leg-dot" style="background:#10b981"></span>CPU</div>
          <div class="pcm-leg-item"><span class="pcm-leg-dot" style="background:#8b5cf6"></span>RAM</div>
          <div class="pcm-leg-item"><span class="pcm-leg-dot" style="background:#06b6d4"></span>Disk</div>
          <div class="pcm-leg-item"><span class="pcm-leg-dot" style="background:#f97316"></span>Temp (% of limit)</div>
        </div>
      </div>
    </div>
    <div class="pcm-footer">
      <span><i class="bi bi-clock-history"></i> Last update: <span id="pcmUpdTime">—</span></span>
      <span style="display:flex;align-items:center;gap:5px"><i class="bi bi-arrow-repeat" style="color:var(--accent)"></i> Auto-refresh 5 s</span>
    </div>
  </div>
</div>

<%-- ═══════ ALERT MODAL ════════════════════════════════════ --%>
<div class="pc-alert-modal-bg" id="pcAlertBg">
  <div class="pc-alert-modal">
    <div class="pcam-hdr" style="background:rgba(239,68,68,.07);border-bottom:1px solid rgba(239,68,68,.2)">
      <div style="font-size:14px;font-weight:700;color:var(--danger);display:flex;align-items:center;gap:8px">
        <i class="bi bi-exclamation-triangle-fill" style="animation:pcBlink 1.2s infinite"></i>
        PC Performance Alerts <span id="pcAlertBadge" style="background:var(--danger);color:#fff;padding:2px 9px;border-radius:100px;font-size:10px;font-weight:700;margin-left:4px"></span>
      </div>
      <button type="button" class="pcam-close" onclick="pcCloseAlerts()"><i class="bi bi-x-lg"></i></button>
    </div>
    <div class="pcam-body" id="pcAlertBody"></div>
  </div>
</div>
</form>
<script src="../../Assets/js/bootstrap.bundle.min.js"></script>

<script>
    (function () { var f = document.getElementById('headerFrame'); if (f) window.addEventListener('load', function () { f.contentWindow && f.contentWindow.postMessage({ type: 'setHeaderInfo', title: 'PC Performance', icon: 'fas fa-display' }, '*'); }); })();
</script>
<script>
    /*══════════════════════════════════════════════════════════
      PC Performance Monitor v2 · Client JS
      Dashboard (Line Cards) → Line Canvas Modal → PC Detail
    ══════════════════════════════════════════════════════════*/

    /* ── THEME ─────────────────────────────────────────────*/
    var TK = 'mfg-theme';
    function _applyLocal(t) { var h = document.documentElement; if (h.getAttribute('data-theme') === t) return; h.setAttribute('data-theme', t); h.style.background = t === 'dark' ? '#0a0f1e' : '#f0f4f8'; h.style.colorScheme = t === 'dark' ? 'dark' : 'light'; }
    function pcApplyTheme(t) { _applyLocal(t); localStorage.setItem(TK, t); try { var f = _$('headerFrame'); if (f && f.contentWindow) f.contentWindow.postMessage({ type: 'themeChange', theme: t }, '*'); } catch (e) { } try { new BroadcastChannel('mfg-theme-channel').postMessage({ theme: t }); } catch (e) { } }
    function pcToggleTheme() { pcApplyTheme((localStorage.getItem(TK) || 'light') === 'dark' ? 'light' : 'dark'); }
    try { new BroadcastChannel('mfg-theme-channel').onmessage = function (e) { if (e.data && e.data.theme) _applyLocal(e.data.theme); }; } catch (e) { }
    window.addEventListener('storage', function (e) { if (e.key === TK && e.newValue) _applyLocal(e.newValue); });
    window.addEventListener('message', function (e) { if (e.data && e.data.type === 'themeChange' && e.data.theme) _applyLocal(e.data.theme); });

    /* ── CLOCK ──────────────────────────────────────────────*/
    (function tick() {
        var n = new Date(), p = function (x) { return String(x).padStart(2, '0') };
        var D = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'], M = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
        var cl = _$('pcClock'), dt = _$('pcDate');
        if (cl) cl.textContent = p(n.getHours()) + ':' + p(n.getMinutes()) + ':' + p(n.getSeconds());
        if (dt) dt.textContent = D[n.getDay()] + ', ' + n.getDate() + ' ' + M[n.getMonth()] + ' ' + n.getFullYear();
        setTimeout(tick, 1000);
    })();

    window.addEventListener('message', function (e) {

        if (e.data && e.data.type === 'setUserInfo') {

            var el = document.getElementById('dbgHeroTime');

            if (el) {
                el.setAttribute('data-user', e.data.user);
                el.setAttribute('data-role', e.data.role);
            }
        }

    });
    /* -- Hero clock -- */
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

    /* ── STATE ──────────────────────────────────────────────*/
    var PC = { data: [], prevData: [], selectedHost: null, selectedLine: null };
    var PC_HIST = {};
    const HIST_MAX = 50;
    /* Line canvas state */
    var PCL = { editMode: false, showConn: true, snapGrid: 20, zoom: 1 };
    const PCL_UW = 110, PCL_UH = 175, PCL_PX = 50, PCL_PY = 50;
    /* Gauge constants */
    const GR = 38, GC = 2 * Math.PI * GR, G_ARC = GC * .75, G_GAP = GC - G_ARC;
    /* Drag state (line canvas) */
    var _pclDrag = { on: false, el: null, sx: 0, sy: 0, ox: 0, oy: 0 };

    /* ── HELPERS ────────────────────────────────────────────*/
    function _pctOfLim(v, lim) { return lim > 0 ? (v / lim) * 100 : v; }
    function _metStatus(v, lim) { var p = _pctOfLim(v, lim); return p >= 85 ? 'critical' : p >= 60 ? 'warning' : 'healthy'; }
    function _pcStatus(pc) { var ss = ['cpu', 'ram', 'disk', 'temp'].map(function (k) { return _metStatus(pc[k], pc['l' + k]); }); return ss.indexOf('critical') >= 0 ? 'critical' : ss.indexOf('warning') >= 0 ? 'warning' : 'healthy'; }
    function _lineStatus(pcs) { if (pcs.some(function (p) { return _pcStatus(p) === 'critical'; })) return 'critical'; if (pcs.some(function (p) { return _pcStatus(p) === 'warning'; })) return 'warning'; return 'healthy'; }
    function _gaugeColor(pct) { if (pct >= .85) return '#ef4444'; if (pct >= .6) return '#f59e0b'; if (pct >= .4) return '#22c55e'; return '#10b981'; }
    function _metricBarColor(v, lim) { var p = _pctOfLim(v, lim); if (p >= 85) return '#ef4444'; if (p >= 60) return '#f59e0b'; return '#10b981'; }
    function _groupByLine(pcs) { var g = {}; pcs.forEach(function (pc) { var ln = pc.ln || 'Unknown'; if (!g[ln]) g[ln] = []; g[ln].push(pc); }); return g; }
    function _now() { var n = new Date(), p = function (x) { return String(x).padStart(2, '0') }; return p(n.getHours()) + ':' + p(n.getMinutes()) + ':' + p(n.getSeconds()); }
    function _$(id) { return document.getElementById(id); }
    function _e(s) { if (s == null) return '-'; return String(s).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;'); }
    function _ctr(id, target) { var el = _$(id); if (!el) return; var c = parseInt(el.textContent, 10) || 0; if (c === target) return; var dir = target > c ? 1 : -1, step = Math.max(1, Math.ceil(Math.abs(target - c) / 10)), n = 0, t = setInterval(function () { c = Math.min(Math.max(c + dir * step, Math.min(c, target)), Math.max(c, target)); el.textContent = c; if (c === target || ++n > 25) clearInterval(t); }, 28); }

    /* ── INIT ───────────────────────────────────────────────*/
    function pcInit() {
        var hf = _$('hfPCData');
        if (hf && hf.value) { try { var d = JSON.parse(hf.value); PC.data = d.pcs || []; } catch (e) { } }
        function srv(id) { var el = _$(id); return el ? parseInt(el.innerText.trim(), 10) || 0 : 0; }
        _ctr('uiTotal', srv('srvTotal')); _ctr('uiHealthy', srv('srvHealthy'));
        _ctr('uiWarning', srv('srvWarning')); _ctr('uiCritical', srv('srvCritical'));
        _$('uiTime').textContent = _now(); _$('uiPS').textContent = 'live';
        PC.data.forEach(function (pc) { _addHist(pc); });
        pcRenderLineCards();
        _restoreState();
        pcStartPolling();
        /* Line canvas scroll-zoom */
        var co = _$('pclmCanvasOuter');
        if (co) co.addEventListener('wheel', function (e) { if (e.ctrlKey || e.metaKey) { e.preventDefault(); if (e.deltaY < 0) pclmZoomIn(); else pclmZoomOut(); } }, { passive: false });
    }

    /* ── POLLING ────────────────────────────────────────────*/
    function pcStartPolling() { setInterval(pcPoll, 5000); }
    function pcPoll() {
        var chip = _$('pcChip'); if (chip) chip.classList.add('polling');
        if (typeof PageMethods !== 'undefined' && typeof PageMethods.GetPCData === 'function') {
            PageMethods.GetPCData(_pollOk, _pollErr);
        } else {
            fetch(window.location.pathname + '/GetPCData', { method: 'POST', headers: { 'Content-Type': 'application/json; charset=utf-8' }, body: '{}' })
                .then(function (r) { return r.json(); }).then(function (d) { _pollOk(d.d); }).catch(_pollErr);
        }
    }
    function _pollOk(json) {
        var chip = _$('pcChip'); if (chip) chip.classList.remove('polling');
        if (!json) return; var d; try { d = JSON.parse(json); } catch (e) { return; } if (d.error) return;
        var s = d._s || {};
        _ctr('uiTotal', s.total || 0); _ctr('uiHealthy', s.healthy || 0);
        _ctr('uiWarning', s.warning || 0); _ctr('uiCritical', s.critical || 0);
        var rt = _$('uiTime'); if (rt) rt.textContent = d._t || _now();
        var ps = _$('uiPS'); if (ps) ps.textContent = 'live';
        PC.prevData = PC.data.slice();
        PC.data = d.pcs || [];
        PC.data.forEach(function (pc) { _addHist(pc); });
        _lineCardsSelective();
        /* Update active canvas */
        if (PC.selectedLine) { var pcs = _groupByLine(PC.data)[PC.selectedLine]; if (pcs) _updateLineCavasUnits(pcs); }
        /* Update active PC detail */
        if (PC.selectedHost) { var cur = PC.data.find(function (p) { return p.h === PC.selectedHost; }); if (cur) _updateModal(cur); }
    }
    function _pollErr() { var chip = _$('pcChip'); if (chip) chip.classList.remove('polling'); var ps = _$('uiPS'); if (ps) ps.textContent = 'retry...'; }

    /* ── HISTORY ────────────────────────────────────────────*/
    function _addHist(pc) { if (!PC_HIST[pc.h]) PC_HIST[pc.h] = { readings: [] }; PC_HIST[pc.h].readings.push({ cpu: pc.cpu, ram: pc.ram, disk: pc.disk, temp: pc.temp, ltemp: pc.ltemp, t: new Date() }); if (PC_HIST[pc.h].readings.length > HIST_MAX) PC_HIST[pc.h].readings.shift(); }

    /* ══ LINE CARD DASHBOARD ═════════════════════════════════*/
    function pcRenderLineCards() {
        var g = _$('pcGrid'); if (!g) return;
        var groups = _groupByLine(PC.data);
        var lines = Object.keys(groups).sort();
        if (!lines.length) { g.innerHTML = '<div class="pc-no-cards"><i class="bi bi-diagram-3-fill"></i><p>No data PC.</p></div>'; return; }
        g.innerHTML = lines.map(function (ln) { return _buildLineCard(ln, groups[ln]); }).join('');
    }
    function _buildLineCard(lineName, pcs) {
        var st = _lineStatus(pcs);
        var healthy = pcs.filter(function (p) { return _pcStatus(p) === 'healthy'; }).length;
        var warning = pcs.filter(function (p) { return _pcStatus(p) === 'warning'; }).length;
        var critical = pcs.filter(function (p) { return _pcStatus(p) === 'critical'; }).length;
        /* Station tags (unique, with worst status) */
        var stMap = {}; pcs.forEach(function (p) { var cs = _pcStatus(p); if (!stMap[p.st] || cs === 'critical' || (cs === 'warning' && stMap[p.st] === 'healthy')) stMap[p.st] = cs; });
        var tags = Object.keys(stMap).map(function (s) { var c = { healthy: 'ok', warning: 'warn', critical: 'crit' }[stMap[s]]; return '<span class="pctl-tag ' + c + '">' + _e(s) + '</span>'; }).join('');
        var sid = lineName.replace(/[^a-zA-Z0-9]/g, '_');
        return '<div class="pcl-card st-' + st + '" data-line="' + _e(lineName) + '" onclick="pclmOpen(\'' + _e(lineName) + '\')" tabindex="0" onkeypress="if(event.key===\'Enter\')pclmOpen(\'' + _e(lineName) + '\')">'
            + '<div class="pcl-hdr"><div class="pcl-icon"><i class="bi bi-diagram-3-fill"></i></div>'
            + '<div class="pcl-name">' + _e(lineName) + '</div>'
            + '<div class="pcl-count">' + pcs.length + ' PC</div></div>'
            + '<div class="pcl-status-row">'
            + (healthy > 0 ? '<span class="pcl-sr ok"><i class="bi bi-check-circle-fill"></i>' + healthy + ' Healthy</span>' : '')
            + (warning > 0 ? '<span class="pcl-sr warn"><i class="bi bi-exclamation-circle-fill"></i>' + warning + ' Warning</span>' : '')
            + (critical > 0 ? '<span class="pcl-sr crit"><i class="bi bi-x-circle-fill"></i>' + critical + ' Critical</span>' : '')
            + '</div>'
            + '<div class="pcl-stations">' + tags + '</div>'
            + '<div class="pcl-footer"><span class="pcl-vd"><i class="bi bi-display"></i> View PC Layout <i class="bi bi-arrow-right-short"></i></span></div>'
            + '</div>';
    }
    function _lineCardsSelective() {
        var nk = Object.keys(_groupByLine(PC.data)).sort().join(',');
        var pk = Object.keys(_groupByLine(PC.prevData)).sort().join(',');
        if (nk !== pk) { pcRenderLineCards(); return; }
        var groups = _groupByLine(PC.data);
        Object.keys(groups).forEach(function (ln) {
            var card = document.querySelector('[data-line="' + ln.replace(/["\\]/g, '') + '"]'); if (!card) return;
            var pcs = groups[ln], st = _lineStatus(pcs);
            card.className = 'pcl-card st-' + st;
            var healthy = pcs.filter(function (p) { return _pcStatus(p) === 'healthy'; }).length;
            var warning = pcs.filter(function (p) { return _pcStatus(p) === 'warning'; }).length;
            var critical = pcs.filter(function (p) { return _pcStatus(p) === 'critical'; }).length;
            var sr = card.querySelector('.pcl-status-row');
            if (sr) sr.innerHTML =
                (healthy > 0 ? '<span class="pcl-sr ok"><i class="bi bi-check-circle-fill"></i>' + healthy + ' Healthy</span>' : '')
                + (warning > 0 ? '<span class="pcl-sr warn"><i class="bi bi-exclamation-circle-fill"></i>' + warning + ' Warning</span>' : '')
                + (critical > 0 ? '<span class="pcl-sr crit"><i class="bi bi-x-circle-fill"></i>' + critical + ' Critical</span>' : '');
        });
        pcFilter();
    }
    function pcFilter() {
        var q = (_$('pcFbQ').value || '').toLowerCase().trim();
        var stat = _$('pcFbStat').value || '';
        document.querySelectorAll('[data-line]').forEach(function (c) {
            var ln = c.dataset.line, groups = _groupByLine(PC.data), pcs = groups[ln] || [];
            var st = _lineStatus(pcs);
            var okQ = !q || ln.toLowerCase().indexOf(q) >= 0 || pcs.some(function (p) { return p.h.toLowerCase().indexOf(q) >= 0 || p.st.toLowerCase().indexOf(q) >= 0; });
            var okS = !stat || st === stat;
            c.style.display = (okQ && okS) ? '' : 'none';
        });
    }
    function pcFilterStatus(s) { _$('pcFbStat').value = s; pcFilter(); }

    /* ══ LINE CANVAS MODAL ═══════════════════════════════════*/
    function pclmOpen(lineName) {
        PC.selectedLine = lineName;
        var groups = _groupByLine(PC.data);
        var pcs = groups[lineName] || [];
        var st = _lineStatus(pcs);
        /* Header */
        var hdr = _$('pclmHdr'); if (hdr) hdr.classList.toggle('alert', st === 'critical');
        var ico = _$('pclmIcon'); if (ico) { ico.className = 'pclm-hdr-icon st-' + st; ico.innerHTML = '<i class="bi bi-diagram-3-fill"></i>'; }
        var nm = _$('pclmName'); if (nm) nm.textContent = lineName;
        var sub = _$('pclmSub'); if (sub) sub.textContent = pcs.length + ' PC · ' + pcs.map(function (p) { return p.st; }).filter(function (v, i, a) { return a.indexOf(v) === i; }).join(', ');
        var fl = _$('pclmFootLine'); if (fl) fl.innerHTML = '<i class="bi bi-diagram-3"></i> ' + _e(lineName);
        _pclmUpdateKPIs(pcs);
        /* Render canvas */
        PCL.zoom = 1; _applyPclZoom();
        _pclmRenderCanvas(lineName, pcs);
        _$('pclmBg').classList.add('active');
        document.body.style.overflow = 'hidden';
        _saveState();
    }
    function pclmClose() {
        PC.selectedLine = null;
        if (PCL.editMode) pclmToggleEdit();
        _$('pclmBg').classList.remove('active');
        document.body.style.overflow = '';
        _saveState();
    }
    function _pclmUpdateKPIs(pcs) {
        var healthy = pcs.filter(function (p) { return _pcStatus(p) === 'healthy'; }).length;
        var warning = pcs.filter(function (p) { return _pcStatus(p) === 'warning'; }).length;
        var critical = pcs.filter(function (p) { return _pcStatus(p) === 'critical'; }).length;
        _$('lmkT').textContent = pcs.length; _$('lmkH').textContent = healthy; _$('lmkW').textContent = warning; _$('lmkC').textContent = critical;
    }
    _$('pclmBg').addEventListener('click', function (e) { if (e.target === this) pclmClose(); });

    /* ── RENDER LINE CANVAS ──────────────────────────────────*/
    function _pclmRenderCanvas(lineName, pcs) {
        var canvas = _$('pclmCanvas'); if (!canvas) return;
        Array.from(canvas.querySelectorAll('.pcu')).forEach(function (el) { el.remove(); });
        var saved = _loadPclLayout(lineName);
        var pos = (saved && saved.length === pcs.length) ? saved : _pclPos_iH(pcs.length);
        var presetActive = (saved && saved.length === pcs.length) ? 'custom' : 'i-h';
        pcs.forEach(function (pc, i) {
            var tmp = document.createElement('div');
            tmp.innerHTML = _buildPCUnit(pc, i, pos[i].x, pos[i].y, true);
            var unit = tmp.firstChild;
            unit.style.animationDelay = (i * 0.06) + 's';
            canvas.appendChild(unit);
            _pclInitDrag(unit);
            unit.addEventListener('click', function (e) { if (PCL.editMode) return; e.stopPropagation(); pcOpenModal(pc.h); });
        });
        _resizePclCanvas(); pclmUpdateConn(); _setPclPreset(presetActive);
    }
    function _buildPCUnit(pc, idx, x, y, entering) {
        var st = _pcStatus(pc), ec = entering ? ' pcu-entering' : '';
        var shortName = pc.h.length > 8 ? pc.h.slice(-8) : pc.h;
        function bw(v, lim) { return Math.min(100, (v / lim) * 100).toFixed(1); }
        function pb(label, v, lim) { return '<div class="pcu-bar-row"><span class="pcu-bar-lbl">' + label + '</span><div class="pcu-bar-wrap"><div class="pcu-bar-fill" style="width:' + bw(v, lim) + '%;background:' + _metricBarColor(v, lim) + '"></div></div></div>'; }
        return '<div class="pcu st-' + st + ec + '" style="left:' + x + 'px;top:' + y + 'px;" data-host="' + _e(pc.h) + '" data-idx="' + idx + '" title="' + _e(pc.h) + '">'
            + '<div class="pcu-box">'
            + '<div class="pcu-screen"><i class="bi bi-display"></i></div>'
            + '<div class="pcu-bars">'
            + pb('CPU', pc.cpu, pc.lcpu) + pb('RAM', pc.ram, pc.lram) + pb('DSK', pc.disk, pc.ldisk) + pb('TMP', pc.temp, pc.ltemp)
            + '</div></div>'
            + '<div class="pcu-led-row"><span class="pcu-led-dot"></span><span>' + st.toUpperCase() + '</span></div>'
            + '<div class="pcu-host">' + _e(pc.h) + '</div>'
            + '<div class="pcu-station">' + _e(pc.st) + '</div>'
            + '</div>';
    }
    /* Selective update of existing PC units in canvas */
    function _updateLineCavasUnits(pcs) {
        var units = document.querySelectorAll('#pclmCanvas .pcu');
        pcs.forEach(function (pc, i) {
            var unit = units[i]; if (!unit) return;
            var st = _pcStatus(pc);
            unit.className = 'pcu st-' + st;
            /* Update screen color */
            var screen = unit.querySelector('.pcu-screen'); if (screen) { }
            /* Update bars */
            var bars = unit.querySelectorAll('.pcu-bar-fill');
            var vals = [{ v: pc.cpu, l: pc.lcpu }, { v: pc.ram, l: pc.lram }, { v: pc.disk, l: pc.ldisk }, { v: pc.temp, l: pc.ltemp }];
            vals.forEach(function (m, bi) { if (bars[bi]) { bars[bi].style.width = Math.min(100, (m.v / m.l) * 100).toFixed(1) + '%'; bars[bi].style.background = _metricBarColor(m.v, m.l); } });
            /* Update LED text */
            var led = unit.querySelector('.pcu-led-row span:last-child'); if (led) led.textContent = st.toUpperCase();
        });
        _pclmUpdateKPIs(pcs); pclmUpdateConn();
    }

    /* ── CANVAS PRESETS (I/L/U) ──────────────────────────────*/
    var _PL = { 'i-h': 'I-Line ↔', 'i-v': 'I-Line ↕', 'l': 'L-Line', 'u': 'U-Line', 'custom': 'Custom' };
    function _pclPos_iH(n) { var p = []; for (var i = 0; i < n; i++)p.push({ x: PCL_PX + i * PCL_UW, y: PCL_PY }); return p; }
    function _pclPos_iV(n) { var p = []; for (var i = 0; i < n; i++)p.push({ x: PCL_PX, y: PCL_PY + i * PCL_UH }); return p; }
    function _pclPos_L(n) { var h = Math.ceil(n / 2), p = []; for (var i = 0; i < n; i++) { if (i < h) p.push({ x: PCL_PX + i * PCL_UW, y: PCL_PY }); else p.push({ x: PCL_PX + (h - 1) * PCL_UW, y: PCL_PY + (i - h + 1) * PCL_UH }); } return p; }
    function _pclPos_U(n) { if (n < 4) return _pclPos_iH(n); var sL = Math.max(2, Math.floor(n / 3)), sB = n - 2 * sL; if (sB < 1) { sL = Math.floor(n / 2); sB = n - 2 * sL; } if (sB < 1) sB = 1; var p = []; for (var i = 0; i < n; i++) { if (i < sL) p.push({ x: PCL_PX, y: PCL_PY + i * PCL_UH }); else if (i < sL + sB) p.push({ x: PCL_PX + (i - sL + 1) * PCL_UW, y: PCL_PY + (sL - 1) * PCL_UH }); else p.push({ x: PCL_PX + (sB + 1) * PCL_UW, y: PCL_PY + (n - 1 - i) * PCL_UH }); } return p; }
    function pclmPreset(type) {
        var units = document.querySelectorAll('#pclmCanvas .pcu'), n = units.length; if (!n) return;
        var pos; if (type === 'i-h') pos = _pclPos_iH(n); else if (type === 'i-v') pos = _pclPos_iV(n); else if (type === 'l' && n >= 3) pos = _pclPos_L(n); else if (type === 'u' && n >= 4) pos = _pclPos_U(n); else { pos = _pclPos_iH(n); type = 'i-h'; }
        units.forEach(function (el, i) { if (pos[i]) { el.style.left = pos[i].x + 'px'; el.style.top = pos[i].y + 'px'; } });
        _resizePclCanvas(); pclmUpdateConn(); _savePclLayout(PC.selectedLine); _setPclPreset(type);
    }
    function _setPclPreset(type) { document.querySelectorAll('.pctb-btn[data-ppreset]').forEach(function (b) { b.classList.toggle('active', b.dataset.ppreset === type); }); }
    function pclmRotate90() {
        var units = Array.from(document.querySelectorAll('#pclmCanvas .pcu')); if (!units.length) return;
        var pos = units.map(function (el) { return { x: parseInt(el.style.left) || 0, y: parseInt(el.style.top) || 0 }; });
        var maxY = Math.max.apply(null, pos.map(function (p) { return p.y; }));
        units.forEach(function (el, i) { var p = pos[i]; var nx = maxY - p.y + PCL_PX, ny = p.x; if (PCL.snapGrid > 0) { nx = Math.round(nx / PCL.snapGrid) * PCL.snapGrid; ny = Math.round(ny / PCL.snapGrid) * PCL.snapGrid; } el.style.left = Math.max(0, nx) + 'px'; el.style.top = Math.max(0, ny) + 'px'; });
        _resizePclCanvas(); pclmUpdateConn(); _savePclLayout(PC.selectedLine); _setPclPreset('custom');
    }
    function _resizePclCanvas() {
        var units = document.querySelectorAll('#pclmCanvas .pcu'); if (!units.length) return;
        var mx = 0, my = 0; units.forEach(function (el) { mx = Math.max(mx, (parseInt(el.style.left) || 0) + PCL_UW); my = Math.max(my, (parseInt(el.style.top) || 0) + PCL_UH); });
        var c = _$('pclmCanvas'); if (c) { c.style.minWidth = (mx + PCL_PX) + 'px'; c.style.minHeight = (my + PCL_PY) + 'px'; }
        var svg = _$('pclmSvg'); if (svg && c) { svg.setAttribute('width', c.scrollWidth); svg.setAttribute('height', c.scrollHeight); }
    }

    /* ── EDIT MODE ──────────────────────────────────────────*/
    function pclmToggleEdit() {
        PCL.editMode = !PCL.editMode;
        var c = _$('pclmCanvas'), tb = _$('pclmToolbar'), hint = _$('pclmEditHint'), btn = _$('pclmEditBtn'), lbl = _$('pclmEditLbl');
        if (PCL.editMode) { if (c) c.classList.add('edit-mode'); if (tb) tb.classList.add('tb-edit'); if (hint) hint.classList.add('visible'); if (btn) btn.classList.add('active'); if (lbl) lbl.textContent = 'Editing…'; }
        else { if (c) c.classList.remove('edit-mode'); if (tb) tb.classList.remove('tb-edit'); if (hint) hint.classList.remove('visible'); if (btn) btn.classList.remove('active'); if (lbl) lbl.textContent = 'Edit'; _savePclLayout(PC.selectedLine); _saveState(); }
    }
    function pclmToggleConn() { PCL.showConn = !PCL.showConn; var b = _$('pclmConnBtn'); if (b) b.classList.toggle('active', PCL.showConn); var svg = _$('pclmSvg'); if (svg) svg.style.display = PCL.showConn ? '' : 'none'; if (PCL.showConn) pclmUpdateConn(); }
    function pclmToggleSnap() { PCL.snapGrid = PCL.snapGrid > 0 ? 0 : 20; var b = _$('pclmSnapBtn'); if (b) b.classList.toggle('active', PCL.snapGrid > 0); var h = _$('pclmSnapHint'); if (h) h.textContent = PCL.snapGrid > 0 ? 'Snap 20px aktif' : 'Snap off'; }
    function pclmResetLayout() { if (PC.selectedLine) localStorage.removeItem('pclm_pos_' + PC.selectedLine.replace(/\W/g, '_')); pclmPreset('i-h'); }

    /* ── DRAG ───────────────────────────────────────────────*/
    function _pclInitDrag(el) {
        el.addEventListener('mousedown', function (e) { if (!PCL.editMode || e.button !== 0) return; e.preventDefault(); e.stopPropagation(); _pclDrag = { on: true, el: el, sx: e.clientX, sy: e.clientY, ox: parseInt(el.style.left) || 0, oy: parseInt(el.style.top) || 0 }; el.classList.add('pcu-dragging'); });
        el.addEventListener('touchstart', function (e) { if (!PCL.editMode) return; e.preventDefault(); var t = e.touches[0]; _pclDrag = { on: true, el: el, sx: t.clientX, sy: t.clientY, ox: parseInt(el.style.left) || 0, oy: parseInt(el.style.top) || 0 }; el.classList.add('pcu-dragging'); }, { passive: false });
    }
    document.addEventListener('mousemove', function (e) { if (!_pclDrag.on) return; _doPclDrag(e.clientX, e.clientY); });
    document.addEventListener('mouseup', function () { if (!_pclDrag.on) return; _pclDrag.el.classList.remove('pcu-dragging'); _pclDrag.on = false; _savePclLayout(PC.selectedLine); });
    document.addEventListener('touchmove', function (e) { if (!_pclDrag.on) return; e.preventDefault(); var t = e.touches[0]; _doPclDrag(t.clientX, t.clientY); }, { passive: false });
    document.addEventListener('touchend', function () { if (!_pclDrag.on) return; _pclDrag.el.classList.remove('pcu-dragging'); _pclDrag.on = false; _savePclLayout(PC.selectedLine); });
    function _doPclDrag(cx, cy) {
        if (!_pclDrag.on) return;
        var dx = (cx - _pclDrag.sx) / PCL.zoom, dy = (cy - _pclDrag.sy) / PCL.zoom;
        var nx = Math.max(0, _pclDrag.ox + dx), ny = Math.max(0, _pclDrag.oy + dy);
        if (PCL.snapGrid > 0) { nx = Math.round(nx / PCL.snapGrid) * PCL.snapGrid; ny = Math.round(ny / PCL.snapGrid) * PCL.snapGrid; }
        _pclDrag.el.style.left = nx + 'px'; _pclDrag.el.style.top = ny + 'px';
        _resizePclCanvas(); pclmUpdateConn(); _setPclPreset('custom');
    }

    /* ── ZOOM ───────────────────────────────────────────────*/
    function pclmZoomIn() { PCL.zoom = Math.min(3, +(PCL.zoom + 0.15).toFixed(2)); _applyPclZoom(); }
    function pclmZoomOut() { PCL.zoom = Math.max(0.25, +(PCL.zoom - 0.15).toFixed(2)); _applyPclZoom(); }
    function pclmZoomReset() { PCL.zoom = 1; _applyPclZoom(); }
    function _applyPclZoom() { var c = _$('pclmCanvas'); if (c) { c.style.transform = 'scale(' + PCL.zoom + ')'; c.style.transformOrigin = '0 0'; } var lbl = _$('pclmZoomLbl'); if (lbl) lbl.textContent = Math.round(PCL.zoom * 100) + '%'; }

    /* ── SVG CONNECTIONS ────────────────────────────────────*/
    function pclmUpdateConn() {
        if (!PCL.showConn) return;
        var svg = _$('pclmSvg'); if (!svg) return;
        Array.from(svg.children).forEach(function (ch) { if (ch.tagName.toLowerCase() !== 'defs') svg.removeChild(ch); });
        var c = _$('pclmCanvas'); if (c) { var w = c.scrollWidth, h = c.scrollHeight; svg.setAttribute('width', w); svg.setAttribute('height', h); svg.setAttribute('viewBox', '0 0 ' + w + ' ' + h); }
        var units = Array.from(document.querySelectorAll('#pclmCanvas .pcu')); if (units.length < 2) return;
        for (var i = 0; i < units.length - 1; i++) {
            var a = units[i], b = units[i + 1];
            var p1 = { x: (parseInt(a.style.left) || 0) + 45, y: (parseInt(a.style.top) || 0) + 55 };
            var p2 = { x: (parseInt(b.style.left) || 0) + 45, y: (parseInt(b.style.top) || 0) + 55 };
            var stA = a.classList.contains('st-critical') ? 'critical' : a.classList.contains('st-warning') ? 'warning' : 'healthy';
            var stB = b.classList.contains('st-critical') ? 'critical' : b.classList.contains('st-warning') ? 'warning' : 'healthy';
            var hot = stA === 'critical' || stB === 'critical';
            var warn = stA === 'warning' || stB === 'warning';
            var clr = hot ? '#ef4444' : warn ? '#f59e0b' : '#10b981';
            var mId = hot ? 'pmR' : warn ? 'pmW' : 'pmG';
            var sw = hot ? '3' : warn ? '2.5' : '2';
            var opa = hot ? '.85' : warn ? '.75' : '.55';
            var bez = _pclCubic(p1, p2);
            if (hot) { var glow = _se('path'); glow.setAttribute('d', bez); glow.setAttribute('stroke', '#ef4444'); glow.setAttribute('stroke-width', '7'); glow.setAttribute('stroke-opacity', '.1'); glow.setAttribute('fill', 'none'); svg.appendChild(glow); }
            var path = _se('path'); path.setAttribute('d', bez); path.setAttribute('stroke', clr); path.setAttribute('stroke-width', sw); path.setAttribute('stroke-opacity', opa); path.setAttribute('fill', 'none'); path.setAttribute('stroke-linecap', 'round'); path.setAttribute('marker-end', 'url(#' + mId + ')');
            if (hot || warn) { var anim = _se('animate'); anim.setAttribute('attributeName', 'stroke-dashoffset'); anim.setAttribute('values', '24;0'); anim.setAttribute('dur', '0.8s'); anim.setAttribute('repeatCount', 'indefinite'); path.setAttribute('stroke-dasharray', '8 4'); path.appendChild(anim); }
            svg.appendChild(path);
            var dot = _se('circle'); dot.setAttribute('cx', p1.x); dot.setAttribute('cy', p1.y); dot.setAttribute('r', '4'); dot.setAttribute('fill', clr); dot.setAttribute('fill-opacity', '.75'); svg.appendChild(dot);
        }
    }
    function _se(tag) { return document.createElementNS('http://www.w3.org/2000/svg', tag); }
    function _pclCubic(p1, p2) { var ang = Math.atan2(p2.y - p1.y, p2.x - p1.x), dist = Math.hypot(p2.x - p1.x, p2.y - p1.y), t = Math.min(dist * .38, 90); var c1 = { x: p1.x + Math.cos(ang) * t, y: p1.y + Math.sin(ang) * t }, c2 = { x: p2.x - Math.cos(ang) * t, y: p2.y - Math.sin(ang) * t }; return 'M ' + p1.x + ',' + p1.y + ' C ' + c1.x + ',' + c1.y + ' ' + c2.x + ',' + c2.y + ' ' + p2.x + ',' + p2.y; }

    /* ── LAYOUT PERSISTENCE ─────────────────────────────────*/
    function _savePclLayout(ln) { if (!ln) return; var units = document.querySelectorAll('#pclmCanvas .pcu'), pos = []; units.forEach(function (el) { pos.push({ x: parseInt(el.style.left) || 0, y: parseInt(el.style.top) || 0 }); }); try { localStorage.setItem('pclm_pos_' + ln.replace(/\W/g, '_'), JSON.stringify(pos)); } catch (e) { } }
    function _loadPclLayout(ln) { try { var j = localStorage.getItem('pclm_pos_' + ln.replace(/\W/g, '_')); if (!j) return null; var p = JSON.parse(j); return Array.isArray(p) && p.length ? p : null; } catch (e) { return null; } }

    /* ══ PC DETAIL MODAL (z-3000) ════════════════════════════*/
    function pcOpenModal(host) {
        var pc = PC.data.find(function (p) { return p.h === host; }); if (!pc) return;
        PC.selectedHost = host;
        _renderModalHeader(pc); _fillGauges(pc, true); _fillUsage(pc); _drawHistChart(host);
        _$('pcModalBg').classList.add('active');
        document.body.style.overflow = 'hidden';
        _saveState();
    }
    function pcCloseModal() {
        PC.selectedHost = null; _$('pcModalBg').classList.remove('active');
        /* Don't reset body overflow if line canvas modal is still open */
        if (!_$('pclmBg').classList.contains('active')) document.body.style.overflow = '';
        _saveState();
    }
    function _renderModalHeader(pc) {
        var st = _pcStatus(pc);
        var hdr = _$('pcmHdr'); if (hdr) hdr.classList.toggle('alert', st === 'critical');
        var ico = _$('pcmIcon'); if (ico) { ico.className = 'pcm-hdr-icon st-' + st; ico.innerHTML = '<i class="bi ' + (st === 'critical' ? 'bi-exclamation-triangle-fill' : 'bi-pc-display-horizontal') + '"></i>'; }
        var nm = _$('pcmName'); if (nm) nm.textContent = pc.h;
        var sub = _$('pcmSub'); if (sub) sub.textContent = pc.ln + ' · ' + pc.st + ' · ' + pc.ip;
        var badge = _$('pcmBadge'); if (badge) { badge.className = 'pcm-hdr-badge st-' + st; badge.textContent = { healthy: '✓ HEALTHY', warning: '⚠ WARNING', critical: '✕ CRITICAL' }[st]; }
        var upd = _$('pcmUpdTime'); if (upd) upd.textContent = pc.upd || '—';
    }
    function _updateModal(pc) { _renderModalHeader(pc); _fillGauges(pc, false); _fillUsage(pc); _drawHistChart(PC.selectedHost); }
    _$('pcModalBg').addEventListener('click', function (e) { if (e.target === this) pcCloseModal(); });
    document.addEventListener('keydown', function (e) { if (e.key === 'Escape') { if (_$('pcModalBg').classList.contains('active')) pcCloseModal(); else if (_$('pclmBg').classList.contains('active')) pclmClose(); else pcCloseAlerts(); } });

    /* ── GAUGES ─────────────────────────────────────────────*/
    function _fillGauges(pc, fromZero) {
        [{ id: 'cpu', v: pc.cpu, lim: pc.lcpu, isTemp: false }, { id: 'ram', v: pc.ram, lim: pc.lram, isTemp: false }, { id: 'disk', v: pc.disk, lim: pc.ldisk, isTemp: false }, { id: 'temp', v: pc.temp, lim: pc.ltemp, isTemp: true }]
            .forEach(function (m) { _animGauge(m.id, m.v, m.lim, m.isTemp, fromZero); });
        ['cpu', 'ram', 'disk', 'temp'].forEach(function (k) { var w = _$('pcg_' + k); if (w) w.className = 'pcg st-' + _metStatus(pc[k], pc['l' + k]); });
    }
    function _animGauge(id, value, limit, isTemp, fromZero) {
        var arcEl = _$('garc_' + id), valEl = _$('gval_' + id), dtlEl = _$('gdtl_' + id); if (!arcEl || !valEl) return;
        var pct = Math.min(value / limit, 1), color = _gaugeColor(pct);
        var curPct = fromZero ? 0 : (parseFloat((arcEl.getAttribute('stroke-dasharray') || '0').split(' ')[0]) / G_ARC || 0);
        var startTs = null;
        function step(ts) { if (!startTs) startTs = ts; var p = Math.min((ts - startTs) / 900, 1), ease = 1 - Math.pow(1 - p, 3), cp = curPct + (pct - curPct) * ease; arcEl.setAttribute('stroke-dasharray', (G_ARC * cp).toFixed(2) + ' ' + (GC - G_ARC * cp).toFixed(2)); if (p < 1) requestAnimationFrame(step); }
        requestAnimationFrame(step);
        arcEl.setAttribute('stroke', color);
        valEl.textContent = isTemp ? value.toFixed(1) + '°' : value.toFixed(1) + '%'; valEl.setAttribute('fill', color);
        if (dtlEl) { if (isTemp) dtlEl.textContent = value.toFixed(1) + '°C  /  ' + limit + '°C'; else dtlEl.textContent = value.toFixed(1) + '%  /  ' + limit + '%'; }
    }
    /* Usage bars */
    function _fillUsage(pc) {
        var rPct = pc.mram > 0 ? Math.min(100, (pc.cram / pc.mram) * 100) : pc.ram, rC = _metricBarColor(pc.ram, pc.lram);
        _setUsage('ram', pc.cram.toFixed(1) + ' GB', pc.mram.toFixed(1) + ' GB', rPct, rC, pc.ram.toFixed(1) + '%');
        var dPct = pc.mdisk > 0 ? Math.min(100, (pc.cdisk / pc.mdisk) * 100) : pc.disk, dC = _metricBarColor(pc.disk, pc.ldisk);
        _setUsage('disk', pc.cdisk.toFixed(1) + ' GB', pc.mdisk.toFixed(1) + ' GB', dPct, dC, pc.disk.toFixed(1) + '%');
    }
    function _setUsage(id, used, total, barPct, barColor, pctLabel) {
        var u = _$('pcu_' + id + '_used'), t = _$('pcu_' + id + '_total'), b = _$('pcu_' + id + '_bar'), p = _$('pcu_' + id + '_pct');
        if (u) u.textContent = used; if (t) t.textContent = '/ ' + total;
        if (b) { b.style.background = barColor; setTimeout(function () { b.style.width = barPct.toFixed(1) + '%'; }, 60); }
        if (p) { p.textContent = pctLabel; p.style.color = barColor; }
    }
    /* History chart (taller viewBox 500×200) */
    function _drawHistChart(host) {
        var svgEl = _$('pcHistSvg'); if (!svgEl) return;
        var hist = PC_HIST[host]; if (!hist || !hist.readings.length) return;
        var R = hist.readings, n = R.length;
        var cnt = _$('pcHistCount'); if (cnt) cnt.textContent = n;
        if (n < 2) { svgEl.innerHTML = ''; return; }
        var W = 500, H = 200, pL = 28, pB = 20, pT = 10, pR = 8;
        var cW = W - pL - pR, cH = H - pT - pB, xS = cW / (n - 1);
        function yScale(v) { return pT + cH - Math.min(100, Math.max(0, v)) / 100 * cH; }
        var svg = '';
        [0, 25, 50, 75, 100].forEach(function (v) { var y = yScale(v); svg += '<line x1="' + pL + '" y1="' + y + '" x2="' + (W - pR) + '" y2="' + y + '" stroke="rgba(100,116,139,0.15)" stroke-width="1"/><text x="' + (pL - 3) + '" y="' + y + '" text-anchor="end" font-size="7" fill="#64748b" dominant-baseline="middle">' + v + '</text>'; });
        [{ key: 'cpu', col: '#10b981', getV: function (r) { return r.cpu; } }, { key: 'ram', col: '#8b5cf6', getV: function (r) { return r.ram; } }, { key: 'disk', col: '#06b6d4', getV: function (r) { return r.disk; } }, { key: 'temp', col: '#f97316', getV: function (r) { return r.ltemp > 0 ? (r.temp / r.ltemp) * 100 : r.temp; } }]
            .forEach(function (m) { var pts = R.map(function (r, i) { return [pL + i * xS, yScale(m.getV(r))]; }); var path = _smoothPath(pts); svg += '<path d="' + path + ' L ' + (pL + (n - 1) * xS) + ' ' + (H - pB) + ' L ' + pL + ' ' + (H - pB) + ' Z" fill="' + m.col + '" fill-opacity="0.1"/>'; svg += '<path d="' + path + '" fill="none" stroke="' + m.col + '" stroke-width="1.8" stroke-linejoin="round" stroke-linecap="round"/>'; });
        var last = R[n - 1];
        [{ key: 'cpu', col: '#10b981', getV: function (r) { return r.cpu; } }, { key: 'ram', col: '#8b5cf6', getV: function (r) { return r.ram; } }, { key: 'disk', col: '#06b6d4', getV: function (r) { return r.disk; } }, { key: 'temp', col: '#f97316', getV: function (r) { return r.ltemp > 0 ? (r.temp / r.ltemp) * 100 : r.temp; } }]
            .forEach(function (m) { svg += '<circle cx="' + (pL + (n - 1) * xS) + '" cy="' + yScale(m.getV(last)) + '" r="3" fill="' + m.col + '"/>'; });
        svgEl.innerHTML = svg;
        svgEl.setAttribute('viewBox', '0 0 ' + W + ' ' + H);
    }
    function _smoothPath(pts) { if (pts.length < 2) return ''; var d = 'M ' + pts[0][0] + ' ' + pts[0][1]; for (var i = 1; i < pts.length; i++) { var p = pts[i - 1], q = pts[i], dx = (q[0] - p[0]) / 3; d += ' C ' + (p[0] + dx) + ' ' + p[1] + ' ' + (q[0] - dx) + ' ' + q[1] + ' ' + q[0] + ' ' + q[1]; } return d; }

    /* ── ALERT MODAL ────────────────────────────────────────*/
    function pcShowAlerts() {
        var crits = PC.data.filter(function (p) { return _pcStatus(p) === 'critical' || _pcStatus(p) === 'warning'; });
        crits.sort(function (a, b) { return (_pcStatus(a) === 'critical' ? 0 : 1) - (_pcStatus(b) === 'critical' ? 0 : 1); });
        var badge = _$('pcAlertBadge'); if (badge) badge.textContent = crits.length + ' PC';
        if (!crits.length) { _$('pcAlertBody').innerHTML = '<div style="text-align:center;padding:40px 20px;color:#10b981"><i class="bi bi-check-circle" style="font-size:40px;display:block;margin-bottom:10px"></i><p style="font-weight:700;margin:0">Semua PC dalam kondisi baik.</p></div>'; }
        else { var html = '<div style="overflow-x:auto"><table class="pca-tbl"><thead><tr><th>Hostname</th><th>Line · Station</th><th>Status</th><th>CPU</th><th>RAM</th><th>Disk</th><th>Temp</th></tr></thead><tbody>'; crits.forEach(function (p) { var st = _pcStatus(p); html += '<tr class="row-' + st + '"><td><span class="pc-mono" style="cursor:pointer;color:var(--accent)" onclick="pclmOpen(\'' + _e(p.ln) + '\');pcOpenModal(\'' + _e(p.h) + '\');pcCloseAlerts()">' + _e(p.h) + '</span></td><td style="font-size:11.5px">' + _e(p.ln) + ' · ' + _e(p.st) + '</td><td><span class="pc-badge ' + st + '">' + st.toUpperCase() + '</span></td><td><span style="color:' + _metricBarColor(p.cpu, p.lcpu) + ';font-family:var(--font-mono);font-size:11.5px;font-weight:700">' + p.cpu.toFixed(1) + '%</span></td><td><span style="color:' + _metricBarColor(p.ram, p.lram) + ';font-family:var(--font-mono);font-size:11.5px;font-weight:700">' + p.ram.toFixed(1) + '%</span></td><td><span style="color:' + _metricBarColor(p.disk, p.ldisk) + ';font-family:var(--font-mono);font-size:11.5px;font-weight:700">' + p.disk.toFixed(1) + '%</span></td><td><span style="color:' + _metricBarColor(p.temp, p.ltemp) + ';font-family:var(--font-mono);font-size:11.5px;font-weight:700">' + p.temp.toFixed(1) + '°C</span></td></tr>'; }); html += '</tbody></table></div>'; _$('pcAlertBody').innerHTML = html; }
        _$('pcAlertBg').classList.add('active'); document.body.style.overflow = 'hidden';
    }
    function pcCloseAlerts() { _$('pcAlertBg').classList.remove('active'); if (!_$('pclmBg').classList.contains('active') && !_$('pcModalBg').classList.contains('active')) document.body.style.overflow = ''; }
    _$('pcAlertBg').addEventListener('click', function (e) { if (e.target === this) pcCloseAlerts(); });

    /* ── STATE PERSISTENCE ──────────────────────────────────*/
    function _saveState() { try { localStorage.setItem('pcperf_state', JSON.stringify({ host: PC.selectedHost, line: PC.selectedLine })); } catch (e) { } }
    function _restoreState() { try { var s = JSON.parse(localStorage.getItem('pcperf_state') || '{}'); if (s.line) { var groups = _groupByLine(PC.data); if (groups[s.line]) { pclmOpen(s.line); if (s.host && PC.data.find(function (p) { return p.h === s.host; })) pcOpenModal(s.host); } } } catch (e) { } }

    /* ── BOOT ───────────────────────────────────────────────*/
    pcInit();
</script>
</body>
</html>
