#Requires AutoHotkey v2.0

; =============================================================================
; --- Config File Initialization & Management ---
; =============================================================================

ConfigGetManagedFiles() {
    global g_targetFolder, CONFIG_FILE

    folderFile := "App02_01FavFolderSetting_v2_DoNotDelete.ini"
    promptFile := "App02_02HotkeySetting_v2_DoNotDelete.ini"
    hotstringFile := "App02_03HotstringSetting_DoNotDelete.ini"
    keyRemapFile := "App02_04KeyRemap_DoNotDelete.ini"
    SplitPath(CONFIG_FILE, &localFile)

    return [
        {
            CanonicalName: "Folders",
            Aliases: ["Settings", "Folders", "Favorites"],
            FileName: folderFile,
            Path: g_targetFolder . folderFile,
            ResetTarget: "Favorites",
            RequiredBackup: true
        },
        {
            CanonicalName: "Prompts",
            Aliases: ["Prompts", "Hotkeys"],
            FileName: promptFile,
            Path: g_targetFolder . promptFile,
            ResetTarget: "Prompts",
            RequiredBackup: true
        },
        {
            CanonicalName: "Hotstrings",
            Aliases: ["Hotstrings"],
            FileName: hotstringFile,
            Path: g_targetFolder . hotstringFile,
            ResetTarget: "Hotstrings",
            RequiredBackup: true
        },
        {
            CanonicalName: "KeyRemaps",
            Aliases: ["KeyRemaps", "Key Remaps"],
            FileName: keyRemapFile,
            Path: g_targetFolder . keyRemapFile,
            ResetTarget: "Key Remaps",
            RequiredBackup: false
        },
        {
            CanonicalName: "LocalSettings",
            Aliases: ["LocalSettings"],
            FileName: localFile,
            Path: CONFIG_FILE,
            ResetTarget: "General",
            RequiredBackup: false
        }
    ]
}

ConfigGetSettingsFolder() {
    global g_targetFolder
    return g_targetFolder
}

; Where unexpected errors are recorded so a user can report them without having
; to reproduce the raw AutoHotkey dialog.
ConfigGetErrorLogPath() {
    return ConfigGetSettingsFolder() . "SwiftDeck-error.log"
}

ConfigGetDefaultText(canonicalName) {
    switch canonicalName {
        case "Folders":
            return GetDefaultFolderData()
        case "Prompts":
            return GetDefaultHotkeyData()
        case "Hotstrings":
            return GetDefaultHotstringData()
        case "KeyRemaps":
            return GetDefaultKeyRemapData()
        case "LocalSettings":
            return "[Shortcuts]`nMainHotkey=F1`nPromptModifier=#`nPromptUseNumpad=1`nEmojiHotkey=^#Space`nExitHotkey=^#Escape`n[General]`n"
        default:
            throw Error("Unknown default config: " . canonicalName)
    }
}

ConfigManagedFileMatches(fileDef, configName) {
    for aliasName in fileDef.Aliases {
        if (aliasName == configName)
            return true
    }
    return false
}

ConfigGetManagedFile(configName) {
    for fileDef in ConfigGetManagedFiles() {
        if ConfigManagedFileMatches(fileDef, configName)
            return fileDef
    }
    throw Error("Unknown config file: " . configName)
}

ConfigIsFirstRun() {
    return !FileExist(GetConfigPath("Folders"))
}

ConfigFilesHaveSameBytes(firstPath, secondPath) {
    first := FileRead(firstPath, "RAW")
    second := FileRead(secondPath, "RAW")
    return first.Size == second.Size && (first.Size == 0 || DllCall("ntdll\RtlCompareMemory", "ptr", first.Ptr, "ptr", second.Ptr, "uptr", first.Size, "uptr") == first.Size)
}

