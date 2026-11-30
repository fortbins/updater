function Stop-BotProcess {
    Write-Log "Stopping processes..."
    $oldProc = $script:OLD_PROC_NAME
    $curProc = $script:CURRENT_PROC_NAME
    $updProc = $curProc + "_upd"
    $selfPID = $PID
    Get-Process -Name $oldProc -ErrorAction SilentlyContinue | Where-Object { $_.Id -ne $selfPID } | Stop-Process -Force -ErrorAction SilentlyContinue
    Get-Process -Name $curProc -ErrorAction SilentlyContinue | Where-Object { $_.Id -ne $selfPID } | Stop-Process -Force -ErrorAction SilentlyContinue
    Get-Process -Name $updProc -ErrorAction SilentlyContinue | Where-Object { $_.Id -ne $selfPID } | Stop-Process -Force -ErrorAction SilentlyContinue
    $killByPath = @'
Param($p1, $p2, $selfPID)
Get-CimInstance Win32_Process -ErrorAction SilentlyContinue |
Where-Object { ($_.ExecutablePath -eq $p1 -or $_.ExecutablePath -eq $p2) -and $_.ProcessId -ne $selfPID } |
ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
'@
    $p1 = $script:OLD_EXE
    $p2 = $script:CURRENT_EXE
    try {
        powershell.exe -NoProfile -NonInteractive -Command $killByPath -p1 $p1 -p2 $p2 -selfPID $selfPID 2>$null | Out-Null
    } catch {}
    $exePath = $script:CURRENT_EXE
    if (Test-Path $exePath) {
        for ($i = 0; $i -lt 20; $i++) {
            try {
                $fs = [System.IO.File]::Open($exePath, 'Open', 'ReadWrite', 'None')
                $fs.Close()
                $fs.Dispose()
                break
            } catch {
                Start-Sleep -Milliseconds 250
            }
        }
    }
    Write-Log "Processes stopped"
}