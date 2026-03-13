# CLAUDE.md — XjTTY-SQLiteBackup

> Project context for Claude Code. This file is loaded automatically into every conversation.

---

## Project Overview

**XjTTY-SQLiteBackup** is a Xojo 2025r3.1 Console Application — a TUI SQLite database browser, inspector, and exporter powered by the `xj-ttylib` terminal UI library.

**Primary goals:**
1. Browse SQLite databases in the `db/` folder
2. Inspect tables (summary stats: rows, columns, size)
3. Export databases/tables to SQL, CSV, or JSON
4. Generate self-contained HTML data dictionaries to `data-dict/`

---

## Technology Stack

- **Language:** Xojo 2025r3.1, Console Application (`ConsoleApplication`)
- **TUI Library:** xj-ttylib (included in `XjTTYLib/` folder)
- **Database:** Xojo built-in `SQLiteDatabase` — no external dependencies
- **Output:** `TextOutputStream` for all file exports
- **Platform:** macOS primary, Windows/Linux secondary

---

## Key Source Files

| File | Role |
|------|------|
| `App.xojo_code` | Entry: `Run()` creates `AppController`, starts `XjEventLoop` |
| `AppController.xojo_code` | State machine: screen routing, key/tick/resize dispatch |
| `DBManager.xojo_code` | SQLite wrapper: open, list tables, query, schema |
| `ExportModule.xojo_code` | SQL / CSV / JSON export logic |
| `DataDictGenerator.xojo_code` | HTML data dictionary builder |
| `DatabaseBrowserScreen.xojo_code` | Screen: browse `db/` folder |
| `TableListScreen.xojo_code` | Screen: table list with stats |
| `TableDataScreen.xojo_code` | Screen: paginated row data |
| `ExportScreen.xojo_code` | Screen: export overlay dialog |
| `DataDictScreen.xojo_code` | Screen: data dict progress |
| `HelpScreen.xojo_code` | Screen: keybinding reference |
| `ThemeModule.xojo_code` | Color constants and shared styles |

---

## xj-ttylib Key APIs

### XjEventLoop (main loop)
```vb
Var eventLoop As New XjEventLoop(33)   // 33ms = ~30fps  (NOTE: "loop" is a reserved word)
eventLoop.AutoAlternateScreen = True   // fullscreen TUI
eventLoop.AutoHideCursor = True
eventLoop.SetOnKeyPress(AddressOf controller.HandleKey)   // pass AddressOf directly
eventLoop.SetOnTick(AddressOf controller.HandleTick)      // NOT New XjEventLoop.TickHandler(...)
eventLoop.SetOnResize(AddressOf controller.HandleResize)
eventLoop.Run()  // blocks until Stop_() called
```

### XjCanvas (rendering)
```vb
Var canvas As New XjCanvas(w, h)
canvas.DrawBox(x, y, w, h, borderStyle, style)    // borderStyle 0=unicode, 1=double
canvas.WriteText(x, y, text, style)
canvas.FillRegion(x, y, w, h, char, style)
canvas.DiffRender(prevSnapshot)  // incremental terminal update
canvas.Render()                  // full render (first frame)
Var snap As XjCanvas = canvas.Snapshot  // save for next diff
```

### XjStyle (styling)
```vb
Var s As New XjStyle
s = s.SetFG(XjANSI.FG_CYAN).SetBold
s = s.SetBG(XjANSI.BG_CYAN)
```

### XjLayoutSolver (not used directly — screens use manual canvas layout)
```vb
XjLayoutSolver.Solve(root, termW, termH)
```

---

## Screen Pattern

Every screen class implements:
```vb
Sub OnEnter()     // called when screen becomes active — load data here
Sub Leave()       // called when leaving — cleanup (NOTE: NOT "OnExit" — reserved word)
Sub Render(canvas As XjCanvas, w As Integer, h As Integer)
Sub HandleKey(key As XjKeyEvent)
Sub HandleTick(n As Integer)   // optional, only DataDictScreen uses it
```

AppController calls `screen.Leave` on the old screen, then `screen.OnEnter` on the new screen.

---

## Database Operations

Use `sqlite_master` for table enumeration:
```vb
SELECT name FROM sqlite_master WHERE type='table' ORDER BY name
```

