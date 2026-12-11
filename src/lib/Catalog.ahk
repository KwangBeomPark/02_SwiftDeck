#Requires AutoHotkey v2.0
#Include Config.ahk

; =================================================================================
; Module: Catalog
; Description: Catalogs of prompts and hotstrings someone exported, kept as
;              .swiftdeck files in UserSetting\Catalog\ to browse, add items
;              from, or switch to. A catalog is one INI file holding the same
;              sections as the live prompt and hotstring files ([Meta] carries
;              both PromptEncoding and SchemaVersion), so the same readers and
;              writers serve both. Folders, key remapping and General settings
;              are never part of one.
; Author: KBPark
; =================================================================================

CatalogGetFormatVersion() {
    return 1
}

CatalogGetExtension() {
    return "swiftdeck"
}

CatalogGetFolder() {
    global g_targetFolder
    return g_targetFolder . "Catalog\"
}

; The most a catalog may hold. Reading runs under Critical, so a damaged
; count must not keep the whole app busy reading entries that do not exist.
CatalogGetMaxGroups() {
    return 999
}

CatalogGetMaxHotstrings() {
    return 5000
}

; A file name Windows accepts, from a display name.
CatalogSafeFileName(name, maxLen := 60) {
    name := RegExReplace(name, '[\\/:*?"<>|\x00-\x1F]', "_")
    name := Trim(name, " .")
    if (StrLen(name) > maxLen) {
        name := SubStr(name, 1, maxLen)
        ; Do not keep half of a character that needs two UTF-16 units.
        lastCode := Ord(SubStr(name, -1))
        if (lastCode >= 0xD800 && lastCode <= 0xDBFF)
            name := SubStr(name, 1, -1)
        name := RTrim(name, " .")
    }
    if RegExMatch(name, "i)^(CON|PRN|AUX|NUL|COM[1-9]|LPT[1-9])$")
        name .= "_"
    return (name != "") ? name : "Catalog"
}

; yyyyMMddHHmmss -> yyyy-MM-dd HH:mm, or "" when the stamp is not one.
CatalogFormatDate(stamp) {
    if !RegExMatch(stamp, "^\d{14}$")
        return ""
    try return FormatTime(stamp, "yyyy-MM-dd HH:mm")
    catch
        return ""
}

; One line of a prompt or replacement, for a list column.
CatalogPreviewText(text, maxLength := 70) {
    text := RegExReplace(text, "\R", " ↵ ")
    return (StrLen(text) > maxLength) ? SubStr(text, 1, maxLength) . "…" : text
}

; { Path, Name, Created } for a catalog this version can read, otherwise "".
; Format 1 always records the current prompt encoding and hotstring schema;
; without them the readers would fall back to the legacy rules, which read
; such a file's hotstrings as none and turn "\n" in its prompts into newlines.
CatalogReadInfo(path, parsed := "") {
    if !IsObject(parsed) {
        try parsed := IniParseText(ConfigReadFileText(path))
        catch
            return ""
    }
    format := IniTextReadValue(parsed, "Catalog", "Format", "")
    promptEncoding := IniTextReadValue(parsed, "Meta", "PromptEncoding", "")
    schemaVersion := IniTextReadValue(parsed, "Meta", "SchemaVersion", "")
    if !RegExMatch(format, "^\d{1,3}$") || Integer(format) < 1 || Integer(format) > CatalogGetFormatVersion()
        return ""
    if (promptEncoding != String(ConfigGetPromptEncodingVersion()) || schemaVersion != "4")
        return ""
    SplitPath(path, , , , &baseName)
    name := ""
    try name := HotstringDecodeIniValue(IniTextReadValue(parsed, "Catalog", "Name", ""))
    created := IniTextReadValue(parsed, "Catalog", "Created", "")
    return { Path: path, Name: (Trim(name) != "") ? Trim(name) : baseName, Created: created }
}

