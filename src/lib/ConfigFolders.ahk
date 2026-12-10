#Requires AutoHotkey v2.0

ConfigReadFolderItems() {
    items := []
    content := ConfigReadSection("Folders", "FolderMenu", "")

    if (content != "") {
        loop parse, content, "`n", "`r" {
            pair := ParseIniKeyValuePairs(A_LoopField)
            if (pair.Key != "")
                items.Push({ Name: pair.Key, Path: pair.Val })
        }
    }

    return items
}

; expectedFingerprint: see ConfigCheckUnchanged; "" skips the check.
ConfigWriteFolderItems(items, expectedFingerprint := "") {
    content := ""
    for item in items {
        content .= item.Name . "=" . item.Path . "`n"
    }
    return SettingsWriteIniValues(GetConfigPath("Folders"), [{ Section: "FolderMenu", SectionText: content }],
        ConfigSaveCheck("Folders", expectedFingerprint), ConfigDescribeWritten("Folders"))
}
