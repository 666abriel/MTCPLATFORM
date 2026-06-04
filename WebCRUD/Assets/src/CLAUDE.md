# WebCRUD – AI Agent Reference Guide

> Manufacturing Operations Platform — ASP.NET Web Forms, VB.NET, .NET 4.8  
> Primary database: SQL Server at `10.155.128.50`, database `DB_Drive1`

---

## 1. Technology Stack

| Layer | Technology |
|-------|-----------|
| Language | VB.NET (not C#) |
| Framework | ASP.NET Web Forms (.NET 4.8) |
| Frontend | Bootstrap 5, Chart.js 4.4.1, ECharts |
| Database | SQL Server (SqlClient, parameterised queries only) |
| JSON | `System.Web.Script.Serialization.JavaScriptSerializer` |
| PDF | iText7 / iTextSharp |
| Excel | EPPlus 4.5.3.3 |
| AI/LLM | Ollama local LLM (`qwen3-vl:8b`) via HTTP handlers |
| Auth | Custom session-based (no ASP.NET Membership) |
| Localisation | `id-ID` (Indonesian) |

---

## 2. Project Layout

```
WebCRUD/
├── main.aspx / main.aspx.vb        ← iframe-based master layout
├── Web.config                       ← app settings, handlers, security headers
├── packages.config                  ← NuGet packages
├── Assets/
│   ├── css/   mfg-theme.css, site.css
│   ├── js/    echarts.min.js
│   ├── fonts/
│   └── src/   CLAUDE.md  ← you are here
├── Controls/
│   ├── header.aspx / header1.aspx
│   └── sidebar.aspx / sidebar1.aspx
└── Pages/
    ├── Auth/           login.aspx
    ├── Home/           home.aspx
    ├── Jig/            jiglist, jigmaterial, jigoperator …
    ├── Equipment/      equipmentlist.aspx
    ├── OEE/            oee.aspx, Dashboard.aspx (static demo data)
    ├── OEE-/           Dashboard.aspx  ← LIVE DB dashboard (primary)
    │                   Dashboard1.aspx, MTM.aspx, Upload.aspx
    ├── PM/             preventivemaintenance.aspx
    ├── DBEditor/       db_editor.aspx, db_addform.aspx
    ├── ProductLine/    productline.aspx, e2esetting.aspx
    ├── MaintenanceSchedule/
    ├── LabelSetting/
    ├── ISDList/
    ├── PCPerformance/
    ├── User/           user.aspx, changepassword.aspx
    ├── TechBot/        techbot.aspx, ChatHandler.ashx  ← Ollama AI chat
    └── Backup/
```

---

## 3. Database

### Connection String
```
Server=10.155.128.50; Database=DB_Drive1; User=automation; Password=Pass1234; TrustServerCertificate=True
```

### Key Tables

#### `OEE_Weekly`
OEE metrics per station per ISO week.

| Column | Type | Notes |
|--------|------|-------|
| YearNum | int | ISO year |
| WeekNum | int | ISO week 1–53 |
| LineName | nvarchar | e.g. "LINE-A" |
| StationDesc | nvarchar | e.g. "WELD-01" |
| SPT | decimal | Scheduled Production Time (hours) |
| POT | decimal | Planned Operating Time |
| Downtime | decimal | Total downtime (hours) |
| UPT | decimal | Unplanned downtime |
| RT | decimal | Repair time |
| UT_Good | decimal | Uptime good units |
| UT_Bad | decimal | Uptime bad units |
| Availability | decimal | 0–1 ratio (multiply ×100 for %) |
| Performance | decimal | 0–1 ratio |
| Quality | decimal | 0–1 ratio |
| OEE | decimal | 0–1 ratio |

#### `WeeklyAndon`
Andon/breakdown events.

| Column | Type | Notes |
|--------|------|-------|
| YearNum | int | |
| WeekNum | int | |
| NodeName | nvarchar | Line name |
| Issue | nvarchar | Issue category (nullable) |
| BD_Hours | decimal | Breakdown duration hours |
| TSDate | datetime | Timestamp |
| Shift | int | 1/2/3 |
| CommentAct | nvarchar | Corrective action text |
| UserNameNorm | nvarchar | Technician name |

#### `MasterStation`
Master list of lines and stations.

| Column | Type | Notes |
|--------|------|-------|
| LineName | nvarchar | |
| StationDesc | nvarchar | |
| IsActive | bit | Filter with `WHERE IsActive=1` |

---

## 4. Architecture Patterns

### 4.1 WebForms Code-Behind (3 files per page)

Every page has three files that must stay in sync:

| File | Role |
|------|------|
| `Page.aspx` | HTML markup + server control declarations |
| `Page.aspx.vb` | Code-behind logic (Partial Class) |
| `Page.aspx.designer.vb` | Auto-declarations of server controls (Protected WithEvents …) |

**Critical rule:** Every `<asp:HiddenField ID="hf…" runat="server"/>` in the ASPX must have a matching `Protected WithEvents hf… As Global.System.Web.UI.WebControls.HiddenField` in the designer.vb. Mismatches cause `BC30451` compile errors.

### 4.2 Data Bridge Pattern (OEE- Dashboard)

Server fills hidden fields with JSON → client JS reads and renders charts.

```vb
' Server side (Page_Load)
hfOEE.Value = JS.Serialize(rows)   ' writes JSON into hidden field
```

```javascript
// Client side
const data = JSON.parse(document.getElementById('hfOEE').value || '[]');
```

No AJAX — the page does a full form POST when the filter changes.

### 4.3 Filter Submit Flow

```
User picks period/line → JS writes to hdnYrFrom/hdnYrTo/hdnWkFrom/hdnWkTo/hdnLine/hdnStation
→ document.getElementById('frmMain').submit()
→ Page_Load → GetFilter() reads hidden fields → SQL queries → hf*.Value = JSON
→ Page re-renders → initCharts() reads hf* and draws charts
```

### 4.4 Session Auth

Every protected page checks:

```vb
If Session("Username") Is Nothing Then
    Response.Redirect("~/Pages/Auth/login.aspx")
End If
```

---

## 5. VB.NET Coding Rules

### 5.1 Lambda Syntax — CRITICAL

VB.NET does NOT allow multiple statements in a single-line lambda. This is a compiler error:

```vb
' WRONG — BC36918
QueryJSON(conn, sql, Sub(cmd) : cmd.Parameters.Add("@x", x) : cmd.Parameters.Add("@y", y) : End Sub, ...)
```

Use multi-line lambdas or (better) just inline the `Using` block:

```vb
' CORRECT — inline Using block
Dim rows As New List(Of Dictionary(Of String, Object))()
Using cmd As New SqlCommand(sql, conn)
    cmd.Parameters.AddWithValue("@yr", yr)
    cmd.Parameters.AddWithValue("@wk", wk)
    Using dr = cmd.ExecuteReader()
        While dr.Read()
            rows.Add(New Dictionary(Of String, Object) From {
                {"line", dr("line").ToString()},
                {"oee",  Dbl(dr, "oee")}
            })
        End While
    End Using
End Using
Return JS.Serialize(rows)
```

### 5.2 SQL — Always Parameterised

Never concatenate user input into SQL strings. Use `AddWithValue`:

```vb
cmd.Parameters.AddWithValue("@yr", yr)
cmd.Parameters.AddWithValue("@line", ln)
```

### 5.3 Null-Safe Helpers

Use these helpers when reading SqlDataReader values:

```vb
Private Shared Function Dbl(dr As SqlDataReader, col As String) As Double
    If IsDBNull(dr(col)) Then Return 0.0
    Dim d As Double
    If Double.TryParse(dr(col).ToString(), d) Then Return d
    Return 0.0
End Function

Private Shared Function Int_(dr As SqlDataReader, col As String) As Integer
    If IsDBNull(dr(col)) Then Return 0
    Dim i As Integer
    If Integer.TryParse(dr(col).ToString(), i) Then Return i
    Return 0
End Function
```

### 5.4 Cross-Year Week Range

When a filter spans two calendar years, the WHERE clause must handle three cases:

```vb
Private Function RangeWhere(tbl As String, yf As Integer, wf As Integer,
                            yt As Integer, wt As Integer) As String
    If yf = yt Then
        Return $"{tbl}.YearNum=@yrFrom AND {tbl}.WeekNum BETWEEN @wkFrom AND @wkTo"
    Else
        Return $"(({tbl}.YearNum=@yrFrom AND {tbl}.WeekNum>=@wkFrom)" &
               $" OR ({tbl}.YearNum=@yrTo AND {tbl}.WeekNum<=@wkTo)" &
               $" OR ({tbl}.YearNum>@yrFrom AND {tbl}.YearNum<@yrTo))"
    End If
End Function
```

Parameters needed: `@yrFrom`, `@wkFrom`, `@yrTo`, `@wkTo`.

---

## 6. OEE- Dashboard (Primary Live Dashboard)

**Location:** `Pages/OEE-/Dashboard.aspx` + `Dashboard.aspx.vb` + `Dashboard.aspx.designer.vb`

### 6.1 Filter Bar

8 input panes (period × mode), toggled by JS:

| Pane ID | Period | Mode |
|---------|--------|------|
| `pane-daily-single` | Daily | Single date |
| `pane-daily-range` | Daily | Date range |
| `pane-weekly-single` | Weekly | Single week *(default)* |
| `pane-weekly-range` | Weekly | Week range |
| `pane-monthly-single` | Monthly | Single month |
| `pane-monthly-range` | Monthly | Month range |
| `pane-yearly-single` | Yearly | Single year |
| `pane-yearly-range` | Yearly | Year range |

JS converts the selected period/mode into ISO week numbers before submitting.

### 6.2 Hidden Fields

| Field | Direction | Content |
|-------|-----------|---------|
| `hdnYrFrom` | JS → Server | Filter year from |
| `hdnYrTo` | JS → Server | Filter year to |
| `hdnWkFrom` | JS → Server | Filter week from |
| `hdnWkTo` | JS → Server | Filter week to |
| `hdnLine` | JS → Server | Selected line name (or empty) |
| `hdnStation` | JS → Server | Selected station (or empty) |
| `hfLines` | Server → JS | JSON: `[{line, station}]` for dropdowns |
| `hfKPIs` | Server → JS | JSON: `{avgOEE, avgAvail, avgPerf, avgQual, lineCount, stationCount, totalDT, totalEv}` |
| `hfOEE` | Server → JS | JSON array: per-station OEE data |
| `hfOEETrend` | Server → JS | JSON array: weekly trend by line |
| `hfLineSumm` | Server → JS | JSON array: line-level summary |
| `hfAndonLine` | Server → JS | JSON array: andon by line+week |
| `hfAndonIssue` | Server → JS | JSON array: andon by issue |
| `hfAndonDaily` | Server → JS | JSON array: andon by date |
| `hfAndonShift` | Server → JS | JSON array: andon by shift |
| `hfAndonILW` | Server → JS | JSON array: issue × line × week matrix |
| `hfMTTR` | Server → JS | JSON array: MTTR by technician |
| `hfIncidents` | Server → JS | JSON array: top 200 breakdown incidents |
| `hfMeta` | Server → JS | JSON: `{year, wkLabel, yrFrom, wkFrom, yrTo, wkTo, line, station, updated}` |

### 6.3 KPI Cards

Four clickable cards: OEE, Availability, Performance, Quality.  
Clicking calls `showDetail('oee')` / `showDetail('avail')` etc., opening a modal with Chart.js breakdown.

### 6.4 Code-Behind Functions (`Dashboard.aspx.vb`)

| Function | Returns | Description |
|----------|---------|-------------|
| `GetFilter()` | Tuple | Reads hdnYr*/hdnWk*/hdnLine/hdnStation |
| `LoadAllData()` | void | Opens connection, calls all Load* functions |
| `LoadLineStation(conn)` | JSON | MasterStation list for dropdowns |
| `LoadOEEStations(conn,…)` | JSON | Per-station OEE values |
| `LoadOEETrend(conn,…)` | JSON | Weekly trend aggregated by line |
| `LoadLineSummary(conn,…)` | JSON | Line averages for latest week |
| `LoadAndonByLine(conn,…)` | JSON | Breakdowns grouped by line+week |
| `LoadAndonByIssue(conn,…)` | JSON | Breakdowns grouped by issue |
| `LoadAndonDaily(conn,…)` | JSON | Daily event count and hours |
| `LoadAndonShift(conn,…)` | JSON | Breakdown by shift |
| `LoadAndonILW(conn,…)` | JSON | Issue × Line × Week matrix |
| `LoadMTTR(conn,…)` | JSON | Mean time to repair per technician |
| `LoadIncidents(conn,…)` | JSON | Top 200 longest breakdowns |
| `LoadKPIs(conn,…)` | JSON | Summary KPI values for cards |

---

## 7. Other Dashboard (OEE/Dashboard.aspx)

Static demo page — no real DB connection. Uses embedded JS sample data. Useful as a UI prototype reference. Does NOT share code-behind with `OEE-/`.

---

## 8. HTTP Handlers (EngineAI / TechBot)

Custom `.ashx` handlers registered in Web.config:

| Path | Verb | Purpose |
|------|------|---------|
| `api/chat.ashx` | POST | Send message to Ollama LLM |
| `api/upload.ashx` | POST | Upload document for RAG |
| `api/delete.ashx` | POST | Delete uploaded document |
| `api/health.ashx` | GET | Check Ollama server status |
| `api/models.ashx` | GET | List available Ollama models |
| `api/pull.ashx` | POST | Pull a new model into Ollama |

Ollama base URL: `http://localhost:11434` (AppSettings key: `OllamaBaseUrl`)  
Default model: `qwen3-vl:8b` (AppSettings key: `DefaultModel`)

---

## 9. Web.config Key Settings

```xml
<appSettings>
  <add key="AppName"               value="EngineAI" />
  <add key="MaxFileUploadMB"       value="40" />
  <add key="SessionTimeoutMinutes" value="60" />
  <add key="OllamaBaseUrl"         value="http://localhost:11434" />
  <add key="DefaultModel"          value="qwen3-vl:8b" />
  <add key="ChunkSize"             value="800" />
  <add key="ChunkOverlap"          value="120" />
  <add key="TopKChunks"            value="7" />
</appSettings>
```

Security headers set: `X-Content-Type-Options: nosniff`, `X-Frame-Options: SAMEORIGIN`, `X-XSS-Protection: 1; mode=block`.

---

## 10. Common Errors and Fixes

| Error | Cause | Fix |
|-------|-------|-----|
| `BC30451 'hfXxx' is not declared` | Control in ASPX but missing from designer.vb | Add `Protected WithEvents hfXxx As Global.System.Web.UI.WebControls.HiddenField` to designer.vb |
| `BC30451 'ddlXxx' is not declared` | Designer.vb declares a control removed from ASPX | Remove the stale declaration from designer.vb |
| `BC36918 Single-line statement lambdas must include exactly one statement` | Multi-statement `Sub(cmd) : ... : End Sub` | Replace with inline `Using cmd / Using dr / While dr.Read()` block |
| `BC30027 'End Function' expected` | Usually caused by unclosed lambda or mismatched block | Check each `Function`/`Sub` is properly terminated |
| `Page shows "DB unavailable"` | SQL Server unreachable or credentials wrong | Check `ConnStr` in code-behind; verify DB_Drive1 is online |
| Charts empty on first load | Hidden fields default to empty string | `GetFilter()` returns defaults (current year, current–1 week) which is correct |

---

## 11. Adding a New Page

1. Create `Pages/ModuleName/Page.aspx` with `<%@ Page Language="VB" CodeFile="Page.aspx.vb" Inherits="PageClassName" %>`
2. Create `Page.aspx.vb` — `Partial Public Class PageClassName / Inherits System.Web.UI.Page`
3. Create `Page.aspx.designer.vb` — `Partial Public Class PageClassName` with `Protected WithEvents` for each server control
4. Add a navigation link in `Controls/sidebar.aspx` or `Controls/sidebar1.aspx`
5. Add session auth check in `Page_Load`

---

## 12. ISO Week Calculation

Server (VB.NET):
```vb
Private Function GetIsoWeek(d As DateTime) As Integer
    Dim day = Globalization.CultureInfo.InvariantCulture.Calendar.GetDayOfWeek(d)
    If day >= DayOfWeek.Monday AndAlso day <= DayOfWeek.Wednesday Then d = d.AddDays(3)
    Return Globalization.CultureInfo.InvariantCulture.Calendar.GetWeekOfYear(
        d, Globalization.CalendarWeekRule.FirstFourDayWeek, DayOfWeek.Monday)
End Function
```

Client (JavaScript):
```javascript
function getISOWeek(d) {
    const date = new Date(d);
    date.setHours(0,0,0,0);
    date.setDate(date.getDate() + 3 - (date.getDay()+6)%7);
    const week1 = new Date(date.getFullYear(),0,4);
    return 1 + Math.round(((date-week1)/86400000 - 3 + (week1.getDay()+6)%7)/7);
}
```
