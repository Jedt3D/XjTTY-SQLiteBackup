# Development Plan — XjTTY-SQLiteBackup

> Detailed phase breakdown with per-task progress tracking.
> Status legend: `[ ]` todo · `[~]` in progress · `[x]` done · `[-]` skipped

---

## Phase 0 — Project Setup ✅
**Goal:** Boilerplate, documentation, project scaffolding

- [x] Create Xojo Console Application boilerplate
- [x] Add xj-ttylib to project
- [x] Create `db/` folder with sample SQLite (sakila_master.sqlite)
- [x] Create `data-dict/` folder
- [x] Write `PROPOSAL.md` with TUI ASCII diagrams
- [x] Write `DEVELOPMENT_PLAN.md` (this file)
- [x] Initialize `CLAUDE.md` with project context
- [x] Initialize `CHANGELOG.md`
- [x] Initial git commit (sccs checkpoint)

---

## Phase 1 — Foundation & DB Layer
**Goal:** App skeleton runs, can open an SQLite database and list tables

### 1.1 App Entry Point
- [ ] Implement `App.Run()` — create `AppController`, call `controller.Start()`
- [ ] `XjEventLoop` setup: `AutoAlternateScreen = True`, `AutoHideCursor = True`
- [ ] Wire `SetOnKeyPress`, `SetOnTick`, `SetOnResize` delegates
- [ ] Graceful exit on `Q` key

### 1.2 AppController
- [ ] Create `AppController.xojo_code`
- [ ] Screen state enum: `kScreenDatabaseBrowser`, `kScreenTableList`, `kScreenTableData`, `kScreenExport`, `kScreenDataDict`, `kScreenHelp`
- [ ] `SetScreen(s As Integer)` — call `OnExit` on old, `OnEnter` on new, mark dirty
- [ ] `HandleKey(key As XjKeyEvent)` — dispatch to active screen
- [ ] `HandleTick(n As Integer)` — dispatch to active screen
- [ ] `HandleResize(w As Integer, h As Integer)` — re-layout and redraw
- [ ] `Render()` — create `XjCanvas`, solve layout, paint, diff-render to terminal

### 1.3 DBManager
- [ ] Create `DBManager.xojo_code`
- [ ] `Open(path As String) As Boolean` — `SQLiteDatabase.Connect`
- [ ] `Close()`
- [ ] `ListTables() As String()` — query `sqlite_master WHERE type='table'`
- [ ] `TableRowCount(tableName As String) As Integer` — `SELECT COUNT(*)`
- [ ] `TableColumnInfo(tableName As String) As TableColumnInfoItem()` — `PRAGMA table_info`
- [ ] `TablePageSize() As Integer` — `PRAGMA page_size`
- [ ] `TablePageCount() As Integer` — `PRAGMA page_count`
- [ ] `EstimatedTableSize(tableName As String) As Integer` — heuristic from page usage
- [ ] `QueryPage(tableName As String, offset As Integer, limit As Integer) As RowSet`
- [ ] `DatabaseInfo() As DatabaseInfoItem` — file path, size, encoding, page info

### 1.4 Smoke Test
- [ ] Verify `DBManager` opens `sakila_master.sqlite` and returns 16 tables
- [ ] Print table list to stdout (pre-TUI sanity check)
- [ ] sccs checkpoint: **"Phase 1: Foundation & DB layer complete"**

---

## Phase 2 — Main TUI Shell
**Goal:** Fullscreen app with 3-panel layout, keyboard navigation between panels, database list populated from `db/`

### 2.1 Layout Engine Integration
- [ ] Understand `XjLayoutSolver.Solve()` API
- [ ] Create root `XjWidget` tree: left panel (25%) + right panel (flex) + bottom info bar + key hint bar
- [ ] Layout rebuilds on `HandleResize`

### 2.2 DatabaseBrowserScreen
- [ ] Create `DatabaseBrowserScreen.xojo_code`
- [ ] `OnEnter()` — scan `db/` folder for `.sqlite` / `.db` files via `FolderItem`
- [ ] Render file list with cursor using `XjCanvas.WriteText` + `XjStyle` highlight
- [ ] `↑/↓` to move cursor
- [ ] `Enter` — call `DBManager.Open()`, transition to `TableListScreen`
- [ ] `Q` — stop event loop / quit

