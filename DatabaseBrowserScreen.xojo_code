#tag Class
Protected Class DatabaseBrowserScreen
	#tag Method, Flags = &h0
		Sub Constructor(controller As AppController)
		  mController = controller
		  mCursor = 0
		  mScrollOffset = 0
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0
		Sub OnEnter()
		  ScanDBFolder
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
		Private Sub ScanDBFolder()
		  mFiles.RemoveAll
		  mFilePaths.RemoveAll

		  // Find db/ folder relative to app
		  Var appFolder As FolderItem = App.ExecutableFile.Parent
		  If appFolder Is Nil Then Return

		  Var dbFolder As FolderItem = appFolder.Child("db")
		  If dbFolder Is Nil Or Not dbFolder.Exists Then
		    // Also try project folder (for IDE runs)
		    dbFolder = appFolder.Child("db")
		    If dbFolder Is Nil Or Not dbFolder.Exists Then Return
		  End If

		  For i As Integer = 0 To dbFolder.Count - 1
		    Var fi As FolderItem = dbFolder.ChildAt(i)
		    If fi <> Nil And Not fi.IsFolder Then
		      Var name As String = fi.Name.Lowercase
		      If name.Right(7) = ".sqlite" Or name.Right(3) = ".db" Or name.Right(8) = ".sqlite3" Then
		        mFiles.Add(fi.Name)
		        mFilePaths.Add(fi.NativePath)
		      End If
		    End If
		  Next
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0
		Sub Render(canvas As XjCanvas, w As Integer, h As Integer)
		  // Title bar (2 rows)
		  canvas.FillRegion(0, 0, w, 2, " ", ThemeModule.TitleBar)
		  canvas.WriteText(0, 0, ThemeModule.PadRight(" XjTTY SQLite Backup  " + ThemeModule.kVersion, w), ThemeModule.TitleBar)
		  canvas.WriteText(0, 1, ThemeModule.PadRight(" Browse Databases", w), ThemeModule.TitleBarBreadcrumb)

		  // Main area height: minus title(2), info(1), hint(1)
		  Var mainH As Integer = h - 4

		  // Left panel
		  Var panelW As Integer = 30
		  If panelW > w - 2 Then panelW = w - 2

		  canvas.DrawBox(0, 2, panelW, mainH, ThemeModule.Border, 0)
		  canvas.WriteText(2, 2, " Databases ", ThemeModule.AccentBold)

		  // File list
		  Var visibleRows As Integer = mainH - 2
		  If mFiles.Count = 0 Then
		    canvas.WriteText(2, 4, "No .sqlite files found", ThemeModule.Muted)
		    canvas.WriteText(2, 5, "in db/ folder", ThemeModule.Muted)
		  Else
		    For i As Integer = 0 To mFiles.Count - 1
		      Var displayRow As Integer = i - mScrollOffset
		      If displayRow < 0 Then Continue
		      If displayRow >= visibleRows Then Exit

		      Var y As Integer = 3 + displayRow
		      Var name As String = ThemeModule.Truncate(mFiles(i), panelW - 4)

		      If i = mCursor Then
		        canvas.FillRegion(1, y, panelW - 2, 1, " ", ThemeModule.Selected)
		        canvas.WriteText(2, y, Chr(&h25B6) + " " + ThemeModule.PadRight(name, panelW - 5), ThemeModule.Selected)
		      Else
		        canvas.WriteText(2, y, "  " + ThemeModule.PadRight(name, panelW - 4), ThemeModule.Normal)
		      End If
		    Next
		  End If

		  // Right panel: instructions
		  Var rpX As Integer = panelW
		  Var rpW As Integer = w - panelW
		  canvas.DrawBox(rpX, 2, rpW, mainH, ThemeModule.Border, 0)
		  canvas.WriteText(rpX + 2, 2, " Welcome ", ThemeModule.AccentBold)

		  Var infoLines() As String
		  infoLines.Add("XjTTY SQLite Backup")
		  infoLines.Add("")
		  infoLines.Add("A TUI browser and exporter")
		  infoLines.Add("for SQLite databases.")
		  infoLines.Add("")
		  infoLines.Add("Features:")
		  infoLines.Add("  " + Chr(&h2022) + " Browse tables and data")
		  infoLines.Add("  " + Chr(&h2022) + " Export to SQL / CSV / JSON")
		  infoLines.Add("  " + Chr(&h2022) + " Generate HTML data dict")
		  infoLines.Add("")
		  infoLines.Add("Select a database to begin.")

		  Var maxInfoW As Integer = rpW - 4
		  For i As Integer = 0 To infoLines.Count - 1
		    If 3 + i >= mainH Then Exit
		    Var line As String = ThemeModule.Truncate(infoLines(i), maxInfoW)
		    canvas.WriteText(rpX + 2, 3 + i, line, ThemeModule.Normal)
		  Next

		  // Info bar
		  Var infoStyle As XjStyle = ThemeModule.Muted
		  Var infoText As String = " " + Str(mFiles.Count) + " database(s) in db/"
		  canvas.FillRegion(0, h - 2, w, 1, " ", infoStyle)
		  canvas.WriteText(0, h - 2, ThemeModule.PadRight(infoText, w), infoStyle)

		  // Hint bar
		  canvas.FillRegion(0, h - 1, w, 1, " ", New XjStyle)
		  Var hintParts() As String
		  hintParts.Add(RenderHint("Enter", "Open"))
		  hintParts.Add(RenderHint(Chr(&h2191)+Chr(&h2193), "Move"))
		  hintParts.Add(RenderHint("?", "Help"))
		  hintParts.Add(RenderHint("Q", "Quit"))
		  canvas.WriteText(0, h - 1, String.FromArray(hintParts, "  "), New XjStyle)
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21
		Private Function RenderHint(key As String, desc As String) As String
		  // Returns [KEY] desc as plain string (styles handled by WriteText with hintKey style)
		  Return "[" + key + "] " + desc
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0
		Sub HandleKey(key As XjKeyEvent)
		  If mFiles.Count = 0 Then Return

		  Select Case key.KeyCode
		  Case XjKeyEvent.KEY_UP
		    If mCursor > 0 Then
		      mCursor = mCursor - 1
		      If mCursor < mScrollOffset Then mScrollOffset = mCursor
		    End If

		  Case XjKeyEvent.KEY_DOWN
		    If mCursor < mFiles.Count - 1 Then
		      mCursor = mCursor + 1
		    End If

		  Case XjKeyEvent.KEY_HOME
		    mCursor = 0
		    mScrollOffset = 0

		  Case XjKeyEvent.KEY_END_
		    mCursor = mFiles.Count - 1

		  Case XjKeyEvent.KEY_ENTER
		    OpenSelected
		  End Select

		  If key.IsCharKey Then
		    If key.Char.Lowercase = "d" And mController.DB.IsOpen Then
		      mController.ShowDataDict
		    End If
		  End If
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21
		Private Sub OpenSelected()
		  If mCursor < 0 Or mCursor >= mFilePaths.Count Then Return

		  Var path As String = mFilePaths(mCursor)
		  mController.DB.Close

		  If mController.DB.Open(path) Then
		    mController.SetCurrentDBPath(path)
		    mController.SetScreen(AppController.kScreenTableList)
		  End If
		End Sub
	#tag EndMethod


	#tag Property, Flags = &h21
		Private mController As AppController
	#tag EndProperty

	#tag Property, Flags = &h21
		Private mFiles() As String
	#tag EndProperty

	#tag Property, Flags = &h21
		Private mFilePaths() As String
	#tag EndProperty

	#tag Property, Flags = &h21
		Private mCursor As Integer
	#tag EndProperty

	#tag Property, Flags = &h21
		Private mScrollOffset As Integer
	#tag EndProperty


End Class
#tag EndClass
