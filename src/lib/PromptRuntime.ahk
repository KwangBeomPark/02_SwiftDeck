#Requires AutoHotkey v2.0
#Include Config.ahk
#Include Utils.ahk
#Include Clipboard.ahk

global g_quickPromptSelectedIndex := 0
global g_quickPromptDataGroup := []

ProcessQuickPrompt(groupNum) {
    global g_quickPromptSelectedIndex, g_quickPromptDataGroup
    if PromptSequenceBusy()
        return
    g_quickPromptSelectedIndex := 0
    g_quickPromptDataGroup := ConfigReadPromptItems(groupNum)
    tapKey := GetPromptTapKey(A_ThisHotkey)

    if !ConfigExists("Prompts")
        return

    slotName := ConfigReadPromptSlotNames()[groupNum]
    if (g_quickPromptDataGroup.Length = 0) {
        ; The rest of the UI is English; this one string was bilingual.
        ToolTip("⚠️ Quick Prompt slot " . groupNum . (slotName != "" ? " (" . slotName . ")" : "")
            . " is empty`nAdd prompts in App Settings → Prompts")
        SetTimer(() => ToolTip(), -1000)
        return
    }

    g_quickPromptDataGroup.Push({
        fontSize: 11,
        fontColor: "black",
        label: "Nothing",
        msg: ""
    })

    hkDisplay := FormatHotkeyDisplay(A_ThisHotkey) . (slotName != "" ? " · " . slotName : "")
    total := g_quickPromptDataGroup.Length

    while PromptHotkeyModifierPressed(A_ThisHotkey) {
        if GetKeyState("Escape", "P") {
            g_quickPromptSelectedIndex := 0
            ShowFeedbackToolTip("🚫 Prompt cancelled", 1000)
            return
        }
        if GetKeyState(tapKey, "P") {
            g_quickPromptSelectedIndex := (g_quickPromptSelectedIndex < g_quickPromptDataGroup.Length) ? g_quickPromptSelectedIndex + 1 : 1
            sel := g_quickPromptSelectedIndex
            ; Show the hotkey, slot name and position (e.g. "Win+Numpad1 · Outlook (2/5)") above the title.
            ToolTip(hkDisplay . " (" . sel . "/" . total . ")`n" . g_quickPromptDataGroup[sel].label)
            Sleep(200)
        } else {
            Sleep(10)
        }
    }

    Sleep(100)

    if (g_quickPromptSelectedIndex > 0) {
        SetTimer(() => ExecutePrompt(), -1)
    }
    return
}

ExecutePrompt() {
    global g_quickPromptSelectedIndex, g_quickPromptDataGroup
    if PromptSequenceBusy()
        return
    if (g_quickPromptSelectedIndex > 0 && g_quickPromptSelectedIndex <= g_quickPromptDataGroup.Length
        && g_quickPromptDataGroup[g_quickPromptSelectedIndex].msg != "") {
        msg := g_quickPromptDataGroup[g_quickPromptSelectedIndex].msg
        if (HasSpecialKeys(msg)) {
            ExecutePromptSequence(msg)
        } else {
            expanded := ExpandPromptDynamicTokens(msg, GetUserClipboardText())
            if (expanded == "") {
                ShowFeedbackToolTip("ℹ️ Nothing to paste (clipboard has no text)", 1500)
                return
            }
            ; Return without clearing the tooltip on failure: PastePromptText
            ; has just shown the "clipboard is busy" warning, and the
            ; ToolTip() below would wipe it in the same tick.
            if !PastePromptText(expanded,
                g_quickPromptDataGroup[g_quickPromptSelectedIndex].fontColor,
                g_quickPromptDataGroup[g_quickPromptSelectedIndex].fontSize)
                return
        }
    }
    ToolTip()
    return
}

