# ============================================================
# Uninstall.ps1 — Visual Studio Code Silent Uninstallation
# ============================================================

$AppName = "Visual Studio Code"
$LogDir  = "C:\Windows\Logs\Packaging"
$LogFile = "$LogDir\VSCode_Uninstall.log"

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
    Where-Object { $_.DisplayName -like "*Visual Studio Code*" } |
    Select-Object -First 1

if (-not $app) {
    Write-Host "ERROR: VS Code not found in registry."
    Stop-Transcript
    exit 1
}

Write-Host "Found: $($app.DisplayName) $($app.DisplayVersion)"

# Вибираємо тихий деінсталятор, якщо він є
$uninstallCmd = if ($app.QuietUninstallString) {
    $app.QuietUninstallString
} else {
    $app.UninstallString
}

Write-Host "Uninstall command: $uninstallCmd"

# Розбиття на шлях і аргументи, бо Start-Process потребує їх окремо
if ($uninstallCmd -match '^"([^"]+)"\s*(.*)$') {
    $exePath = $matches[1]
    $exeArgs = $matches[2] + " /VERYSILENT /NORESTART"
} else {
    $exePath = $uninstallCmd
    $exeArgs = "/VERYSILENT /NORESTART"
}

$process = Start-Process -FilePath $exePath `
    -ArgumentList $exeArgs `
    -Wait `
    -PassThru

$exitCode = $process.ExitCode
Write-Host "Uninstaller finished with exit code: $exitCode"

Write-Host "[$AppName] Uninstallation finished: $(Get-Date)"
Stop-Transcript
exit $exitCode