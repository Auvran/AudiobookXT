#NoEnv
#SingleInstance Force
SetBatchLines, -1
SendMode, Input
SetWorkingDir, %A_ScriptDir%
CoordMode, ToolTip, Screen

global gLastLblTime := ""
global gLastPx := -1
global gLastSelStart := -1
global gLastSelEnd := -1
global Spl_SuppressUI := 0
global Spl_Alias := "spl_audio_ui"
global Spl_Opened := false
global Spl_LenMs := 0
global WM_HSCROLL := 0x114
global TB_THUMBTRACK := 5
global TB_THUMBPOSITION := 4
global TB_ENDTRACK := 8
global TBM_GETPOS := 0x0400
global TBM_SETPOS := 0x0405
global TBM_SETRANGE := 0x0406
global TBM_SETPAGESIZE := 0x0415
global TBM_SETTICFREQ := 0x0414
global TBM_GETTHUMBRECT := 0x0419
global TBM_GETCHANNELRECT := 0x041A
global hWaveCtl := 0
global hWaveDC := 0
global hWaveBmp := 0
global hWaveOld := 0
global waveW := 0
global waveH := 0
global wavePen := 0
global waveAxisPen := 0
global wavePlayPen := 0
global waveSelPen := 0
global waveSelBrush := 0
global wavePeaksMin := ""
global wavePeaksMax := ""
global waveHasData := false
global hSeekSpl := 0
global progSetSpl := false
global draggingSpl := false
global wasPlayingSpl := false
global lastSeekSpl := 0
global splHoldPosMs := -1
global splIsPlaying := false
global splLoadedPath := ""
global gSplLastPosStr := ""
global gSplLastDurStr := ""
global Spl_MasterPath := A_ScriptDir "\Master.wav"
global Spl_SampleRate := 0
global Spl_Channels := 0
global Spl_BitsPerSample := 0
global Spl_BlockAlign := 0
global Spl_DataOffset := 0
global Spl_DataSize := 0
global Spl_TotalSamples := 0
global Spl_SelStartSm := 0
global Spl_SelEndSm := 0
global Spl_SnapZero := 1
global Spl_Loop := 0
global Spl_CrossfadeOn := 1
global Spl_CrossfadeMs := 10
global Spl_Zoom := 1
global Spl_ScrollSm := 0
global Spl_TmpClip := ""
global Spl_LastInsertDir := ""
global Spl_LastExportDir := ""
global Spl_DragMode := ""
global Spl_MouseDownWave := false
global Spl_SelectMode := 0
global gPendingNudge := 0
global gNudgeDir := 0
global gNudgeShift := 0
global gNudgeAlt := 0
global gui_Pending := 0
global gui_stMs := 0
global gui_enMs := 0
global gui_duSm := 0
global gui_duMs := 0
global gui_set_PosStr := ""
global gui_set_DurStr := ""
global gui_set_LblTime := ""
global gui_set_PlayCaption := ""
global gui_set_SliderPct := -1
global gui_set_StartSm := ""
global gui_set_EndSm := ""
global gui_set_DurSm := ""
global gui_set_StartMs := ""
global gui_set_EndMs := ""
global gui_set_DurMs := ""
global waveDrawing := false
global hWaveBGDC := 0
global hWaveBGBmp := 0
global hWaveBGOld := 0
global gLastWindowStart := -1
global gLastWindowEnd := -1
global gLastSelStartSm := -1
global gLastSelEndSm := -1

global Spl_SyncCoupled := 1
global gSplLastLblTime := ""
global gEditTimeline := []
global gUndoStack := []
global gRedoStack := []
global gDirty := 0
global Spl_PreviewPath := ""
global Spl_ClipboardPath := ""
global Spl_StageDir := A_Temp "\splicer_stage"
; 
Gui, Font, s10, Segoe UI
Gui, Margin, 12, 12

Gui, Add, Text, xm ym w60 h22 Right, File:
Gui, Add, Edit, x+8 w520 vSpl_Path, %Spl_MasterPath%
Gui, Add, Button, x+8 w80 gSpl_Load, Load
Gui, Add, Checkbox, x+8 w140 vSpl_SyncCoupled gSpl_OnSyncToggle Checked, Sync slider 1:1

Gui, Add, Text, xm y+10 w60 Right, Start ms:
Gui, Add, Edit, x+6 w80 vSpl_EdStartMs gSpl_OnStartEndChange
Gui, Add, Text, x+12 w60 Right, End ms:
Gui, Add, Edit, x+6 w80 vSpl_EdEndMs gSpl_OnStartEndChange
Gui, Add, Text, x+12 w80 Right, Duration ms:
Gui, Add, Edit, x+6 w90 vSpl_EdDurMs ReadOnly

Gui, Add, Text, xm y+6 w60 Right, Start smp:
Gui, Add, Edit, x+6 w90 vSpl_EdStartSm gSpl_OnStartEndChange
Gui, Add, Text, x+12 w60 Right, End smp:
Gui, Add, Edit, x+6 w90 vSpl_EdEndSm gSpl_OnStartEndChange
Gui, Add, Text, x+12 w70 Right, Dur smp:
Gui, Add, Edit, x+6 w90 vSpl_EdDurSm ReadOnly

Gui, Add, Checkbox, xm y+10 vSpl_Loop gSpl_OnLoopToggle, Loop
Gui, Add, Checkbox, x+12 vSpl_Snap gSpl_OnSnapToggle, Snap zero
Gui, Add, Checkbox, x+12 vSpl_CF gSpl_OnCFToogle, Crossfade
Gui, Add, Text, x+8 w50 Right, CF ms:
Gui, Add, Edit, x+6 w60 vSpl_CFMs gSpl_OnCFMsChange
Gui, Add, Button, x+30 w100 gSpl_Play, Play/Pause
Gui, Add, Button, x+8 w70 gSpl_Stop, Stop
Gui, Add, Button, x+8 w70 gSpl_Quit vSpl_CloseBtn, Close
Gui, Add, Text, xm y+10 w40 Right, Zoom:
Gui, Add, Button, x+6 w28 gSpl_ZoomOut, -
Gui, Add, Slider, x+6 w220 vSpl_ZoomBar Range1-10 ToolTip gSpl_ZoomSlide
Gui, Add, Button, x+6 w28 gSpl_ZoomIn, +

; 
Gui, Add, Button, x+30 w70 vSpl_SelectBtn gSpl_SelectToggle, Select
Gui, Add, Button, x+30 w70 vSpl_CutBtn gSpl_Cut, Cut
Gui, Add, Button, x+6  w70 vSpl_CopyBtn gSpl_Copy, Copy
Gui, Add, Button, x+6  w70 vSpl_DeleteBtn gSpl_Delete, Delete
Gui, Add, Button, x+6  w70 vSpl_PasteBtn gSpl_Paste, Paste
Gui, Add, Button, x+20 w70 vSpl_UndoBtn gSpl_Undo, Undo
Gui, Add, Button, x+6  w70 vSpl_RedoBtn gSpl_Redo, Redo
Gui, Add, Button, x+20 w100 vSpl_CommitBtn gSpl_Commit, Commit
; 

Gui, +HwndhGUI -MinimizeBox -MaximizeBox -SysMenu
; 
if (IsObject(A_Args))
{
    if (A_Args.MaxIndex() >= 2)
    {
        _owner := A_Args[2] + 0
        if (_owner)
            Gui, +Owner%_owner%
    }
    if (A_Args.MaxIndex() >= 1)
    {
        _mp := A_Args[1]
        if (_mp != "")
        {
            Spl_AutoLoadPath := _mp
            GuiControl,, Spl_Path, %_mp%
        }
    }
}

Gui, +AlwaysOnTop

Gui, Add, Text, xm y+10 w820 Center vSpl_LblTime, 00:00.000 / 00:00.000
Gui, Add, Slider, xm y+6 w820 h24 vSeekSpl Range0-1000 ToolTip
Gui, Add, Text, xm y+4 w60 vSpl_Pos, 00:00
Gui, Add, Text, x+700 w60 Right vSpl_Dur, 00:00

Gui, Add, Picture, xm y+8 w820 h160 +0x100 vWaveCtl

Gui, Show, AutoSize, Unified Splicer (Async UI)

GuiControl, Disable, Spl_CommitBtn

OnMessage(WM_HSCROLL, "Spl_OnScroll")
OnMessage(0x0201, "Spl_OnAnyMouse")
OnMessage(0x0200, "Spl_OnAnyMouseMove")
OnMessage(0x0202, "Spl_OnAnyMouseUp")
OnMessage(0x0100, "Spl_OnKey")
OnMessage(0x0014, "Wave_OnEraseBk")
OnMessage(0x000F, "Wave_OnPaint")

GuiControlGet, hSeekSpl, Hwnd, SeekSpl
GuiControlGet, hWaveCtl, Hwnd, WaveCtl
DllCall("UpdateWindow", "Ptr", hGUI)
Sleep, 10
Wave_Init()
if (Spl_AutoLoadPath != "")
{
    Spl_MasterPath := Spl_AutoLoadPath
    GuiControl,, Spl_Path, %Spl_MasterPath%
    Spl_AutoLoadPath := ""
    Gosub, Spl_Load
}

GuiControl,, Spl_ZoomBar, %Spl_Zoom%
GuiControl,, Spl_Snap, %Spl_SnapZero%
GuiControl,, Spl_CF, %Spl_CrossfadeOn%
GuiControl,, Spl_CFMs, %Spl_CrossfadeMs%
GuiControl,, Spl_Loop, %Spl_Loop%

