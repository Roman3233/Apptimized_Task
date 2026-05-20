# ============================================================
# Install.ps1 — Bandicam Silent Installation with Logging
# ============================================================

# 1. Налаштування змінних
$AppName        = "Bandicam"
$InstallerName  = "bdcamsetup.exe"
$LogDir         = "C:\Windows\Logs\Packaging"

# Два різних логи:
# - ScriptLog  = що робить PowerShell скрипт
# - InstallLog = що робить сам інсталятор 
$ScriptLog      = "$LogDir\Bandicam_Script.log"
$InstallLog     = "$LogDir\Bandicam_Install.log"

# 2. Створення папки для логів, якщо її немає
if (-not (Test-Path $LogDir)) {
    New-Item -Path $LogDir -ItemType Directory -Force | Out-Null
}

# 3. Початок логування для скрипта
Start-Transcript -Path $ScriptLog -Append
Write-Host "[$AppName] Installation started: $(Get-Date)"

# 4. Визначення шляху до інсталятора
$InstallerPath = Join-Path $PSScriptRoot $InstallerName

# 5. Перевірка наявності інсталятора
if (-not (Test-Path $InstallerPath)) {
    Write-Host "ERROR: Installer not found at $InstallerPath"
    Stop-Transcript
    exit 1
}

# 6. Запуск інсталятора в безшумному режимі з логуванням
Write-Host "Running installer..."
Write-Host "Install log will be saved to: $InstallLog"

$process = Start-Process -FilePath $InstallerPath `
    -ArgumentList "/S /LOG=`"$InstallLog`"" `
    -Wait `
    -PassThru

$exitCode = $process.ExitCode
Write-Host "Installer finished with exit code: $exitCode"

# 7. Перевірка результату інсталяції через лог інсталятора
if (Test-Path $InstallLog) {
    $logSize = (Get-Item $InstallLog).Length
    Write-Host "Install log created successfully. Size: $logSize bytes"
} else {
    Write-Host "WARNING: Install log was not created by installer."
    Write-Host "This NSIS build may not support /LOG= parameter."
}

# 8. Завершення
Write-Host "[$AppName] Installation finished: $(Get-Date)"
Stop-Transcript
exit $exitCode