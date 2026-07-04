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
<link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;600;700;800&display=swap" rel="stylesheet"/>
<link rel="stylesheet" href="../../Assets/css/mfg-theme.css"/>
<style>
*,*::before,*::after{box-sizing:border-box}
html,body{font-family:var(--font);transition:background .25s,color .25s!important}
.hw{padding:12px 14px 24px}
@keyframes zPulse{0%,100%{box-shadow:0 0 0 0 rgba(239,68,68,.3)}50%{box-shadow:0 0 0 5px rgba(239,68,68,0)}}
@keyframes zBlink{0%,100%{opacity:1}50%{opacity:.2}}
@keyframes zLedPulse{0%,100%{box-shadow:0 0 4px #ef4444}50%{box-shadow:0 0 14px rgba(239,68,68,.7)}}
@keyframes zScan{0%{transform:translateX(-50%)}100%{transform:translateX(50%)}}
@keyframes zMIn{from{transform:translateY(18px) scale(.96);opacity:0}to{transform:none;opacity:1}}
@keyframes zWarnPulse{0%,100%{opacity:1;transform:scale(1)}50%{opacity:.7;transform:scale(0.98)}}
@keyframes zBadgePop{0%{transform:scale(0.7);opacity:0}100%{transform:scale(1);opacity:1}}

/* ── STAT STRIP ── */
.dlv-stat-strip{background:var(--bg-dark-hdr);border-radius:var(--r-lg);padding:14px 20px;border:1px solid rgba(0,212,170,.15);display:flex;align-items:center;justify-content:space-between;gap:16px;flex-wrap:wrap;position:relative;overflow:hidden;margin-bottom:12px}
.dlv-stat-strip::before{content:'';position:absolute;inset:0;pointer-events:none;background:radial-gradient(ellipse 60% 100% at 90% 50%,rgba(0,212,170,.06) 0%,transparent 70%)}
.dlv-strip-left{display:flex;flex-direction:column;gap:2px;position:relative;z-index:1}
.dlv-strip-tag{font-size:9px;font-weight:700;letter-spacing:2.5px;text-transform:uppercase;color:var(--accent);font-family:var(--font-mono)}
.dlv-strip-title{font-family:'Poppins',sans-serif;font-size:36px;font-weight:800;color:#fff;letter-spacing:-.5px;line-height:1;margin-top:10px}
.dlv-strip-title span{background:linear-gradient(90deg,var(--accent),var(--accent-2));-webkit-background-clip:text;-webkit-text-fill-color:transparent}
.hero-live{display:inline-flex;align-items:center;gap:6px;margin-top:8px;background:rgba(0,212,170,.1);border:1px solid rgba(0,212,170,.2);border-radius:100px;padding:3px 10px;font-size:11px;font-weight:600;color:var(--accent)}
.dlv-stats-row{display:flex;gap:8px;flex-wrap:wrap;position:relative;z-index:1}
.dlv-stat-pill{background:rgba(255,255,255,.05);border:1px solid rgba(255,255,255,.09);border-radius:var(--r-md);padding:8px 14px;text-align:center;min-width:76px;backdrop-filter:blur(6px);transition:border-color .2s}
.dlv-stat-v{font-size:20px;font-weight:700;line-height:1;font-family:var(--font-mono)}.dlv-stat-v.c1{color:var(--accent)}.dlv-stat-v.c2{color:var(--accent-2)}
.dlv-stat-l{font-size:8.5px;color:#94a3b8;text-transform:uppercase;letter-spacing:.8px;margin-top:2px}
.dlv-stat-pill.is-clickable{cursor:pointer}
.dlv-stat-pill.has-open{border-color:rgba(239,68,68,.5)!important;animation:zPulse 2.5s ease-in-out infinite}
.dlv-open-hint{display:none;font-size:7.5px;color:rgba(239,68,68,.75);text-transform:uppercase;letter-spacing:.5px;margin-top:2px}
.dlv-stat-pill.has-open .dlv-open-hint{display:block}

/* ── SELECTOR BAR ── */
.dlv-sel-bar{background:var(--bg-surface);border:1px solid var(--border);border-radius:var(--r-md);padding:8px 14px;display:flex;align-items:center;gap:10px;flex-wrap:wrap;margin-bottom:12px}
.dlv-sel-lbl{font-size:10.5px;font-weight:700;color:var(--tx-muted);text-transform:uppercase;letter-spacing:.6px;white-space:nowrap}
.dlv-sel{background:var(--bg-surface2);border:1px solid var(--border);border-radius:var(--r-sm);padding:5px 28px 5px 10px;font-size:12.5px;color:var(--tx-pri);font-family:var(--font);cursor:pointer;outline:none;min-width:120px;appearance:none;background-image:url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='12' height='12' fill='%2364748b' viewBox='0 0 16 16'%3E%3Cpath d='M7.247 11.14 2.451 5.658C1.885 5.013 2.345 4 3.204 4h9.592a1 1 0 0 1 .753 1.659l-4.796 5.48a1 1 0 0 1-1.506 0z'/%3E%3C/svg%3E");background-repeat:no-repeat;background-position:calc(100% - 8px) center;transition:border-color .2s}
.dlv-sel:focus{border-color:var(--accent)}
.dlv-sel-btn{display:inline-flex;align-items:center;gap:5px;padding:5px 12px;border-radius:var(--r-sm);font-size:12px;font-weight:600;font-family:var(--font);cursor:pointer;border:1px solid;transition:all .15s}
.dlv-sel-btn.pri{background:var(--accent);border-color:var(--accent);color:#0f172a}
.dlv-sel-btn.pri:hover{opacity:.85}
.dlv-sel-btn.sec{background:var(--bg-surface2);border-color:var(--border);color:var(--tx-sec)}
.dlv-sel-btn.sec:hover{background:var(--row-hover)}
.dlv-sel-divider{width:1px;height:20px;background:var(--border);margin:0 2px}

/* ── TAB BAR ── */
.dlv-tab-bar{display:flex;align-items:center;gap:6px;margin-bottom:12px;background:var(--bg-surface);border:1px solid var(--border);border-radius:var(--r-md);padding:5px 8px;flex-wrap:wrap}
.dlv-tab{display:inline-flex;align-items:center;gap:6px;padding:6px 14px;border-radius:var(--r-sm);font-size:12.5px;font-weight:600;font-family:var(--font);cursor:pointer;border:1px solid transparent;color:var(--tx-sec);transition:all .15s;position:relative;white-space:nowrap}
.dlv-tab:hover{background:var(--row-hover);color:var(--tx-pri)}
.dlv-tab.active{background:var(--accent);color:#0f172a;border-color:var(--accent)}
.dlv-tab i{font-size:13px}
.dlv-tab-badge{display:inline-flex;align-items:center;justify-content:center;min-width:18px;height:18px;padding:0 4px;border-radius:100px;font-size:9px;font-weight:800;background:#ef4444;color:#fff;line-height:1;animation:zBadgePop .2s ease}
.dlv-tab.active .dlv-tab-badge{background:#0f172a;color:#ef4444}
.dlv-tab-spacer{flex:1}
.dlv-tab-search{display:flex;align-items:center;gap:6px;background:var(--bg-surface2);border:1px solid var(--border);border-radius:var(--r-sm);padding:4px 10px;min-width:180px;transition:border-color .2s}
.dlv-tab-search:focus-within{border-color:var(--accent)}
.dlv-tab-search i{color:var(--tx-muted);font-size:11px;flex-shrink:0}
.dlv-tab-search input{border:none;outline:none;background:transparent;font-size:11.5px;color:var(--tx-pri);font-family:var(--font);width:100%}
.dlv-tab-search input::placeholder{color:var(--tx-muted)}

/* ── WARNING BANNER ── */
.dlv-warn-banner{display:none;background:rgba(239,68,68,.08);border:1px solid rgba(239,68,68,.3);border-radius:var(--r-md);padding:10px 14px;margin-bottom:10px;animation:zWarnPulse 2.5s ease-in-out infinite}
.dlv-warn-banner.visible{display:flex;align-items:center;gap:10px;flex-wrap:wrap}
.dlv-warn-icon{width:34px;height:34px;border-radius:8px;background:rgba(239,68,68,.15);color:#ef4444;display:flex;align-items:center;justify-content:center;font-size:16px;flex-shrink:0;animation:zBlink 1.2s ease-in-out infinite}
.dlv-warn-text{flex:1;min-width:0}
.dlv-warn-title{font-size:13px;font-weight:700;color:#ef4444}
.dlv-warn-sub{font-size:11px;color:var(--tx-muted);margin-top:1px}
.dlv-warn-lines{display:flex;gap:5px;flex-wrap:wrap;margin-top:6px}
.dlv-warn-line-tag{font-size:10.5px;font-weight:700;padding:2px 8px;border-radius:4px;background:rgba(239,68,68,.12);color:#ef4444;border:1px solid rgba(239,68,68,.25);cursor:pointer;font-family:var(--font-mono);transition:background .12s}
.dlv-warn-line-tag:hover{background:rgba(239,68,68,.22)}
.dlv-warn-btn{display:inline-flex;align-items:center;gap:4px;padding:5px 12px;border-radius:var(--r-sm);background:#ef4444;color:#fff;font-size:11.5px;font-weight:700;border:none;cursor:pointer;font-family:var(--font);flex-shrink:0;transition:opacity .15s}
.dlv-warn-btn:hover{opacity:.85}

/* ── MAP VIEW ── */
.dlv-map-outer{background:var(--bg-surface);border:1px solid var(--border);border-radius:var(--r-lg);overflow:hidden;margin-bottom:12px}
.dlv-map-header{padding:8px 14px;border-bottom:1px solid var(--border);background:var(--bg-surface2);display:flex;align-items:center;justify-content:space-between;flex-wrap:wrap;gap:6px}
.dlv-map-title{font-size:12px;font-weight:700;color:var(--tx-sec);display:flex;align-items:center;gap:6px}
.dlv-map-chip{font-size:10px;padding:2px 8px;border-radius:100px;font-weight:600}
.dlv-map-chip.live{background:rgba(0,212,170,.12);color:var(--accent);border:1px solid rgba(0,212,170,.25)}
.dlv-map-chip.nomap{background:var(--bg-surface2);color:var(--tx-muted);border:1px solid var(--border)}
.dlv-map-body{position:relative;width:100%;min-height:200px}
.dlv-map-body img{width:100%;height:auto;display:block;user-select:none}
.dlv-map-no-img{display:flex;flex-direction:column;align-items:center;justify-content:center;padding:60px 20px;color:var(--tx-muted);gap:8px}
.dlv-map-no-img i{font-size:40px;opacity:.2}
.dlv-map-no-img p{font-size:12.5px;text-align:center}
.dlv-map-no-img a{color:var(--accent);font-size:11.5px;text-decoration:none}
.dlv-map-no-img a:hover{text-decoration:underline}

/* ── MAP LABELS ── */
.dlv-ml{position:absolute;transform:translate(-50%,-50%);display:flex;flex-direction:column;align-items:center;gap:2px;cursor:pointer;user-select:none;z-index:10;transition:filter .15s}
.dlv-ml:hover{filter:brightness(1.15);z-index:20}
.dlv-ml-dot{width:12px;height:12px;border-radius:50%;border:2px solid rgba(255,255,255,.7);flex-shrink:0;transition:transform .15s}
.dlv-ml:hover .dlv-ml-dot{transform:scale(1.2)}
.dlv-ml-lbl{font-size:12px;font-weight:700;padding:2px 7px;border-radius:4px;white-space:nowrap;letter-spacing:.2px;font-family:'JetBrains Mono',monospace;border:1.5px solid rgba(255,255,255,.25);backdrop-filter:blur(4px);transition:box-shadow .2s}
/* Warning badge on map label */
.dlv-ml-warn{position:absolute;top:-35px;right:0px;background:#ef4444;color:#fff;border-radius:100px;font-size:18px;font-weight:800;padding:1px 5px;border:1.5px solid #fff;display:none;white-space:nowrap;z-index:2;letter-spacing:.2px;animation:zBadgePop .2s ease}
.dlv-ml.has-open .dlv-ml-warn{display:block}
.dlv-ml.has-open{z-index:15}
.dlv-ml.has-open .dlv-ml-dot{background:#ef4444!important;animation:zLedPulse 1s ease-in-out infinite}
.dlv-ml.has-open .dlv-ml-lbl{border-color:rgba(239,68,68,.6)!important;box-shadow:0 0 10px rgba(239,68,68,.4),0 0 20px rgba(239,68,68,.15)}
/* color variants */
.dlv-ml.color-default .dlv-ml-dot{background:#3b82f6}.dlv-ml.color-default .dlv-ml-lbl{background:rgba(37,99,235,.85);color:#e0f2fe}
.dlv-ml.color-green .dlv-ml-dot{background:#10b981}.dlv-ml.color-green .dlv-ml-lbl{background:rgba(5,150,105,.85);color:#d1fae5}
.dlv-ml.color-amber .dlv-ml-dot{background:#f59e0b}.dlv-ml.color-amber .dlv-ml-lbl{background:rgba(180,115,15,.85);color:#fef3c7}
.dlv-ml.color-red .dlv-ml-dot{background:#ef4444}.dlv-ml.color-red .dlv-ml-lbl{background:rgba(185,28,28,.85);color:#fee2e2}
.dlv-ml.color-purple .dlv-ml-dot{background:#8b5cf6}.dlv-ml.color-purple .dlv-ml-lbl{background:rgba(109,40,217,.85);color:#ede9fe}

/* ── CARD VIEW ── */
.dlv-cards-grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(260px,1fr));gap:12px}
.dlv-card{background:var(--bg-surface);border:1px solid var(--border);border-radius:var(--r-lg);overflow:hidden;cursor:pointer;transition:transform .18s,box-shadow .18s,border-color .18s;display:flex;flex-direction:column;box-shadow:var(--sh-sm,0 1px 3px rgba(0,0,0,.1))}
.dlv-card:hover{transform:translateY(-2px);box-shadow:var(--sh-md,0 4px 12px rgba(0,0,0,.15))}
.dlv-card.has-open{border-left:3px solid #ef4444!important}
.dlv-card.has-open:hover{box-shadow:0 6px 24px rgba(239,68,68,.12)}
/* card header */
.dlv-ch{display:flex;align-items:center;gap:10px;padding:12px 14px 10px;border-bottom:1px solid var(--border)}
.dlv-ch-icon{width:30px;height:30px;border-radius:7px;display:flex;align-items:center;justify-content:center;font-size:14px;flex-shrink:0;background:rgba(0,212,170,.1);color:var(--accent)}
.dlv-card.has-open .dlv-ch-icon{background:rgba(239,68,68,.1);color:#ef4444}
.dlv-ch-name{flex:1;font-size:13px;font-weight:800;color:var(--tx-pri);font-family:'Poppins',sans-serif;overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
.dlv-ch-badge{display:inline-flex;align-items:center;gap:4px;font-size:10px;font-weight:700;padding:3px 9px;border-radius:100px;flex-shrink:0}
.dlv-ch-badge.ok{background:rgba(16,185,129,.12);color:var(--success,#10b981);border:1px solid rgba(16,185,129,.25)}
.dlv-ch-badge.warn{background:rgba(239,68,68,.12);color:#ef4444;border:1px solid rgba(239,68,68,.3)}
/* card stats */
.dlv-cs{display:flex;border-bottom:1px solid var(--border)}
.dlv-cs-item{flex:1;text-align:center;padding:10px 6px;border-right:1px solid var(--border)}
.dlv-cs-item:last-child{border-right:none}
.dlv-cs-v{font-size:20px;font-weight:700;font-family:var(--font-mono);line-height:1;display:block}
.dlv-cs-l{font-size:8.5px;text-transform:uppercase;letter-spacing:.6px;color:var(--tx-muted);margin-top:3px;display:block;font-weight:600}
/* card open panels list */
.dlv-c-open{padding:8px 12px;flex:1}
.dlv-c-open-item{display:flex;align-items:center;gap:6px;padding:3px 0;font-size:11px;color:#ef4444;font-family:var(--font-mono)}
.dlv-c-open-item i{font-size:9px;animation:zBlink 1s ease-in-out infinite}
.dlv-c-all-ok{padding:10px 12px;font-size:11px;color:var(--tx-muted);display:flex;align-items:center;gap:5px}
.dlv-c-all-ok i{color:var(--success,#10b981)}
/* card footer */
.dlv-cf{padding:8px 14px;display:flex;align-items:center;justify-content:flex-end;border-top:1px solid var(--border);background:var(--bg-surface2)}
.dlv-cf-btn{display:inline-flex;align-items:center;gap:5px;font-size:11.5px;font-weight:600;color:var(--accent);cursor:pointer;font-family:var(--font);background:none;border:none;padding:0;transition:gap .15s}
.dlv-cf-btn:hover{gap:8px}
.dlv-no-cards{grid-column:1/-1;text-align:center;padding:60px 24px;color:var(--tx-muted)}
.dlv-no-cards i{font-size:48px;display:block;margin-bottom:12px;opacity:.2}

/* ── DRAWER ── */
.dlv-drawer-bg{display:none;position:fixed;inset:0;background:rgba(0,0,0,.45);z-index:3000;backdrop-filter:blur(3px)}
.dlv-drawer-bg.active{display:block}
.dlv-drawer{position:fixed;top:0;right:0;width:420px;height:100vh;background:var(--bg-surface);border-left:1px solid var(--border);z-index:3001;display:flex;flex-direction:column;transform:translateX(100%);transition:transform .28s cubic-bezier(0.23,1,0.32,1);box-shadow:-4px 0 28px rgba(0,0,0,.22)}
.dlv-drawer.open{transform:translateX(0)}
@media(max-width:480px){.dlv-drawer{width:100%}}
.dlv-dh{background:linear-gradient(135deg,#0d1117,#161b22);padding:14px 16px;flex-shrink:0;position:relative;overflow:hidden}
.dlv-dh::after{content:'';position:absolute;bottom:0;left:-100%;right:-100%;height:2px;background:linear-gradient(90deg,transparent,var(--accent),transparent);animation:zScan 3s ease-in-out infinite}
.dlv-dh.alert::after{background:linear-gradient(90deg,transparent,#ef4444,transparent);animation:zScan 1.8s ease-in-out infinite}
.dlv-dh-top{display:flex;align-items:center;gap:10px}
.dlv-dh-icon{width:36px;height:36px;border-radius:8px;display:flex;align-items:center;justify-content:center;font-size:16px;background:rgba(0,212,170,.1);color:var(--accent);flex-shrink:0}
.dlv-dh.alert .dlv-dh-icon{background:rgba(239,68,68,.15);color:#ef4444;animation:zBlink 1.4s ease-in-out infinite}
.dlv-dh-name{font-family:'Poppins',sans-serif;font-size:16px;font-weight:800;color:#e2e8f0;flex:1}
.dlv-dh-close{width:30px;height:30px;background:rgba(255,255,255,.07);border:1px solid rgba(255,255,255,.12);border-radius:6px;cursor:pointer;color:#94a3b8;font-size:14px;display:flex;align-items:center;justify-content:center;flex-shrink:0;transition:all .15s}
.dlv-dh-close:hover{background:rgba(239,68,68,.2);color:#ef4444}
.dlv-dh-stats{display:flex;gap:8px;margin-top:10px}
.dlv-dk{flex:1;background:rgba(255,255,255,.05);border:1px solid rgba(255,255,255,.08);border-radius:6px;padding:7px 10px;text-align:center}
.dlv-dk-v{font-size:18px;font-weight:700;font-family:var(--font-mono);line-height:1}
.dlv-dk-l{font-size:8px;text-transform:uppercase;letter-spacing:.7px;color:#475569;margin-top:2px}
.dlv-df{padding:10px 14px;border-bottom:1px solid var(--border);background:var(--bg-surface2);flex-shrink:0;display:flex;flex-direction:column;gap:7px}
.dlv-df-search{display:flex;align-items:center;gap:7px;background:var(--bg-surface);border:1px solid var(--border);border-radius:var(--r-sm);padding:5px 10px;transition:border-color .2s}
.dlv-df-search:focus-within{border-color:var(--accent)}
.dlv-df-search i{color:var(--tx-muted);font-size:12px}
.dlv-df-search input{border:none;outline:none;background:transparent;font-family:var(--font);font-size:12px;color:var(--tx-pri);width:100%}
.dlv-df-search input::placeholder{color:var(--tx-muted)}
.dlv-df-btns{display:flex;gap:5px}
.dlv-df-btn{flex:1;padding:4px 0;font-size:11px;font-weight:600;border:1px solid var(--border);border-radius:var(--r-sm);background:var(--bg-surface);color:var(--tx-sec);cursor:pointer;font-family:var(--font);transition:all .12s;display:flex;align-items:center;justify-content:center;gap:4px}
.dlv-df-btn.active{background:#2563eb;color:#fff;border-color:#2563eb}
.dlv-db{flex:1;overflow-y:auto;padding:10px 12px;scrollbar-width:thin;scrollbar-color:#334155 transparent}
.dlv-db::-webkit-scrollbar{width:5px}.dlv-db::-webkit-scrollbar-thumb{background:#334155;border-radius:3px}
.dlv-prow{display:flex;align-items:flex-start;gap:10px;padding:9px 12px;border-radius:var(--r-md);border:1px solid var(--border);margin-bottom:7px;background:var(--bg-surface);transition:border-color .12s,background .12s}
.dlv-prow:hover{border-color:rgba(0,212,170,.3);background:var(--row-hover)}
.dlv-prow.is-open{border-color:rgba(239,68,68,.4);background:rgba(239,68,68,.04)}
.dlv-prow-led{width:9px;height:9px;border-radius:50%;flex-shrink:0;margin-top:3px}
.dlv-prow-led.ok{background:#10b981;box-shadow:0 0 5px rgba(16,185,129,.4)}
.dlv-prow-led.open{background:#ef4444;animation:zLedPulse 1s ease-in-out infinite}
.dlv-prow-info{flex:1;min-width:0}
.dlv-prow-station{font-size:12.5px;font-weight:600;color:var(--tx-pri)}
.dlv-prow-pid{font-size:10.5px;color:var(--tx-muted);font-family:var(--font-mono);margin-top:1px}
.dlv-prow-time{font-size:10px;color:var(--tx-muted);font-family:var(--font-mono);margin-top:3px}
.dlv-prow-badge{font-size:9.5px;font-weight:700;padding:2px 8px;border-radius:100px;flex-shrink:0;margin-top:1px}
.dlv-prow-badge.ok{background:rgba(16,185,129,.1);color:var(--success,#10b981);border:1px solid rgba(16,185,129,.25)}
.dlv-prow-badge.open{background:rgba(239,68,68,.1);color:#ef4444;border:1px solid rgba(239,68,68,.3)}
.dlv-open-sep{font-size:9.5px;font-weight:700;color:#ef4444;text-transform:uppercase;letter-spacing:.6px;padding:4px 2px 6px;display:flex;align-items:center;gap:6px}
.dlv-open-sep::before,.dlv-open-sep::after{content:'';flex:1;height:1px;background:rgba(239,68,68,.25)}
.dlv-closed-sep{font-size:9.5px;font-weight:700;color:var(--tx-muted);text-transform:uppercase;letter-spacing:.6px;padding:8px 2px 6px;display:flex;align-items:center;gap:6px}
.dlv-closed-sep::before,.dlv-closed-sep::after{content:'';flex:1;height:1px;background:var(--border)}
.dlv-db-empty{text-align:center;padding:40px 16px;color:var(--tx-muted)}
.dlv-db-empty i{font-size:32px;display:block;margin-bottom:8px;opacity:.2}

/* ── OPEN PANELS MODAL ── */
.dlv-omodal-bg{display:none;position:fixed;inset:0;background:rgba(0,0,0,.55);z-index:4000;align-items:center;justify-content:center;backdrop-filter:blur(4px)}
.dlv-omodal-bg.active{display:flex}
.dlv-omodal{background:var(--bg-surface);border:1px solid var(--border);border-radius:var(--r-lg);box-shadow:0 24px 80px rgba(0,0,0,.4);width:min(93vw,760px);max-height:85vh;display:flex;flex-direction:column;overflow:hidden;animation:zMIn .22s ease}
.dlv-om-hdr{display:flex;align-items:center;justify-content:space-between;padding:12px 18px;border-bottom:1px solid rgba(239,68,68,.2);background:rgba(239,68,68,.06);flex-shrink:0}
.dlv-om-title{font-size:14px;font-weight:700;display:flex;align-items:center;gap:8px;color:#ef4444}
.dlv-om-close{background:none;border:none;cursor:pointer;color:var(--tx-muted);font-size:14px;padding:4px 7px;border-radius:var(--r-sm)}
.dlv-om-close:hover{color:#ef4444}
.dlv-om-body{overflow-y:auto;flex:1;padding:16px 18px}
.dlv-tbl{width:100%;border-collapse:collapse;font-size:12.5px}
.dlv-tbl thead th{background:var(--thead-bg);color:var(--tx-muted);font-size:10px;font-weight:700;text-transform:uppercase;letter-spacing:.05em;padding:8px 12px;border-bottom:2px solid var(--border);text-align:left;position:sticky;top:0;z-index:1}
.dlv-tbl tbody td{padding:8px 12px;border-bottom:1px solid var(--border);vertical-align:middle}
.dlv-tbl tbody tr:hover{background:var(--row-hover)}
.dlv-tbl tbody tr.row-open td{background:rgba(239,68,68,.05)!important}
.dlv-ltag{background:rgba(0,212,170,.1);color:var(--accent);padding:2px 7px;border-radius:4px;font-size:11px;font-weight:700;font-family:var(--font-mono)}
.dlv-pid{font-family:var(--font-mono);font-size:11.5px;font-weight:600}
.dlv-time{font-family:var(--font-mono);font-size:11px;color:var(--tx-sec)}
.dlv-error-box{background:rgba(239,68,68,.07);border:1px solid rgba(239,68,68,.28);border-radius:var(--r-md);padding:12px 16px;color:#ef4444;font-size:13px;font-weight:600;display:flex;align-items:flex-start;gap:10px;margin-bottom:12px}
@media(max-width:680px){.dlv-stat-strip{flex-direction:column;align-items:flex-start}.dlv-cards-grid{grid-template-columns:1fr}}
</style>
</head>
<body>
<form id="form1" runat="server">
<asp:ScriptManager ID="ScriptManager1" runat="server" EnablePageMethods="true"/>
<iframe src="../../Controls/header.aspx" class="header-frame" id="headerFrame" style="display:none"></iframe>

<asp:HiddenField ID="hfLineData"  runat="server"/>
<asp:HiddenField ID="hfMapLines"  runat="server"/>
<asp:HiddenField ID="hfHasImage"  runat="server" Value="0"/>
<asp:HiddenField ID="hfImageUrl"  runat="server"/>
<asp:HiddenField ID="hfPlant"     runat="server"/>
<asp:HiddenField ID="hfFloor"     runat="server"/>

<span id="srvL" style="display:none"><asp:Literal ID="litStatLines"  runat="server">0</asp:Literal></span>
<span id="srvP" style="display:none"><asp:Literal ID="litStatPanels" runat="server">0</asp:Literal></span>
<span id="srvO" style="display:none"><asp:Literal ID="litStatOpen"   runat="server">0</asp:Literal></span>
<span id="srvC" style="display:none"><asp:Literal ID="litStatClosed" runat="server">0</asp:Literal></span>

<asp:Panel ID="pnlError" runat="server" Visible="false">
  <div class="hw" style="padding-bottom:0">
    <div class="dlv-error-box"><i class="bi bi-exclamation-triangle-fill"></i>
      <div><strong>Database Error</strong><br/><asp:Literal ID="litErrMsg" runat="server"/></div>
    </div>
  </div>
</asp:Panel>

<div class="hw">
  <%-- STAT STRIP --%>
  <div class="dlv-stat-strip">
    <div class="dlv-strip-left">
      <div class="dlv-strip-tag">IIOT · Manufacturing</div>
      <div class="dlv-strip-title">Panel <span>Door Lock</span></div>
      <div id="dbgHeroTime">Ready</div>
    </div>
    <div class="dlv-stats-row">
      <div class="dlv-stat-pill"><div class="dlv-stat-v c1" id="uiLines">0</div><div class="dlv-stat-l">Lines</div></div>
      <div class="dlv-stat-pill"><div class="dlv-stat-v c2" id="uiPanels">0</div><div class="dlv-stat-l">Panels</div></div>
      <div class="dlv-stat-pill"><div class="dlv-stat-v" style="color:var(--success,#10b981)" id="uiClosed">0</div><div class="dlv-stat-l">Closed</div></div>
      <div class="dlv-stat-pill is-clickable" id="openPill" onclick="showOpenModal()" tabindex="0" onkeypress="if(event.key==='Enter')showOpenModal()">
        <div class="dlv-stat-v" style="color:#ef4444" id="uiOpen">0</div>
        <div class="dlv-stat-l">Open</div>
        <div class="dlv-open-hint">▲ Detail</div>
      </div>
    </div>
  </div>

  <%-- SELECTOR BAR --%>
  <div class="dlv-sel-bar">
    <span class="dlv-sel-lbl"><i class="bi bi-building"></i> Plant</span>
    <select class="dlv-sel" id="ddlPlant" onchange="onPlantChange()">
      <option value="">— Select —</option>
      <option value="PEL" selected="selected">PEL</option>
      <option value="PEM">PEM</option>
    </select>
    <span class="dlv-sel-lbl"><i class="bi bi-layers"></i> Floor</span>
    <select class="dlv-sel" id="ddlFloor" disabled onchange="onFloorChange()">
      <option value="">— Select —</option>
    </select>
    <button type="button" class="dlv-sel-btn pri" id="btnApply" onclick="applyFilter()" disabled>
      <i class="bi bi-arrow-clockwise"></i> Apply
    </button>
  </div>

  <%-- TAB BAR --%>
  <div class="dlv-tab-bar">
    <button type="button" class="dlv-tab active" id="tabMap" onclick="switchTab('map')">
      <i class="bi bi-map-fill"></i> Map View
    </button>
    <button type="button" class="dlv-tab" id="tabCard" onclick="switchTab('card')">
      <i class="bi bi-grid-3x3-gap-fill"></i> Card View
      <span class="dlv-tab-badge" id="tabCardBadge" style="display:none">0</span>
    </button>
    <div class="dlv-tab-spacer"></div>
    <div class="dlv-tab-search" id="cardSearchWrap" style="display:none">
      <i class="bi bi-search"></i>
      <input type="text" id="cardQ" placeholder="Search line..." oninput="renderCards()"/>
    </div>
  </div>

  <%-- WARNING BANNER --%>
  <div class="dlv-warn-banner" id="warnBanner">
    <div class="dlv-warn-icon"><i class="bi bi-exclamation-triangle-fill"></i></div>
    <div class="dlv-warn-text">
      <div class="dlv-warn-title" id="warnTitle">⚠ Panel Open Detected</div>
      <div class="dlv-warn-sub" id="warnSub">The following lines have open panels</div>
      <div class="dlv-warn-lines" id="warnLines"></div>
    </div>
    <button type="button" class="dlv-warn-btn" onclick="showOpenModal()">
      <i class="bi bi-list-ul"></i> View All
    </button>
  </div>

  <%-- MAP VIEW --%>
  <div id="viewMap">
    <div class="dlv-map-outer">
      <div class="dlv-map-header">
        <div class="dlv-map-title"><i class="bi bi-map-fill"></i> Floor Map <span id="mapTitle" style="color:var(--tx-muted)"></span></div>
        <div>
          <span class="dlv-map-chip live" id="mapChip" style="display:none"><i class="bi bi-broadcast-pin"></i> Live</span>
          <span class="dlv-map-chip nomap" id="noMapChip">No map loaded</span>
        </div>
      </div>
      <div class="dlv-map-body" id="mapBody">
        <img id="mapImg" src="" alt="Floor map" style="display:none" onload="onMapImgLoad()"/>
        <div id="mapNoImg" class="dlv-map-no-img">
          <i class="bi bi-map"></i>
          <p>Select Plant &amp; Floor, then click Apply.<br/>If no map appears, configure it in <a href="#" onclick="goMapSetting();return false;">Map Setting</a>.</p>
        </div>
        <div id="mapLabels"></div>
      </div>
    </div>
  </div>

  <%-- CARD VIEW --%>
  <div id="viewCard" style="display:none">
    <div class="dlv-cards-grid" id="cardsGrid"></div>
  </div>
</div>

<%-- DRAWER --%>
<div class="dlv-drawer-bg" id="drawerBg" onclick="closeDrawer()"></div>
<div class="dlv-drawer" id="drawer">
  <div class="dlv-dh" id="dh">
    <div class="dlv-dh-top">
      <div class="dlv-dh-icon" id="dhIcon"><i class="bi bi-cpu"></i></div>
      <div class="dlv-dh-name" id="dhName">—</div>
      <button type="button" class="dlv-dh-close" onclick="closeDrawer()"><i class="bi bi-x-lg"></i></button>
    </div>
    <div class="dlv-dh-stats">
      <div class="dlv-dk"><div class="dlv-dk-v" style="color:var(--accent-2)" id="dkTotal">0</div><div class="dlv-dk-l">Total</div></div>
      <div class="dlv-dk"><div class="dlv-dk-v" style="color:var(--success,#10b981)" id="dkClosed">0</div><div class="dlv-dk-l">Closed</div></div>
      <div class="dlv-dk"><div class="dlv-dk-v" style="color:var(--success,#10b981)" id="dkOpen">0</div><div class="dlv-dk-l">Open</div></div>
    </div>
  </div>
  <div class="dlv-df">
    <div class="dlv-df-search">
      <i class="bi bi-search"></i>
      <input type="text" id="drawerQ" placeholder="Search station / panel ID..." oninput="renderDrawerBody()"/>
    </div>
    <div class="dlv-df-btns">
      <button type="button" class="dlv-df-btn active" id="dfAll" onclick="setDFilter('all')">All</button>
      <button type="button" class="dlv-df-btn" id="dfOpen" onclick="setDFilter('open')"><i class="bi bi-unlock"></i> Open</button>
      <button type="button" class="dlv-df-btn" id="dfClosed" onclick="setDFilter('closed')"><i class="bi bi-lock"></i> Closed</button>
    </div>
  </div>
  <div class="dlv-db" id="drawerBody"></div>
</div>

<%-- OPEN PANELS MODAL --%>
<div class="dlv-omodal-bg" id="openModalBg">
  <div class="dlv-omodal">
    <div class="dlv-om-hdr">
      <div class="dlv-om-title"><i class="bi bi-unlock-fill" style="animation:zBlink 1.2s ease-in-out infinite"></i> Panel Open Alert
        <span id="omBadge" style="background:#ef4444;color:#fff;padding:2px 9px;border-radius:100px;font-size:10px;margin-left:4px"></span>
      </div>
      <button type="button" class="dlv-om-close" onclick="closeOpenModal()"><i class="bi bi-x-lg"></i></button>
    </div>
    <div class="dlv-om-body" id="omBody"></div>
  </div>
</div>
</form>

<script src="../../Assets/js/bootstrap.bundle.min.js"></script>
<script>
    var FLOOR_MAP = { PEL: ['Drive', 'Auto'], PEM: ['F1', 'F2', 'F3'] };
    var DLV = { lineData: {}, mapLines: [], hasImage: false, imageUrl: '', plant: '', floor: '', selectedLine: null, drawerFilter: 'all', activeTab: 'map' };

    /* ── HEADER ── */
    window.addEventListener('message', function (e) {
        if (e.data && e.data.type === 'setUserInfo') {
            var el = _$('dbgHeroTime');
            if (el) { el.setAttribute('data-user', e.data.user); el.setAttribute('data-role', e.data.role); }
        }
    });
    function tickHero() {
        var el = _$('dbgHeroTime'); if (!el) return;
        var n = new Date(), p = function (x) { return String(x).padStart(2, '0'); };
        var time = p(n.getHours()) + ':' + p(n.getMinutes()) + ':' + p(n.getSeconds());
        var user = el.getAttribute('data-user') || '', role = el.getAttribute('data-role') || '';
        el.innerHTML = '<span class="hero-live">' + time + '</span>'
            + (user ? ' · <span style="color:#fff;font-size:11px;">' + user + '</span>' : '')
            + (role ? ' <span style="color:#10b981;font-size:11px;">(' + role + ')</span>' : '');
    }
    tickHero(); setInterval(tickHero, 1000);

    // Auto-select PEL/Drive on first load if DDLs not yet set by dlvInit
    window.addEventListener('load', function () {
        if (!_$('ddlPlant').value) {
            _$('ddlPlant').value = 'PEL'; onPlantChange();
            _$('ddlFloor').value = 'Drive'; onFloorChange();
        }
    });

    /* ── DDL ── */
    function onPlantChange() {
        var p = _$('ddlPlant').value, fd = _$('ddlFloor');
        fd.innerHTML = '<option value="">— Select —</option>';
        fd.disabled = !p; _$('btnApply').disabled = !p;
        if (p && FLOOR_MAP[p]) FLOOR_MAP[p].forEach(function (f) { fd.innerHTML += '<option value="' + f + '">' + f + '</option>'; });
    }
    function onFloorChange() { _$('btnApply').disabled = !_$('ddlFloor').value; }
    function applyFilter() {
        var p = _$('ddlPlant').value, f = _$('ddlFloor').value;
        if (!p || !f) return;
        _$('hfPlant').value = p; _$('hfFloor').value = f;
        __doPostBack('btnApplyServer', '');
    }
    function goMapSetting() { window.location.href = '../MapSetting/MapSetting.aspx'; }

    /* ── TAB SWITCH ── */
    function switchTab(tab) {
        DLV.activeTab = tab;
        _$('tabMap').classList.toggle('active', tab === 'map');
        _$('tabCard').classList.toggle('active', tab === 'card');
        _$('viewMap').style.display = tab === 'map' ? '' : 'none';
        _$('viewCard').style.display = tab === 'card' ? '' : 'none';
        _$('cardSearchWrap').style.display = tab === 'card' ? '' : 'none';
        if (tab === 'card') renderCards();
    }

    /* ── INIT ── */
    function dlvInit(hasImg, imgUrl, mapLinesJson, plant, floor) {
        DLV.plant = plant; DLV.floor = floor;
        DLV.hasImage = hasImg; DLV.imageUrl = imgUrl;
        if (plant) { _$('ddlPlant').value = plant; onPlantChange(); }
        if (floor) { _$('ddlFloor').value = floor; }
        try { DLV.mapLines = JSON.parse(mapLinesJson || '[]'); } catch (e) { DLV.mapLines = []; }
        var hf = _$('hfLineData');
        try { DLV.lineData = JSON.parse(hf ? hf.value : '{}'); } catch (e) { DLV.lineData = {}; }
        function srv(id) { var el = _$(id); return el ? parseInt(el.innerText.trim(), 10) || 0 : 0; }
        _ctr('uiLines', srv('srvL')); _ctr('uiPanels', srv('srvP'));
        _ctr('uiOpen', srv('srvO')); _ctr('uiClosed', srv('srvC'));
        _openPill(srv('srvO'));
        updateWarnBanner();
        if (hasImg && imgUrl) {
            _$('mapImg').src = imgUrl;
            _$('mapTitle').textContent = '— ' + plant + ' / ' + floor;
        } else {
            _$('mapNoImg').style.display = 'flex';
            _$('mapImg').style.display = 'none';
            renderMapLabels();
        }
        _startPolling();
    }

    /* ── WARNING BANNER ── */
    function updateWarnBanner() {
        var openLines = [];
        Object.keys(DLV.lineData).forEach(function (k) {
            var e = DLV.lineData[k];
            var oc = (e.panels || []).filter(function (p) { return p.status === 1 }).length;
            if (oc > 0) openLines.push({ name: e.line || k, count: oc });
        });
        var banner = _$('warnBanner');
        if (!openLines.length) {
            banner.classList.remove('visible');
            return;
        }
        banner.classList.add('visible');
        var total = openLines.reduce(function (s, l) { return s + l.count; }, 0);
        _$('warnTitle').innerHTML = '<i class="bi bi-exclamation-triangle-fill"></i> ' + total + ' Panel' + (total > 1 ? 's' : '') + ' Open!';
        _$('warnSub').textContent = openLines.length + ' line' + (openLines.length > 1 ? 's' : '') + ' affected — click a tag to view detail';
        _$('warnLines').innerHTML = openLines.map(function (l) {
            return '<span class="dlv-warn-line-tag" onclick="openDrawer(\'' + _esc(l.name) + '\')">'
                + '<i class="bi bi-unlock-fill" style="font-size:9px"></i> ' + _e(l.name)
                + ' <strong>(' + l.count + ')</strong></span>';
        }).join('');
    }

    /* ── MAP IMAGE ── */
    function onMapImgLoad() {
        _$('mapImg').style.display = 'block';
        _$('mapNoImg').style.display = 'none';
        _$('mapChip').style.display = '';
        _$('noMapChip').style.display = 'none';
        renderMapLabels();
    }

    /* ── MAP LABELS ── */
    function renderMapLabels() {
        var c = _$('mapLabels'); c.innerHTML = '';
        if (!DLV.mapLines.length) return;
        DLV.mapLines.forEach(function (L) {
            var lineName = L.name || L.LineName || '';
            var entry = null;
            Object.keys(DLV.lineData).forEach(function (k) {
                var e = DLV.lineData[k];
                if ((e.line || '').toLowerCase() === lineName.toLowerCase()) entry = e;
            });
            var panels = entry ? (entry.panels || []) : [];
            var openPanels = panels.filter(function (p) { return p.status === 1 });
            var hasOpen = openPanels.length > 0;
            var color = L.color || L.LabelColor || 'default';
            var el = document.createElement('div');
            el.className = 'dlv-ml color-' + color + (hasOpen ? ' has-open' : '');
            el.style.left = (L.x || L.PosX || 0) + '%';
            el.style.top = (L.y || L.PosY || 0) + '%';
            el.innerHTML =
                '<div class="dlv-ml-warn">⚠ ' + openPanels.length + ' OPEN</div>'
                + '<div class="dlv-ml-dot"></div>'
                + '<div class="dlv-ml-lbl">' + _e(lineName) + '</div>';
            el.addEventListener('click', function () { openDrawer(lineName); });
            c.appendChild(el);
        });
    }

    /* ── CARD VIEW ── */
    function renderCards() {
        var g = _$('cardsGrid'); if (!g) return;
        var q = (_$('cardQ') ? _$('cardQ').value || '' : '').toLowerCase().trim();
        var keys = Object.keys(DLV.lineData).sort();
        // Open lines first, then closed — both groups sorted alphabetically
        keys.sort(function (a, b) {
            var aOpen = (DLV.lineData[a].panels || []).some(function (p) { return p.status === 1 });
            var bOpen = (DLV.lineData[b].panels || []).some(function (p) { return p.status === 1 });
            if (aOpen && !bOpen) return -1;
            if (!aOpen && bOpen) return 1;
            return (DLV.lineData[a].line || a).localeCompare(DLV.lineData[b].line || b);
        });
        var filtered = keys.filter(function (k) {
            if (!q) return true;
            var nm = (DLV.lineData[k].line || k).toLowerCase();
            return nm.indexOf(q) >= 0;
        });
        if (!filtered.length) {
            g.innerHTML = '<div class="dlv-no-cards"><i class="bi bi-database-slash"></i><p>No lines found.</p></div>';
            return;
        }
        g.innerHTML = filtered.map(function (k) { return _buildCard(k, DLV.lineData[k]); }).join('');
        /* update badge */
        var totalOpen = 0;
        keys.forEach(function (k) { totalOpen += (DLV.lineData[k].panels || []).filter(function (p) { return p.status === 1 }).length; });
        var badge = _$('tabCardBadge');
        if (badge) { badge.textContent = totalOpen; badge.style.display = totalOpen > 0 ? '' : 'none'; }
    }
    function _buildCard(sid, entry) {
        var P = entry.panels || [], name = entry.line || sid;
        var oc = P.filter(function (p) { return p.status === 1 }).length, ho = oc > 0;
        var openList = '';
        if (ho) {
            var shown = P.filter(function (p) { return p.status === 1 }).slice(0, 4);
            openList = shown.map(function (p) {
                return '<div class="dlv-c-open-item"><i class="bi bi-unlock-fill"></i>' + _e(p.station) + '</div>';
            }).join('');
            if (oc > 4) openList += '<div class="dlv-c-open-item" style="color:var(--tx-muted)">+' + (oc - 4) + ' more...</div>';
        } else {
            openList = '<div class="dlv-c-all-ok"><i class="bi bi-lock-fill"></i> All panels closed</div>';
        }
        return '<div class="dlv-card' + (ho ? ' has-open' : '') + '" onclick="openDrawer(\'' + _esc(name) + '\')">'
            + '<div class="dlv-ch">'
            + '<div class="dlv-ch-icon"><i class="bi ' + (ho ? 'bi-unlock-fill' : 'bi-grid-3x3-gap-fill') + '"></i></div>'
            + '<div class="dlv-ch-name">' + _e(name) + '</div>'
            + '<div class="dlv-ch-badge ' + (ho ? 'warn' : 'ok') + '">' + (ho ? '<i class="bi bi-unlock-fill"></i> OPEN' : '<i class="bi bi-lock-fill"></i> OK') + '</div>'
            + '</div>'
            + '<div class="dlv-cs">'
            + '<div class="dlv-cs-item"><span class="dlv-cs-v" style="color:var(--accent-2)">' + P.length + '</span><span class="dlv-cs-l">Panels</span></div>'
            + '<div class="dlv-cs-item"><span class="dlv-cs-v" style="color:var(--success,#10b981)">' + (P.length - oc) + '</span><span class="dlv-cs-l">Closed</span></div>'
            + '<div class="dlv-cs-item"><span class="dlv-cs-v" style="color:' + (ho ? '#ef4444' : 'var(--tx-muted)') + '">' + oc + '</span><span class="dlv-cs-l">Open</span></div>'
            + '</div>'
            + '<div class="dlv-c-open">' + openList + '</div>'
            + '<div class="dlv-cf"><button type="button" class="dlv-cf-btn"><i class="bi bi-plus-circle"></i> View Detail <i class="bi bi-arrow-right-short"></i></button></div>'
            + '</div>';
    }

    /* ── DRAWER ── */
    function openDrawer(lineName) {
        DLV.selectedLine = lineName;
        _$('dhName').textContent = lineName;
        _$('drawerQ').value = ''; DLV.drawerFilter = 'all'; setDFilter('all', true);
        renderDrawerHeader(); renderDrawerBody();
        _$('drawer').classList.add('open');
        _$('drawerBg').classList.add('active');
        document.body.style.overflow = 'hidden';
    }
    function closeDrawer() {
        _$('drawer').classList.remove('open');
        _$('drawerBg').classList.remove('active');
        document.body.style.overflow = '';
        DLV.selectedLine = null;
    }
    function renderDrawerHeader() {
        var P = _getPanels(DLV.selectedLine);
        var oc = P.filter(function (p) { return p.status === 1 }).length, ho = oc > 0;
        var dh = _$('dh'); if (dh) dh.className = 'dlv-dh' + (ho ? ' alert' : '');
        var ico = _$('dhIcon'); if (ico) ico.innerHTML = '<i class="bi ' + (ho ? 'bi-unlock-fill' : 'bi-cpu') + '"></i>';
        _$('dkTotal').textContent = P.length; _$('dkClosed').textContent = P.length - oc;
        var dkO = _$('dkOpen'); dkO.textContent = oc; dkO.style.color = ho ? '#ef4444' : 'var(--success,#10b981)';
    }
    function renderDrawerBody() {
        var P = _getPanels(DLV.selectedLine);
        var q = (_$('drawerQ').value || '').toLowerCase().trim();
        var f = DLV.drawerFilter;
        var open = P.filter(function (p) { return p.status === 1 });
        var closed = P.filter(function (p) { return p.status !== 1 });
        var sorted = open.concat(closed);
        var filtered = sorted.filter(function (p) {
            if (f === 'open' && p.status !== 1) return false;
            if (f === 'closed' && p.status === 1) return false;
            if (q && (p.station || '').toLowerCase().indexOf(q) < 0 && (p.panel_id || '').toLowerCase().indexOf(q) < 0) return false;
            return true;
        });
        if (!filtered.length) { _$('drawerBody').innerHTML = '<div class="dlv-db-empty"><i class="bi bi-database-slash"></i><p>No panels match.</p></div>'; return; }
        var html = '', prevWasOpen = true;
        filtered.forEach(function (p, i) {
            var io = p.status === 1;
            if (i === 0 && open.length && f === 'all') html += '<div class="dlv-open-sep"><i class="bi bi-unlock-fill"></i> Open (' + open.length + ')</div>';
            if (i > 0 && prevWasOpen && !io && open.length && f === 'all') html += '<div class="dlv-closed-sep"><i class="bi bi-lock-fill"></i> Closed (' + closed.length + ')</div>';
            prevWasOpen = io;
            html += '<div class="dlv-prow' + (io ? ' is-open' : '') + '"><div class="dlv-prow-led ' + (io ? 'open' : 'ok') + '"></div>'
                + '<div class="dlv-prow-info"><div class="dlv-prow-station">' + _e(p.station) + '</div>'
                + '<div class="dlv-prow-pid">' + _e(p.panel_id) + '</div>'
                + '<div class="dlv-prow-time">' + (io ? '<i class="bi bi-unlock" style="color:#ef4444;font-size:10px"></i> Opened: ' + _e(p.opened) : '<i class="bi bi-lock" style="color:#10b981;font-size:10px"></i> Closed: ' + _e(p.closed)) + '</div>'
                + '</div><span class="dlv-prow-badge ' + (io ? 'open' : 'ok') + '">' + (io ? 'OPEN' : 'CLOSED') + '</span></div>';
        });
        _$('drawerBody').innerHTML = html;
    }
    function _getPanels(lineName) {
        if (!lineName) return [];
        var found = [];
        Object.keys(DLV.lineData).forEach(function (k) {
            var e = DLV.lineData[k];
            if ((e.line || '').toLowerCase() === lineName.toLowerCase()) found = (e.panels || []);
        });
        return found;
    }
    function setDFilter(f, silent) {
        DLV.drawerFilter = f;
        ['dfAll', 'dfOpen', 'dfClosed'].forEach(function (b) { _$(b).classList.remove('active') });
        _$({ 'all': 'dfAll', 'open': 'dfOpen', 'closed': 'dfClosed' }[f]).classList.add('active');
        if (!silent) renderDrawerBody();
    }

    /* ── OPEN PANELS MODAL ── */
    function showOpenModal() {
        var list = [];
        Object.keys(DLV.lineData).forEach(function (k) {
            var e = DLV.lineData[k];
            (e.panels || []).forEach(function (p) { if (p.status === 1) list.push({ line: e.line || k, station: p.station, panel_id: p.panel_id, opened: p.opened }); });
        });
        _$('omBadge').textContent = list.length + ' panel';
        var html = '';
        if (!list.length) { html = '<div style="text-align:center;padding:40px;color:#10b981"><i class="bi bi-check-circle" style="font-size:36px;display:block;margin-bottom:8px"></i>All panels closed.</div>'; }
        else { html = '<table class="dlv-tbl"><thead><tr><th>Line</th><th>Station</th><th>Panel ID</th><th>Last Opened</th></tr></thead><tbody>'; list.forEach(function (p) { html += '<tr class="row-open"><td><span class="dlv-ltag">' + _e(p.line) + '</span></td><td>' + _e(p.station) + '</td><td><span class="dlv-pid">' + _e(p.panel_id) + '</span></td><td class="dlv-time">' + _e(p.opened) + '</td></tr>'; }); html += '</tbody></table>'; }
        _$('omBody').innerHTML = html; _$('openModalBg').classList.add('active'); document.body.style.overflow = 'hidden';
    }
    function closeOpenModal() { _$('openModalBg').classList.remove('active'); document.body.style.overflow = ''; }
    _$('openModalBg').addEventListener('click', function (e) { if (e.target === this) closeOpenModal(); });

    /* ── POLLING ── */
    function _startPolling() { setInterval(_poll, 5000); }
    function _poll() {
        if (typeof PageMethods !== 'undefined' && PageMethods.GetPanelData)
            PageMethods.GetPanelData(_$('hfPlant').value, _$('hfFloor').value, _pollOk, function () { });
    }
    function _pollOk(json) {
        if (!json) return; var data; try { data = JSON.parse(json); } catch (e) { return; } if (data.error) return;
        var s = data._s || {};
        _ctr('uiLines', s.l || 0); _ctr('uiPanels', s.p || 0); _ctr('uiOpen', s.o || 0); _ctr('uiClosed', s.c || 0);
        _openPill(s.o || 0);
        var nl = {}; Object.keys(data).forEach(function (k) { if (k[0] !== '_') nl[k] = data[k]; }); DLV.lineData = nl;
        updateWarnBanner();
        renderMapLabels();
        if (DLV.activeTab === 'card') renderCards();
        if (DLV.selectedLine) { renderDrawerHeader(); renderDrawerBody(); }
    }

    /* ── UTILS ── */
    function _ctr(id, target) { var el = _$(id); if (!el) return; el.textContent = target; }
    function _openPill(c) { var p = _$('openPill'); if (p) { if (c > 0) p.classList.add('has-open'); else p.classList.remove('has-open'); } }
    function _$(id) { return document.getElementById(id); }
    function _e(s) { if (s == null) return '-'; return String(s).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;'); }
    function _esc(s) { if (!s) return ''; return s.replace(/\\/g, '\\\\').replace(/'/g, "\\'"); }
    document.addEventListener('keydown', function (e) { if (e.key === 'Escape') { closeDrawer(); closeOpenModal(); } });
</script>
<asp:Literal ID="litInitScript" runat="server"/>
</body>
</html>