SetTimer, Spl_Tick, 15
Return

; 
Spl_UIQueue()
{
    global gui_Pending
    if (!gui_Pending)
    {
        gui_Pending := 1
        SetTimer, Spl_ApplyUI, -1
    }
}

; 
Spl_ApplyUI:
global Spl_SuppressUI, gui_Pending, gui_set_PosStr, gui_set_DurStr, gui_set_LblTime
global gui_set_PlayCaption, gui_set_SliderPct, hSeekSpl, TBM_SETPOS, progSetSpl
global gui_set_StartSm, gui_set_EndSm, gui_set_DurSm, gui_set_StartMs, gui_set_EndMs, gui_set_DurMs
Spl_SuppressUI := 1
if (gui_set_PosStr != "")
    GuiControl,, Spl_Pos, % gui_set_PosStr
if (gui_set_DurStr != "")
    GuiControl,, Spl_Dur, % gui_set_DurStr
if (gui_set_LblTime != "")
{
    GuiControlGet, hLblTime, Hwnd, Spl_LblTime
    SendMessage, 0x0B, 0, 0,, ahk_id %hLblTime%
    GuiControl,, Spl_LblTime, % gui_set_LblTime
    SendMessage, 0x0B, 1, 0,, ahk_id %hLblTime%
    DllCall("RedrawWindow", "Ptr", hLblTime, "Ptr", 0, "Ptr", 0, "UInt", 0x0001|0x0100)
}

    GuiControl,, Spl_Play, % gui_set_PlayCaption
if (gui_set_StartSm != "")
    GuiControl,, Spl_EdStartSm, % gui_set_StartSm
if (gui_set_EndSm != "")
    GuiControl,, Spl_EdEndSm, % gui_set_EndSm
if (gui_set_DurSm != "")
    GuiControl,, Spl_EdDurSm, % gui_set_DurSm
if (gui_set_StartMs != "")
    GuiControl,, Spl_EdStartMs, % gui_set_StartMs
if (gui_set_EndMs != "")
    GuiControl,, Spl_EdEndMs, % gui_set_EndMs
if (gui_set_DurMs != "")
    GuiControl,, Spl_EdDurMs, % gui_set_DurMs
if (gui_set_SliderPct >= 0)
{
    progSetSpl := true
    SendMessage, %TBM_SETPOS%, 1, %gui_set_SliderPct%,, ahk_id %hSeekSpl%
    progSetSpl := false
}
gui_set_PosStr := ""
gui_set_DurStr := ""
gui_set_LblTime := ""
gui_set_PlayCaption := ""
gui_set_SliderPct := -1
gui_set_StartSm := ""
gui_set_EndSm := ""
gui_set_DurSm := ""
gui_set_StartMs := ""
gui_set_EndMs := ""
gui_set_DurMs := ""
Spl_SuppressUI := 0
gui_Pending := 0
return

; 
Spl_Load:

; 
Edit_ResetTimeline()
gUndoStack := []
gRedoStack := []
gDirty := 0
Spl_PreviewPath := ""
Gosub, Spl_UpdateEditButtons
Gui, Submit, NoHide
if (Spl_Path = "")
    return
Spl_MasterPath := Spl_Path
if (SubStr(Spl_MasterPath, 2, 1) != ":" && SubStr(Spl_MasterPath, 1, 2) != "\\")
    Spl_MasterPath := A_ScriptDir "\" Spl_MasterPath
Spl_Close()
if (!FileExist(Spl_MasterPath))
{
    gui_set_DurStr := "00:00"
    gui_set_PosStr := "00:00"
    gui_set_LblTime := "00:00.000 / 00:00.000"
    Spl_UIQueue()
    return
}
if (!WAV_ReadInfo(Spl_MasterPath, sr, ch, bps, blk, dataOff, dataSize))
{
    gui_set_DurStr := "00:00"
    gui_set_PosStr := "00:00"
    gui_set_LblTime := "00:00.000 / 00:00.000"
    Spl_UIQueue()
    return
}
Spl_SampleRate := sr + 0
Spl_Channels := ch + 0
Spl_BitsPerSample := bps + 0
Spl_BlockAlign := blk + 0
Spl_DataOffset := dataOff + 0
Spl_DataSize := dataSize + 0
if (Spl_BlockAlign <= 0)
{
    gui_set_DurStr := "00:00"
    gui_set_PosStr := "00:00"
    gui_set_LblTime := "00:00.000 / 00:00.000"
    Spl_UIQueue()
    return
}
totalSamples := Floor(Spl_DataSize / Spl_BlockAlign)
if (totalSamples < 0)
    totalSamples := 0
Spl_TotalSamples := totalSamples
if (Spl_SampleRate > 0)
    Spl_LenMs := Floor((Spl_TotalSamples * 1000.0) / Spl_SampleRate)
else
    Spl_LenMs := 0
