#Requires AutoHotkey v2.0

; The measured point where storage stops working: 32,767 encoded characters read
; back intact, 32,768 makes the whole entry disappear, and 33,000 comes back as
; 232 characters — Windows wraps rather than truncating, and the next save writes
; the remnant.
ConfigGetHotstringValueCeiling() {
    return 32767
}

; What the editor asks of new text: the same conservative limit prompts use, so
; there is headroom rather than a value sitting one character from the cliff.
; Length is measured after encoding, because that is what gets stored — every
; line break costs 6 characters as %0D%0A, so a pasted block well under the raw
; limit can still cross it.
ConfigCheckHotstringValueLimit(text) {
    encodedLength := StrLen(HotstringEncodeIniValue(text))
    if (encodedLength <= ConfigGetMaxValueLength())
        return ""
    return "This replacement text is " . encodedLength . " characters once stored, over the "
        . ConfigGetMaxValueLength() . " character limit.`n`n"
        . "Windows cannot store a settings value that large, and saving it would "
        . "discard this entry entirely. Please shorten it."
}

; What the writer refuses. This is the hard ceiling, not the editor's limit: an
; entry saved by an earlier build can sit between the two, and it still stores
; and reads back correctly — refusing it here would lock that user out of saving
; any hotstring change at all.
ConfigCheckHotstringValueStorable(text) {
    encodedLength := StrLen(HotstringEncodeIniValue(text))
    if (encodedLength <= ConfigGetHotstringValueCeiling())
        return ""
    return "This replacement text is " . encodedLength . " characters once stored, over the "
        . ConfigGetHotstringValueCeiling() . " characters Windows can hold in one settings value."
}

ConfigReadHotstringData() {
    schemaVer := ConfigReadValue("Hotstrings", "Meta", "SchemaVersion", "1")
    if (schemaVer == "4")
        return ConfigReadHotstringDataV4()
    return ConfigReadHotstringDataLegacy()
}

; The most groups, and items in one group, a reader will walk. The counts come
; from the file, and one damaged number (ItemCount=999999999) would otherwise
; keep the reader busy for minutes, under Critical in a strict read, with the
; app unresponsive. Far above anything SwiftDeck writes; reading up to the cap
; still finds every real entry, and the next save writes the true counts.
ConfigGetMaxHotstringGroups() {
    return 999
}

ConfigGetMaxHotstringItemsPerGroup() {
    return 9999
}

ConfigReadHotstringDataV4() {
    localData := Map()
    groupOrder := []
    groupCount := Min(ConfigReadIntegerValue("Hotstrings", "Groups", "Count", 0), ConfigGetMaxHotstringGroups())

    loop groupCount {
        groupNo := Format("{:03}", A_Index)
        groupId := ConfigReadValue("Hotstrings", "Groups", "Group" . groupNo . "Id", "Group" . groupNo)
        groupType := ConfigReadValue("Hotstrings", "Groups", "Group" . groupNo . "Type", "Space")
        groupName := ConfigReadValue("Hotstrings", "Groups", "Group" . groupNo . "Name", "Default")
        decodedName := HotstringDecodeIniValue(groupName)
        groupSection := HotstringMakeRuntimeSection(groupType, decodedName)

        if (localData.Has(groupSection)) {
            groupSection := HotstringMakeRuntimeSection(groupType, decodedName . "_" . groupId)
            suffix := 2
            while (localData.Has(groupSection)) {
                groupSection := HotstringMakeRuntimeSection(groupType, decodedName . "_" . groupId . "_" . suffix)
                suffix++
            }
        }

        localData[groupSection] := []
        groupOrder.Push(groupSection)

        itemCount := Min(ConfigReadIntegerValue("Hotstrings", groupId, "ItemCount", 0), ConfigGetMaxHotstringItemsPerGroup())
        loop itemCount {
            itemNo := Format("{:03}", A_Index)
            triggerText := HotstringDecodeIniValue(ConfigReadValue("Hotstrings", groupId, "Item" . itemNo . "Key", ""))
            replacementText := HotstringDecodeIniValue(ConfigReadValue("Hotstrings", groupId, "Item" . itemNo . "Val", ""))
            triggerMode := HotstringNormalizeMode(ConfigReadValue("Hotstrings", groupId, "Item" . itemNo . "Mode", ""))
            if (triggerText != "" && replacementText != "") {
                localData[groupSection].Push({ Key: triggerText, Val: replacementText, Mode: triggerMode })
            }
        }
    }

    if (localData.Count == 0) {
        localData["Group_Space_Default"] := []
        groupOrder.Push("Group_Space_Default")
    }

    return { Data: localData, GroupOrder: groupOrder }
}

