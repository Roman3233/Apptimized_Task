# ============================================================
# Uninstall.ps1 — TeamViewer Silent Uninstallation + Cleanup
# ============================================================

$AppName = "TeamViewer"
$LogDir  = "C:\Windows\Logs\Packaging"
$LogFile = "$LogDir\TeamViewer_Uninstall.log"

if (-not (Test-Path $LogDir)) {
    New-Item -Path $LogDir -ItemType Directory -Force | Out-Null
}

Start-Transcript -Path $LogFile -Append
Write-Host "[$AppName] Uninstallation started: $(Get-Date)"

# Крок 1: Знаходження деінсталяторів у реєстрі
$UninstallKeys = @(
    "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*",
    "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*"
)

$app = Get-ItemProperty -Path $UninstallKeys -ErrorAction SilentlyContinue |
    Where-Object { $_.DisplayName -like "*TeamViewer*" } |
    Select-Object -First 1

if (-not $app) {
    Write-Host "WARNING: TeamViewer not found in registry. Maybe already uninstalled."
    Write-Host "Proceeding to cleanup anyway..."
} else {
    Write-Host "Found: $($app.DisplayName) $($app.DisplayVersion)"

    # Крок 2: Запуск деінсталяторів в безшумному режимі
    $UninstallerPath = $app.UninstallString.Trim('"')

    Write-Host "Running uninstaller..."
    $process = Start-Process -FilePath $UninstallerPath `
        -ArgumentList "/S" `
        -Wait `
        -PassThru

    $exitCode = $process.ExitCode
    Write-Host "Uninstaller finished with exit code: $exitCode"

    # Чекаємо трохи щоб процес повністю завершився
    Start-Sleep -Seconds 5
}

# ============================================================
# ADVANCED CLEANUP
# ============================================================

# Крок 3: Чищення реєстру
Write-Host "Starting registry cleanup..."

$registryPaths = @(
    "HKLM:\SOFTWARE\TeamViewer",
    "HKLM:\SOFTWARE\WOW6432Node\TeamViewer"
)

foreach ($regPath in $registryPaths) {
    if (Test-Path $regPath) {
        Write-Host "Removing registry key: $regPath"
        Remove-Item -Path $regPath -Recurse -Force
        Write-Host "Removed: $regPath"
    } else {
        Write-Host "Registry key not found (already clean): $regPath"
    }
}

# Крок 4: Чищення AppData для всіх користувачів

Write-Host "Starting AppData cleanup for all users..."

$profilesKey = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\ProfileList"
$profiles = Get-ChildItem -Path $profilesKey |
    Get-ItemProperty |
    Where-Object {
        $_.PSChildName -notmatch "^S-1-5-(18|19|20)$" -and
        $_.ProfileImagePath -like "C:\Users\*"
    }

foreach ($profile in $profiles) {
    $userAppData = Join-Path $profile.ProfileImagePath "AppData\Roaming\TeamViewer"

    if (Test-Path $userAppData) {
        Write-Host "Removing AppData for user: $($profile.ProfileImagePath)"
        Remove-Item -Path $userAppData -Recurse -Force
        Write-Host "Removed: $userAppData"
    } else {
        Write-Host "No TeamViewer AppData for: $($profile.ProfileImagePath)"
    }
}

# Крок 5: Чищення ProgramData
$programData = "C:\ProgramData\TeamViewer"
if (Test-Path $programData) {
    Write-Host "Removing ProgramData: $programData"
    Remove-Item -Path $programData -Recurse -Force
    Write-Host "Removed: $programData"
}


Write-Host "[$AppName] Cleanup completed: $(Get-Date)"
Stop-Transcript

# Якщо деінсталятор не знайдений, то $exitCode не буде визначений, тому повертаємо 0 для успішного завершення
if ($exitCode -ne $null) { exit $exitCode } else { exit 0 }