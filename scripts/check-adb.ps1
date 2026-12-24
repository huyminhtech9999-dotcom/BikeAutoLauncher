param(
    [string]$PhoneIp = $env:PHONE_IP,
    [string]$AdbPort = $env:ADB_PORT
)

. (Join-Path $PSScriptRoot "adb-config.ps1")
$adb = Resolve-AdbExe

Write-Host "=== Danh sach adb devices ===" -ForegroundColor Cyan
& $adb devices -l

Write-Host "`n=== Dich vu mDNS Wireless Debugging (Android 11+) ===" -ForegroundColor Cyan
& $adb mdns services

$target = Get-WifiTarget -PhoneIp $PhoneIp -AdbPort $AdbPort
$state = Get-AdbDeviceState -AdbExe $adb -Target $target
if ($state -ne "device") {
    Write-Host "`n[CANH BAO] Target $target dang o trang thai: $state" -ForegroundColor Yellow
    exit 1
}

Write-Host "`n=== Trang thai Vivo Y11 ($target) ===" -ForegroundColor Green
Write-Host "Model      : $((& $adb -s $target shell getprop ro.product.model).Trim())"
Write-Host "Android    : $((& $adb -s $target shell getprop ro.build.version.release).Trim()) (API $((& $adb -s $target shell getprop ro.build.version.sdk).Trim()))"
Write-Host "FuntouchOS : $((& $adb -s $target shell getprop ro.vivo.os.version).Trim())"
Write-Host "Screen     : $((& $adb -s $target shell wm size) -join ' | ')"
Write-Host "Density    : $((& $adb -s $target shell wm density) -join ' | ')"
Write-Host "Home mac dinh:"
& $adb -s $target shell cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.HOME
Write-Host "Pin & Nhiet do:"
& $adb -s $target shell dumpsys battery | Select-String -Pattern "level:|status:|temperature:"
Write-Host "BikeAutoLauncher:"
$pkg = & $adb -s $target shell pm list packages com.bikeautolauncher
if ($pkg) {
    Write-Host "  Da cai: $pkg" -ForegroundColor Green
    $ws = (& $adb -s $target shell appops get com.bikeautolauncher WRITE_SETTINGS 2>&1) -join ' '
    Write-Host "  WRITE_SETTINGS (Do sang he thong): $ws"
    $wss = & $adb -s $target shell dumpsys package com.bikeautolauncher | Select-String -Pattern "WRITE_SECURE_SETTINGS: granted="
    Write-Host "  WRITE_SECURE_SETTINGS (Toggle GPS/4G): $wss"
    $loc = & $adb -s $target shell dumpsys package com.bikeautolauncher | Select-String -Pattern "ACCESS_FINE_LOCATION: granted="
    Write-Host "  Location: $loc"
} else {
    Write-Host "  Chua cai dat." -ForegroundColor Yellow
}
