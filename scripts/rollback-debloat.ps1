param(
    [string]$PhoneIp = $env:PHONE_IP,
    [string]$AdbPort = $env:ADB_PORT,
    [string]$BackupFile = "",
    [switch]$RestoreLauncher,
    [switch]$RestoreAnimations
)

. (Join-Path $PSScriptRoot "adb-config.ps1")
$paths = Get-ProjectPaths
$adb = Resolve-AdbExe
$target = Get-WifiTarget -PhoneIp $PhoneIp -AdbPort $AdbPort
Assert-WifiDeviceConnected -AdbExe $adb -Target $target -AutoConnect

if ([string]::IsNullOrWhiteSpace($BackupFile)) {
    $latest = Get-ChildItem -Path $paths.Docs -Filter "debloat-backup-*.txt" -ErrorAction SilentlyContinue |
        Sort-Object LastWriteTime -Descending | Select-Object -First 1
    if ($latest) {
        $BackupFile = $latest.FullName
    }
}

if (-not [string]::IsNullOrWhiteSpace($BackupFile) -and (Test-Path $BackupFile)) {
    Write-Host "=== Khoi phuc cac package tu: $BackupFile ===" -ForegroundColor Cyan
    $pkgs = Get-Content $BackupFile | Where-Object { -not [string]::IsNullOrWhiteSpace($_) }
    foreach ($pkg in $pkgs) {
        $p = $pkg.Trim()
        & $adb -s $target shell pm enable --user 0 $p 2>&1 | Out-Host
    }
} else {
    Write-Host "Khong tim thay file backup debloat. Bo qua buoc enable package." -ForegroundColor Yellow
}

if ($RestoreAnimations) {
    Write-Host "`nKhoi phuc animation (1.0x) va background process limit mac dinh..." -ForegroundColor Cyan
    & $adb -s $target shell settings put global window_animation_scale 1.0
    & $adb -s $target shell settings put global transition_animation_scale 1.0
    & $adb -s $target shell settings put global animator_duration_scale 1.0
    & $adb -s $target shell settings delete global activity_manager_constants
}

if ($RestoreLauncher) {
    Write-Host "`nKhoi phuc launcher mac dinh Vivo (com.bbk.launcher2/.Launcher)..." -ForegroundColor Cyan
    & $adb -s $target shell cmd package set-home-activity com.bbk.launcher2/.Launcher
    & $adb -s $target shell am start -n com.bbk.launcher2/.Launcher
}
Write-Host "[OK] Hoan tat rollback." -ForegroundColor Green
