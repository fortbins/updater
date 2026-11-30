function Write-Log {
    param([string]$msg)
    $time = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
    try {
        Add-Content -Path $script:UPD_LOG -Value "[$time] $msg" -Encoding UTF8 -ErrorAction SilentlyContinue
    } catch {}
}
function Initialize-Logger {
    try {
        "========================================" | Out-File $script:UPD_LOG -Encoding UTF8 -Force
    } catch {}
    Write-Log "=== UPDATE STARTED ==="
    Write-Log "URL: $($script:DOWNLOAD_URL)"
    Write-Log "OLD: $($script:OLD_EXE)"
    Write-Log "TARGET: $($script:CURRENT_EXE)"
}