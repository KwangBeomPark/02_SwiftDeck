#Requires AutoHotkey v2.0
#Include _TestHarness.ahk
; FolderMenu: missing-folder menu callbacks must accept the 3 arguments Win32
; Menu.Add passes (ItemName, ItemPos, MyMenu), and probe cooldown must track
; unreachable paths cleanly.

#Include ..\src\lib\FolderMenu.ahk
TestInitSettingsEnv("foldermenu-tests")

; Win32 menu items pass (ItemName, ItemPos, MyMenu). A 0-arg callback throws
; "Too many parameters" when clicked.
AssertEqual(ShowFolderWarningMsg.MinParams, 0, "ShowFolderWarningMsg requires 0 parameters")
AssertTrue(ShowFolderWarningMsg.IsVariadic || ShowFolderWarningMsg.MaxParams >= 3,
    "ShowFolderWarningMsg accepts the 3 arguments passed by a Win32 menu callback")

missingMenu := BuildMissingFolderMenu("Z:\DoesNotExist\Folder")
itemCount := DllCall("GetMenuItemCount", "ptr", missingMenu.Handle, "int")
AssertEqual(itemCount, 1, "BuildMissingFolderMenu creates one menu item")

; Probe failure cooldown records unreachable roots and clears on recovery or cache invalidation.
probePath := "Z:\OfflineShare\Test"
FolderMenuInvalidateCache()
AssertEqual(FolderProbeRecentlyFailed(probePath), false, "Fresh path is not in failure cooldown")
RecordFolderProbeResult(probePath, false)
AssertEqual(FolderProbeRecentlyFailed(probePath), true, "Failed probe enters cooldown")
RecordFolderProbeResult(probePath, true)
AssertEqual(FolderProbeRecentlyFailed(probePath), false, "Successful probe clears cooldown")
RecordFolderProbeResult(probePath, false)
FolderMenuInvalidateCache()
AssertEqual(FolderProbeRecentlyFailed(probePath), false, "FolderMenuInvalidateCache clears probe failures")

; Phase 2: path classification avoids SMB calls on F1 open.
AssertEqual(FolderClassifyPath("\\fileserver\Finance\Reports"), "network", "UNC paths classify as network")
AssertEqual(FolderClassifyPath("//fileserver/Finance/Reports"), "network", "Forward-slash UNC paths classify as network")
AssertEqual(FolderClassifyPath("\\?\UNC\fileserver\Finance"), "network", "Extended UNC paths classify as network")
AssertEqual(FolderClassifyPath("\\?\C:\Users", (d) => 3), "local", "Extended local paths classify as local")
AssertEqual(FolderClassifyPath("Z:\Reports", (d) => 4), "network", "DRIVE_REMOTE classifies as network")
AssertEqual(FolderClassifyPath("Z:\Reports", (d) => 1, (l) => true), "network", "Disconnected persistent mapped drive classifies as network")
AssertEqual(FolderClassifyPath("Z:\Reports", (d) => 1, (l) => false), "offline", "Unmounted non-network drive classifies as offline")
AssertEqual(FolderClassifyPath("C:\Users", (d) => 3), "local", "DRIVE_FIXED classifies as local")
AssertEqual(FolderClassifyPath("   "), "offline", "Blank path classifies as offline")

netMenu := BuildNetworkMenu("\\fileserver\Finance", "Finance", false)
AssertEqual(DllCall("GetMenuItemCount", "ptr", netMenu.Handle, "int"), 3, "Uncached network menu has Open, separator, and Load")
offlineNetMenu := BuildNetworkMenu("\\fileserver\Finance", "Finance", true)
AssertEqual(DllCall("GetMenuItemCount", "ptr", offlineNetMenu.Handle, "int"), 4, "Offline network menu has disabled status, separator, Open, and Retry")

; Phase 2: Manual initial size and resize layout bounds stay inside work area.
s720 := CalculateManualInitialSize(1280, 720)
AssertTrue(s720.Height <= 660 && s720.Height + 48 <= 720, "720p work area leaves chrome room for Manual window")
sSmall := CalculateManualInitialSize(1024, 600)
AssertEqual(sSmall.Height, 552, "Small work area shrinks initial Manual height")
mDefault := CalculateManualLayout(700, 660)
AssertEqual(mDefault.ContentW, 680, "Default manual content width uses 10px margins")
AssertTrue(mDefault.BtnY + mDefault.BtnH <= 660, "Default manual Close button stays inside height")
mMin := CalculateManualLayout(520, 420)
AssertEqual(mMin.ContentW, 500, "Minimum manual content width shrinks cleanly")
AssertTrue(mMin.BtnY + mMin.BtnH <= 420 && mMin.BtnY > mMin.ContentY + mMin.ContentH, "Minimum manual Close button stays below content and inside height")
mLarge := CalculateManualLayout(1200, 900)
AssertEqual(mLarge.ContentW, 1180, "Large manual expands content width")
AssertEqual(mLarge.BtnX, 550, "Large manual keeps Close button horizontally centered")

TestFinishDirectory(g_targetFolder)
TestsPassed("FolderMenu")
