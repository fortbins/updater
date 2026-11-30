function Update-BotBinary {
    if ($script:IS_MIGRATION) {
        Write-Log "Migration mode: OLD != CURRENT"
        $cur = $script:CURRENT_EXE
        $nf  = $script:NEW_FILE
        $bf  = $script:BACKUP_FILE
        if (Test-Path $cur) {
            Remove-Item $bf -Force -ErrorAction SilentlyContinue
            try {
                Rename-Item -Path $cur -NewName $bf -Force -ErrorAction Stop
            } catch {
                Write-Log "Failed to free CURRENT: $($_.Exception.Message)"
                return $false
            }
        }
        try {
            $leaf = Split-Path -Leaf $cur
            Rename-Item -Path $nf -NewName $leaf -Force -ErrorAction Stop
            Write-Log "Migration done: .new -> CURRENT"
            return $true
        } catch {
            Write-Log "Rename failed, fallback to Copy: $($_.Exception.Message)"
            try {
                Copy-Item -Path $nf -Destination $cur -Force -ErrorAction Stop
                Remove-Item $nf -Force -ErrorAction SilentlyContinue
                Write-Log "Migration via Copy success"
                return $true
            } catch {
                if (Test-Path $bf) {
                    Rename-Item -Path $bf -NewName (Split-Path -Leaf $cur) -Force -ErrorAction SilentlyContinue
                }
                Write-Log "FATAL: Migration failed: $($_.Exception.Message)"
                return $false
            }
        }
    }
    Write-Log "Update mode: OLD == CURRENT"
    $cur = $script:CURRENT_EXE
    $bf  = $script:BACKUP_FILE
    $nf  = $script:NEW_FILE
    Remove-Item $bf -Force -ErrorAction SilentlyContinue
    $ok = $false
    for ($i = 1; $i -le 5; $i++) {
        try {
            Rename-Item -Path $cur -NewName $bf -Force -ErrorAction Stop
            $ok = $true
            break
        } catch {
            Write-Log "Attempt $i/5: file busy"
            Start-Sleep -Milliseconds 500
        }
    }
    if (-not $ok) {
        Write-Log "Failed to rename CURRENT to .old"
        return $false
    }
    Write-Log "CURRENT renamed to .old"
    try {
        $leaf = Split-Path -Leaf $cur
        Rename-Item -Path $nf -NewName $leaf -Force -ErrorAction Stop
        Write-Log ".new renamed to CURRENT (atomic)"
        return $true
    } catch {
        Write-Log "Replace failed, rollback: $($_.Exception.Message)"
        try {
            Rename-Item -Path $bf -NewName (Split-Path -Leaf $cur) -Force -ErrorAction Stop
            Write-Log "Rollback success: .old restored"
        } catch {
            Write-Log "FATAL: Rollback failed!"
        }
        return $false
    }
}