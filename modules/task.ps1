function Disable-BotTask {
    $tn = $script:CURRENT_TASK_NAME
    Write-Log -msgRu "Disabling scheduled task '$tn'..." -msgEn "Disabling scheduled task '$tn'..."
    schtasks /End    /TN $tn 2>$null | Out-Null
    schtasks /Change /TN $tn /DISABLE 2>$null | Out-Null
}

function Enable-BotTask {
    $tn = $script:CURRENT_TASK_NAME
    Write-Log -msgRu "Enabling scheduled task '$tn'..." -msgEn "Enabling scheduled task '$tn'..."
    schtasks /Change /TN $tn /ENABLE 2>$null | Out-Null
}