ConfigReadHotstringDataLegacy() {
    localData := Map()
    groupOrder := []
    discoveredOrder := []
    legacySectionMap := Map()
    sections := ConfigReadSections("Hotstrings")

    if (sections != "") {
        loop parse, sections, "`n", "`r" {
            legacySectionName := Trim(A_LoopField)
            if (legacySectionName == "" || legacySectionName == "Meta" || legacySectionName == "GroupOrder")
                continue

            runtimeSection := HotstringMapLegacySection(legacySectionName)
            if (runtimeSection == "")
                continue

            legacySectionMap[legacySectionName] := runtimeSection
            if (!localData.Has(runtimeSection)) {
                localData[runtimeSection] := []
                discoveredOrder.Push(runtimeSection)
            }

            content := ConfigReadSection("Hotstrings", legacySectionName, "")
            if (content != "") {
                loop parse, content, "`n", "`r" {
                    pair := ParseIniKeyValuePairs(A_LoopField)
                    if (pair.Key != "" && pair.Val != "") {
                        fixed := FixIniSpecialChars(pair.Key, pair.Val)
                        localData[runtimeSection].Push({ Key: fixed.Key, Val: StrReplace(fixed.Val, "\n", "`n") })
                    }
                }
            }
        }
    }

    savedOrder := ConfigReadValue("Hotstrings", "GroupOrder", "Order", "")
    if (savedOrder != "") {
        loop parse, savedOrder, "," {
            oldSecName := Trim(A_LoopField)
            if (oldSecName == "")
                continue
            groupSection := legacySectionMap.Has(oldSecName) ? legacySectionMap[oldSecName] : HotstringMapLegacySection(oldSecName)
            if (groupSection != "" && localData.Has(groupSection) && !ArrayContains(groupOrder, groupSection))
                groupOrder.Push(groupSection)
        }
    }

    for groupSection in discoveredOrder {
        if !ArrayContains(groupOrder, groupSection)
            groupOrder.Push(groupSection)
    }

    if (localData.Count == 0) {
        localData["Group_Space_Default"] := []
        groupOrder.Push("Group_Space_Default")
    }

    return { Data: localData, GroupOrder: groupOrder }
}

ConfigWriteHotstringData(localData, groupOrder, expectedFingerprint := "") {
    ; Every section is replaced in one atomic write (SettingsWriteIniValues), so
    ; a failure cannot leave the old groups deleted and the new ones unwritten.
    changes := [{ ClearSectionsExcept: ["Meta"] }]
    for change in ConfigBuildHotstringChanges(localData, groupOrder)
        changes.Push(change)
    return SettingsWriteIniValues(GetConfigPath("Hotstrings"), changes, ConfigSaveCheck("Hotstrings", expectedFingerprint),
        ConfigDescribeWritten("Hotstrings"))
}

; The sections that store the groups, shared by the hotstring save and catalog
; files. Sections the data no longer holds are the caller's to clear.
ConfigBuildHotstringChanges(localData, groupOrder) {
    ; Check every item before the file is touched, so an over-long entry is
    ; refused outright instead of being written and read back mangled.
    for groupSection in groupOrder {
        if !localData.Has(groupSection)
            continue
        for item in localData[groupSection] {
            reason := ConfigCheckHotstringValueStorable(Trim(item.Val))
            if (reason != "")
                throw Error("Hotstring '" . Trim(item.Key) . "': " . reason)
        }
    }

    changes := [{ Section: "Meta", Key: "SchemaVersion", Value: "4" }]

    groupDefs := []
    for groupSection in groupOrder {
        if !localData.Has(groupSection)
            continue

        groupType := HotstringGetRuntimeGroupType(groupSection)
        groupName := HotstringGetRuntimeGroupName(groupSection)
        if (groupName == "")
            groupName := "Default"

        itemCount := 0
        itemContent := ""
        for item in localData[groupSection] {
            triggerText := Trim(item.Key)
            replacementText := Trim(item.Val)
            if (triggerText == "" || replacementText == "")
                continue
            itemCount++
            itemNo := Format("{:03}", itemCount)
            itemContent .= "Item" . itemNo . "Key=" . HotstringEncodeIniValue(triggerText) . "`n"
            itemContent .= "Item" . itemNo . "Val=" . HotstringEncodeIniValue(replacementText) . "`n"
            triggerMode := HotstringGetMode(item)
            if (triggerMode != "")
                itemContent .= "Item" . itemNo . "Mode=" . triggerMode . "`n"
        }
        groupDefs.Push({ Type: groupType, Name: groupName, ItemContent: "ItemCount=" . itemCount . "`n" . itemContent })
    }

    if (groupDefs.Length == 0)
        groupDefs.Push({ Type: "Space", Name: "Default", ItemContent: "ItemCount=0`n" })

    groupsContent := "Count=" . groupDefs.Length . "`n"
    for idx, groupDef in groupDefs {
        groupNo := Format("{:03}", idx)
        groupId := "Group" . groupNo
        groupsContent .= "Group" . groupNo . "Id=" . groupId . "`n"
        groupsContent .= "Group" . groupNo . "Type=" . groupDef.Type . "`n"
        groupsContent .= "Group" . groupNo . "Name=" . HotstringEncodeIniValue(groupDef.Name) . "`n"
        changes.Push({ Section: groupId, SectionText: groupDef.ItemContent })
    }
    changes.Push({ Section: "Groups", SectionText: groupsContent })
    return changes
}

