#Requires AutoHotkey v2.0
#SingleInstance Ignore
#MaxThreads 1
#MaxThreadsBuffer False

Thread "Interrupt", 0

^!s Up::ConvertSelection("t2s.json")
^!t Up::ConvertSelection("s2twp.json")

ConvertSelection(configName) {
    target := WinExist("A")
    if !target
        return

    inputPath := ""
    outputPath := ""
    try {
        ; Resolve dependencies before Ctrl+C can replace the user's clipboard.
        opencc := FindOpenCC()
        SplitPath opencc, , &binDir
        installedConfig := binDir "\..\share\opencc\" configName
        config := FileExist(installedConfig) ? installedConfig : configName
        if !WinActive("ahk_id " target)
            return

        targetPid := WinGetPID(target)
        beforeCopy := ClipboardSequence()
        if !beforeCopy
            throw Error("無法讀取 Windows 剪貼簿。")
        Send "^c"
        selection := WaitForSelection(target, targetPid, beforeCopy)
        if !selection
            return

        inputPath := MakeTempFile()
        outputPath := MakeTempFile()
        FileAppend selection.Text, inputPath, "UTF-8-RAW"
        command := Format('"{1}" -c "{2}" -i "{3}" -o "{4}"',
            opencc, config, inputPath, outputPath)
        exitCode := RunWait(command, binDir, "Hide")
        if exitCode != 0
            throw Error("OpenCC 轉換失敗（結束代碼 " exitCode "）。")

        result := FileRead(outputPath, "UTF-8")
        if result == ""
            throw Error("OpenCC 輸出了空白內容。")
        if result == selection.Text
            return
        if !WinActive("ahk_id " target) || ClipboardSequence() != selection.Sequence
            return
        A_Clipboard := result
        if WinActive("ahk_id " target) && ClipboardOwner() == A_ScriptHwnd {
            Send "^v"
            ; Give the target time to read the result before another Ctrl+C.
            Sleep 200
        }
    } catch as err {
        TrayTip err.Message, "CCASAP"
    } finally {
        if inputPath != ""
            try FileDelete inputPath
        if outputPath != ""
            try FileDelete outputPath
    }
}

WaitForSelection(target, targetPid, beforeCopy) {
    started := A_TickCount
    while A_TickCount - started < 1000 {
        if !WinActive("ahk_id " target)
            return false

        owner := ClipboardOwner()
        sequence := ClipboardSequence()
        if owner && ClipboardOwnerPID(owner) == targetPid {
            if DllCall("IsClipboardFormatAvailable", "UInt", 15) { ; CF_HDROP
                if sequence != beforeCopy
                    return false
            } else if DllCall("IsClipboardFormatAvailable", "UInt", 13) { ; CF_UNICODETEXT
                ; Reading can trigger delayed rendering and advance the sequence.
                copiedText := A_Clipboard
                afterRead := ClipboardSequence()
                if afterRead && afterRead != beforeCopy && afterRead == sequence
                    && ClipboardOwner() == owner && ClipboardSequence() == afterRead
                    return copiedText == "" ? false : { Text: copiedText, Sequence: afterRead }
            }
        } else if sequence && sequence != beforeCopy {
            return false
        }
        Sleep 20
    }
    return false
}

ClipboardSequence() => DllCall("GetClipboardSequenceNumber", "UInt")

ClipboardOwner() => DllCall("GetClipboardOwner", "Ptr")

ClipboardOwnerPID(owner) {
    pid := 0
    DllCall "GetWindowThreadProcessId", "Ptr", owner, "UInt*", &pid, "UInt"
    return pid
}

FindOpenCC() {
    Loop Parse EnvGet("PATH"), ";" {
        directory := Trim(A_LoopField, ' "' "`t")
        if directory != "" && FileExist(directory "\opencc.exe")
            return directory "\opencc.exe"
    }

    systemProgramFiles := EnvGet("ProgramW6432")
    if systemProgramFiles == ""
        systemProgramFiles := A_ProgramFiles
    for root in [EnvGet("LOCALAPPDATA") "\Microsoft\WinGet\Packages",
                 systemProgramFiles "\WinGet\Packages"] {
        Loop Files root "\BYVoid.OpenCC_*", "D" {
            executable := A_LoopFileFullPath "\bin\opencc.exe"
            if FileExist(executable)
                return executable
        }
    }
    throw Error("找不到 OpenCC。請確認 WinGet 已安裝 BYVoid.OpenCC，或 opencc.exe 位於 PATH。")
}

MakeTempFile() {
    path := Buffer(260 * 2, 0)
    if !DllCall("GetTempFileNameW", "Str", A_Temp, "Str", "cca", "UInt", 0, "Ptr", path, "UInt")
        throw OSError()
    return StrGet(path, "UTF-16")
}
