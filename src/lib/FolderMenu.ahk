#Requires AutoHotkey v2.0
#Include Config.ahk
#Include Utils.ahk
#Include FolderManager.ahk
#Include DashboardManager.ahk
; g_FolderMenuCache is owned by this module.

; =================================================================================
; Module: FolderMenu
; Description: Core logic for displaying and managing the popup Favorites menu.
; Author: KBPark
; =================================================================================
; =================================================================================
; --- Folder Menu System ---
; =================================================================================

; Global cache store (for top-level and 1st-level folder menus)
global g_FolderMenuCache := Map()

; Paths whose existence check recently failed, keyed by path with the tick count
; of the failure. A disconnected network drive makes FileExist block for the full
; SMB timeout, and the favorites menu probes every root on every press — so one
; unreachable share stalls the main hotkey each time. Remember the failure and
; short-circuit it briefly instead of paying the timeout again.
global g_FolderProbeFailures := Map()
global g_FolderProbeCooldownMs := 60000

FolderProbeRecentlyFailed(rootPath) {
    global g_FolderProbeFailures, g_FolderProbeCooldownMs
    if !g_FolderProbeFailures.Has(rootPath)
        return false
    if (A_TickCount - g_FolderProbeFailures[rootPath] < g_FolderProbeCooldownMs)
        return true
    ; Cooldown expired: probe again so a reconnected drive comes back by itself.
    g_FolderProbeFailures.Delete(rootPath)
    return false
}

RecordFolderProbeResult(rootPath, reachable) {
    global g_FolderProbeFailures
    if (reachable) {
        if g_FolderProbeFailures.Has(rootPath)
            g_FolderProbeFailures.Delete(rootPath)
    } else {
        g_FolderProbeFailures[rootPath] := A_TickCount
    }
}

FolderMenuInvalidateCache() {
    global g_FolderMenuCache, g_FolderProbeFailures
    if (g_FolderMenuCache is Map)
        g_FolderMenuCache.Clear()
    if (g_FolderProbeFailures is Map)
        g_FolderProbeFailures.Clear()
}

