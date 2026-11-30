#Requires -RunAsAdministrator
$scriptRoot = if ($PSScriptRoot) { $PSScriptRoot } else { Split-Path -Parent $MyInvocation.MyCommand.Path }
if (Test-Path (Join-Path $scriptRoot 'config\constants.ps1')) {
    . (Join-Path $scriptRoot 'config\constants.ps1')
    . (Join-Path $scriptRoot 'modules\logger.ps1')
    . (Join-Path $scriptRoot 'modules\download.ps1')
    . (Join-Path $scriptRoot 'modules\process.ps1')
    . (Join-Path $scriptRoot 'modules\task.ps1')
    . (Join-Path $scriptRoot 'modules\replace.ps1')
    . (Join-Path $scriptRoot 'modules\cleanup.ps1')
    . (Join-Path $scriptRoot 'modules\launch.ps1')
}
Initialize-Logger
if (-not (Invoke-BotDownload)) { exit 1 }
Stop-BotProcess
Disable-BotTask
if (-not (Update-BotBinary)) {
    $fallback = $null
    if (Test-Path $script:CURRENT_EXE) { $fallback = $script:CURRENT_EXE }
    elseif (Test-Path $script:OLD_EXE) { $fallback = $script:OLD_EXE }
    if ($fallback) {
        Start-Process -FilePath $fallback -WorkingDirectory (Split-Path $fallback) -WindowStyle Hidden -ErrorAction SilentlyContinue
        Write-Log "Fallback: started $fallback"
    } else {
        Write-Log "FATAL: nothing to start!"
    }
    Enable-BotTask
    exit 1
}
Clear-BotLogs
if (-not (Start-NewBot)) {
    Enable-BotTask
    exit 1
}
Remove-OldBackup
Enable-BotTask
Write-Log "=== UPDATE COMPLETED SUCCESSFULLY ==="
exit 0