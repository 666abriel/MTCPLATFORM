<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="_Report.aspx.vb" Inherits="WebCRUD._Report" %>

<!DOCTYPE html>
<html lang="en">
<head runat="server">
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Weekly OEE Report</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet"/>
    <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.0/dist/chart.umd.min.js"></script>
    <style>
        :root {
            --primary:#0055A4; --secondary:#00A651; --warning:#F5A623;
            --danger:#D0021B; --bg:#F0F2F5; --card:#FFFFFF;
            --border:#E2E8F0; --text:#1A202C; --muted:#718096;
        }
        * { box-sizing:border-box; margin:0; padding:0; }
        body { font-family:'Inter',sans-serif; background:var(--bg); color:var(--text); }
        .topbar {
            background:var(--primary); color:#fff;
            display:flex; align-items:center; justify-content:space-between;
            padding:0 24px; height:56px;
        }
        .topbar-nav a {
            color:rgba(255,255,255,.8); text-decoration:none;
            padding:6px 14px; border-radius:6px; font-size:13px; font-weight:500;
        }
        .topbar-nav a:hover, .topbar-nav a.active { background:rgba(255,255,255,.2); color:#fff; }
        .topbar-nav { display:flex; gap:4px; }
        .container { max-width:1400px; margin:0 auto; padding:24px; }
        .filter-bar {
            background:var(--card); border:1px solid var(--border);
            border-radius:10px; padding:14px 20px;
            display:flex; align-items:center; gap:16px; flex-wrap:wrap;
            margin-bottom:20px;
        }
        .filter-bar label { font-size:13px; font-weight:500; color:var(--muted); }
        .filter-bar select { border:1px solid var(--border); border-radius:6px; padding:7px 10px; font-size:13px; }
        .btn { padding:8px 18px; border-radius:6px; font-size:13px; font-weight:600; cursor:pointer; border:none; }
        .btn-primary { background:var(--primary); color:#fff; }
        .btn-outline  { background:transparent; border:1px solid var(--primary); color:var(--primary); }
        .card { background:var(--card); border:1px solid var(--border); border-radius:10px; overflow:hidden; margin-bottom:20px; }
        .card-header { padding:14px 20px; border-bottom:1px solid var(--border); display:flex; align-items:center; justify-content:space-between; }
        .card-header h3 { font-size:14px; font-weight:600; }
        .card-body { padding:16px 20px; }
        table { width:100%; border-collapse:collapse; font-size:13px; }
        thead th {
            background:#F7FAFC; padding:10px 12px;
            text-align:left; font-size:11px; font-weight:600;
            color:var(--muted); text-transform:uppercase; letter-spacing:.5px;
            border-bottom:1px solid var(--border); white-space:nowrap;
        }
        tbody tr { border-bottom:1px solid var(--border); }
        tbody tr:hover { background:#F7FAFC; }
        tbody td { padding:10px 12px; }
        .heatmap-cell {
            width:40px; height:28px; display:inline-flex;
            align-items:center; justify-content:center;
            border-radius:4px; font-size:11px; font-weight:600;
        }
        .oee-high   { background:#C6F6D5; color:#276749; }
        .oee-mid    { background:#FEFCBF; color:#744210; }
        .oee-low    { background:#FED7D7; color:#9B2C2C; }
        .oee-empty  { background:#EDF2F7; color:#A0AEC0; }
        .print-btn { margin-left:auto; }
        @media print {
            .topbar, .filter-bar, .no-print { display:none !important; }
            .card { border:1px solid #ddd; box-shadow:none; }
        }
    </style>
</head>
<body>
<div class="topbar">
    <div style="display:flex;align-items:center;gap:12px;">
        <span style="font-size:20px;font-weight:700;">📊 OEE</span>
    </div>
    <div class="topbar-nav">
        <a href="_Default.aspx">Dashboard</a>
        <a href="_Upload.aspx">Upload Data</a>
        <a href="_Report.aspx" class="active">Weekly Report</a>
    </div>
</div>

<div class="container">
    <form id="frmReport" runat="server">

        <div class="filter-bar no-print">
            <label>Year</label>
            <asp:DropDownList ID="ddlYear" runat="server" />
            <label>Week From</label>
            <asp:DropDownList ID="ddlWeekFrom" runat="server" />
            <label>Week To</label>
            <asp:DropDownList ID="ddlWeekTo" runat="server" />
            <label>Line</label>
            <asp:DropDownList ID="ddlLine" runat="server">
                <asp:ListItem Value="">— All Lines —</asp:ListItem>
            </asp:DropDownList>
            <asp:Button ID="btnGenerate" runat="server" Text="Generate Report"
                CssClass="btn btn-primary" OnClick="btnGenerate_Click" />
            <button type="button" class="btn btn-outline print-btn" onclick="window.print()">🖨 Print</button>
        </div>

        <!-- HEATMAP -->
        <div class="card">
            <div class="card-header">
                <h3>OEE % Heatmap — by Station × Week</h3>
                <span style="font-size:12px;color:var(--muted)">
                    🟩 ≥65%  🟨 50–65%  🟥 &lt;50%
                </span>
            </div>
            <div class="card-body" style="padding:0;overflow-x:auto">
                <asp:Literal ID="litHeatmap" runat="server" />
            </div>
        </div>

        <!-- TREND CHART -->
        <div class="card">
            <div class="card-header"><h3>OEE Weekly Trend</h3></div>
            <div class="card-body">
                <div style="position:relative;height:300px">
                    <canvas id="chartTrend"></canvas>
                </div>
            </div>
        </div>

        <!-- DETAILED TABLE -->
        <div class="card">
            <div class="card-header"><h3>Detailed OEE Table</h3></div>
            <div class="card-body" style="padding:0;overflow-x:auto">
                <asp:GridView ID="gvDetail" runat="server"
                    AutoGenerateColumns="false"
                    GridLines="None"
                    EmptyDataText="No data. Generate report above.">
                    <Columns>
                        <asp:BoundField DataField="WeekNum"          HeaderText="WK"      />
                        <asp:BoundField DataField="LineName"         HeaderText="Line"    />
                        <asp:BoundField DataField="StationDesc"      HeaderText="Station" />
                        <asp:BoundField DataField="SPT"              HeaderText="SPT(h)"  DataFormatString="{0:N2}" />
                        <asp:BoundField DataField="Downtime"         HeaderText="DT(h)"   DataFormatString="{0:N2}" />
                        <asp:BoundField DataField="UPT"              HeaderText="UPT(h)"  DataFormatString="{0:N2}" />
                        <asp:BoundField DataField="RT"               HeaderText="RT(h)"   DataFormatString="{0:N2}" />
                        <asp:BoundField DataField="UT_Good"          HeaderText="UT Good" DataFormatString="{0:N2}" />
                        <asp:BoundField DataField="UT_Bad"           HeaderText="UT Bad"  DataFormatString="{0:N2}" />
                        <asp:BoundField DataField="Availability_Pct" HeaderText="Avail%"  DataFormatString="{0:N1}" />
                        <asp:BoundField DataField="Performance_Pct"  HeaderText="Perf%"   DataFormatString="{0:N1}" />
                        <asp:BoundField DataField="Quality_Pct"      HeaderText="Qual%"   DataFormatString="{0:N1}" />
                        <asp:BoundField DataField="OEE_Pct"          HeaderText="OEE%"    DataFormatString="{0:N1}" />
                    </Columns>
                </asp:GridView>
            </div>
        </div>

        <asp:HiddenField ID="hfChartLabels" runat="server" />
        <asp:HiddenField ID="hfChartOEE"    runat="server" />
        <asp:HiddenField ID="hfChartAvail"  runat="server" />
        <asp:HiddenField ID="hfChartPerf"   runat="server" />
        <asp:HiddenField ID="hfChartQual"   runat="server" />

    </form>
</div>

<script>
(function () {
    function val(id) { var el = document.getElementById(id); return el ? el.value : ''; }
    function parseArr(s) { try { return JSON.parse(s); } catch(e) { return []; } }

    var labels = parseArr(val('<%= hfChartLabels.ClientID %>'));
    var oee    = parseArr(val('<%= hfChartOEE.ClientID %>'));
    var avail  = parseArr(val('<%= hfChartAvail.ClientID %>'));
    var perf   = parseArr(val('<%= hfChartPerf.ClientID %>'));
    var qual   = parseArr(val('<%= hfChartQual.ClientID %>'));

    if (labels.length > 0) {
        new Chart(document.getElementById('chartTrend'), {
            type: 'line',
            data: {
                labels: labels,
                datasets: [
                    { label:'OEE',          data:oee,   borderColor:'#0055A4', backgroundColor:'rgba(0,85,164,.1)', fill:true, tension:.3, pointRadius:5 },
                    { label:'Availability', data:avail, borderColor:'#00A651', tension:.3, borderDash:[4,3] },
                    { label:'Performance',  data:perf,  borderColor:'#F5A623', tension:.3, borderDash:[4,3] },
                    { label:'Quality',      data:qual,  borderColor:'#805AD5', tension:.3, borderDash:[4,3] }
                ]
            },
            options: {
                responsive:true, maintainAspectRatio:false,
                scales: {
                    y: { min:0, max:100, ticks:{ callback:v=>v+'%' }, grid:{ color:'#edf2f7' } }
                },
                plugins: {
                    legend:{ position:'bottom', labels:{ boxWidth:12 } },
                    tooltip:{ callbacks:{ label:ctx=>ctx.dataset.label+': '+ctx.parsed.y.toFixed(1)+'%' } }
                }
            }
        });
    }
})();
</script>
</body>
</html>