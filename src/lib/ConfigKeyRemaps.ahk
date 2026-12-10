#Requires AutoHotkey v2.0

ConfigReadKeyRemaps() {
    remaps := []
    content := ConfigReadSection("KeyRemaps", "Remaps", "")

    if (content != "") {
        loop parse, content, "`n", "`r" {
            pair := ParseIniKeyValuePairs(A_LoopField)
            if (pair.Key != "")
                remaps.Push({ Src: pair.Key, Dst: pair.Val })
        }
    }

    return remaps
}

ConfigWriteKeyRemaps(remaps, expectedFingerprint := "") {
    content := ""
    for item in remaps {
        content .= item.Src . "=" . item.Dst . "`n"
    }
    return SettingsWriteIniValues(GetConfigPath("KeyRemaps"), [{ Section: "Remaps", SectionText: content }],
        ConfigSaveCheck("KeyRemaps", expectedFingerprint), ConfigDescribeWritten("KeyRemaps"))
}
