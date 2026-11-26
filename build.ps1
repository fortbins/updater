$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$outFile = Join-Path $root 's.ps1'

$modules = @(
    'config\constants.ps1',
    'modules\logger.ps1',
    'modules\download.ps1',
    'modules\process.ps1',
    'modules\task.ps1',
    'modules\replace.ps1',
    'modules\cleanup.ps1',
    'modules\launch.ps1'
)

function Read-FileSafe {
    param([string]$path)
    $bytes = [System.IO.File]::ReadAllBytes($path)
    if ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF) {
        $bytes = $bytes[3..($bytes.Length-1)]
        return [System.Text.Encoding]::UTF8.GetString($bytes)
    }
    try {
        $text = [System.Text.Encoding]::UTF8.GetString($bytes)
        if (-not $text.Contains([char]0xFFFD)) { return $text }
    } catch {}
    return [System.IO.File]::ReadAllText($path, [System.Text.Encoding]::Default)
}

$sb = [System.Text.StringBuilder]::new()
[void]$sb.AppendLine('#Requires -RunAsAdministrator')
[void]$sb.AppendLine('')

foreach ($mod in $modules) {
    $content = Read-FileSafe (Join-Path $root $mod)
    [void]$sb.AppendLine($content)
    [void]$sb.AppendLine('')
}

$main = Read-FileSafe (Join-Path $root 'main.ps1')
$main = $main -replace '(?s)\$scriptRoot\s*=\s*if\s*\(\$PSScriptRoot\).*?\r?\n\}\r?\n', ''
$main = $main -replace '#Requires\s+-RunAsAdministrator', ''
$main = $main -replace '(?s)<#.*?#>\r?\n', ''
[void]$sb.AppendLine($main)

# UTF-8 WITH BOM - PowerShell 5.1 requires BOM to detect UTF-8
$utf8Bom = New-Object System.Text.UTF8Encoding $true
[System.IO.File]::WriteAllText($outFile, $sb.ToString(), $utf8Bom)

Write-Host "Built: $outFile ($([math]::Round((Get-Item $outFile).Length/1KB, 2)) KB)"