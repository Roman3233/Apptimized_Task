# ============================================================
# Install.ps1 — Visual Studio Code Silent Installation
# ============================================================

# 1. Налаштування змінних
$AppName       = "Visual Studio Code"
$InstallerName = "VSCodeSetup-x64.exe"
$LogDir        = "C:\Windows\Logs\Packaging"
$LogFile       = "$LogDir\VSCode_Install.log"

# 2. Створення папки для логів
if (-not (Test-Path $LogDir)) {
    New-Item -Path $LogDir -ItemType Directory -Force | Out-Null
}

# 3. Старт логування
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
    -ArgumentList '/VERYSILENT /NORESTART /MERGETASKS="!runcode,!desktopicon,!quicklaunchicon,!addcontextmenufiles,!addcontextmenufolders"' `
    -Wait `
    -PassThru

$exitCode = $process.ExitCode
Write-Host "Installer finished with exit code: $exitCode"

# 7. Завершення
Write-Host "[$AppName] Installation finished: $(Get-Date)"
Stop-Transcript
exit $exitCode