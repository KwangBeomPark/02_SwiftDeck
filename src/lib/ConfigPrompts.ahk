#Requires AutoHotkey v2.0

ConfigReadPromptData() {
    encodingVersion := ConfigReadPromptEncodingVersion()
    promptData := Map()
    loop 10 {
        num := A_Index - 1
        promptData[num] := []
        content := ConfigReadSection("Prompts", "Numpad" . num, "")

        if (content != "") {
            loop parse, content, "`n", "`r" {
                pair := ParseIniKeyValuePairs(A_LoopField)
                if (pair.Key != "") {
                    promptData[num].Push({ Title: pair.Key, Msg: ConfigDecodePromptText(pair.Val, encodingVersion) })
                }
            }
        }
    }
    return promptData
}

ConfigReadPromptItems(groupNum) {
    encodingVersion := ConfigReadPromptEncodingVersion()
    items := []
    content := ConfigReadSection("Prompts", "Numpad" . groupNum, "")

    if (content != "") {
        loop parse, content, "`n", "`r" {
            pair := ParseIniKeyValuePairs(A_LoopField)
            if (pair.Key != "") {
                items.Push({
                    fontSize: 11,
                    fontColor: "black",
                    label: pair.Key,
                    msg: ConfigDecodePromptText(pair.Val, encodingVersion)
                })
            }
        }
    }

    return items
}

; Windows caps INI reads at two different places, both measured on Windows 11:
;   - a whole section reads back intact at 65,000 characters but comes back
;     COMPLETELY EMPTY at 66,000, which the next save would persist as "the slot
;     is empty" — deleting every prompt in it
;   - a single value reads back intact at 32,000 and is silently truncated by
;     40,000 (the classic 32,767 limit)
; Both limits sit well below their cliff.
ConfigGetMaxSectionLength() {
    return 60000
}

ConfigGetMaxValueLength() {
    return 30000
}

; Prompts are stored one per INI line, so a real newline has to be encoded. The
; original encoding mapped a newline to the two characters \n but left a literal
; backslash untouched, so any prompt containing "\n" decoded into a line break:
; measured, "Save it to C:\new\report.xlsx" came back as
; "Save it to C:<newline>ew\report.xlsx". The shipped default prompts hit this
; too — their instruction text mentions (\n) literally.
;
; Version 2 escapes the backslash as well. Files from older versions carry no
; marker and keep being read with the original rule, so nothing changes for them
; until the next save rewrites the file in the new encoding.
ConfigGetPromptEncodingVersion() {
    return 2
}

ConfigReadPromptEncodingVersion() {
    return ConfigReadNumber("Prompts", "Meta", "PromptEncoding", 1)
}

