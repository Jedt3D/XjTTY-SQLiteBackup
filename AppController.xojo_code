#tag Class
Protected Class AppController
	#tag Method, Flags = &h0
		Sub Start(eventLoop As XjEventLoop)
		  mLoop = eventLoop
		  mW = XjTerminal.Width
		  mH = XjTerminal.Height
		  mDirty = True
		  mShowHelp = False
		  mShowExport = False

		  // Init DB manager
		  mDB = New DBManager

		  // Init screens
		  mBrowserScreen = New DatabaseBrowserScreen(Self)
		  mTableListScreen = New TableListScreen(Self)
		  mTableDataScreen = New TableDataScreen(Self)
		  mExportScreen = New ExportScreen(Self)
		  mDataDictScreen = New DataDictScreen(Self)
		  mHelpScreen = New HelpScreen(Self)

		  // Wire event loop delegates
		  mLoop.SetOnKeyPress(AddressOf HandleKey)
		  mLoop.SetOnTick(AddressOf HandleTick)
		  mLoop.SetOnResize(AddressOf HandleResize)

		  // Start on browser screen
		  mCurrentScreen = kScreenBrowser
		  mBrowserScreen.OnEnter

		  // Run loop (blocks)
		  mLoop.Run
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0
		Sub Stop()
		  If mDB.IsOpen Then mDB.Close
		  mLoop.Stop_
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0
		Sub SetScreen(screenId As Integer)
		  // Exit current
		  Select Case mCurrentScreen
		  Case kScreenBrowser
		    mBrowserScreen.Leave
		  Case kScreenTableList
		    mTableListScreen.Leave
		  Case kScreenTableData
		    mTableDataScreen.Leave
		  Case kScreenDataDict
		    mDataDictScreen.Leave
		  End Select

		  mCurrentScreen = screenId
		  mShowHelp = False
		  mShowExport = False

		  // Enter new
		  Select Case mCurrentScreen
		  Case kScreenBrowser
		    mBrowserScreen.OnEnter
		  Case kScreenTableList
		    mTableListScreen.OnEnter
		  Case kScreenTableData
		    mTableDataScreen.OnEnter
		  Case kScreenDataDict
		    mDataDictScreen.OnEnter
		  End Select

		  mDirty = True
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0
		Sub ShowHelp()
		  mShowHelp = True
		  mDirty = True
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0
		Sub HideHelp()
		  mShowHelp = False
		  mDirty = True
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0
		Sub ShowExport()
		  mShowExport = True
		  mExportScreen.OnEnter
		  mDirty = True
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0
		Sub HideExport()
		  mShowExport = False
		  mDirty = True
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0
		Sub ShowDataDict()
		  SetScreen(kScreenDataDict)
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0
		Sub HandleKey(key As XjKeyEvent)
		  // Global: Q quits from anywhere, ? shows help
		  If key.IsCharKey Then
		    Var ch As String = key.Char.Lowercase
		    If ch = "q" Then
		      Stop
		      Return
		    End If
		    If ch = "?" Or ch = "h" Then
		      If mShowHelp Then
		        HideHelp
		      Else
		        ShowHelp
		      End If
		      Return
		    End If
		  End If

		  If key.IsEscape And mShowHelp Then
		    HideHelp
		    Return
		  End If

		  If key.IsEscape And mShowExport Then
		    HideExport
		    Return
		  End If

		  // Dispatch to overlay first
		  If mShowHelp Then
		    mHelpScreen.HandleKey(key)
		    mDirty = True
		    Return
		  End If

		  If mShowExport Then
		    If mExportScreen.HandleKey(key) Then
		      mDirty = True
		      Return
		    End If
		  End If

		  // Dispatch to active screen
		  Select Case mCurrentScreen
		  Case kScreenBrowser
		    mBrowserScreen.HandleKey(key)
		  Case kScreenTableList
		    mTableListScreen.HandleKey(key)
		  Case kScreenTableData
		    mTableDataScreen.HandleKey(key)
		  Case kScreenDataDict
		    mDataDictScreen.HandleKey(key)
		  End Select

		  mDirty = True
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0
		Sub HandleTick(n As Integer)
		  #Pragma Unused n

		  // Tick active screen for animations
		  Select Case mCurrentScreen
		  Case kScreenDataDict
		    mDataDictScreen.HandleTick(n)
		  End Select

		  If mDirty Then
		    Render
		    mDirty = False
		  End If
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0
		Sub HandleResize(w As Integer, h As Integer)
		  mW = w
		  mH = h
		  mPrevCanvas = Nil  // force full redraw on resize
		  mDirty = True
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21
		Private Sub Render()
		  If mW < 10 Or mH < 5 Then Return

		  Var canvas As New XjCanvas(mW, mH)

		  // Render active screen
		  Select Case mCurrentScreen
		  Case kScreenBrowser
		    mBrowserScreen.Render(canvas, mW, mH)
		  Case kScreenTableList
		    mTableListScreen.Render(canvas, mW, mH)
		  Case kScreenTableData
		    mTableDataScreen.Render(canvas, mW, mH)
		  Case kScreenDataDict
		    mDataDictScreen.Render(canvas, mW, mH)
		  End Select

		  // Overlays on top
		  If mShowExport Then
		    mExportScreen.Render(canvas, mW, mH)
		  End If
		  If mShowHelp Then
		    mHelpScreen.Render(canvas, mW, mH)
		  End If

		  // Write to terminal
		  Var output As String
		  If mPrevCanvas Is Nil Then
		    output = canvas.Render
		  Else
		    output = canvas.DiffRender(mPrevCanvas)
		  End If

		  XjTerminal.Write(output)
		  mPrevCanvas = canvas.Snapshot
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0
		Function DB() As DBManager
		  Return mDB
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0
		Function CurrentTableName() As String
		  Return mCurrentTableName
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0
		Sub SetCurrentTableName(name As String)
		  mCurrentTableName = name
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0
		Function CurrentDBPath() As String
		  Return mCurrentDBPath
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0
		Sub SetCurrentDBPath(path As String)
		  mCurrentDBPath = path
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0
		Sub MarkDirty()
		  mDirty = True
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0
		Function TermWidth() As Integer
		  Return mW
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0
		Function TermHeight() As Integer
		  Return mH
		End Function
	#tag EndMethod


	#tag Property, Flags = &h21
		Private mLoop As XjEventLoop
	#tag EndProperty

	#tag Property, Flags = &h21
		Private mDB As DBManager
	#tag EndProperty

	#tag Property, Flags = &h21
		Private mCurrentScreen As Integer
	#tag EndProperty

	#tag Property, Flags = &h21
		Private mW As Integer
	#tag EndProperty

	#tag Property, Flags = &h21
		Private mH As Integer
	#tag EndProperty

	#tag Property, Flags = &h21
		Private mDirty As Boolean
	#tag EndProperty

	#tag Property, Flags = &h21
		Private mShowHelp As Boolean
	#tag EndProperty

	#tag Property, Flags = &h21
		Private mShowExport As Boolean
	#tag EndProperty

	#tag Property, Flags = &h21
		Private mPrevCanvas As XjCanvas
	#tag EndProperty

	#tag Property, Flags = &h21
		Private mBrowserScreen As DatabaseBrowserScreen
	#tag EndProperty

	#tag Property, Flags = &h21
		Private mTableListScreen As TableListScreen
	#tag EndProperty

	#tag Property, Flags = &h21
		Private mTableDataScreen As TableDataScreen
	#tag EndProperty

	#tag Property, Flags = &h21
		Private mExportScreen As ExportScreen
	#tag EndProperty

	#tag Property, Flags = &h21
		Private mDataDictScreen As DataDictScreen
	#tag EndProperty

	#tag Property, Flags = &h21
		Private mHelpScreen As HelpScreen
	#tag EndProperty

	#tag Property, Flags = &h21
		Private mCurrentTableName As String
	#tag EndProperty

	#tag Property, Flags = &h21
		Private mCurrentDBPath As String
	#tag EndProperty


	#tag Constant, Name = kScreenBrowser, Type = Double, Dynamic = False, Default = \"0", Scope = Public
	#tag EndConstant

	#tag Constant, Name = kScreenTableList, Type = Double, Dynamic = False, Default = \"1", Scope = Public
	#tag EndConstant

	#tag Constant, Name = kScreenTableData, Type = Double, Dynamic = False, Default = \"2", Scope = Public
	#tag EndConstant

	#tag Constant, Name = kScreenDataDict, Type = Double, Dynamic = False, Default = \"3", Scope = Public
	#tag EndConstant

	#tag Constant, Name = kScreenHelp, Type = Double, Dynamic = False, Default = \"4", Scope = Public
	#tag EndConstant


End Class
#tag EndClass
