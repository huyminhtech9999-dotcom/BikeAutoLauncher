param(
    [string]$PhoneIp = $env:PHONE_IP,
    [string]$AdbPort = $env:ADB_PORT
)

. (Join-Path $PSScriptRoot "adb-config.ps1")
$adb = Resolve-AdbExe
$target = Get-WifiTarget -PhoneIp $PhoneIp -AdbPort $AdbPort
Assert-WifiDeviceConnected -AdbExe $adb -Target $target -AutoConnect

$pkg = "com.bikeautolauncher"
Write-Host "=== Cap quyen dac biet cho $pkg tren $target ===" -ForegroundColor Cyan

Write-Host "1. WRITE_SECURE_SETTINGS (toggle GPS truc tiep)..."
& $adb -s $target shell pm grant $pkg android.permission.WRITE_SECURE_SETTINGS
if ($LASTEXITCODE -ne 0) { Write-Host "   [CANH BAO] Khong cap duoc WRITE_SECURE_SETTINGS" -ForegroundColor Yellow }

Write-Host "2. WRITE_SETTINGS (chinh Do sang he thong)..."
& $adb -s $target shell appops set $pkg WRITE_SETTINGS allow
if ($LASTEXITCODE -ne 0) { Write-Host "   [CANH BAO] Khong cap duoc WRITE_SETTINGS" -ForegroundColor Yellow }

Write-Host "3. ACCESS_FINE_LOCATION / ACCESS_COARSE_LOCATION (Google Maps web)..."
& $adb -s $target shell pm grant $pkg android.permission.ACCESS_FINE_LOCATION
& $adb -s $target shell pm grant $pkg android.permission.ACCESS_COARSE_LOCATION

Write-Host "`n=== Kiem tra sau khi cap ===" -ForegroundColor Green
$wss = & $adb -s $target shell dumpsys package $pkg | Select-String -Pattern "WRITE_SECURE_SETTINGS: granted="
$ws = (& $adb -s $target shell appops get $pkg WRITE_SETTINGS 2>&1) -join ' '
$loc = & $adb -s $target shell dumpsys package $pkg | Select-String -Pattern "ACCESS_FINE_LOCATION: granted="
Write-Host "WRITE_SECURE_SETTINGS : $wss"
Write-Host "WRITE_SETTINGS        : $ws"
Write-Host "ACCESS_FINE_LOCATION  : $loc"
