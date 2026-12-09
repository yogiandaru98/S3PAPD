# Jalankan backend + emulator Android + APK S3PAPD di PC ini.
# Jalankan dari PowerShell: .\scripts\run-android-pc.ps1
$ErrorActionPreference = 'Stop'

$repo = Split-Path -Parent $PSScriptRoot
$env:JAVA_HOME = 'D:\jdk17'
$env:ANDROID_HOME = 'D:\android-sdk'
$env:ANDROID_SDK_ROOT = $env:ANDROID_HOME
$env:ANDROID_AVD_HOME = 'D:\AndroidDev\.android\avd'
$env:PATH = "D:\jdk17\bin;D:\flutter-sdk\flutter\bin;D:\android-sdk\platform-tools;D:\android-sdk\emulator;$env:PATH"

$adb = Join-Path $env:ANDROID_HOME 'platform-tools\adb.exe'
$emulator = Join-Path $env:ANDROID_HOME 'emulator\emulator.exe'
$avd = 'S3PAPD_API34'
$apk = Join-Path $repo 'release\app-release.apk'

if (-not (Test-Path $apk)) {
    throw "APK belum ada: $apk. Jalankan flutter build apk --release di folder mobile."
}

# Backend hanya start jika port 8000 belum dipakai.
$port8000 = Get-NetTCPConnection -LocalPort 8000 -State Listen -ErrorAction SilentlyContinue
if (-not $port8000) {
    Write-Host 'Menjalankan Laravel di 0.0.0.0:8000...'
    Start-Process -FilePath 'D:\laragon\bin\php\php-8.3.25-Win32-vs16-x64\php.exe' `
        -ArgumentList 'artisan', 'serve', '--host=0.0.0.0', '--port=8000' `
        -WorkingDirectory (Join-Path $repo 'backend') -WindowStyle Minimized
    Start-Sleep -Seconds 3
} else {
    Write-Host 'Port 8000 sudah dipakai; backend dianggap sudah berjalan.'
}

& $adb start-server | Out-Null
$running = (& $adb devices) -match 'emulator-\d+\s+device'

if (-not $running) {
    Write-Host "Menjalankan emulator $avd..."
    Start-Process -FilePath $emulator -ArgumentList @(
        '-avd', $avd,
        '-no-snapshot',
        '-gpu', 'swiftshader_indirect',
        '-no-audio',
        '-no-boot-anim'
    )
}

Write-Host 'Menunggu emulator siap...'
& $adb wait-for-device
do {
    Start-Sleep -Seconds 2
    $boot = (& $adb shell getprop sys.boot_completed 2>$null).Trim()
} while ($boot -ne '1')

Write-Host 'Memasang APK...'
& $adb install -r $apk
& $adb shell am start -n id.go.lampungutara.s3papd/.MainActivity | Out-Null

Write-Host ''
Write-Host 'Siap. Login di emulator:'
Write-Host '  admin / Admin#2026'
Write-Host '  operator.dinas / Operator#2026'
Write-Host 'Base URL default: http://10.0.2.2:8000/api (emulator -> host)'
Write-Host "APK: $apk"