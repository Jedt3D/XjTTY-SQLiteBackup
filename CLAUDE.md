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
Var loop As New XjEventLoop(33)   // 33ms = ~30fps
loop.AutoAlternateScreen = True   // fullscreen TUI
loop.AutoHideCursor = True
loop.SetOnKeyPress(AddressOf controller.HandleKey)
loop.SetOnTick(AddressOf controller.HandleTick)
loop.SetOnResize(AddressOf controller.HandleResize)
loop.Run()  // blocks until Stop_() called
```

### XjCanvas (rendering)
```vb
Var canvas As New XjCanvas(w, h)
canvas.DrawBox(x, y, w, h, borderStyle, style)
canvas.WriteText(x, y, text, style)
canvas.DiffRender(prevSnapshot)  // incremental update
```

### XjTable (tabular data)
```vb
Var t As New XjTable
Var hdrs() As String = Array("Name", "Rows", "Cols", "Size")
Call t.SetHeaders(hdrs)
Var row() As String = Array("actor", "200", "4", "12 KB")
t.AddRow(row)
```

### XjStyle (styling)
```vb
Var s As New XjStyle
s = s.SetFG(XjANSI.FG_CYAN).SetBold
```

### XjLayoutSolver
```vb
XjLayoutSolver.Solve(root.LayoutNode, termW, termH)
root.Paint(canvas)
```

---

## Screen Pattern

Every screen class implements this interface:
```vb
Sub OnEnter()          // called when screen becomes active
Sub OnExit()           // called when leaving
Sub Render(canvas As XjCanvas, w As Integer, h As Integer)
Function HandleKey(key As XjKeyEvent) As Boolean  // True = consumed
Sub HandleTick(n As Integer)
```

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
```

---

## Naming Conventions

- Classes: `[MeaningfulName][TypeSuffix]` — e.g. `DBManager`, `ExportModule`, `DatabaseBrowserScreen`
- Use `Var` not `Dim`
- Screens are plain classes (not widgets), named with `Screen` suffix
- Modules use `Module` suffix: `ExportModule`, `ThemeModule`

---

## Development Workflow

1. Make changes in Xojo IDE
2. Test with `xojo-run` skill
3. At each phase milestone: run `/sccs` to summarize, update CHANGELOG.md, and commit
4. Update this `CLAUDE.md` when discovering new patterns or gotchas
5. Update `xojo` skill when finding new Xojo Console-specific knowledge

---

## Known Gotchas

- Xojo does not support real subdirectories in projects — all `.xojo_code` files live at project root. Use IDE "groups" for visual organization.
- `String.Middle()` is 0-based; never use legacy `Mid()`
- `String.IndexOf()` returns -1 for not-found (not 0)
- `App.DoEvents(ms)` is required in loops to yield CPU; use instead of `Thread.Sleep`
- `SQLiteDatabase` path must use `FolderItem.NativePath` not URL strings
- Console apps have no UI thread — all rendering happens in the event loop tick

---

## Current Status

**Phase 0 — COMPLETE** (2026-03-13)
- Full project proposal written with TUI wireframes and architecture design
- 7-phase development plan created
- CLAUDE.md, CHANGELOG.md initialized
- Next: Phase 1 — Foundation & DB Layer

**Phase 1 — TODO:** App skeleton, XjEventLoop, DBManager, SQLiteDatabase integration

See `DEVELOPMENT_PLAN.md` for phase-by-phase task list.
See `CHANGELOG.md` for milestone history.