; Expands {Clipboard}, {Date}, and {Time} tokens in a single left-to-right pass
; so replacement text inside the clipboard cannot trigger a second expansion.
ExpandPromptDynamicTokens(text, clipText := "", timestamp := "") {
    result := ""
    pos := 1
    while (RegExMatch(text, "i)\{(Clipboard|Date|Time)\}", &m, pos)) {
        if (m.Pos > pos)
            result .= SubStr(text, pos, m.Pos - pos)
        tokenName := StrLower(m[1])
        if (tokenName == "clipboard")
            result .= clipText
        else if (tokenName == "date")
            result .= FormatTime(timestamp, "yyyy-MM-dd")
        else if (tokenName == "time")
            result .= FormatTime(timestamp, "HH:mm")
        pos := m.Pos + m.Len
    }
    if (pos <= StrLen(text))
        result .= SubStr(text, pos)
    return result
}

StripPromptDynamicTokens(text) {
    return RegExReplace(text, "i)\{(Clipboard|Date|Time)\}", "")
}

GetPromptTapKey(hotkeyText) {
    baseKey := hotkeyText
    while (baseKey != "") {
        firstChar := SubStr(baseKey, 1, 1)
        if InStr("^+#!", firstChar)
            baseKey := SubStr(baseKey, 2)
        else
            break
    }
    return baseKey
}

PromptHotkeyModifierPressed(hotkeyText) {
    pressed := false
    if InStr(hotkeyText, "^")
        pressed := pressed || GetKeyState("LCtrl", "P") || GetKeyState("RCtrl", "P")
    if InStr(hotkeyText, "+")
        pressed := pressed || GetKeyState("LShift", "P") || GetKeyState("RShift", "P")
    if InStr(hotkeyText, "#")
        pressed := pressed || GetKeyState("LWin", "P") || GetKeyState("RWin", "P")
    if InStr(hotkeyText, "!")
        pressed := pressed || GetKeyState("LAlt", "P") || GetKeyState("RAlt", "P")
    return pressed
}

; =================================================================================
; --- Prompt Sequence Execution Engine ---
; =================================================================================

HasSpecialKeys(msg) {
    return RegExMatch(StripPromptDynamicTokens(msg), "\{[^}]+\}") > 0
}

; True while a prompt sequence runs. Its {Wait} and key delays let a second
; prompt start in the middle: that prompt's text landed between the first
; one's fragments, the first one's remaining keys ({Enter}) then acted on the
; mix, and the clipboard kept the second prompt instead of the user's copy.
; Every prompt entry point is refused meanwhile, rather than queued: a queued
; prompt would paste later into whatever window has the focus by then.
global g_promptSequenceRunning := false

; Returns true, and says why nothing happens, while a prompt sequence runs.
PromptSequenceBusy() {
    global g_promptSequenceRunning
    if !g_promptSequenceRunning
        return false
    ShowFeedbackToolTip("⏳ A prompt is still running — try again when it finishes", 1500)
    return true
}

ExecutePromptSequence(msg) {
    global g_promptSequenceRunning
    if PromptSequenceBusy()
        return
    g_promptSequenceRunning := true
    try RunPromptSequence(msg)
    finally g_promptSequenceRunning := false
}

