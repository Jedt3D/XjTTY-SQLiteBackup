# XjTTY-SQLiteBackup — Application Proposal

> A Xojo Console TUI application for browsing, inspecting, exporting SQLite databases, and generating data dictionaries — powered by xj-ttylib.

---

## 1. Overview

**XjTTY-SQLiteBackup** is an interactive terminal UI (TUI) tool that lets developers and DBAs quickly explore SQLite databases without leaving the terminal. It uses the `xj-ttylib` widget system for a rich, responsive interface and Xojo's built-in `SQLiteDatabase` class for all database operations.

### Core Capabilities

| Feature | Description |
|---|---|
| Database Browser | Scan `db/` folder, open any `.sqlite` / `.db` file |
| Table Inspector | List all tables with row count, column count, estimated size |
| Data Viewer | Page through table rows with sortable columns |
| Export Engine | Dump full DB or single table to **SQL**, **CSV**, or **JSON** |
| Data Dictionary | Generate self-contained HTML documentation to `data-dict/` |

---

## 2. TUI Design

The application uses a **three-region fullscreen layout** built on `XjEventLoop` with `AutoAlternateScreen = True`.

### 2.1 Main Browser Screen

```
┌─ XjTTY SQLite Backup v1.0 ─────────────────────────────────────────────────┐
│ ┌─ Databases ─────────┐ ┌─ Tables ──────────────────────────────────────┐  │
│ │ ▶ sakila_master     │ │ Name              │  Rows  │ Cols │   Size    │  │
│ │   test.db           │ │ ──────────────────┼────────┼──────┼───────────│  │
│ │   northwind.db      │ │ actor             │    200 │    4 │   12 KB   │  │
│ │                     │ │ address           │    603 │    9 │   45 KB   │  │
│ │                     │ │ category          │     16 │    3 │    2 KB   │  │
│ │                     │ │ city              │    600 │    4 │   18 KB   │  │
│ │                     │ │ country           │    109 │    3 │    6 KB   │  │
│ │                     │ │ customer          │    599 │    9 │   32 KB   │  │
│ │                     │ │ film              │   1000 │   13 │  128 KB   │  │
│ │                     │ │ film_actor        │   5462 │    2 │   60 KB   │  │
│ │                     │ │ film_category     │   1000 │    2 │   20 KB   │  │
│ │                     │ │ inventory         │   4581 │    4 │   68 KB   │  │
│ └─────────────────────┘ │ language          │      6 │    3 │    1 KB   │  │
│ ┌─ Info ──────────────────────────────────────────────────────────────────┐ │
│ │ sakila_master.sqlite  │  16 tables  │  ~5.5 MB  │  UTF-8  │  v3.x     │ │
│ └─────────────────────────────────────────────────────────────────────────┘ │
│ [E]xport  [D]ict  [Enter]View  [Tab]Switch Panel  [↑↓]Move  [Q]uit          │
└─────────────────────────────────────────────────────────────────────────────┘
```

### 2.2 Table Data View Screen

```
┌─ XjTTY SQLite Backup ─ sakila_master ▶ actor ──────────────────────────────┐
│ ┌─ Schema ────────────┐ ┌─ Data (Page 1 / 20) ──────────────────────────┐  │
│ │ actor_id   INTEGER  │ │ actor_id │ first_name │ last_name  │ last_upd  │  │
│ │ first_name TEXT     │ │ ─────────┼────────────┼────────────┼───────────│  │
│ │ last_name  TEXT     │ │        1 │ PENELOPE   │ GUINESS    │ 2006-02…  │  │
│ │ last_update DATETIME│ │        2 │ NICK       │ WAHLBERG   │ 2006-02…  │  │
│ │                     │ │        3 │ ED         │ CHASE      │ 2006-02…  │  │
│ │ PK: actor_id        │ │        4 │ JENNIFER   │ DAVIS      │ 2006-02…  │  │
│ │ Indexes: 2          │ │        5 │ JOHNNY     │ LOLLOBRI…  │ 2006-02…  │  │
│ │                     │ │        6 │ BETTE      │ NICHOLSON  │ 2006-02…  │  │
│ │                     │ │        7 │ GRACE      │ MOSTEL     │ 2006-02…  │  │
│ │                     │ │        8 │ MATTHEW    │ JOHANSSON  │ 2006-02…  │  │
│ │                     │ │        9 │ JOE        │ SWANK      │ 2006-02…  │  │
│ │                     │ │       10 │ CHRISTIAN  │ GABLE      │ 2006-02…  │  │
│ └─────────────────────┘ └───────────────────────────────────────────────┘  │
│ Rows: 200  │  Page: 1/20  │  [PgDn/PgUp]Page  [B]ack  [E]xport  [Q]uit    │
└─────────────────────────────────────────────────────────────────────────────┘
```

