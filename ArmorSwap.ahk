#Requires AutoHotkey v2.0
#SingleInstance Force

; ==========================================================================
; Armor Swap - AutoHotkey v2 macro that hotkey-swaps Minecraft armor pieces.
;
; A one-time calibration wizard captures 8 screen coordinates (4 equipped
; armor slots + 4 inventory slots). Afterwards, pressing the configured
; hotkey opens the inventory and click-swaps all four armor pieces, then
; closes the inventory again.
;
; Settings (hotkey, delay, and calibrated coordinates) are stored in
; settings.ini next to the script. Delete settings.ini (or use
; "Recalibrate") to run the wizard again.
; ==========================================================================

; ========== DEFAULT SETTINGS ==========
global currentHotkey := "F6"
global delay := 35
global isCalibrating := false
global calibrationStep := 0
global calibrationData := Map()

; Minimum click delay in ms. Too-fast clicks can be dropped by the game.
global MIN_DELAY := 5

; Equipped armor slot coordinates (on character model)
global equipHelmet := [0, 0]
global equipChest := [0, 0]
global equipLegs := [0, 0]
global equipBoots := [0, 0]

; Inventory slots - where the spare armor is stored
global invHelmet := [0, 0]
global invChest := [0, 0]
global invLegs := [0, 0]
global invBoots := [0, 0]

; ========== SETTINGS FILE ==========
settingsFile := A_ScriptDir "\settings.ini"

; ========== CHECK FIRST LAUNCH ==========
if !FileExist(settingsFile) {
    ; First launch - start calibration wizard
    StartCalibrationWizard()
} else {
    LoadSettings()
    ShowMainGui()
}

; ========== CALIBRATION WIZARD ==========
StartCalibrationWizard() {
    global isCalibrating, calibrationStep, wizardGui, wizardText, wizardSubText

    isCalibrating := true
    calibrationStep := 0

    wizardGui := Gui("+AlwaysOnTop +ToolWindow", "Armor Swap - First Time Setup")
    wizardGui.SetFont("s12", "Segoe UI")
    wizardGui.BackColor := "0d0d0d"

    wizardGui.SetFont("s20 bold cDC143C")
    wizardGui.AddText("xm y20 w450 Center vTitle", "ARMOR SWAP")

    wizardGui.SetFont("s8 norm c8B0000")
    wizardGui.AddText("xm y+2 w450 Center", "Minecraft armor swap macro")

    wizardGui.SetFont("s11 norm cWhite")
    wizardGui.AddText("xm y+25 w450 Center vMainText", "Let's calibrate your click positions.`n`nOpen your Minecraft inventory (fullscreen)`nand click Start when ready.")

    wizardGui.SetFont("s9 c666666")
    wizardGui.AddText("xm y+15 w450 Center vSubText", "You'll click on 8 slots total: 4 equipped + 4 inventory")

    wizardGui.SetFont("s11 norm")
    global startBtn := wizardGui.AddButton("xm+150 y+30 w150 h40 vStartBtn", "Start Calibration")
    startBtn.OnEvent("Click", BeginCalibration)

    wizardGui.OnEvent("Close", CleanExit)
    wizardGui.Show("w470 h290")
}

BeginCalibration(*) {
    global calibrationStep, wizardGui, startBtn

    ; Countdown so user can click into Minecraft
    startBtn.Opt("+Disabled")
    Loop 3 {
        wizardGui["StartBtn"].Text := "Starting in " (4 - A_Index) "..."
        Sleep(1000)
    }

    wizardGui.Destroy()
    calibrationStep := 1
    ShowCalibrationOverlay()
}