### 2.3 Status / Info Bar
- [ ] Render bottom info row: current DB name, table count, file size, encoding
- [ ] Render key hint row: context-sensitive one-liner

### 2.4 Panel Focus
- [ ] `Tab` cycles panel focus (left panel ↔ right panel)
- [ ] Focused panel draws highlighted border via `XjCanvas.DrawBox` with `XjStyle` accent color
- [ ] sccs checkpoint: **"Phase 2: TUI shell with database browser"**

---

## Phase 3 — Table Browser & Data Viewer
**Goal:** Browse tables with stats, page through row data

### 3.1 TableListScreen
- [ ] Create `TableListScreen.xojo_code`
- [ ] `OnEnter()` — call `DBManager.ListTables()`, load stats (row count, col count, estimated size)
- [ ] Render using `XjTable` widget: columns `Name | Rows | Cols | Size`
- [ ] Alternating row style (`mAltRowStyle`)
- [ ] `↑/↓` cursor, `Enter` → `TableDataScreen`, `B/Esc` → `DatabaseBrowserScreen`
- [ ] Left panel shows selected table's column schema

### 3.2 TableDataScreen
- [ ] Create `TableDataScreen.xojo_code`
- [ ] `OnEnter(tableName As String)` — load column headers, query first page
- [ ] Left panel: column list from `PRAGMA table_info` (name, type, PK indicator)
- [ ] Right panel: `XjTable` with paginated data
- [ ] `PgDn/PgUp` — load next/prev page via `DBManager.QueryPage()`
- [ ] `Home/End` — jump to first/last page
- [ ] `B/Esc` → `TableListScreen`

### 3.3 Spinner on Slow Queries
- [ ] Show `XjSpinner` while loading large tables
- [ ] Run query in tight `App.DoEvents` loop to keep UI responsive

### 3.4 Column Widths
- [ ] Auto-size columns based on data sampling (first 20 rows + header)
- [ ] Truncate with `…` via `XjTable.DrawAlignedCell` built-in behavior
- [ ] sccs checkpoint: **"Phase 3: Table browser and data viewer"**

---

## Phase 4 — Export Engine
**Goal:** Export full database or single table to SQL / CSV / JSON

### 4.1 ExportScreen (Overlay)
- [ ] Create `ExportScreen.xojo_code`
- [ ] Render as modal overlay: double-border box centered on screen using `XjCanvas.DrawBox`
- [ ] Two `XjSelectPrompt`-style lists: Scope (Full DB / Current Table) + Format (SQL / CSV / JSON)
- [ ] Auto-generate output filename: `exports/{name}_{YYYY-MM-DD}.{ext}`
- [ ] `Enter` → confirm and run export, `Esc` → cancel

### 4.2 ExportModule — SQL
- [ ] Create `ExportModule.xojo_code`
- [ ] `ExportSQL(db As DBManager, scope As Integer, targetPath As String)`
- [ ] For each table: emit `CREATE TABLE IF NOT EXISTS` from `PRAGMA table_info`
- [ ] Batch INSERT: 500 rows per statement, use `TextOutputStream` for streaming
- [ ] Handle NULL values, quote strings with `''` escaping

### 4.3 ExportModule — CSV
- [ ] `ExportCSV(db As DBManager, tableName As String, targetPath As String)`
- [ ] Header row = column names
- [ ] Quote fields containing commas/newlines/quotes (RFC 4180)
- [ ] Streaming row-by-row write

### 4.4 ExportModule — JSON
- [ ] `ExportJSON(db As DBManager, tableName As String, targetPath As String)`
- [ ] Streaming: write `[` then `{col:val,...}` per row with `,` separator, then `]`
- [ ] Proper escaping: `\"`, `\\`, `\n`, `\r`, `\t`
- [ ] Detect numeric columns, omit quotes for integers/reals

### 4.5 Progress During Export
- [ ] Show `XjProgressBar` during export (based on row count / total rows)
- [ ] Show spinner for schema-only operations
- [ ] Show "Done! → exports/filename.sql" on completion
- [ ] Create `exports/` folder if it doesn't exist
- [ ] sccs checkpoint: **"Phase 4: Export engine (SQL/CSV/JSON)"**