### 2.3 Export Dialog (Overlay)

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                                                                             │
│   ╔═ Export ══════════════════════════════════════════════╗                │
│   ║                                                        ║                │
│   ║  Scope:                                                ║                │
│   ║  ┌──────────────────────────────────────┐             ║                │
│   ║  │ ▶  Full Database (sakila_master)      │             ║                │
│   ║  │    Current Table  (actor)             │             ║                │
│   ║  └──────────────────────────────────────┘             ║                │
│   ║                                                        ║                │
│   ║  Format:                                               ║                │
│   ║  ┌──────────────────────────────────────┐             ║                │
│   ║  │ ▶  SQL  (CREATE TABLE + INSERTs)      │             ║                │
│   ║  │    CSV  (comma-separated values)      │             ║                │
│   ║  │    JSON (array of objects)            │             ║                │
│   ║  └──────────────────────────────────────┘             ║                │
│   ║                                                        ║                │
│   ║  Output: exports/sakila_master_2026-03-13.sql         ║                │
│   ║                                                        ║                │
│   ║  [Enter] Export     [Esc] Cancel                      ║                │
│   ╚════════════════════════════════════════════════════════╝                │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

### 2.4 Data Dictionary Progress Screen

```
┌─ XjTTY SQLite Backup ─ Generating Data Dictionary ─────────────────────────┐
│                                                                             │
│   Database: sakila_master.sqlite                                            │
│                                                                             │
│   ████████████████████░░░░░░░░░░░░  14 / 16 tables                        │
│                                                                             │
│   ✓ actor                 ✓ address              ✓ category                │
│   ✓ city                  ✓ country              ✓ customer                │
│   ✓ film                  ✓ film_actor           ✓ film_category           │
│   ✓ film_text             ✓ inventory            ✓ language                │
│   ✓ payment               ✓ rental               ⟳ staff …                │
│   ○ store                                                                   │
│                                                                             │
│   Output: data-dict/sakila_master_2026-03-13.html                         │
│                                                                             │
│   [Esc] Cancel                                                              │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## 3. Architecture

### 3.1 Layer Diagram

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                           Application Layer                                 │
│  App.xojo_code           AppController.xojo_code                           │
│  (ConsoleApp entry)      (State machine, screen routing)                   │
├─────────────────────────────────────────────────────────────────────────────┤
│                            Screen Layer                                     │
│  DatabaseBrowserScreen   TableListScreen   TableDataScreen                 │
│  ExportScreen            DataDictScreen    HelpScreen                      │
├─────────────────────────────────────────────────────────────────────────────┤
│                           Business Logic Layer                              │
│  DBManager               ExportModule      DataDictGenerator               │
│  (open/query/schema)     (SQL/CSV/JSON)    (HTML output)                  │
├─────────────────────────────────────────────────────────────────────────────┤
│                            xj-ttylib Layer                                  │
│  XjEventLoop  XjCanvas  XjTable  XjSelectPrompt  XjProgressBar            │
│  XjWidget     XjStyle   XjLayoutSolver  XjReader  XjKeyEvent              │
├─────────────────────────────────────────────────────────────────────────────┤
│                          Xojo Built-in Layer                                │
│  SQLiteDatabase  FolderItem  TextOutputStream  App.DoEvents                │
└─────────────────────────────────────────────────────────────────────────────┘
```

### 3.2 State Machine

```
                    ┌──────────────────┐
              ┌────▶│  DATABASE BROWSER│◀──┐
              │     │  (db/ listing)   │   │
              │     └────────┬─────────┘   │
              │              │ Enter        │
              │              ▼             │ B / Esc
              │     ┌──────────────────┐   │
              │     │   TABLE LIST     │───┘
              │     │  (table stats)   │
              │     └────────┬─────────┘
              │              │ Enter
              │              ▼
              │     ┌──────────────────┐
              │     │   TABLE DATA     │
              │     │  (paged rows)    │
              │     └────────┬─────────┘
              │              │
         E ── ┤       ┌──────┴───────┐
              │       │              │
              │       ▼              ▼
              │  ┌─────────┐  ┌──────────────┐
              │  │ EXPORT  │  │ DATA DICT    │
              │  │ DIALOG  │  │ GENERATOR    │
              │  └─────────┘  └──────────────┘
              │
              ▼
          [Q] Quit
```

---

## 4. File Structure Plan

