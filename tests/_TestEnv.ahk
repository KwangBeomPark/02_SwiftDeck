; Shared temporary settings and registry isolation helper for AHK tests.
; Call TestInitSettingsEnv(prefix) after including SettingsManager.ahk or Config.ahk
; so CONFIG_DIR, CONFIG_FILE, REG_PATH and g_targetFolder stay in sync and never
; touch real HKCU\Software\SwiftDeck or UserSetting.

; The folder made up here for the running suite. TestsPassed clears it away; a
; customDir belongs to the test that chose it and is never recorded.
global g_testOwnDir := ""

TestInitSettingsEnv(prefix, customDir := "") {
    global g_targetFolder, g_registeredHotstrings, g_registeredKeyRemaps, g_appVersion, g_testOwnDir
    targetDir := (customDir != "")
        ? customDir
        : A_Temp . "\swiftdeck-" . prefix . "-" . DllCall("GetCurrentProcessId") . "-" . A_TickCount . "\"
    regPath := "HKCU\Software\SwiftDeck-Tests-NoUserSettings\" . DllCall("GetCurrentProcessId")
    g_testOwnDir := (customDir != "") ? "" : targetDir
    SettingsSetStoragePaths(targetDir, regPath)
    g_registeredHotstrings := []
    g_registeredKeyRemaps := Map()
    g_appVersion := prefix
    return g_targetFolder
}
