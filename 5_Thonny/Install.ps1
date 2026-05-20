# ============================================================
# Install.ps1 — Thonny Silent Installation (All Users)
# ============================================================

# 1. Налаштування змінних
$AppName       = "Thonny"
$InstallerName = "thonny-4.1.6.exe"
$LogDir        = "C:\Windows\Logs\Packaging"
$LogFile       = "$LogDir\Thonny_Install.log"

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

# 6. Перевірка прав адміністратора
$currentUser = [Security.Principal.WindowsIdentity]::GetCurrent()
$principal   = [Security.Principal.WindowsPrincipal]$currentUser
$isAdmin     = $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $isAdmin) {
    Write-Host "ERROR: This script must be run as Administrator (required for /ALLUSERS)"
    Stop-Transcript
    exit 1
}

# 7. Запуск інсталятора в безшумному режимі для всіх користувачів
Write-Host "Running installer for all users..."
$process = Start-Process -FilePath $InstallerPath `
    -ArgumentList "/VERYSILENT /NORESTART /ALLUSERS" `
    -Wait `
    -PassThru

$exitCode = $process.ExitCode
Write-Host "Installer finished with exit code: $exitCode"

# 8. Перевірка результату
$expectedPath1 = "C:\Program Files\Thonny"
$expectedPath2 = "C:\Program Files (x86)\Thonny"

if (Test-Path $expectedPath1) {
    Write-Host "SUCCESS: Thonny installed at $expectedPath1 (All Users)"
} elseif (Test-Path $expectedPath2) {
    Write-Host "SUCCESS: Thonny installed at $expectedPath2 (All Users, 32-bit)"
} else {
    Write-Host "WARNING: Thonny not found at expected path"
}

# 9. Завершення
Write-Host "[$AppName] Installation finished: $(Get-Date)"
Stop-Transcript
exit $exitCode