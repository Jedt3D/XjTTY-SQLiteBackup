#tag Class
Protected Class TableListScreen
	#tag Method, Flags = &h0
		Sub Constructor(controller As AppController)
		  mController = controller
		  mCursor = 0
		  mScrollOffset = 0
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0
		Sub OnEnter()
		  LoadTables
		  mCursor = 0
		  mScrollOffset = 0
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0
		Sub Leave()
		  // Nothing to clean up
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21
		Private Sub LoadTables()
		  mTableNames.RemoveAll
		  mTableRows.RemoveAll
		  mTableCols.RemoveAll
		  mTableSizes.RemoveAll

		  Var db As DBManager = mController.DB
		  If Not db.IsOpen Then Return

		  Var tables() As String = db.ListTables
		  For i As Integer = 0 To tables.Count - 1
		    Var name As String = tables(i)
		    mTableNames.Add(name)
		    mTableRows.Add(db.TableRowCount(name))
		    mTableCols.Add(db.TableColumnCount(name))
		    mTableSizes.Add(db.FormatTableSize(name))
		  Next
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0
		Sub Render(canvas As XjCanvas, w As Integer, h As Integer)
		  Var db As DBManager = mController.DB

		  // Title bar (2 rows)
		  Var dbName As String = db.DatabaseFileName
		  canvas.FillRegion(0, 0, w, 2, " ", ThemeModule.TitleBar)
		  canvas.WriteText(0, 0, ThemeModule.PadRight(" XjTTY SQLite Backup  " + ThemeModule.kVersion, w), ThemeModule.TitleBar)
		  canvas.WriteText(0, 1, ThemeModule.PadRight(" Browse Databases  " + Chr(&h00BB) + "  " + dbName, w), ThemeModule.TitleBarBreadcrumb)

		  // Main area height: minus title(2), info(1), hint(1)
		  Var mainH As Integer = h - 4

		  // Tables panel (LEFT, 60%) | Schema panel (RIGHT, 40%)
		  Var tablesW As Integer = (w * 60) / 100
		  Var schemaW As Integer = w - tablesW

		  canvas.DrawBox(0, 2, tablesW, mainH, ThemeModule.BorderFocused, 0)
		  canvas.WriteText(2, 2, " Tables ", ThemeModule.AccentBold)

		  // Column widths: 1-char gap between each fixed column
		  // Layout: Name | 1sp | Rows(15) | 1sp | Cols(4) | 1sp | Size(8)
		  Const kRowsW As Integer = 15
		  Const kColsW As Integer = 4
		  Const kSizeW As Integer = 8
		  Const kGap  As Integer = 1
		  Var hdrY As Integer = 3
		  Var col1 As Integer = 1
		  Var nameW As Integer = tablesW - 2 - kGap - kRowsW - kGap - kColsW - kGap - kSizeW
		  If nameW < 10 Then nameW = 10
		  Var xRows As Integer = col1 + nameW + kGap
		  Var xCols As Integer = xRows + kRowsW + kGap
		  Var xSize As Integer = xCols + kColsW + kGap
		  canvas.WriteText(col1, hdrY, ThemeModule.PadRight("Name", nameW), ThemeModule.Header)
		  canvas.WriteText(xRows, hdrY, ThemeModule.PadRight("Rows", kRowsW), ThemeModule.Header)
		  canvas.WriteText(xCols, hdrY, ThemeModule.PadRight("Cols", kColsW), ThemeModule.Header)
		  canvas.WriteText(xSize, hdrY, ThemeModule.PadRight("Size", kSizeW), ThemeModule.Header)

		  // Separator line
		  canvas.FillRegion(col1, hdrY + 1, tablesW - 2, 1, Chr(&h2500), ThemeModule.Muted)

		  // Table rows
		  Var visH As Integer = mainH - 4
		  For i As Integer = 0 To mTableNames.Count - 1
		    Var rowOffset As Integer = i - mScrollOffset
		    If rowOffset < 0 Then Continue
		    If rowOffset >= visH Then Exit

		    Var y As Integer = hdrY + 2 + rowOffset
		    Var rowStyle As XjStyle

		    If i = mCursor Then
		      rowStyle = ThemeModule.Selected
		      canvas.FillRegion(col1, y, tablesW - 2, 1, " ", rowStyle)
		    ElseIf i Mod 2 = 1 Then
		      rowStyle = ThemeModule.AltRow
		    Else
		      rowStyle = ThemeModule.Normal
		    End If

		    Var nameStr As String = ThemeModule.Truncate(mTableNames(i), nameW - 1)
		    Var rowsStr As String = Str(mTableRows(i))
		    Var colsStr As String = Str(mTableCols(i))
		    Var sizeStr As String = mTableSizes(i)

		    canvas.WriteText(col1, y, ThemeModule.PadRight(nameStr, nameW), rowStyle)
		    canvas.WriteText(xRows, y, ThemeModule.PadRight(rowsStr, kRowsW), rowStyle)
		    canvas.WriteText(xCols, y, ThemeModule.PadRight(colsStr, kColsW), rowStyle)
		    canvas.WriteText(xSize, y, ThemeModule.Truncate(sizeStr, kSizeW), rowStyle)
		  Next

		  // Schema panel (RIGHT)
		  Var schemaX As Integer = tablesW
		  canvas.DrawBox(schemaX, 2, schemaW, mainH, ThemeModule.Border, 0)
		  canvas.WriteText(schemaX + 2, 2, " Schema ", ThemeModule.AccentBold)

		  If mCursor >= 0 And mCursor < mTableNames.Count Then
		    RenderSchemaPanel(canvas, mTableNames(mCursor), schemaX, schemaW, mainH)
		  End If

		  // Info bar
		  Var infoText As String = " " + db.DatabaseFileName + "  |  " + Str(mTableNames.Count) + " tables  |  " + db.DatabaseFileSize + "  |  " + db.DatabaseEncoding
		  canvas.FillRegion(0, h - 2, w, 1, " ", ThemeModule.Muted)
		  canvas.WriteText(0, h - 2, ThemeModule.PadRight(ThemeModule.Truncate(infoText, w), w), ThemeModule.Muted)

		  // Hint bar
		  canvas.FillRegion(0, h - 1, w, 1, " ", New XjStyle)
		  Var hints As String = "[Enter] View  [E] Export  [D] Data Dict  [" + Chr(&h2191) + Chr(&h2193) + "] Move  [Esc] Back  [Q] Quit"
		  canvas.WriteText(0, h - 1, ThemeModule.Truncate(hints, w), ThemeModule.Muted)
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21
		Private Sub RenderSchemaPanel(canvas As XjCanvas, tableName As String, panelX As Integer, panelW As Integer, panelH As Integer)
		  Var db As DBManager = mController.DB
		  If Not db.IsOpen Then Return

		  Var rs As RowSet = db.TableColumnInfo(tableName)
		  If rs Is Nil Then Return

		  Var maxW As Integer = panelW - 4
		  Var row As Integer = 3  // first interior row (box border is at y=2)
		  Var maxRow As Integer = panelH - 3

		  canvas.WriteText(panelX + 2, row, ThemeModule.Truncate(tableName, maxW), ThemeModule.AccentBold)
		  row = row + 1

		  While Not rs.AfterLastRow And row < maxRow
		    Var colName As String = rs.Column("name").StringValue
		    Var colType As String = rs.Column("type").StringValue
		    Var isPK As Boolean = rs.Column("pk").IntegerValue > 0

		    Var prefix As String = "  "
		    If isPK Then prefix = Chr(&h25CF) + " "

		    Var line As String = prefix + ThemeModule.Truncate(colName, panelW - 12)
		    Var typeStr As String = ThemeModule.Truncate(colType, 8)

		    canvas.WriteText(panelX + 1, row, ThemeModule.PadRight(line, panelW - 2 - typeStr.Length - 1), ThemeModule.Normal)
		    canvas.WriteText(panelX + panelW - typeStr.Length - 1, row, typeStr, ThemeModule.Muted)

		    row = row + 1
		    rs.MoveToNextRow
		  Wend
		  rs.Close

		  // Indexes count
		  If row < maxRow Then
		    Var idxCount As Integer = db.TableIndexCount(tableName)
		    canvas.WriteText(panelX + 2, row, "Idx: " + Str(idxCount), ThemeModule.Muted)
		  End If
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0
		Sub HandleKey(key As XjKeyEvent)
		  Select Case key.KeyCode
		  Case XjKeyEvent.KEY_UP
		    If mCursor > 0 Then
		      mCursor = mCursor - 1
		      If mCursor < mScrollOffset Then mScrollOffset = mCursor
		    End If

		  Case XjKeyEvent.KEY_DOWN
		    If mCursor < mTableNames.Count - 1 Then
		      mCursor = mCursor + 1
		    End If

		  Case XjKeyEvent.KEY_HOME
		    mCursor = 0
		    mScrollOffset = 0

		  Case XjKeyEvent.KEY_END_
		    mCursor = mTableNames.Count - 1

		  Case XjKeyEvent.KEY_ENTER
		    OpenTable

		  Case XjKeyEvent.KEY_ESCAPE
		    mController.SetScreen(AppController.kScreenBrowser)
		  End Select

		  If key.IsCharKey Then
		    Select Case key.Char.Lowercase
		    Case "e"
		      If mTableNames.Count > 0 And mCursor < mTableNames.Count Then
		        mController.SetCurrentTableName(mTableNames(mCursor))
		      End If
		      mController.ShowExport
		    Case "d"
		      mController.ShowDataDict
		    Case "b"
		      mController.SetScreen(AppController.kScreenBrowser)
		    End Select
		  End If
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21
		Private Sub OpenTable()
		  If mCursor < 0 Or mCursor >= mTableNames.Count Then Return
		  mController.SetCurrentTableName(mTableNames(mCursor))
		  mController.SetScreen(AppController.kScreenTableData)
		End Sub
	#tag EndMethod


	#tag Property, Flags = &h21
		Private mController As AppController
	#tag EndProperty

	#tag Property, Flags = &h21
		Private mTableNames() As String
	#tag EndProperty

	#tag Property, Flags = &h21
		Private mTableRows() As Integer
	#tag EndProperty

	#tag Property, Flags = &h21
		Private mTableCols() As Integer
	#tag EndProperty

	#tag Property, Flags = &h21
		Private mTableSizes() As String
	#tag EndProperty

	#tag Property, Flags = &h21
		Private mCursor As Integer
	#tag EndProperty

	#tag Property, Flags = &h21
		Private mScrollOffset As Integer
	#tag EndProperty


End Class
#tag EndClass
