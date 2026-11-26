function Clear-BotLogs {
    $dir = $script:CURRENT_DIR
    Write-Log -msgRu "Cleaning *.log files in $dir" -msgEn "Cleaning *.log files in $dir"
    Get-ChildItem -Path $dir -Filter "*.log" -File -ErrorAction SilentlyContinue |
    ForEach-Object {
        $name = $_.Name
        $full = $_.FullName
        try {
            Remove-Item $full -Force -ErrorAction Stop
            Write-Log -msgRu "  removed: $name" -msgEn "  removed: $name"
        } catch {
            Write-Log -msgRu "  skipped (busy): $name" -msgEn "  skipped (busy): $name"
        }
    }
}