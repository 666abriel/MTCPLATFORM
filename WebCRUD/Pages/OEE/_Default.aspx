<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="_Default.aspx.vb" Inherits="WebCRUD._Default" %>

<!DOCTYPE html>
<html lang="en">
<head runat="server">
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>OEE Dashboard - DRIVE Production</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet"/>
    <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.0/dist/chart.umd.min.js"></script>
    <style>
        :root {
            --primary:   #0055A4;
            --secondary: #00A651;
            --warning:   #F5A623;
            --danger:    #D0021B;
            --bg:        #F0F2F5;
            --card:      #FFFFFF;
            --border:    #E2E8F0;
            --text:      #1A202C;
            --muted:     #718096;
        }
        * { box-sizing: border-box; margin: 0; padding: 0; }
        body { font-family: 'Inter', sans-serif; background: var(--bg); color: var(--text); }

        /* ── TOP BAR ── */
        .topbar {
            background: var(--primary);
            color: #fff;
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding: 0 24px;
            height: 56px;
            box-shadow: 0 2px 8px rgba(0,0,0,.2);
        }
        .topbar-brand { display: flex; align-items: center; gap: 12px; }
        .topbar-brand .logo { font-size: 22px; font-weight: 700; letter-spacing: 1px; }
        .topbar-brand .subtitle { font-size: 12px; opacity: .8; }
        .topbar-nav { display: flex; gap: 4px; }
        .topbar-nav a {
            color: rgba(255,255,255,.8);
            text-decoration: none;
            padding: 6px 14px;
            border-radius: 6px;
            font-size: 13px;
            font-weight: 500;
            transition: background .15s;
        }
        .topbar-nav a:hover, .topbar-nav a.active { background: rgba(255,255,255,.2); color: #fff; }

        /* ── MAIN LAYOUT ── */
        .container { max-width: 1600px; margin: 0 auto; padding: 20px 24px; }

        /* ── FILTER BAR ── */
        .filter-bar {
            background: var(--card);
            border: 1px solid var(--border);
            border-radius: 10px;
            padding: 14px 20px;
            display: flex;
            align-items: center;
            gap: 16px;
            flex-wrap: wrap;
            margin-bottom: 20px;
        }
        .filter-bar label { font-size: 13px; font-weight: 500; color: var(--muted); }
        .filter-bar select, .filter-bar input {
            border: 1px solid var(--border);
            border-radius: 6px;
            padding: 6px 10px;
            font-size: 13px;
            background: #fff;
            color: var(--text);
        }
        .btn {
            padding: 7px 18px;
            border-radius: 6px;
            font-size: 13px;
            font-weight: 600;
            cursor: pointer;
            border: none;
            transition: opacity .15s;
        }
        .btn:hover { opacity: .85; }
        .btn-primary { background: var(--primary); color: #fff; }
        .btn-success { background: var(--secondary); color: #fff; }
        .btn-outline  {
            background: transparent;
            border: 1px solid var(--primary);
            color: var(--primary);
        }

        /* ── KPI CARDS ── */
        .kpi-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 16px;
            margin-bottom: 20px;
        }
        .kpi-card {
            background: var(--card);
            border: 1px solid var(--border);
            border-radius: 10px;
            padding: 18px 20px;
            display: flex;
            flex-direction: column;
            gap: 6px;
        }
        .kpi-card .kpi-label { font-size: 12px; font-weight: 600; color: var(--muted); text-transform: uppercase; letter-spacing: .6px; }
        .kpi-card .kpi-value { font-size: 32px; font-weight: 700; line-height: 1; }
        .kpi-card .kpi-sub   { font-size: 12px; color: var(--muted); }
        .kpi-card.oee   { border-left: 4px solid var(--primary); }
        .kpi-card.avail { border-left: 4px solid var(--secondary); }
        .kpi-card.perf  { border-left: 4px solid var(--warning); }
        .kpi-card.qual  { border-left: 4px solid #805AD5; }
        .kpi-card.down  { border-left: 4px solid var(--danger); }

        /* ── GAUGE ── */
        .gauge-wrap { position: relative; width: 80px; height: 44px; margin-top: 4px; }
        .gauge-bar { width: 100%; height: 8px; background: var(--border); border-radius: 4px; }
        .gauge-fill { height: 8px; border-radius: 4px; transition: width .5s; }
        .oee   .gauge-fill { background: var(--primary); }
        .avail .gauge-fill { background: var(--secondary); }
        .perf  .gauge-fill { background: var(--warning); }
        .qual  .gauge-fill { background: #805AD5; }

        /* ── CHARTS ROW ── */
        .charts-row {
            display: grid;
            grid-template-columns: 2fr 1fr;
            gap: 16px;
            margin-bottom: 20px;
        }
        .card {
            background: var(--card);
            border: 1px solid var(--border);
            border-radius: 10px;
            overflow: hidden;
        }
        .card-header {
            padding: 14px 20px;
            border-bottom: 1px solid var(--border);
            display: flex;
            align-items: center;
            justify-content: space-between;
        }
        .card-header h3 { font-size: 14px; font-weight: 600; }
        .card-body { padding: 16px 20px; }
        .chart-container { position: relative; height: 260px; }

        /* ── TABLE ── */
        .table-wrap { overflow-x: auto; }
        table { width: 100%; border-collapse: collapse; font-size: 13px; }
        thead th {
            background: #F7FAFC;
            padding: 10px 12px;
            text-align: left;
            font-size: 11px;
            font-weight: 600;
            color: var(--muted);
            text-transform: uppercase;
            letter-spacing: .5px;
            white-space: nowrap;
            border-bottom: 1px solid var(--border);
        }
        tbody tr { border-bottom: 1px solid var(--border); transition: background .1s; }
        tbody tr:hover { background: #F7FAFC; }
        tbody td { padding: 10px 12px; }
        .badge {
            display: inline-block;
            padding: 2px 10px;
            border-radius: 999px;
            font-size: 11px;
            font-weight: 600;
        }
        .badge-green  { background: #C6F6D5; color: #276749; }
        .badge-yellow { background: #FEFCBF; color: #744210; }
        .badge-red    { background: #FED7D7; color: #9B2C2C; }

        /* ── BOTTOM ROW ── */
        .bottom-row { display: grid; grid-template-columns: 1fr 1fr; gap: 16px; margin-bottom: 20px; }

        /* ── MESSAGES ── */
        .msg-success { background: #C6F6D5; color: #276749; padding: 10px 16px; border-radius: 6px; font-size: 13px; font-weight: 500; margin-bottom: 12px; }
        .msg-error   { background: #FED7D7; color: #9B2C2C; padding: 10px 16px; border-radius: 6px; font-size: 13px; font-weight: 500; margin-bottom: 12px; }

        /* ── UPLOAD SECTION ── */
        .upload-grid { display: grid; grid-template-columns: repeat(3, 1fr); gap: 16px; margin-bottom: 20px; }
        .upload-card { background: var(--card); border: 1px solid var(--border); border-radius: 10px; padding: 20px; }
        .upload-card h4 { font-size: 14px; font-weight: 600; margin-bottom: 12px; }
        .upload-card .file-input-wrap {
            border: 2px dashed var(--border);
            border-radius: 8px;
            padding: 16px;
            text-align: center;
            margin-bottom: 12px;
            cursor: pointer;
            transition: border-color .2s;
        }
        .upload-card .file-input-wrap:hover { border-color: var(--primary); }
        .upload-card .file-input-wrap input[type=file] { display: none; }
        .upload-card .file-input-wrap label { font-size: 13px; color: var(--muted); cursor: pointer; }
        .upload-card .file-name { font-size: 12px; color: var(--primary); font-weight: 500; min-height: 18px; }

        /* ── LOADING ── */
        .spinner { display: none; width: 20px; height: 20px; border: 3px solid #ddd; border-top-color: var(--primary); border-radius: 50%; animation: spin .7s linear infinite; }
        @keyframes spin { to { transform: rotate(360deg); } }

        /* ── RESPONSIVE ── */
        @media (max-width: 900px) {
            .charts-row, .bottom-row, .upload-grid { grid-template-columns: 1fr; }
        }
    </style>
</head>
<body>

<!-- TOP BAR -->
<div class="topbar">
    <div class="topbar-brand">
        <span class="logo">📊 OEE</span>
        <div>
            <div style="font-weight:600;font-size:15px;">DRIVE Production Dashboard</div>
            <div class="subtitle">Overall Equipment Effectiveness</div>
        </div>
    </div>
    <div class="topbar-nav">
        <a href="_Default.aspx" class="active">Dashboard</a>
        <a href="_Upload.aspx">Upload Data</a>
        <a href="_Report.aspx">Weekly Report</a>
    </div>
</div>

<div class="container">
    <form id="frmMain" runat="server">

        <!-- MESSAGES -->
        <asp:Label ID="lblMsg" runat="server" Visible="false" />

        <!-- FILTER BAR -->
        <div class="filter-bar">
            <label>Year</label>
            <asp:DropDownList ID="ddlYear" runat="server" AutoPostBack="false" />

            <label>Week</label>
            <asp:DropDownList ID="ddlWeek" runat="server" AutoPostBack="false" />

            <label>Line</label>
            <asp:DropDownList ID="ddlLine" runat="server" AutoPostBack="false">
                <asp:ListItem Value="">— All Lines —</asp:ListItem>
            </asp:DropDownList>

            <asp:Button ID="btnFilter" runat="server" Text="Apply Filter"
                        CssClass="btn btn-primary" OnClick="btnFilter_Click" />
            <asp:Button ID="btnCalc"   runat="server" Text="⟳ Recalculate OEE"
                        CssClass="btn btn-outline" OnClick="btnCalc_Click" />
        </div>

        <!-- KPI CARDS -->
        <div class="kpi-grid">
            <div class="kpi-card oee">
                <div class="kpi-label">Overall OEE</div>
                <div class="kpi-value" id="kpiOEE">
                    <asp:Label ID="lblOEE" runat="server" Text="—" />
                </div>
                <div class="gauge-bar"><div class="gauge-fill" id="gaugeOEE" style="width:0%"></div></div>
                <div class="kpi-sub">Target: 65%</div>
            </div>
            <div class="kpi-card avail">
                <div class="kpi-label">Availability</div>
                <div class="kpi-value">
                    <asp:Label ID="lblAvail" runat="server" Text="—" />
                </div>
                <div class="gauge-bar"><div class="gauge-fill" id="gaugeAvail" style="width:0%"></div></div>
                <div class="kpi-sub">UPT / SPT</div>
            </div>
            <div class="kpi-card perf">
                <div class="kpi-label">Performance</div>
                <div class="kpi-value">
                    <asp:Label ID="lblPerf" runat="server" Text="—" />
                </div>
                <div class="gauge-bar"><div class="gauge-fill" id="gaugePerf" style="width:0%"></div></div>
                <div class="kpi-sub">RT / UPT</div>
            </div>
            <div class="kpi-card qual">
                <div class="kpi-label">Quality</div>
                <div class="kpi-value">
                    <asp:Label ID="lblQual" runat="server" Text="—" />
                </div>
                <div class="gauge-bar"><div class="gauge-fill" id="gaugeQual" style="width:0%"></div></div>
                <div class="kpi-sub">UT(good) / RT</div>
            </div>
            <div class="kpi-card down">
                <div class="kpi-label">Total Downtime</div>
                <div class="kpi-value">
                    <asp:Label ID="lblDowntime" runat="server" Text="—" />
                </div>
                <div class="kpi-sub">hours (Andon)</div>
            </div>
        </div>

        <!-- CHARTS ROW -->
        <div class="charts-row">
            <div class="card">
                <div class="card-header">
                    <h3>OEE Weekly Trend</h3>
                    <span style="font-size:12px;color:var(--muted)">Last 12 Weeks</span>
                </div>
                <div class="card-body">
                    <div class="chart-container">
                        <canvas id="chartTrend"></canvas>
                    </div>
                </div>
            </div>
            <div class="card">
                <div class="card-header"><h3>OEE by Line</h3></div>
                <div class="card-body">
                    <div class="chart-container">
                        <canvas id="chartByLine"></canvas>
                    </div>
                </div>
            </div>
        </div>

        <!-- STATION TABLE -->
        <div class="card" style="margin-bottom:20px">
            <div class="card-header">
                <h3>Station Detail</h3>
                <asp:Label ID="lblWeekLabel" runat="server" style="font-size:12px;color:var(--muted)" />
            </div>
            <div class="card-body" style="padding:0">
                <div class="table-wrap">
                    <asp:GridView ID="gvStation" runat="server"
                        AutoGenerateColumns="false"
                        CssClass="oee-table"
                        GridLines="None"
                        ShowHeaderWhenEmpty="true"
                        EmptyDataText="No data. Please upload weekly files and recalculate.">
                        <Columns>
                            <asp:BoundField DataField="LineName"        HeaderText="Line"         />
                            <asp:BoundField DataField="StationDesc"     HeaderText="Station"      />
                            <asp:BoundField DataField="SPT"             HeaderText="SPT (h)"      DataFormatString="{0:N2}" />
                            <asp:BoundField DataField="Downtime"        HeaderText="DT (h)"       DataFormatString="{0:N2}" />
                            <asp:BoundField DataField="UPT"             HeaderText="UPT (h)"      DataFormatString="{0:N2}" />
                            <asp:BoundField DataField="RT"              HeaderText="RT (h)"       DataFormatString="{0:N2}" />
                            <asp:BoundField DataField="UT_Good"         HeaderText="UT Good (h)"  DataFormatString="{0:N2}" />
                            <asp:BoundField DataField="UT_Bad"          HeaderText="UT Bad (h)"   DataFormatString="{0:N2}" />
                            <asp:BoundField DataField="Availability_Pct" HeaderText="Avail %"     DataFormatString="{0:N1}" />
                            <asp:BoundField DataField="Performance_Pct"  HeaderText="Perf %"      DataFormatString="{0:N1}" />
                            <asp:BoundField DataField="Quality_Pct"      HeaderText="Qual %"      DataFormatString="{0:N1}" />
                            <asp:TemplateField HeaderText="OEE %">
                                <ItemTemplate>
                                    <span class='badge <%# GetOEEBadgeClass(Container.DataItem("OEE_Pct")) %>'>
                                        <%# String.Format("{0:N1}", Container.DataItem("OEE_Pct")) %>%
                                    </span>
                                </ItemTemplate>
                            </asp:TemplateField>
                        </Columns>
                    </asp:GridView>
                </div>
            </div>
        </div>

        <!-- BOTTOM ROW: Andon + Line Summary -->
        <div class="bottom-row">
            <div class="card">
                <div class="card-header"><h3>Top Downtime Issues (Andon)</h3></div>
                <div class="card-body" style="padding:0">
                    <div class="table-wrap">
                        <asp:GridView ID="gvAndon" runat="server"
                            AutoGenerateColumns="false"
                            GridLines="None"
                            EmptyDataText="No Andon data available.">
                            <Columns>
                                <asp:BoundField DataField="NodeName"       HeaderText="Line"    />
                                <asp:BoundField DataField="Issue"          HeaderText="Issue"   />
                                <asp:BoundField DataField="EventCount"     HeaderText="Events"  />
                                <asp:BoundField DataField="Total_BD_Hours" HeaderText="Hours"   DataFormatString="{0:N2}" />
                            </Columns>
                        </asp:GridView>
                    </div>
                </div>
            </div>
            <div class="card">
                <div class="card-header"><h3>Line Summary</h3></div>
                <div class="card-body" style="padding:0">
                    <div class="table-wrap">
                        <asp:GridView ID="gvLineSummary" runat="server"
                            AutoGenerateColumns="false"
                            GridLines="None"
                            EmptyDataText="No data available.">
                            <Columns>
                                <asp:BoundField DataField="LineName"          HeaderText="Line"      />
                                <asp:BoundField DataField="Avg_Availability"  HeaderText="Avail %"   DataFormatString="{0:N1}" />
                                <asp:BoundField DataField="Avg_Performance"   HeaderText="Perf %"    DataFormatString="{0:N1}" />
                                <asp:BoundField DataField="Avg_Quality"       HeaderText="Qual %"    DataFormatString="{0:N1}" />
                                <asp:BoundField DataField="Avg_OEE"           HeaderText="OEE %"     DataFormatString="{0:N1}" />
                                <asp:BoundField DataField="Total_Downtime"    HeaderText="DT (h)"    DataFormatString="{0:N2}" />
                            </Columns>
                        </asp:GridView>
                    </div>
                </div>
            </div>
        </div>

        <!-- HIDDEN FIELDS for chart data -->
        <asp:HiddenField ID="hfTrendLabels"    runat="server" />
        <asp:HiddenField ID="hfTrendOEE"       runat="server" />
        <asp:HiddenField ID="hfTrendAvail"     runat="server" />
        <asp:HiddenField ID="hfTrendPerf"      runat="server" />
        <asp:HiddenField ID="hfTrendQual"      runat="server" />
        <asp:HiddenField ID="hfLineLabels"     runat="server" />
        <asp:HiddenField ID="hfLineOEE"        runat="server" />
        <asp:HiddenField ID="hfKpiOEE"         runat="server" />
        <asp:HiddenField ID="hfKpiAvail"       runat="server" />
        <asp:HiddenField ID="hfKpiPerf"        runat="server" />
        <asp:HiddenField ID="hfKpiQual"        runat="server" />

    </form>
</div>

<script>
(function () {
    function val(id) {
        var el = document.getElementById(id);
        return el ? el.value : '';
    }
    function parseArr(s) {
        try { return JSON.parse(s); } catch(e) { return []; }
    }

    // Gauges
    function setGauge(id, pct) {
        var el = document.getElementById(id);
        if (el) el.style.width = Math.min(pct, 100) + '%';
    }
    setGauge('gaugeOEE',   parseFloat(val('<%= hfKpiOEE.ClientID %>')));
    setGauge('gaugeAvail', parseFloat(val('<%= hfKpiAvail.ClientID %>')));
    setGauge('gaugePerf',  parseFloat(val('<%= hfKpiPerf.ClientID %>')));
    setGauge('gaugeQual',  parseFloat(val('<%= hfKpiQual.ClientID %>')));

    // Trend Chart
    var trendLabels = parseArr(val('<%= hfTrendLabels.ClientID %>'));
    var trendOEE    = parseArr(val('<%= hfTrendOEE.ClientID %>'));
    var trendAvail  = parseArr(val('<%= hfTrendAvail.ClientID %>'));
    var trendPerf   = parseArr(val('<%= hfTrendPerf.ClientID %>'));
    var trendQual   = parseArr(val('<%= hfTrendQual.ClientID %>'));

    if (trendLabels.length > 0) {
        new Chart(document.getElementById('chartTrend'), {
            type: 'line',
            data: {
                labels: trendLabels,
                datasets: [
                    { label: 'OEE',          data: trendOEE,   borderColor: '#0055A4', backgroundColor: 'rgba(0,85,164,.1)', tension: .3, fill: true, pointRadius: 4 },
                    { label: 'Availability', data: trendAvail, borderColor: '#00A651', backgroundColor: 'transparent', tension: .3, borderDash: [4,3] },
                    { label: 'Performance',  data: trendPerf,  borderColor: '#F5A623', backgroundColor: 'transparent', tension: .3, borderDash: [4,3] },
                    { label: 'Quality',      data: trendQual,  borderColor: '#805AD5', backgroundColor: 'transparent', tension: .3, borderDash: [4,3] }
                ]
            },
            options: {
                responsive: true, maintainAspectRatio: false,
                scales: {
                    y: { min: 0, max: 100, ticks: { callback: v => v + '%', font: { size: 11 } }, grid: { color: '#edf2f7' } },
                    x: { ticks: { font: { size: 11 } } }
                },
                plugins: {
                    legend: { position: 'bottom', labels: { font: { size: 11 }, boxWidth: 12 } },
                    tooltip: { callbacks: { label: ctx => ctx.dataset.label + ': ' + ctx.parsed.y.toFixed(1) + '%' } }
                }
            }
        });
    }

    // By-Line Chart
    var lineLabels = parseArr(val('<%= hfLineLabels.ClientID %>'));
    var lineOEE    = parseArr(val('<%= hfLineOEE.ClientID %>'));

    if (lineLabels.length > 0) {
        var colors = lineOEE.map(v => v >= 65 ? '#00A651' : v >= 50 ? '#F5A623' : '#D0021B');
        new Chart(document.getElementById('chartByLine'), {
            type: 'bar',
            data: {
                labels: lineLabels,
                datasets: [{ label: 'OEE %', data: lineOEE, backgroundColor: colors, borderRadius: 5 }]
            },
            options: {
                indexAxis: 'y',
                responsive: true, maintainAspectRatio: false,
                scales: {
                    x: { min: 0, max: 100, ticks: { callback: v => v + '%', font: { size: 11 } } },
                    y: { ticks: { font: { size: 11 } } }
                },
                plugins: {
                    legend: { display: false },
                    tooltip: { callbacks: { label: ctx => 'OEE: ' + ctx.parsed.x.toFixed(1) + '%' } },
                    annotation: {}
                }
            }
        });
    }
})();
</script>

</body>
</html>