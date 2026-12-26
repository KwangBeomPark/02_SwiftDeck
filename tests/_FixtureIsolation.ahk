; Keep fixtures on request without recursively deleting audit evidence.
; A virus scanner may hold a file that was just written. That says nothing about
; the code under test, so removal is retried and then only reported. A test that
; needs the folder gone before it goes on must check the returned value.
TestFinishDirectory(path) {
    path := RTrim(path, "\")
    for argument in A_Args {
        if argument = "--keep-fixtures" {
            DirMove(path, path ".retained." DllCall("GetCurrentProcessId") "." A_TickCount "." Random(100000, 999999), false)
            return true
        }
    }
    loop 5 {
        try {
            DirDelete(path, true)
            return true
        }
        if !DirExist(path)
            return true
        Sleep(200)
    }
    FileAppend("note  could not remove " path "`n", "*")
    return false
}
