# ============================================================
# Install.ps1 — Mozilla Firefox Silent Installation
# ============================================================

# 1. Параметри
$AppName       = "Mozilla Firefox"
$InstallerName = "Firefox_Installer.exe"
$ConfigName    = "install.ini"
$LogDir        = "C:\Windows\Logs\Packaging"
$LogFile       = "$LogDir\Firefox_Install.log"

# 2. Підготовка логування
if (-not (Test-Path $LogDir)) {
    New-Item -Path $LogDir -ItemType Directory -Force | Out-Null
}

# 3. Початок логування
Start-Transcript -Path $LogFile -Append
Write-Host "[$AppName] Installation started: $(Get-Date)"

# 4. Шляхи до файлів
$InstallerPath = Join-Path $PSScriptRoot $InstallerName
$ConfigPath    = Join-Path $PSScriptRoot $ConfigName

# 5. Перевірка наявності файлів
if (-not (Test-Path $InstallerPath)) {
    Write-Host "ERROR: Installer not found at $InstallerPath"
    Stop-Transcript
    exit 1
}

if (-not (Test-Path $ConfigPath)) {
    Write-Host "ERROR: Config file not found at $ConfigPath"
    Stop-Transcript
    exit 1
}

# 6. Запуск інсталятора
Write-Host "Running installer with config: $ConfigPath"
$process = Start-Process -FilePath $InstallerPath `
    -ArgumentList "/S /INI=`"$ConfigPath`"" `
    -Wait `
    -PassThru


$exitCode = $process.ExitCode
Write-Host "Installer finished with exit code: $exitCode"

# 7. Завершення
Write-Host "[$AppName] Installation finished: $(Get-Date)"
Stop-Transcript
exit $exitCode