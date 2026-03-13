#tag Class
Protected Class ExportScreen
	#tag Method, Flags = &h0
		Sub Constructor(controller As AppController)
		  mController = controller
		  mScopeCursor = 0
		  mFormatCursor = 0
		  mStatus = ""
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0
		Sub OnEnter()
		  mScopeCursor = 0
		  mFormatCursor = 0
		  mStatus = ""
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0
		Sub Render(canvas As XjCanvas, w As Integer, h As Integer)
		  // Modal overlay centered in terminal
		  Var bw As Integer = 54
		  Var bh As Integer = 18
		  If bw > w - 4 Then bw = w - 4
		  If bh > h - 2 Then bh = h - 2

		  Var bx As Integer = (w - bw) / 2
		  Var by As Integer = (h - bh) / 2

		  // Shadow / background fill
		  canvas.FillRegion(bx, by, bw, bh, " ", ThemeModule.Normal)

		  // Double-border box
		  canvas.DrawBox(bx, by, bw, bh, ThemeModule.AccentBold, 1)
		  canvas.WriteText(bx + 2, by, " Export ", ThemeModule.AccentBold)

		  Var y As Integer = by + 2
		  Var x As Integer = bx + 3
		  Var iw As Integer = bw - 8

		  // Scope section
		  canvas.WriteText(x, y, "Scope:", ThemeModule.Header)
		  y = y + 1

		  Var scopes() As String
		  scopes.Add("Full Database (" + mController.DB.DatabaseFileName + ")")
		  scopes.Add("Current Table (" + mController.CurrentTableName + ")")

		  For i As Integer = 0 To scopes.Count - 1
		    Var label As String = ThemeModule.Truncate(scopes(i), iw - 4)
		    If i = mScopeCursor Then
		      canvas.WriteText(x, y + i, Chr(&h25B6) + " " + ThemeModule.PadRight(label, iw - 2), ThemeModule.Selected)
		    Else
		      canvas.WriteText(x, y + i, "  " + ThemeModule.PadRight(label, iw - 2), ThemeModule.Normal)
		    End If
		  Next
		  y = y + scopes.Count + 1

		  // Format section
		  canvas.WriteText(x, y, "Format:", ThemeModule.Header)
		  y = y + 1

		  Var formats() As String
		  formats.Add("SQL  (CREATE TABLE + INSERTs)")
		  formats.Add("CSV  (comma-separated values)")
		  formats.Add("JSON (array of objects)")

		  For i As Integer = 0 To formats.Count - 1
		    If i = mFormatCursor Then
		      canvas.WriteText(x, y + i, Chr(&h25B6) + " " + ThemeModule.PadRight(formats(i), iw - 2), ThemeModule.Selected)
		    Else
		      canvas.WriteText(x, y + i, "  " + ThemeModule.PadRight(formats(i), iw - 2), ThemeModule.Normal)
		    End If
		  Next
		  y = y + formats.Count + 1

		  // Output path
		  canvas.WriteText(x, y, "Output:", ThemeModule.Header)
		  y = y + 1
		  Var outPath As String = BuildPreviewPath
		  canvas.WriteText(x, y, ThemeModule.Truncate(outPath, iw), ThemeModule.Muted)
		  y = y + 2

		  // Status
		  If mStatus <> "" Then
		    canvas.WriteText(x, y, ThemeModule.Truncate(mStatus, iw), ThemeModule.Success)
		    y = y + 1
		  End If

		  // Buttons
		  canvas.WriteText(x, by + bh - 2, "[Enter] Export     [Tab] Switch Section     [Esc] Cancel", ThemeModule.Muted)
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21
		Private Function BuildPreviewPath() As String
		  Var ext() As String = Array("sql", "csv", "json")
		  Var formatExt As String = ext(mFormatCursor)

		  Var baseName As String
		  If mScopeCursor = 0 Then
		    Var dbName As String = mController.DB.DatabaseFileName
		    Var dotPos As Integer = dbName.IndexOf(".")
		    If dotPos > 0 Then dbName = dbName.Left(dotPos)
		    baseName = dbName
		  Else
		    baseName = mController.CurrentTableName
		  End If

		  Return "exports/" + baseName + "_YYYY-MM-DD." + formatExt
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0
		Function HandleKey(key As XjKeyEvent) As Boolean
		  Select Case key.KeyCode
		  Case XjKeyEvent.KEY_UP
		    If mActiveSection = 0 Then
		      If mScopeCursor > 0 Then mScopeCursor = mScopeCursor - 1
		    Else
		      If mFormatCursor > 0 Then mFormatCursor = mFormatCursor - 1
		    End If
		    Return True

		  Case XjKeyEvent.KEY_DOWN
		    If mActiveSection = 0 Then
		      If mScopeCursor < 1 Then mScopeCursor = mScopeCursor + 1
		    Else
		      If mFormatCursor < 2 Then mFormatCursor = mFormatCursor + 1
		    End If
		    Return True

		  Case XjKeyEvent.KEY_TAB
		    mActiveSection = 1 - mActiveSection
		    Return True

		  Case XjKeyEvent.KEY_ENTER
		    RunExport
		    Return True

		  Case XjKeyEvent.KEY_ESCAPE
		    mController.HideExport
		    Return True
		  End Select

		  Return False
		End Function
	#tag EndMethod

	#tag Method, Flags = &h21
		Private Sub RunExport()
		  Var db As DBManager = mController.DB
		  If Not db.IsOpen Then
		    mStatus = "Error: No database open"
		    Return
		  End If

		  Var tableName As String = mController.CurrentTableName

		  Var ext() As String = Array("sql", "csv", "json")
		  Var formatExt As String = ext(mFormatCursor)

		  Var baseName As String
		  If mScopeCursor = 0 Then
		    Var dbName As String = db.DatabaseFileName
		    Var dotPos As Integer = dbName.IndexOf(".")
		    If dotPos > 0 Then dbName = dbName.Left(dotPos)
		    baseName = dbName
		  Else
		    baseName = tableName
		  End If

		  Var outputPath As String = ExportModule.BuildOutputPath(baseName, formatExt)
		  If outputPath = "" Then
		    mStatus = "Error: Cannot create exports/ folder"
		    Return
		  End If

		  Var success As Boolean = False

		  Select Case mFormatCursor
		  Case 0  // SQL
		    success = ExportModule.ExportSQL(db, mScopeCursor, tableName, outputPath)
		  Case 1  // CSV
		    If mScopeCursor = 0 Then
		      // Export all tables as separate CSVs
		      Var tables() As String = db.ListTables
		      success = True
		      For i As Integer = 0 To tables.Count - 1
		        Var tblPath As String = ExportModule.BuildOutputPath(tables(i), "csv")
		        If Not ExportModule.ExportCSV(db, tables(i), tblPath) Then success = False
		      Next
		    Else
		      success = ExportModule.ExportCSV(db, tableName, outputPath)
		    End If
		  Case 2  // JSON
		    If mScopeCursor = 0 Then
		      Var tables() As String = db.ListTables
		      success = True
		      For i As Integer = 0 To tables.Count - 1
		        Var tblPath As String = ExportModule.BuildOutputPath(tables(i), "json")
		        If Not ExportModule.ExportJSON(db, tables(i), tblPath) Then success = False
		      Next
		    Else
		      success = ExportModule.ExportJSON(db, tableName, outputPath)
		    End If
		  End Select

		  If success Then
		    mStatus = Chr(&h2713) + " Exported to exports/"
		  Else
		    mStatus = Chr(&h2717) + " Export failed"
		  End If
		End Sub
	#tag EndMethod


	#tag Property, Flags = &h21
		Private mController As AppController
	#tag EndProperty

	#tag Property, Flags = &h21
		Private mScopeCursor As Integer
	#tag EndProperty

	#tag Property, Flags = &h21
		Private mFormatCursor As Integer
	#tag EndProperty

	#tag Property, Flags = &h21
		Private mActiveSection As Integer
	#tag EndProperty

	#tag Property, Flags = &h21
		Private mStatus As String
	#tag EndProperty


End Class
#tag EndClass
