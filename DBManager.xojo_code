#tag Class
Protected Class DBManager
	#tag Method, Flags = &h0
		Function Open(path As String) As Boolean
		  Close

		  mDB = New SQLiteDatabase
		  mDB.DatabaseFile = New FolderItem(path, FolderItem.PathModes.Native)

		  Try
		    If mDB.Connect Then
		      mFilePath = path
		      mIsOpen = True
		      Return True
		    End If
		  Catch e As DatabaseException
		    mLastError = e.Message
		    mIsOpen = False
		    mDB = Nil
		  End Try

		  Return False
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0
		Sub Close()
		  If mDB <> Nil Then
		    Try
		      mDB.Close
		    Catch e As DatabaseException
		    End Try
		    mDB = Nil
		  End If
		  mIsOpen = False
		  mFilePath = ""
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0
		Function IsOpen() As Boolean
		  Return mIsOpen And mDB <> Nil
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0
		Function LastError() As String
		  Return mLastError
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0
		Function ListTables() As String()
		  Var result() As String
		  If Not IsOpen Then Return result

		  Try
		    Var rs As RowSet = mDB.SelectSQL("SELECT name FROM sqlite_master WHERE type='table' ORDER BY name")
		    While Not rs.AfterLastRow
		      result.Add(rs.Column("name").StringValue)
		      rs.MoveToNextRow
		    Wend
		    rs.Close
		  Catch e As DatabaseException
		    mLastError = e.Message
		  End Try

		  Return result
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0
		Function TableRowCount(tableName As String) As Integer
		  If Not IsOpen Then Return 0

		  Try
		    Var rs As RowSet = mDB.SelectSQL("SELECT COUNT(*) AS n FROM """ + tableName.ReplaceAll("""", """""") + """")
		    If Not rs.AfterLastRow Then
		      Var n As Integer = rs.Column("n").IntegerValue
		      rs.Close
		      Return n
		    End If
		    rs.Close
		  Catch e As DatabaseException
		    mLastError = e.Message
		  End Try

		  Return 0
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0
		Function TableColumnCount(tableName As String) As Integer
		  If Not IsOpen Then Return 0

		  Try
		    Var rs As RowSet = mDB.SelectSQL("PRAGMA table_info(""" + tableName.ReplaceAll("""", """""") + """)")
		    Var count As Integer = 0
		    While Not rs.AfterLastRow
		      count = count + 1
		      rs.MoveToNextRow
		    Wend
		    rs.Close
		    Return count
		  Catch e As DatabaseException
		    mLastError = e.Message
		  End Try

		  Return 0
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0
		Function TableColumnInfo(tableName As String) As RowSet
		  // Returns RowSet with columns: cid, name, type, notnull, dflt_value, pk
		  If Not IsOpen Then Return Nil

		  Try
		    Return mDB.SelectSQL("PRAGMA table_info(""" + tableName.ReplaceAll("""", """""") + """)")
		  Catch e As DatabaseException
		    mLastError = e.Message
		  End Try

		  Return Nil
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0
		Function QueryPage(tableName As String, offset As Integer, limit As Integer) As RowSet
		  If Not IsOpen Then Return Nil

		  Try
		    Var safeTable As String = """" + tableName.ReplaceAll("""", """""") + """"
		    Return mDB.SelectSQL("SELECT * FROM " + safeTable + " LIMIT " + Str(limit) + " OFFSET " + Str(offset))
		  Catch e As DatabaseException
		    mLastError = e.Message
		  End Try

		  Return Nil
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0
		Function DatabaseFilePath() As String
		  Return mFilePath
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0
		Function DatabaseFileName() As String
		  If mFilePath = "" Then Return ""
		  Var fi As New FolderItem(mFilePath, FolderItem.PathModes.Native)
		  Return fi.Name
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0
		Function DatabaseFileSize() As String
		  If mFilePath = "" Then Return "?"
		  Var fi As New FolderItem(mFilePath, FolderItem.PathModes.Native)
		  If fi = Nil Or Not fi.Exists Then Return "?"
		  Return FormatSize(fi.Length)
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0
		Function DatabaseEncoding() As String
		  If Not IsOpen Then Return "?"

		  Try
		    Var rs As RowSet = mDB.SelectSQL("PRAGMA encoding")
		    If Not rs.AfterLastRow Then
		      Var enc As String = rs.ColumnAt(0).StringValue
		      rs.Close
		      Return enc
		    End If
		    rs.Close
		  Catch e As DatabaseException
		  End Try

		  Return "UTF-8"
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0
		Function DatabasePageCount() As Integer
		  If Not IsOpen Then Return 0

		  Try
		    Var rs As RowSet = mDB.SelectSQL("PRAGMA page_count")
		    If Not rs.AfterLastRow Then
		      Var n As Integer = rs.ColumnAt(0).IntegerValue
		      rs.Close
		      Return n
		    End If
		    rs.Close
		  Catch e As DatabaseException
		  End Try

		  Return 0
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0
		Function DatabasePageSize() As Integer
		  If Not IsOpen Then Return 0

		  Try
		    Var rs As RowSet = mDB.SelectSQL("PRAGMA page_size")
		    If Not rs.AfterLastRow Then
		      Var n As Integer = rs.ColumnAt(0).IntegerValue
		      rs.Close
		      Return n
		    End If
		    rs.Close
		  Catch e As DatabaseException
		  End Try

		  Return 0
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0
		Function DatabaseTableCount() As Integer
		  Return ListTables.Count
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0
		Function EstimatedTableSizeBytes(tableName As String) As Integer
		  // Estimate: row_count * avg_row_size from a sample
		  If Not IsOpen Then Return 0

		  Var rowCount As Integer = TableRowCount(tableName)
		  If rowCount = 0 Then Return 0

		  // Sample first 10 rows to estimate avg row size
		  Try
		    Var safeTable As String = """" + tableName.ReplaceAll("""", """""") + """"
		    Var rs As RowSet = mDB.SelectSQL("SELECT * FROM " + safeTable + " LIMIT 10")
		    Var totalBytes As Integer = 0
		    Var sampleCount As Integer = 0
		    While Not rs.AfterLastRow
		      Var rowBytes As Integer = 0
		      Var ci As Integer = 0
		      While ci < rs.ColumnCount
		        rowBytes = rowBytes + rs.ColumnAt(ci).StringValue.Length
		        ci = ci + 1
		      Wend
		      totalBytes = totalBytes + rowBytes
		      sampleCount = sampleCount + 1
		      rs.MoveToNextRow
		    Wend
		    rs.Close

		    If sampleCount > 0 Then
		      Var avgRow As Integer = totalBytes / sampleCount
		      Return avgRow * rowCount
		    End If
		  Catch e As DatabaseException
		    mLastError = e.Message
		  End Try

		  Return 0
		End Function
	#tag EndMethod

	#tag Method, Flags = &h21
		Private Function FormatSize(bytes As Integer) As String
		  If bytes < 1024 Then Return Str(bytes) + " B"
		  If bytes < 1024 * 1024 Then Return Format(bytes / 1024, "0.00") + " KB"
		  Return Format(bytes / (1024 * 1024), "0.00") + " MB"
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0
		Function FormatTableSize(tableName As String) As String
		  Return FormatSize(EstimatedTableSizeBytes(tableName))
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0
		Function TableIndexCount(tableName As String) As Integer
		  If Not IsOpen Then Return 0

		  Try
		    Var rs As RowSet = mDB.SelectSQL("PRAGMA index_list(""" + tableName.ReplaceAll("""", """""") + """)")
		    Var count As Integer = 0
		    While Not rs.AfterLastRow
		      count = count + 1
		      rs.MoveToNextRow
		    Wend
		    rs.Close
		    Return count
		  Catch e As DatabaseException
		  End Try

		  Return 0
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0
		Function TablePKName(tableName As String) As String
		  // Returns the primary key column name, or empty if none / composite
		  If Not IsOpen Then Return ""

		  Try
		    Var rs As RowSet = mDB.SelectSQL("PRAGMA table_info(""" + tableName.ReplaceAll("""", """""") + """)")
		    Var pkName As String = ""
		    While Not rs.AfterLastRow
		      If rs.Column("pk").IntegerValue = 1 Then
		        If pkName = "" Then
		          pkName = rs.Column("name").StringValue
		        Else
		          // Composite PK
		          rs.Close
		          Return "(composite)"
		        End If
		      End If
		      rs.MoveToNextRow
		    Wend
		    rs.Close
		    Return pkName
		  Catch e As DatabaseException
		  End Try

		  Return ""
		End Function
	#tag EndMethod


	#tag Property, Flags = &h21
		Private mDB As SQLiteDatabase
	#tag EndProperty

	#tag Property, Flags = &h21
		Private mFilePath As String
	#tag EndProperty

	#tag Property, Flags = &h21
		Private mIsOpen As Boolean
	#tag EndProperty

	#tag Property, Flags = &h21
		Private mLastError As String
	#tag EndProperty


End Class
#tag EndClass