```
XjTTY-SQLiteBackup/
├── App.xojo_code                  ← Entry: XjEventLoop setup, AppController
├── AppController.xojo_code        ← State machine, screen router
│
├── screens/
│   ├── DatabaseBrowserScreen.xojo_code   ← List db/ folder
│   ├── TableListScreen.xojo_code         ← Show tables + stats
│   ├── TableDataScreen.xojo_code         ← Page through rows
│   ├── ExportScreen.xojo_code            ← Export overlay dialog
│   ├── DataDictScreen.xojo_code          ← Progress screen
│   └── HelpScreen.xojo_code              ← Keybinding reference
│
├── DBManager.xojo_code            ← SQLiteDatabase wrapper
├── ExportModule.xojo_code         ← SQL / CSV / JSON export
├── DataDictGenerator.xojo_code    ← HTML data dictionary builder
│
├── XjTTYLib/                      ← xj-ttylib (unchanged)
├── db/                            ← SQLite database files
│   └── sakila_master.sqlite
├── data-dict/                     ← Generated HTML output
└── exports/                       ← Generated export files (runtime)
```

> Note: Xojo does not support subdirectories in projects — `screens/` is a conceptual grouping. All `.xojo_code` files live in the project root. Folders appear as groups in the Xojo IDE navigator.

---

## 5. Key Technical Decisions

### 5.1 Database Access
- Use Xojo built-in `SQLiteDatabase` — zero external dependencies
- Query `sqlite_master` for table enumeration
- Use `PRAGMA table_info(tableName)` for column metadata
- Use `PRAGMA page_count` and `page_size` for size estimation
- Use `SELECT COUNT(*)` for row counts

### 5.2 TUI Event Loop Pattern
```vb
// In App.Run:
Var loop As New XjEventLoop(33)   // ~30 fps
loop.AutoAlternateScreen = True
loop.AutoHideCursor = True
loop.SetOnKeyPress(AddressOf mController.HandleKey)
loop.SetOnTick(AddressOf mController.HandleTick)
loop.SetOnResize(AddressOf mController.HandleResize)
loop.Run()
```

### 5.3 Screen Pattern (per screen class)
Each screen implements:
- `Render(canvas As XjCanvas, w As Integer, h As Integer)` — draw into canvas
- `HandleKey(key As XjKeyEvent) As Boolean` — returns True if consumed
- `OnEnter()` / `OnExit()` — lifecycle hooks

### 5.4 Export Strategy
- **SQL**: `CREATE TABLE IF NOT EXISTS` + batched `INSERT` statements (500 rows/batch)
- **CSV**: header row from column names, then data rows with proper quoting
- **JSON**: streaming array `[{...}, {...}]` written line-by-line — avoids loading all rows into RAM

### 5.5 HTML Data Dictionary
Self-contained single `.html` file:
- Inline CSS (Bootstrap-inspired, no CDN)
- Table-per-section: Overview → Tables index → Per-table column detail
- Metadata: database file, size, page count, encoding, generated timestamp

---

## 6. Keyboard Map

| Key | Context | Action |
|-----|---------|--------|
| `↑` / `↓` | All lists | Move selection |
| `←` / `→` | Multi-panel | Switch active panel |
| `Tab` | Main screen | Cycle panel focus |
| `Enter` | List | Open selected item |
| `B` / `Esc` | Nested screens | Go back |
| `E` | Table list / data | Open Export dialog |
| `D` | Database browser | Generate data dictionary |
| `PgUp` / `PgDn` | Table data | Page through rows |
| `Home` / `End` | Lists | Jump to first/last |
| `?` / `H` | Any screen | Show help overlay |
| `Q` | Any screen | Quit |

---

## 7. HTML Data Dictionary Design

Based on a clean, self-contained Bootstrap-inspired template:

```html
<!DOCTYPE html>
<html>
<head>
  <title>Data Dictionary — {dbName}</title>
  <style>
    /* Inline CSS: clean table design, sticky header, dark nav sidebar */
  </style>
</head>
<body>
  <nav><!-- Table index sidebar --></nav>
  <main>
    <section id="overview"><!-- DB metadata --></section>
    <section id="table-{name}">
      <h2>{tableName}</h2>
      <p>Rows: {rowCount} | Size: {size}</p>
      <table>
        <tr><th>Column</th><th>Type</th><th>Nullable</th><th>Default</th><th>PK</th></tr>
        <!-- rows -->
      </table>
    </section>
  </main>
</body>
</html>
```

Template inspiration: `gsiems/db-dictionary` (GitHub) for structure, Colorlib CSS Table Templates for visual styling.

---

## 8. Tooling & Workflow

- **Language**: Xojo 2025r3.1 Console Application
- **TUI**: xj-ttylib (included in project)
- **Database**: Xojo built-in `SQLiteDatabase`
- **Skills used**: `xojo` skill, `sccs` command (milestone commits), `xojo-run` for build/test
- **Version control**: Git on `main` branch
- **Milestones tracked**: `DEVELOPMENT_PLAN.md`
- **Changelog**: `CHANGELOG.md` updated at each phase

---

*Generated: 2026-03-13*