; The catalogs in the folder, newest first.
CatalogList(folder := "") {
    if (folder == "")
        folder := CatalogGetFolder()
    entries := []
    if !DirExist(folder)
        return entries
    loop files folder . "*." . CatalogGetExtension(), "F" {
        info := CatalogReadInfo(A_LoopFileFullPath)
        if (info == "")
            continue
        ; Insertion sort: there are a handful of catalogs, not thousands.
        pos := entries.Length + 1
        for idx, entry in entries {
            if (StrCompare(info.Created, entry.Created) > 0
                || (info.Created == entry.Created && StrCompare(info.Name, entry.Name) < 0)) {
                pos := idx
                break
            }
        }
        entries.InsertAt(pos, info)
    }
    return entries
}

; Reads a catalog with the same readers as the live settings:
; { Info, Prompts, SlotNames, Hotstrings }. The readers are pointed at the file
; only while this runs, under Critical, so a hotkey that fires meanwhile cannot
; read the catalog in place of the user's own settings. The header, the size
; check and the content all come from one read of the file, so they cannot
; disagree, and a file that cannot be read raises ConfigReadError.
CatalogRead(path) {
    parsed := IniParseText(ConfigReadFileText(path))
    info := CatalogReadInfo(path, parsed)
    if (info == "")
        throw Error("This file is not a SwiftDeck catalog, or it needs a newer SwiftDeck:`n" . path)
    CatalogCheckSize(parsed)
    content := ConfigReadParsed(Map("Prompts", parsed, "Hotstrings", parsed), CatalogReadSettingsNow)
    catalog := {
        Info: info,
        Prompts: content.Prompts,
        SlotNames: content.SlotNames,
        Hotstrings: content.Hotstrings
    }
    CatalogCheckStorable(catalog)
    return catalog
}

; Refuses counts no real catalog has, before anything loops over them.
CatalogCheckSize(parsed) {
    groupCount := IniTextReadValue(parsed, "Groups", "Count", "0")
    if !RegExMatch(groupCount, "^\d{1,4}$") || Integer(groupCount) > CatalogGetMaxGroups()
        throw Error("This catalog lists more hotstring groups than SwiftDeck reads (" . CatalogGetMaxGroups() . ").")
    total := 0
    loop Integer(groupCount) {
        groupNo := Format("{:03}", A_Index)
        groupId := IniTextReadValue(parsed, "Groups", "Group" . groupNo . "Id", "Group" . groupNo)
        itemCount := IniTextReadValue(parsed, groupId, "ItemCount", "0")
        if !RegExMatch(itemCount, "^\d{1,5}$")
            throw Error("This catalog has an unreadable hotstring count in " . groupId . ".")
        total += Integer(itemCount)
        if (total > CatalogGetMaxHotstrings())
            throw Error("This catalog holds more hotstrings than SwiftDeck reads (" . CatalogGetMaxHotstrings() . ").")
    }
}

; What is applied from a catalog goes through the same savers as an edit, so
; anything those would refuse is refused here, before the user picks from it.
CatalogCheckStorable(catalog) {
    loop 10 {
        for item in catalog.Prompts[A_Index - 1] {
            if !IsPlainIniKeySafe(item.Title)
                throw Error("This catalog has a prompt title SwiftDeck cannot store: " . item.Title)
        }
    }
    ConfigBuildPromptChanges(catalog.Prompts)
    ConfigBuildHotstringChanges(catalog.Hotstrings.Data, catalog.Hotstrings.GroupOrder)
}

CatalogCheckDataSize(hotstringData, subject := "This catalog") {
    groupCount := 0
    for groupSection in hotstringData.GroupOrder {
        if hotstringData.Data.Has(groupSection)
            groupCount++
    }
    if (groupCount > CatalogGetMaxGroups())
        throw Error(subject . " lists more hotstring groups than SwiftDeck writes (" . CatalogGetMaxGroups() . ").")
    total := 0
    for groupSection in hotstringData.GroupOrder {
        if !hotstringData.Data.Has(groupSection)
            continue
        for item in hotstringData.Data[groupSection] {
            if (Trim(item.Key) != "" && Trim(item.Val) != "") {
                total++
                if (total > CatalogGetMaxHotstrings())
                    throw Error(subject . " holds more hotstrings than SwiftDeck writes (" . CatalogGetMaxHotstrings() . ").")
            }
        }
    }
}

