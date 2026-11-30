function Invoke-BotDownload {
    $url = $script:DOWNLOAD_URL
    $nf  = $script:NEW_FILE
    Write-Log "Downloading from: $url"
    Write-Log "Target file: $nf"
    try {
        Remove-Item $nf -Force -ErrorAction SilentlyContinue
        try {
            Start-BitsTransfer -Source $url -Destination $nf -Priority Foreground -ErrorAction Stop
        } catch {
            (New-Object System.Net.WebClient).DownloadFile($url, $nf)
        }
        if (Test-Path $nf) {
            $size = (Get-Item $nf).Length
            if ($size -gt 1048576) {
                $sizeMB = [math]::Round($size / 1MB, 2)
                Write-Log "Downloaded: $sizeMB MB"
                return $true
            }
            Write-Log "File too small: $size bytes"
        }
    } catch {
        Write-Log "Download error: $($_.Exception.Message)"
    }
    Write-Log "FATAL: Download failed"
    return $false
}