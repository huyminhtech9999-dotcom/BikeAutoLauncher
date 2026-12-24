param(
    [string]$PhoneIp = $env:PHONE_IP,
    [string]$AdbPort = $env:ADB_PORT,
    [switch]$Apply,
    [switch]$DisableAnimations,
    [switch]$LimitBackground,
    [int]$MaxCachedProcesses = 6,
    [switch]$RestoreSystemTweaks
)

. (Join-Path $PSScriptRoot "adb-config.ps1")
$paths = Get-ProjectPaths
$adb = Resolve-AdbExe
$target = Get-WifiTarget -PhoneIp $PhoneIp -AdbPort $AdbPort
Assert-WifiDeviceConnected -AdbExe $adb -Target $target -AutoConnect

if ($RestoreSystemTweaks) {
    Write-Host "=== Khoi phuc animation & gioi han nen mac dinh ===" -ForegroundColor Cyan
    & $adb -s $target shell settings put global window_animation_scale 1.0
    & $adb -s $target shell settings put global transition_animation_scale 1.0
    & $adb -s $target shell settings put global animator_duration_scale 1.0
    & $adb -s $target shell settings delete global activity_manager_constants
    Write-Host "[OK] Da khoi phuc animation (1.0x) va background limit mac dinh." -ForegroundColor Green
    exit 0
}

if ($DisableAnimations) {
    Write-Host "=== Tat animation he thong toan may ($target) ===" -ForegroundColor Cyan
    & $adb -s $target shell settings put global window_animation_scale 0
    & $adb -s $target shell settings put global transition_animation_scale 0
    & $adb -s $target shell settings put global animator_duration_scale 0
    Write-Host "[OK] window/transition/animator_duration_scale = 0" -ForegroundColor Green
}

if ($LimitBackground) {
    Write-Host "=== Gioi han tien trinh nen (max_cached_processes=$MaxCachedProcesses) ===" -ForegroundColor Cyan
    & $adb -s $target shell settings put global activity_manager_constants "max_cached_processes=$MaxCachedProcesses"
    Write-Host "[OK] Da ap dung gioi han tien trinh nen an toan." -ForegroundColor Green
}

# Goi lai danh sach package an toan tu debloat-vivo-y11.ps1
$safeBloatPackages = @(
    "com.vivo.magazine",
    "com.vivo.globalsearch",
    "com.vivo.unionpay",
    "com.vivo.easyshare",
    "com.vivo.ewarranty",
    "com.vivo.scanner",
    "com.vivo.livewallpaper.coffeetime",
    "com.vivo.livewallpaper.coralsea",
    "com.vivo.livewallpaper.floatingcloud",
    "com.vivo.livewallpaper.silk",
    "com.vlife.vivo.wallpaper",
    "com.bbk.photoframewidget",
    "com.bbk.scene.indoor",
    "com.yozo.vivo.office",
    "com.vivo.gamecube",
    "com.vivo.gametrain",
    "com.vivo.gamewatch",
    "com.vivo.doubletimezoneclock",
    "com.vivo.dream.clock",
    "com.vivo.dream.weather",
    "com.vivo.smartshot",
    "com.vivo.floatingball",
    "com.android.browser"
)

$installed = (& $adb -s $target shell pm list packages) | ForEach-Object { ($_ -replace '^package:', '').Trim() }
$targets = $safeBloatPackages | Where-Object { $installed -contains $_ }

if (-not $Apply) {
    Write-Host "`n=== DRY-RUN: Package co the disable-user ($($targets.Count)) ===" -ForegroundColor Yellow
    $targets | ForEach-Object { Write-Host "  - $_" }
    Write-Host "`nVi du su dung:" -ForegroundColor Cyan
    Write-Host "  .\debloat.ps1 -DisableAnimations -LimitBackground"
    Write-Host "  .\debloat.ps1 -Apply -DisableAnimations -LimitBackground"
    Write-Host "  .\debloat.ps1 -RestoreSystemTweaks"
    exit 0
}

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backupFile = Join-Path $paths.Docs "debloat-backup-$stamp.txt"
New-Item -ItemType Directory -Force -Path $paths.Docs | Out-Null
$targets | Set-Content -Path $backupFile -Encoding UTF8

Write-Host "`n=== Bat dau disable-user (backup: $backupFile) ===" -ForegroundColor Cyan
foreach ($pkg in $targets) {
    $res = & $adb -s $target shell pm disable-user --user 0 $pkg 2>&1
    Write-Host "  $pkg => $res"
}
Write-Host "`n[OK] Hoan tat debloat. Co the rollback bang:" -ForegroundColor Green
Write-Host "  .\rollback-debloat.ps1 -BackupFile `"$backupFile`" -RestoreAnimations"