---

## Phase 5 — Data Dictionary Generator
**Goal:** Generate self-contained HTML documentation for any open database

### 5.1 DataDictGenerator
- [ ] Create `DataDictGenerator.xojo_code`
- [ ] `Generate(db As DBManager, outputPath As String)` — main entry
- [ ] Collect: DB metadata, all table names, per-table column info, row counts, indexes
- [ ] Write HTML using string builder + `TextOutputStream`

### 5.2 HTML Template
- [ ] Self-contained single `.html` file (no CDN, inline CSS only)
- [ ] **Structure:**
  - `<head>`: inline CSS (clean table design, sticky top nav, left sidebar)
  - `<body>`: sidebar with table links + main content
  - Overview section: DB name, file size, tables count, encoding, generated timestamp
  - Per-table section: heading, row count, column table (name, type, nullable, default, PK, FK)
- [ ] Design reference: gsiems/db-dictionary structure, Colorlib clean table CSS
- [ ] Dark header, light body, alternating row shading, monospace type hints

### 5.3 DataDictScreen
- [ ] Create `DataDictScreen.xojo_code`
- [ ] Shows progress: `XjProgressBar` + checkmark list of processed tables
- [ ] On completion: show output path, `[Enter]` to dismiss
- [ ] `Esc` cancels mid-generation

### 5.4 Index Page
- [ ] If multiple databases were processed, generate an `index.html` in `data-dict/`
- [ ] Links to each database's dictionary with metadata summary
- [ ] sccs checkpoint: **"Phase 5: HTML data dictionary generator"**

---

## Phase 6 — Polish, Error Handling & Build
**Goal:** Production-quality app: error handling, help screen, clean build

### 6.1 Error Handling
- [ ] `DBManager` — handle file-not-found, locked, corrupt database gracefully
- [ ] Export — handle disk-full, permission errors
- [ ] All error messages shown in status bar (red `XjStyle`)

### 6.2 HelpScreen
- [ ] Create `HelpScreen.xojo_code`
- [ ] `?` or `H` opens help overlay from any screen
- [ ] Show full keybinding reference in `XjTable` (Key | Context | Action)
- [ ] `Esc` to close

### 6.3 Color Theme
- [ ] Define theme constants in `ThemeModule.xojo_code`
- [ ] Colors: accent cyan, success green, warning yellow, error red, muted gray
- [ ] All screen styles reference theme constants

### 6.4 Terminal Compatibility
- [ ] Test on macOS Terminal.app, iTerm2, and VS Code terminal
- [ ] Graceful degradation for terminals without true-color (use 256-color)
- [ ] Minimum terminal size guard: warn if < 80×24

### 6.5 Build Automation
- [ ] Verify `Build Automation.xojo_code` copies `db/` and `data-dict/` to build output
- [ ] Create `exports/` folder in build output via build step
- [ ] Code signing step (macOS) — document signing certificate requirement

### 6.6 Final Checklist
- [ ] All screens handle terminal resize cleanly
- [ ] No memory leaks: `DBManager.Close()` called on exit
- [ ] sccs checkpoint: **"Phase 6: Polish and production build"**

---

## Phase 7 — Documentation & Release
**Goal:** User-facing docs, final release build

- [ ] Update `CLAUDE.md` with all discoveries and patterns
- [ ] Write `README.md` with screenshots (or ASCII screenshots) and usage
- [ ] Tag `v1.0.0` in git
- [ ] sccs checkpoint: **"v1.0.0 release"**

---

## Progress Summary

| Phase | Status | Description |
|-------|--------|-------------|
| 0 | `[x]` done | Project setup & scaffolding |
| 1 | `[ ]` todo | Foundation & DB layer |
| 2 | `[ ]` todo | TUI shell & database browser |
| 3 | `[ ]` todo | Table browser & data viewer |
| 4 | `[ ]` todo | Export engine |
| 5 | `[ ]` todo | HTML data dictionary |
| 6 | `[ ]` todo | Polish & build |
| 7 | `[ ]` todo | Docs & release |

---

*Last updated: 2026-03-13*