ConfigMigrateLegacySettings(legacyRoots) {
    global g_targetFolder
    marker := g_targetFolder ".legacy-files-migrated"
    if InStr(FileExist(marker), "D")
        throw Error("A directory occupies the migration marker.")
    if FileExist(marker)
        return false
    ConfigEnsureDir(g_targetFolder)
    for fileDef in ConfigGetManagedFiles() {
        if fileDef.CanonicalName == "LocalSettings"
            continue
        if FileExist(fileDef.Path) {
            if InStr(FileExist(fileDef.Path), "D")
                throw Error("A directory occupies a settings file: " fileDef.FileName)
            continue
        }
        for legacyRoot in legacyRoots {
            source := RTrim(legacyRoot, "\") "\" fileDef.FileName
            if !FileExist(source)
                continue
            temp := SettingsTempPath(fileDef.Path)
            try {
                FileCopy(source, temp, false)
                if !ConfigFilesHaveSameBytes(source, temp)
                    throw Error("Legacy settings copy failed validation: " fileDef.FileName)
                if IniRead(temp) == ""
                    throw Error("Legacy settings are not a readable INI file: " fileDef.FileName)
                if !DllCall("MoveFileExW", "str", temp, "str", fileDef.Path, "uint", 8) {
                    if !FileExist(fileDef.Path)
                        throw OSError()
                }
            } finally {
                if FileExist(temp)
                    try FileDelete(temp)
            }
            break
        }
    }
    SettingsWriteText(marker, "Legacy copies verified; original Roaming files retained.`n", "UTF-8")
    return true
}

ConfigMigrateLegacyAppSettings(overwrite := false) {
    global CONFIG_FILE
    changes := []
    missing := Chr(0x1F)
    for key in ["MainHotkey", "PromptModifier", "PromptUseNumpad", "EmojiHotkey", "ExitHotkey"] {
        if !overwrite && IniRead(CONFIG_FILE, "Shortcuts", key, missing) != missing
            continue
        value := ConfigReadValue("Settings", "Settings", key, missing)
        if value != missing
            changes.Push({Section: "Shortcuts", Key: key, Value: value})
    }
    if changes.Length
        SettingsWriteIniValues(CONFIG_FILE, changes)
}

InitializeAllConfigs() {
    for fileDef in ConfigGetManagedFiles() {
        InitializeConfig(fileDef.FileName, ConfigGetDefaultText(fileDef.CanonicalName))
    }
}

InitializeConfig(fileName, defaultText) {
    global g_targetFolder

    ConfigEnsureDir(g_targetFolder)

    targetFile := g_targetFolder . fileName

    if (FileExist(targetFile)) {
        return
    }

    try {
        ; Create only: a file a sync client brings back meanwhile is kept.
        ConfigWriteTextFileSafely(targetFile, defaultText, "UTF-16", true)
    } catch Error as err {
        ; Only "the file already exists" means a sync client won the race and
        ; its file is kept; any other failure is still reported.
        arrived := FileExist(targetFile)
        if (err is OSError && (err.Number == 80 || err.Number == 183) && arrived != "" && !InStr(arrived, "D"))
            return
        MsgBox("⚠️ Cannot create file in the target drive.`n`nPath: " . targetFile . "`n`nError: " . err.Message, "Error", 262160)
    }
}

; How many dated backup generations to retain alongside the latest .bak.
ConfigGetBackupGenerationCount() {
    return 5
}

; The .bak is refreshed from the live settings on every start. On its own that
; means corrupted settings plus one restart overwrites the only good copy, so
; keep the outgoing .bak under a dated name first. One generation per calendar
; day, so frequent restarts do not churn the history.
ConfigPreserveBackupGeneration(backupPath) {
    if !FileExist(backupPath)
        return
    SplitPath(backupPath, &fileName, &dirPath)
    historyPath := dirPath . "\" . fileName . "." . FormatTime(A_Now, "yyyyMMdd")
    if FileExist(historyPath)
        return ; today's generation is already captured
    try {
        FileCopy(backupPath, historyPath, false)
        ConfigPruneBackupGenerations(dirPath, fileName)
    }
}

ConfigPruneBackupGenerations(dirPath, fileName) {
    paths := ""
    loop files dirPath . "\" . fileName . ".*", "F" {
        if RegExMatch(A_LoopFileName, "\.\d{8}$")
            paths .= A_LoopFileFullPath . "`n"
    }
    if (paths == "")
        return

    ; The names end in a yyyyMMdd stamp, so a reverse sort puts newest first.
    kept := 0
    loop parse, Sort(RTrim(paths, "`n"), "R"), "`n" {
        kept++
        if (kept > ConfigGetBackupGenerationCount())
            try FileDelete(A_LoopField)
    }
}