ConfigEncodePromptText(text) {
    ; Backslashes first, or the "\n" produced below would be escaped in turn.
    encoded := StrReplace(text, "\", "\\")
    encoded := StrReplace(encoded, "`r`n", "\n")
    encoded := StrReplace(encoded, "`n", "\n")
    encoded := StrReplace(encoded, "`r", "\n")
    return encoded
}

ConfigDecodePromptText(encoded, encodingVersion) {
    if (encodingVersion < 2)
        return StrReplace(encoded, "\n", "`n") ; legacy rule, ambiguous by design

    ; One left-to-right pass: a backslash always consumes the character after
    ; it, so "\\n" is a backslash followed by n rather than a line break.
    result := ""
    pos := 1
    length := StrLen(encoded)
    while (pos <= length) {
        ch := SubStr(encoded, pos, 1)
        if (ch == "\" && pos < length) {
            next := SubStr(encoded, pos + 1, 1)
            if (next == "n")
                result .= "`n"
            else if (next == "\")
                result .= "\"
            else
                result .= ch . next ; unrecognized escape: keep it verbatim
            pos += 2
            continue
        }
        result .= ch
        pos++
    }
    return result
}

ConfigBuildPromptSectionText(items) {
    content := ""
    for item in items
        content .= item.Title . "=" . ConfigEncodePromptText(item.Msg) . "`n"
    return content
}

; Returns "" when the slot is safe to write, or a human-readable reason when it
; is not. Callers must refuse the edit rather than write something the reader
; cannot get back intact.
ConfigCheckPromptSlotLimit(items) {
    for item in items {
        ; Measure what actually gets written. Using the old formula here let a
        ; backslash-heavy prompt through: 20,000 backslashes measured as 20,004
        ; but were stored as 40,004 characters and read back truncated.
        encodedLength := StrLen(ConfigEncodePromptText(item.Msg))
        if (encodedLength > ConfigGetMaxValueLength())
            return "One prompt is " . encodedLength . " characters, over the "
                . ConfigGetMaxValueLength() . " character limit for a single prompt.`n`n"
                . "Windows silently cuts a settings value longer than that, so part of "
                . "the text would be lost. Please shorten it."
    }

    length := StrLen(ConfigBuildPromptSectionText(items))
    if (length > ConfigGetMaxSectionLength())
        return "This slot would hold " . length . " characters, over the "
            . ConfigGetMaxSectionLength() . " character limit for one slot.`n`n"
            . "Windows cannot read a settings section that large, and saving it would "
            . "discard every prompt in this slot. Shorten this prompt or move some to another slot."
    return ""
}

; slotNames, when given (a catalog switch), replaces [SlotNames] in the same write.
ConfigWritePromptData(promptData, slotNames := "", expectedFingerprint := "") {
    ; All slots and the marker go in one atomic write (SettingsWriteIniValues),
    ; so a locked or cloud-synced file refuses the save whole instead of keeping
    ; some slots rewritten.
    changes := ConfigBuildPromptChanges(promptData)
    fpScope := (slotNames is Map) ? "PromptsWithSlotNames" : "Prompts"
    if (slotNames is Map)
        changes.Push({ Section: "SlotNames", SectionText: ConfigBuildSlotNamesText(slotNames) })
    return SettingsWriteIniValues(GetConfigPath("Prompts"), changes, ConfigSaveCheck(fpScope, expectedFingerprint),
        ConfigDescribeWritten(fpScope))
}

; The changes that store promptData, shared by the prompt save and catalog files.
ConfigBuildPromptChanges(promptData) {
    ; Validate every slot before writing any of them. Failing half-way used to
    ; leave slots already converted to the new encoding while the marker — written
    ; last — was still missing, so the next read applied the legacy rule and
    ; doubled every backslash, permanently, on the following save.
    loop 10 {
        num := A_Index - 1
        items := (promptData[num].Length > 0) ? promptData[num] : []
        limitWarning := ConfigCheckPromptSlotLimit(items)
        if (limitWarning != "")
            throw Error("Prompt slot " . num . ": " . limitWarning)
    }

    changes := []
    loop 10 {
        num := A_Index - 1
        items := (promptData[num].Length > 0) ? promptData[num] : []
        changes.Push({ Section: "Numpad" . num, SectionText: ConfigBuildPromptSectionText(items) })
    }
    ; Written with the slots: a reader that sees this marker knows every slot
    ; is in the new encoding.
    changes.Push({ Section: "Meta", Key: "PromptEncoding", Value: ConfigGetPromptEncodingVersion() })
    return changes
}

ConfigBuildSlotNamesText(names) {
    content := ""
    loop 10 {
        num := A_Index - 1
        name := names.Has(num) ? ConfigNormalizePromptSlotName(names[num]) : ""
        if (name != "")
            content .= num . "=" . name . "`n"
    }
    return content
}

; Optional names for the ten slots ("1=Outlook"). They live in their own
; [SlotNames] section, so the prompt sections above never carry them and older
; versions, which do not know the section, simply ignore it. Returns a Map of
; slot 0-9 to its name, "" for a slot without one.
ConfigReadPromptSlotNames() {
    names := Map()
    loop 10
        names[A_Index - 1] := ""
    content := ConfigReadSection("Prompts", "SlotNames", "")
    loop parse, content, "`n", "`r" {
        pair := ParseIniKeyValuePairs(A_LoopField)
        if RegExMatch(pair.Key, "^\d$")
            names[Integer(pair.Key)] := ConfigNormalizePromptSlotName(pair.Val)
    }
    return names
}

ConfigGetMaxPromptSlotNameLength() {
    return 20
}

; A name is shown on one line in a dropdown, a menu and a tooltip.
ConfigNormalizePromptSlotName(name) {
    return Trim(RegExReplace(name, "[\r\n\t]+", " "))
}

; Rewrites only [SlotNames], from what is on disk, so a name saved here cannot
; undo one changed in the file meanwhile. An empty name removes the slot's entry.
ConfigWritePromptSlotName(slotNum, name, expectedFingerprint := "") {
    ; Strict: a failed read would otherwise erase every other slot's name.
    read := ConfigReadForSave("SlotNames", ConfigReadPromptSlotNames)
    if (expectedFingerprint != "" && read.Fingerprint !== expectedFingerprint)
        throw ConfigChangedError("The slot names were changed outside this window after they were read.")
    names := read.Data
    names[slotNum] := ConfigNormalizePromptSlotName(name)
    ; Empty text deletes the section rather than leaving an empty header.
    return SettingsWriteIniValues(GetConfigPath("Prompts"), [{ Section: "SlotNames", SectionText: ConfigBuildSlotNamesText(names) }],
        ConfigSaveCheck("SlotNames", read.Fingerprint), ConfigDescribeWritten("SlotNames"))
}
