# ============================================================
# Install.ps1 — Notepad++ Silent Installation
# ============================================================

# 1. Налаштування змінних
$AppName    = "Notepad++"
$InstallerName = "npp.8.9.5.Installer.x64.exe"  # назва файлу інсталятора
$LogDir     = "C:\Windows\Logs\Packaging"
$LogFile    = "$LogDir\NotepadPlusPlus_Install.log"

# 2. Створення папки для логів, якщо її немає 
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
    -ArgumentList "/S /nodesktopicon" `
    -Wait `
    -PassThru    

$exitCode = $process.ExitCode
Write-Host "Installer finished with exit code: $exitCode"

# 7. Вимкнення авто-оновлення
Write-Host "Disabling auto-update..."

# Видалення папки Updater, яка містить файли авто-оновлення
$UpdaterPath = "C:\Program Files\Notepad++\updater"
if (Test-Path $UpdaterPath) {
    Remove-Item -Path $UpdaterPath -Recurse -Force
    Write-Host "Updater folder removed."
}

# -8. Завершення 
Write-Host "[$AppName] Installation finished: $(Get-Date)"
Stop-Transcript
exit $exitCode 