#Requires AutoHotkey v2.0
#Include _TestHarness.ahk
; One press of a quick prompt hotkey runs the first prompt of its slot, whoever
; pressed it. The prompt used to be picked by finding the key still physically
; down after the hotkey fired, so a mouse button that Logi Options+ maps to
; Alt+Numpad4 fired the hotkey and ran nothing: AutoHotkey does not count keys a
; program sends as physical while its keyboard hook is installed.
;
; Key state, time and timers are simulated below, so nothing is typed, shown or
; pasted. Each prompt is a {Wait:n} tag; the simulated Sleep records which ran.

#Include ..\src\lib\PromptRuntime.ahk
TestInitSettingsEnv("prompt-tap-tests")

global g_now := 0, g_presses := [], g_ran := [], g_interrupts := [], g_running := Map(), g_timers := Map(), g_toolTip := "", g_shown := []

Sleep(ms) {
    global g_now, g_ran
    if (ms >= 7001 && ms <= 7003)
        g_ran.Push({ Prompt: ms - 7000, At: g_now })
    g_now += ms
    if (g_now > 60000)
        throw Error("The prompt hotkey never finished")
    ; A sleeping hotkey thread is where another hotkey gets to run.
    if (g_interrupts.Length && g_now >= g_interrupts[1].At) {
        next := g_interrupts.RemoveAt(1)
        FireHotkey(next.Slot, next.Hotkey)
    }
    RunDueTimers()
}

GetKeyState(key, mode?) {
    if (IsSet(mode) && mode != "P")
        throw ValueError("The real GetKeyState rejects this mode: '" . mode . "'")
    for press in g_presses {
        if (press.Key = key && g_now >= press.Down && g_now < press.Up && (press.ByHand || !IsSet(mode)))
            return true
    }
    return false
}

KeyWait(key, options) {
    if !RegExMatch(options, "^D T(0\.\d+)$", &wait)
        throw Error("Unexpected KeyWait options: " . options)
    deadline := g_now + Round(wait[1] * 1000)
    while (g_now < deadline) {
        if GetKeyState(key, "P")
            return true
        Sleep(10)
    }
    return false
}

; Timers wait their turn, as the real ones do: they fire during a later Sleep or
; once the hotkey is done.
SetTimer(callback, period := 250) {
    if (period == 0) {
        if g_timers.Has(callback)
            g_timers.Delete(callback)
    } else {
        g_timers[callback] := g_now + Abs(period)
    }
}

RunDueTimers() {
    for callback, at in g_timers.Clone() {
        if (at <= g_now && g_timers.Has(callback)) {
            g_timers.Delete(callback)
            callback()
        }
    }
}

ToolTip(text := "", *) {
    global g_toolTip := text
    g_shown.Push({ At: g_now, Text: text })
}

; What the tooltip said at a given moment of the last press.
ShownAt(at) {
    text := ""
    for change in g_shown {
        if (change.At <= at)
            text := change.Text
    }
    return text
}

Hand(key, down, up) => { Key: key, Down: down, Up: up, ByHand: true }
Program(key, down, up) => { Key: key, Down: down, Up: up, ByHand: false }

; AutoHotkey drops a hotkey whose previous press is still being handled.
FireHotkey(slot, hotkeyText) {
    if g_running.Has(hotkeyText)
        return
    g_running[hotkeyText] := true
    ProcessQuickPrompt(slot, hotkeyText)
    g_running.Delete(hotkeyText)
}

; Presses the hotkey at time 0; the code looks at the keys 5 ms later, the time
; it takes to read the slot. Returns "1@300": which prompt ran, and when.
Press(hotkeyText, presses, slot := 4, interrupts := []) {
    global g_now, g_presses, g_ran, g_interrupts, g_shown
    g_now := 5
    g_presses := presses
    g_ran := []
    g_shown := []
    g_interrupts := interrupts
    FireHotkey(slot, hotkeyText)
    while g_interrupts.Length {
        g_now := Max(g_now, g_interrupts[1].At)
        next := g_interrupts.RemoveAt(1)
        FireHotkey(next.Slot, next.Hotkey)
    }
    while g_timers.Count
        Sleep(10)
    AssertEqual(g_toolTip, "", "No tooltip is left on the screen (" . hotkeyText . ")")
    text := ""
    for run in g_ran
        text .= (text == "" ? "" : " ") . run.Prompt . "@" . run.At
    return text
}

RanPrompt(result) => RegExReplace(result, "@\d+")
RanAt(result) => Integer(RegExReplace(result, "^\d+@"))

ConfigEnsureDir(g_targetFolder)
FileAppend("[Meta]`r`nPromptEncoding=2`r`n[Numpad4]`r`nFirst={Wait:7001}`r`nSecond={Wait:7002}`r`n[Numpad6]`r`nOther={Wait:7003}`r`n",
    ConfigGetManagedFile("Prompts").Path, "UTF-16")

