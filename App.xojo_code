#tag Class
Protected Class App
Inherits ConsoleApplication
	#tag Event
		Function Run(args() as String) As Integer
		  #Pragma Unused args

		  // Minimum terminal size check
		  Var w As Integer = 0
		  Var h As Integer = 0
		  XjTerminal.GetSize(w, h)
		  If w < 100 Or h < 30 Then
		    Print("Terminal too small. Minimum 100x30 required (current: " + Str(w) + "x" + Str(h) + ")")
		    Return 1
		  End If

		  // Set terminal title
		  XjTerminal.Write(XjANSI.SetTitle("XjTTY SQLite Backup"))

		  // Create event loop and controller
		  Var eventLoop As New XjEventLoop(33)
		  eventLoop.AutoAlternateScreen = True
		  eventLoop.AutoHideCursor = True

		  Var controller As New AppController
		  controller.Start(eventLoop)

		  Return 0
		End Function
	#tag EndEvent


End Class
#tag EndClass
