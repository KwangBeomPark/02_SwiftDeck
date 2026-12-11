; Write only sibling temporary files; commit with an atomic Windows rename.
#Include lib\IniText.ahk

SettingsTempPath(path, tag := "pending") {
    loop 20 {
        candidate := path "." tag "." DllCall("GetCurrentProcessId") "." A_TickCount "." Random(100000, 999999)
        if !FileExist(candidate)
            return candidate
    }
    throw Error("Cannot reserve a temporary settings path.")
}

; createOnly is for content built without the target: a file that appeared
; meanwhile (a sync client restoring it) is then a conflict, not overwritten.
; requireTarget is for a save checked against the file it read: a target gone
; by the swap fails the replace instead of being created again.
SettingsReadRawBytes(path) {
    loop 6 {
        try {
            file := FileOpen(path, "r -w")
            try {
                size := file.Length
                file.Pos := 0
                raw := Buffer(size)
                got := size ? file.RawRead(raw, size) : 0
            } finally {
                file.Close()
            }
            if (got == size)
                return raw
        }
        Sleep(50)
    }
    throw OSError()
}

SettingsDecodeWinIniBytes(raw) {
    if (raw.Size >= 2 && NumGet(raw, 0, "UShort") == 0xFEFF)
        return StrGet(raw.Ptr + 2, (raw.Size - 2) // 2, "UTF-16")
    return raw.Size ? StrGet(raw, raw.Size, "CP0") : ""
}

SettingsBuffersEqual(a, b) {
    if !(a is Buffer && b is Buffer)
        return false
    if (a.Size != b.Size)
        return false
    if (a.Size == 0)
        return true
    return DllCall("msvcrt\memcmp", "ptr", a.Ptr, "ptr", b.Ptr, "uptr", a.Size, "cdecl int") == 0
}

class SettingsOverwroteConcurrentError extends Error {
}

SettingsHasNulByte(raw) {
    if !(raw is Buffer) || raw.Size == 0
        return false
    return DllCall("msvcrt\memchr", "ptr", raw.Ptr, "int", 0, "uptr", raw.Size, "cdecl ptr") != 0
}

SettingsWriteRawBuffer(path, buf) {
    file := FileOpen(path, "w")
    if !file
        throw Error("Cannot write temporary settings file: " . path)
    try {
        if (buf.Size > 0)
            file.RawWrite(buf, buf.Size)
    } finally {
        file.Close()
    }
}

SettingsWriteUtf16FileRaw(path, text) {
    charLen := StrLen(text)
    byteCount := charLen * 2
    buf := Buffer(2 + byteCount + 2, 0)
    NumPut("UShort", 0xFEFF, buf, 0)
    if (byteCount > 0)
        StrPut(text, buf.Ptr + 2, charLen + 1, "UTF-16")
    file := FileOpen(path, "w")
    if !file
        throw Error("Cannot write UTF-16 temporary settings file: " . path)
    try {
        file.RawWrite(buf, 2 + byteCount)
    } finally {
        file.Close()
    }
}

SettingsFlushFile(filePath) {
    stream := FileOpen(filePath, "rw")
    if !stream
        throw Error("Cannot reopen temporary settings for flushing.")
    try {
        if !DllCall("FlushFileBuffers", "ptr", stream.Handle)
            throw OSError()
    } finally {
        stream.Close()
    }
}

SettingsCommitTemp(tempPath, targetPath, createOnly := false, requireTarget := false, backupPath := "", expectedPrevBytes := "", alreadyFlushed := false, writtenResult := "") {
    if !alreadyFlushed
        SettingsFlushFile(tempPath)
    if (!createOnly && (requireTarget || FileExist(targetPath))) {
        ; Keep the existing ACL; no direct-write fallback on failure. The old
        ; file is parked under a backup name until the swap is done, since a
        ; swap Windows cannot finish may otherwise leave no file at all. The
        ; tag is shorter than "pending" so the backup path is never the longer one.
        if (backupPath == "")
            backupPath := SettingsTempPath(targetPath, "prev")
        if !DllCall("ReplaceFileW", "str", targetPath, "str", tempPath, "str", backupPath, "uint", 0, "ptr", 0, "ptr", 0)
            SettingsRecoverReplaced(targetPath, backupPath, OSError())
        if (expectedPrevBytes is Buffer && FileExist(backupPath)) {
            readOk := true
            matches := false
            try {
                actualPrev := SettingsReadRawBytes(backupPath)
                matches := SettingsBuffersEqual(actualPrev, expectedPrevBytes)
            } catch {
                readOk := false
            }
            if !readOk {
                warn := SettingsOverwroteConcurrentError("The settings were saved, but the previous copy could not be verified and was preserved at:`n" . backupPath)
                warn.Written := true
                warn.Result := writtenResult
                warn.KeptBackup := backupPath
                warn.VerifyUnreadable := true
                warn.IsConcurrentOverwrite := false
                throw warn
            }
            if !matches {
                conflict := SettingsOverwroteConcurrentError("The settings were saved, but the file had just been changed outside this window.`n`nThe overwritten copy was kept as:`n" . backupPath)
                conflict.Written := true
                conflict.Result := writtenResult
                conflict.KeptBackup := backupPath
                conflict.VerifyUnreadable := false
                conflict.IsConcurrentOverwrite := true
                throw conflict
            }
        }
        ; A scanner may hold the fresh backup for a moment.
        loop 3 {
            if !FileExist(backupPath)
                break
            try FileDelete(backupPath)
            catch
                Sleep(50 * A_Index)
        }
    } else {
        ; A concurrently created destination wins rather than being overwritten.
        if !DllCall("MoveFileExW", "str", tempPath, "str", targetPath, "uint", 8)
            throw OSError()
    }
}

; After a failed swap. With ERROR_UNABLE_TO_MOVE_REPLACEMENT_2 (1177) the old
; file has left its path and survives only as the backup, even when a dropped
; network share cannot show it. It is moved back; if that fails, it is kept,
; and the error says where and carries KeptBackup so it is not retried over.
; Always throws.
SettingsRecoverReplaced(targetPath, backupPath, cause) {
    parked := (cause is OSError && cause.Number == 1177) || FileExist(backupPath)
    if !parked
        throw cause
    if !FileExist(targetPath) && DllCall("MoveFileExW", "str", backupPath, "str", targetPath, "uint", 8)
        throw cause
    kept := Error(cause.Message . "`n`nThe previous settings file was kept as:`n" . backupPath)
    kept.KeptBackup := backupPath
    throw kept
}

; verifyBase, when given, is called as verifyBase(path, existed) and throws to
; refuse the save when the file is no longer the one the caller read: on the
; copy, before anything is changed, and on the target itself right before the
; swap, which leaves only the swap for a change made elsewhere to slip in.
; describe, when given, is called as describe(copyPath) on the finished copy
; just before the swap, and what it returns is returned: the caller learns what
; it wrote without reading the shared file again, where a change landing after
; the swap would pass for its own.
SettingsWriteIniValues(path, changes, verifyBase := "", describe := "") {
    SplitPath(path, , &directory)
    if !DirExist(directory)
        DirCreate(directory)
    temp := SettingsTempPath(path)
    existed := FileExist(path) != ""
    baseRaw := ""
    result := ""
    try {
        if existed {
            baseRaw := SettingsReadRawBytes(path)
            if (baseRaw.Size >= 2 && NumGet(baseRaw, 0, "UShort") == 0xFEFF) {
                SettingsWriteRawBuffer(temp, baseRaw)
            } else {
                if SettingsHasNulByte(baseRaw)
                    throw Error("The settings file contains binary NUL bytes and cannot be converted safely.")
                SettingsWriteUtf16FileRaw(temp, SettingsDecodeWinIniBytes(baseRaw))
            }
        } else {
            SettingsWriteUtf16FileRaw(temp, "")
        }
        if IsObject(verifyBase)
            verifyBase(temp, existed)

        expectedSections := Map()
        expectedSections.CaseSense := "Off"
        hasClearedExcept := false
        clearedExcept := []

        for change in changes {
            if change.HasOwnProp("ClearSectionsExcept") {
                hasClearedExcept := true
                clearedExcept := change.ClearSectionsExcept
                for secName, _ in expectedSections.Clone() {
                    if !SettingsListHas(clearedExcept, secName)
                        expectedSections[secName] := { Deleted: true, SectionText: "", Keys: SettingsNewKeyMap() }
                }
                ; Listed from the private copy, which no other program holds: a
                ; failed read of the shared file would look like no sections.
                ; IniRead returns "" for a file without sections and throws only
                ; when it cannot read, which then refuses the save.
                existing := IniRead(temp)
                loop parse, existing, "`n", "`r" {
                    if (A_LoopField != "" && !SettingsListHas(clearedExcept, A_LoopField)) {
                        IniDelete(temp, A_LoopField)
                        if !expectedSections.Has(A_LoopField)
                            expectedSections[A_LoopField] := { Deleted: true, SectionText: "", Keys: SettingsNewKeyMap() }
                    }
                }
            } else if change.HasOwnProp("SectionText") {
                if change.SectionText != "" {
                    IniWrite(change.SectionText, temp, change.Section)
                    expectedSections[change.Section] := { Deleted: false, SectionText: change.SectionText, Keys: SettingsNewKeyMap() }
                } else {
                    loop 20 {
                        IniDelete(temp, change.Section)
                        if !SettingsListHas(StrSplit(IniRead(temp), "`n", "`r"), change.Section)
                            break
                    }
                    expectedSections[change.Section] := { Deleted: true, SectionText: "", Keys: SettingsNewKeyMap() }
                }
            } else {
                valText := String(change.Value)
                IniWrite(valText, temp, change.Section, change.Key)
                if !(IniRead(temp, change.Section, change.Key, Chr(0x1F)) == valText)
                    throw Error("Temporary settings validation failed: " change.Key)
                if !expectedSections.Has(change.Section)
                    expectedSections[change.Section] := { Deleted: false, SectionText: "", Keys: SettingsNewKeyMap() }
                spec := expectedSections[change.Section]
                spec.Deleted := false
                spec.Keys[change.Key] := valText
            }
        }

        parsedTemp := IniParseText(SettingsDecodeWinIniBytes(SettingsReadRawBytes(temp)))
        if hasClearedExcept {
            for actualSec in parsedTemp.Names {
                if (!SettingsListHas(clearedExcept, actualSec)
                    && (!expectedSections.Has(actualSec) || expectedSections[actualSec].Deleted))
                    throw Error("Temporary settings validation failed: unexpected section " . actualSec)
            }
        }
        for section, spec in expectedSections {
            if spec.Deleted {
                if (IniTextReadSection(parsedTemp, section, Chr(0x1F)) !== Chr(0x1F))
                    throw Error("Temporary settings validation failed for section: " . section)
            } else {
                if (spec.SectionText != "" && spec.Keys.Count == 0) {
                    expectedParsed := IniParseText("[" . section . "]`n" . spec.SectionText)
                    expectedBody := IniTextReadSection(expectedParsed, section, Chr(0x1F))
                    actualBody := IniTextReadSection(parsedTemp, section, Chr(0x1F))
                    if (actualBody !== expectedBody)
                        throw Error("Temporary settings validation failed for section: " . section)
                }
                for key, expectedVal in spec.Keys {
                    if (IniTextReadValue(parsedTemp, section, key, Chr(0x1F)) !== expectedVal)
                        throw Error("Temporary settings validation failed for section: " . section)
                }
            }
        }

        if IsObject(describe)
            result := describe(temp)
        SettingsFlushFile(temp)
        backupPath := (existed || IsObject(verifyBase)) ? SettingsTempPath(path, "prev") : ""
        if IsObject(verifyBase)
            verifyBase(path, FileExist(path) != "")
        SettingsCommitTemp(temp, path, !existed, IsObject(verifyBase) && existed, backupPath, (IsObject(verifyBase) && existed) ? baseRaw : "", true, result)
    } finally {
        if FileExist(temp)
            try FileDelete(temp)
    }
    return result
}

SettingsNewKeyMap() {
    m := Map()
    m.CaseSense := "Off"
    return m
}

; Section names compare without case, as Windows INI files do.
SettingsListHas(list, value) {
    for item in list {
        if (item = value)
            return true
    }
    return false
}

SettingsWriteText(path, content, encoding := "UTF-16", createOnly := false) {
    SplitPath(path, , &directory)
    if !DirExist(directory)
        DirCreate(directory)
    temp := SettingsTempPath(path)
    try {
        FileAppend(content, temp, encoding)
        if !(FileRead(temp, encoding) == content)
            throw Error("Temporary settings content could not be verified.")
        SettingsCommitTemp(temp, path, createOnly)
    } finally {
        if FileExist(temp)
            try FileDelete(temp)
    }
}
