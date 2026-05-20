# ============================================================
# Uninstall.ps1 — VLC Media Player Silent Uninstallation
# ============================================================

$AppName = "VLC Media Player"
$LogDir  = "C:\Windows\Logs\Packaging"
$LogFile = "$LogDir\VLC_Uninstall.log"

if (-not (Test-Path $LogDir)) {
    New-Item -Path $LogDir -ItemType Directory -Force | Out-Null
}

Start-Transcript -Path $LogFile -Append
Write-Host "[$AppName] Uninstallation started: $(Get-Date)"

# Знаходження деінсталяторів у реєстрі
$UninstallKeys = @(
    "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*",
    "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*"
)

$app = Get-ItemProperty -Path $UninstallKeys -ErrorAction SilentlyContinue |
    Where-Object { $_.DisplayName -like "*VLC*" } |
    Select-Object -First 1

if (-not $app) {
    Write-Host "ERROR: VLC not found in registry."
    Stop-Transcript
    exit 1
}

Write-Host "Found: $($app.DisplayName) $($app.DisplayVersion)"

# запуск деінсталяторів в безшумному режимі
$UninstallerPath = $app.UninstallString.Trim('"')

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