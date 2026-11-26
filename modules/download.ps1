function Invoke-BotDownload {
    $url = $script:DOWNLOAD_URL
    $nf  = $script:NEW_FILE
    Write-Log -msgRu "Download from: $url" -msgEn "Downloading from: $url"
    Write-Log -msgRu "Target file: $nf" -msgEn "Target file: $nf"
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
                Write-Log -msgRu "Downloaded: $sizeMB MB" -msgEn "Downloaded: $sizeMB MB"
                return $true
            }
            Write-Log -msgRu "File too small: $size bytes" -msgEn "File too small: $size bytes"
        }
    } catch {
        $msg = $_.Exception.Message
        Write-Log -msgRu "Download error: $msg" -msgEn "Download error: $msg"
    }
    Write-Log -msgRu "FATAL: Download failed" -msgEn "FATAL: Download failed"
    return $false
}