; --- Sent by a program (mouse software) ---
hk := "!Numpad4"
AssertEqual(RanPrompt(Press(hk, [])), "1", "Keys already released when the slot is read")
for held in [30, 100, 600, 1500] {
    result := Press(hk, [Program("LAlt", 0, held), Program("Numpad4", 0, held)])
    AssertEqual(RanPrompt(result), "1", "Mouse button held " . held . " ms is one tap")
    AssertTrue(RanAt(result) >= held, "Nothing is pasted while the program still holds Alt (" . held . " ms)")
}
for modifier in [["^", "LCtrl"], ["^", "RCtrl"], ["+", "LShift"], ["+", "RShift"], ["#", "LWin"], ["#", "RWin"], ["!", "RAlt"]] {
    result := Press(modifier[1] . "4", [Program(modifier[2], 0, 700), Program("4", 0, 50)])
    AssertEqual(RanPrompt(result), "1", modifier[2] . " sent by a program runs the first prompt")
    AssertTrue(RanAt(result) >= 700, modifier[2] . " sent by a program is waited for")
}

AssertEqual(Press(hk, [Program("LAlt", 0, 50000), Program("Numpad4", 0, 50)]), "", "A modifier that is never released cancels")
AssertTrue(g_now < 10000, "A stuck modifier is given up on in seconds")

; --- Pressed by hand ---
AssertEqual(RanPrompt(Press(hk, [Hand("LAlt", 0, 20000), Hand("Numpad4", 0, 80)])), "1", "A hand may hold the modifier as long as it likes")
AssertEqual(Press(hk, [Hand("LAlt", 0, 300), Hand("Numpad4", 0, 3), Hand("Escape", 70, 140)]), "", "A short Escape right after the tap cancels")
AssertEqual(Press(hk, [Hand("LAlt", 0, 50), Hand("Numpad4", 0, 3), Hand("Escape", 70, 90)]), "", "Escape cancels even if the modifier is up first")
AssertEqual(RanPrompt(Press(hk, [Hand("LAlt", 0, 3), Hand("Numpad4", 0, 3)])), "1", "A tap shorter than reading the slot")
AssertEqual(RanPrompt(Press(hk, [Hand("LAlt", 0, 500), Hand("Numpad4", 0, 80)])), "1", "One tap")
AssertEqual(RanPrompt(Press(hk, [Hand("LAlt", 0, 900), Hand("Numpad4", 0, 80), Hand("Numpad4", 400, 480)])), "2", "Two taps")
AssertEqual(RanPrompt(Press(hk, [Hand("LAlt", 0, 300), Hand("Numpad4", 0, 300)])), "2", "Holding the key steps on")
AssertEqual(Press(hk, [Hand("LAlt", 0, 1300), Hand("Numpad4", 0, 80), Hand("Numpad4", 400, 480), Hand("Numpad4", 800, 880)]), "", "The third tap is Nothing")
AssertEqual(RanPrompt(Press(hk, [Hand("LAlt", 0, 1700), Hand("Numpad4", 0, 80), Hand("Numpad4", 400, 480), Hand("Numpad4", 800, 880), Hand("Numpad4", 1200, 1280)])), "1", "The fourth tap starts over")
AssertEqual(Press(hk, [Hand("LAlt", 0, 900), Hand("Numpad4", 0, 80), Hand("Escape", 400, 480)]), "", "Escape cancels")
AssertEqual(Press(hk, [Hand("LAlt", 0, 80), Hand("Numpad4", 0, 80), Hand("Escape", 240, 270)]), "", "Escape cancels until the moment the prompt runs")
AssertEqual(Press("!Numpad5", [Hand("LAlt", 0, 300)], 5), "", "An empty slot runs nothing")

; --- Another slot's key while the modifiers are still down ---
AssertEqual(RanPrompt(Press(hk, [Hand("LAlt", 0, 900), Hand("Numpad4", 0, 80), Hand("Numpad6", 400, 480)], 4,
    [{ At: 400, Slot: 6, Hotkey: "!Numpad6" }])), "3", "The other slot's prompt runs, once")
AssertEqual(Press(hk, [Hand("LAlt", 0, 900), Hand("Numpad4", 0, 80), Hand("Numpad5", 400, 480)], 4,
    [{ At: 400, Slot: 5, Hotkey: "!Numpad5" }]), "", "An empty slot pressed last runs nothing")
AssertEqual(RanPrompt(Press(hk, [Hand("LAlt", 0, 1900), Hand("Numpad4", 0, 80), Hand("Numpad5", 400, 480), Hand("Numpad4", 800, 880)], 4,
    [{ At: 400, Slot: 5, Hotkey: "!Numpad5" }, { At: 800, Slot: 4, Hotkey: hk }])), "1", "Going back to the first slot starts it over")
AssertTrue(InStr(ShownAt(1800), "First"), "The empty slot's message does not take down the next slot's tooltip")

TestsPassed("PromptTapTests")