; Writes a catalog in one atomic write, replacing any file at path whole.
; The data is checked by the same rules as a save of the live settings.
CatalogWrite(path, name, promptData, slotNames, hotstringData, sizeSubject := "This catalog") {
    CatalogCheckDataSize(hotstringData, sizeSubject)
    changes := [{ ClearSectionsExcept: [] }]
    changes.Push({ Section: "Catalog", Key: "Format", Value: String(CatalogGetFormatVersion()) })
    changes.Push({ Section: "Catalog", Key: "Name", Value: HotstringEncodeIniValue(Trim(name)) })
    changes.Push({ Section: "Catalog", Key: "Created", Value: A_Now })
    for change in ConfigBuildPromptChanges(promptData)
        changes.Push(change)
    changes.Push({ Section: "SlotNames", SectionText: ConfigBuildSlotNamesText(slotNames) })
    for change in ConfigBuildHotstringChanges(hotstringData.Data, hotstringData.GroupOrder)
        changes.Push(change)
    SettingsWriteIniValues(path, changes)
}

; Saves the user's current prompts and hotstrings as a catalog in the folder,
; which is what makes a switch reversible. It never replaces a catalog: a name
; already taken gets " (2)", " (3)" and so on. Returns { Path, Name }.
CatalogSaveCurrent(name, snapshot := "") {
    current := IsObject(snapshot) ? snapshot : CatalogReadCurrentSettings()
    folder := CatalogGetFolder()
    ConfigEnsureDir(folder)
    finalName := name
    loop {
        if (A_Index == 1) {
            fileStem := CatalogSafeFileName(finalName)
        } else {
            suffix := " (" . A_Index . ")"
            finalName := name . suffix
            if (StrLen(CatalogSafeFileName(name)) + StrLen(suffix) <= 60)
                fileStem := CatalogSafeFileName(finalName)
            else
                fileStem := CatalogSafeFileName(name, Max(1, 60 - StrLen(suffix))) . suffix
        }
        path := folder . fileStem . "." . CatalogGetExtension()
        if !FileExist(path)
            break
    }
    CatalogWrite(path, finalName, current.Prompts, current.SlotNames, current.Hotstrings, "Your current settings")
    return { Path: path, Name: finalName }
}

; Prompts, slot names and hotstrings from whatever the readers point at: the
; user's files, or a catalog while CatalogRead redirects them.
CatalogReadSettingsNow() {
    return { Prompts: ConfigReadPromptData(), SlotNames: ConfigReadPromptSlotNames(), Hotstrings: ConfigReadHotstringData() }
}

; The user's own prompts, slot names and hotstrings, read strictly: a file that
; cannot be read raises ConfigReadError instead of passing for empty, which a
; backup, an add or a switch would then save.
CatalogReadCurrentSettings() {
    return ConfigReadStrict(["Prompts", "Hotstrings"], CatalogReadSettingsNow)
}

; Same strict snapshot together with save fingerprints so callers can guard
; subsequent writes and rollbacks without re-reading shared files.
CatalogReadCurrentForSave() {
    promptsParsed := IniParseText(ConfigReadFileText(GetConfigPath("Prompts")))
    hotstringsParsed := IniParseText(ConfigReadFileText(GetConfigPath("Hotstrings")))
    content := ConfigReadParsed(Map("Prompts", promptsParsed, "Hotstrings", hotstringsParsed), CatalogReadSettingsNow)
    return {
        Prompts: content.Prompts,
        SlotNames: content.SlotNames,
        Hotstrings: content.Hotstrings,
        PromptsFingerprint: ConfigListFingerprint(promptsParsed, "Prompts"),
        PromptsWithSlotNamesFingerprint: ConfigListFingerprint(promptsParsed, "PromptsWithSlotNames"),
        HotstringsFingerprint: ConfigListFingerprint(hotstringsParsed, "Hotstrings")
    }
}

; Where an imported file is kept: its own name, with the catalog extension.
CatalogImportTarget(sourcePath) {
    SplitPath(sourcePath, , , , &baseName)
    return CatalogGetFolder() . CatalogSafeFileName(baseName) . "." . CatalogGetExtension()
}

