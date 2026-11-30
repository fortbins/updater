function Start-NewBot {
    Write-Log "Starting new instance..."
    $newProc = Start-Process -FilePath $script:CURRENT_EXE -WorkingDirectory $script:CURRENT_DIR -WindowStyle Hidden -PassThru
    Start-Sleep -Milliseconds 800
    if ($newProc -and -not $newProc.HasExited) {
        Remove-Item $script:NEW_FILE -Force -ErrorAction SilentlyContinue
        Write-Log "New process started (PID: $($newProc.Id))"
        return $true
    } else {
        Write-Log "ERROR: New process failed to start"
        return $false
    }
}
function Remove-OldBackup {
    Start-Sleep -Seconds 3
    if (Test-Path $script:BACKUP_FILE) {
        try {
            Remove-Item $script:BACKUP_FILE -Force -ErrorAction Stop
            Write-Log "Old backup removed"
        } catch {
            Write-Log "Backup busy, scheduling reboot deletion"
            $signature = @'
[DllImport("kernel32.dll", SetLastError=true, CharSet=CharSet.Unicode)]
public static extern bool MoveFileEx(string lpExistingFileName, string lpNewFileName, int dwFlags);
'@
            try {
                $type = Add-Type -MemberDefinition $signature -Name 'MoveFileExHelper' -Namespace 'Win32' -PassThru
                $type::MoveFileEx($script:BACKUP_FILE, $null, 0x4) | Out-Null
            } catch {}
        }
    }
}