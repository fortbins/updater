function Write-Log {
    param(
        [string]$msgRu,
        [string]$msgEn = $msgRu
    )
    $time = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
    $fileLine = "[$time] $msgRu"
    $log = $script:UPD_LOG
    try {
        Add-Content -Path $log -Value $fileLine -Encoding UTF8 -ErrorAction SilentlyContinue
    } catch {}
}

function Initialize-Logger {
    $log = $script:UPD_LOG
    try {
        "========================================" | Out-File $log -Encoding UTF8 -Force
    } catch {}
    Write-Log -msgRu "=== НАЧАЛО ОБНОВЛЕНИЯ ===" -msgEn "=== UPDATE STARTED ==="
    $url = $script:DOWNLOAD_URL
    $old = $script:OLD_EXE
    $target = $script:CURRENT_EXE
    Write-Log -msgRu "URL загрузки: $url" -msgEn "Download URL: $url"
    Write-Log -msgRu "Старый EXE  : $old" -msgEn "OLD exe     : $old"
    Write-Log -msgRu "Целевой EXE : $target" -msgEn "Target EXE  : $target"
}