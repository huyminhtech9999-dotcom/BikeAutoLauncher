param(
    [string]$PhoneIp = $env:PHONE_IP,
    [string]$AdbPort = $env:ADB_PORT,
    [switch]$Apply
)

. (Join-Path $PSScriptRoot "adb-config.ps1")
$paths = Get-ProjectPaths
$adb = Resolve-AdbExe
$target = Get-WifiTarget -PhoneIp $PhoneIp -AdbPort $AdbPort
Assert-WifiDeviceConnected -AdbExe $adb -Target $target -AutoConnect

# Danh sach package bloatware Vivo Y11 (1906 / Funtouch OS 11.5) an toan de disable-user.
# KHONG cham vao: com.bbk.launcher2, GMS, Play Store, Maps, PermissionManager, DaemonService, Keyboard, WebView.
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
    Write-Host "=== DRY-RUN: Cac package se duoc disable-user (them -Apply de thuc thi) ===" -ForegroundColor Yellow
    $targets | ForEach-Object { Write-Host "  - $_" }
    Write-Host "`nTong cong: $($targets.Count) package. De thuc thi:"
    Write-Host "  .\debloat-vivo-y11.ps1 -Apply" -ForegroundColor Cyan
    exit 0
}

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backupFile = Join-Path $paths.Docs "debloat-backup-$stamp.txt"
New-Item -ItemType Directory -Force -Path $paths.Docs | Out-Null
$targets | Set-Content -Path $backupFile -Encoding UTF8

Write-Host "=== Bat dau disable-user (backup: $backupFile) ===" -ForegroundColor Cyan
foreach ($pkg in $targets) {
    $res = & $adb -s $target shell pm disable-user --user 0 $pkg 2>&1
    Write-Host "  $pkg => $res"
}
Write-Host "`n[OK] Hoan tat debloat. Co the rollback bang:" -ForegroundColor Green
Write-Host "  .\rollback-debloat.ps1 -BackupFile `"$backupFile`""
