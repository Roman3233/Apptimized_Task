# ============================================================
# Uninstall.ps1 — Mozilla Firefox Silent Uninstallation
# ============================================================

$AppName = "Mozilla Firefox"
$LogDir  = "C:\Windows\Logs\Packaging"
$LogFile = "$LogDir\Firefox_Uninstall.log"

if (-not (Test-Path $LogDir)) {
    New-Item -Path $LogDir -ItemType Directory -Force | Out-Null
}

Start-Transcript -Path $LogFile -Append
Write-Host "[$AppName] Uninstallation started: $(Get-Date)"

# Advanced: закриття Firefox перед деінсталяцією
Write-Host "Checking if Firefox is running..."

$firefoxProcess = Get-Process -Name "firefox" -ErrorAction SilentlyContinue

if ($firefoxProcess) {
    Write-Host "Firefox is running. Closing..."
    
    # Спробуємо закрити нормально
    $firefoxProcess | ForEach-Object {
        $_.CloseMainWindow() | Out-Null
    }
    
    # 5 секунд на нормальне закриття
    Start-Sleep -Seconds 5
    
    # Якщо все ще працює, примусове закриття
    $stillRunning = Get-Process -Name "firefox" -ErrorAction SilentlyContinue
    if ($stillRunning) {
        Write-Host "Force closing Firefox..."
        Stop-Process -Name "firefox" -Force
        Start-Sleep -Seconds 2
    }
    
    Write-Host "Firefox closed successfully."
} else {
    Write-Host "Firefox is not running. Proceeding..."
}

# Знаходження деінсталятора через реєстр
$UninstallKeys = @(
    "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*",
    "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*"
)

$app = Get-ItemProperty -Path $UninstallKeys -ErrorAction SilentlyContinue |
    Where-Object { $_.DisplayName -like "*Firefox*" } |
    Select-Object -First 1

if (-not $app) {
    Write-Host "ERROR: Firefox not found in registry. Is it installed?"
    Stop-Transcript
    exit 1
}

Write-Host "Found: $($app.DisplayName)"

# Запуск деінсталятора
$UninstallerPath = $app.UninstallString.Trim('"')

$process = Start-Process -FilePath $UninstallerPath `
    -ArgumentList "/S" `
    -Wait `
    -PassThru

$exitCode = $process.ExitCode
Write-Host "Uninstaller finished with exit code: $exitCode"

Write-Host "[$AppName] Uninstallation finished: $(Get-Date)"
Stop-Transcript
exit $exitCode