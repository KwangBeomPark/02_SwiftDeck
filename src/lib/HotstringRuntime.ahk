#Requires AutoHotkey v2.0
#Include Config.ahk

; Runtime globals such as g_registeredHotstrings are initialized in SwiftDeck.ahk.

; Returns the triggers that could not be registered. Startup shows them here;
; the settings tab passes false and reports them itself, so that its own
; "saved and applied" message cannot paint over the warning.
LoadHotstrings(showFailures := true) {
    global g_registeredHotstrings

    ; Read first, strictly: a file that cannot be read — held by another
    ; program, or missing for a moment while it is replaced — raises
    ; ConfigReadError here, while the hotstrings already running are still
    ; registered, instead of reading as empty and switching them all off.
    hotstringData := ConfigReadStrict("Hotstrings", ConfigReadHotstringData)

    for hotstringSpec in g_registeredHotstrings {
        try Hotstring(hotstringSpec, , "Off")
    }
    g_registeredHotstrings := []

    failedItems := []

    ; No * option: AutoHotkey checks the trigger only after an ending character.
    for entry in HotstringBuildRuntimePlan(hotstringData) {
        try {
            Hotstring(entry.Spec, entry.Replacement)
            Hotstring(entry.Spec, , "On")
            g_registeredHotstrings.Push(entry.Spec)
        } catch {
            failedItems.Push(entry.Trigger)
        }
    }

    if (showFailures && failedItems.Length > 0)
        ShowFeedbackToolTip("⚠️ Failed hotstrings (" . failedItems.Length . "): " . FormatShortList(failedItems), 5000)
    return failedItems
}

; The AutoHotkey options an item registers with. A plain item fires only when
; the abbreviation starts a word, and keeps the ending character. An in-word
; item ("?O") also fires right after other letters and drops the ending
; character, so "Seoulm.m" + Space gives "Seoul·". It still waits for that
; ending character: "*" would fire at once inside text such as "team.mp4".
; AutoHotkey tells hotstrings apart by their text and the "?" option, and a
; re-registration keeps any option it leaves out, so a later mode that also
; uses "?" must switch "O" off explicitly ("O0").
HotstringBuildRuntimeSpec(item) {
    return (HotstringIsInWord(item) ? ":T?O:" : ":T:") . Trim(item.Key)
}

; What LoadHotstrings registers, in order: every item of a keyboard (Space)
; group. A trigger that repeats replaces the earlier entry, as re-registering
; the same plain trigger always did; otherwise a plain and an in-word item for
; one trigger would both stay active, since AutoHotkey keeps them apart.
HotstringBuildRuntimePlan(hotstringData) {
    plan := []
    planIndex := Map()
    planIndex.CaseSense := false  ; hotstring triggers ignore case
    for groupSection in hotstringData.GroupOrder {
        if !hotstringData.Data.Has(groupSection)
            continue
        if (HotstringGetRuntimeGroupType(groupSection) != "Space")
            continue
        for item in hotstringData.Data[groupSection] {
            triggerText := Trim(item.Key)
            replacementText := Trim(item.Val)
            if (triggerText == "" || replacementText == "")
                continue
            entry := { Trigger: triggerText, Spec: HotstringBuildRuntimeSpec(item), Replacement: replacementText }
            if planIndex.Has(triggerText) {
                plan[planIndex[triggerText]] := entry
            } else {
                plan.Push(entry)
                planIndex[triggerText] := plan.Length
            }
        }
    }
    return plan
}
