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

		  // Title bar
		  canvas.FillRegion(0, 0, w, 1, " ", ThemeModule.TitleBar)
		  Var dbName As String = db.DatabaseFileName
		  Var title As String = " XjTTY SQLite Backup  " + Chr(&h00BB) + " " + dbName
		  canvas.WriteText(0, 0, ThemeModule.PadRight(title, w), ThemeModule.TitleBar)

		  Var mainH As Integer = h - 3
		  Var leftW As Integer = 26

		  // Schema panel (left)
		  canvas.DrawBox(0, 1, leftW, mainH, ThemeModule.Border, 0)
		  canvas.WriteText(2, 1, " Schema ", ThemeModule.AccentBold)

		  If mCursor >= 0 And mCursor < mTableNames.Count Then
		    RenderSchemaPanel(canvas, mTableNames(mCursor), leftW, mainH)
		  End If

		  // Tables panel (right)
		  Var rpX As Integer = leftW
		  Var rpW As Integer = w - leftW
		  canvas.DrawBox(rpX, 1, rpW, mainH, ThemeModule.BorderFocused, 0)
		  canvas.WriteText(rpX + 2, 1, " Tables ", ThemeModule.AccentBold)

		  // Column headers
		  Var hdrY As Integer = 2
		  Var col1 As Integer = rpX + 1
		  Var nameW As Integer = rpW - 22
		  If nameW < 10 Then nameW = 10
		  canvas.WriteText(col1, hdrY, ThemeModule.PadRight("Name", nameW), ThemeModule.Header)
		  canvas.WriteText(col1 + nameW, hdrY, ThemeModule.PadRight("Rows", 8), ThemeModule.Header)
		  canvas.WriteText(col1 + nameW + 8, hdrY, ThemeModule.PadRight("Cols", 5), ThemeModule.Header)
		  canvas.WriteText(col1 + nameW + 13, hdrY, "Size", ThemeModule.Header)

		  // Separator line
		  canvas.FillRegion(col1, hdrY + 1, rpW - 2, 1, Chr(&h2500), ThemeModule.Muted)

		  // Table rows
		  Var visH As Integer = mainH - 4  // room for header+separator+borders
		  For i As Integer = 0 To mTableNames.Count - 1
		    Var rowOffset As Integer = i - mScrollOffset
		    If rowOffset < 0 Then Continue
		    If rowOffset >= visH Then Exit

		    Var y As Integer = hdrY + 2 + rowOffset
		    Var rowStyle As XjStyle

		    If i = mCursor Then
		      rowStyle = ThemeModule.Selected
		      canvas.FillRegion(col1, y, rpW - 2, 1, " ", rowStyle)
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
		    canvas.WriteText(col1 + nameW, y, ThemeModule.PadRight(rowsStr, 8), rowStyle)
		    canvas.WriteText(col1 + nameW + 8, y, ThemeModule.PadRight(colsStr, 5), rowStyle)
		    canvas.WriteText(col1 + nameW + 13, y, ThemeModule.Truncate(sizeStr, 8), rowStyle)
		  Next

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
		Private Sub RenderSchemaPanel(canvas As XjCanvas, tableName As String, panelW As Integer, panelH As Integer)
		  Var db As DBManager = mController.DB
		  If Not db.IsOpen Then Return

		  Var rs As RowSet = db.TableColumnInfo(tableName)
		  If rs Is Nil Then Return

		  Var maxW As Integer = panelW - 4
		  Var row As Integer = 2
		  Var maxRow As Integer = panelH - 3

		  canvas.WriteText(2, row, ThemeModule.Truncate(tableName, maxW), ThemeModule.AccentBold)
		  row = row + 1

		  While Not rs.AfterLastRow And row < maxRow
		    Var colName As String = rs.Column("name").StringValue
		    Var colType As String = rs.Column("type").StringValue
		    Var isPK As Boolean = rs.Column("pk").IntegerValue > 0

		    Var prefix As String = "  "
		    If isPK Then prefix = Chr(&h25CF) + " "

		    Var line As String = prefix + ThemeModule.Truncate(colName, 10)
		    Var typeStr As String = ThemeModule.Truncate(colType, 8)

		    canvas.WriteText(1, row, ThemeModule.PadRight(line, panelW - 2 - typeStr.Length - 1), ThemeModule.Normal)
		    canvas.WriteText(panelW - typeStr.Length - 1, row, typeStr, ThemeModule.Muted)

		    row = row + 1
		    rs.MoveToNextRow
		  Wend
		  rs.Close

		  // Indexes count
		  If row < maxRow Then
		    Var idxCount As Integer = db.TableIndexCount(tableName)
		    canvas.WriteText(2, row, "Idx: " + Str(idxCount), ThemeModule.Muted)
		    row = row + 1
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
