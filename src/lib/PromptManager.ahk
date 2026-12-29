#Requires AutoHotkey v2.0
#Include Config.ahk
#Include PromptRuntime.ahk
#Include Theme.ahk
#Include Utils.ahk
#Include Migration.ahk
#Include Clipboard.ahk

; =================================================================================
; Module: PromptManager
; Description: Manages the Quick Prompts UI, shortcut execution, and data storage.
; Author: KBPark
; =================================================================================
class PromptManager {
    __New(parentGui) {
        this.isEditingPopup := false
        ; readOk: the list came from a strict read, so saving it is safe.
        ; lastGood: the list as last known to be on disk, put back when a save
        ; is refused or fails.
        this.readOk := false
        this.diskFingerprint := ""
        this.diskEncoding := ""
        this.localData := Map()
        loop 10
            this.localData[A_Index - 1] := []
        this.lastGood := ConfigCloneData(this.localData)
        this.slotNames := ""
        this.slotNamesFingerprint := ""
        try this.TakeDiskData(PromptManager.ReadDiskData())
        if !IsObject(this.slotNames)
            this.slotNames := ConfigReadPromptSlotNames()
        this.BuildUI(parentGui)
    }

    ; { Data: { Prompts, Names, Encoding }, Fingerprint } from one strict read.
    static ReadDiskData() {
        return ConfigReadForSave("Prompts", () => {
            Prompts: ConfigReadPromptData(), Names: ConfigReadPromptSlotNames(), Encoding: ConfigReadPromptEncodingVersion()
        })
    }

    ; diskFingerprint: the slots as this read found them. A save passes it on
    ; and is refused if the file holds other slots by then. diskEncoding: how
    ; that read decoded them, which the edit popup checks before merging.
    TakeDiskData(result) {
        this.localData := result.Data.Prompts
        this.slotNames := result.Data.Names
        this.lastGood := ConfigCloneData(result.Data.Prompts)
        this.diskFingerprint := result.Fingerprint
        if result.HasOwnProp("Parsed")
            this.slotNamesFingerprint := ConfigListFingerprint(result.Parsed, "SlotNames")
        this.diskEncoding := result.Data.Encoding
        this.readOk := true
    }

