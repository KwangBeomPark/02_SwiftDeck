#Requires AutoHotkey v2.0
#Include Config.ahk
#Include Utils.ahk
#Include Clipboard.ahk

; Counts quick prompt presses, so that one can tell a later one has taken over.
global g_quickPromptPress := 0

; Holding the modifiers and tapping the key steps through the slot; letting go
; runs the prompt shown.
ProcessQuickPrompt(groupNum, hotkeyText := "") {
    global g_quickPromptPress
    if (hotkeyText == "")
        hotkeyText := A_ThisHotkey
    if PromptSequenceBusy()
        return
    if !ConfigExists("Prompts")
        return
    press := ++g_quickPromptPress
    items := ConfigReadPromptItems(groupNum)
    tapKey := GetPromptTapKey(hotkeyText)

    slotName := ConfigReadPromptSlotNames()[groupNum]
    if (items.Length = 0) {
        ; The rest of the UI is English; this one string was bilingual.
        ShowFeedbackToolTip("⚠️ Quick Prompt slot " . groupNum . (slotName != "" ? " (" . slotName . ")" : "")
            . " is empty`nAdd prompts in App Settings → Prompts", 1000)
        return
    }

    items.Push({
        fontSize: 11,
        fontColor: "black",
        label: "Nothing",
        msg: ""
    })

    hkDisplay := FormatHotkeyDisplay(hotkeyText) . (slotName != "" ? " · " . slotName : "")

    ; The hotkey firing is itself the first tap. Looking for that tap in the key
    ; state instead missed it whenever the keys were already up again by now, and
    ; every time a program sent them: with the keyboard hook installed, "P"
    ; reports only keys pressed by hand, so a mouse button that Logi Options+
    ; maps to Alt+Numpad4 fired the hotkey and then selected nothing.
    selected := 0
    cancelled := SelectNextPrompt()
    heldByProgram := 0
    ; Another slot's key, pressed while the modifiers are still down, interrupts
    ; this loop. That later press wins and this one ends without running anything.
    while (!cancelled && press == g_quickPromptPress) {
        if PromptHotkeyModifierPressed(hotkeyText, "P") {
            heldByProgram := 0
        } else if !PromptHotkeyModifierPressed(hotkeyText) {
            break
        } else if (++heldByProgram > 300) {
            ; Nobody holds the key, yet Windows still has it down after 3 to 5
            ; seconds: its release got lost. Pasting whenever it clears could
            ; land in another window.
            ShowFeedbackToolTip("⚠️ Prompt cancelled: a modifier key is stuck down", 2000)
            return
        }
        if GetKeyState("Escape", "P") {
            cancelled := true
        } else if GetKeyState(tapKey, "P") {
            ; Only a hand on the key steps on: one click of a mapped mouse button
            ; is one tap, however long the button is held.
            cancelled := SelectNextPrompt()
        } else {
            Sleep(10)
        }
    }
    if (!cancelled && press == g_quickPromptPress)
        cancelled := KeyWait("Escape", "D T0.1")
    if (press != g_quickPromptPress)
        return
    if cancelled {
        ShowFeedbackToolTip("🚫 Prompt cancelled", 1000)
        return
    }
    chosen := items[selected]
    SetTimer(() => ExecutePrompt(chosen), -1)
    return

    ; Returns true when Escape is pressed during the pause between two steps.
    SelectNextPrompt() {
        if (press != g_quickPromptPress)
            return false ; a later press ran while this one was still reading the slot
        selected := (selected < items.Length) ? selected + 1 : 1
        ; Show the hotkey, slot name and position (e.g. "Win+Numpad1 · Outlook (2/5)") above the title.
        SetTimer(HideFeedbackToolTip, 0) ; an earlier message must not take this one down
        ToolTip(hkDisplay . " (" . selected . "/" . items.Length . ")`n" . items[selected].label)
        return KeyWait("Escape", "D T0.2")
    }
}

ExecutePrompt(item) {
    if PromptSequenceBusy()
        return
    if (item.msg != "") {
        if (HasSpecialKeys(item.msg)) {
            ExecutePromptSequence(item.msg)
        } else {
            expanded := ExpandPromptDynamicTokens(item.msg, GetUserClipboardText())
            if (expanded == "") {
                ShowFeedbackToolTip("ℹ️ Nothing to paste (clipboard has no text)", 1500)
                return
            }
            ; Return without clearing the tooltip on failure: PastePromptText
            ; has just shown the "clipboard is busy" warning, and the
            ; ToolTip() below would wipe it in the same tick.
            if !PastePromptText(expanded, item.fontColor, item.fontSize)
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

; mode "P" asks about keys held by hand; without it, keys held by a program such
; as mouse software count as well.
PromptHotkeyModifierPressed(hotkeyText, mode?) {
    pressed := false
    if InStr(hotkeyText, "^")
        pressed := pressed || GetKeyState("LCtrl", mode?) || GetKeyState("RCtrl", mode?)
    if InStr(hotkeyText, "+")
        pressed := pressed || GetKeyState("LShift", mode?) || GetKeyState("RShift", mode?)
    if InStr(hotkeyText, "#")
        pressed := pressed || GetKeyState("LWin", mode?) || GetKeyState("RWin", mode?)
    if InStr(hotkeyText, "!")
        pressed := pressed || GetKeyState("LAlt", mode?) || GetKeyState("RAlt", mode?)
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