HotstringMapLegacySection(sectionName) {
    if (SubStr(sectionName, 1, 12) == "Group_Space_")
        return sectionName
    if (SubStr(sectionName, 1, 11) == "Group_Menu_")
        return sectionName
    if (SubStr(sectionName, 1, 11) == "Group_Auto_")
        return "Group_Space_" . SubStr(sectionName, 12)
    if (SubStr(sectionName, 1, 6) == "Group_")
        return "Group_Space_" . SubStr(sectionName, 7)
    if (sectionName == "AutoReplace" || sectionName == "SpaceReplace")
        return "Group_Space_Default"
    return ""
}

; An item's trigger mode is stored as ItemNNNMode, and only when it is not the
; plain default. A mode this version does not know is kept as written so that
; saving here does not drop what a newer version set, but it registers plain.
HotstringNormalizeMode(mode) {
    mode := Trim(mode)
    return RegExMatch(mode, "^[A-Za-z][A-Za-z0-9]{0,31}$") ? mode : ""
}

; Items from a file written before modes existed, or from the legacy reader,
; have no Mode property and keep the plain behavior.
HotstringGetMode(item) {
    return item.HasOwnProp("Mode") ? HotstringNormalizeMode(item.Mode) : ""
}

HotstringIsInWord(item) {
    return HotstringGetMode(item) = "InWord"
}

HotstringMakeRuntimeSection(groupType, groupName) {
    normalizedType := (StrLower(Trim(groupType)) == "menu") ? "Menu" : "Space"
    normalizedName := Trim(groupName)
    if (normalizedName == "")
        normalizedName := "Default"
    return "Group_" . normalizedType . "_" . normalizedName
}

HotstringGetRuntimeGroupType(groupSection) {
    if (SubStr(groupSection, 1, 11) == "Group_Menu_")
        return "Menu"
    return "Space"
}

HotstringGetRuntimeGroupName(groupSection) {
    if (SubStr(groupSection, 1, 12) == "Group_Space_")
        return SubStr(groupSection, 13)
    if (SubStr(groupSection, 1, 11) == "Group_Menu_")
        return SubStr(groupSection, 12)
    return groupSection
}

; Hotstring values are read back one key at a time, and Windows strips a matched
; surrounding pair of quotes — double or single — from a key-mode read. Measured:
; "As discussed" comes back as As discussed and '확인' as 확인, and the next save
; then writes the stripped text, so the quotes are gone for good. A quote inside
; the text (say "hi" now, it's fine) is untouched, and only this codec is
; exposed: folders, prompts and key remaps are read in section mode, which
; returns the raw line.
; "%" is encoded first, so no escape sequence here can be produced by accident.
HotstringEncodeIniValue(value) {
    value := StrReplace(value, "%", "%25")
    value := StrReplace(value, '"', "%22")
    value := StrReplace(value, "'", "%27")
    value := StrReplace(value, "`r", "%0D")
    value := StrReplace(value, "`n", "%0A")
    return value
}

; Mirror image: "%25" must be decoded last, or it would revive the escapes above.
HotstringDecodeIniValue(value) {
    value := StrReplace(value, "%0D", "`r")
    value := StrReplace(value, "%0A", "`n")
    value := StrReplace(value, "%22", '"')
    value := StrReplace(value, "%27", "'")
    value := StrReplace(value, "%25", "%")
    return value
}

; How many hotstrings a read actually produced, across every group.
ConfigCountHotstringItems(hotstringData) {
    total := 0
    for groupSection in hotstringData.GroupOrder {
        if hotstringData.Data.Has(groupSection)
            total += hotstringData.Data[groupSection].Length
    }
    return total
}

ConfigCountHotstrings() {
    counts := { Space: 0, Menu: 0, Total: 0 }
    hotstringData := ConfigReadHotstringData()
    for groupSection in hotstringData.GroupOrder {
        if !hotstringData.Data.Has(groupSection)
            continue
        itemCount := hotstringData.Data[groupSection].Length
        if (HotstringGetRuntimeGroupType(groupSection) == "Menu")
            counts.Menu += itemCount
        else
            counts.Space += itemCount
        counts.Total += itemCount
    }
    return counts
}