    BuildUI(guiObj) {
        ; Dashboard tabs share x35 and a button column at x+310, so switching
        ; tabs does not shift the layout sideways.
        startX := 35
        startY := 110
        listHeight := 165
        previewLabelOffset := 230
        previewEditOffset := 250
        previewHeight := 95
        autoSaveOffset := 355
        this.mainHwnd := guiObj.Hwnd

        settings := ConfigGetFallbackAppSettings()
        try settings := ConfigReadAppSettings()
        migrated := MigratePromptModifier(settings.PromptModifier, settings.PromptUseNumpad)
        friendlyMod := FormatHotkeyDisplay(migrated.Mod)
        keySuffix := migrated.UseNumpad ? "Numpad" : "Number"
        this.slotKeySuffix := keySuffix
        slotText := "① Select Slot (" . friendlyMod . keySuffix . "):"

        this.txtSlotHeader := guiObj.Add("Text", "x" . startX . " y" . startY . " w215", slotText)

        guiObj.SetFont("cBlack")
        this.ddlNumpad := guiObj.Add("DropDownList", "x" . (startX + 220) . " y" . (startY - 5) . " w185 Choose1", this.BuildSlotChoices())
        ; Let the open list run wider than the box, so a long slot name is
        ; shown in full there even when the closed box cuts it off.
        SendMessage(0x0160, Round(280 * A_ScreenDPI / 96), 0, this.ddlNumpad)  ; CB_SETDROPPEDWIDTH
        guiObj.SetFont("c" . THEME_TEXT)

        guiObj.Add("Text", "x" . startX . " y" . (startY + 35) . " w200", "② Prompts in this Slot:")

        guiObj.SetFont("s9 c" . THEME_TEXT . " norm", "Segoe UI")
        btnName := guiObj.Add("Button", "x" . (startX + 205) . " y" . (startY + 25) . " w95 h25", "🏷️ Name Slot")
        btnName.OnEvent("Click", (*) => this.RenameSlot(guiObj))
        guiObj.SetFont("s10 c" . THEME_TEXT . " norm", "Segoe UI")

        guiObj.SetFont("cBlack")
        this.lbItems := guiObj.Add("ListBox", "x" . startX . " y" . (startY + 55) . " w300 h" . listHeight)
        guiObj.SetFont("c" . THEME_TEXT)

        guiObj.Add("Text", "x" . startX . " y" . (startY + previewLabelOffset) . " w200", "③ Content Preview:")

        guiObj.SetFont("c444444")
        this.edtPreview := guiObj.Add("Edit", "x" . startX . " y" . (startY + previewEditOffset) . " w405 h" . previewHeight . " ReadOnly Multi BackgroundD4D4D4", "")
        guiObj.SetFont("c" . THEME_TEXT)

        guiObj.SetFont("s9 cD03A3A norm", "Segoe UI")
        btnReset := guiObj.Add("Button", "x" . (startX + 310) . " y" . (startY + 25) . " w95 h25", "⚠️ Reset")
        btnReset.OnEvent("Click", (*) => this.RequestReset())
        guiObj.SetFont("s10 c" . THEME_TEXT . " norm", "Segoe UI")

        btnNew := guiObj.Add("Button", "x" . (startX + 310) . " y" . (startY + 55) . " w95 h35", "➕ New")
        btnEdit := guiObj.Add("Button", "x" . (startX + 310) . " y" . (startY + 95) . " w95 h35", "✏️ Edit")
        btnDel := guiObj.Add("Button", "x" . (startX + 310) . " y" . (startY + 135) . " w95 h35", "❌ Delete")
        guiObj.SetFont("s9 cWhite norm", "Segoe UI")
        btnUp := guiObj.Add("Button", "x" . (startX + 310) . " y" . (startY + 175) . " w95 h35", "▲ Up")
        btnDown := guiObj.Add("Button", "x" . (startX + 310) . " y" . (startY + 215) . " w95 h35", "▼ Down")
        guiObj.SetFont("s10 c" . THEME_TEXT . " norm", "Segoe UI")

        this.btnAdd := btnNew
        this.selectionButtons := [btnEdit, btnDel, btnUp, btnDown]
        this.ddlNumpad.OnEvent("Change", (*) => this.RefreshList(0))
        this.lbItems.OnEvent("Change", (*) => this.UpdatePreview())
        this.lbItems.OnEvent("DoubleClick", (*) => this.EditSelectedItem())
        btnNew.OnEvent("Click", (*) => this.ShowEditPopup(false, 0))
        btnEdit.OnEvent("Click", (*) => this.EditSelectedItem())
        btnDel.OnEvent("Click", (*) => this.DeleteItem())
        btnUp.OnEvent("Click", (*) => this.MoveItem(-1))
        btnDown.OnEvent("Click", (*) => this.MoveItem(1))

        guiObj.SetFont("s9 c" . THEME_MUTED . " norm", "Segoe UI")
        this.txtStatus := guiObj.Add("Text", "x" . startX . " y" . (startY + autoSaveOffset) . " w405 Center +0x80", "✓ Changes are saved and applied immediately.")
        guiObj.SetFont("s10 c" . THEME_TEXT . " norm", "Segoe UI")

        this.RefreshList()
    }

