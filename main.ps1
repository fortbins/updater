#Requires -RunAsAdministrator
<#
.SYNOPSIS
Self-update script for SearchHost bot.
.DESCRIPTION
Orchestrator. Built by build.ps1 into s.ps1.
On migration - edit only config/constants.ps1
#>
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

# === STEP 0: INIT ===
Initialize-Logger

# === STEP 1: DOWNLOAD ===
if (-not (Invoke-BotDownload)) {
    exit 1
}

# === STEP 2: STOP PROCESS + TASK ===
Stop-BotProcess
Disable-BotTask

# === STEP 3: REPLACE BINARY ===
if (-not (Update-BotBinary)) {
    # Process already killed - try to start whatever is available
    $fallback = $null
    if (Test-Path $script:CURRENT_EXE) { $fallback = $script:CURRENT_EXE }
    elseif (Test-Path $script:OLD_EXE) { $fallback = $script:OLD_EXE }
    if ($fallback) {
        Start-Process -FilePath $fallback -WorkingDirectory (Split-Path $fallback) -WindowStyle Hidden -ErrorAction SilentlyContinue
        Write-Log -msgRu "Fallback: started $fallback" -msgEn "Fallback: started $fallback"
    } else {
        Write-Log -msgRu "FATAL: nothing to start!" -msgEn "FATAL: nothing to start!"
    }
    Enable-BotTask
    exit 1
}

# === STEP 4: CLEAN LOGS ===
Clear-BotLogs

# === STEP 5: LAUNCH NEW INSTANCE ===
if (-not (Start-NewBot)) {
    Enable-BotTask
    exit 1
}

# === STEP 6: REMOVE .old + RE-ENABLE TASK ===
Remove-OldBackup
Enable-BotTask
Write-Log -msgRu "=== UPDATE COMPLETED SUCCESSFULLY ===" -msgEn "=== UPDATE COMPLETED SUCCESSFULLY ==="
exit 0