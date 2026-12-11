#Requires AutoHotkey v2.0

; Config name -> the file's parsed text, set only while ConfigReadStrict runs.
global g_configSnapshots := Map()

; A settings file that could not be read: missing, or held by another program.
; Raised only by ConfigReadStrict, whose callers must then keep what they have
; instead of treating the file as empty.
class ConfigReadError extends Error {
}

; The text of a settings file, or ConfigReadError. Sync, backup and antivirus
; tools can hold a file for a moment, and the atomic save replaces it, so a
; failed read is retried briefly before it counts.
;
; Decoded as the Windows profile functions decode it, so the parser sees what
; IniRead and the saving IniWrite see: UTF-16 after its BOM, anything else as
; the system ANSI code page. That includes a UTF-8 BOM, whose bytes then hide
; the first header from Windows; reading that section here anyway would show
; content the next save does not update. (FileRead would honour the UTF-8 BOM.)
ConfigReadFileText(path) {
    loop 6 {
        try {
            ; Opened denying writes, and read to the length the handle reports:
            ; a program rewriting the file in place (an editor saving, a sync
            ; tool) makes the open fail and be retried, rather than handing
            ; back half a file that would pass for the whole list.
            file := FileOpen(path, "r -w")
            try {
                size := file.Length
                ; FileOpen skips a BOM it recognises; the bytes are decoded
                ; below, from the start.
                file.Pos := 0
                raw := Buffer(size)
                got := size ? file.RawRead(raw, size) : 0
            } finally {
                file.Close()
            }
            if (got == size) {
                if (size >= 2 && NumGet(raw, 0, "UShort") == 0xFEFF)
                    return StrGet(raw.Ptr + 2, (size - 2) // 2, "UTF-16")
                return size ? StrGet(raw, size, "CP0") : ""
            }
        }
        Sleep(50)
    }
    SplitPath(path, &fileName)
    reason := FileExist(path) ? "it is in use by another program" : "it was not found"
    throw ConfigReadError("The settings file " . fileName . " could not be read: " . reason . ".")
}

; Runs reader() — any of the readers below — against a single read of the
; file's text instead of separate Windows reads, so a file that cannot be read
; raises ConfigReadError rather than reading as empty, and a section too large
; for Windows is read whole. Use it wherever the result is saved back or
; replaces what is running. configNames is a name or an array of names.
ConfigReadStrict(configNames, reader) {
    if !(configNames is Array)
        configNames := [configNames]
    parsedByPath := Map()
    parsedByName := Map()
    for configName in configNames {
        path := GetConfigPath(configName)
        if !parsedByPath.Has(path)
            parsedByPath[path] := IniParseText(ConfigReadFileText(path))
        parsedByName[configName] := parsedByPath[path]
    }
    return ConfigReadParsed(parsedByName, reader)
}

; Runs reader() with the readers below serving parsedByName (config name ->
; IniParseText result) instead of the files.
ConfigReadParsed(parsedByName, reader) {
    global g_configSnapshots
    ; Under Critical, so a hotkey firing meanwhile cannot read the snapshot in
    ; place of the file, or replace it under this reader.
    wasCritical := A_IsCritical
    Critical("On")
    previous := Map()
    for configName, parsed in parsedByName {
        if g_configSnapshots.Has(configName)
            previous[configName] := g_configSnapshots[configName]
        g_configSnapshots[configName] := parsed
    }
    try {
        return reader()
    } finally {
        for configName in parsedByName {
            if previous.Has(configName)
                g_configSnapshots[configName] := previous[configName]
            else
                g_configSnapshots.Delete(configName)
        }
        Critical(wasCritical ? wasCritical : "Off")
    }
}

; A list save refused because its file changed, or disappeared, after the
; settings tab read it: saving would have put the older list over the change.
class ConfigChangedError extends Error {
}

ConfigResolveFileKey(scopeName) {
    if (scopeName == "SlotNames" || scopeName == "PromptsWithSlotNames")
        return "Prompts"
    return scopeName
}

; The sections a list save rewrites, as parsed reads them. A settings tab
; keeps this from its last read and the save compares it with the file, so
; sections the save does not touch (slot names, the manual language, Meta)
; can change meanwhile without the save being refused.
ConfigListFingerprint(parsed, configName) {
    ; Never empty, since "" means "no check" to the writers: a hotstring file
    ; holding only [Meta] has no other section to show.
    text := configName . "`n"
    names := []
    switch configName {
        case "Prompts":
            loop 10
                names.Push("Numpad" . (A_Index - 1))
            ; Decides how the slots read, and the save writes it.
            text .= "PromptEncoding=" . IniTextReadValue(parsed, "Meta", "PromptEncoding", Chr(0x1F)) . "`n"
        case "PromptsWithSlotNames":
            loop 10
                names.Push("Numpad" . (A_Index - 1))
            names.Push("SlotNames")
            text .= "PromptEncoding=" . IniTextReadValue(parsed, "Meta", "PromptEncoding", Chr(0x1F)) . "`n"
        case "SlotNames":
            names.Push("SlotNames")
        case "Folders":
            names.Push("FolderMenu")
        case "KeyRemaps":
            names.Push("Remaps")
        case "Hotstrings":
            ; Decides which reader applies, and the save writes it.
            text .= "SchemaVersion=" . IniTextReadValue(parsed, "Meta", "SchemaVersion", Chr(0x1F)) . "`n"
            ; The hotstring save replaces every section but Meta.
            seen := Map()
            seen.CaseSense := "Off"
            for name in parsed.Names {
                if (name != "Meta" && !seen.Has(name)) {
                    seen[name] := true
                    names.Push(name)
                }
            }
        default:
            throw ValueError("No list fingerprint for the settings file " . configName)
    }
    for name in names
        text .= "[" . name . "]`n" . IniTextReadSection(parsed, name, Chr(0x1F)) . "`n"
    return text
}

; A strict read for a settings tab: { Data: reader(), Fingerprint, Parsed }, all
; from one read of the file.
ConfigReadForSave(configName, reader) {
    fileKey := ConfigResolveFileKey(configName)
    parsed := IniParseText(ConfigReadFileText(GetConfigPath(fileKey)))
    data := ConfigReadParsed(Map(fileKey, parsed), reader)
    return { Data: data, Fingerprint: ConfigListFingerprint(parsed, configName), Parsed: parsed }
}

; What a list writer hands SettingsWriteIniValues when the caller passed the
; fingerprint of its last read: the copy about to be changed must still hold
; that list, or the save is refused with ConfigChangedError.
; The first call checks the copy against the list; the second, on the file
; itself right before the swap, wants the whole file unchanged since the copy:
; the swap would also undo a change to a section this list does not cover.
ConfigCheckUnchanged(configName, expectedFingerprint) {
    calls := 0
    copiedText := ""
    Check(path, existed) {
        calls += 1
        if !existed
            throw ConfigChangedError("The settings file was removed after this list was read.")
        text := ConfigReadFileText(path)
        if (calls == 1) {
            if (ConfigListFingerprint(IniParseText(text), configName) !== expectedFingerprint)
                throw ConfigChangedError("The settings file was changed outside this window after this list was read.")
            copiedText := text
        } else if (text !== copiedText) {
            throw ConfigChangedError("The settings file was changed outside this window while it was being saved.")
        }
    }
    return Check
}

; What a list writer hands SettingsWriteIniValues as describe: { Fingerprint,
; Parsed } of the finished copy, read just before it becomes the file.
ConfigDescribeWritten(configName) {
    Describe(copyPath) {
        parsed := IniParseText(ConfigReadFileText(copyPath))
        return { Fingerprint: ConfigListFingerprint(parsed, configName), Parsed: parsed }
    }
    return Describe
}

; The base check for a writer, or none when no fingerprint was passed.
ConfigSaveCheck(configName, expectedFingerprint) {
    return (expectedFingerprint != "") ? ConfigCheckUnchanged(configName, expectedFingerprint) : ""
}

; Shown when a settings tab's save was refused by ConfigCheckUnchanged and the
; tab has read the file again.
ConfigReportChangedOutside() {
    MsgBox("⚠️ The settings file was changed outside this window after it was loaded (for example in a "
        . "text editor or by a sync program), so this change was not saved.`n`nThe list now shows the "
        . "file as it is. Please make the change again.", "Settings Changed", 262192)
}

; A deep copy of what the readers return (Maps, Arrays and plain objects), so a
; settings tab can keep its last list that was read intact.
ConfigCloneData(value) {
    if (value is Map) {
        copy := Map()
        copy.CaseSense := value.CaseSense
        for key, item in value
            copy[key] := ConfigCloneData(item)
        return copy
    }
    if (value is Array) {
        copy := []
        for item in value
            copy.Push(ConfigCloneData(item))
        return copy
    }
    if (IsObject(value) && Type(value) == "Object") {
        copy := {}
        for name, item in value.OwnProps()
            copy.%name% := ConfigCloneData(item)
        return copy
    }
    return value
}

; Shown when a settings tab refuses to save because its file could not be read
; when the tab last loaded it: what it shows may not be what is on disk, and
; saving it would replace the file with it.
ConfigReportReadBlocked(detail := "") {
    MsgBox("⚠️ This list could not be read from its settings file, so the change was not saved."
        . (detail != "" ? "`n`n" . detail : "")
        . "`n`nClose the settings window and open it again. If this keeps happening, another "
        . "program (sync, backup or antivirus) may be holding the file.", "Settings Not Read", 262192)
}

; =============================================================================
; SECTION: Central Config Gateway
; =============================================================================
GetConfigPath(configName) {
    return ConfigGetManagedFile(configName).Path
}

ConfigExists(configName) {
    return FileExist(GetConfigPath(configName))
}

ConfigReadValue(configName, section, key, defaultValue := "") {
    global g_configSnapshots
    if g_configSnapshots.Has(configName)
        return IniTextReadValue(g_configSnapshots[configName], section, key, defaultValue)
    try {
        return IniRead(GetConfigPath(configName), section, key, defaultValue)
    } catch {
        return defaultValue
    }
}

ConfigWriteValue(configName, section, key, value) {
    SettingsWriteIniValues(GetConfigPath(configName), [{Section: section, Key: key, Value: value}])
}

ConfigReadSection(configName, section, defaultValue := "") {
    global g_configSnapshots
    if g_configSnapshots.Has(configName)
        return IniTextReadSection(g_configSnapshots[configName], section, defaultValue)
    try {
        return IniRead(GetConfigPath(configName), section, , defaultValue)
    } catch {
        return defaultValue
    }
}

ConfigWriteSection(configName, section, content) {
    SettingsWriteIniValues(GetConfigPath(configName), [{Section: section, SectionText: content}])
}

ConfigReadSections(configName) {
    global g_configSnapshots
    if g_configSnapshots.Has(configName)
        return IniTextReadSectionNames(g_configSnapshots[configName])
    try {
        return IniRead(GetConfigPath(configName))
    } catch {
        return ""
    }
}

; IniRead hands back whatever text is stored and Integer() throws on anything
; non-numeric, including an existing-but-empty key. Unguarded, one hand-edited or
; half-written value would take down every ConfigReadAppSettings() caller — which
; includes the F1 handler, the prompt menu, and the settings window itself.
ConfigReadNumber(configName, section, key, defaultValue) {
    raw := ConfigReadValue(configName, section, key, defaultValue)
    try {
        return Integer(raw)
    } catch {
        return Integer(defaultValue)
    }
}

ConfigReadIntegerValue(configName, section, key, defaultValue := 0) {
    val := ConfigReadValue(configName, section, key, defaultValue)
    try {
        return Integer(val)
    } catch {
        return defaultValue
    }
}

; Whether a settings file holds anything beyond its bookkeeping section. Used to
; tell "this file is empty" apart from "this file has content nothing could
; read", which are the same to a reader but opposite when deciding to overwrite.
ConfigHasContentSections(configName) {
    sections := ConfigReadSections(configName)
    if (sections == "")
        return false
    loop parse, sections, "`n", "`r" {
        name := Trim(A_LoopField)
        if (name != "" && name != "Meta")
            return true
    }
    return false
}

ConfigCountPairs(configName, section) {
    count := 0
    content := ConfigReadSection(configName, section, "")
    loop parse, content, "`n", "`r" {
        if (ParseIniKeyValuePairs(A_LoopField).Key != "")
            count++
    }
    return count
}
