#tag Class
Protected Class DataDictGenerator
	#tag Method, Flags = &h0
		Sub Constructor(db As DBManager)
		  mDB = db
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0
		Function Generate(outputPath As String) As Boolean
		  If Not mDB.IsOpen Then Return False
		  If outputPath = "" Then Return False

		  Try
		    Var fi As New FolderItem(outputPath, FolderItem.PathModes.Native)
		    Var stream As TextOutputStream = TextOutputStream.Create(fi)
		    If stream Is Nil Then Return False
		    stream.Encoding = Encodings.UTF8

		    Var tables() As String = mDB.ListTables

		    stream.WriteLine(HTMLHead(mDB.DatabaseFileName, tables))
		    stream.WriteLine(HTMLOverview(mDB, tables))

		    For i As Integer = 0 To tables.Count - 1
		      stream.WriteLine(HTMLTable(tables(i)))
		      App.DoEvents(0)
		      mProgress = i + 1
		    Next

		    stream.WriteLine(HTMLFooter)
		    stream.Close
		    Return True
		  Catch e As IOException
		    Return False
		  End Try
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0
		Function Progress() As Integer
		  Return mProgress
		End Function
	#tag EndMethod

	#tag Method, Flags = &h21
		Private Function HTMLHead(dbName As String, tables() As String) As String
		  Var nav As String = ""
		  For i As Integer = 0 To tables.Count - 1
		    nav = nav + "      <li><a href=""#table-" + HTMLEscape(tables(i)) + """>" + HTMLEscape(tables(i)) + "</a></li>" + EndOfLine
		  Next

		  Return "<!DOCTYPE html>" + EndOfLine + _
		    "<html lang=""en"">" + EndOfLine + _
		    "<head>" + EndOfLine + _
		    "<meta charset=""UTF-8"">" + EndOfLine + _
		    "<meta name=""viewport"" content=""width=device-width, initial-scale=1"">" + EndOfLine + _
		    "<title>Data Dictionary &mdash; " + HTMLEscape(dbName) + "</title>" + EndOfLine + _
		    "<style>" + EndOfLine + _
		    InlineCSS + EndOfLine + _
		    "</style>" + EndOfLine + _
		    "</head>" + EndOfLine + _
		    "<body>" + EndOfLine + _
		    "<nav class=""sidebar"">" + EndOfLine + _
		    "  <div class=""sidebar-header"">Data Dictionary</div>" + EndOfLine + _
		    "  <div class=""db-name"">" + HTMLEscape(dbName) + "</div>" + EndOfLine + _
		    "  <ul>" + EndOfLine + nav + "  </ul>" + EndOfLine + _
		    "</nav>" + EndOfLine + _
		    "<main>"
		End Function
	#tag EndMethod

	#tag Method, Flags = &h21
		Private Function HTMLOverview(db As DBManager, tables() As String) As String
		  Var now As String = DateTime.Now.ToString
		  Return "<section id=""overview"" class=""overview"">" + EndOfLine + _
		    "  <h1>Database Overview</h1>" + EndOfLine + _
		    "  <table class=""info-table"">" + EndOfLine + _
		    "    <tr><th>File</th><td>" + HTMLEscape(db.DatabaseFileName) + "</td></tr>" + EndOfLine + _
		    "    <tr><th>Size</th><td>" + HTMLEscape(db.DatabaseFileSize) + "</td></tr>" + EndOfLine + _
		    "    <tr><th>Tables</th><td>" + Str(tables.Count) + "</td></tr>" + EndOfLine + _
		    "    <tr><th>Encoding</th><td>" + HTMLEscape(db.DatabaseEncoding) + "</td></tr>" + EndOfLine + _
		    "    <tr><th>Page Size</th><td>" + Str(db.DatabasePageSize) + " bytes</td></tr>" + EndOfLine + _
		    "    <tr><th>Page Count</th><td>" + Str(db.DatabasePageCount) + "</td></tr>" + EndOfLine + _
		    "    <tr><th>Generated</th><td>" + HTMLEscape(now) + "</td></tr>" + EndOfLine + _
		    "  </table>" + EndOfLine + _
		    "</section>"
		End Function
	#tag EndMethod

	#tag Method, Flags = &h21
		Private Function HTMLTable(tableName As String) As String
		  Var rowCount As Integer = mDB.TableRowCount(tableName)

		  Var rows As String = ""
		  Var rs As RowSet = mDB.TableColumnInfo(tableName)
		  If rs <> Nil Then
		    While Not rs.AfterLastRow
		      Var colName As String = rs.Column("name").StringValue
		      Var colType As String = rs.Column("type").StringValue
		      Var notNull As Boolean = rs.Column("notnull").IntegerValue > 0
		      Var dflt As String = rs.Column("dflt_value").StringValue
		      Var pk As Boolean = rs.Column("pk").IntegerValue > 0

		      Var pkBadge As String = ""
		      If pk Then pkBadge = " <span class=""badge pk"">PK</span>"

		      Var nullStr As String = If(notNull, "NOT NULL", "nullable")
		      Var dfltStr As String = If(dflt = "", "&mdash;", HTMLEscape(dflt))

		      rows = rows + "      <tr>" + EndOfLine + _
		        "        <td class=""col-name"">" + HTMLEscape(colName) + pkBadge + "</td>" + EndOfLine + _
		        "        <td class=""col-type"">" + HTMLEscape(colType) + "</td>" + EndOfLine + _
		        "        <td>" + nullStr + "</td>" + EndOfLine + _
		        "        <td class=""col-default"">" + dfltStr + "</td>" + EndOfLine + _
		        "      </tr>" + EndOfLine
		      rs.MoveToNextRow
		    Wend
		    rs.Close
		  End If

		  Return "<section id=""table-" + HTMLEscape(tableName) + """ class=""table-section"">" + EndOfLine + _
		    "  <h2>" + HTMLEscape(tableName) + "</h2>" + EndOfLine + _
		    "  <p class=""row-count"">Rows: <strong>" + Str(rowCount) + "</strong></p>" + EndOfLine + _
		    "  <table class=""schema-table"">" + EndOfLine + _
		    "    <thead><tr><th>Column</th><th>Type</th><th>Nullable</th><th>Default</th></tr></thead>" + EndOfLine + _
		    "    <tbody>" + EndOfLine + rows + "    </tbody>" + EndOfLine + _
		    "  </table>" + EndOfLine + _
		    "</section>"
		End Function
	#tag EndMethod

	#tag Method, Flags = &h21
		Private Function HTMLFooter() As String
		  Return "</main>" + EndOfLine + _
		    "<script>" + EndOfLine + _
		    "// Highlight active nav item on scroll" + EndOfLine + _
		    "const sections = document.querySelectorAll('section[id]');" + EndOfLine + _
		    "const navLinks = document.querySelectorAll('nav a');" + EndOfLine + _
		    "window.addEventListener('scroll', () => {" + EndOfLine + _
		    "  let current = '';" + EndOfLine + _
		    "  sections.forEach(s => { if (window.scrollY >= s.offsetTop - 60) current = s.id; });" + EndOfLine + _
		    "  navLinks.forEach(a => { a.classList.toggle('active', a.getAttribute('href') === '#' + current); });" + EndOfLine + _
		    "});" + EndOfLine + _
		    "</script>" + EndOfLine + _
		    "</body>" + EndOfLine + _
		    "</html>"
		End Function
	#tag EndMethod

	#tag Method, Flags = &h21
		Private Function HTMLEscape(s As String) As String
		  Var result As String = s
		  result = result.ReplaceAll("&", "&amp;")
		  result = result.ReplaceAll("<", "&lt;")
		  result = result.ReplaceAll(">", "&gt;")
		  result = result.ReplaceAll("""", "&quot;")
		  Return result
		End Function
	#tag EndMethod

	#tag Method, Flags = &h21
		Private Function InlineCSS() As String
		  Return "* { box-sizing: border-box; margin: 0; padding: 0; }" + EndOfLine + _
		    "body { font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif; font-size: 14px; background: #f8f9fa; color: #212529; display: flex; min-height: 100vh; }" + EndOfLine + _
		    ".sidebar { width: 220px; min-height: 100vh; background: #1e293b; color: #e2e8f0; position: fixed; top: 0; left: 0; overflow-y: auto; padding-bottom: 2rem; }" + EndOfLine + _
		    ".sidebar-header { padding: 1.25rem 1rem 0.5rem; font-size: 0.75rem; text-transform: uppercase; letter-spacing: 0.1em; color: #94a3b8; font-weight: 600; }" + EndOfLine + _
		    ".db-name { padding: 0 1rem 1rem; font-size: 0.875rem; color: #38bdf8; font-weight: 500; word-break: break-all; }" + EndOfLine + _
		    ".sidebar ul { list-style: none; }" + EndOfLine + _
		    ".sidebar ul li a { display: block; padding: 0.4rem 1rem; color: #cbd5e1; text-decoration: none; font-size: 0.875rem; transition: background 0.15s; }" + EndOfLine + _
		    ".sidebar ul li a:hover, .sidebar ul li a.active { background: #334155; color: #f8fafc; }" + EndOfLine + _
		    "main { margin-left: 220px; padding: 2rem; flex: 1; max-width: 960px; }" + EndOfLine + _
		    "section { margin-bottom: 3rem; }" + EndOfLine + _
		    "h1 { font-size: 1.5rem; margin-bottom: 1rem; color: #1e293b; border-bottom: 2px solid #e2e8f0; padding-bottom: 0.5rem; }" + EndOfLine + _
		    "h2 { font-size: 1.25rem; margin-bottom: 0.5rem; color: #1e293b; }" + EndOfLine + _
		    ".table-section { background: #fff; border-radius: 8px; padding: 1.5rem; box-shadow: 0 1px 3px rgba(0,0,0,.1); }" + EndOfLine + _
		    ".overview { background: #fff; border-radius: 8px; padding: 1.5rem; box-shadow: 0 1px 3px rgba(0,0,0,.1); margin-bottom: 2rem; }" + EndOfLine + _
		    ".row-count { color: #64748b; font-size: 0.875rem; margin-bottom: 1rem; }" + EndOfLine + _
		    "table { width: 100%; border-collapse: collapse; margin-top: 0.75rem; }" + EndOfLine + _
		    "th { text-align: left; padding: 0.5rem 0.75rem; background: #f1f5f9; font-size: 0.75rem; text-transform: uppercase; letter-spacing: 0.05em; color: #475569; border-bottom: 2px solid #e2e8f0; }" + EndOfLine + _
		    "td { padding: 0.5rem 0.75rem; border-bottom: 1px solid #f1f5f9; font-size: 0.875rem; }" + EndOfLine + _
		    "tr:hover td { background: #f8fafc; }" + EndOfLine + _
		    ".col-name { font-weight: 500; color: #1e293b; }" + EndOfLine + _
		    ".col-type { font-family: 'SF Mono', 'Monaco', monospace; color: #7c3aed; font-size: 0.8rem; }" + EndOfLine + _
		    ".col-default { font-family: monospace; color: #64748b; font-size: 0.8rem; }" + EndOfLine + _
		    ".badge { display: inline-block; padding: 0.1rem 0.4rem; border-radius: 4px; font-size: 0.7rem; font-weight: 600; text-transform: uppercase; letter-spacing: 0.05em; margin-left: 0.4rem; }" + EndOfLine + _
		    ".badge.pk { background: #dbeafe; color: #1d4ed8; }" + EndOfLine + _
		    ".info-table th { width: 120px; background: transparent; text-transform: none; letter-spacing: 0; color: #64748b; font-weight: 500; } " + EndOfLine + _
		    ".info-table td { color: #1e293b; } " + EndOfLine + _
		    "@media (max-width: 640px) { .sidebar { display: none; } main { margin-left: 0; } }"
		End Function
	#tag EndMethod


	#tag Property, Flags = &h21
		Private mDB As DBManager
	#tag EndProperty

	#tag Property, Flags = &h21
		Private mProgress As Integer
	#tag EndProperty


End Class
#tag EndClass
