<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="MapSetting.aspx.vb"
    Inherits="WebCRUD.MapSetting" ClientIDMode="Static" EnableEventValidation="false" %>
<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
<title>Map Setting — Floor Plan Editor</title>
<script>(function () { var t = localStorage.getItem('mfg-theme') || 'light', h = document.documentElement; h.setAttribute('data-theme', t); h.style.background = t === 'dark' ? '#0a0f1e' : '#f0f4f8'; h.style.colorScheme = t === 'dark' ? 'dark' : 'light'; })();</script>
<link href="../../Assets/css/bootstrap.min.css" rel="stylesheet"/>
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons/font/bootstrap-icons.css"/>
<link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@300;400;500;600;700&family=JetBrains+Mono:wght@400;500&display=swap" rel="stylesheet"/>
<link rel="stylesheet" href="../../Assets/css/mfg-theme.css"/>
<style>
*,*::before,*::after{box-sizing:border-box}
html,body{font-family:var(--font);transition:background .25s,color .25s!important}
.hw{padding:12px 14px 28px}
/* ── TOP BAR ── */
.ms-topbar{display:flex;align-items:center;justify-content:space-between;gap:12px;flex-wrap:wrap;margin-bottom:14px}
.ms-title{font-size:18px;font-weight:800;color:var(--tx-pri);font-family:'DM Sans',sans-serif;display:flex;align-items:center;gap:8px}
.ms-title i{color:var(--accent)}
.ms-breadcrumb{font-size:11px;color:var(--tx-muted);margin-top:1px}
/* ── CONTROL STRIP ── */
.ms-strip{background:var(--bg-surface);border:1px solid var(--border);border-radius:var(--r-md);padding:12px 16px;display:flex;align-items:flex-end;gap:14px;flex-wrap:wrap;margin-bottom:14px}
.ms-field{display:flex;flex-direction:column;gap:4px}
.ms-label{font-size:10.5px;font-weight:700;color:var(--tx-muted);text-transform:uppercase;letter-spacing:.6px}
.ms-sel{background:var(--bg-surface2);border:1px solid var(--border);border-radius:var(--r-sm);padding:6px 28px 6px 10px;font-size:12.5px;color:var(--tx-pri);font-family:var(--font);cursor:pointer;outline:none;min-width:130px;appearance:none;background-image:url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='12' height='12' fill='%2364748b' viewBox='0 0 16 16'%3E%3Cpath d='M7.247 11.14 2.451 5.658C1.885 5.013 2.345 4 3.204 4h9.592a1 1 0 0 1 .753 1.659l-4.796 5.48a1 1 0 0 1-1.506 0z'/%3E%3C/svg%3E");background-repeat:no-repeat;background-position:calc(100% - 8px) center;transition:border-color .2s}
.ms-sel:focus{border-color:var(--accent)}
.ms-btn{display:inline-flex;align-items:center;gap:5px;padding:7px 14px;border-radius:var(--r-sm);font-size:12px;font-weight:600;font-family:var(--font);cursor:pointer;border:1px solid;transition:all .15s;white-space:nowrap}
.ms-btn-pri{background:var(--accent);border-color:var(--accent);color:#0f172a}
.ms-btn-pri:hover{opacity:.88}
.ms-btn-sec{background:var(--bg-surface2);border-color:var(--border);color:var(--tx-sec)}
.ms-btn-sec:hover{background:var(--row-hover);color:var(--tx-pri)}
.ms-btn-danger{background:rgba(239,68,68,.1);border-color:rgba(239,68,68,.3);color:var(--danger)}
.ms-btn-danger:hover{background:rgba(239,68,68,.18)}
/* ── MAIN LAYOUT ── */
.ms-layout{display:grid;grid-template-columns:1fr 280px;gap:14px;align-items:start}
@media(max-width:800px){.ms-layout{grid-template-columns:1fr}}
/* ── IMAGE PANEL ── */
.ms-img-panel{background:var(--bg-surface);border:1px solid var(--border);border-radius:var(--r-lg);overflow:hidden}
.ms-img-toolbar{display:flex;align-items:center;justify-content:space-between;padding:9px 14px;border-bottom:1px solid var(--border);background:var(--bg-surface2);flex-wrap:wrap;gap:8px}
.ms-img-tools{display:flex;gap:6px}
.ms-tool-btn{display:inline-flex;align-items:center;gap:4px;padding:4px 10px;border-radius:5px;font-size:11px;font-weight:600;font-family:var(--font);cursor:pointer;border:1px solid var(--border);background:var(--bg-surface2);color:var(--tx-sec);transition:all .12s}
.ms-tool-btn:hover{background:var(--row-hover);color:var(--tx-pri)}
.ms-tool-btn.active{background:rgba(0,212,170,.12);border-color:var(--accent);color:var(--accent)}
.ms-img-wrap{position:relative;width:100%;background:repeating-conic-gradient(#80808018 0% 25%,transparent 0% 50%) 0 0/20px 20px;min-height:280px;overflow:hidden;cursor:crosshair}
[data-theme="light"] .ms-img-wrap{background:repeating-conic-gradient(#00000010 0% 25%,transparent 0% 50%) 0 0/20px 20px}
.ms-img-wrap img{width:100%;height:auto;display:block;user-select:none;-webkit-user-select:none;pointer-events:none}
.ms-empty-img{display:flex;flex-direction:column;align-items:center;justify-content:center;gap:10px;padding:60px 20px;color:var(--tx-muted)}
.ms-empty-img i{font-size:48px;opacity:.2}
.ms-empty-img p{font-size:13px;text-align:center}
/* ── LABEL PINS ── */
.ms-pin{position:absolute;transform:translate(-50%,-50%);display:flex;flex-direction:column;align-items:center;gap:2px;cursor:pointer;user-select:none;z-index:10}
.ms-pin-dot{width:14px;height:14px;border-radius:50%;border:2px solid #fff;flex-shrink:0;transition:transform .15s}
.ms-pin:hover .ms-pin-dot{transform:scale(1.25)}
.ms-pin-lbl{font-size:12px;font-weight:700;padding:2px 7px;border-radius:4px;white-space:nowrap;letter-spacing:.2px;font-family:'JetBrains Mono',monospace;border:1.5px solid rgba(255,255,255,.3);backdrop-filter:blur(3px)}
.ms-pin.color-default .ms-pin-dot{background:#3b82f6}.ms-pin.color-default .ms-pin-lbl{background:rgba(37,99,235,.85);color:#e0f2fe}
.ms-pin.color-green .ms-pin-dot{background:#10b981}.ms-pin.color-green .ms-pin-lbl{background:rgba(5,150,105,.85);color:#d1fae5}
.ms-pin.color-amber .ms-pin-dot{background:#f59e0b}.ms-pin.color-amber .ms-pin-lbl{background:rgba(180,115,15,.85);color:#fef3c7}
.ms-pin.color-red .ms-pin-dot{background:#ef4444}.ms-pin.color-red .ms-pin-lbl{background:rgba(185,28,28,.85);color:#fee2e2}
.ms-pin.color-purple .ms-pin-dot{background:#8b5cf6}.ms-pin.color-purple .ms-pin-lbl{background:rgba(109,40,217,.85);color:#ede9fe}
.ms-pin.selected .ms-pin-dot{outline:2px solid #fff;outline-offset:2px;transform:scale(1.3)}
/* ── SIDE PANEL ── */
.ms-side{display:flex;flex-direction:column;gap:12px}
.ms-card{background:var(--bg-surface);border:1px solid var(--border);border-radius:var(--r-md);overflow:hidden}
.ms-card-hdr{padding:9px 14px;border-bottom:1px solid var(--border);font-size:11.5px;font-weight:700;color:var(--tx-sec);text-transform:uppercase;letter-spacing:.5px;background:var(--bg-surface2);display:flex;align-items:center;gap:6px}
.ms-card-hdr i{color:var(--accent)}
.ms-card-body{padding:12px 14px}
/* Upload drop zone */
.ms-dropzone{border:2px dashed var(--border);border-radius:var(--r-md);padding:20px 12px;text-align:center;cursor:pointer;transition:border-color .2s,background .2s}
.ms-dropzone:hover,.ms-dropzone.dragover{border-color:var(--accent);background:rgba(0,212,170,.04)}
.ms-dropzone i{font-size:28px;color:var(--tx-muted);display:block;margin-bottom:6px}
.ms-dropzone p{font-size:11.5px;color:var(--tx-muted)}
.ms-dropzone strong{color:var(--accent)}
/* Line list */
.ms-line-list{max-height:280px;overflow-y:auto}
.ms-line-item{display:flex;align-items:center;gap:8px;padding:7px 10px;border-radius:var(--r-sm);transition:background .12s;cursor:pointer}
.ms-line-item:hover{background:var(--row-hover)}
.ms-line-item.selected{background:rgba(0,212,170,.08);border-left:2px solid var(--accent)}
.ms-line-dot{width:10px;height:10px;border-radius:50%;flex-shrink:0}
.ms-line-name{flex:1;font-size:12px;font-weight:600;color:var(--tx-pri);overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
.ms-line-pos{font-size:9.5px;font-family:'JetBrains Mono',monospace;color:var(--tx-muted)}
.ms-line-del{font-size:13px;color:var(--tx-muted);opacity:0;transition:opacity .12s;border:none;background:none;cursor:pointer;padding:2px 5px;border-radius:3px}
.ms-line-item:hover .ms-line-del{opacity:1}
.ms-line-del:hover{color:var(--danger);background:rgba(239,68,68,.1)}
.ms-no-lines{text-align:center;padding:24px 12px;color:var(--tx-muted);font-size:12px}
.ms-no-lines i{font-size:28px;display:block;margin-bottom:6px;opacity:.2}
/* Input group */
.ms-input{width:100%;background:var(--bg-surface2);border:1px solid var(--border);border-radius:var(--r-sm);padding:6px 10px;font-size:12.5px;color:var(--tx-pri);font-family:var(--font);outline:none;transition:border-color .2s}
.ms-input:focus{border-color:var(--accent)}
.ms-input-row{display:flex;gap:6px;margin-top:8px}
/* Color picker strip */
.ms-colors{display:flex;gap:6px;margin-top:8px;flex-wrap:wrap}
.ms-color-opt{width:22px;height:22px;border-radius:50%;cursor:pointer;border:2px solid transparent;transition:transform .12s,border-color .12s}
.ms-color-opt:hover{transform:scale(1.15)}
.ms-color-opt.selected{border-color:#fff;outline:2px solid var(--accent);outline-offset:1px}
/* Status bar */
.ms-status{font-size:11px;padding:5px 10px;border-radius:var(--r-sm);display:flex;align-items:center;gap:5px;margin-top:8px}
.ms-status.ok{background:rgba(16,185,129,.1);color:var(--success);border:1px solid rgba(16,185,129,.25)}
.ms-status.err{background:rgba(239,68,68,.08);color:var(--danger);border:1px solid rgba(239,68,68,.25)}
.ms-status.info{background:rgba(0,212,170,.08);color:var(--accent);border:1px solid rgba(0,212,170,.2)}
/* Image info */
.ms-img-info{font-size:10.5px;color:var(--tx-muted);display:flex;align-items:center;gap:5px}
/* Popup label editor */
.ms-popup{position:absolute;z-index:100;background:var(--bg-surface);border:1px solid var(--border);border-radius:var(--r-md);box-shadow:0 8px 28px rgba(0,0,0,.22);padding:12px 14px;width:220px;display:none}
.ms-popup.visible{display:block}
.ms-popup-title{font-size:11px;font-weight:700;color:var(--tx-muted);text-transform:uppercase;letter-spacing:.5px;margin-bottom:8px}
.ms-popup-close{position:absolute;top:8px;right:8px;background:none;border:none;cursor:pointer;color:var(--tx-muted);font-size:13px;padding:2px}
/* Image status chip */
.ms-img-chip{display:inline-flex;align-items:center;gap:4px;font-size:10.5px;padding:3px 9px;border-radius:100px;font-weight:600}
.ms-img-chip.has{background:rgba(16,185,129,.12);color:var(--success);border:1px solid rgba(16,185,129,.25)}
.ms-img-chip.none{background:var(--bg-surface2);color:var(--tx-muted);border:1px solid var(--border)}
/* ── LS-HERO ── */
.ls-hero{background:var(--bg-dark-hdr);border-radius:var(--r-lg);padding:14px 22px;
  border:1px solid rgba(129,140,248,.2);display:flex;align-items:center;
  justify-content:space-between;gap:16px;flex-wrap:wrap;position:relative;
  overflow:hidden;margin-bottom:10px}
.ls-hero::before{content:'';position:absolute;inset:0;pointer-events:none;
  background:radial-gradient(ellipse 55% 110% at 90% 50%,rgba(129,140,248,.08),transparent 70%)}
.ls-hero-left{display:flex;flex-direction:column;gap:2px;position:relative;z-index:1}
.ls-hero-tag{font-size:9px;font-weight:700;letter-spacing:2.5px;text-transform:uppercase;
  color:#a5b4fc;font-family:'JetBrains Mono',monospace}
.ls-hero-title{font-size:clamp(36px,2.5vw,22px);font-weight:800;color:#fff;
  letter-spacing:-.5px;line-height:1;margin-top:10px;}
.ls-hero-title span{background:linear-gradient(90deg,#818cf8,#a78bfa);
  -webkit-background-clip:text;-webkit-text-fill-color:transparent}
.ls-hero-sub{font-size:11px;color:#64748b;margin-top:3px;font-family:'JetBrains Mono',monospace}
.ls-hero .breadcrumb-actions{position:relative;z-index:1;display:flex;
  align-items:center;gap:8px;flex-wrap:wrap}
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
</style>
</head>
<body>
<form id="form1" runat="server">
<asp:ScriptManager ID="ScriptManager1" runat="server" EnablePageMethods="true"/>
<iframe src="../../Controls/header.aspx" class="header-frame" id="headerFrame" style="display:none"></iframe>

<%-- Hidden fields for postback data --%>
<asp:HiddenField ID="hfPlant"      runat="server"/>
<asp:HiddenField ID="hfFloor"      runat="server"/>
<asp:HiddenField ID="hfPositions"  runat="server"/>  <%-- JSON array of lines --%>
<asp:HiddenField ID="hfHasImage"   runat="server" Value="0"/>

<div class="hw">
    <!-- LS-HERO -->
    <div class="ls-hero">
        <div class="ls-hero-left">
            <div class="ls-hero-tag">IIOT · Manufacturing</div>
            <div class="ls-hero-title">Map <span>Settings</span></div>
            <div id="dbgHeroTime">Ready</div>
        </div>
        <div class="breadcrumb-actions">

        </div>
    </div>

  <%-- CONTROL STRIP --%>
  <div class="ms-strip">
    <div class="ms-field">
      <span class="ms-label">Plant</span>
      <select class="ms-sel" id="ddlPlant" onchange="onPlantChange()">
        <option value="">— Select Plant —</option>
        <option value="PEL">PEL</option>
        <option value="PEM">PEM</option>
      </select>
    </div>
    <div class="ms-field">
      <span class="ms-label">Floor</span>
      <select class="ms-sel" id="ddlFloor" onchange="onFloorChange()" disabled>
        <option value="">— Select Floor —</option>
      </select>
    </div>
    <button type="button" class="ms-btn ms-btn-pri" id="btnLoad" onclick="loadMapSetting()" disabled>
      <i class="bi bi-arrow-clockwise"></i> Load
    </button>
    <button type="button" class="ms-btn ms-btn-pri" id="btnSaveAll" onclick="saveAll()" style="display:none">
      <i class="bi bi-floppy"></i> Save All
    </button>
    <button type="button" class="ms-btn ms-btn-danger" id="btnDelImg" onclick="deleteImage()" style="display:none">
      <i class="bi bi-trash3"></i> Delete Image
    </button>
  </div>

  <%-- MAIN LAYOUT --%>
  <div class="ms-layout" id="msLayout" style="display:none">

    <%-- LEFT: IMAGE CANVAS --%>
    <div class="ms-img-panel">
      <div class="ms-img-toolbar">
        <div class="ms-img-info">
          <span class="ms-img-chip none" id="imgChip"><i class="bi bi-image"></i> No image</span>
          <span id="imgName" style="color:var(--tx-muted);font-size:10.5px"></span>
        </div>
        <div class="ms-img-tools">
          <button type="button" class="ms-tool-btn active" id="btnModePin" onclick="setMode('pin')"><i class="bi bi-pin-map-fill"></i> Pin Mode</button>
          <button type="button" class="ms-tool-btn" id="btnModePan" onclick="setMode('pan')"><i class="bi bi-hand-index"></i> View</button>
          <button type="button" class="ms-tool-btn" onclick="clearSelected()"><i class="bi bi-x-circle"></i> Deselect</button>
        </div>
      </div>
      <div class="ms-img-wrap" id="imgWrap" onclick="onImgClick(event)">
        <img id="mapImg" src="" alt="Floor map" style="display:none" onload="onImgLoad()"/>
        <div class="ms-empty-img" id="emptyImgMsg">
          <i class="bi bi-image-alt"></i>
          <p>No image loaded.<br/>Upload a floor map image from the right panel.</p>
        </div>
        <div id="pinsContainer"></div>
        <%-- Inline popup for label editing --%>
        <div class="ms-popup" id="pinPopup">
          <div class="ms-popup-title">Label Pin</div>
          <button type="button" class="ms-popup-close" onclick="closePopup()"><i class="bi bi-x"></i></button>
          <input type="text" class="ms-input" id="popupName" placeholder="Line name (e.g. ATV320C 1ST)" maxlength="100"/>
          <div class="ms-colors" id="popupColors">
            <div class="ms-color-opt selected" style="background:#3b82f6" data-color="default" onclick="selColor(this)" title="Blue"></div>
            <div class="ms-color-opt" style="background:#10b981" data-color="green" onclick="selColor(this)" title="Green"></div>
            <div class="ms-color-opt" style="background:#f59e0b" data-color="amber" onclick="selColor(this)" title="Amber"></div>
            <div class="ms-color-opt" style="background:#ef4444" data-color="red" onclick="selColor(this)" title="Red"></div>
            <div class="ms-color-opt" style="background:#8b5cf6" data-color="purple" onclick="selColor(this)" title="Purple"></div>
          </div>
          <div class="ms-input-row">
            <button type="button" class="ms-btn ms-btn-pri" style="flex:1;justify-content:center" onclick="applyPin()"><i class="bi bi-check-lg"></i> Apply</button>
            <button type="button" class="ms-btn ms-btn-danger" style="padding:7px 10px" onclick="deletePin()" title="Delete"><i class="bi bi-trash3"></i></button>
          </div>
        </div>
      </div>
    </div>

    <%-- RIGHT: SIDE PANEL --%>
    <div class="ms-side">

      <%-- Upload --%>
      <div class="ms-card">
        <div class="ms-card-hdr"><i class="bi bi-cloud-upload"></i> Floor Map Image</div>
        <div class="ms-card-body">
          <div class="ms-dropzone" id="dropzone"
               ondragover="event.preventDefault();this.classList.add('dragover')"
               ondragleave="this.classList.remove('dragover')"
               ondrop="onDrop(event)"
               onclick="document.getElementById('fileInput').click()">
            <i class="bi bi-file-image"></i>
            <p>Click or drag & drop<br/><strong>PNG, JPG, WEBP</strong> (max 10 MB)</p>
          </div>
          <input type="file" id="fileInput" accept="image/*" style="display:none" onchange="onFileSelect(event)"/>
          <div id="uploadStatus"></div>
          <asp:Button ID="btnUploadServer" runat="server" style="display:none"/>
          <asp:HiddenField ID="hfUploadData"  runat="server"/>
          <asp:HiddenField ID="hfUploadMime"  runat="server"/>
          <asp:HiddenField ID="hfUploadName"  runat="server"/>
        </div>
      </div>

      <%-- Instructions --%>
      <div class="ms-card">
        <div class="ms-card-hdr"><i class="bi bi-info-circle"></i> How To Use</div>
        <div class="ms-card-body" style="font-size:11.5px;color:var(--tx-sec);line-height:1.7">
          <ol style="padding-left:16px;margin:0">
            <li>Select Plant &amp; Floor, then <strong>Load</strong></li>
            <li>Upload floor map image (if not yet)</li>
            <li>In <strong>Pin Mode</strong>, click on image to place a label</li>
            <li>Type the line name and choose label color</li>
            <li>Click <strong>Apply</strong> to confirm the pin</li>
            <li>Click existing pin to edit / delete</li>
            <li>Click <strong>Save All</strong> to persist</li>
          </ol>
        </div>
      </div>

      <%-- Line list --%>
      <div class="ms-card">
        <div class="ms-card-hdr">
          <i class="bi bi-list-ul"></i> Lines
          <span id="lineCount" style="margin-left:auto;font-size:10px;background:var(--bg-dark-hdr);color:var(--tx-muted);padding:1px 7px;border-radius:100px;font-weight:400">0</span>
        </div>
        <div class="ms-card-body" style="padding:8px">
          <div class="ms-line-list" id="lineList">
            <div class="ms-no-lines"><i class="bi bi-pin-map"></i><br/>No labels yet.</div>
          </div>
        </div>
      </div>

      <%-- Save status --%>
      <div id="globalStatus"></div>

    </div>
  </div>
</div>

<%-- Postback trigger for server upload --%>
<asp:Panel ID="pnlUploadTrigger" runat="server" style="display:none">
  <asp:Literal ID="litUploadResult" runat="server"/>
</asp:Panel>
</form>

<script src="../../Assets/js/bootstrap.bundle.min.js"></script>
<script>
    /*══════════════════════════════════════════════════════════
      MapSetting Client Script
    ══════════════════════════════════════════════════════════*/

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

    var MS = {
        plant: '', floor: '',
        lines: [],           // [{id,name,x,y,color}]
        mode: 'pin',         // 'pin' | 'pan'
        editIdx: -1,         // index in lines being edited (-1 = new)
        pendingX: 0, pendingY: 0,
        hasImage: false
    };

    var FLOOR_MAP = { PEL: ['Drive', 'Auto'], PEM: ['F1', 'F2', 'F3'] };

    /* ── DDL ── */
    function onPlantChange() {
        var p = _$('ddlPlant').value, fd = _$('ddlFloor');
        fd.innerHTML = '<option value="">— Select Floor —</option>';
        fd.disabled = !p;
        if (p && FLOOR_MAP[p]) {
            FLOOR_MAP[p].forEach(function (f) { fd.innerHTML += '<option value="' + f + '">' + f + '</option>'; });
        }
        _$('btnLoad').disabled = !p;
        _$('btnSaveAll').style.display = 'none'; _$('btnDelImg').style.display = 'none';
        _$('msLayout').style.display = 'none';
    }
    function onFloorChange() { _$('btnLoad').disabled = !_$('ddlFloor').value; }

    /* ── LOAD ── */
    function loadMapSetting() {
        var p = _$('ddlPlant').value, f = _$('ddlFloor').value;
        if (!p || !f) { showGlobal('Select Plant and Floor first.', 'err'); return; }
        MS.plant = p; MS.floor = f;
        _$('hfPlant').value = p; _$('hfFloor').value = f;
        _$('msLayout').style.display = 'grid';
        _$('btnSaveAll').style.display = '';
        /* Trigger server postback to load data */
        __doPostBack('btnLoadData', '');
    }

    /* ── MODE ── */
    function setMode(m) {
        MS.mode = m; closePopup();
        _$('imgWrap').style.cursor = m === 'pin' ? 'crosshair' : 'default';
        _$('btnModePin').classList.toggle('active', m === 'pin');
        _$('btnModePan').classList.toggle('active', m === 'pan');
    }

    /* ── IMAGE CLICK → place pin ── */
    function onImgClick(e) {
        if (MS.mode !== 'pin') return;
        var t = e.target;
        if (t.closest('.ms-pin') || t.closest('.ms-popup')) return;
        var wrap = _$('imgWrap'); var r = wrap.getBoundingClientRect();
        var xPct = ((e.clientX - r.left) / r.width) * 100;
        var yPct = ((e.clientY - r.top) / r.height) * 100;
        MS.editIdx = -1; MS.pendingX = xPct; MS.pendingY = yPct;
        _$('popupName').value = ''; resetColors();
        showPopup(e.clientX - r.left, e.clientY - r.top);
    }

    /* ── POPUP ── */
    function showPopup(px, py) {
        var pop = _$('pinPopup'), wrap = _$('imgWrap');
        var pw = 220, ph = 160, ww = wrap.offsetWidth, wh = wrap.offsetHeight;
        var lx = px + 14, ly = py - 20;
        if (lx + pw > ww) lx = px - pw - 6;
        if (ly + ph > wh) ly = py - ph - 6;
        pop.style.left = Math.max(4, lx) + 'px'; pop.style.top = Math.max(4, ly) + 'px';
        pop.classList.add('visible');
        setTimeout(function () { _$('popupName').focus(); }, 80);
    }
    function closePopup() { _$('pinPopup').classList.remove('visible'); MS.editIdx = -1; clearSelected(); }

    /* ── COLOR ── */
    function selColor(el) { document.querySelectorAll('.ms-color-opt').forEach(function (c) { c.classList.remove('selected') }); el.classList.add('selected'); }
    function resetColors() { document.querySelectorAll('.ms-color-opt').forEach(function (c) { c.classList.remove('selected') }); document.querySelector('.ms-color-opt[data-color="default"]').classList.add('selected'); }
    function getSelColor() { var el = document.querySelector('.ms-color-opt.selected'); return el ? el.dataset.color : 'default'; }

    /* ── APPLY PIN ── */
    function applyPin() {
        var name = _$('popupName').value.trim(); if (!name) { _$('popupName').style.borderColor = 'var(--danger)'; return; }
        _$('popupName').style.borderColor = '';
        var color = getSelColor();
        if (MS.editIdx >= 0) {
            MS.lines[MS.editIdx].name = name; MS.lines[MS.editIdx].color = color;
        } else {
            var dup = MS.lines.findIndex(function (l) { return l.name.toLowerCase() === name.toLowerCase(); });
            if (dup >= 0) { MS.lines[dup].x = MS.pendingX; MS.lines[dup].y = MS.pendingY; MS.lines[dup].color = color; }
            else { MS.lines.push({ id: 0, name: name, x: MS.pendingX, y: MS.pendingY, color: color }); }
        }
        closePopup(); renderPins(); renderLineList(); syncHF();
    }

    /* ── DELETE PIN ── */
    function deletePin() {
        if (MS.editIdx >= 0) { MS.lines.splice(MS.editIdx, 1); }
        closePopup(); renderPins(); renderLineList(); syncHF();
    }
    function clearSelected() { document.querySelectorAll('.ms-pin').forEach(function (p) { p.classList.remove('selected') }); }

    /* ── CLICK EXISTING PIN ── */
    function onPinClick(idx, e) {
        e.stopPropagation(); if (MS.mode !== 'pin') return;
        MS.editIdx = idx;
        var wrap = _$('imgWrap'), r = wrap.getBoundingClientRect();
        var L = MS.lines[idx];
        _$('popupName').value = L.name;
        document.querySelectorAll('.ms-color-opt').forEach(function (c) { c.classList.toggle('selected', c.dataset.color === L.color) });
        showPopup(L.x / 100 * wrap.offsetWidth, L.y / 100 * wrap.offsetHeight);
        clearSelected(); document.querySelector('.ms-pin[data-idx="' + idx + '"]').classList.add('selected');
    }

    /* ── RENDER PINS ── */
    function renderPins() {
        var c = _$('pinsContainer'); c.innerHTML = '';
        MS.lines.forEach(function (L, i) {
            var el = document.createElement('div');
            el.className = 'ms-pin color-' + (L.color || 'default');
            el.dataset.idx = i;
            el.style.left = L.x + '%'; el.style.top = L.y + '%';
            el.innerHTML = '<div class="ms-pin-dot"></div><div class="ms-pin-lbl">' + _e(L.name) + '</div>';
            el.addEventListener('click', function (e) { onPinClick(i, e) });
            c.appendChild(el);
        });
    }

    /* ── RENDER LINE LIST (side panel) ── */
    var COLOR_HEX = { default: '#3b82f6', green: '#10b981', amber: '#f59e0b', red: '#ef4444', purple: '#8b5cf6' };
    function renderLineList() {
        var ul = _$('lineList'); _$('lineCount').textContent = MS.lines.length;
        if (!MS.lines.length) { ul.innerHTML = '<div class="ms-no-lines"><i class="bi bi-pin-map"></i><br/>No labels yet.</div>'; return; }
        ul.innerHTML = MS.lines.map(function (L, i) {
            var hex = COLOR_HEX[L.color || 'default'] || '#3b82f6';
            return '<div class="ms-line-item" onclick="jumpPin(' + i + ')">'
                + '<div class="ms-line-dot" style="background:' + hex + '"></div>'
                + '<div class="ms-line-name">' + _e(L.name) + '</div>'
                + '<div class="ms-line-pos">' + L.x.toFixed(1) + '%,' + L.y.toFixed(1) + '%</div>'
                + '<button class="ms-line-del" onclick="event.stopPropagation();removeLine(' + i + ')" title="Remove"><i class="bi bi-x-lg"></i></button>'
                + '</div>';
        }).join('');
    }
    function jumpPin(i) {
        clearSelected();
        var pin = document.querySelector('.ms-pin[data-idx="' + i + '"]');
        if (pin) { pin.classList.add('selected'); pin.scrollIntoView({ behavior: 'smooth', block: 'nearest' }); }
    }
    function removeLine(i) { MS.lines.splice(i, 1); renderPins(); renderLineList(); syncHF(); }

    /* ── SYNC HIDDEN FIELD ── */
    function syncHF() { _$('hfPositions').value = JSON.stringify(MS.lines); }

    /* ── FILE UPLOAD ── */
    function onDrop(e) { e.preventDefault(); _$('dropzone').classList.remove('dragover'); var f = e.dataTransfer.files[0]; if (f) processFile(f); }
    function onFileSelect(e) { var f = e.target.files[0]; if (f) processFile(f); }
    function processFile(file) {
        // Fallback: read from hidden fields in case MS state was lost after postback
        if (!MS.plant) MS.plant = _$('hfPlant').value || '';
        if (!MS.floor) MS.floor = _$('hfFloor').value || '';
        if (!MS.plant || !MS.floor) { showUploadStatus('Select Plant and Floor first, then click Load.', 'err'); return; }
        if (file.size > 10 * 1024 * 1024) { showUploadStatus('File too large (max 10 MB).', 'err'); return; }
        if (!file.type.startsWith('image/')) { showUploadStatus('Only image files allowed.', 'err'); return; }
        showUploadStatus('Reading file...', 'info');
        var r = new FileReader();
        r.onload = function (ev) {
            var b64 = ev.target.result.split(',')[1];
            _$('hfUploadData').value = b64;
            _$('hfUploadMime').value = file.type;
            _$('hfUploadName').value = file.name;
            __doPostBack('btnUploadServer', '');
        };
        r.readAsDataURL(file);
    }
    function showUploadStatus(msg, t) { _$('uploadStatus').innerHTML = '<div class="ms-status ' + t + '"><i class="bi bi-' + (t === 'ok' ? 'check-circle' : t === 'err' ? 'exclamation-triangle' : 'info-circle') + '"></i>' + msg + '</div>'; }

    /* ── IMAGE LOADED ── */
    function onImgLoad() {
        _$('emptyImgMsg').style.display = 'none';
        _$('mapImg').style.display = 'block';
        MS.hasImage = true;
        _$('imgChip').className = 'ms-img-chip has'; _$('imgChip').innerHTML = '<i class="bi bi-image-fill"></i> Image loaded';
        _$('btnDelImg').style.display = '';
    }
    function loadImageUrl(url) {
        var img = _$('mapImg');
        img.onload = onImgLoad;
        img.onerror = function () { _$('emptyImgMsg').style.display = 'flex'; img.style.display = 'none'; };
        img.src = url;
    }

    /* ── SAVE ALL ── */
    function saveAll() {
        if (!MS.plant) MS.plant = _$('hfPlant').value || '';
        if (!MS.floor) MS.floor = _$('hfFloor').value || '';
        if (!MS.plant || !MS.floor) { showGlobal('Load a Plant/Floor first.', 'err'); return; }
        syncHF();
        showGlobal('Saving...', 'info');
        __doPostBack('btnSaveAllServer', '');
    }

    /* ── DELETE IMAGE ── */
    function deleteImage() {
        if (!confirm('Delete floor map image for ' + MS.plant + ' / ' + MS.floor + '?')) return;
        __doPostBack('btnDeleteImageServer', '');
    }

    /* ── UTILS ── */
    function showGlobal(msg, t) { _$('globalStatus').innerHTML = '<div class="ms-status ' + t + '"><i class="bi bi-' + (t === 'ok' ? 'check-circle' : t === 'err' ? 'exclamation-triangle' : 'info-circle') + '"></i>' + msg + '</div>'; setTimeout(function () { if (t === 'ok') _$('globalStatus').innerHTML = ''; }, 4000); }
    function _$(id) { return document.getElementById(id); }
    function _e(s) { if (!s) return ''; return String(s).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;'); }

    /* ── INIT FROM SERVER ── */
    function msInit(hasImg, imgUrl, linesJson, savedPlant, savedFloor) {
        // Restore plant/floor state — CRITICAL for upload permission check
        MS.plant = savedPlant || '';
        MS.floor = savedFloor || '';
        if (savedPlant) { _$('ddlPlant').value = savedPlant; onPlantChange(); }
        if (savedFloor) { _$('ddlFloor').value = savedFloor; }
        // Sync hidden fields so next postback carries correct values
        _$('hfPlant').value = MS.plant;
        _$('hfFloor').value = MS.floor;
        // Image
        if (hasImg) {
            loadImageUrl(imgUrl);
            _$('btnDelImg').style.display = '';
        } else {
            _$('emptyImgMsg').style.display = 'flex';
            _$('mapImg').style.display = 'none';
            _$('btnDelImg').style.display = 'none';
        }
        // Lines
        try { var arr = JSON.parse(linesJson || '[]'); MS.lines = arr; renderPins(); renderLineList(); }
        catch (e) { MS.lines = []; renderLineList(); }
        // Show layout
        _$('msLayout').style.display = 'grid';
        _$('btnSaveAll').style.display = '';
        // Clear stale upload warning
        var us = _$('uploadStatus'); if (us) us.innerHTML = '';
    }
</script>

<%-- Server-side init call injected by code-behind --%>
<asp:Literal ID="litInitScript" runat="server"/>
</body>
</html>
