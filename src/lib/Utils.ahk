#Requires AutoHotkey v2.0
; =================================================================================
; --- Utility Functions ---
; =================================================================================

GetFileName(path) {
    SplitPath path, &name
    return name
}

; Runs one startup step. A failure degrades that single feature instead of
; aborting OnStartup(), which would leave the app resident with no tray icon —
; and therefore no way for the user to quit it.
RunStartupStep(label, action, warnings) {
    try {
        action.Call()
        return true
    } catch Error as err {
        warnings.Push(label . ": " . err.Message)
        return false
    }
}

; AutoHotkey v2 has no built-in join.
StrJoin(items, separator := ", ") {
    result := ""
    for index, item in items
        result .= (index > 1 ? separator : "") . item
    return result
}

; "a, b, c ... +2 more": at most maxShow names, for a one-line warning.
FormatShortList(items, maxShow := 5) {
    shown := []
    loop Min(items.Length, maxShow)
        shown.Push(items[A_Index])
    text := StrJoin(shown)
    if (items.Length > maxShow)
        text .= " ... +" . (items.Length - maxShow) . " more"
    return text
}

; Normalizes arbitrary user or filesystem text into a Win32 menu label.
; Win32 treats "&" as the keyboard-accelerator prefix, so an unescaped folder
; named "R&D" renders as "RD" with the D underlined. Line breaks would also break
; the label, and unbounded text produces an unusable menu.
SafeMenuLabel(text, fallback := "Item", maxLength := 60) {
    label := StrReplace(text, "`r`n", " ")
    label := StrReplace(label, "`r", " ")
    label := StrReplace(label, "`n", " ")
    label := StrReplace(label, "`t", " ")
    label := Trim(label)
    if (label == "")
        label := fallback
    if (StrLen(label) > maxLength) {
        clipped := SubStr(label, 1, maxLength)
        ; Never cut between the halves of a surrogate pair. Emoji occupy two
        ; UTF-16 units and a lone half renders as a replacement box.
        if (clipped != "") {
            lastUnit := Ord(SubStr(clipped, -1))
            if (lastUnit >= 0xD800 && lastUnit <= 0xDBFF)
                clipped := SubStr(clipped, 1, maxLength - 1)
        }
        label := clipped . "..."
    }
    ; Escape last so clipping can never split an escaped "&&" pair.
    return StrReplace(label, "&", "&&")
}

; Win32 menus key items by their text: adding a label that is already present
; replaces that item instead of appending one, so two favorites sharing a
; nickname would silently collapse into a single entry. Callers keep a per-menu
; Map of labels already used and route every label through this first.
NewMenuLabelSet() {
    usedLabels := Map()
    usedLabels.CaseSense := false ; menu item lookup ignores case
    return usedLabels
}

UniqueMenuLabel(label, usedLabels) {
    candidate := label
    suffix := 1
    while usedLabels.Has(candidate) {
        suffix++
        candidate := label . " (" . suffix . ")"
    }
    usedLabels[candidate] := true
    return candidate
}

; Builds a "<program> "<path>"" command line. Run() hands the result to
; CreateProcess/ShellExecute without a shell, so "&", "|", "<" and ">" inside a
; path are ordinary characters and quoting is all that is required.
BuildQuotedCommand(program, path, separator := " ") {
    ; Deliberately no backslash doubling. CommandLineToArgvW would call for it,
    ; but explorer.exe parses its own command line and takes the quotes as-is:
    ; measured on Windows 11, explorer.exe "C:\" opens C:\ while the doubled form
    ; explorer.exe "C:\\" silently opens Documents instead. Settings folder paths
    ; always end in a backslash, so doubling broke them outright.
    return program . separator . '"' . Trim(path) . '"'
}

OpenFolder(folderPath, Args*) {
    if !folderPath {
        MsgBox "Folder path is not specified.", "Error", 262192
        return
    }

    if FileExist(folderPath) && !DirExist(folderPath) {
        ; A file, not a folder: reveal it. "/select," must sit flush against the quote.
        RunSafely(BuildQuotedCommand("explorer.exe /select,", folderPath, ""), "Open Folder")
        return
    }

    if !DirExist(folderPath) {
        MsgBox "The specified folder does not exist.`n`n" folderPath, "Error", 262192
        return
    }

    RunSafely(BuildQuotedCommand("explorer.exe", folderPath), "Open Folder")
}

; Opens a file in Notepad, but only after confirming it is really there — the
; editor would otherwise offer to create a new file under the missing name.
OpenFileInEditor(filePath, title := "Open File") {
    if (Trim(filePath) == "" || !FileExist(filePath)) {
        MsgBox("The file could not be found.`n`n" . filePath, title, 262192)
        return false
    }
    return RunSafely(BuildQuotedCommand("notepad.exe", filePath), title)
}