BackupConfigs(showMsg := false) {
    global g_targetFolder
    backupDir := g_targetFolder . "Backups\"

    try {
        ; Inside the try: creating the backup folder can fail on its own (a file
        ; already occupying that name, a read-only or full drive), and the caller
        ; should get the same handled message as a failed copy.
        ConfigEnsureDir(backupDir)
        for fileDef in ConfigGetManagedFiles() {
            if (fileDef.RequiredBackup || FileExist(fileDef.Path)) {
                backupPath := ConfigGetBackupPath(backupDir, fileDef.Path)
                ConfigPreserveBackupGeneration(backupPath)
                FileCopy(fileDef.Path, backupPath, true)
            }
        }
        if (showMsg)
            MsgBox("✅ Settings have been backed up successfully.", "Backup Complete", 262208)
    } catch Error as err {
        if (showMsg)
            MsgBox("❌ Settings backup failed. Your saved files are unchanged.`n`n" err.Message, "Backup Failed", 262160)
        else
            throw err
    }
}

ConfigIsStartupEnabled() {
    return (FileExist(A_Startup . "\SwiftDeck.lnk")
        || FileExist(A_Startup . "\FolderHotKey.lnk")) ? 1 : 0
}

ConfigSetStartupEnabled(enabled, showMsg := true) {
    startupLnk := A_Startup . "\SwiftDeck.lnk"
    legacyLnk := A_Startup . "\FolderHotKey.lnk"

    try {
        CleanLegacyShortcuts()
        if (enabled) {
            pendingLnk := A_Startup . "\SwiftDeck.pending." . A_TickCount . ".lnk"
            try {
                FileCreateShortcut(A_ScriptFullPath, pendingLnk, A_ScriptDir)
                if !FileExist(pendingLnk)
                    throw Error("The startup shortcut could not be verified.")
                FileMove(pendingLnk, startupLnk, true)
            } finally {
                if FileExist(pendingLnk)
                    try FileDelete(pendingLnk)
            }

            if FileExist(legacyLnk)
                FileDelete(legacyLnk)
            if !FileExist(startupLnk)
                throw Error("The startup shortcut is missing after registration.")

            SafeWriteLocalSetting("1", "RunAtStartup")

            if (showMsg)
                MsgBox("🚀 Auto-Start is enabled.`nSwiftDeck will run automatically when Windows starts.", "Startup Registration", 262208)
        } else {
            hadShortcut := FileExist(startupLnk) || FileExist(legacyLnk)
            if FileExist(startupLnk)
                FileDelete(startupLnk)
            if FileExist(legacyLnk)
                FileDelete(legacyLnk)
            if ConfigIsStartupEnabled()
                throw Error("A startup shortcut could not be removed.")

            SafeWriteLocalSetting("0", "RunAtStartup")

            if (showMsg) {
                msg := hadShortcut
                    ? "🗑️ Auto-Start is disabled.`nThe shortcut was removed from the Startup folder."
                    : "ℹ️ Auto-Start is already disabled."
                MsgBox(msg, "Startup Status", 262208)
            }
        }
        return true
    } catch Error as err {
        if (showMsg) {
            actionLabel := enabled ? "enable" : "disable"
            MsgBox("❌ Failed to " . actionLabel . " Auto-Start.`n`nError: " . err.Message, "Startup Error", 262160)
        }
        return false
    }
}

