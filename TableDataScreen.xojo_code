#tag Class
Protected Class TableDataScreen
	#tag Constant, Name = kPageSize, Type = Double, Dynamic = False, Default = "20", Scope = Private
	#tag EndConstant

	#tag Method, Flags = &h0
		Sub Constructor(controller As AppController)
		  mController = controller
		  mPage = 0
		  mTotalRows = 0
		  mSchemaCursor = 0
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0
		Sub OnEnter()
		  mTableName = mController.CurrentTableName
		  mPage = 0
		  mSchemaCursor = 0
		  LoadSchema
		  LoadPage
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0
		Sub Leave()
		  // Nothing to clean up
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21
		Private Sub LoadSchema()
		  mColumnNames.RemoveAll
		  mColumnTypes.RemoveAll

		  Var db As DBManager = mController.DB
		  If Not db.IsOpen Then Return

		  mTotalRows = db.TableRowCount(mTableName)

		  Var rs As RowSet = db.TableColumnInfo(mTableName)
		  If rs Is Nil Then Return

		  While Not rs.AfterLastRow
		    mColumnNames.Add(rs.Column("name").StringValue)
		    mColumnTypes.Add(rs.Column("type").StringValue)
		    rs.MoveToNextRow
		  Wend
		  rs.Close
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21
		Private Sub LoadPage()
		  mPageData.RemoveAll
		  mPageColumnNames.RemoveAll
		  mPageRowCount = 0

		  Var db As DBManager = mController.DB
		  If Not db.IsOpen Then Return

		  Var offset As Integer = mPage * kPageSize
		  Var rs As RowSet = db.QueryPage(mTableName, offset, kPageSize)
		  If rs Is Nil Then Return

		  // Store column names from result
		  Var ci As Integer = 0
		  While ci < rs.ColumnCount
		    mPageColumnNames.Add(rs.ColumnAt(ci).Name)
		    ci = ci + 1
		  Wend

		  // Store all row data as flat 1D array (row-major: row*colCount+col)
		  While Not rs.AfterLastRow
		    ci = 0
		    While ci < rs.ColumnCount
		      mPageData.Add(rs.ColumnAt(ci).StringValue)
		      ci = ci + 1
		    Wend
		    mPageRowCount = mPageRowCount + 1
		    rs.MoveToNextRow
		  Wend
		  rs.Close
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0
		Function TotalPages() As Integer
		  If mTotalRows = 0 Then Return 1
		  Return (mTotalRows + kPageSize - 1) / kPageSize
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0
		Sub Render(canvas As XjCanvas, w As Integer, h As Integer)
		  // Title bar (2 rows)
		  Var db As DBManager = mController.DB
		  canvas.FillRegion(0, 0, w, 2, " ", ThemeModule.TitleBar)
		  canvas.WriteText(0, 0, ThemeModule.PadRight(" XjTTY SQLite Backup  " + ThemeModule.kVersion, w), ThemeModule.TitleBar)
		  canvas.WriteText(0, 1, ThemeModule.PadRight(" Browse Databases  " + Chr(&h00BB) + "  " + db.DatabaseFileName + "  " + Chr(&h00BB) + "  " + mTableName, w), ThemeModule.TitleBarBreadcrumb)

		  // Main area height: minus title(2), info(1), hint(1)
		  Var mainH As Integer = h - 4
		  Var leftW As Integer = 50

		  // Schema panel (left, fixed width)
		  canvas.DrawBox(0, 2, leftW, mainH, ThemeModule.Border, 0)
		  canvas.WriteText(2, 2, " Columns ", ThemeModule.AccentBold)

		  Var colNameW As Integer = leftW / 2
		  Var colTypeW As Integer = leftW - colNameW - 3
		  Var schemaVisH As Integer = mainH - 2
		  For i As Integer = 0 To mColumnNames.Count - 1
		    If i >= schemaVisH Then Exit
		    Var y As Integer = 3 + i
		    Var nameStr As String = ThemeModule.Truncate(mColumnNames(i), colNameW - 1)
		    Var typeStr As String = ThemeModule.Truncate(mColumnTypes(i), colTypeW)

		    If i = mSchemaCursor Then
		      canvas.FillRegion(1, y, leftW - 2, 1, " ", ThemeModule.Selected)
		      canvas.WriteText(1, y, ThemeModule.PadRight(nameStr, colNameW), ThemeModule.Selected)
		      canvas.WriteText(colNameW + 1, y, typeStr, ThemeModule.Selected)
		    Else
		      canvas.WriteText(1, y, ThemeModule.PadRight(nameStr, colNameW), ThemeModule.Normal)
		      canvas.WriteText(colNameW + 1, y, typeStr, ThemeModule.Muted)
		    End If
		  Next

		  // Data panel (right, auto-fill remaining width)
		  Var rpX As Integer = leftW
		  Var rpW As Integer = w - leftW
		  Var pageStr As String = "Page " + Str(mPage + 1) + "/" + Str(TotalPages)
		  canvas.DrawBox(rpX, 2, rpW, mainH, ThemeModule.BorderFocused, 0)
		  canvas.WriteText(rpX + 2, 2, " Data (" + pageStr + ") ", ThemeModule.AccentBold)

		  If mPageColumnNames.Count = 0 Then
		    canvas.WriteText(rpX + 2, 4, "No data", ThemeModule.Muted)
		  Else
		    // Calculate column widths (equal split, min 6)
		    Var numCols As Integer = mPageColumnNames.Count
		    Var availW As Integer = rpW - 2
		    Var colW As Integer = availW / numCols
		    If colW < 6 Then colW = 6

		    // Header
		    Var hdrY As Integer = 3
		    Var cx As Integer = rpX + 1
		    For ci As Integer = 0 To numCols - 1
		      If cx >= rpX + rpW - 1 Then Exit
		      Var hdr As String = ThemeModule.PadRight(ThemeModule.Truncate(mPageColumnNames(ci), colW - 1), colW)
		      canvas.WriteText(cx, hdrY, hdr, ThemeModule.Header)
		      cx = cx + colW
		    Next

		    // Separator
		    canvas.FillRegion(rpX + 1, hdrY + 1, rpW - 2, 1, Chr(&h2500), ThemeModule.Muted)

		    // Data rows
		    Var dataVisH As Integer = mainH - 4
		    For ri As Integer = 0 To mPageRowCount - 1
		      If ri >= dataVisH Then Exit
		      Var y As Integer = hdrY + 2 + ri
		      Var rowStyle As XjStyle
		      If ri Mod 2 = 1 Then
		        rowStyle = ThemeModule.AltRow
		      Else
		        rowStyle = ThemeModule.Normal
		      End If

		      cx = rpX + 1
		      For ci As Integer = 0 To numCols - 1
		        If cx >= rpX + rpW - 1 Then Exit
		        Var cellIdx As Integer = ri * numCols + ci
		        Var val As String = ""
		        If cellIdx < mPageData.Count Then val = mPageData(cellIdx)
		        Var cell As String = ThemeModule.PadRight(ThemeModule.Truncate(val, colW - 1), colW)
		        canvas.WriteText(cx, y, cell, rowStyle)
		        cx = cx + colW
		      Next
		    Next
		  End If

		  // Info bar
		  Var infoText As String = " " + mTableName + "  |  Rows: " + Str(mTotalRows) + "  |  " + Str(mColumnNames.Count) + " columns  |  Page: " + Str(mPage + 1) + "/" + Str(TotalPages)
		  canvas.FillRegion(0, h - 2, w, 1, " ", ThemeModule.Muted)
		  canvas.WriteText(0, h - 2, ThemeModule.Truncate(infoText, w), ThemeModule.Muted)

		  // Hint bar
		  canvas.FillRegion(0, h - 1, w, 1, " ", New XjStyle)
		  Var hints As String = "[PgDn/PgUp] Page  [E] Export  [Esc/B] Back  [" + Chr(&h2191) + Chr(&h2193) + "] Column  [Q] Quit"
		  canvas.WriteText(0, h - 1, ThemeModule.Truncate(hints, w), ThemeModule.Muted)
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0
		Sub HandleKey(key As XjKeyEvent)
		  Select Case key.KeyCode
		  Case XjKeyEvent.KEY_PAGEDOWN
		    If mPage < TotalPages - 1 Then
		      mPage = mPage + 1
		      LoadPage
		    End If

		  Case XjKeyEvent.KEY_PAGEUP
		    If mPage > 0 Then
		      mPage = mPage - 1
		      LoadPage
		    End If

		  Case XjKeyEvent.KEY_HOME
		    mPage = 0
		    LoadPage

		  Case XjKeyEvent.KEY_END_
		    mPage = TotalPages - 1
		    LoadPage

		  Case XjKeyEvent.KEY_UP
		    If mSchemaCursor > 0 Then mSchemaCursor = mSchemaCursor - 1

		  Case XjKeyEvent.KEY_DOWN
		    If mSchemaCursor < mColumnNames.Count - 1 Then mSchemaCursor = mSchemaCursor + 1

		  Case XjKeyEvent.KEY_ESCAPE
		    mController.SetScreen(AppController.kScreenTableList)
		  End Select

		  If key.IsCharKey Then
		    Select Case key.Char.Lowercase
		    Case "e"
		      mController.SetCurrentTableName(mTableName)
		      mController.ShowExport
		    Case "b"
		      mController.SetScreen(AppController.kScreenTableList)
		    End Select
		  End If
		End Sub
	#tag EndMethod


	#tag Property, Flags = &h21
		Private mController As AppController
	#tag EndProperty

	#tag Property, Flags = &h21
		Private mTableName As String
	#tag EndProperty

	#tag Property, Flags = &h21
		Private mColumnNames() As String
	#tag EndProperty

	#tag Property, Flags = &h21
		Private mColumnTypes() As String
	#tag EndProperty

	#tag Property, Flags = &h21
		Private mPage As Integer
	#tag EndProperty

	#tag Property, Flags = &h21
		Private mTotalRows As Integer
	#tag EndProperty

	#tag Property, Flags = &h21
		Private mPageData() As String
	#tag EndProperty

	#tag Property, Flags = &h21
		Private mPageRowCount As Integer
	#tag EndProperty

	#tag Property, Flags = &h21
		Private mPageColumnNames() As String
	#tag EndProperty

	#tag Property, Flags = &h21
		Private mSchemaCursor As Integer
	#tag EndProperty


End Class
#tag EndClass