; Copies a received catalog into a sibling temp file first, validates that copy
; whole with CatalogRead, and commits atomically so a damaged, foreign, or
; mid-sync modified source can never corrupt or bypass validation.
CatalogImport(sourcePath, targetPath) {
    if (StrLower(sourcePath) == StrLower(targetPath)) {
        CatalogRead(sourcePath)
        return targetPath
    }
    SplitPath(targetPath, , &targetDir)
    ConfigEnsureDir(targetDir)
    temp := SettingsTempPath(targetPath, "import")
    try {
        FileCopy(sourcePath, temp, false)
        try FileSetAttrib("-R", temp)
        if !ConfigFilesHaveSameBytes(sourcePath, temp)
            throw Error("Cannot verify imported catalog copy: " . sourcePath)
        CatalogRead(temp)
        SettingsCommitTemp(temp, targetPath)
    } finally {
        if FileExist(temp)
            try FileDelete(temp)
    }
    return targetPath
}

; The part of the user's settings to export: only the slots and groups picked.
; slots: Map of slot number -> true; sections: Map of group section -> true.
CatalogSelectForExport(promptData, slotNames, hotstringData, slots, sections) {
    prompts := Map()
    names := Map()
    loop 10 {
        num := A_Index - 1
        picked := slots.Has(num) && slots[num]
        prompts[num] := picked ? promptData[num].Clone() : []
        names[num] := picked ? slotNames[num] : ""
    }
    data := Map()
    order := []
    for section in hotstringData.GroupOrder {
        if (sections.Has(section) && sections[section] && hotstringData.Data.Has(section)) {
            data[section] := hotstringData.Data[section].Clone()
            order.Push(section)
        }
    }
    return { Prompts: prompts, SlotNames: names, Hotstrings: { Data: data, GroupOrder: order } }
}

; Adds catalog items to a copy of the user's settings. Nothing is written and
; the inputs are not changed. picks: { Kind: "Prompt", Slot, Index } or
; { Kind: "Hotstring", Section, Index }. promptSlot: -1 keeps each prompt's
; catalog slot, 0-9 puts them all in that slot. A hotstring whose trigger the
; user already has, in any group, is skipped: the user's own stays. A group
; goes into the user's group of the same name, typed or menu-only alike, since
; the Hotstrings tab cannot tell two groups of one name apart.
CatalogPlanAdd(myPrompts, myHotstrings, catalog, picks, promptSlot := -1) {
    prompts := Map()
    loop 10
        prompts[A_Index - 1] := myPrompts[A_Index - 1].Clone()
    data := Map()
    for section, items in myHotstrings.Data
        data[section] := items.Clone()
    order := myHotstrings.GroupOrder.Clone()

    owned := Map()
    owned.CaseSense := false  ; hotstring triggers ignore case
    groupByName := Map()
    groupByName.CaseSense := false
    for section in order {
        if data.Has(section) {
            groupByName[HotstringGetRuntimeGroupName(section)] := section
            for item in data[section]
                owned[Trim(item.Key)] := true
        }
    }

    plan := { Prompts: prompts, Hotstrings: { Data: data, GroupOrder: order },
        AddedPrompts: 0, AddedHotstrings: 0, Skipped: [] }
    for pick in picks {
        if (pick.Kind == "Prompt") {
            source := catalog.Prompts[pick.Slot][pick.Index]
            slot := (promptSlot >= 0 && promptSlot <= 9) ? promptSlot : pick.Slot
            prompts[slot].Push({ Title: source.Title, Msg: source.Msg })
            plan.AddedPrompts++
        } else {
            source := catalog.Hotstrings.Data[pick.Section][pick.Index]
            trigger := Trim(source.Key)
            if owned.Has(trigger) {
                plan.Skipped.Push(trigger)
                continue
            }
            groupName := HotstringGetRuntimeGroupName(pick.Section)
            section := groupByName.Has(groupName) ? groupByName[groupName] : pick.Section
            if !data.Has(section) {
                data[section] := []
                order.Push(section)
                groupByName[groupName] := section
            }
            data[section].Push({ Key: source.Key, Val: source.Val, Mode: HotstringGetMode(source) })
            owned[trigger] := true
            plan.AddedHotstrings++
        }
    }
    return plan
}