RestoreConfigs() {
    global g_targetFolder
    backupDir := g_targetFolder . "Backups\"
    managedFiles := ConfigGetManagedFiles()
    requiredBackups := []
    for fileDef in managedFiles {
        if fileDef.RequiredBackup
            requiredBackups.Push(ConfigGetBackupPath(backupDir, fileDef.Path))
    }

    missingBackups := ConfigListMissingFiles(requiredBackups)
    if (missingBackups != "") {
        MsgBox("❌ Cannot restore because required backup files are missing:`n`n" . missingBackups, "Restore Blocked", 262160)
        return
    }

    msgRes := MsgBox(
        "⚠️ Are you sure you want to restore the settings from the last backup?`nYour current settings will be overwritten.",
        "Restore Backup", 262452) ; No is the default: Enter must not overwrite settings
    if (msgRes != "Yes")
        return

    rollbackDir := g_targetFolder . "RestoreRollback_" . A_Now . "_" . A_TickCount . "\"
    currentPaths := []
    try {
        ConfigEnsureDir(rollbackDir)
        for fileDef in managedFiles {
            hadOriginal := FileExist(fileDef.Path) != ""
            ConfigBackupCurrentFileForRollback(rollbackDir, fileDef.Path)
            currentPaths.Push({Path: fileDef.Path, HadOriginal: hadOriginal})
        }

        for fileDef in managedFiles {
            backupPath := ConfigGetBackupPath(backupDir, fileDef.Path)
            if (fileDef.RequiredBackup || FileExist(backupPath))
                ConfigCopyFileSafely(backupPath, fileDef.Path)
        }

        ; Older UI backups stored shortcuts in the folder INI, not config.ini.
        if !FileExist(ConfigGetBackupPath(backupDir, ConfigGetManagedFile("LocalSettings").Path))
            ConfigMigrateLegacyAppSettings(true)

        ConfigDeleteDirQuietly(rollbackDir)
        MsgBox("✅ Restoration complete. The app will now reload to apply changes.", "Restore Complete", 262208)
        Reload()
    } catch Error as err {
        if ConfigRestoreFilesFromRollback(rollbackDir, currentPaths) {
            ConfigDeleteDirQuietly(rollbackDir)
            MsgBox("❌ Restore failed and current settings were rolled back.`n`nError: " . err.Message, "Restore Error", 262160)
        } else {
            MsgBox("❌ Restore failed and automatic recovery could not finish.`nClose the app before recovering your previous files from:`n" rollbackDir "`n`nError: " err.Message, "Recovery Required", 262160)
        }
    }
}

ConfigGetBackupPath(backupDir, sourcePath) {
    SplitPath(sourcePath, &fileName)
    return backupDir . fileName . ".bak"
}

ConfigEnsureDir(dirPath) {
    if (dirPath != "" && !DirExist(dirPath))
        DirCreate(dirPath)
}

ConfigWriteTextFileSafely(targetPath, content, encoding := "UTF-16", createOnly := false) {
    loop 3 {
        try {
            SettingsWriteText(targetPath, content, encoding, createOnly)
            return
        } catch Error as err {
            ; A retry would write into the place the kept file was taken from,
            ; or over a file that arrived meanwhile: report those instead.
            if (A_Index == 3 || err.HasOwnProp("KeptBackup") || (createOnly && FileExist(targetPath)))
                throw err
            Sleep(100 * A_Index)
        }
    }
}
ConfigDeleteDirQuietly(path) {
    if (path != "" && DirExist(path))
        try DirDelete(path, true)
}

ConfigListMissingFiles(paths) {
    missing := ""
    for path in paths {
        if !FileExist(path)
            missing .= path . "`n"
    }
    return RTrim(missing, "`n")
}

ConfigBackupCurrentFileForRollback(rollbackDir, sourcePath) {
    if FileExist(sourcePath) {
        rollbackPath := ConfigGetBackupPath(rollbackDir, sourcePath)
        FileCopy(sourcePath, rollbackPath, false)
        if !ConfigFilesHaveSameBytes(sourcePath, rollbackPath)
            throw Error("Cannot verify recovery copy: " sourcePath)
    }
}

ConfigRestoreFilesFromRollback(rollbackDir, sourcePaths) {
    restored := true
    for snapshot in sourcePaths {
        sourcePath := snapshot.Path
        rollbackPath := ConfigGetBackupPath(rollbackDir, sourcePath)
        try {
            if snapshot.HadOriginal {
                if !FileExist(rollbackPath)
                    throw Error("Recovery copy is missing: " sourcePath)
                if !FileExist(sourcePath) || !ConfigFilesHaveSameBytes(rollbackPath, sourcePath)
                    ConfigCopyFileSafely(rollbackPath, sourcePath)
            } else if FileExist(sourcePath) {
                FileDelete(sourcePath)
            }
        } catch {
            restored := false
        }
    }
    return restored
}