RunPromptSequence(msg) {
    static DEFAULT_KEY_DELAY := 50
    static PASTE_DELAY := 100
    static ACTION_TAG_PATTERN := "i)\{(?!Clipboard\}|Date\}|Time\})[^}]+\}"

    snapshot := SnapshotUserClipboard()
    liveClipText := GetUserClipboardText()
    lastPasted := ""
    ; Clipboard sequence number right after this sequence's last write.
    lastWriteSeq := 0
    ; The sequence number when this sequence last looked at the clipboard.
    seenSeq := GetClipboardSequenceNumber()
    pendingCopyCheck := false
    seqBeforeCopy := 0
    pos := 1
    msgLen := StrLen(msg)

    RefreshClipboardAfterCopyTag() {
        if (!pendingCopyCheck)
            return
        loop 10 {
            if (GetClipboardSequenceNumber() != seqBeforeCopy)
                break
            Sleep(25)
        }
        if (GetClipboardSequenceNumber() != seqBeforeCopy) {
            liveClipText := GetCurrentClipboardText()
            freshSnapshot := CaptureClipboardSnapshot()
            if (freshSnapshot.HasSaved)
                snapshot := freshSnapshot
        }
        pendingCopyCheck := false
    }

    ; A copy made while the sequence runs, typically by the user during a
    ; {Wait}, is what must be kept: the next fragment would overwrite it and
    ; the restore afterwards would bring back the older snapshot. Any change
    ; counts, the same rule the restore timer applies: a copy of the same text
    ; in another format cannot be told apart from our own fragment by its text.
    KeepNewerClipboard() {
        nowSeq := GetClipboardSequenceNumber()
        if (seenSeq == 0 || nowSeq == seenSeq)
            return
        seenSeq := nowSeq
        liveClipText := GetCurrentClipboardText()
        freshSnapshot := CaptureClipboardSnapshot()
        if (freshSnapshot.HasSaved)
            snapshot := freshSnapshot
    }

    while (pos <= msgLen) {
        if (RegExMatch(msg, ACTION_TAG_PATTERN, &m, pos) && m.Pos == pos) {
            tagContent := SubStr(m[0], 2, StrLen(m[0]) - 2)

            if (RegExMatch(tagContent, "i)^Wait:(\d+)$", &wm)) {
                Sleep(Integer(wm[1]))
                if (pendingCopyCheck && GetClipboardSequenceNumber() != seqBeforeCopy) {
                    liveClipText := GetCurrentClipboardText()
                    freshSnapshot := CaptureClipboardSnapshot()
                    if (freshSnapshot.HasSaved)
                        snapshot := freshSnapshot
                    pendingCopyCheck := false
                }
            } else if (RegExMatch(tagContent, "i)^(Ctrl|Alt|Shift|Win)\+")) {
                isCopyTag := RegExMatch(tagContent, "i)^Ctrl\+(c|x)$") > 0
                if (isCopyTag)
                    seqBeforeCopy := GetClipboardSequenceNumber()
                Send(_ConvertComboKey(tagContent))
                Sleep(DEFAULT_KEY_DELAY)
                if (isCopyTag)
                    pendingCopyCheck := true
            } else {
                Send("{" . tagContent . "}")
                Sleep(DEFAULT_KEY_DELAY)
            }
            pos := m.Pos + m.Len
        } else {
            nextTag := RegExMatch(msg, ACTION_TAG_PATTERN, &nm, pos)
            if (nextTag > 0) {
                plainText := SubStr(msg, pos, nextTag - pos)
                pos := nextTag
            } else {
                plainText := SubStr(msg, pos)
                pos := msgLen + 1
            }
            if (plainText != "") {
                if (pendingCopyCheck)
                    RefreshClipboardAfterCopyTag()
                KeepNewerClipboard()
                expandedPlain := ExpandPromptDynamicTokens(plainText, liveClipText)
                if (expandedPlain != "") {
                    PausePendingClipboardRestore()
                    ; Same guarded write the plain paste path uses. A raw
                    ; "A_Clipboard :=" throws while a clipboard manager, RDP session
                    ; or Office has the clipboard open, and here that would surface
                    ; halfway through a key sequence, with part of it already sent.
                    if !TrySetPromptClipboard(expandedPlain) {
                        if (lastPasted != "")
                            ScheduleClipboardRestore(snapshot, lastPasted, 3000, lastWriteSeq)
                        else
                            ReschedulePendingClipboardRestore(3000)
                        ReportClipboardBusy()
                        return
                    }
                    lastWriteSeq := GetClipboardSequenceNumber()
                    seenSeq := lastWriteSeq
                    lastPasted := expandedPlain
                    ClipWait(1)
                    Send("^v")
                    Sleep(PASTE_DELAY)
                }
            }
        }
    }

    if (lastPasted != "")
        ScheduleClipboardRestore(snapshot, lastPasted, 3000, lastWriteSeq)
}

_ConvertComboKey(tagContent) {
    parts := StrSplit(tagContent, "+")
    modStr := ""
    keyPart := ""

    for i, part in parts {
        p := Trim(part)
        if (i < parts.Length) {
            switch StrLower(p) {
                case "ctrl":  modStr .= "^"
                case "alt":   modStr .= "!"
                case "shift": modStr .= "+"
                case "win":   modStr .= "#"
                default:      keyPart .= p . "+"
            }
        } else {
            keyPart .= p
        }
    }

    if (StrLen(keyPart) > 1)
        keyPart := "{" . keyPart . "}"

    return modStr . keyPart
}
