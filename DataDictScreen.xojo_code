#tag Class
Protected Class DataDictScreen
	#tag Method, Flags = &h0
		Sub Constructor(controller As AppController)
		  mController = controller
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0
		Sub OnEnter()
		  mStatus = "Generating..."
		  mOutputPath = ""
		  mDone = False
		  mError = ""
		  mGenStarted = False
		  mTableCount = mController.DB.DatabaseTableCount
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0
		Sub Leave()
		  // Nothing to clean up
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0
		Sub HandleTick(n As Integer)
		  #Pragma Unused n
		  If Not mGenStarted And Not mDone Then
		    mGenStarted = True
		    RunGeneration
		  End If
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21
		Private Sub RunGeneration()
		  Var db As DBManager = mController.DB
		  If Not db.IsOpen Then
		    mError = "No database open"
		    mDone = True
		    Return
		  End If

		  // Build output path
		  Var appFolder As FolderItem = App.ExecutableFile.Parent
		  If appFolder Is Nil Then
		    mError = "Cannot find app folder"
		    mDone = True
		    Return
		  End If

		  Var dictDir As FolderItem = appFolder.Child("data-dict")
		  If Not dictDir.Exists Then dictDir.CreateAsFolder

		  Var now As DateTime = DateTime.Now
		  Var dateStr As String = Format(now.Year, "0000") + "-" + Format(now.Month, "00") + "-" + Format(now.Day, "00")
		  Var dbName As String = db.DatabaseFileName
		  Var dotPos As Integer = dbName.IndexOf(".")
		  If dotPos > 0 Then dbName = dbName.Left(dotPos)

		  Var fileName As String = dbName + "_" + dateStr + ".html"
		  mOutputPath = dictDir.Child(fileName).NativePath

		  Var gen As New DataDictGenerator(db)

		  If gen.Generate(mOutputPath) Then
		    mStatus = Chr(&h2713) + " Generated: data-dict/" + fileName
		    mDone = True
		  Else
		    mError = "Generation failed"
		    mDone = True
		  End If

		  mController.MarkDirty
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0
		Sub Render(canvas As XjCanvas, w As Integer, h As Integer)
		  // Title
		  canvas.FillRegion(0, 0, w, 1, " ", ThemeModule.TitleBar)
		  Var title As String = " XjTTY SQLite Backup  " + Chr(&h00BB) + " Generate Data Dictionary"
		  canvas.WriteText(0, 0, ThemeModule.PadRight(title, w), ThemeModule.TitleBar)

		  Var cx As Integer = 4
		  Var cy As Integer = 3

		  canvas.WriteText(cx, cy, "Database: " + mController.DB.DatabaseFileName, ThemeModule.Normal)
		  cy = cy + 2

		  If mError <> "" Then
		    canvas.WriteText(cx, cy, Chr(&h2717) + " Error: " + mError, ThemeModule.Error_)
		  ElseIf mDone Then
		    canvas.WriteText(cx, cy, mStatus, ThemeModule.Success)
		    cy = cy + 1
		    canvas.WriteText(cx, cy, "Output: " + mOutputPath, ThemeModule.Muted)
		    cy = cy + 2
		    canvas.WriteText(cx, cy, "[Enter] Back to Table List   [Q] Quit", ThemeModule.Muted)
		  Else
		    // Show spinner while generating
		    canvas.WriteText(cx, cy, Chr(&h23F3) + " " + mStatus, ThemeModule.Accent)
		  End If

		  // Hint
		  canvas.FillRegion(0, h - 1, w, 1, " ", New XjStyle)
		  canvas.WriteText(0, h - 1, "[Esc/B] Back  [Q] Quit", ThemeModule.Muted)
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0
		Sub HandleKey(key As XjKeyEvent)
		  If key.IsEscape Or key.IsEnter Then
		    mController.SetScreen(AppController.kScreenTableList)
		    Return
		  End If
		  If key.IsCharKey Then
		    If key.Char.Lowercase = "b" Then
		      mController.SetScreen(AppController.kScreenTableList)
		    End If
		  End If
		End Sub
	#tag EndMethod


	#tag Property, Flags = &h21
		Private mController As AppController
	#tag EndProperty

	#tag Property, Flags = &h21
		Private mStatus As String
	#tag EndProperty

	#tag Property, Flags = &h21
		Private mOutputPath As String
	#tag EndProperty

	#tag Property, Flags = &h21
		Private mDone As Boolean
	#tag EndProperty

	#tag Property, Flags = &h21
		Private mError As String
	#tag EndProperty

	#tag Property, Flags = &h21
		Private mGenStarted As Boolean
	#tag EndProperty

	#tag Property, Flags = &h21
		Private mTableCount As Integer
	#tag EndProperty


End Class
#tag EndClass
