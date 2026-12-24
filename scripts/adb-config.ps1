# Shared ADB Wi-Fi helper for BikeAutoLauncher scripts
$ErrorActionPreference = "Stop"

function Resolve-AdbExe {
    $cmd = Get-Command adb -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }

    $sdkAdb = Join-Path $env:LOCALAPPDATA "Android\Sdk\platform-tools\adb.exe"
    if (Test-Path $sdkAdb) { return $sdkAdb }

    $wingetRoot = Join-Path $env:LOCALAPPDATA "Microsoft\WinGet\Packages"
    if (Test-Path $wingetRoot) {
        $found = Get-ChildItem -Path $wingetRoot -Recurse -Filter "adb.exe" -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($found) { return $found.FullName }
    }
    throw "Khong tim thay adb.exe. Hay cai Android Platform-Tools hoac them vao PATH."
}

function Get-LastSessionFile {
    return (Join-Path $PSScriptRoot ".last-adb-target")
}

function Get-WifiTarget {
    param(
        [string]$PhoneIp = $env:PHONE_IP,
        [string]$AdbPort = $env:ADB_PORT
    )

    $adb = Resolve-AdbExe

    # If PHONE_IP not passed, check last saved target or currently connected single Wi-Fi device
    if ([string]::IsNullOrWhiteSpace($PhoneIp)) {
        $lines = & $adb devices | Where-Object { $_ -match '^\d{1,3}(\.\d{1,3}){3}:\d+\s+device$' }
        if ($lines.Count -eq 1) {
            return ($lines[0] -split '\s+')[0]
        }
        $sessionFile = Get-LastSessionFile
        if (Test-Path $sessionFile) {
            $saved = (Get-Content $sessionFile -Raw).Trim()
            if ($saved -match '^\d{1,3}(\.\d{1,3}){3}:\d+$') {
                return $saved
            }
        }
        throw "Chua co PHONE_IP. Dat bien moi truong `$env:PHONE_IP = '<IP>' (va `$env:ADB_PORT = '<PORT>', mac dinh 5555) hoac truyen tham so -PhoneIp."
    }

    if ([string]::IsNullOrWhiteSpace($AdbPort)) {
        $AdbPort = "5555"
    }
    return "${PhoneIp}:${AdbPort}"
}

function Save-LastWifiTarget {
    param([Parameter(Mandatory)][string]$Target)
    Set-Content -Path (Get-LastSessionFile) -Value $Target -Encoding ASCII -NoNewline
}

function Get-AdbDeviceState {
    param(
        [Parameter(Mandatory)][string]$AdbExe,
        [Parameter(Mandatory)][string]$Target
    )
    $lines = & $AdbExe devices
    foreach ($line in $lines) {
        if ($line -match "^$([regex]::Escape($Target))\s+(\S+)") {
            return $Matches[1]
        }
    }
    return $null
}

function Assert-WifiDeviceConnected {
    param(
        [Parameter(Mandatory)][string]$AdbExe,
        [Parameter(Mandatory)][string]$Target,
        [switch]$AutoConnect
    )
    $state = Get-AdbDeviceState -AdbExe $AdbExe -Target $Target
    if ($state -ne "device" -and $AutoConnect) {
        Write-Host "Dang ket noi ADB Wi-Fi toi $Target..." -ForegroundColor Cyan
        & $AdbExe connect $Target | Out-Host
        Start-Sleep -Seconds 1
        $state = Get-AdbDeviceState -AdbExe $AdbExe -Target $Target
    }

    if ($state -ne "device") {
        $all = (& $AdbExe devices) -join "`n"
        throw "Target '$Target' khong o trang thai 'device' (hien tai: '$state').`nDanh sach adb devices:`n$all"
    }

    Save-LastWifiTarget -Target $Target
    Write-Host "[OK] Target ADB Wi-Fi san sang: $Target (device)" -ForegroundColor Green
}

function Get-ProjectPaths {
    $root = Split-Path -Parent $PSScriptRoot
    return [PSCustomObject]@{
        Root    = $root
        Src     = Join-Path $root "src"
        ApkDir  = Join-Path $root "apk"
        ApkFile = Join-Path $root "apk\app-debug.apk"
        Docs    = Join-Path $root "docs"
        Scripts = $PSScriptRoot
    }
}
