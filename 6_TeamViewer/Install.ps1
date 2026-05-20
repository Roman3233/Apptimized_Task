# ============================================================
# Install.ps1 — TeamViewer Silent Installation
# ============================================================

# 1. Налаштування змінних
$AppName       = "TeamViewer"
$InstallerName = "TeamViewer_Setup_x64.exe"
$LogDir        = "C:\Windows\Logs\Packaging"
$LogFile       = "$LogDir\TeamViewer_Install.log"

# 2. Створення папки для логів, якщо її немає
if (-not (Test-Path $LogDir)) {
    New-Item -Path $LogDir -ItemType Directory -Force | Out-Null
}

# 3. Початок логування
Start-Transcript -Path $LogFile -Append
Write-Host "[$AppName] Installation started: $(Get-Date)"

# 4. Визначення шляху до інсталятора
$InstallerPath = Join-Path $PSScriptRoot $InstallerName

# 5. Перевірка наявності інсталятора
if (-not (Test-Path $InstallerPath)) {
    Write-Host "ERROR: Installer not found at $InstallerPath"
    Stop-Transcript
    exit 1
}

# 6. Запуск інсталятора в безшумному режимі
Write-Host "Running installer..."
$process = Start-Process -FilePath $InstallerPath `
    -ArgumentList "/S" `
    -Wait `
    -PassThru

$exitCode = $process.ExitCode
Write-Host "Installer finished with exit code: $exitCode"

# 7. Завершення
Write-Host "[$AppName] Installation finished: $(Get-Date)"
Stop-Transcript
exit $exitCode