; Shared temporary settings and registry isolation helper for AHK tests.
; Call TestInitSettingsEnv(prefix) after including SettingsManager.ahk or Config.ahk
; so CONFIG_DIR, CONFIG_FILE, REG_PATH and g_targetFolder stay in sync and never
; touch real HKCU\Software\SwiftDeck or UserSetting.
TestInitSettingsEnv(prefix, customDir := "") {
    global g_targetFolder, g_registeredHotstrings, g_registeredKeyRemaps, g_appVersion
    targetDir := (customDir != "")
        ? customDir
        : A_Temp . "\swiftdeck-" . prefix . "-" . DllCall("GetCurrentProcessId") . "-" . A_TickCount . "\"
    regPath := "HKCU\Software\SwiftDeck-Tests-NoUserSettings\" . DllCall("GetCurrentProcessId")
    SettingsSetStoragePaths(targetDir, regPath)
    g_registeredHotstrings := []
    g_registeredKeyRemaps := Map()
    g_appVersion := prefix
    return g_targetFolder
}
