#tag Class
Protected Class HelpScreen
	#tag Method, Flags = &h0
		Sub Constructor(controller As AppController)
		  mController = controller
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0
		Sub Render(canvas As XjCanvas, w As Integer, h As Integer)
		  Var bw As Integer = 60
		  Var bh As Integer = 22
		  If bw > w - 4 Then bw = w - 4
		  If bh > h - 2 Then bh = h - 2

		  Var bx As Integer = (w - bw) / 2
		  Var by As Integer = (h - bh) / 2

		  canvas.FillRegion(bx, by, bw, bh, " ", ThemeModule.Normal)
		  canvas.DrawBox(bx, by, bw, bh, ThemeModule.AccentBold, 1)
		  canvas.WriteText(bx + 2, by, " Keyboard Reference ", ThemeModule.AccentBold)

		  Var rows() As String
		  rows.Add("Key          Context          Action")
		  rows.Add(String.FromArray(Array(String.FromArray(Array("─────────────────────────────────────────────────────"), "")), ""))
		  rows.Add("↑ / ↓        All lists        Move selection")
		  rows.Add("Enter        List             Open / confirm")
		  rows.Add("Esc / B      Screens          Go back")
		  rows.Add("Tab          Export dialog    Switch section")
		  rows.Add("E            Table list/data  Open Export dialog")
		  rows.Add("D            Browser/tables   Generate data dict")
		  rows.Add("PgDn / PgUp  Table data       Next / prev page")
		  rows.Add("Home / End   Lists / data     First / last")
		  rows.Add("? / H        Any screen       Toggle this help")
		  rows.Add("Q            Any screen       Quit")
		  rows.Add("")
		  rows.Add("Export formats:  SQL · CSV · JSON")
		  rows.Add("Output folders:  exports/  · data-dict/")

		  For i As Integer = 0 To rows.Count - 1
		    Var y As Integer = by + 2 + i
		    If y >= by + bh - 2 Then Exit

		    Var lineStyle As XjStyle
		    If i = 0 Then
		      lineStyle = ThemeModule.Header
		    ElseIf i = 1 Then
		      lineStyle = ThemeModule.Muted
		    Else
		      lineStyle = ThemeModule.Normal
		    End If

		    canvas.WriteText(bx + 2, y, ThemeModule.Truncate(rows(i), bw - 4), lineStyle)
		  Next

		  canvas.WriteText(bx + 2, by + bh - 2, "[Esc] or [?] to close", ThemeModule.Muted)
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0
		Sub HandleKey(key As XjKeyEvent)
		  If key.IsEscape Then
		    mController.HideHelp
		  End If
		  If key.IsCharKey And (key.Char.Lowercase = "?" Or key.Char.Lowercase = "h") Then
		    mController.HideHelp
		  End If
		End Sub
	#tag EndMethod


	#tag Property, Flags = &h21
		Private mController As AppController
	#tag EndProperty


End Class
#tag EndClass
