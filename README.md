# XjTTY-SQLiteBackup

> A terminal-based TUI SQLite database browser, inspector, and exporter for macOS, Windows, and Linux.

**XjTTY-SQLiteBackup** is an interactive console application that lets developers and DBAs quickly explore SQLite databases without leaving the terminal. Powered by the `xj-ttylib` widget system, it provides a rich, responsive interface for browsing tables, inspecting schema, exporting data, and generating HTML documentation.

---

## Features

- **Database Browser** — Scan `db/` folder and open any `.sqlite`, `.db`, or `.sqlite3` file
- **Table Inspector** — List all tables with row count, column count, and estimated size
- **Data Viewer** — Page through table rows with sortable columns (20 rows per page)
- **Export Engine** — Dump full database or single table to **SQL**, **CSV**, or **JSON**
- **Data Dictionary** — Generate self-contained HTML documentation with schema details
- **Terminal-Optimized** — Fullscreen TUI with keyboard navigation and diff-rendering

---

## Screenshots

### Database Browser

```
┌─ XjTTY SQLite Backup v1.0 ──────────────────────────────────────────────────┐
│ ┌─ Databases ─────────┐ ┌─ Tables ───────────────────────────────────────┐  │
│ │ ▶ sakila_master     │ │ Name               │  Rows  │ Cols │   Size    │  │
│ │   test.db           │ │ ───────────────────┼────────┼──────┼───────────│  │
│ │   northwind.db      │ │ actor              │    200 │    4 │   12 KB   │  │
│ │                     │ │ address            │    603 │    9 │   45 KB   │  │
│ │                     │ │ category           │     16 │    3 │    2 KB   │  │
│ │                     │ │ city               │    600 │    4 │   18 KB   │  │
│ │                     │ │ country            │    109 │    3 │    6 KB   │  │
│ │                     │ │ customer           │    599 │    9 │   32 KB   │  │
│ │                     │ │ film               │   1000 │   13 │  128 KB   │  │
│ │                     │ │ film_actor         │   5462 │    2 │   60 KB   │  │
│ │                     │ │ film_category      │   1000 │    2 │   20 KB   │  │
│ └─────────────────────┘ │ inventory          │   4581 │    4 │   68 KB   │  │
│ ┌─ Info ──────────────────────────────────────────────────────────────────┐ │
│ │ sakila_master.sqlite  │    16 tables  │  ~5.5 MB  │  UTF-8  │  v3.x     │ │
│ └─────────────────────────────────────────────────────────────────────────┘ │
│ [E]xport  [D]ict  [Enter]View  [Tab]Switch Panel  [↑↓]Move  [Q]uit          │
└─────────────────────────────────────────────────────────────────────────────┘
```

### Table Data View

```
┌─ XjTTY SQLite Backup ─ sakila_master ▶ actor ───────────────────────────────┐
│ ┌─ Schema ────────────┐ ┌─ Data (Page 1 / 20) ───────────────────────────┐  │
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
│ └─────────────────────┘ └────────────────────────────────────────────────┘  │
│ Rows: 200  │  Page: 1/20  │  [PgDn/PgUp]Page  [B]ack  [E]xport  [Q]uit      │
└─────────────────────────────────────────────────────────────────────────────┘
```

### Export Dialog

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                                                                             │
│   ╔═ Export ═══════════════════════════════════════════════╗                │
│   ║                                                        ║                │
│   ║  Scope:                                                ║                │
│   ║  ┌───────────────────────────────────────┐             ║                │
│   ║  │ ▶  Full Database (sakila_master)      │             ║                │
│   ║  │    Current Table  (actor)             │             ║                │
│   ║  └───────────────────────────────────────┘             ║                │
│   ║                                                        ║                │
│   ║  Format:                                               ║                │
│   ║  ┌───────────────────────────────────────┐             ║                │
│   ║  │ ▶  SQL  (CREATE TABLE + INSERTs)      │             ║                │
│   ║  │    CSV  (comma-separated values)      │             ║                │
│   ║  │    JSON (array of objects)            │             ║                │
│   ║  └───────────────────────────────────────┘             ║                │
│   ║                                                        ║                │
│   ║  Output: exports/sakila_master_2026-03-13.sql          ║                │
│   ║                                                        ║                │
│   ║  [Enter] Export     [Esc] Cancel                       ║                │
│   ╚════════════════════════════════════════════════════════╝                │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## Installation

### Prerequisites