if (Spl_Open(Spl_CurrentPlayPath()))
{
    gui_set_DurStr := Spl_FormatTime(Spl_GetLen())
    gui_set_PosStr := "00:00"
    gui_set_LblTime := "00:00.000 / " . Format("{:02}:{:02}.{:03}", Floor((Spl_LenMs//1000)/60), Mod(Spl_LenMs//1000,60), Mod(Spl_LenMs,1000))
    Spl_UIQueue()
    progSetSpl := true
    r := (0 & 0xFFFF) | ((1000 & 0xFFFF) << 16)
    SendMessage, %TBM_SETRANGE%, 1, %r%,, ahk_id %hSeekSpl%
    SendMessage, %TBM_SETPAGESIZE%, 0, 1,, ahk_id %hSeekSpl%
    SendMessage, %TBM_SETTICFREQ%, 50, 0,, ahk_id %hSeekSpl%
    SendMessage, %TBM_SETPOS%, 1, 0,, ahk_id %hSeekSpl%
    progSetSpl := false
    Spl_SelStartSm := 0
    Spl_SelEndSm := 0
    Spl_ScrollSm := 0
    Spl_Zoom := 1
    GuiControl,, Spl_ZoomBar, %Spl_Zoom%
    GuiControl,, Spl_Snap, %Spl_SnapZero%
    GuiControl,, Spl_CF, %Spl_CrossfadeOn%
    GuiControl,, Spl_CFMs, %Spl_CrossfadeMs%
    GuiControl,, Spl_Loop, %Spl_Loop%
    Spl_UpdateFields()
    Wave_BuildFromFile_Stream(Spl_CurrentPlayPath())
    Wave_InvalidateCache()
Wave_Paint(0)
}
return

; 
Wave_OnEraseBk(wParam, lParam, msg, hwnd)
{
    global hWaveCtl
    if (hwnd = hWaveCtl)
        return 1
}

; 
Wave_OnPaint(wParam, lParam, msg, hwnd)
{
    global hWaveCtl, hWaveDC, waveW, waveH
    if (hwnd != hWaveCtl)
        return
    VarSetCapacity(ps, A_PtrSize=8 ? 72 : 64, 0)
    hdc := DllCall("BeginPaint", "Ptr", hwnd, "Ptr", &ps, "Ptr")
    if (!hdc)
        return 0
    DllCall("BitBlt", "Ptr", hdc, "Int", 0, "Int", 0, "Int", waveW, "Int", waveH, "Ptr", hWaveDC, "Int", 0, "Int", 0, "UInt", 0x00CC0020)
    DllCall("EndPaint", "Ptr", hwnd, "Ptr", &ps)
    return 0
}

; 
Wave_BuildFromFile_Stream(path)
{
    global waveW, wavePeaksMin, wavePeaksMax, waveHasData, Spl_BlockAlign
    waveHasData := false
    wavePeaksMin := []
    wavePeaksMax := []
    if (!WAV_ReadInfo(path, sr, ch, bps, blk, off, size))
        return
    if (bps != 16)
        return
    if (blk < 2)
        return
    f := FileOpen(path, "r")
    if !IsObject(f)
        return
    f.Pos := off
    totalSamples := Floor(size / blk)
    if (totalSamples < 1)
    {
        f.Close()
        return
    }
    Loop %waveW%
    {
        wavePeaksMin[A_Index] := 32767
        wavePeaksMax[A_Index] := -32768
    }
    bufSize := 131072
    VarSetCapacity(buf, bufSize, 0)
    processed := 0
    remain := size
    while (remain > 0)
    {
        toRead := (remain > bufSize) ? bufSize : remain
        r := f.RawRead(buf, toRead)
        if (r <= 0)
            break
        pos := 0
        while (pos + blk <= r)
        {
            if (ch = 1)
                s := NumGet(buf, pos, "Short")
            else
            {
                l := NumGet(buf, pos, "Short")
                rch := NumGet(buf, pos+2, "Short")
                s := (l + rch) // 2
            }
            col := Floor((processed*1.0*waveW)/totalSamples)
            if (col < 0)
                col := 0
            if (col >= waveW)
                col := waveW - 1
            idx := col + 1
            if (s < wavePeaksMin[idx])
                wavePeaksMin[idx] := s
            if (s > wavePeaksMax[idx])
                wavePeaksMax[idx] := s
            pos += blk
            processed += 1
            if (Mod(processed, 262144) = 0)
                Sleep, 0
        }
        remain -= r
        Sleep, 0
    }
    f.Close()
waveHasData := true
    Wave_InvalidateCache()
}

; 
Spl_Play:
if (!Spl_Opened)
{
    Gosub, Spl_Load
    if (!Spl_Opened)
        return
}
if (Spl_Mode() = "playing")
{
    Spl_Pause()
    gui_set_PlayCaption := "Play"
    Spl_UIQueue()
    splIsPlaying := false
}
else
{
    if (Spl_SelEndSm > Spl_SelStartSm && Spl_SampleRate > 0)
    {
        startMs := Floor((Spl_SelStartSm * 1000.0) / Spl_SampleRate)
        endMs := Floor((Spl_SelEndSm * 1000.0) / Spl_SampleRate)
        if (endMs <= startMs)
            endMs := startMs + 1
        if (Spl_Loop)
            MCI_Send("play " . Spl_Alias . " from " . startMs . " to " . endMs . " repeat")
        else
            MCI_Send("play " . Spl_Alias . " from " . startMs . " to " . endMs)
        splHoldPosMs := -1
    }
    else
    {
        if (splHoldPosMs >= 0)
            Spl_PlayFrom(splHoldPosMs)
        else
            Spl_PlayFrom()
    }
    gui_set_PlayCaption := "Pause"
    Spl_UIQueue()
    splHoldPosMs := -1
    splIsPlaying := true
}
return

; 
Spl_Stop:
Spl_Stop_()
splHoldPosMs := 0
gui_set_SliderPct := 0
gui_set_PosStr := "00:00"
gui_set_PlayCaption := "Play"
Spl_UIQueue()
splIsPlaying := false
return

; 
Spl_Tick:
if (!Spl_Opened)
    return
if (draggingSpl && !GetKeyState("LButton","P"))
    Gosub, Spl_EndDrag
mode := Spl_Mode()
pos := Spl_GetPos()
len := Spl_GetLen()
if (mode = "playing")
{
    if (!splIsPlaying)
    {
        splIsPlaying := true
        gui_set_PlayCaption := "Pause"
        Spl_UIQueue()
    }
    posToShow := pos
    if (splHoldPosMs >= 0)
        splHoldPosMs := -1
}
else
{
    if (splIsPlaying)
    {
        splIsPlaying := false
        gui_set_PlayCaption := "Play"
        Spl_UIQueue()
    }
    if (len > 0 && pos >= len - 1)
    {
        Spl_Stop_()
        Spl_Seek(0, true)
        gui_set_SliderPct := 0
        gui_set_PosStr := "00:00"
        Spl_UIQueue()
        splHoldPosMs := 0
        Wave_Paint(0)
        return
    }
    else
    {
        if (splHoldPosMs >= 0)
            posToShow := splHoldPosMs
        else
            posToShow := pos
    }
}
if (len > 0)
{
    if (posToShow < 0)
        posToShow := 0
    if (posToShow >= len)
        posToShow := len - 1
    pct := Floor((posToShow*1000.0)/len)
    if (pct < 0)
        pct := 0
    if (pct > 1000)
        pct := 1000
    gui_set_SliderPct := pct
    curPosStr := Spl_FormatTime(posToShow)
    Spl_UpdateTimeLabel(posToShow, len)
    if (curPosStr != gSplLastPosStr)
    {
        gui_set_PosStr := curPosStr
        gSplLastPosStr := curPosStr
    }
    curDurStr := Spl_FormatTime(len)
    if (curDurStr != gSplLastDurStr)
    {
        gui_set_DurStr := curDurStr
        gSplLastDurStr := curDurStr
    }
    Spl_UIQueue()
}
Wave_Paint(posToShow)
return

; 
Spl_OnScroll(wParam, lParam, msg, hwnd)
{
    global hSeekSpl, progSetSpl, TB_THUMBTRACK, TB_THUMBPOSITION, TB_ENDTRACK, TBM_GETPOS
    if (lParam != hSeekSpl)
        return
    if (progSetSpl)
        return
    code := wParam & 0xFFFF
    if (code != TB_THUMBTRACK && code != TB_THUMBPOSITION && code != TB_ENDTRACK)
        return
    SendMessage, %TBM_GETPOS%, 0, 0,, ahk_id %hSeekSpl%
    seekPos := ErrorLevel
    len := Spl_GetLen()
    newMs := (len > 0) ? Floor((seekPos/1000.0)*len) : 0
    if (len > 0)
    {
        if (newMs < 0)
            newMs := 0
        if (newMs >= len)
            newMs := len - 1
    }
    if (code = TB_THUMBTRACK)
    {
        if (!draggingSpl)
        {
            draggingSpl := true
            wasPlayingSpl := (Spl_Mode() = "playing")
            if (wasPlayingSpl)
            {
                Spl_Pause()
                gui_set_PlayCaption := "Play"
                Spl_UIQueue()
                splIsPlaying := false
            }
        }
        lastSeekSpl := newMs
        splHoldPosMs := newMs
        Spl_Seek(newMs, true)
        gui_set_PosStr := Spl_FormatTime(newMs)
        Spl_UpdateTimeLabel(newMs, len)
        Spl_UIQueue()
    }
    else
    {
        lastSeekSpl := newMs
        splHoldPosMs := newMs
        Gosub, Spl_EndDrag
    }
}

; 
Spl_OnAnyMouse(wParam, lParam, msg, hwnd)
{
    global hSeekSpl, hWaveCtl, waveW, Spl_SampleRate, Spl_SyncCoupled
    if (msg != 0x0201)
        return
    if (hwnd = hSeekSpl)
    {
        x := lParam & 0xFFFF
        VarSetCapacity(rcChan, 16, 0)
        SendMessage, 0x041A, 0, &rcChan,, ahk_id %hSeekSpl%
        cL := NumGet(rcChan, 0, "Int")
        cR := NumGet(rcChan, 8, "Int")
        VarSetCapacity(rcThumb, 16, 0)
        SendMessage, 0x0419, 0, &rcThumb,, ahk_id %hSeekSpl%
        tL := NumGet(rcThumb, 0, "Int")
        tR := NumGet(rcThumb, 8, "Int")
        tW := tR - tL
        if (tW < 1)
            tW := 1
        cw := cR - cL
        if (cw < 1)
            return
        travel := cw - tW
        if (travel < 1)
            travel := 1
        posPix := x - cL - Floor(tW/2)
        if (posPix < 0)
            posPix := 0
        if (posPix > travel)
            posPix := travel
        pct := Floor((posPix*1000.0)/travel)
        if (pct < 0)
            pct := 0
        if (pct > 1000)
            pct := 1000
        gui_set_SliderPct := pct
        len := Spl_GetLen()
        newMs := (len > 0) ? Floor((pct/1000.0)*len) : 0
        if (len > 0)
        {
            if (newMs < 0)
                newMs := 0
            if (newMs >= len)
                newMs := len - 1
        }
        wasPlaying := (Spl_Mode() = "playing")
        if (wasPlaying)
        {
            Spl_PlayFrom(newMs)
            splHoldPosMs := -1
            gui_set_PlayCaption := "Pause"
        }
        else
        {
            Spl_Seek(newMs, true)
            splHoldPosMs := newMs
            gui_set_PlayCaption := "Play"
        }
        gui_set_PosStr := Spl_FormatTime(newMs)
        Spl_UpdateTimeLabel(newMs, len)
        Spl_UIQueue()
        return
    }
    if (hwnd = hWaveCtl)
    {
        if (!Spl_Opened)
            return
        x := lParam & 0xFFFF
        if (x < 0)
            x := 0
        if (x >= waveW)
            x := waveW - 1
        sh := GetKeyState("Shift","P")
        if (Spl_SelectMode || sh)
        {
            Spl_OnWaveMouseDown(x)
            return
        }
        h := Spl_GetLen()
        if (h <= 0)
            return
        if (Spl_SyncCoupled)
        {
            Spl_GetSeekGeom(cC, travel)
            left := cC
            right := cC + travel
            if (x < left)
                x := left
            if (x >= right)
                x := right - 1
            rel := x - left
            newMs := Floor((rel*1.0*h)/travel)
    Wave_Paint(Spl_GetPos())

        }
        else
        {
            s := Spl_PixelToSample(x)
            if (Spl_SampleRate > 0)
                newMs := Floor((s * 1000.0) / Spl_SampleRate)
            else
                newMs := 0
        }
        if (newMs < 0)
            newMs := 0
        if (newMs >= h)
            newMs := h - 1
        wasPlaying := (Spl_Mode() = "playing")
        if (wasPlaying)
        {
            Spl_PlayFrom(newMs)
            splHoldPosMs := -1
            gui_set_PlayCaption := "Pause"
        }
        else
        {
            Spl_Seek(newMs, true)
            splHoldPosMs := newMs
            gui_set_PlayCaption := "Play"
        }
        gui_set_SliderPct := Floor((newMs*1000.0)/h)
        gui_set_PosStr := Spl_FormatTime(newMs)
        Spl_UpdateTimeLabel(newMs, h)
        Spl_UIQueue()
        return
    }
    return
}

; 
Spl_EndDrag:
if (!draggingSpl)
    return
draggingSpl := false
if (Spl_Opened)
{
    if (wasPlayingSpl)
    {
        Spl_PlayFrom(lastSeekSpl)
        splHoldPosMs := -1
        gui_set_PlayCaption := "Pause"
    }
    else
    {
        Spl_Seek(lastSeekSpl, true)
        gui_set_PlayCaption := "Play"
    }
    gui_set_PosStr := Spl_FormatTime(lastSeekSpl)
    Spl_UIQueue()
}
wasPlayingSpl := false
return

; 
Spl_Open(path)
{
    global Spl_Alias, Spl_Opened, Spl_LenMs
    Spl_Close()
    if !FileExist(path)
        return false
    q := """" . path . """"
    MCI_Send("open " . q . " type waveaudio alias " . Spl_Alias)
    MCI_Send("set " . Spl_Alias . " time format milliseconds")
    len := MCI_Send("status " . Spl_Alias . " length")
    if (len = "" || len = "0")
    {
        Spl_Close()
        return false
    }
    Spl_Opened := true
    Spl_LenMs := len + 0
    return true
}

; 
Spl_PlayFrom(fromMs := "")
{
    global Spl_Alias, Spl_Opened
    if (!Spl_Opened)
        return false
    cmd := "play " . Spl_Alias
    if (fromMs != "")
        cmd := cmd . " from " . Floor(fromMs)
    return MCI_Send(cmd)
}

; 
Spl_Pause()
{
    global Spl_Alias, Spl_Opened
    if (!Spl_Opened)
        return false
    return MCI_Send("pause " . Spl_Alias)
}

; 
Spl_Stop_()
{
    global Spl_Alias, Spl_Opened
    if (!Spl_Opened)
        return true
    return MCI_Send("stop " . Spl_Alias)
}

; 
Spl_Seek(ms, quiet := false)
{
    global Spl_Alias, Spl_Opened, Spl_LenMs
    if (!Spl_Opened)
        return false
    ms := Floor(ms)
    if (ms < 0)
        ms := 0
    if (Spl_LenMs && ms > Spl_LenMs)
        ms := Spl_LenMs
    return MCI_Send("seek " . Spl_Alias . " to " . ms)
}

; 
Spl_GetPos()
{
    global Spl_Alias, Spl_Opened
    if (!Spl_Opened)
        return 0
    p := MCI_Send("status " . Spl_Alias . " position")
    return (p = "" ? 0 : p + 0)
}

; 
Spl_GetLen()
{
    global Spl_LenMs
    return Spl_LenMs
}

; 
Spl_Mode()
{
    global Spl_Alias, Spl_Opened
    if (!Spl_Opened)
        return "closed"
    m := MCI_Send("status " . Spl_Alias . " mode")
    return (m = "" ? "unknown" : m)
}

; 
Spl_Close()
{
    global Spl_Alias, Spl_Opened, Spl_LenMs
    if (Spl_Opened)
    {
        MCI_Send("stop " . Spl_Alias)
        VarSetCapacity(out, 2, 0)
        DllCall("winmm\mciSendStringW", "WStr", "close " . Spl_Alias, "Str", out, "UInt", 0, "Ptr", 0)
    }
    Spl_Opened := false
    Spl_LenMs := 0
}

; 
MCI_Send(cmd)
{
    VarSetCapacity(buf, 520, 0)
    DllCall("winmm\mciSendStringW", "WStr", cmd, "WStr", buf, "UInt", 520, "Ptr", 0)
    return buf
}

; 
Spl_FormatTime(ms)
{
    total := Floor(ms/1000)
    m := Floor(total/60)
    s := Mod(total, 60)
    return Format("{:02}:{:02}", m, s)
}

; 
; Requires Autohotkey v1
Wave_Init()
{global hWaveCtl, hWaveDC, hWaveBmp, hWaveOld, waveW, waveH, wavePen, waveAxisPen, wavePlayPen, waveSelPen, waveSelBrush
    VarSetCapacity(rc, 16, 0)
    DllCall("GetClientRect", "Ptr", hWaveCtl, "Ptr", &rc)
    waveW := NumGet(rc, 8, "Int")
    waveH := NumGet(rc, 12, "Int")
    if (waveW < 1)
        waveW := 1
    if (waveH < 1)
        waveH := 1
    hdc := DllCall("GetDC", "Ptr", hWaveCtl, "Ptr")
    hWaveDC := DllCall("CreateCompatibleDC", "Ptr", hdc, "Ptr")
    hWaveBmp := DllCall("CreateCompatibleBitmap", "Ptr", hdc, "Int", waveW, "Int", waveH, "Ptr")
    hWaveOld := DllCall("SelectObject", "Ptr", hWaveDC, "Ptr", hWaveBmp, "Ptr")
    DllCall("ReleaseDC", "Ptr", hWaveCtl, "Ptr", hdc)
    wavePen := DllCall("CreatePen", "Int", 0, "Int", 1, "UInt", Wave_RGB(0, 200, 130), "Ptr")
    waveAxisPen := DllCall("CreatePen", "Int", 0, "Int", 1, "UInt", Wave_RGB(40, 40, 40), "Ptr")
    wavePlayPen := DllCall("CreatePen", "Int", 0, "Int", 1, "UInt", Wave_RGB(220, 60, 60), "Ptr")
    waveSelPen := DllCall("CreatePen", "Int", 0, "Int", 1, "UInt", Wave_RGB(120, 120, 220), "Ptr")
    waveSelBrush := DllCall("CreateSolidBrush", "UInt", Wave_RGB(80,80,160), "Ptr")
    Wave_Clear()
    return
}


; Requires Autohotkey v1
Wave_InvalidateCache()
{
    global gLastWindowStart, gLastWindowEnd, gLastPx, gLastSelStartSm, gLastSelEndSm
    gLastWindowStart := -1
    gLastWindowEnd := -1
    gLastPx := -1
    gLastSelStartSm := -1
    gLastSelEndSm := -1
}

; Requires Autohotkey v1
Wave_RebuildBackground(startSm, endSm)
{
    global hWaveCtl, hWaveBGDC, hWaveBGBmp, hWaveBGOld, waveW, waveH, wavePeaksMin, wavePeaksMax, waveHasData
    global waveAxisPen, wavePen, Spl_TotalSamples
    if (!waveHasData)
        return
    hdc := DllCall("GetDC", "Ptr", hWaveCtl, "Ptr")
    if (!hWaveBGDC)
    {
        hWaveBGDC := DllCall("CreateCompatibleDC", "Ptr", hdc, "Ptr")
        hWaveBGBmp := DllCall("CreateCompatibleBitmap", "Ptr", hdc, "Int", waveW, "Int", waveH, "Ptr")
        hWaveBGOld := DllCall("SelectObject", "Ptr", hWaveBGDC, "Ptr", hWaveBGBmp, "Ptr")
    }
    else
    {
        DllCall("SelectObject", "Ptr", hWaveBGDC, "Ptr", hWaveBGOld)
        DllCall("DeleteObject", "Ptr", hWaveBGBmp)
        hWaveBGBmp := DllCall("CreateCompatibleBitmap", "Ptr", hdc, "Int", waveW, "Int", waveH, "Ptr")
        hWaveBGOld := DllCall("SelectObject", "Ptr", hWaveBGDC, "Ptr", hWaveBGBmp, "Ptr")
    }
    DllCall("ReleaseDC", "Ptr", hWaveCtl, "Ptr", hdc)
    hBr := DllCall("CreateSolidBrush", "UInt", Wave_RGB(18,18,18), "Ptr")
    rgn := DllCall("CreateRectRgn", "Int", 0, "Int", 0, "Int", waveW, "Int", waveH, "Ptr")
    DllCall("FillRgn", "Ptr", hWaveBGDC, "Ptr", rgn, "Ptr", hBr)
    DllCall("DeleteObject", "Ptr", rgn)
    DllCall("DeleteObject", "Ptr", hBr)
    y0 := Floor(waveH/2)
    oldAxis := DllCall("SelectObject", "Ptr", hWaveBGDC, "Ptr", waveAxisPen, "Ptr")
    DllCall("MoveToEx", "Ptr", hWaveBGDC, "Int", 0, "Int", y0, "Ptr", 0)
    DllCall("LineTo",   "Ptr", hWaveBGDC, "Int", waveW, "Int", y0)
    DllCall("SelectObject", "Ptr", hWaveBGDC, "Ptr", oldAxis, "Ptr")
    window := endSm - startSm + 1
    if (window < 1)
        window := 1
    amp := y0 - 2
    oldPen := DllCall("SelectObject", "Ptr", hWaveBGDC, "Ptr", wavePen, "Ptr")
    idx := 0
    Loop %waveW%
    {
        i := A_Index - 1
        gcol := Floor((((startSm + Floor((i*1.0*window)/waveW))*1.0)/Spl_TotalSamples) * waveW)
        if (gcol < 0)
            gcol := 0
        if (gcol >= waveW)
            gcol := waveW - 1
        j := gcol + 1
        mn := wavePeaksMin[j]
        mx := wavePeaksMax[j]
        y1 := y0 - Floor((mx*1.0*amp)/32768)
        y2 := y0 - Floor((mn*1.0*amp)/32768)
        if (y1 < 0)
            y1 := 0
        if (y1 >= waveH)
            y1 := waveH - 1
        if (y2 < 0)
            y2 := 0
        if (y2 >= waveH)
            y2 := waveH - 1
        DllCall("MoveToEx", "Ptr", hWaveBGDC, "Int", i, "Int", y1, "Ptr", 0)
        DllCall("LineTo",   "Ptr", hWaveBGDC, "Int", i, "Int", y2)
    }
    DllCall("SelectObject", "Ptr", hWaveBGDC, "Ptr", oldPen, "Ptr")
}
; 
; Requires Autohotkey v1
Wave_Destroy()
{global hWaveDC, hWaveBmp, hWaveOld, wavePen, waveAxisPen, wavePlayPen, waveSelPen, waveSelBrush
    if (hWaveDC)
    {
        if (hWaveOld)
            DllCall("SelectObject", "Ptr", hWaveDC, "Ptr", hWaveOld, "Ptr")
        if (hWaveBmp)
            DllCall("DeleteObject", "Ptr", hWaveBmp)
        DllCall("DeleteDC", "Ptr", hWaveDC)
        if (hWaveBGDC)
    {
        if (hWaveBGOld)
            DllCall("SelectObject", "Ptr", hWaveBGDC, "Ptr", hWaveBGOld, "Ptr")
        if (hWaveBGBmp)
            DllCall("DeleteObject", "Ptr", hWaveBGBmp)
        DllCall("DeleteDC", "Ptr", hWaveBGDC)
    }
    hWaveBGDC := 0
    hWaveBGBmp := 0
    hWaveBGOld := 0
}

    if (wavePen)
        DllCall("DeleteObject", "Ptr", wavePen)
    if (waveAxisPen)
        DllCall("DeleteObject", "Ptr", waveAxisPen)
    if (wavePlayPen)
        DllCall("DeleteObject", "Ptr", wavePlayPen)
    if (waveSelPen)
        DllCall("DeleteObject", "Ptr", waveSelPen)
    if (waveSelBrush)
        DllCall("DeleteObject", "Ptr", waveSelBrush)
    hWaveDC := 0
    hWaveBmp := 0
    hWaveOld := 0
    wavePen := 0
    waveAxisPen := 0
    wavePlayPen := 0
    waveSelPen := 0
    return
    if (hWaveBGDC)
    {
        if (hWaveBGOld)
            DllCall("SelectObject", "Ptr", hWaveBGDC, "Ptr", hWaveBGOld, "Ptr")
        if (hWaveBGBmp)
            DllCall("DeleteObject", "Ptr", hWaveBGBmp)
        DllCall("DeleteDC", "Ptr", hWaveBGDC)
    }
    hWaveBGDC := 0
    hWaveBGBmp := 0
    hWaveBGOld := 0
}
; 
Wave_BuildFromFile(path)
{
    global waveW, wavePeaksMin, wavePeaksMax, waveHasData
    waveHasData := false
    wavePeaksMin := []
    wavePeaksMax := []
    f := FileOpen(path, "r")
    if !IsObject(f)
        return
    if (f.Length < 44)
    {
        f.Close()
        return
    }
    VarSetCapacity(hdr, 12, 0)
    f.RawRead(hdr, 12)
    if (NumGet(hdr, 0, "UInt") != 0x46464952)
    {
        f.Close()
        return
    }
    if (NumGet(hdr, 8, "UInt") != 0x45564157)
    {
        f.Close()
        return
    }
    fmtFound := false
    dataFound := false
    nChannels := 0
    nSamplesPerSec := 0
    bitsPerSample := 0
    blockAlign := 0
    dataOffset := 0
    dataSize := 0
    while (f.Pos < f.Length)
    {
        VarSetCapacity(ch, 8, 0)
        r := f.RawRead(ch, 8)
        if (r < 8)
            break
        ckid := NumGet(ch, 0, "UInt")
        cksz := NumGet(ch, 4, "UInt")
        if (cksz < 0)
            break
        if (ckid = 0x20746D66)
        {
            if (cksz < 16)
            {
                f.Pos += cksz
            }
            else
            {
                VarSetCapacity(fmtb, cksz, 0)
                f.RawRead(fmtb, cksz)
                wFormatTag := NumGet(fmtb, 0, "UShort")
                nChannels := NumGet(fmtb, 2, "UShort")
                nSamplesPerSec := NumGet(fmtb, 4, "UInt")
                nAvgBytesPerSec := NumGet(fmtb, 8, "UInt")
                blockAlign := NumGet(fmtb, 12, "UShort")
                bitsPerSample := NumGet(fmtb, 14, "UShort")
                fmtFound := true
            }
        }
        else if (ckid = 0x61746164)
        {
            dataOffset := f.Pos
            dataSize := cksz
            f.Pos += cksz
            dataFound := true
        }
        else
        {
            f.Pos += cksz
        }
        if (Mod(cksz, 2) = 1)
            f.Pos += 1
        if (fmtFound && dataFound)
            break
    }
    if (!fmtFound || !dataFound)
    {
        f.Close()
        return
    }
    if (bitsPerSample != 16)
    {
        f.Close()
        return
    }
    if (nChannels < 1)
    {
        f.Close()
        return
    }
    if (blockAlign = 0)
    {
        f.Close()
        return
    }
    totalSamples := Floor(dataSize / blockAlign)
    if (totalSamples < 1)
    {
        f.Close()
        return
    }
    VarSetCapacity(wdata, dataSize, 0)
    f.Pos := dataOffset
    f.RawRead(wdata, dataSize)
    f.Close()
    Loop %waveW%
    {
        wavePeaksMin[A_Index] := 32767
        wavePeaksMax[A_Index] := -32768
    }
    off := 0
    i := 0
    while (i < totalSamples)
    {
        if (nChannels = 1)
        {
            s := NumGet(wdata, off, "Short")
        }
        else
        {
            l := NumGet(wdata, off, "Short")
            r := NumGet(wdata, off+2, "Short")
            s := (l + r) // 2
        }
        col := Floor((i*1.0*waveW)/totalSamples)
        if (col < 0)
            col := 0
        if (col >= waveW)
            col := waveW - 1
        idx := col + 1
        if (s < wavePeaksMin[idx])
            wavePeaksMin[idx] := s
        if (s > wavePeaksMax[idx])
            wavePeaksMax[idx] := s
        off += blockAlign
        i += 1
    }
    waveHasData := true
    return
}

; 
Wave_Clear()
{
    global hWaveDC, waveW, waveH, waveAxisPen
    hBr := DllCall("CreateSolidBrush", "UInt", Wave_RGB(18,18,18), "Ptr")
    rgn := DllCall("CreateRectRgn", "Int", 0, "Int", 0, "Int", waveW, "Int", waveH, "Ptr")
    DllCall("FillRgn", "Ptr", hWaveDC, "Ptr", rgn, "Ptr", hBr)
    DllCall("DeleteObject", "Ptr", rgn)
    DllCall("DeleteObject", "Ptr", hBr)
    y0 := Floor(waveH/2)
    old := DllCall("SelectObject", "Ptr", hWaveDC, "Ptr", waveAxisPen, "Ptr")
    DllCall("MoveToEx", "Ptr", hWaveDC, "Int", 0, "Int", y0, "Ptr", 0)
    DllCall("LineTo", "Ptr", hWaveDC, "Int", waveW, "Int", y0)
    DllCall("SelectObject", "Ptr", hWaveDC, "Ptr", old, "Ptr")
}

; Requires Autohotkey v1

Wave_Paint(posMs)
{global waveDrawing, hWaveCtl, hWaveDC, waveW, waveH, wavePen, waveAxisPen, wavePlayPen, waveSelPen, waveSelBrush, wavePeaksMin, wavePeaksMax, waveHasData, Spl_SelStartSm, Spl_SelEndSm, Spl_SampleRate, Spl_TotalSamples, Spl_SyncCoupled, hSeekSpl
    if (waveDrawing)
        return
    waveDrawing := true
    Critical, On
    len := Spl_GetLen()
    Wave_Clear()
    if (waveHasData)
    {
        startSm := 0
        endSm := 0
        Spl_VisibleWindow(startSm, endSm)
        window := endSm - startSm + 1
        if (window < 1)
            window := 1
        y0 := Floor(waveH/2)
        amp := y0 - 2
        old := DllCall("SelectObject", "Ptr", hWaveDC, "Ptr", wavePen, "Ptr")
        x := 0
        Loop %waveW%
        {
            idx := A_Index - 1
            gcol := Floor((((startSm + Floor((idx*1.0*window)/waveW))*1.0)/Spl_TotalSamples) * waveW)
            if (gcol < 0)
                gcol := 0
            if (gcol >= waveW)
                gcol := waveW - 1
            i := gcol + 1
            mn := wavePeaksMin[i]
            mx := wavePeaksMax[i]
            y1 := y0 - Floor((mx*1.0*amp)/32768)
            y2 := y0 - Floor((mn*1.0*amp)/32768)
            if (y1 < 0)
                y1 := 0
            if (y1 >= waveH)
                y1 := waveH - 1
            if (y2 < 0)
                y2 := 0
            if (y2 >= waveH)
                y2 := waveH - 1
            DllCall("MoveToEx", "Ptr", hWaveDC, "Int", idx, "Int", y1, "Ptr", 0)
            DllCall("LineTo",   "Ptr", hWaveDC, "Int", idx, "Int", y2)
        }
        DllCall("SelectObject", "Ptr", hWaveDC, "Ptr", old, "Ptr")
    }

    if (Spl_SelEndSm > Spl_SelStartSm)
    {
        s1 := Spl_SelStartSm
        s2 := Spl_SelEndSm
        if (s2 < s1)
        {
            tmp := s1, s1 := s2, s2 := tmp
        }
        Spl_VisibleWindow(__st, __en)
        if (s2 > __st && s1 < __en)
        {
            if (s1 < __st)
                s1 := __st
            if (s2 > __en)
                s2 := __en
            x1 := Spl_SampleToPixel(s1)
            x2 := Spl_SampleToPixel(s2 - 1) + 1
            if (x1 < 0)
                x1 := 0
            if (x2 > waveW)
                x2 := waveW
            if (x2 <= x1)
                x2 := x1 + 1
            w := x2 - x1
            if (w < 1)
                w := 1

            oldBr := DllCall("SelectObject", "Ptr", hWaveDC, "Ptr", waveSelBrush, "Ptr")
            DllCall("PatBlt", "Ptr", hWaveDC, "Int", x1, "Int", 0, "Int", w, "Int", waveH, "UInt", 0x005A0049)
            DllCall("SelectObject", "Ptr", hWaveDC, "Ptr", oldBr, "Ptr")

            old3 := DllCall("SelectObject", "Ptr", hWaveDC, "Ptr", waveSelPen, "Ptr")
            DllCall("MoveToEx", "Ptr", hWaveDC, "Int", x1, "Int", 0, "Ptr", 0)
            DllCall("LineTo",   "Ptr", hWaveDC, "Int", x1, "Int", waveH)
            DllCall("MoveToEx", "Ptr", hWaveDC, "Int", x2-1, "Int", 0, "Ptr", 0)
            DllCall("LineTo",   "Ptr", hWaveDC, "Int", x2-1, "Int", waveH)
            DllCall("SelectObject", "Ptr", hWaveDC, "Ptr", old3, "Ptr")
        }
    }

    if (len > 0)
    {
        if (Spl_SyncCoupled)
        {
            Spl_GetSeekGeom(cC, travel)
            px := cC + Floor((posMs*1.0*travel)/len)
        }
        else
        {
            sNow := (Spl_SampleRate > 0) ? Floor((posMs*1.0*Spl_SampleRate)/1000) : 0
            px := Spl_SampleToPixel(sNow)
        }
        if (px < 0)
            px := 0
        if (px >= waveW)
            px := waveW - 1
        old2 := DllCall("SelectObject", "Ptr", hWaveDC, "Ptr", wavePlayPen, "Ptr")
        DllCall("MoveToEx", "Ptr", hWaveDC, "Int", px, "Int", 0, "Ptr", 0)
        DllCall("LineTo",   "Ptr", hWaveDC, "Int", px, "Int", waveH)
        DllCall("SelectObject", "Ptr", hWaveDC, "Ptr", old2, "Ptr")
    }

    DllCall("InvalidateRect", "Ptr", hWaveCtl, "Ptr", 0, "Int", 0)
    waveDrawing := false
    return
}

; Requires Autohotkey v1
Spl_OnAnyMouseMove(wParam, lParam, msg, hwnd)
{
    global Spl_MouseDownWave, Spl_SelStartSm, Spl_SelEndSm, hWaveCtl
    if (hwnd != hWaveCtl)
        return
    if (!Spl_MouseDownWave)
        return
    x := lParam & 0xFFFF
    if (x >= 0x8000)
        x -= 0x10000
    s := Spl_PixelToSample(x)
    if (s < Spl_SelStartSm)
    {
        Spl_SelEndSm := Spl_SelStartSm
        Spl_SelStartSm := s
    }
    else
        Spl_SelEndSm := s
    Spl_UpdateFields()
    Wave_Paint(Spl_GetPos())
}

; 
Spl_OnAnyMouseUp(wParam, lParam, msg, hwnd)
{
    global Spl_MouseDownWave
    Spl_MouseDownWave := false
}

; 
Spl_OnKey(wParam, lParam, msg, hwnd)
{
    if (wParam = 0x20)
        Gosub, Spl_Play
}

; 
Spl_UpdateTimeLabel(curMs, lenMs)
{
    cur := curMs + 0
    tot := lenMs + 0
    curS := cur // 1000
    totS := tot // 1000
    cm := Floor(curS/60), cs := Mod(curS,60)
    tm := Floor(totS/60), ts := Mod(totS,60)
    ms := Mod(cur,1000)
    newLbl := Format("{:02}:{:02}.{:03} / {:02}:{:02}.{:03}", cm, cs, ms, tm, ts, Mod(tot,1000))
    if (newLbl != gSplLastLblTime)
    {
        gui_set_LblTime := newLbl
        gSplLastLblTime := newLbl
    }
}

; 
Spl_UpdateFields()
{
    global Spl_SelStartSm, Spl_SelEndSm, Spl_SampleRate
    st := Spl_SelStartSm
    en := Spl_SelEndSm
    if (st < 0)
        st := 0
    if (en < 0)
        en := 0
    if (en < st)
    {
        tmp := st
        st := en
        en := tmp
    }
    du := en - st
    stMs := (Spl_SampleRate > 0) ? Floor((st*1000.0)/Spl_SampleRate) : 0
    enMs := (Spl_SampleRate > 0) ? Floor((en*1000.0)/Spl_SampleRate) : 0
    duMs := enMs - stMs
    gui_set_StartSm := st
    gui_set_EndSm := en
    gui_set_DurSm := du
    gui_set_StartMs := stMs
    gui_set_EndMs := enMs
    gui_set_DurMs := duMs
    Gosub, Spl_UpdateEditButtons
    Spl_UIQueue()
}

; 
Spl_OnStartEndChange:
if (Spl_SuppressUI)
    return
Gui, Submit, NoHide
stMs := Spl_EdStartMs + 0
enMs := Spl_EdEndMs + 0
if (stMs < 0)
    stMs := 0
if (enMs < 0)
    enMs := 0
if (Spl_SampleRate > 0)
{
    Spl_SelStartSm := Floor((stMs*1.0*Spl_SampleRate)/1000)
    Spl_SelEndSm := Floor((enMs*1.0*Spl_SampleRate)/1000)
}
else
{
    Spl_SelStartSm := 0
    Spl_SelEndSm := 0
}
Spl_UpdateFields()
return

; 
Spl_OnLoopToggle:
if (Spl_SuppressUI)
    return
Gui, Submit, NoHide
return

; 
Spl_OnSnapToggle:
if (Spl_SuppressUI)
    return
Gui, Submit, NoHide
return

; 
Spl_OnCFToogle:
if (Spl_SuppressUI)
    return
Gui, Submit, NoHide
return

; 
Spl_OnCFMsChange:
if (Spl_SuppressUI)
    return
Gui, Submit, NoHide
return

; 
Spl_OnSyncToggle:
if (Spl_SuppressUI)
    return
Gui, Submit, NoHide
Wave_InvalidateCache()
Wave_Paint(Spl_GetPos())
return

; 
Spl_ZoomOut:
if (Spl_Zoom > 1)
    Spl_Zoom -= 1
GuiControl,, Spl_ZoomBar, %Spl_Zoom%
Wave_InvalidateCache()
Wave_Paint(Spl_GetPos())
return

; 
Spl_ZoomIn:
if (Spl_Zoom < 10)
    Spl_Zoom += 1
GuiControl,, Spl_ZoomBar, %Spl_Zoom%
Wave_InvalidateCache()
Wave_Paint(Spl_GetPos())
return

; 
Spl_ZoomSlide:
Gui, Submit, NoHide
if (Spl_Zoom < 1)
    Spl_Zoom := 1
if (Spl_Zoom > 10)
    Spl_Zoom := 10
Wave_InvalidateCache()
Wave_Paint(Spl_GetPos())
return

; 
Spl_OnWaveMouseDown(x)
{
    global Spl_MouseDownWave, Spl_SelStartSm, Spl_SelEndSm
    s := Spl_PixelToSample(x)
    Spl_SelStartSm := s
    Spl_SelEndSm := s
    Spl_MouseDownWave := true
    Spl_UpdateFields()
}

; 
Spl_VisibleWindow(ByRef startSm, ByRef endSm)
{
    global Spl_TotalSamples, Spl_Zoom, Spl_ScrollSm
    total := Spl_TotalSamples + 0
    if (total < 1)
    {
        startSm := 0
        endSm := 0
        return
    }
    z := Spl_Zoom + 0
    if (z < 1)
        z := 1
    if (z > 1000)
        z := 1000
    window := Floor(total / z)
    if (window < 1)
        window := 1
    st := Spl_ScrollSm + 0
    if (st < 0)
        st := 0
    maxst := total - window
    if (maxst < 0)
        maxst := 0
    if (st > maxst)
        st := maxst
    startSm := st
    endSm := st + window - 1
}

; 
Spl_PixelToSample(x)
{
    global waveW
    if (x < 0)
        x := 0
    if (x >= waveW)
        x := waveW - 1
    Spl_VisibleWindow(st, en)
    window := en - st + 1
    if (window < 1)
        window := 1
    s := st + Floor((x*1.0*window)/waveW)
    return s
}

; 
Spl_SampleToPixel(s)
{
    global waveW
    Spl_VisibleWindow(st, en)
    window := en - st + 1
    if (window < 1)
        window := 1
    rel := s - st
    if (rel < 0)
        rel := 0
    if (rel >= window)
        rel := window - 1
    x := Floor((rel*1.0*waveW)/window)
    if (x < 0)
        x := 0
    if (x >= waveW)
        x := waveW - 1
    return x
}

; 
Spl_GetSeekGeom(ByRef cC, ByRef travel)
{
    global hSeekSpl
    VarSetCapacity(rcChan, 16, 0)
    SendMessage, 0x041A, 0, &rcChan,, ahk_id %hSeekSpl%
    cL := NumGet(rcChan, 0, "Int")
    cR := NumGet(rcChan, 8, "Int")
    VarSetCapacity(rcThumb, 16, 0)
    SendMessage, 0x0419, 0, &rcThumb,, ahk_id %hSeekSpl%
    tL := NumGet(rcThumb, 0, "Int")
    tR := NumGet(rcThumb, 8, "Int")
    tW := tR - tL
    if (tW < 1)
        tW := 1
    cw := cR - cL
    if (cw < 1)
        cw := 1
    travel := cw - tW
    if (travel < 1)
        travel := 1
    cC := cL + Floor(tW/2)
}

; 
WAV_ReadInfo(path, ByRef sr, ByRef ch, ByRef bps, ByRef blk, ByRef dataOff, ByRef dataSize)
{
    f := FileOpen(path, "r")
    if !IsObject(f)
        return false
    if (f.Length < 44)
    {
        f.Close()
        return false
    }
    VarSetCapacity(hdr, 12, 0)
    f.RawRead(hdr, 12)
    if (NumGet(hdr, 0, "UInt") != 0x46464952)
    {
        f.Close()
        return false
    }
    if (NumGet(hdr, 8, "UInt") != 0x45564157)
    {
        f.Close()
        return false
    }
    fmtFound := false
    dataFound := false
    while (f.Pos < f.Length)
    {
        VarSetCapacity(chk, 8, 0)
        r := f.RawRead(chk, 8)
        if (r < 8)
            break
        ckid := NumGet(chk, 0, "UInt")
        cksz := NumGet(chk, 4, "UInt")
        if (cksz < 0)
            break
        if (ckid = 0x20746D66)
        {
            if (cksz < 16)
                f.Pos += cksz
            else
            {
                VarSetCapacity(fmtb, cksz, 0)
                f.RawRead(fmtb, cksz)
                wFormatTag := NumGet(fmtb, 0, "UShort")
                ch := NumGet(fmtb, 2, "UShort")
                sr := NumGet(fmtb, 4, "UInt")
                nAvgBytesPerSec := NumGet(fmtb, 8, "UInt")
                blk := NumGet(fmtb, 12, "UShort")
                bps := NumGet(fmtb, 14, "UShort")
                fmtFound := true
            }
        }
        else if (ckid = 0x61746164)
        {
            dataOff := f.Pos
            dataSize := cksz
            f.Pos += cksz
            dataFound := true
        }
        else
        {
            f.Pos += cksz
        }
        if (Mod(cksz, 2) = 1)
            f.Pos += 1
        if (fmtFound && dataFound)
            break
    }
    f.Close()
    if (!fmtFound || !dataFound)
        return false
    return true
}

; 
Wave_RGB(r, g, b)
{
    return (r & 0xFF) | ((g & 0xFF) << 8) | ((b & 0xFF) << 16)
}
       ; 

Spl_SelectToggle:
Spl_SelectMode := !Spl_SelectMode
if (Spl_SelectMode)
    GuiControl,, Spl_SelectBtn, DeSelect
else {
    GuiControl,, Spl_SelectBtn, Select
    Gosub, Spl_ClearSelection
}
Gosub, Spl_UpdateEditButtons
return
GuiClose:
           Gosub, Spl_Quit
       return

       ; 
       Spl_Quit:
           SetTimer, Spl_Tick, Off
           Spl_Stop_()
           Spl_Close()

FileRemoveDir, %Spl_StageDir%, 1
ExitApp
       return

; 

; 
Spl_CurrentPlayPath()
{
    global Spl_MasterPath, Spl_PreviewPath, gDirty
    return (gDirty && Spl_PreviewPath != "" && FileExist(Spl_PreviewPath)) ? Spl_PreviewPath : Spl_MasterPath
}

; 
Edit_ResetTimeline()
{
    global gEditTimeline, Spl_TotalSamples
    gEditTimeline := []
    seg := {}
    seg.type := "master"
    seg.path := ""
    seg.startSm := 0
    seg.endSm := Spl_TotalSamples
    gEditTimeline.Push(seg)
}

; 
Timeline_DeepCopy(tl)
{
    c := []
    for i, s in tl
    {
        s2 := {}
        for k, v in s
            s2[k] := v
        c.Push(s2)
    }
    return c
}

; 
Timeline_LengthSm()
{
    global gEditTimeline
    tot := 0
    for _, s in gEditTimeline
        tot += (s.endSm - s.startSm)
    return tot
}

; 
WAV_ReadInfo_Memo(path, ByRef ch, ByRef sr, ByRef bps, ByRef blk, ByRef dataOff, ByRef dataSize)
{
    static memo := {}
    if (path = "" || !FileExist(path))
        return false
    if (memo.HasKey(path))
    {
        inf := memo[path]
        ch := inf.ch, sr := inf.sr, bps := inf.bps, blk := inf.blk, dataOff := inf.dataOff, dataSize := inf.dataSize
        return true
    }
    ok := WAV_ReadInfo(path, ch, sr, bps, blk, dataOff, dataSize)
    if (ok)
    {
        inf := {ch: ch, sr: sr, bps: bps, blk: blk, dataOff: dataOff, dataSize: dataSize}
        memo[path] := inf
    }
    return ok
}

; 
Build_WAV_FromTimeline(outPath)
{
    global gEditTimeline, Spl_MasterPath, Spl_Channels, Spl_SampleRate, Spl_BitsPerSample, Spl_BlockAlign, Spl_DataOffset, Spl_DataSize
    if (outPath = "")
        return false
    FileDelete, %outPath%
    fOut := FileOpen(outPath, "w", "CP0")
    if !IsObject(fOut)
        return false

    totalSm := 0
    for _, s in gEditTimeline
        totalSm += (s.endSm - s.startSm)
    totalBytes := totalSm * Spl_BlockAlign

    fOut.Write("RIFF")
    fOut.WriteUInt(totalBytes + 36)
    fOut.Write("WAVE")
    fOut.Write("fmt ")
    fOut.WriteUInt(16)
    fOut.WriteUShort(1)
    fOut.WriteUShort(Spl_Channels)
    fOut.WriteUInt(Spl_SampleRate)
    avg := Spl_SampleRate * Spl_BlockAlign
    fOut.WriteUInt(avg)
    fOut.WriteUShort(Spl_BlockAlign)
    fOut.WriteUShort(Spl_BitsPerSample)
    fOut.Write("data")
    fOut.WriteUInt(totalBytes)

    AppendSamples := Func("AppendSamples_Impl")
    for _, seg in gEditTimeline
    {
        if (seg.type = "master")
            src := Spl_MasterPath
        else
            src := (seg.path != "" ? seg.path : Spl_MasterPath)
        AppendSamples.Call(fOut, src, seg.startSm, seg.endSm)
    }
    fOut.Close()
    return true
}

; 
AppendSamples_Impl(fOut, srcPath, sStart, sEnd)
{
    global Spl_BlockAlign
    if (sEnd <= sStart)
        return
    if (srcPath = "")
        return
    ok := WAV_ReadInfo_Memo(srcPath, ch, sr, bps, blk, dataOff, dataSize)
    if (!ok)
        return
    global Spl_Channels, Spl_SampleRate, Spl_BitsPerSample
    if (ch != Spl_Channels || sr != Spl_SampleRate || bps != Spl_BitsPerSample || blk != Spl_BlockAlign)
        return
    maxSm := Floor(dataSize / blk)
    if (sStart < 0) sStart := 0
    if (sEnd > maxSm) sEnd := maxSm
    cntSm := sEnd - sStart
    if (cntSm <= 0)
        return
    byteOff := dataOff + (sStart * blk)
    byteCnt := cntSm * blk

    f := FileOpen(srcPath, "r")
    if !IsObject(f)
        return
    f.Pos := byteOff
    chunkSz := 1 << 20
    left := byteCnt
    buf := ""
    while (left > 0)
    {
        toRead := (left > chunkSz) ? chunkSz : left
        VarSetCapacity(buf, toRead, 0)
        r := f.RawRead(buf, toRead)
        if (r <= 0)
            break
        fOut.RawWrite(buf, r)
        left -= r
        if (r < toRead)
            break
    }
    f.Close()
}

; 
Spl_RebuildPreview()
{
    global Spl_PreviewPath, Spl_StageDir, gEditTimeline, gDirty
    global Spl_TotalSamples, Spl_SampleRate
    if !InStr(FileExist(Spl_StageDir), "D")
        FileCreateDir, %Spl_StageDir%
    tmp := Spl_StageDir "\preview.wav"
    ok := Build_WAV_FromTimeline(tmp)
    if (!ok)
        return false
    Spl_PreviewPath := tmp
    if (WAV_ReadInfo(tmp, ch, sr, bps, blk, dataOff, dataSize))
    {
        Spl_TotalSamples := Floor(dataSize / blk)
        Spl_Open(tmp)
        Wave_BuildFromFile_Stream(tmp)
        lenMs := (sr > 0) ? Floor((Spl_TotalSamples * 1000.0) / sr) : 0
        gui_set_DurStr := Spl_FormatTime(lenMs)
        Spl_UIQueue()
    }
    gDirty := 1
    return true
}

; SELECTION HELPERS

; 
Sel_Normalize(ByRef stSm, ByRef enSm) {
    if (stSm > enSm) {
        tmp := stSm, stSm := enSm, enSm := tmp
    }
    if (stSm < 0)
        stSm := 0
    if (enSm < 0)
        enSm := 0
}

Sel_AsSegments(stSm, enSm) {
    global gEditTimeline
    out := []
    pos := 0
    for _, seg in gEditTimeline {
        segLen   := (seg.endSm - seg.startSm)
        nextPos  := pos + segLen
        overlapStart := (stSm > pos)     ? stSm  : pos
        overlapEnd   := (enSm < nextPos) ? enSm  : nextPos
        if (overlapEnd > overlapStart) {
            offs := overlapStart - pos
            ss   := seg.startSm + offs
            ee   := ss + (overlapEnd - overlapStart)
            o := {path: (seg.type="master" ? "" : seg.path), startSm: ss, endSm: ee, type: seg.type}
            out.Push(o)
        }
        pos := nextPos
        if (pos >= enSm)
            break
    }
    return out
}

Spl_ClearSelection:
global Spl_SelStartSm, Spl_SelEndSm
Spl_SelStartSm := 0
Spl_SelEndSm := 0
Gosub, Spl_UpdateEditButtons
Wave_Paint(Spl_GetPos())
return



; EDIT OPERATIONS

; 
Edit_PushUndo()
{
    global gUndoStack, gRedoStack, gEditTimeline
    gUndoStack.Push(Timeline_DeepCopy(gEditTimeline))
    gRedoStack := []
}

; 
Spl_Copy:
Gui, Submit, NoHide
st := Spl_SelStartSm + 0
en := Spl_SelEndSm + 0
Sel_Normalize(st, en)
if (en <= st)
{
    SoundBeep, 1500, 60
Gosub, Spl_ClearSelection
Wave_Paint(Spl_GetPos())

    return
}
global Spl_StageDir, Spl_ClipboardPath, Spl_SampleRate
if !InStr(FileExist(Spl_StageDir), "D")
    FileCreateDir, %Spl_StageDir%
dest := Spl_StageDir "\clipboard.wav"
FileDelete, %dest%
oldTL := Timeline_DeepCopy(gEditTimeline)
clips := Sel_AsSegments(st, en)
gEditTimeline := []
for _, c in clips
{
    seg := {}
    if (c.type = "master")
        seg.type := "master", seg.path := "", seg.startSm := c.startSm, seg.endSm := c.endSm
    else
        seg.type := "clip", seg.path := c.path, seg.startSm := c.startSm, seg.endSm := c.endSm
    gEditTimeline.Push(seg)
}
ok := Build_WAV_FromTimeline(dest)
gEditTimeline := oldTL
if (!ok)
{
    MsgBox, 16, Copy failed, Could not build clipboard audio.
    return
}
Spl_ClipboardPath := dest
SplitPath, dest, df, dd
ToolTip, Copied selection to clipboard (%df%), 10, 10
SetTimer, __TT_Off, -800
return
Gosub, Spl_ClearSelection

; 
Spl_Cut:
Gui, Submit, NoHide
st := Spl_SelStartSm + 0
en := Spl_SelEndSm + 0
Sel_Normalize(st, en)
if (en <= st)
{
    SoundBeep, 1500, 60
Gosub, Spl_ClearSelection
Wave_Paint(Spl_GetPos())

    return
}
Gosub, Spl_Copy
Edit_PushUndo()
global gEditTimeline, gDirty
newTL := []
pos := 0
for _, seg in gEditTimeline
{
    segLen := (seg.endSm - seg.startSm)
    nextPos := pos + segLen
    if (st > pos)
    {
        leftEnd := (st < nextPos) ? st : nextPos
        if (leftEnd > pos)
        {
            left := {type: seg.type, path: seg.path, startSm: seg.startSm, endSm: seg.startSm + (leftEnd - pos)}
            newTL.Push(left)
        }
    }
    if (en < nextPos)
    {
        rightStart := (en > pos) ? en : pos
        if (nextPos > rightStart)
        {
            right := {type: seg.type, path: seg.path, startSm: seg.startSm + (rightStart - pos), endSm: seg.endSm}
            newTL.Push(right)
        }
    }
    pos := nextPos
}
gEditTimeline := newTL
if (Spl_RebuildPreview())
{
    gDirty := 1
    Gosub, Spl_UpdateEditButtons
}
Gosub, Spl_ClearSelection

return

; 
Spl_Paste:
Gui, Submit, NoHide
global Spl_ClipboardPath
if (Spl_ClipboardPath = "" || !FileExist(Spl_ClipboardPath))
{
    SoundBeep, 1200, 80
Gosub, Spl_ClearSelection
Wave_Paint(Spl_GetPos())

    return
}
insMs := Spl_GetPos()
global Spl_SampleRate
insSm := (Spl_SampleRate > 0) ? Floor((insMs * 1.0 * Spl_SampleRate)/1000) : 0
if !WAV_ReadInfo(Spl_ClipboardPath, ch2, sr2, bps2, blk2, off2, size2)
{
    MsgBox, 16, Paste failed, Clipboard WAV invalid.
    return
}
clipSm := Floor(size2 / blk2)
segClip := {type: "clip", path: Spl_ClipboardPath, startSm: 0, endSm: clipSm}
Edit_PushUndo()
global gEditTimeline
newTL := []
pos := 0
inserted := false
for _, seg in gEditTimeline
{
    segLen := (seg.endSm - seg.startSm)
    nextPos := pos + segLen
    if (!inserted && insSm <= nextPos)
    {
        if (insSm > pos && insSm < nextPos)
        {
            left := {type: seg.type, path: seg.path, startSm: seg.startSm, endSm: seg.startSm + (insSm - pos)}
            right := {type: seg.type, path: seg.path, startSm: left.endSm, endSm: seg.endSm}
            newTL.Push(left)
            newTL.Push(segClip)
            newTL.Push(right)
            inserted := true
        }
        else if (insSm = pos)
        {
            newTL.Push(segClip)
            newTL.Push(seg)
            inserted := true
        }
        else if (insSm >= nextPos)
        {
            newTL.Push(seg)
        }
    }
    else
    {
        newTL.Push(seg)
    }
    pos := nextPos
}
if (!inserted)
    newTL.Push(segClip)
gEditTimeline := newTL
if (Spl_RebuildPreview())
{
    global gDirty
    gDirty := 1
    Gosub, Spl_UpdateEditButtons
}
Gosub, Spl_ClearSelection

return

; 
Spl_Undo:
global gUndoStack, gRedoStack, gEditTimeline
if (gUndoStack.Length() = 0)
{
    SoundBeep, 1000, 60
    return
}
gRedoStack.Push(Timeline_DeepCopy(gEditTimeline))
gEditTimeline := gUndoStack.Pop()
if (Spl_RebuildPreview())
    Gosub, Spl_UpdateEditButtons
return

; 
Spl_Redo:
global gUndoStack, gRedoStack, gEditTimeline
if (gRedoStack.Length() = 0)
{
    SoundBeep, 1100, 60
    return
}
gUndoStack.Push(Timeline_DeepCopy(gEditTimeline))
gEditTimeline := gRedoStack.Pop()
if (Spl_RebuildPreview())
    Gosub, Spl_UpdateEditButtons
return

; 
Spl_Commit:
global gDirty, Spl_PreviewPath, Spl_MasterPath
if (!gDirty || Spl_PreviewPath = "" || !FileExist(Spl_PreviewPath))
{
    MsgBox, 48, Nothing to commit, No staged edits to commit.
    return
}
Spl_Stop_()
FormatTime, ts, , yyyyMMdd-HHmmss
bak := Spl_MasterPath ".bak." ts
FileCopy, %Spl_MasterPath%, %bak%, 1
tmpFinal := Spl_MasterPath ".tmp"
FileCopy, %Spl_PreviewPath%, %tmpFinal%, 1
FileMove, %tmpFinal%, %Spl_MasterPath%, 1
gDirty := 0
FileDelete, %Spl_PreviewPath%
Spl_PreviewPath := ""
Spl_Open(Spl_MasterPath)
Wave_BuildFromFile_Stream(Spl_MasterPath)
Gosub, Spl_UpdateEditButtons
MsgBox, 64, Commit complete, Changes committed.`nBackup created:`n%bak%
return

Spl_UpdateEditButtons:
global gUndoStack, gRedoStack, gDirty
if (gUndoStack.Length() > 0)
    GuiControl, Enable, Spl_Undo
else
    GuiControl, Disable, Spl_Undo
if (gRedoStack.Length() > 0)
    GuiControl, Enable, Spl_Redo
else
    GuiControl, Disable, Spl_Redo
if (gDirty)
    GuiControl, Enable, Spl_CommitBtn
else
    GuiControl, Disable, Spl_CommitBtn
global Spl_SelectMode, Spl_SelStartSm, Spl_SelEndSm
hasSel := Spl_SelectMode
if (hasSel) {
    GuiControl, Enable, Spl_CutBtn
    GuiControl, Enable, Spl_CopyBtn
    GuiControl, Enable, Spl_DeleteBtn
} else {
    GuiControl, Disable, Spl_CutBtn
    GuiControl, Disable, Spl_CopyBtn
    GuiControl, Disable, Spl_DeleteBtn
}

return

__TT_Off:
ToolTip
return

Spl_Delete:
Gui, Submit, NoHide
st := Spl_SelStartSm + 0
en := Spl_SelEndSm + 0
Sel_Normalize(st, en)
if (en <= st)
{
    SoundBeep, 1500, 60
Gosub, Spl_ClearSelection
Wave_Paint(Spl_GetPos())

    return
}
{
    global gLastSelStart, gLastSelEnd, gLastPx, Spl_Zoom, Spl_ScrollSm
    changed := (s1 != gLastSelStart) || (s2 != gLastSelEnd) || (x1 != gLastPx)
    if (!changed)
        return
    gLastSelStart := s1
    gLastSelEnd := s2
    gLastPx := x1
    logPath := A_Temp "\splicer_sel_debug.txt"
    t := A_Now
    wx := (x2 + 0) - (x1 + 0)
    FileAppend, % t " | DRAW | s=(" s1 "," s2 ") px=(" (x1+0) "," (x2+0) ") w=" w " wraw=" wx " | vis=(" st "," en ") zoom=" (Spl_Zoom+0) " scroll=" (Spl_ScrollSm+0) "\r\n", %logPath%
}

