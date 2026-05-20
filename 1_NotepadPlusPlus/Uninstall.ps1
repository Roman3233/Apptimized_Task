# ============================================================
# Uninstall.ps1 — Notepad++ Silent Uninstallation
# ============================================================

$AppName = "Notepad++"
$LogDir  = "C:\Windows\Logs\Packaging"
$LogFile = "$LogDir\NotepadPlusPlus_Uninstall.log"

if (-not (Test-Path $LogDir)) {
    New-Item -Path $LogDir -ItemType Directory -Force | Out-Null
}

Start-Transcript -Path $LogFile -Append
Write-Host "[$AppName] Uninstallation started: $(Get-Date)"

# Задання шляху до деінсталятора
$UninstallerPath = "C:\Program Files\Notepad++\uninstall.exe"

if (-not (Test-Path $UninstallerPath)) {
    Write-Host "ERROR: Uninstaller not found. Is $AppName installed?"
    Stop-Transcript
    exit 1
}

# Запуск деінсталятора в безшумному режимі
Write-Host "Running uninstaller..."
$process = Start-Process -FilePath $UninstallerPath `
    -ArgumentList "/S" `
    -Wait `
    -PassThru

$exitCode = $process.ExitCode
Write-Host "Uninstaller finished with exit code: $exitCode"

Write-Host "[$AppName] Uninstallation finished: $(Get-Date)"
Stop-Transcript
exit $exitCode