Use `PRAGMA` for metadata:
```vb
PRAGMA table_info(tableName)     // columns: cid, name, type, notnull, dflt_value, pk
PRAGMA page_count                // total pages
PRAGMA page_size                 // bytes per page
PRAGMA encoding                  // UTF-8 etc.
PRAGMA index_list(tableName)     // indexes on a table
```

RowSet column access:
```vb
rs.Column("name").StringValue    // by name
rs.ColumnAt(0).StringValue       // by 0-based index (NOT rs.Column(0) — that expects a String)
```

---

## Export / File Output

```vb
Var fi As New FolderItem(outputPath, FolderItem.PathModes.Native)
Var stream As TextOutputStream = TextOutputStream.Create(fi)   // 1 arg only
If stream Is Nil Then Return False
stream.Encoding = Encodings.UTF8   // set encoding AFTER Create, NOT as 2nd arg
stream.WriteLine("...")
stream.Close
```

---

## Naming Conventions

- Classes: `[MeaningfulName][TypeSuffix]` — e.g. `DBManager`, `ExportModule`, `DatabaseBrowserScreen`
- Use `Var` not `Dim`
- Screens are plain classes (not widgets), named with `Screen` suffix
- Modules use `Module` suffix: `ExportModule`, `ThemeModule`
- Private members prefixed `m`: `mController`, `mCursor`, `mScrollOffset`

---

## Development Workflow

1. Edit `.xojo_code` files directly or via Xojo IDE
2. Run `./analyze.sh` to trigger Xojo analysis; copy errors from Issues panel; run `./analyze.sh save`
3. Read `errors.txt` and fix; repeat until clean
4. At each phase milestone: run `/sccs` to summarize, update CHANGELOG.md, and commit

---

## Known Xojo Gotchas (Console App specific)

| Problem | Fix |
|---------|-----|
| `loop` is a reserved word | Use `eventLoop` or `mLoop` instead |
| `OnExit` causes syntax error | `On` triggers BASIC keyword parsing — use `Leave` instead |
| Standalone `//` comment between `#tag` blocks | Invalid in text format — use `#tag Note`/`#tag EndNote` |
| `TextOutputStream.Create(fi, encoding)` | Only 1 arg allowed; set `stream.Encoding = Encodings.UTF8` separately |
| `rs.Column(0)` expects String | Use `rs.ColumnAt(0)` for integer index |
| `mArr() As String()` (array of arrays) | Not supported as property type — flatten to 1D: `mArr() As String`, index as `row * colCount + col` |
| `FolderItem.ChildAt(i)` loop | 0-based: use `For i = 0 To folder.Count - 1`, NOT `1 To Count` |
| Delegate wiring | Use `AddressOf method` directly — NOT `New XjEventLoop.KeyPressHandler(AddressOf ...)` |
| `String.Middle()` vs `Mid()` | Always use `Middle(index)` (0-based); never use legacy `Mid()` (1-based) |
| `String.IndexOf()` | Returns -1 for not-found (not 0 like legacy `InStr`) |
| `App.DoEvents(ms)` | Required in long loops to yield CPU; do NOT use `Thread.Sleep` |

---

## Current Status

**Phase 0 — COMPLETE** (2026-03-13): Proposal, planning docs, CLAUDE.md, CHANGELOG.md

**Phases 1–6 — COMPLETE** (2026-03-13):
- Phase 1: App entry point, XjEventLoop wiring, DBManager (SQLite wrapper)
- Phase 2: AppController state machine, DatabaseBrowserScreen, ThemeModule
- Phase 3: TableListScreen (table stats + schema panel), TableDataScreen (paginated data)
- Phase 4: ExportModule (SQL/CSV/JSON streaming), ExportScreen (modal overlay)
- Phase 5: DataDictGenerator (self-contained HTML), DataDictScreen (progress view)
- Phase 6: HelpScreen, ThemeModule color constants, error handling throughout
- All compilation errors resolved and app runs

**Phase 7 — TODO:** README.md, v1.0.0 tag

See `DEVELOPMENT_PLAN.md` for phase-by-phase task list.
See `CHANGELOG.md` for milestone history.
