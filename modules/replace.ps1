function Update-BotBinary {
    if ($script:IS_MIGRATION) {
        Write-Log -msgRu "Migration mode: OLD != CURRENT" -msgEn "Migration mode: OLD != CURRENT"
        $cur = $script:CURRENT_EXE
        $nf  = $script:NEW_FILE
        $bf  = $script:BACKUP_FILE
        Write-Log -msgRu "  OLD: $($script:OLD_EXE)" -msgEn "  OLD: $($script:OLD_EXE)"
        Write-Log -msgRu "  CURRENT: $cur" -msgEn "  CURRENT: $cur"

        # If CURRENT already exists - rename to .old instead of deleting
        if (Test-Path $cur) {
            Remove-Item $bf -Force -ErrorAction SilentlyContinue
            try {
                Rename-Item -Path $cur -NewName $bf -Force -ErrorAction Stop
            } catch {
                $msg = $_.Exception.Message
                Write-Log -msgRu "Failed to free CURRENT: $msg" -msgEn "Failed to free CURRENT: $msg"
                return $false
            }
        }

        try {
            $leaf = Split-Path -Leaf $cur
            Rename-Item -Path $nf -NewName $leaf -Force -ErrorAction Stop
            Write-Log -msgRu "Migration done: .new -> CURRENT" -msgEn "Migration done: .new -> CURRENT"
            return $true
        } catch {
            $msg = $_.Exception.Message
            Write-Log -msgRu "Rename failed, fallback to Copy: $msg" -msgEn "Rename failed, fallback to Copy: $msg"
            try {
                Copy-Item -Path $nf -Destination $cur -Force -ErrorAction Stop
                Remove-Item $nf -Force -ErrorAction SilentlyContinue
                Write-Log -msgRu "Migration via Copy success" -msgEn "Migration via Copy success"
                return $true
            } catch {
                $msg2 = $_.Exception.Message
                # Rollback: restore .old if it was created
                if (Test-Path $bf) {
                    Rename-Item -Path $bf -NewName (Split-Path -Leaf $cur) -Force -ErrorAction SilentlyContinue
                }
                Write-Log -msgRu "FATAL: Migration failed: $msg2" -msgEn "FATAL: Migration failed: $msg2"
                return $false
            }
        }
    }

    # Scenario 1: atomic replace (OLD == CURRENT)
    Write-Log -msgRu "Update mode: OLD == CURRENT" -msgEn "Update mode: OLD == CURRENT"
    $cur = $script:CURRENT_EXE
    $bf  = $script:BACKUP_FILE
    $nf  = $script:NEW_FILE

    Remove-Item $bf -Force -ErrorAction SilentlyContinue

    # Rename CURRENT -> .old with retries
    $ok = $false
    for ($i = 1; $i -le 5; $i++) {
        try {
            Rename-Item -Path $cur -NewName $bf -Force -ErrorAction Stop
            $ok = $true
            break
        } catch {
            Write-Log -msgRu "Attempt $i/5: file busy" -msgEn "Attempt $i/5: file busy"
            Start-Sleep -Milliseconds 500
        }
    }
    if (-not $ok) {
        Write-Log -msgRu "Failed to rename CURRENT to .old" -msgEn "Failed to rename CURRENT to .old"
        return $false
    }
    Write-Log -msgRu "CURRENT renamed to .old" -msgEn "CURRENT renamed to .old"

    # Rename .new -> CURRENT
    try {
        $leaf = Split-Path -Leaf $cur
        Rename-Item -Path $nf -NewName $leaf -Force -ErrorAction Stop
        Write-Log -msgRu ".new renamed to CURRENT (atomic)" -msgEn ".new renamed to CURRENT (atomic)"
        return $true
    } catch {
        $msg = $_.Exception.Message
        Write-Log -msgRu "Replace failed, rollback: $msg" -msgEn "Replace failed, rollback: $msg"
        try {
            Rename-Item -Path $bf -NewName (Split-Path -Leaf $cur) -Force -ErrorAction Stop
            Write-Log -msgRu "Rollback success: .old restored to CURRENT" -msgEn "Rollback success: .old restored to CURRENT"
        } catch {
            Write-Log -msgRu "FATAL: Rollback failed, bot may be lost!" -msgEn "FATAL: Rollback failed, bot may be lost!"
        }
        return $false
    }
}