- **Xojo 2025r3.1** or later (Console Application target)
- macOS, Windows, or Linux – I only tested on macOS only in this version.
- XjTTYLib from (https://github.com/Jedt3D/XjTTY-Toolkit) **Important**

### Building from Source

1. Clone the repository:
   ```bash
   git clone https://github.com/yourusername/XjTTY-SQLiteBackup.git
   cd XjTTY-SQLiteBackup
   ```

2. Open `XjTTY-SQLiteBackup.xojo_project` in Xojo IDE

3. Build for your platform:
   - **macOS**: Project → Build → macOS
   - **Windows**: Project → Build → Windows
   - **Linux**: Project → Build → Linux

4. The executable will be in the `Builds - XjTTY-SQLiteBackup/` folder

### Setting Up Databases

Place your SQLite database files in the `db/` folder:
```bash
cp your_database.sqlite db/
```

---

## Usage

### Launching the Application

```bash
./XjTTY-SQLiteBackup    # macOS/Linux
XjTTY-SQLiteBackup.exe  # Windows
```

### Keyboard Navigation

| Key | Context | Action |
|-----|---------|--------|
| `↑` / `↓` | All lists | Move selection up/down |
| `←` / `→` | Multi-panel | Switch active panel |
| `Tab` | Main screen | Cycle panel focus |
| `Enter` | List items | Open selected item |
| `B` / `Esc` | Nested screens | Go back |
| `E` | Table list / data | Open Export dialog |
| `D` | Database browser | Generate data dictionary |
| `PgUp` / `PgDn` | Table data | Page through rows |
| `Home` / `End` | Lists | Jump to first/last |
| `?` / `H` | Any screen | Show help overlay |
| `Q` | Any screen | Quit application |

### Basic Workflow

1. **Select a database** — Use `↑↓` to navigate, `Enter` to open
2. **Browse tables** — View table statistics, select a table to inspect
3. **View data** — Paginate through rows with `PgUp/PgDn`, view schema in left panel
4. **Export data** — Press `E` to open export dialog, choose scope and format
5. **Generate docs** — Press `D` in database browser to generate HTML data dictionary

---

## Export Formats

### SQL Export
- Generates `CREATE TABLE IF NOT EXISTS` statements
- Batched `INSERT OR IGNORE` statements (500 rows per batch)
- Date-stamped filename: `exports/{db_name}_{YYYY-MM-DD}.sql`

### CSV Export
- RFC 4180 compliant with proper quoting
- Header row with column names
- Date-stamped filename: `exports/{db_name}_{YYYY-MM-DD}.csv`

### JSON Export
- Streaming array-of-objects format
- Proper escaping for special characters
- Numeric detection for integers/reals
- Date-stamped filename: `exports/{db_name}_{YYYY-MM-DD}.json`

---

## Data Dictionary

Generate self-contained HTML documentation for any database:

- **Overview** — Database name, file size, table count, encoding, page info
- **Table Schema** — Column names, types, nullable flags, defaults, primary keys
- **Navigation** — Sidebar with table links for quick navigation
- **Output** — Saved to `data-dict/{db_name}_{YYYY-MM-DD}.html`

---

## Project Structure

```
XjTTY-SQLiteBackup/
├── App.xojo_code                  ← Entry: XjEventLoop setup, AppController
├── AppController.xojo_code        ← State machine, screen router
├── DBManager.xojo_code            ← SQLiteDatabase wrapper
├── ExportModule.xojo_code         ← SQL / CSV / JSON export
├── DataDictGenerator.xojo_code    ← HTML data dictionary builder
├── ThemeModule.xojo_code          ← Color constants and styles
├── DatabaseBrowserScreen.xojo_code ← db/ folder listing
├── TableListScreen.xojo_code      ← Table stats + schema panel
├── TableDataScreen.xojo_code      ← Paginated row data viewer
├── ExportScreen.xojo_code         ← Export overlay dialog
├── DataDictScreen.xojo_code       ← Progress screen for generation
├── HelpScreen.xojo_code           ← Keybinding reference overlay
├── Build Automation.xojo_code      ← Build copy steps
├── XjTTYLib/                      ← xj-ttylib terminal UI library
├── db/                            ← SQLite database files
├── data-dict/                     ← Generated HTML output
└── exports/                       ← Generated export files (runtime)
```

---

## Technology Stack

- **Language**: Xojo 2025r3.1 (Console Application)
- **TUI Framework**: xj-ttylib (included)
- **Database**: Xojo built-in `SQLiteDatabase` (no external dependencies)
- **Output**: `TextOutputStream` for streaming file exports

---

## Development

### Running the Analysis Workflow

```bash
./analyze.sh           # Trigger Xojo IDE analysis
./analyze.sh save      # Save captured errors to errors.txt
```

### Key Patterns

- **Screen Pattern**: Each screen implements `Render()`, `HandleKey()`, `OnEnter()`, `Leave()`
- **State Machine**: `AppController` manages screen transitions and event dispatch
- **Diff Rendering**: `XjCanvas.DiffRender()` for incremental terminal updates
- **Streaming Exports**: Row-by-row write via `TextOutputStream` to handle large datasets

### Known Xojo Gotchas

- `loop` is a reserved word — use `eventLoop` instead
- `OnExit` causes syntax error — use `Leave` instead
- `TextOutputStream.Create(fi)` takes 1 arg only — set `stream.Encoding` separately
- `rs.Column(0)` expects String — use `rs.ColumnAt(0)` for integer index

---

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

---

## License

This project is licensed under the MIT License — see the LICENSE file for details.

---

## Changelog

See [CHANGELOG.md](CHANGELOG.md) for a detailed history of changes.

---

## Acknowledgments

- **xj-ttylib** — Terminal UI widget library for Xojo
- **Xojo** — Cross-platform development framework
- **SQLite** — Lightweight embedded database

---

**Version**: 1.0.0  
**Status**: Stable  
**Last Updated**: 2026-03-16