; Classifies a favorite root without touching SMB so F1 never stalls on a
; disconnected VPN or slow network share.
; Returns "local", "network", or "offline" (unmounted non-network drive letter).
FolderClassifyPath(rootPath, driveTypeFn := "", isMappedNetFn := "") {
    trimmed := StrReplace(Trim(rootPath), "/", "\")
    if (trimmed == "")
        return "offline"
    if (SubStr(trimmed, 1, 8) = "\\?\UNC\")
        return "network"
    if (SubStr(trimmed, 1, 4) == "\\?\")
        trimmed := SubStr(trimmed, 5)
    if (SubStr(trimmed, 1, 2) == "\\")
        return "network"
    if RegExMatch(trimmed, "^([A-Za-z]):", &m) {
        driveLetter := StrUpper(m[1])
        driveRoot := driveLetter . ":\"
        driveType := IsObject(driveTypeFn)
            ? driveTypeFn.Call(driveRoot)
            : DllCall("GetDriveTypeW", "wstr", driveRoot, "uint")
        if (driveType == 4)  ; DRIVE_REMOTE (mapped network drive)
            return "network"
        if (driveType == 1) {  ; DRIVE_NO_ROOT_DIR
            ; Disconnected persistent network drives can report DRIVE_NO_ROOT_DIR
            ; before VPN reconnects. Check local HKCU\Network without SMB I/O.
            isMappedNet := IsObject(isMappedNetFn)
                ? isMappedNetFn.Call(driveLetter)
                : FolderIsMappedNetworkDrive(driveLetter)
            return isMappedNet ? "network" : "offline"
        }
    }
    return "local"
}

FolderIsMappedNetworkDrive(driveLetter) {
    try {
        return RegRead("HKCU\Network\" . StrUpper(driveLetter), "RemotePath") != ""
    } catch {
        return false
    }
}

ShowFavoritesMenu() {
    global g_FolderMenuCache
    if !ConfigExists("Folders") {
        MsgBox("⚠️ Cannot find the setting file.", "Error", 262160)
        return
    }

    folderItems := FolderManager.ReadFolderItems()

    mainContextMenu := Menu()
    usedRootLabels := NewMenuLabelSet()
    for idx, obj in folderItems {
        rootFolderPath := obj.Path
        rootFolderName := obj.Name
        if rootFolderPath == "A_Startup"
            rootFolderPath := A_Startup

        if rootFolderName == "-" {
            mainContextMenu.Add()
            continue
        }
        pathKind := FolderClassifyPath(rootFolderPath)
        if (pathKind == "offline") {
            offlineLabel := UniqueMenuLabel(SafeMenuLabel(rootFolderName, "Folder") . "  (offline)", usedRootLabels)
            mainContextMenu.Add(offlineLabel, (*) => 0)
            mainContextMenu.Disable(offlineLabel)
            continue
        }
        rootMenuLabel := UniqueMenuLabel(SafeMenuLabel(rootFolderName, "Folder"), usedRootLabels)
        if (pathKind == "network") {
            if FolderProbeRecentlyFailed(rootFolderPath) {
                mainContextMenu.Add(rootMenuLabel, BuildNetworkMenu(rootFolderPath, rootFolderName, true))
            } else if g_FolderMenuCache.Has(rootFolderPath) {
                mainContextMenu.Add(rootMenuLabel, g_FolderMenuCache[rootFolderPath].Menu)
            } else {
                mainContextMenu.Add(rootMenuLabel, BuildNetworkMenu(rootFolderPath, rootFolderName, false))
            }
            continue
        }
        mainContextMenu.Add(rootMenuLabel, BuildFolderSubmenu(rootFolderPath, rootFolderName))
    }

    mainContextMenu.Add()

    ; Add current folder and settings entry
    mainHotkeyStr := ConfigReadAppSettings().MainHotkey
    
    addFolderHotkey := GetAddFolderHotkey(mainHotkeyStr)
    ; Route the trailing actions through the same label set so a favorite that
    ; happens to carry one of these names cannot hijack the Disable() below.
    addFolderMenuText := UniqueMenuLabel(
        "⭐ Add Current Folder`t" . FormatHotkeyForMenu(addFolderHotkey), usedRootLabels)

    mainContextMenu.Add(addFolderMenuText, (*) => AddCurrentExplorerFolder())
    ; Use the cheap window-class probe, not the COM lookup: this runs on every
    ; Favorites menu open and must match what the Ctrl+F1 criterion allows.
    if !IsExplorerContextActive() {
        mainContextMenu.Disable(addFolderMenuText)
    }
    mainContextMenu.Add(UniqueMenuLabel("⚙️ App Settings", usedRootLabels), (*) => DashboardManager.Show(1))

    mainContextMenu.Show()
    return
}

AddCurrentExplorerFolder() {
    if !IsExplorerContextActive() {
        MsgBox("⚠️ No Explorer window found. Please open Explorer and try again.", "Info", 262208)
        return
    }

    explorerPath := GetActiveExplorerPath()
    if (explorerPath == "") {
        ; Views like This PC and Control Panel have no folder path. A modal dialog
        ; here would interrupt a shortcut the user may have meant for Explorer, so
        ; report it transiently the way the rest of the app reports minor results.
        ToolTip("⚠️ This window has no folder path to add")
        SetTimer(() => ToolTip(), -2500)
        return
    }

    ; Only adopt the dashboard as dialog owner while it is actually on screen.
    ; Closing App Settings only hides it, and a dialog owned by a hidden window
    ; can open behind Explorer with no way to reach it.
    if (DashboardManager.instance && WinExist("ahk_id " . DashboardManager.instance.hGui.Hwnd))
        DashboardManager.instance.hGui.Opt("+OwnDialogs")
    ib := InputBox("Enter a nickname for this folder:`nPath: " . explorerPath, "Add Folder", "w350 h150", GetFileName(explorerPath))
    if (ib.Result != "OK" || Trim(ib.Value) == "")
        return

    DashboardManager.Show(1)
    DashboardManager.instance.folderMgr.AddFolderItem(ib.Value, explorerPath)
}

; Returns the foreground window handle and class when an Explorer surface owns it.
; Deliberately free of COM: the Ctrl+F1 hotkey criterion calls this while the
; keyboard hook is blocked waiting for an answer.
GetActiveExplorerContext() {
    hwnd := WinExist("A")
    if (!hwnd)
        return { Hwnd: 0, Class: "" }

    try {
        winClass := WinGetClass(hwnd)
    } catch {
        return { Hwnd: 0, Class: "" }
    }

    if !IsExplorerWindowClass(winClass)
        return { Hwnd: 0, Class: "" }
    return { Hwnd: hwnd, Class: winClass }
}

; Hotkey criterion for "Add Current Folder". Must stay cheap and must never throw.
IsExplorerContextActive() {
    return GetActiveExplorerContext().Hwnd != 0
}

GetActiveExplorerPath() {
    context := GetActiveExplorerContext()
    if (!context.Hwnd)
        return ""

    if IsDesktopWindowClass(context.Class)
        return A_Desktop

    ; Shell.Application is an out-of-process COM call into explorer.exe. It can be
    ; rejected while the shell is busy (RPC_E_CALL_REJECTED), disconnect mid-loop
    ; when a window closes, and returns an empty list when SwiftDeck is elevated
    ; but Explorer is not. Every access has to degrade to "no path" instead of
    ; surfacing an unhandled error dialog on a hotkey press.
    try {
        for window in ComObject("Shell.Application").Windows {
            try {
                if (window.HWND != context.Hwnd)
                    continue
                path := window.Document.Folder.Self.Path
            } catch {
                continue
            }
            ; Shell namespaces such as This PC report a CLSID instead of a path.
            if (path != "" && DirExist(path))
                return path
        }
    } catch {
        return ""
    }
    return ""
}

GetFolderTreeHash(rootPath) {
    hashStr := ""
    try {
        hashStr := FileGetTime(rootPath, "M")
    } catch {
        return "ERROR"
    }
    
    loop files AddTrailingBackslash(rootPath) . "*", "D" {
        if InStr(A_LoopFileAttrib, "H")
            continue
        try hashStr .= "|" . A_LoopFileTimeModified
    }
    return hashStr
}

BuildFolderSubmenu(rootPath, rootLabel, isNetwork := false) {
    global g_FolderMenuCache
    maxLv1 := 30  ; Max Level-1 subfolders to display
    maxLv2 := 20  ; Max Level-2 subfolders to display

    ; Show warning menu item if folder doesn't exist or drive is disconnected.
    ; Skip the probe entirely while a recent failure is still in its cooldown, so
    ; an unreachable share cannot stall the menu on every press.
    if FolderProbeRecentlyFailed(rootPath)
        return BuildMissingFolderMenu(rootPath)

    attributes := FileExist(rootPath)
    reachable := (attributes != "" && InStr(attributes, "D"))
    RecordFolderProbeResult(rootPath, reachable)
    if !reachable {
        if g_FolderMenuCache.Has(rootPath)
            g_FolderMenuCache.Delete(rootPath)
        return BuildMissingFolderMenu(rootPath)
    }

    ; [Cache Logic Start]
    ; Extract modification time hash (very fast — reads only 1 level even on network drives)
    currentHash := GetFolderTreeHash(rootPath)
    
    ; Cache check
    if (g_FolderMenuCache.Has(rootPath)) {
        cacheObj := g_FolderMenuCache[rootPath]
        if (cacheObj.Hash == currentHash) {
            return cacheObj.Menu
        }
    }
    ; [Cache Logic End]

    menuLv1 := Menu()
    usedLv1Labels := NewMenuLabelSet()
    menuLv1.Add(UniqueMenuLabel("Open " . SafeMenuLabel(rootLabel, "Folder"), usedLv1Labels), OpenFolder.Bind(rootPath))
    menuLv1.Add()

    cntLv1 := 0
    for childPath in GetFoldersList(AddTrailingBackslash(rootPath) . "*", "D") {
        cntLv1++
        if (cntLv1 > maxLv1) {
            menuLv1.Add(UniqueMenuLabel("Browse in File Explorer…", usedLv1Labels), OpenFolder.Bind(rootPath))
            break
        }
        childLabel := GetLastFolderName(childPath)
        if !childLabel
            continue

        menuLv2 := Menu()
        usedLv2Labels := NewMenuLabelSet()
        menuLv2.Add(UniqueMenuLabel("Open " . SafeMenuLabel(childLabel, "Folder"), usedLv2Labels), OpenFolder.Bind(childPath))
        menuLv2.Add()

        cntLv2 := 0
        for grandchildPath in GetFoldersList(AddTrailingBackslash(childPath) . "*", "D") {
            cntLv2++
            if (cntLv2 > maxLv2) {
                menuLv2.Add(UniqueMenuLabel("Browse in File Explorer…", usedLv2Labels), OpenFolder.Bind(childPath))
                break
            }
            grandchildLabel := GetLastFolderName(grandchildPath)
            if !grandchildLabel
                continue
            menuLv2.Add(UniqueMenuLabel(SafeMenuLabel(grandchildLabel, "Folder"), usedLv2Labels), OpenFolder.Bind(grandchildPath))
        }

        if (cntLv2 == 0) {
            menuLv1.Add(UniqueMenuLabel(SafeMenuLabel(childLabel, "Folder"), usedLv1Labels), OpenFolder.Bind(childPath))
        } else {
            menuLv1.Add(UniqueMenuLabel(SafeMenuLabel(childLabel, "Folder"), usedLv1Labels), menuLv2)
        }
    }

    if (isNetwork) {
        menuLv1.Add()
        menuLv1.Add(UniqueMenuLabel("Refresh subfolders", usedLv1Labels), RefreshNetworkSubmenuOnDemand.Bind(rootPath, rootLabel))
    }

    ; Update Cache
    g_FolderMenuCache[rootPath] := { Hash: currentHash, Menu: menuLv1 }

    return menuLv1
}

; Instant submenu for uncached or recently unreachable network shares so F1
; opens immediately without blocking on SMB timeouts.
BuildNetworkMenu(rootPath, rootLabel, isOffline := false) {
    netMenu := Menu()
    usedLabels := NewMenuLabelSet()
    if (isOffline) {
        offlineItem := UniqueMenuLabel("Folder unavailable (offline)", usedLabels)
        netMenu.Add(offlineItem, (*) => 0)
        netMenu.Disable(offlineItem)
        netMenu.Add()
        netMenu.Add(UniqueMenuLabel("Open in File Explorer…", usedLabels), OpenFolder.Bind(rootPath))
        netMenu.Add(UniqueMenuLabel("Retry loading subfolders", usedLabels), LoadNetworkSubmenuOnDemand.Bind(rootPath, rootLabel))
        return netMenu
    }
    netMenu.Add(UniqueMenuLabel("Open " . SafeMenuLabel(rootLabel, "Folder"), usedLabels), OpenFolder.Bind(rootPath))
    netMenu.Add()
    netMenu.Add(UniqueMenuLabel("Load subfolders (network)…", usedLabels), LoadNetworkSubmenuOnDemand.Bind(rootPath, rootLabel))
    return netMenu
}

RefreshNetworkSubmenuOnDemand(rootPath, rootLabel, *) {
    global g_FolderMenuCache
    if g_FolderMenuCache.Has(rootPath)
        g_FolderMenuCache.Delete(rootPath)
    LoadNetworkSubmenuOnDemand(rootPath, rootLabel)
}

LoadNetworkSubmenuOnDemand(rootPath, rootLabel, *) {
    global g_FolderProbeFailures, g_FolderMenuCache
    if g_FolderProbeFailures.Has(rootPath)
        g_FolderProbeFailures.Delete(rootPath)
    if g_FolderMenuCache.Has(rootPath)
        g_FolderMenuCache.Delete(rootPath)
    ToolTip("📂 Loading network subfolders…")
    try {
        BuildFolderSubmenu(rootPath, rootLabel, true)
    } finally {
        ToolTip()
    }
    if (!FolderProbeRecentlyFailed(rootPath) && g_FolderMenuCache.Has(rootPath)) {
        ShowFeedbackToolTip("✅ Subfolders loaded: " . rootLabel, 2500)
        SetTimer(ShowFavoritesMenu, -50)
    } else {
        ShowFeedbackToolTip("⚠️ Folder unavailable (offline): " . rootLabel, 3500)
    }
}

BuildMissingFolderMenu(rootPath) {
    missingMenu := Menu()
    missingMenu.Add(SafeMenuLabel("Folder unavailable: " . rootPath, "Folder unavailable", 80),
        ShowFolderWarningMsg)
    return missingMenu
}

ShowFolderWarningMsg(*) {
    MsgBox("The specified folder could not be found. The network drive may be disconnected or inaccessible.", "Folder Not Found", 262144)
}
