param(
    [string]$PhoneIp = $env:PHONE_IP,
    [string]$AdbPort = $env:ADB_PORT,
    [switch]$RestartServer
)

. (Join-Path $PSScriptRoot "adb-config.ps1")
$adb = Resolve-AdbExe

if ($RestartServer) {
    Write-Host "Khoi dong lai ADB server..." -ForegroundColor Yellow
    & $adb kill-server
    Start-Sleep -Seconds 1
    & $adb start-server
    Start-Sleep -Seconds 2
}

$target = $null
try {
    $target = Get-WifiTarget -PhoneIp $PhoneIp -AdbPort $AdbPort
} catch {
    $target = $null
}

if ($target) {
    Write-Host "Ngat ket noi cu: $target" -ForegroundColor Yellow
    & $adb disconnect $target | Out-Null
    Start-Sleep -Seconds 1
    & $adb connect $target | Out-Host
    Start-Sleep -Seconds 1
    $state = Get-AdbDeviceState -AdbExe $adb -Target $target
    if ($state -eq "device") {
        Save-LastWifiTarget -Target $target
        Write-Host "[OK] Reconnect thanh cong: $target" -ForegroundColor Green
        exit 0
    }
}

Write-Host "`nKhong reconnect duoc target cu. Dang quet mDNS Wireless Debugging..." -ForegroundColor Cyan
$mdns = & $adb mdns services
$mdns | Out-Host
$connectLine = $mdns | Where-Object { $_ -match '_adb-tls-connect\._tcp\.\s+(\d{1,3}(?:\.\d{1,3}){3}:\d+)' } | Select-Object -First 1
if ($connectLine -and $connectLine -match '(\d{1,3}(?:\.\d{1,3}){3}:\d+)') {
    $discovered = $Matches[1]
    Write-Host "Tim thay thiet bi mDNS: $discovered — dang ket noi..." -ForegroundColor Cyan
    & $adb connect $discovered | Out-Host
    Start-Sleep -Seconds 1
    if ((Get-AdbDeviceState -AdbExe $adb -Target $discovered) -eq "device") {
        Save-LastWifiTarget -Target $discovered
        Write-Host "[OK] Ket noi thanh cong qua mDNS: $discovered" -ForegroundColor Green
        exit 0
    }
}

Write-Host "`n[HUONG DAN] Tren Vivo Y11 (Android 11):" -ForegroundColor Yellow
Write-Host "1. Mo Cai dat -> Tuy chon nha phat trien -> Go loi khong day (Wireless debugging)"
Write-Host "2. Xem IP & Port hien tai (thuong doi cong sau khi reboot)."
Write-Host "3. Chay: .\connect-wifi.ps1 -PhoneIp <IP> -AdbPort <PORT>"
exit 1