RunSafely(command, title := "Open Failed") {
    ; No character blocklist here on purpose. Run() goes straight to
    ; CreateProcess/ShellExecute without a shell, so "&", "|", "<" and ">" inside
    ; a quoted path cannot chain commands. Screening for them only broke ordinary
    ; folders such as "Sales & Marketing", which then refused to open at all.
    try {
        Run(command)
        return true
    } catch Error as err {
        MsgBox("❌ Could not open the requested item.`n`n" . command . "`n`nError: " . err.Message, title, 262160)
        return false
    }
}

AddTrailingBackslash(path) {
    if !RegExMatch(path, "[\\/]$")
        path .= "\"
    return path
}

GetLastFolderName(path) {
    trimmedPath := RTrim(path, "\/")
    partList := StrSplit(trimmedPath, "\")

    if (partList.Length) {
        return partList[partList.Length]
    } else {
        return path
    }
}

GetFoldersList(folderPath, attributes := "") {
    folderList := []
    loop files folderPath, attributes {
        if InStr(A_LoopFileAttrib, "H")
            continue
        folderList.Push(A_LoopFileFullPath)
    }
    return folderList
}

ParseKeyString(keyStr) {
    mods := { Ctrl: 0, Shift: 0, Win: 0, Alt: 0 }
    baseKey := keyStr
    loop {
        char := SubStr(baseKey, 1, 1)
        if (char == "^") {
            mods.Ctrl := 1
            baseKey := SubStr(baseKey, 2)
        } else if (char == "+") {
            mods.Shift := 1
            baseKey := SubStr(baseKey, 2)
        } else if (char == "#") {
            mods.Win := 1
            baseKey := SubStr(baseKey, 2)
        } else if (char == "!") {
            mods.Alt := 1
            baseKey := SubStr(baseKey, 2)
        } else {
            break
        }
    }
    return { Mods: mods, Key: baseKey, BaseKey: baseKey }
}

BuildKeyString(ctrl, shift, win, alt, baseKey) {
    prefix := ""
    if (ctrl)
        prefix .= "^"
    if (shift)
        prefix .= "+"
    if (win)
        prefix .= "#"
    if (alt)
        prefix .= "!"
    return prefix . baseKey
}

; Canonicalizes a base key so two spellings of the same physical key compare
; equal. "Esc" and "Escape" (also "Ins"/"Insert", "Return"/"Enter", "vk1B") are
; the same key to Windows but different strings to AutoHotkey, which registers
; them as separate hotkeys bound to the same key — the later one simply wins.
; Comparing raw text would let a conflict check pass on a spelling difference.
NormalizeBaseKey(baseKey) {
    trimmed := Trim(baseKey)
    if (trimmed == "")
        return ""

    ; Identify by virtual key + scan code rather than by name. Measured:
    ; Esc / Escape / vk1B all resolve to vk01B sc0001, while Enter and
    ; NumpadEnter share vk00D but differ in scan code — so the pair together is
    ; what distinguishes physical keys. Names are not reliable on their own:
    ; GetKeyName("Return") is empty in v2 even though v1 accepted it.
    try {
        vk := GetKeyVK(trimmed)
        sc := GetKeySC(trimmed)
        if (vk || sc)
            return Format("vk{:03X}sc{:04X}", vk, sc)
    }
    ; Unrecognized text (including "Return") falls back to its own spelling, so
    ; two identical unknown entries still compare equal.
    return StrLower(trimmed)
}

NormalizeHotkey(hotkeyText) {
    parsed := ParseKeyString(hotkeyText)
    return StrLower(BuildKeyString(
        parsed.Mods.Ctrl,
        parsed.Mods.Shift,
        parsed.Mods.Win,
        parsed.Mods.Alt,
        NormalizeBaseKey(parsed.BaseKey)
    ))
}

GetAddFolderHotkey(mainHotkey) {
    parsed := ParseKeyString(mainHotkey)
    mods := parsed.Mods

    ; Add the first unused modifier so the Explorer action never collides with
    ; the Favorites Menu. The default remains F1 -> Ctrl+F1.
    if (!mods.Ctrl)
        mods.Ctrl := 1
    else if (!mods.Shift)
        mods.Shift := 1
    else if (!mods.Alt)
        mods.Alt := 1
    else if (!mods.Win)
        mods.Win := 1
    else
        ; No unused modifier remains. Keep a predictable, usable fallback
        ; (Ctrl + the same base key); central validation still checks it
        ; against every other registered shortcut.
        return "^" . parsed.BaseKey

    return BuildKeyString(mods.Ctrl, mods.Shift, mods.Win, mods.Alt, parsed.BaseKey)
}

GetPromptMenuHotkey() {
    return "+#Space"
}

; Window classes that count as "a folder is on screen" for the Add Current Folder
; action. Kept as a pure helper so the hotkey criterion stays cheap and testable.
IsExplorerWindowClass(winClass) {
    return RegExMatch(winClass, "^(CabinetWClass|ExploreWClass|Progman|WorkerW)$") ? true : false
}

; The desktop is an Explorer surface but is never listed in Shell.Application.Windows,
; so its path has to be resolved without COM.
IsDesktopWindowClass(winClass) {
    return (winClass == "Progman" || winClass == "WorkerW")
}

; Every shortcut SwiftDeck registers for itself, as { Name, Hotkey } pairs.
; Shared by conflict validation and by the key-remap guard, so both always see
; the same list.
GetAppHotkeyAssignments(mainHotkey, promptModifier, promptUseNumpad, emojiHotkey, exitHotkey, promptMenuHotkey := "") {
    if (promptMenuHotkey == "")
        promptMenuHotkey := GetPromptMenuHotkey()
    assignments := [
        { Name: "Favorites Menu", Hotkey: mainHotkey },
        ; Registered under HotIf (Explorer windows only). A criterion-less key
        ; remap coexists with it rather than replacing it, and removing that
        ; remap cannot switch it off, so it is not reserved against remapping.
        { Name: "Add Current Explorer Folder", Hotkey: GetAddFolderHotkey(mainHotkey), Contextual: true },
        { Name: "Prompt Popup Menu", Hotkey: promptMenuHotkey },
        { Name: "Emoji & Symbols", Hotkey: emojiHotkey },
        { Name: "Exit App", Hotkey: exitHotkey }
    ]

    if (promptModifier != "") {
        loop 10 {
            num := A_Index - 1
            baseKey := promptUseNumpad ? "Numpad" . num : num
            assignments.Push({ Name: "Quick Prompt " . num, Hotkey: promptModifier . baseKey })
        }
    }
    return assignments
}

; Returns the name of the app shortcut a candidate hotkey would collide with, or
; "" when it is free. AutoHotkey keys a criterion-less hotkey by its string, so
; registering a remap over one of these replaces the app's own callback — and
; deleting that remap later calls Hotkey(key, "Off") on the app's shortcut,
; silently killing it with no message.
FindAppHotkeyConflict(candidateHotkey, settings) {
    normalized := NormalizeHotkey(candidateHotkey)
    if (normalized == "")
        return ""

    assignments := GetAppHotkeyAssignments(
        settings.MainHotkey,
        settings.PromptModifier,
        settings.PromptUseNumpad,
        settings.EmojiHotkey,
        settings.ExitHotkey
    )
    for assignment in assignments {
        ; Contextual hotkeys are not exclusive: both registrations survive.
        if (assignment.HasOwnProp("Contextual") && assignment.Contextual)
            continue
        if (NormalizeHotkey(assignment.Hotkey) == normalized)
            return assignment.Name
    }
    return ""
}

ValidateHotkeyAssignments(mainHotkey, promptModifier, promptUseNumpad, emojiHotkey, exitHotkey, promptMenuHotkey := "") {
    assignments := GetAppHotkeyAssignments(
        mainHotkey, promptModifier, promptUseNumpad, emojiHotkey, exitHotkey, promptMenuHotkey)

    seen := Map()
    for assignment in assignments {
        normalized := NormalizeHotkey(assignment.Hotkey)
        if (normalized == "")
            continue
        if (seen.Has(normalized)) {
            return assignment.Name . " conflicts with " . seen[normalized]
                . " (" . FormatHotkeyDisplay(assignment.Hotkey) . ")."
        }
        seen[normalized] := assignment.Name
    }
    return ""
}

FormatHotkeyDisplay(hotkeyLabel) {
    formattedHK := hotkeyLabel
    ; Replace "+" (Shift) first so the "+" introduced by later replacements
    ; (e.g. "Ctrl+") is not mistaken for a Shift modifier.
    formattedHK := StrReplace(formattedHK, "+", "Shift+")
    formattedHK := StrReplace(formattedHK, "^", "Ctrl+")
    formattedHK := StrReplace(formattedHK, "#", "Win+")
    formattedHK := StrReplace(formattedHK, "!", "Alt+")
    return formattedHK
}

; A base key that is itself a modifier symbol cannot survive a round trip:
; BuildKeyString appends it, and ParseKeyString then reads it back as a modifier
; and leaves an empty key — so "Ctrl + the + key" reopens as "Ctrl+Shift+ nothing".
; GetKeyName accepts them (they resolve to "=", "6", "3", "1", "7"), so they have
; to be rejected on their own. "&" is AutoHotkey's custom-combination separator.
IsModifierSymbolKey(baseKey) {
    return (baseKey == "^" || baseKey == "+" || baseKey == "#" || baseKey == "!" || baseKey == "&")
}

; Base keys that take over something the user needs for ordinary work when they
; are bound with no modifier at all: every mouse click, or typing itself.
;
; Binding the favorites menu to a bare LButton swallows every left click in
; Windows — the tray icon, the menu that just opened, and the Save button that
; would undo it all stop responding, and the only way back is Task Manager plus
; a hand edit of the settings file. A bare letter, digit, Space, Enter or Tab
; does the same to the keyboard.
;
; This is deliberately not "require a modifier for everything": F1 is the
; shipped default and is perfectly safe on its own, as are the other function
; keys and Escape.
HotkeyBaseKeyNeedsModifier(baseKey) {
    static blocked := Map(
        "LButton", true, "RButton", true, "MButton", true,
        "XButton1", true, "XButton2", true,
        "WheelUp", true, "WheelDown", true, "WheelLeft", true, "WheelRight", true,
        "Space", true, "Enter", true, "Tab", true, "Backspace", true)

    trimmed := Trim(baseKey)
    if (trimmed == "")
        return false
    if blocked.Has(trimmed)
        return true
    ; A single character is a letter or a digit, i.e. a key used for typing.
    return (StrLen(trimmed) == 1)
}

; The one place that explains the rule, so the editor and the startup fallback
; say the same thing.
GetHotkeyModifierRuleMessage(baseKey) {
    return "'" . baseKey . "' on its own would take over that key everywhere in Windows.`n`n"
        . "A mouse button or a typing key needs at least one of Ctrl, Shift, Win or Alt, "
        . "or clicking and typing would stop working outside SwiftDeck.`n`n"
        . "Function keys such as F1 can be used on their own."
}

; A hotkey shown inside a menu label still comes from the settings file, so it
; needs the same treatment as any other user text: "&" escaped, and clipped so a
; hand-edited value cannot push the label past what Menu.Add accepts. Exceeding
; it throws — and in the tray that happens after A_TrayMenu.Delete(), leaving no
; Exit or Settings item at all.
FormatHotkeyForMenu(hotkeyLabel) {
    return SafeMenuLabel(FormatHotkeyDisplay(hotkeyLabel), "?", 40)
}

ParseIniKeyValuePairs(lineStr) {
    if !lineStr
        return { Key: "", Val: "" }
    idx := InStr(lineStr, "=")
    if (idx > 0) {
        k := Trim(SubStr(lineStr, 1, idx - 1))
        v := Trim(SubStr(lineStr, idx + 1))
        return { Key: k, Val: v }
    }
    return { Key: "", Val: "" }
}

; User text that becomes an INI key must not be readable as INI syntax.
; "=" and line breaks split the entry, and Windows also treats a leading "["
; as a section header and a leading ";" as a comment — measured: a favorite
; named "[Draft] Reply" stored second of four silently loses the two entries
; after it on the next read, permanently once the section is rewritten.
IsPlainIniKeySafe(text) {
    if (InStr(text, "=") || InStr(text, "`r") || InStr(text, "`n"))
        return false
    firstChar := SubStr(Trim(text), 1, 1)
    return (firstChar != "[") && (firstChar != ";")
}

; The single place that explains the rule to the user, so every entry point says
; the same thing.
GetIniKeyRuleMessage() {
    return "The name cannot contain '=' or line breaks, and cannot start with '[' or ';'."
        . "`n`nThose are treated as settings-file syntax and would discard your other entries."
}

FixIniSpecialChars(k, v) {
    if (k == ">" && v == "=≥")
        return { Key: ">=", Val: "≥" }
    if (k == "<" && v == "=≤")
        return { Key: "<=", Val: "≤" }
    if (k == "!" && v == "=≠")
        return { Key: "!=", Val: "≠" }
    return { Key: k, Val: v }
}

; =================================================================================
; --- Translation Helpers ---
; =================================================================================

UriEncode(uri) {
    buf := Buffer(StrPut(uri, "UTF-8"))
    StrPut(uri, buf, "UTF-8")
    res := ""
    loop buf.Size - 1 {
        code := NumGet(buf, A_Index - 1, "UChar")
        if (code >= 0x30 && code <= 0x39) || (code >= 0x41 && code <= 0x5A) || (code >= 0x61 && code <= 0x7A) || InStr("-._~", Chr(code))
            res .= Chr(code)
        else
            res .= Format("%{:02X}", code)
    }
    return res
}

GoogleTranslate(text, targetLang := "ko", shouldCancel := "", timeoutMs := 15000) {
    if (Trim(text) == "")
        return ""
    
    url := "https://translate.googleapis.com/translate_a/single?client=gtx&sl=auto&tl=" . targetLang . "&dt=t"
    body := "q=" . UriEncode(text)
    
    try {
        req := ComObject("WinHttp.WinHttpRequest.5.1")
        ; Async polling keeps the popup responsive so Cancel/Esc work even when
        ; a corporate proxy drops or delays the translation endpoint.
        req.SetTimeouts(5000, 5000, 5000, timeoutMs)
        req.Open("POST", url, true)
        req.SetRequestHeader("Content-Type", "application/x-www-form-urlencoded;charset=utf-8")
        req.Send(body)
        deadline := DllCall("GetTickCount64", "uint64") + timeoutMs
        ready := false
        loop {
            if (IsObject(shouldCancel) && shouldCancel.Call()) {
                try req.Abort()
                return ""
            }
            if req.WaitForResponse(0) {
                ready := true
                break
            }
            if (DllCall("GetTickCount64", "uint64") >= deadline)
                break
            Sleep(25)
        }
        if (!ready && !req.WaitForResponse(0)) {
            try req.Abort()
            return ""
        }
        if (req.Status != 200)
            return ""
        res := req.ResponseText
        
        outText := ""
        
        ; Google JSON format for GTX starts with [[[
        ; "" means "no translation": returning the input text instead would be
        ; indistinguishable from a successful no-op translation.
        if (SubStr(res, 1, 3) != "[[[")
            return ""
            
        pos := 3
        len := StrLen(res)
        
        loop {
            if (SubStr(res, pos, 2) != '["')
                break
                
            textStart := pos + 2
            textEnd := _FindClosingQuote(res, textStart)
            if (!textEnd)
                break
                
            translatedPart := SubStr(res, textStart, textEnd - textStart)
            
            translatedPart := StrReplace(translatedPart, '\"', '"')
            translatedPart := StrReplace(translatedPart, '\\', '\')
            translatedPart := StrReplace(translatedPart, "\n", "`n")
            translatedPart := StrReplace(translatedPart, "\r", "`r")
            translatedPart := StrReplace(translatedPart, "\t", "`t")
            
            outText .= translatedPart
            
            ; State machine to safely skip the rest of this segment array
            bracketCount := 1
            scanPos := textEnd + 1
            
            while (scanPos <= len && bracketCount > 0) {
                ch := SubStr(res, scanPos, 1)
                
                if (ch == '"') {
                    scanPos := _FindClosingQuote(res, scanPos + 1)
                    if (!scanPos)
                        break 2
                    scanPos++
                    continue
                }
                
                if (ch == "[")
                    bracketCount++
                else if (ch == "]")
                    bracketCount--
                
                scanPos++
            }
            
            if (bracketCount > 0)
                break
                
            ; scanPos is at the character after the segment's closing bracket
            if (SubStr(res, scanPos, 2) == ",[") {
                pos := scanPos + 1
            } else {
                break
            }
        }
        
        return outText
    } catch {
        return ""
    }
}

_FindClosingQuote(str, startPos) {
    pos := startPos
    len := StrLen(str)
    while (pos <= len) {
        ch := SubStr(str, pos, 1)
        if (ch == '\') {
            pos += 2  ; skip escaped character
            continue
        }
        if (ch == Chr(34))
            return pos
        pos++
    }
    return 0
}

; =================================================================================
; --- Window / UI Helpers ---
; =================================================================================

; Windows a layout asks for in 96-DPI units grow with display scaling, but the
; work area does not: at 175% on a 1080p panel the settings window would be
; 1164px tall against 996px of usable height. ShowCenteredOnMouse pins an
; oversized window to the top-left so its title bar stays reachable, but the
; overflowing bottom then cannot be reached at all — the title bar cannot be
; dragged above the top of the screen — which is where Factory Reset lives.
;
; Returns true when the scaled size would not fit, so the caller can opt that
; window out of DPI scaling and keep every control reachable.
WouldExceedWorkArea(logicalWidth, logicalHeight, dpi := 0, workWidth := 0, workHeight := 0) {
    if (dpi <= 0)
        dpi := A_ScreenDPI
    if (workWidth <= 0 || workHeight <= 0) {
        MonitorGetWorkArea(MonitorGetPrimary(), &wl, &wt, &wr, &wb)
        workWidth := wr - wl
        workHeight := wb - wt
    }

    scale := dpi / 96
    return (Round(logicalWidth * scale) > workWidth) || (Round(logicalHeight * scale) > workHeight)
}

; GUI option string for a window of this design size. Empty in the normal case;
; "-DPIScale" when honouring the display scaling would push controls off-screen,
; which renders the window smaller but complete rather than large and truncated.
; Shared monitor lookup at the mouse cursor so DPI opt-out and window centering
; inspect the exact same monitor and work area.
GetMonitorMetricsAtMouse() {
    CoordMode("Mouse", "Screen")
    MouseGetPos(&mX, &mY)

    monitorCount := MonitorGetCount()
    idx := MonitorGetPrimary()
    loop monitorCount {
        MonitorGet(A_Index, &L, &T, &R, &B)
        if (mX >= L && mX < R && mY >= T && mY < B) {
            idx := A_Index
            break
        }
    }

    MonitorGetWorkArea(idx, &WL, &WT, &WR, &WB)
    dpi := A_ScreenDPI
    try {
        hMon := (A_PtrSize == 8)
            ? DllCall("MonitorFromPoint", "int64", (mY << 32) | (mX & 0xFFFFFFFF), "uint", 2, "ptr")
            : DllCall("MonitorFromPoint", "int", mX, "int", mY, "uint", 2, "ptr")
        dpiX := 0, dpiY := 0
        if (hMon && DllCall("shcore\GetDpiForMonitor", "ptr", hMon, "int", 0, "uint*", &dpiX, "uint*", &dpiY, "int") == 0 && dpiX > 0)
            dpi := dpiX
    }
    return {
        Index: idx,
        WorkLeft: WL,
        WorkTop: WT,
        WorkRight: WR,
        WorkBottom: WB,
        WorkWidth: Max(0, WR - WL),
        WorkHeight: Max(0, WB - WT),
        Dpi: Max(A_ScreenDPI, dpi)
    }
}

GetFittingGuiOptions(logicalWidth, logicalHeight) {
    metrics := GetMonitorMetricsAtMouse()
    return WouldExceedWorkArea(logicalWidth, logicalHeight, metrics.Dpi, metrics.WorkWidth, metrics.WorkHeight) ? " -DPIScale" : ""
}

ShowCenteredOnMouse(guiObj, options := "") {
    guiObj.Show("Hide " . options)
    ; Physical size, to match MonitorGetWorkArea. Gui.GetPos divides Width and
    ; Height by the display scaling, so at 150% a 550px-tall window would be
    ; centered as 550 while really 825 tall, pushing its bottom off-screen.
    WinGetPos(,, &gW, &gH, guiObj.Hwnd)

    metrics := GetMonitorMetricsAtMouse()
    centeredPos := CalculateCenteredWindowPosition(gW, gH, metrics.WorkLeft, metrics.WorkTop, metrics.WorkRight, metrics.WorkBottom)

    ; WinMove uses physical screen coordinates regardless of DPIScale
    WinMove(centeredPos.X, centeredPos.Y, , , guiObj.Hwnd)
    guiObj.Show(options)
    if !InStr(options, "NoActivate")
        BringWindowToFront(guiObj.Hwnd)
}

; Brings a non-topmost window to the foreground cleanly when opened from the
; tray or a global hotkey, without leaving WS_EX_TOPMOST stuck on.
BringWindowToFront(hwnd) {
    if (!hwnd || !WinExist(hwnd))
        return
    try {
        if (WinActive(hwnd))
            return
        exStyle := WinGetExStyle(hwnd)
        wasTopMost := (exStyle & 0x8) != 0  ; WS_EX_TOPMOST
        if (!wasTopMost)
            WinSetAlwaysOnTop(1, hwnd)
        WinActivate(hwnd)
        if (!wasTopMost)
            WinSetAlwaysOnTop(0, hwnd)
    }
}

UpdateInlineStatus(statusCtrl, message, isWarning := false) {
    if (!IsObject(statusCtrl))
        return
    stamp := FormatTime(, "HH:mm:ss")
    muted := IsSet(THEME_MUTED) ? THEME_MUTED : "A0A0A0"
    color := isWarning ? "FFCC66" : muted
    cleanMsg := StrReplace(StrReplace(message, "`r`n", " "), "`n", " ")
    try {
        statusCtrl.SetFont("s9 c" . color . " norm", "Segoe UI")
        statusCtrl.Value := stamp . "  " . cleanMsg
    }
}

CalculateCenteredWindowPosition(guiWidth, guiHeight, workLeft, workTop, workRight, workBottom) {
    workWidth := Max(0, workRight - workLeft)
    workHeight := Max(0, workBottom - workTop)
    x := guiWidth >= workWidth ? workLeft : workLeft + (workWidth - guiWidth) // 2
    y := guiHeight >= workHeight ? workTop : workTop + (workHeight - guiHeight) // 2
    return { X: x, Y: y }
}

UpdateSaveButtonState(buttonCtrl, isDirty) {
    buttonCtrl.Text := isDirty
        ? "● Save && Apply Hotkeys (Unsaved · Restarts)"
        : "💾 Save && Apply Hotkeys (Restarts)"
}

; Fills a settings list. An empty list shows one greyed-out hint line instead
; of a blank white box. The ListBox stays disabled while it shows the hint, so
; the line can never be selected and taken for an item: every caller indexes
; its data by the ListBox's Value.
SetListBoxItems(listBox, items, emptyHint) {
    listBox.Delete()
    if (items.Length > 0) {
        listBox.Enabled := true
        listBox.Add(items)
        return
    }
    listBox.Add([emptyHint])
    listBox.Enabled := false
}

; Settings feedback goes through one clear callback. SetTimer on the same
; function restarts its countdown, so a warning shown right after a success
; message is not wiped by the success message's shorter timer; a fresh
; "() => ToolTip()" each time would start a second, independent timer.
ShowFeedbackToolTip(message, durationMs := 2000) {
    ToolTip(message)
    SetTimer(HideFeedbackToolTip, -durationMs)
}

HideFeedbackToolTip() {
    ToolTip()
}

; Edit, Delete and the move buttons act on the selected item, so they are
; enabled only while one is selected. A button about to be disabled hands the
; keyboard focus to fallbackCtrl first, rather than keeping it unusable.
UpdateSelectionButtons(listBox, buttons, fallbackCtrl) {
    ; Value alone: the empty-list hint is never selected, and Enabled reads
    ; false for every control on a tab that is not showing.
    hasSelection := listBox.Value > 0
    for btn in buttons {
        if (!hasSelection && btn.Focused)
            try fallbackCtrl.Focus()
        btn.Enabled := hasSelection
    }
}

; Decoupled bridge so popup menus can jump to a specific dashboard tab without
; creating a circular include dependency with DashboardManager.ahk.
global g_dashboardOpenCallback := ""

RegisterDashboardOpenCallback(callback := "") {
    global g_dashboardOpenCallback
    g_dashboardOpenCallback := callback
}

OpenDashboardTab(tabIndex := 1) {
    global g_dashboardOpenCallback
    if IsObject(g_dashboardOpenCallback)
        g_dashboardOpenCallback.Call(tabIndex)
}

; One add, edit or move from the prompt popup, applied to `lists` (slot number
; -> array of {Title, Msg}) as read from disk just before saving, so a change
; made to the file while the popup was open survives in every other entry.
; Returns false and leaves `lists` untouched when the entry being edited is no
; longer the one the popup opened: it was changed, moved or removed meanwhile.
; origTitle and origMsg must come from the same reader as `lists`; a save does
; not round-trip text exactly (CRLF, leading and trailing whitespace).
PromptApplyEdit(lists, currNum, targetNum, isEdit, editIdx, origTitle, origMsg, newTitle, newMsg) {
    if isEdit {
        source := lists[currNum]
        if (editIdx < 1 || editIdx > source.Length
            || source[editIdx].Title !== origTitle || source[editIdx].Msg !== origMsg)
            return false
        if (targetNum == currNum) {
            source[editIdx] := { Title: newTitle, Msg: newMsg }
            return true
        }
        source.RemoveAt(editIdx)
    }
    lists[targetNum].Push({ Title: newTitle, Msg: newMsg })
    return true
}

ArrayContains(arr, val) {
    for item in arr {
        if (item == val)
            return true
    }
    return false
}

PopupLockOwner(ownerHwnd) {
    if (!ownerHwnd)
        return false
    try hwnd := Integer(ownerHwnd)
    catch
        return false
    if (!WinExist(hwnd))
        return false
    try {
        WinSetEnabled(0, hwnd)
        return true
    } catch {
        return false
    }
}

PopupUnlockOwner(ownerHwnd) {
    if (!ownerHwnd)
        return
    try hwnd := Integer(ownerHwnd)
    catch
        return
    if (!WinExist(hwnd))
        return
    try WinSetEnabled(1, hwnd)
    if (DllCall("IsWindowVisible", "ptr", hwnd, "int")) {
        try WinActivate(hwnd)
    }
}

global g_popupCtrlEnterHandlers := Map()
global g_popupKeyHooked := false
global g_popupCtrlEnterHotkeyRegistered := false
global g_popupCtrlEnterReleaseRegistered := false
global g_popupCtrlEnterSwallowRegistered := false
global g_popupCtrlEnterLatched := false

PopupAnyEnterDown() {
    return GetKeyState("Enter", "P") || GetKeyState("Enter")
        || GetKeyState("NumpadEnter", "P") || GetKeyState("NumpadEnter")
}

PopupIsCtrlEnterSwallow(*) {
    global g_popupCtrlEnterLatched
    if (!g_popupCtrlEnterLatched)
        return false
    if (!PopupAnyEnterDown()) {
        g_popupCtrlEnterLatched := false
        return false
    }
    try {
        return (WinGetPID("A") == ProcessExist())
    }
    return false
}

PopupIsCtrlEnterActive(*) {
    global g_popupCtrlEnterHandlers
    if (PopupIsCtrlEnterSwallow())
        return true
    if (g_popupCtrlEnterHandlers.Count == 0)
        return false
    hwnd := WinExist("A")
    return hwnd && g_popupCtrlEnterHandlers.Has(hwnd)
}

PopupIsCtrlEnterLatched(*) {
    global g_popupCtrlEnterLatched
    return g_popupCtrlEnterLatched
}

PopupOnCtrlEnterRelease(*) {
    global g_popupCtrlEnterLatched
    g_popupCtrlEnterLatched := false
}

PopupSwallowLatchedEnter(*) {
    return
}

PopupDispatchCtrlEnter(hwnd) {
    global g_popupCtrlEnterHandlers
    if (!hwnd || !g_popupCtrlEnterHandlers.Has(hwnd))
        return false
    if (!DllCall("IsWindowEnabled", "ptr", hwnd, "int"))
        return false
    entry := g_popupCtrlEnterHandlers[hwnd]
    if (entry.Running)
        return false
    if (entry.Timer == "") {
        entry.Timer := PopupRunCtrlEnter.Bind(hwnd)
        g_popupCtrlEnterHandlers[hwnd] := entry
    }
    SetTimer(entry.Timer, -1)
    return true
}

PopupRunCtrlEnter(hwnd) {
    global g_popupCtrlEnterHandlers
    if (!g_popupCtrlEnterHandlers.Has(hwnd))
        return
    entry := g_popupCtrlEnterHandlers[hwnd]
    if (entry.Running)
        return
    if (!WinExist(hwnd) || !DllCall("IsWindowEnabled", "ptr", hwnd, "int"))
        return
    entry.Running := true
    try {
        entry.Handler.Call()
    } finally {
        if (g_popupCtrlEnterHandlers.Has(hwnd))
            g_popupCtrlEnterHandlers[hwnd].Running := false
    }
}

PopupHandleCtrlEnterPress(hwnd) {
    global g_popupCtrlEnterLatched
    if (g_popupCtrlEnterLatched)
        return false
    g_popupCtrlEnterLatched := true
    return PopupDispatchCtrlEnter(hwnd)
}

PopupOnCtrlEnterHotkey(*) {
    hwnd := WinExist("A")
    if (!hwnd)
        return
    PopupHandleCtrlEnterPress(hwnd)
}

PopupRegisterCtrlEnter(guiObj, onConfirm) {
    global g_popupCtrlEnterHandlers, g_popupKeyHooked
    global g_popupCtrlEnterHotkeyRegistered, g_popupCtrlEnterReleaseRegistered, g_popupCtrlEnterSwallowRegistered
    if (!IsObject(guiObj))
        return
    g_popupCtrlEnterHandlers[guiObj.Hwnd] := { Handler: onConfirm, Timer: "", Running: false }
    if (!g_popupKeyHooked) {
        OnMessage(0x0100, PopupOnKeyDown)  ; WM_KEYDOWN
        g_popupKeyHooked := true
    }
    if (!g_popupCtrlEnterHotkeyRegistered) {
        ; Context-sensitive variant takes precedence over a global Ctrl+Enter
        ; binding (e.g. if the user assigned Ctrl+Enter as ExitHotkey).
        HotIf(PopupIsCtrlEnterActive)
        try {
            Hotkey("^Enter", PopupOnCtrlEnterHotkey)
            Hotkey("^NumpadEnter", PopupOnCtrlEnterHotkey)
            g_popupCtrlEnterHotkeyRegistered := true
        }
        HotIf()
    }
    if (!g_popupCtrlEnterSwallowRegistered) {
        ; If Ctrl is released before Enter, swallow remaining Enter repeats in
        ; our own windows until the key is actually released.
        HotIf(PopupIsCtrlEnterSwallow)
        try {
            Hotkey("*Enter", PopupSwallowLatchedEnter)
            Hotkey("*NumpadEnter", PopupSwallowLatchedEnter)
            g_popupCtrlEnterSwallowRegistered := true
        }
        HotIf()
    }
    if (!g_popupCtrlEnterReleaseRegistered) {
        HotIf(PopupIsCtrlEnterLatched)
        try {
            Hotkey("~*Enter Up", PopupOnCtrlEnterRelease)
            Hotkey("~*NumpadEnter Up", PopupOnCtrlEnterRelease)
            g_popupCtrlEnterReleaseRegistered := true
        }
        HotIf()
    }
}

PopupUnregisterCtrlEnter(hwnd) {
    global g_popupCtrlEnterHandlers
    if (hwnd && g_popupCtrlEnterHandlers.Has(hwnd)) {
        entry := g_popupCtrlEnterHandlers[hwnd]
        if (entry.Timer != "")
            SetTimer(entry.Timer, 0)
        g_popupCtrlEnterHandlers.Delete(hwnd)
    }
}

PopupOnKeyDown(wParam, lParam, msg, hwnd) {
    global g_popupCtrlEnterHandlers, g_popupCtrlEnterLatched
    if (wParam != 0x0D)  ; VK_RETURN
        return
    if (!GetKeyState("Ctrl") || GetKeyState("Shift") || GetKeyState("Alt") || GetKeyState("LWin") || GetKeyState("RWin"))
        return
    try {
        rootHwnd := DllCall("GetAncestor", "ptr", hwnd, "uint", 2, "ptr")  ; GA_ROOT
        if (!rootHwnd || !g_popupCtrlEnterHandlers.Has(rootHwnd))
            return
        ; Always swallow Ctrl+Enter inside a registered popup so auto-repeat
        ; never leaks into a Default button or inserts newlines in a Multi Edit.
        if ((lParam & 0x40000000) || g_popupCtrlEnterLatched)
            return 0
        PopupHandleCtrlEnterPress(rootHwnd)
        return 0
    }
}

PopupCaptureFocus(ownerHwnd) {
    if (!ownerHwnd)
        return 0
    try {
        ownerId := Integer(ownerHwnd)
        if (!WinExist(ownerId))
            return 0
        focusedHwnd := ControlGetFocus(ownerId)
        return focusedHwnd ? Integer(focusedHwnd) : 0
    } catch {
        return 0
    }
}

PopupRestoreFocus(targets*) {
    for target in targets {
        if (IsObject(target)) {
            try {
                if (target.Enabled && DllCall("IsWindowVisible", "ptr", target.Hwnd, "int")) {
                    target.Focus()
                    return true
                }
            }
        } else if (target) {
            try {
                hwnd := Integer(target)
                if (WinExist(hwnd) && DllCall("IsWindowEnabled", "ptr", hwnd, "int") && DllCall("IsWindowVisible", "ptr", hwnd, "int")) {
                    ControlFocus(hwnd)
                    return true
                }
            }
        }
    }
    return false
}
