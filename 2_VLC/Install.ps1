# ============================================================
# Install.ps1 — VLC Media Player Silent Installation
# ============================================================

# 1. Налаштування змінних
$AppName       = "VLC Media Player"
$InstallerName = "vlc-3.0.23-win64.exe"
$LogDir        = "C:\Windows\Logs\Packaging"
$LogFile       = "$LogDir\VLC_Install.log"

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
    -ArgumentList "/S /norestart" `
    -Wait `
    -PassThru

$exitCode = $process.ExitCode
Write-Host "Installer finished with exit code: $exitCode"

# 7. Вимкнення автозапуску (якщо VLC додає його)

Write-Host "Checking autostart entries..."

$RunKeys = @(
    "HKCU:\Software\Microsoft\Windows\CurrentVersion\Run",
    "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run"
)

foreach ($key in $RunKeys) {
    # Отримання всіх значень з цього ключа
    $values = Get-ItemProperty -Path $key -ErrorAction SilentlyContinue
    
    # Пошук будь-який записів що містять "vlc" в шляху
    if ($values) {
        $values.PSObject.Properties | Where-Object {
            $_.Value -like "*vlc*"
        } | ForEach-Object {
            Remove-ItemProperty -Path $key -Name $_.Name -Force
            Write-Host "Removed autostart entry: $($_.Name) from $key"
        }
    }
}

Write-Host "Autostart check completed."

# 8. Завершення
Write-Host "[$AppName] Installation finished: $(Get-Date)"
Stop-Transcript
exit $exitCode