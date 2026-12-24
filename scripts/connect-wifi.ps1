param(
    [string]$PhoneIp = $env:PHONE_IP,
    [string]$AdbPort = $(if ($env:ADB_PORT) { $env:ADB_PORT } else { "5555" }),
    [string]$PairPort = "",
    [string]$PairCode = ""
)

. (Join-Path $PSScriptRoot "adb-config.ps1")
$adb = Resolve-AdbExe

if ([string]::IsNullOrWhiteSpace($PhoneIp)) {
    throw "Vui long truyen -PhoneIp <IP> hoac dat `$env:PHONE_IP."
}

if (-not [string]::IsNullOrWhiteSpace($PairPort) -and -not [string]::IsNullOrWhiteSpace($PairCode)) {
    Write-Host "Dang ghep noi ADB Wireless Debugging voi ${PhoneIp}:${PairPort}..." -ForegroundColor Cyan
    & $adb pair "${PhoneIp}:${PairPort}" $PairCode | Out-Host
    if ($LASTEXITCODE -ne 0) {
        throw "Ghep noi that bai. Kiem tra lai ma ghep noi va cong Pair."
    }
}

$target = "${PhoneIp}:${AdbPort}"
Assert-WifiDeviceConnected -AdbExe $adb -Target $target -AutoConnect

Write-Host "`n=== Thong tin thiet bi ===" -ForegroundColor Yellow
$model = (& $adb -s $target shell getprop ro.product.model).Trim()
$ver = (& $adb -s $target shell getprop ro.build.version.release).Trim()
$sdk = (& $adb -s $target shell getprop ro.build.version.sdk).Trim()
Write-Host "Target : $target"
Write-Host "Model  : $model"
Write-Host "Android: $ver (API $sdk)"