    ShowEditPopup(isEdit := false, editIdx := 0) {
        if (this.isEditingPopup)
            return
        this.isEditingPopup := true
        prevFocus := PopupCaptureFocus(this.mainHwnd)
        popup := ""
        locked := false
        translating := false
        translateCancelled := false
        CleanUpAndClose() {
            translateCancelled := true
            this.isEditingPopup := false
            wasLocked := locked
            if (popup != "") {
                try PopupUnregisterCtrlEnter(popup.Hwnd)
            }
            if (locked) {
                locked := false
                PopupUnlockOwner(this.mainHwnd)
            }
            if (popup != "") {
                try popup.Destroy()
                popup := ""
            }
            if (wasLocked)
                PopupRestoreFocus(prevFocus, this.lbItems, this.btnAdd)
        }
        try {
        locked := PopupLockOwner(this.mainHwnd)
        popup := Gui("+Owner" . this.mainHwnd . " -MinimizeBox -MaximizeBox", isEdit ? "Edit Prompt" : "Add Prompt")
        popup.Opt("+OwnDialogs")
        popup.OnEvent("Close", (*) => CleanUpAndClose())
        popup.OnEvent("Escape", (*) => CleanUpAndClose())
        popup.BackColor := "FFFFFF"
        popup.SetFont("s10 cBlack", "Segoe UI")

        currNum := this.CurrentSlotNum()

        tVal := ""
        mVal := ""
        origTitle := ""
        origMsg := ""
        if (isEdit && editIdx > 0 && editIdx <= this.localData[currNum].Length) {
            item := this.localData[currNum][editIdx]
            tVal := item.Title
            mVal := item.Msg
            origTitle := tVal
            origMsg := mVal
        }

        popup.Add("Text", "x15 y15 w245 c666666", "① Prompt Title:")
        edtTitle := popup.Add("Edit", "x15 y35 w245 h25", tVal)

        popup.Add("Text", "x270 y15 w145 c666666", "Slot:")
        ddlTargetSlot := popup.Add("DropDownList", "x270 y35 w145 Choose" . this.ddlNumpad.Value, this.BuildSlotChoices())
        SendMessage(0x0160, Round(240 * A_ScreenDPI / 96), 0, ddlTargetSlot)  ; CB_SETDROPPEDWIDTH

        popup.Add("Text", "x15 y70 w130 c666666", "② Prompt Content:")

        popup.SetFont("s9 cBlack norm", "Segoe UI")
        ddlLang := popup.Add("DropDownList", "x145 y65 w80 Choose1", ["Korean", "English", "Polish", "German", "French", "Spanish"])

        popup.SetFont("s9 cWhite Bold", "Segoe UI")
        btnTranslate := popup.Add("Button", "x230 y65 w80 h24", "🌐 Translate")
        btnInsertKey := popup.Add("Button", "x315 y65 w100 h24", "Insert Key ▼")
        popup.SetFont("s10 cBlack norm", "Segoe UI")

        edtMsg := popup.Add("Edit", "x15 y95 w400 h120 Multi WantReturn", mVal)
        ; Keep the caret at the end whenever the text is set from code, so
        ; Insert Key still appends when the content box was never clicked.
        ; Setting .Value moves the caret back to the start.
        MoveMsgCaretToEnd() {
            msgLen := SendMessage(0x000E, 0, 0, edtMsg)                ; WM_GETTEXTLENGTH
            SendMessage(0x00B1, msgLen, msgLen, edtMsg)                ; EM_SETSEL
        }
        MoveMsgCaretToEnd()

        InsertKeyTag := (ItemName, ItemPos, MyMenu) => InsertKeyToEdit(ItemName)
        InsertKeyToEdit(ItemName) {
            if (RegExMatch(ItemName, "\{[^}]+\}", &tagMatch)) {
                tag := tagMatch[0]
                ; Insert at the caret. The selection is hidden while the menu
                ; is open, and tabbing into the box selects all of it, so any
                ; selection is collapsed to its end rather than replaced.
                selEnd := Buffer(4, 0)
                SendMessage(0x00B0, 0, selEnd.Ptr, edtMsg)                 ; EM_GETSEL
                caret := NumGet(selEnd, 0, "UInt")
                SendMessage(0x00B1, caret, caret, edtMsg)                  ; EM_SETSEL
                SendMessage(0x00C2, true, StrPtr(tag), edtMsg)             ; EM_REPLACESEL, undoable
                ControlFocus(edtMsg.Hwnd)
                SendMessage(0x00B7, 0, 0, edtMsg)                          ; EM_SCROLLCARET
            }
        }

        keyMenu := Menu()
        keyMenu.Add("{Enter}", InsertKeyTag)
        keyMenu.Add("{Tab}", InsertKeyTag)
        keyMenu.Add("{Esc}", InsertKeyTag)
        keyMenu.Add("{Backspace}", InsertKeyTag)
        keyMenu.Add("{Space}", InsertKeyTag)
        keyMenu.Add("{Delete}", InsertKeyTag)
        keyMenu.Add()
        mNav := Menu()
        mNav.Add("{Up}", InsertKeyTag)
        mNav.Add("{Down}", InsertKeyTag)
        mNav.Add("{Left}", InsertKeyTag)
        mNav.Add("{Right}", InsertKeyTag)
        mNav.Add("{Home}", InsertKeyTag)
        mNav.Add("{End}", InsertKeyTag)
        keyMenu.Add("Navigation", mNav)
        mShort := Menu()
        mShort.Add("{Ctrl+a} Select All", InsertKeyTag)
        mShort.Add("{Ctrl+c} Copy", InsertKeyTag)
        mShort.Add("{Ctrl+v} Paste", InsertKeyTag)
        mShort.Add("{Ctrl+x} Cut", InsertKeyTag)
        mShort.Add("{Ctrl+z} Undo", InsertKeyTag)
        mShort.Add("{Ctrl+l} Address Bar", InsertKeyTag)
        mShort.Add("{Ctrl+s} Save", InsertKeyTag)
        mShort.Add("{Ctrl+End} Go to End", InsertKeyTag)
        keyMenu.Add("Shortcuts", mShort)
        keyMenu.Add()
        mDelay := Menu()
        mDelay.Add("{Wait:300} 0.3s", InsertKeyTag)
        mDelay.Add("{Wait:500} 0.5s", InsertKeyTag)
        mDelay.Add("{Wait:1000} 1s", InsertKeyTag)
        mDelay.Add("{Wait:2000} 2s", InsertKeyTag)
        mDelay.Add("{Wait:3000} 3s", InsertKeyTag)
        keyMenu.Add("Delay", mDelay)
        keyMenu.Add()
        mDynamic := Menu()
        mDynamic.Add("{Clipboard} Copied Text", InsertKeyTag)
        mDynamic.Add("{Date} Today (YYYY-MM-DD)", InsertKeyTag)
        mDynamic.Add("{Time} Current Time (HH:MM)", InsertKeyTag)
        keyMenu.Add("Dynamic Text", mDynamic)

        btnInsertKey.OnEvent("Click", (*) => keyMenu.Show())

        btnTranslate.OnEvent("Click", (*) => OnTranslate())

        OnTranslate() {
            if (translating)
                return
            popup.Opt("+OwnDialogs")
            srcText := Trim(edtMsg.Value)
            if (srcText == "")
                return

            langMap := ["ko", "en", "pl", "de", "fr", "es"]
            targetLang := langMap[ddlLang.Value]

            translating := true
            translateCancelled := false
            busyControls := [edtTitle, ddlTargetSlot, ddlLang, btnTranslate, btnInsertKey, edtMsg, btnConfirm]
            ; Move keyboard focus to Cancel before disabling the focused Translate
            ; button so Esc and Tab continue working throughout the request.
            try btnCancel.Focus()
            for ctrl in busyControls
                ctrl.Enabled := false
            btnTranslate.Text := "Working…"

            translatedText := ""
            try {
                ; Cancel and Esc remain enabled while polling so slow or blocked
                ; corporate proxies never freeze the popup.
                translatedText := GoogleTranslate(srcText, targetLang, () => translateCancelled)
            } finally {
                translating := false
                if (!translateCancelled && popup != "" && WinExist(popup.Hwnd)) {
                    for ctrl in busyControls
                        ctrl.Enabled := true
                    btnTranslate.Text := "🌐 Translate"
                    try edtMsg.Focus()
                }
            }

            if (translateCancelled || popup == "" || !WinExist(popup.Hwnd))
                return

            if (translatedText != "") {
                edtMsg.Value := translatedText
                MoveMsgCaretToEnd()
            } else {
                popup.Opt("+OwnDialogs")
                MsgBox("Translation failed.`n`nThe service could not be reached, or it returned"
                    . " nothing usable. Your text was left unchanged.", "Translation Failed", 262160)
            }
        }

        popup.SetFont("s10 cWhite bold", "Segoe UI")
        btnConfirm := popup.Add("Button", "x225 y230 w190 h35 Default", isEdit ? "💾 Modify Prompt" : "➕ Add Prompt")
        popup.SetFont("s10 cBlack norm", "Segoe UI")
        btnConfirm.OnEvent("Click", (*) => OnConfirm())
        PopupRegisterCtrlEnter(popup, (*) => OnConfirm())

        btnCancel := popup.Add("Button", "x15 y230 w190 h35", "Cancel")
        btnCancel.OnEvent("Click", (*) => CleanUpAndClose())

        OnConfirm() {
            if (translating)
                return
            popup.Opt("+OwnDialogs")
            t := Trim(edtTitle.Value)
            m := Trim(edtMsg.Value)
            if (t == "") {
                MsgBox("⚠️ Please enter a title.", "Warning", 262192)
                return
            }
            if (!IsPlainIniKeySafe(t)) {
                MsgBox("⚠️ " . GetIniKeyRuleMessage(), "Invalid Prompt Title", 262192)
                return
            }

            targetDropdownIdx := ddlTargetSlot.Value
            targetNum := Mod(targetDropdownIdx, 10)

            ; Apply this one change to the slots as they are on disk now. The
            ; copy in memory is the one the window opened with, and saving it
            ; would overwrite all ten slots, losing anything changed in the
            ; file meanwhile (App Info's Open buttons, a synced copy).
            ; Strict: a file that cannot be read must not pass for empty slots,
            ; which an added prompt would then be saved over.
            try read := PromptManager.ReadDiskData()
            catch Error as err {
                MsgBox("❌ The prompt file could not be read, so nothing was saved.`n`nError: " . err.Message,
                    "Save Failed", 262160)
                return
            }
            ; The file now stores prompts another way than when this tab read
            ; it: merging into it would save every slot read the other way.
            if (this.diskEncoding != "" && read.Data.Encoding != this.diskEncoding) {
                this.TakeDiskData(read)
                this.UpdateSlotChoices()
                this.RefreshList()
                ConfigReportChangedOutside()
                return
            }
            latest := read.Data.Prompts
            onDisk := ConfigCloneData(latest)
            this.slotNames := read.Data.Names
            if read.HasOwnProp("Parsed")
                this.slotNamesFingerprint := ConfigListFingerprint(read.Parsed, "SlotNames")
            this.diskEncoding := read.Data.Encoding
            this.UpdateSlotChoices()
            if !PromptApplyEdit(latest, currNum, targetNum, isEdit, editIdx, origTitle, origMsg, t, m) {
                this.localData := latest
                this.lastGood := onDisk
                this.diskFingerprint := read.Fingerprint
                this.readOk := true
                this.RefreshList()
                MsgBox("⚠️ This prompt was changed outside this window while you were editing. Close and reopen it before saving.",
                    "Prompt List Changed", 262192)
                return
            }

            ; Check the resulting slot size before saving, so an over-long
            ; prompt is refused instead of being written as a section Windows
            ; cannot read back (which the next save turns into deletion).
            limitWarning := ConfigCheckPromptSlotLimit(latest[targetNum])
            if (limitWarning != "") {
                MsgBox("⚠️ " . limitWarning, "Prompt Slot Too Large", 262192)
                return
            }

            movedSlot := (targetNum != currNum)
            this.localData := latest
            this.lastGood := onDisk
            this.diskFingerprint := read.Fingerprint
            this.readOk := true
            if !this.SaveSettings(false)
                return
            if (movedSlot) {
                this.ddlNumpad.Choose(targetDropdownIdx)
                this.RefreshList(this.localData[targetNum].Length)
            } else {
                this.RefreshList(isEdit ? editIdx : this.localData[currNum].Length)
            }
            CleanUpAndClose()
            if (isEdit && movedSlot)
                this.ShowAutoSaveFeedback("✅ Prompt moved to " . this.slotKeySuffix . " " . targetNum)
            else
                this.ShowAutoSaveFeedback(isEdit ? "✅ Prompt saved and applied" : "✅ Prompt added and applied")
        }

        ShowCenteredOnMouse(popup, "w430 h280")
        } catch Error as err {
            CleanUpAndClose()
            throw err
        }
    }

    EditSelectedItem() {
        idx := this.lbItems.Value
        currNum := this.CurrentSlotNum()
        if (idx > 0 && idx <= this.localData[currNum].Length) {
            this.ShowEditPopup(true, idx)
        }
    }

    UpdateSlotHeader() {
        settings := ConfigGetFallbackAppSettings()
        try settings := ConfigReadAppSettings()
        migrated := MigratePromptModifier(settings.PromptModifier, settings.PromptUseNumpad)
        friendlyMod := FormatHotkeyDisplay(migrated.Mod)
        this.slotKeySuffix := migrated.UseNumpad ? "Numpad" : "Number"
        if this.HasOwnProp("txtSlotHeader")
            this.txtSlotHeader.Value := "① Select Slot (" . friendlyMod . this.slotKeySuffix . "):"
    }

    ; Re-reads this tab's settings from disk. The dashboard is created once and
    ; only hidden on close, and every save rewrites the whole section from
    ; memory — so without this, edits made to the file meanwhile (App Info's
    ; Open buttons invite exactly that) are overwritten by the stale snapshot.
    ReloadFromDisk() {
        if this.isEditingPopup
            return
        ; A file that cannot be read keeps the list shown and blocks saving it;
        ; the dashboard reports the error.
        try data := PromptManager.ReadDiskData()
        catch ConfigReadError as err {
            this.readOk := false
            throw err
        }
        this.TakeDiskData(data)
        this.UpdateSlotHeader()
        if this.HasOwnProp("ddlNumpad")
            this.UpdateSlotChoices()
    }

    ; Slots 1-9 then 0, the order of the number row. A named slot shows its
    ; name after the key, e.g. "Numpad 1 · Outlook".
    BuildSlotChoices() {
        choices := []
        loop 10 {
            slotNum := Mod(A_Index, 10)
            label := this.slotKeySuffix . " " . slotNum
            if (this.slotNames[slotNum] != "")
                label .= " · " . this.slotNames[slotNum]
            choices.Push(label)
        }
        return choices
    }

    ; Rebuilds the dropdown text without moving the selection; Choose raises
    ; no Change event, so the list below stays as it is.
    UpdateSlotChoices() {
        selected := this.ddlNumpad.Value
        this.ddlNumpad.Delete()
        this.ddlNumpad.Add(this.BuildSlotChoices())
        this.ddlNumpad.Choose(selected ? selected : 1)
    }

    ; The dropdown position maps straight to the slot number (see
    ; BuildSlotChoices). Its text cannot be parsed for it: it carries the name.
    CurrentSlotNum() {
        return Mod(this.ddlNumpad.Value, 10)
    }

    RenameSlot(guiObj) {
        if !this.readOk {
            ConfigReportReadBlocked()
            return
        }
        slotNum := this.CurrentSlotNum()
        oldName := this.slotNames[slotNum]
        maxLength := ConfigGetMaxPromptSlotNameLength()

        guiObj.Opt("+OwnDialogs")
        ib := InputBox("Name for slot " . slotNum . " (e.g. Outlook, Edge), up to " . maxLength . " characters."
            . "`nLeave it empty to remove the name.", "Name Slot", "w380 h140", oldName)
        if (ib.Result != "OK")
            return
        newName := ConfigNormalizePromptSlotName(ib.Value)
        if (newName == oldName)
            return
        if (StrLen(newName) > maxLength) {
            MsgBox("⚠️ A slot name can be up to " . maxLength . " characters.", "Name Too Long", 262192)
            return
        }

        overwroteWarning := ""
        try {
            written := ConfigWritePromptSlotName(slotNum, newName, this.slotNamesFingerprint)
        } catch SettingsOverwroteConcurrentError as err {
            written := err.Result
            overwroteWarning := err.Message
        } catch ConfigChangedError {
            reloaded := true
            try this.ReloadFromDisk()
            catch
                reloaded := false
            if (!reloaded)
                this.UpdateSlotChoices()
            this.RefreshList()
            if (reloaded)
                ConfigReportChangedOutside()
            else
                MsgBox("❌ The slot name could not be saved because the file changed and could not be reloaded.", "Save Failed", 262160)
            return
        } catch Error as err {
            MsgBox("❌ The slot name could not be saved.`n`nError: " . err.Message, "Save Failed", 262160)
            return
        }
        try this.slotNames := ConfigReadParsed(Map("Prompts", written.Parsed), ConfigReadPromptSlotNames)
        this.slotNamesFingerprint := written.Fingerprint
        this.UpdateSlotChoices()
        if (overwroteWarning != "")
            MsgBox("⚠️ " . overwroteWarning, "Saved (Backup Preserved)", 262192)
        else
            this.ShowAutoSaveFeedback(newName == "" ? "✅ Slot name removed" : "✅ Slot name saved")
    }

    RefreshList(targetIdx := 0) {
        currNum := this.CurrentSlotNum()

        listData := []
        for idx, item in this.localData[currNum] {
            listData.Push(item.Title)
        }
        SetListBoxItems(this.lbItems, listData, "This slot is empty. Click ➕ New.")

        if (targetIdx > 0 && targetIdx <= listData.Length) {
            this.lbItems.Choose(targetIdx)
        }
        this.UpdatePreview()
    }

    UpdatePreview() {
        idx := this.lbItems.Value
        currNum := this.CurrentSlotNum()
        if (idx > 0 && idx <= this.localData[currNum].Length) {
            this.edtPreview.Value := this.localData[currNum][idx].Msg
        } else {
            this.edtPreview.Value := ""
        }
        UpdateSelectionButtons(this.lbItems, this.selectionButtons, this.btnAdd)
    }

    MoveItem(dir) {
        currNum := this.CurrentSlotNum()
        idx := this.lbItems.Value
        if (idx == 0)
            return

        targetIdx := idx + dir
        if (targetIdx < 1 || targetIdx > this.localData[currNum].Length)
            return

        temp := this.localData[currNum][idx]
        this.localData[currNum][idx] := this.localData[currNum][targetIdx]
        this.localData[currNum][targetIdx] := temp

        if this.SaveSettings(false) {
            this.RefreshList(targetIdx)
            this.ShowAutoSaveFeedback()
        }
    }

    DeleteItem() {
        currNum := this.CurrentSlotNum()
        selIdx := this.lbItems.Value

        if (selIdx == 0)
            return

        itemTitle := this.localData[currNum][selIdx].Title
        msgRes := MsgBox("❓ Are you sure you want to delete this prompt?`n`n[" . itemTitle . "]", "Confirm Delete", 262436)
        if (msgRes != "Yes")
            return

        this.localData[currNum].RemoveAt(selIdx)

        targetIdx := selIdx > this.localData[currNum].Length ? this.localData[currNum].Length : selIdx
        if this.SaveSettings(false) {
            this.RefreshList(targetIdx)
            this.ShowAutoSaveFeedback("✅ Prompt deleted and applied")
        }
    }

    IsDirty() {
        return false
    }

    RequestReset() {
        if (this.HasOwnProp("dashboardResetHandler"))
            this.dashboardResetHandler.Call("Prompts")
        else
            ResetToDefaults("Prompts")
    }

    SaveSettings(showFeedback := true) {
        if !this.readOk {
            this.localData := ConfigCloneData(this.lastGood)
            this.RefreshList()
            ConfigReportReadBlocked()
            return false
        }
        overwroteWarning := ""
        try {
            written := ConfigWritePromptData(this.localData, , this.diskFingerprint)
        } catch SettingsOverwroteConcurrentError as err {
            written := err.Result
            overwroteWarning := err.Message
        } catch Error as err {
            ; The file is unchanged by this save: show it as it is now, or, if
            ; it cannot be read either, the list last known to be on it.
            previousFingerprint := this.diskFingerprint
            reloaded := true
            try this.TakeDiskData(PromptManager.ReadDiskData())
            catch {
                reloaded := false
                this.localData := ConfigCloneData(this.lastGood)
                this.readOk := false
            }
            if (reloaded && this.HasOwnProp("ddlNumpad"))
                this.UpdateSlotChoices()
            this.RefreshList()
            if (reloaded && (err is ConfigChangedError || this.diskFingerprint !== previousFingerprint)) {
                UpdateInlineStatus(this.txtStatus, "⚠️ File changed outside — list reloaded", true)
                ConfigReportChangedOutside()
            } else {
                UpdateInlineStatus(this.txtStatus, "⚠️ Save failed — previous list kept", true)
                MsgBox("❌ The prompt change could not be saved and was not applied.`n`nError: " . err.Message,
                    "Save Failed", 262160)
            }
            return false
        }
        ; Keep the copy in memory equal to what the file reads back — a save
        ; does not round-trip text exactly (CRLF, outer whitespace), and the
        ; edit popup compares the file against this copy — taken from the
        ; copy that became the file: reading the file again could take a
        ; change made since for this save's own.
        try {
            stored := ConfigReadParsed(Map("Prompts", written.Parsed), () => { Prompts: ConfigReadPromptData(), Encoding: ConfigReadPromptEncodingVersion() })
            this.localData := stored.Prompts
            ; A legacy file is stored in the current encoding by this save.
            this.diskEncoding := stored.Encoding
        }
        this.lastGood := ConfigCloneData(this.localData)
        this.diskFingerprint := written.Fingerprint
        if written.HasOwnProp("Parsed")
            this.slotNamesFingerprint := ConfigListFingerprint(written.Parsed, "SlotNames")
        if (overwroteWarning != "")
            MsgBox("⚠️ " . overwroteWarning, "Saved (Backup Preserved)", 262192)
        else if showFeedback
            this.ShowAutoSaveFeedback()
        return true
    }

    ShowAutoSaveFeedback(message := "✅ Saved and applied") {
        if this.HasOwnProp("txtStatus")
            UpdateInlineStatus(this.txtStatus, message, false)
        ShowFeedbackToolTip(message)
    }
}
