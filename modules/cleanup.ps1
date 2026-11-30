function Clear-BotLogs {
    $dir = $script:CURRENT_DIR
    Write-Log "Cleaning *.log in $dir"
    Get-ChildItem -Path $dir -Filter "*.log" -File -ErrorAction SilentlyContinue |
    ForEach-Object {
        try {
            Remove-Item $_.FullName -Force -ErrorAction Stop
            Write-Log "  removed: $($_.Name)"
        } catch {
            Write-Log "  skipped (busy): $($_.Name)"
        }
    }
}