ConfigCopyFileSafely(sourcePath, targetPath) {
    temp := SettingsTempPath(targetPath)
    try {
        FileCopy(sourcePath, temp, false)
        if !ConfigFilesHaveSameBytes(sourcePath, temp)
            throw Error("Cannot verify settings copy: " targetPath)
        SettingsCommitTemp(temp, targetPath)
    } finally {
        if FileExist(temp)
            try FileDelete(temp)
    }
}

ResetToDefaults(target := "All") {
    ; Manual language is a display preference, so feature/factory resets keep the user's last choice.
    savedManualLanguage := ConfigReadValue("Settings", "Settings", "ManualLanguage", "EN")
    msg := ""
    if (target == "All")
        msg := "⚠️ Are you sure you want to FACTORY RESET ALL settings?`nAll your custom configurations will be deleted.`n(Backups will not be affected.)"
    else
        msg := "⚠️ Are you sure you want to reset " . target . " to default?`nYour current settings for this feature will be deleted.`n(Backups will not be affected.)"

    if (MsgBox(msg, "Confirm Reset", 262452) != "Yes")
        return

    try {
        for fileDef in ConfigGetManagedFiles() {
            if (target == "All" || target == fileDef.ResetTarget)
                ConfigWriteTextFileSafely(fileDef.Path, ConfigGetDefaultText(fileDef.CanonicalName), "UTF-16")
        }
        if (target == "All" || target == "Favorites")
            ConfigWriteValue("Settings", "Settings", "ManualLanguage", savedManualLanguage)
        MsgBox("✅ Reset complete. The app will now reload.", "Success", 262208)
        Reload()
    } catch Error as err {
        MsgBox("❌ An error occurred while resetting settings.`n`nError: " . err.Message, "Error", 262160)
    }
}

; Hotkey defaults in one place: the reader falls back to these per missing key,
; and startup recovery uses the whole set when the settings file is unreadable.
ConfigGetFallbackAppSettings() {
    return {
        MainHotkey: "F1",
        PromptModifier: "#",
        PromptUseNumpad: 1,
        EmojiHotkey: "^#Space",
        ExitHotkey: "^#Escape"
    }
}

ConfigReadShortcut(key, defaultValue) {
    value := ""
    if TryReadLocalSetting(key, &value)
        return value
    return ConfigReadValue("Settings", "Settings", key, defaultValue)
}

ConfigReadAppSettings() {
    defaults := ConfigGetFallbackAppSettings()
    mainHk := ConfigReadShortcut("MainHotkey", defaults.MainHotkey)
    promptMod := ConfigReadShortcut("PromptModifier", defaults.PromptModifier)
    rawNum := ConfigReadShortcut("PromptUseNumpad", defaults.PromptUseNumpad)
    try promptNum := Integer(rawNum)
    catch
        promptNum := defaults.PromptUseNumpad
    emojiHk := ConfigReadShortcut("EmojiHotkey", defaults.EmojiHotkey)
    exitHk := ConfigReadShortcut("ExitHotkey", defaults.ExitHotkey)
    return {
        MainHotkey: mainHk == "" ? defaults.MainHotkey : mainHk,
        PromptModifier: promptMod,
        PromptUseNumpad: promptNum,
        EmojiHotkey: emojiHk == "" ? defaults.EmojiHotkey : emojiHk,
        ExitHotkey: exitHk == "" ? defaults.ExitHotkey : exitHk
    }
}

; Commit the validated shortcut set together. Older three-argument callers leave
; the Emoji and Exit shortcuts unchanged. The legacy folder INI stays untouched.
ConfigWriteAppSettings(mainHotkey, promptModifier, promptUseNumpad, emojiHotkey := "", exitHotkey := "") {
    global CONFIG_FILE
    changes := [
        {Section: "Shortcuts", Key: "MainHotkey", Value: mainHotkey},
        {Section: "Shortcuts", Key: "PromptModifier", Value: promptModifier},
        {Section: "Shortcuts", Key: "PromptUseNumpad", Value: promptUseNumpad}
    ]
    if emojiHotkey != ""
        changes.Push({Section: "Shortcuts", Key: "EmojiHotkey", Value: emojiHotkey})
    if exitHotkey != ""
        changes.Push({Section: "Shortcuts", Key: "ExitHotkey", Value: exitHotkey})
    SettingsWriteIniValues(CONFIG_FILE, changes)
}