ShowCalibrationOverlay() {
    global calibrationStep, overlayGui, instructionGui

    steps := [
        {name: "equipHelmet", label: "EQUIPPED HELMET", desc: "Click on your EQUIPPED helmet slot (on your character)"},
        {name: "equipChest", label: "EQUIPPED CHESTPLATE", desc: "Click on your EQUIPPED chestplate slot"},
        {name: "equipLegs", label: "EQUIPPED LEGGINGS", desc: "Click on your EQUIPPED leggings slot"},
        {name: "equipBoots", label: "EQUIPPED BOOTS", desc: "Click on your EQUIPPED boots slot"},
        {name: "invHelmet", label: "INVENTORY HELMET", desc: "Click the INVENTORY slot where you'll store the spare helmet"},
        {name: "invChest", label: "INVENTORY CHESTPLATE", desc: "Click the INVENTORY slot for spare chestplate"},
        {name: "invLegs", label: "INVENTORY LEGGINGS", desc: "Click the INVENTORY slot for spare leggings"},
        {name: "invBoots", label: "INVENTORY BOOTS", desc: "Click the INVENTORY slot for spare boots"}
    ]

    if (calibrationStep > steps.Length) {
        FinishCalibration()
        return
    }

    step := steps[calibrationStep]

    ; Instruction window at top of screen
    instructionGui := Gui("+AlwaysOnTop -Caption +ToolWindow")
    instructionGui.BackColor := "0d0d0d"

    instructionGui.SetFont("s14 bold cDC143C")
    instructionGui.AddText("xm y15 w500 Center", "Step " calibrationStep " of 8: " step.label)

    instructionGui.SetFont("s11 norm cWhite")
    instructionGui.AddText("xm y+10 w500 Center", step.desc)

    instructionGui.SetFont("s9 c666666")
    instructionGui.AddText("xm y+10 w500 Center", "Press ESC to cancel")

    instructionGui.Show("w520 h110 x" (A_ScreenWidth - 520) // 2 " y30 NoActivate")

    ; Set up click capture
    Hotkey("~LButton", CaptureClick, "On")
    Hotkey("Escape", CancelCalibration, "On")
}

CaptureClick(thisHotkey) {
    global calibrationStep, calibrationData, instructionGui

    MouseGetPos(&mx, &my)

    steps := ["equipHelmet", "equipChest", "equipLegs", "equipBoots", "invHelmet", "invChest", "invLegs", "invBoots"]

    if (calibrationStep >= 1 && calibrationStep <= steps.Length) {
        calibrationData[steps[calibrationStep]] := [mx, my]

        ; Visual feedback - small flash at the captured point
        feedbackGui := Gui("+AlwaysOnTop -Caption +ToolWindow")
        feedbackGui.BackColor := "DC143C"
        feedbackGui.Show("w20 h20 x" (mx - 10) " y" (my - 10) " NoActivate")
        SetTimer(() => feedbackGui.Destroy(), -200)

        calibrationStep++

        try instructionGui.Destroy()

        Sleep(300)  ; Brief pause between clicks
        ShowCalibrationOverlay()
    }
}

CancelCalibration(thisHotkey) {
    global instructionGui, isCalibrating

    Hotkey("~LButton", CaptureClick, "Off")
    Hotkey("Escape", CancelCalibration, "Off")

    try instructionGui.Destroy()

    isCalibrating := false
    CleanExit()
}

FinishCalibration() {
    global calibrationData, isCalibrating
    global equipHelmet, equipChest, equipLegs, equipBoots
    global invHelmet, invChest, invLegs, invBoots

    Hotkey("~LButton", CaptureClick, "Off")
    Hotkey("Escape", CancelCalibration, "Off")

    ; Apply calibration data
    equipHelmet := calibrationData["equipHelmet"]
    equipChest := calibrationData["equipChest"]
    equipLegs := calibrationData["equipLegs"]
    equipBoots := calibrationData["equipBoots"]
    invHelmet := calibrationData["invHelmet"]
    invChest := calibrationData["invChest"]
    invLegs := calibrationData["invLegs"]
    invBoots := calibrationData["invBoots"]

    isCalibrating := false

    ; Save settings
    SaveSettings()

    ; Show success message
    successGui := Gui("+AlwaysOnTop", "Armor Swap - Ready!")
    successGui.SetFont("s12", "Segoe UI")
    successGui.BackColor := "0d0d0d"

    successGui.SetFont("s16 bold cDC143C")
    successGui.AddText("xm y20 w350 Center", "CALIBRATION COMPLETE")

    successGui.SetFont("s8 norm c8B0000")
    successGui.AddText("xm y+2 w350 Center", "Minecraft armor swap macro")

    successGui.SetFont("s10 norm cWhite")
    successGui.AddText("xm y+20 w350 Center", "Your click positions have been saved.`n`nPress " currentHotkey " in Minecraft to swap armor!")

    successGui.SetFont("s10 norm")
    doneBtn := successGui.AddButton("xm+100 y+25 w150 h35", "Let's Go")
    doneBtn.OnEvent("Click", (*) => (successGui.Destroy(), ShowMainGui()))

    successGui.Show("w370 h200")
}

; ========== LOAD/SAVE SETTINGS ==========
LoadSettings() {
    global settingsFile, currentHotkey, delay, MIN_DELAY
    global equipHelmet, equipChest, equipLegs, equipBoots
    global invHelmet, invChest, invLegs, invBoots

    currentHotkey := IniRead(settingsFile, "Hotkey", "Key", "F6")
    delay := Integer(IniRead(settingsFile, "Settings", "Delay", "35"))
    if (delay < MIN_DELAY)
        delay := MIN_DELAY

    equipHelmet := StrSplit(IniRead(settingsFile, "EquipSlots", "Helmet", "0,0"), ",")
    equipChest := StrSplit(IniRead(settingsFile, "EquipSlots", "Chest", "0,0"), ",")
    equipLegs := StrSplit(IniRead(settingsFile, "EquipSlots", "Legs", "0,0"), ",")
    equipBoots := StrSplit(IniRead(settingsFile, "EquipSlots", "Boots", "0,0"), ",")

    invHelmet := StrSplit(IniRead(settingsFile, "InvSlots", "Helmet", "0,0"), ",")
    invChest := StrSplit(IniRead(settingsFile, "InvSlots", "Chest", "0,0"), ",")
    invLegs := StrSplit(IniRead(settingsFile, "InvSlots", "Legs", "0,0"), ",")
    invBoots := StrSplit(IniRead(settingsFile, "InvSlots", "Boots", "0,0"), ",")

    ; Convert to integers
    equipHelmet := [Integer(equipHelmet[1]), Integer(equipHelmet[2])]
    equipChest := [Integer(equipChest[1]), Integer(equipChest[2])]
    equipLegs := [Integer(equipLegs[1]), Integer(equipLegs[2])]
    equipBoots := [Integer(equipBoots[1]), Integer(equipBoots[2])]
    invHelmet := [Integer(invHelmet[1]), Integer(invHelmet[2])]
    invChest := [Integer(invChest[1]), Integer(invChest[2])]
    invLegs := [Integer(invLegs[1]), Integer(invLegs[2])]
    invBoots := [Integer(invBoots[1]), Integer(invBoots[2])]

    RegisterHotkey()
}

SaveSettings() {
    global settingsFile, currentHotkey, delay
    global equipHelmet, equipChest, equipLegs, equipBoots
    global invHelmet, invChest, invLegs, invBoots

    IniWrite(currentHotkey, settingsFile, "Hotkey", "Key")
    IniWrite(delay, settingsFile, "Settings", "Delay")

    IniWrite(equipHelmet[1] "," equipHelmet[2], settingsFile, "EquipSlots", "Helmet")
    IniWrite(equipChest[1] "," equipChest[2], settingsFile, "EquipSlots", "Chest")
    IniWrite(equipLegs[1] "," equipLegs[2], settingsFile, "EquipSlots", "Legs")
    IniWrite(equipBoots[1] "," equipBoots[2], settingsFile, "EquipSlots", "Boots")

    IniWrite(invHelmet[1] "," invHelmet[2], settingsFile, "InvSlots", "Helmet")
    IniWrite(invChest[1] "," invChest[2], settingsFile, "InvSlots", "Chest")
    IniWrite(invLegs[1] "," invLegs[2], settingsFile, "InvSlots", "Legs")
    IniWrite(invBoots[1] "," invBoots[2], settingsFile, "InvSlots", "Boots")
}

RegisterHotkey() {
    global currentHotkey
    try {
        Hotkey(currentHotkey, DoArmorSwap, "On")
    }
}

UnregisterHotkey() {
    global currentHotkey
    try {
        Hotkey(currentHotkey, DoArmorSwap, "Off")
    }
}

; ========== CLEAN EXIT HANDLER ==========
CleanExit(*) {
    UnregisterHotkey()
    ExitApp()
}

OnExit(ExitHandler)
ExitHandler(exitReason, exitCode) {
    UnregisterHotkey()
    return 0  ; Allow exit to proceed
}

; ========== MAIN GUI ==========
ShowMainGui() {
    global mainGui, currentHotkey, delay, hotkeyList, delayEdit

    mainGui := Gui("+AlwaysOnTop", "Armor Swap")
    mainGui.SetFont("s10", "Segoe UI")
    mainGui.BackColor := "0d0d0d"

    ; Header
    mainGui.SetFont("s18 bold cDC143C")
    mainGui.AddText("xm y15 w380 Center", "ARMOR SWAP")

    mainGui.SetFont("s8 norm c8B0000")
    mainGui.AddText("xm y+2 w380 Center", "Minecraft armor swap macro")

    ; Settings
    mainGui.SetFont("s10 norm cWhite")
    mainGui.AddText("xm y+25", "Swap Hotkey:")
    hotkeyList := mainGui.AddDropDownList("x+10 yp-3 w80", ["F1","F2","F3","F4","F5","F6","F7","F8","F9","F10","F11","F12"])
    hotkeyList.Text := currentHotkey

    mainGui.SetFont("s10 norm cWhite")
    mainGui.AddText("xm y+15", "Click Delay (ms):")
    delayEdit := mainGui.AddEdit("x+10 yp-3 w80 Number Background0d0d0d cWhite", delay)

    ; Status
    mainGui.SetFont("s10 cFF4444")
    mainGui.AddText("xm y+25 w380 Center vStatus", "Ready - Press " currentHotkey " to swap")

    ; Buttons
    mainGui.SetFont("s10 norm cWhite")
    mainGui.AddButton("xm y+20 w120 h35", "Recalibrate").OnEvent("Click", StartRecalibration)
    mainGui.AddButton("x+10 yp w120 h35", "Save Settings").OnEvent("Click", SaveBtn)
    mainGui.AddButton("x+10 yp w120 h35", "Test Swap").OnEvent("Click", TestSwap)

    ; Instructions
    mainGui.SetFont("s9 c666666")
    mainGui.AddText("xm y+20 w380", "Put spare armor in the 4 inventory slots you calibrated.`nPress your hotkey to swap between equipped and inventory armor.")

    mainGui.OnEvent("Close", CleanExit)
    mainGui.Show("w400 h280")

    RegisterHotkey()
}

; ========== BUTTON HANDLERS ==========
SaveBtn(*) {
    global currentHotkey, delay, hotkeyList, delayEdit, mainGui, MIN_DELAY
    UnregisterHotkey()
    currentHotkey := hotkeyList.Text
    delay := Integer(delayEdit.Value)
    if (delay < MIN_DELAY)
        delay := MIN_DELAY
    RegisterHotkey()
    SaveSettings()
    mainGui["Status"].Text := "Settings saved! Press " currentHotkey " to swap"
}

TestSwap(*) {
    global mainGui, currentHotkey
    mainGui["Status"].Text := "Testing in 3 seconds... Open Minecraft inventory!"
    Sleep(3000)
    DoArmorSwap("")
    mainGui["Status"].Text := "Ready - Press " currentHotkey " in Minecraft"
}

StartRecalibration(*) {
    global mainGui, settingsFile
    mainGui.Destroy()
    try FileDelete(settingsFile)
    StartCalibrationWizard()
}

; ========== ARMOR SWAP FUNCTION ==========
DoArmorSwap(thisHotkey) {
    global delay, equipHelmet, equipChest, equipLegs, equipBoots
    global invHelmet, invChest, invLegs, invBoots, isCalibrating

    if (isCalibrating)
        return

    ; Guard against running before calibration - uncalibrated slots are
    ; [0, 0], which would blindly click the top-left corner of the screen.
    if (!SlotsCalibrated())
        return

    Send "e"
    Sleep 50

    SwapPiece(invHelmet, equipHelmet)
    SwapPiece(invChest, equipChest)
    SwapPiece(invLegs, equipLegs)
    SwapPiece(invBoots, equipBoots)

    Send "e"
}

; Returns true only if every calibrated coordinate is non-zero.
SlotsCalibrated() {
    global equipHelmet, equipChest, equipLegs, equipBoots
    global invHelmet, invChest, invLegs, invBoots

    for slot in [equipHelmet, equipChest, equipLegs, equipBoots,
                 invHelmet, invChest, invLegs, invBoots] {
        if (slot[1] = 0 && slot[2] = 0)
            return false
    }
    return true
}

SwapPiece(invSlot, equipSlot) {
    global delay
    Click invSlot[1], invSlot[2]
    Sleep delay
    Click equipSlot[1], equipSlot[2]
    Sleep delay
    Click invSlot[1], invSlot[2]
    Sleep delay
}
