#Requires AutoHotkey v2.0
#Include Config.ahk
#Include Utils.ahk

; Runtime globals such as g_registeredKeyRemaps are initialized in SwiftDeck.ahk.

; Returns the source keys that could not be registered, shown the same way as
; LoadHotstrings: here at startup, by the settings tab otherwise.
LoadKeyRemaps(showFailures := true) {
    global g_registeredKeyRemaps

    ; Read first, strictly: a file that cannot be read — held by another
    ; program, or missing for a moment while it is replaced — raises
    ; ConfigReadError here, while the mappings already running are still
    ; registered, instead of reading as empty and switching them all off.
    remaps := ConfigReadStrict("KeyRemaps", ConfigReadKeyRemaps)

    ; Unregister existing key mappings
    for srcKey in g_registeredKeyRemaps {
        try Hotkey(srcKey, "Off")
        try Hotkey(srcKey . " Up", "Off")
    }
    g_registeredKeyRemaps.Clear()

    failedItems := []

    ; A settings file written before this was blocked can still hold a remap that
    ; collides with one of SwiftDeck's own shortcuts. Registering it would
    ; overwrite that shortcut, and the "Off" sweep above would later disable the
    ; app's own hotkey, so skip those entirely.
    settings := ConfigGetFallbackAppSettings()
    try settings := ConfigReadAppSettings()

    for item in remaps {
        if (item.Src != "" && item.Dst != "" && FindAppHotkeyConflict(item.Src, settings) == "") {
            try {
                if IsMouseButton(item.Dst) {
                    Hotkey(item.Src, RemapMouseDownHandler.Bind(item.Dst))
                    Hotkey(item.Src . " Up", RemapMouseUpHandler.Bind(item.Dst))
                } else {
                    Hotkey(item.Src, RemapGenericHandler.Bind(item.Dst))
                }
                g_registeredKeyRemaps[item.Src] := item.Dst
            } catch {
                ; A mouse remap registers two hotkeys; if only the first took,
                ; it is untracked and would never be turned off again.
                try Hotkey(item.Src, "Off")
                try Hotkey(item.Src . " Up", "Off")
                failedName := item.Src
                try failedName := FormatHotkeyDisplay(item.Src)
                failedItems.Push(failedName)
            }
        }
    }

    if (showFailures && failedItems.Length > 0)
        ShowFeedbackToolTip("⚠️ Failed key mappings (" . failedItems.Length . "): " . FormatShortList(failedItems), 5000)
    return failedItems
}

IsMouseButton(dst) {
    lowerDst := StrLower(ParseKeyString(dst).BaseKey)
    return (lowerDst == "lbutton" || lowerDst == "rbutton" || lowerDst == "mbutton" || lowerDst == "xbutton1" || lowerDst == "xbutton2")
}

RemapGenericHandler(dst, ThisHotkey) {
    if (dst != "")
        Send(FormatKeyStringForSend(dst))
}

RemapMouseDownHandler(dst, ThisHotkey) {
    if (dst != "")
        Send(FormatKeyStringForSend(dst, "Down"))
}

RemapMouseUpHandler(dst, ThisHotkey) {
    if (dst != "")
        Send(FormatKeyStringForSend(dst, "Up"))
}

FormatKeyStringForSend(keyStr, eventType := "") {
    parsed := ParseKeyString(keyStr)
    modStr := BuildKeyString(parsed.Mods.Ctrl, parsed.Mods.Shift, parsed.Mods.Win, parsed.Mods.Alt, "")
    baseKey := parsed.BaseKey

    if (eventType != "")
        suffix := " " . eventType
    else
        suffix := ""

    if (baseKey == "")
        return modStr
    if (StrLen(baseKey) == 1 && suffix == "")
        return modStr . baseKey
    return modStr . "{" . baseKey . suffix . "}"
}

CleanupKeyRemaps(ExitReason, ExitCode) {
    global g_registeredKeyRemaps
    for srcKey in g_registeredKeyRemaps {
        try Hotkey(srcKey, "Off")
        try Hotkey(srcKey . " Up", "Off")
    }
}
