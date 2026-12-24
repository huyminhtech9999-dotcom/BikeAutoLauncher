param(
    [string]$PhoneIp = $env:PHONE_IP,
    [string]$AdbPort = $env:ADB_PORT,
    [switch]$Build,
    [switch]$SkipPermissionGrant,
    [switch]$Launch
)

. (Join-Path $PSScriptRoot "adb-config.ps1")
$paths = Get-ProjectPaths
$adb = Resolve-AdbExe

if ($Build) {
    $jdkDir = Join-Path $env:LOCALAPPDATA "Android\jdk-17"
    $sdkDir = Join-Path $env:LOCALAPPDATA "Android\Sdk"
    if (-not $env:JAVA_HOME -and (Test-Path "$jdkDir\bin\java.exe")) { $env:JAVA_HOME = $jdkDir }
    if (-not $env:ANDROID_HOME -and (Test-Path $sdkDir)) { $env:ANDROID_HOME = $sdkDir }

    Write-Host "=== Build assembleDebug ===" -ForegroundColor Cyan
    Push-Location $paths.Src
    try {
        & .\gradlew.bat assembleDebug
        if ($LASTEXITCODE -ne 0) { throw "Build Gradle that bai!" }
    } finally {
        Pop-Location
    }

    $builtApk = Join-Path $paths.Src "app\build\outputs\apk\debug\app-debug.apk"
    if (-not (Test-Path $builtApk)) { throw "Khong tim thay APK sau build: $builtApk" }
    New-Item -ItemType Directory -Force -Path $paths.ApkDir | Out-Null
    Copy-Item -Path $builtApk -Destination $paths.ApkFile -Force
    Write-Host "[OK] Da copy APK sang $($paths.ApkFile)" -ForegroundColor Green
}

if (-not (Test-Path $paths.ApkFile)) {
    throw "Khong tim thay $($paths.ApkFile). Hay chay voi tham so -Build truoc."
}

$target = Get-WifiTarget -PhoneIp $PhoneIp -AdbPort $AdbPort
Assert-WifiDeviceConnected -AdbExe $adb -Target $target -AutoConnect

Write-Host "=== Cai dat qua ADB Wi-Fi -> $target ===" -ForegroundColor Cyan
& $adb -s $target install -r -d $paths.ApkFile
if ($LASTEXITCODE -ne 0) {
    throw "Cai dat that bai tren $target."
}
Write-Host "[OK] Cai dat thanh cong BikeAutoLauncher len $target" -ForegroundColor Green

if (-not $SkipPermissionGrant) {
    Write-Host "Tu dong cap quyen WRITE_SECURE_SETTINGS & WRITE_SETTINGS..." -ForegroundColor Cyan
    & $adb -s $target shell pm grant com.bikeautolauncher android.permission.WRITE_SECURE_SETTINGS
    & $adb -s $target shell appops set com.bikeautolauncher WRITE_SETTINGS allow
    & $adb -s $target shell pm grant com.bikeautolauncher android.permission.ACCESS_FINE_LOCATION
    & $adb -s $target shell pm grant com.bikeautolauncher android.permission.ACCESS_COARSE_LOCATION
}

if ($Launch) {
    Write-Host "Mo BikeAutoLauncher..." -ForegroundColor Cyan
    & $adb -s $target shell am start -n com.bikeautolauncher/.MainActivity
}
