$ErrorActionPreference = "Stop"

$jdk21 = (Get-ChildItem "C:\Program Files\Eclipse Adoptium" -Directory -ErrorAction SilentlyContinue |
    Where-Object { $_.Name -like "jdk-21*" } |
    Select-Object -First 1).FullName

if (-not $jdk21) {
    throw "No se encontró Eclipse Temurin JDK 21 en C:\Program Files\Eclipse Adoptium."
}

$env:JAVA_HOME = $jdk21
$env:ANDROID_HOME = "$env:LOCALAPPDATA\Android\Sdk"

Push-Location (Join-Path $PSScriptRoot "..\android")
try {
    & .\gradlew.bat assembleDebug
    if ($LASTEXITCODE -ne 0) {
        throw "Error al compilar el APK con Gradle."
    }
} finally {
    Pop-Location
}

$root = Resolve-Path (Join-Path $PSScriptRoot "..")
$apkSrc = Join-Path $root "android\app\build\outputs\apk\debug\app-debug.apk"
$releaseDir = Join-Path $root "release"
New-Item -ItemType Directory -Force -Path $releaseDir | Out-Null
$apkDst = Join-Path $releaseDir "SuperMates.apk"
Copy-Item $apkSrc $apkDst -Force

Write-Host "APK generado en: $apkDst"
