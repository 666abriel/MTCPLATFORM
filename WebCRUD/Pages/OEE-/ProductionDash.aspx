<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="ProductionDash.aspx.vb" Inherits="WebCRUD.ProductionDash" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>Production Dashboard</title>
    <link rel="stylesheet" href="../../Assets/css/mfg-theme.css" />
    <style>
        .kpi-grid { display:grid; grid-template-columns:repeat(4,1fr); gap:14px; margin-bottom:16px; }
        .kpi-card { background:var(--card-bg); border-radius:12px; padding:16px; border:1px solid var(--border-c); }
        .kpi-label { font-size:12px; color:var(--muted); margin-bottom:6px; }
        .kpi-val { font-size:26px; font-weight:700; color:var(--text); }
        .filter-bar { display:flex; gap:12px; align-items:flex-end; flex-wrap:wrap; background:var(--card-bg); border:1px solid var(--border-c); border-radius:12px; padding:14px 16px; margin-bottom:16px; }
        .filter-group { display:flex; flex-direction:column; gap:4px; }
        .filter-group label { font-size:11px; color:var(--muted); font-weight:600; }
        .filter-group input, .filter-group select { padding:7px 10px; border-radius:8px; border:1px solid var(--border-c); font-size:13px; }
        .btn-load { padding:8px 18px; border-radius:8px; border:none; background:var(--se-green,#3dcd58); color:#fff; font-weight:600; cursor:pointer; }
        .err-box { background:rgba(239,68,68,.1); border:1px solid #ef4444; color:#ef4444; padding:10px 14px; border-radius:8px; margin-bottom:14px; font-size:12px; }
        table.tbl { width:100%; border-collapse:collapse; }
        table.tbl th, table.tbl td { padding:8px 10px; font-size:12.5px; border-bottom:1px solid var(--border-c); text-align:left; }
        table.tbl th { color:var(--muted); font-weight:600; }
        .badge-pass { color:#22c55e; font-weight:600; }
        .badge-fail { color:#ef4444; font-weight:600; }
    </style>
</head>
<body>
<form id="form1" runat="server">
<iframe src="../../Controls/header.aspx" style="width:100%;height:75px;border:none;display:block"></iframe>

<div class="ls-hero">
    <h1>Production Dashboard</h1>
    <p>Produced Quantity &amp; FPY — live from iTAC</p>
</div>

<div class="content-card">

    <div class="filter-bar">
        <div class="filter-group">
            <label>Date From</label>
            <asp:TextBox ID="txtDateFrom" runat="server" TextMode="Date" />
        </div>
        <div class="filter-group">
            <label>Date To</label>
            <asp:TextBox ID="txtDateTo" runat="server" TextMode="Date" />
        </div>
        <div class="filter-group">
            <label>Line</label>
            <asp:DropDownList ID="ddlLine" runat="server">
                <asp:ListItem Text="-- All Lines --" Value="" />
            </asp:DropDownList>
        </div>
        <asp:Button ID="btnLoad" runat="server" Text="Load" CssClass="btn-load" OnClick="btnLoad_Click" />
    </div>

    <asp:Panel ID="pnlError" runat="server" CssClass="err-box" Visible="false">
        <asp:Literal ID="litErrors" runat="server" />
    </asp:Panel>

    <div class="kpi-grid">
        <div class="kpi-card">
            <div class="kpi-label">Total Produced</div>
            <div class="kpi-val"><asp:Literal ID="litTotalProduced" runat="server" Text="0" /></div>
        </div>
        <div class="kpi-card">
            <div class="kpi-label">FPY</div>
            <div class="kpi-val"><asp:Literal ID="litFPY" runat="server" Text="0%" /></div>
        </div>
        <div class="kpi-card">
            <div class="kpi-label">Total Pass</div>
            <div class="kpi-val" style="color:#22c55e"><asp:Literal ID="litTotalPass" runat="server" Text="0" /></div>
        </div>
        <div class="kpi-card">
            <div class="kpi-label">Total Fail</div>
            <div class="kpi-val" style="color:#ef4444"><asp:Literal ID="litTotalFail" runat="server" Text="0" /></div>
        </div>
    </div>

    <div class="content-card" style="padding:0">
        <asp:GridView ID="gvStation" runat="server" AutoGenerateColumns="false" CssClass="tbl" GridLines="None">
            <Columns>
                <asp:BoundField DataField="StationNumber" HeaderText="Station" />
                <asp:BoundField DataField="PartNumber" HeaderText="Part Number" />
                <asp:BoundField DataField="WorkorderNumber" HeaderText="WO" />
                <asp:BoundField DataField="WorkorderState" HeaderText="WO State" />
                <asp:BoundField DataField="QtyPass" HeaderText="Pass" ItemStyle-CssClass="badge-pass" />
                <asp:BoundField DataField="QtyFail" HeaderText="Fail" ItemStyle-CssClass="badge-fail" />
                <asp:BoundField DataField="QtyOpen" HeaderText="Open" />
                <asp:BoundField DataField="QtyWOFinished" HeaderText="WO Finished" />
                <asp:BoundField DataField="QtyWOStarted" HeaderText="WO Started" />
                <asp:BoundField DataField="QtyWOTotal" HeaderText="WO Total" />
            </Columns>
            <EmptyDataTemplate>No data for selected filter.</EmptyDataTemplate>
        </asp:GridView>
    </div>

</div>

</form>
</body>
</html>
