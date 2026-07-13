<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="SyncManual.aspx.vb" Inherits="WebCRUD.SyncManual" %>
<!DOCTYPE html>
<html>
<head runat="server">
<meta charset="UTF-8"/>
<title>Sync Andon &amp; SPT</title>
<style>
body{font-family:'Poppins',sans-serif;background:#07101f;color:#ddeef8;padding:30px}
.card{background:#0b1929;border:1px solid rgba(0,200,150,.15);border-radius:10px;padding:20px;max-width:520px}
.btn{padding:10px 18px;border-radius:6px;background:#00c896;color:#fff;border:none;cursor:pointer;font-size:13px;font-weight:600}
.btn:hover{background:#00b085}
.log{margin-top:16px;font-size:12px;color:#7aa8c8;white-space:pre-wrap}
.ok{color:#22c55e}.err{color:#ef4444}
.btn:disabled{opacity:.6;cursor:not-allowed}
.spinner{width:14px;height:14px;border:2px solid rgba(255,255,255,.4);border-top-color:#fff;
  border-radius:50%;display:inline-block;vertical-align:middle;margin-right:6px;
  animation:spin .7s linear infinite}
@keyframes spin{to{transform:rotate(360deg)}}
#loadingOverlay{display:none;align-items:center;font-size:12px;color:#00c896;margin-top:10px}
</style>
<script src="https://ajax.googleapis.com/ajax/libs/jquery/3.6.0/jquery.min.js"></script>
</head>
<body>
<form id="fMain" runat="server">
<asp:ScriptManager ID="sm1" runat="server"/>
<div class="card">
    <h3>Sync Andon &amp; SPT (Manual)</h3>
    <p style="font-size:12px;color:#7aa8c8">Tarik data terbaru dari GSCMES_PEL langsung.</p>
    <asp:UpdatePanel ID="up1" runat="server">
        <ContentTemplate>
            <div style="display:flex;gap:8px;align-items:center;margin-bottom:12px">
                <asp:TextBox ID="txtFrom" runat="server" TextMode="Date" CssClass="btn" style="background:#0f2033;color:#ddeef8"/>
                <span>-</span>
                <asp:TextBox ID="txtTo" runat="server" TextMode="Date" CssClass="btn" style="background:#0f2033;color:#ddeef8"/>
            </div>
            <div style="margin-bottom:12px;font-size:12px">
                <div style="color:#7aa8c8;margin-bottom:4px">Area (kosongkan = semua)</div>
                <asp:CheckBoxList ID="cblArea" runat="server" RepeatDirection="Horizontal" RepeatColumns="4" style="color:#ddeef8"/>
            </div>
            <asp:Button ID="btnSync" runat="server" Text="Sync Now" CssClass="btn" OnClick="btnSync_Click"/>
            <div class="log">
                <asp:Literal ID="litResult" runat="server"/>
            </div>
        </ContentTemplate>
        <Triggers>
            <asp:AsyncPostBackTrigger ControlID="btnSync" EventName="Click"/>
        </Triggers>
    </asp:UpdatePanel>
    <div id="loadingOverlay"><span class="spinner"></span>Syncing...</div>
</div>
<script>
    var prm = Sys.WebForms.PageRequestManager.getInstance();
    prm.add_beginRequest(function () {
        document.getElementById('loadingOverlay').style.display = 'flex';
        var btn = document.getElementById('<%= btnSync.ClientID %>');
        if (btn) btn.disabled = true;
    });
    prm.add_endRequest(function () {
        document.getElementById('loadingOverlay').style.display = 'none';
        var btn = document.getElementById('<%= btnSync.ClientID %>');
        if (btn) btn.disabled = false;
    });
</script>
</form>
</body>
</html>
