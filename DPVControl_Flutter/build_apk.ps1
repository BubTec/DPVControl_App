# Flutter APK Build Script
Write-Host "Starting Flutter APK build..." -ForegroundColor Cyan

# Change to Flutter project directory
Set-Location $PSScriptRoot

# Get dependencies
Write-Host "`nInstalling dependencies..." -ForegroundColor Yellow
flutter pub get

if ($LASTEXITCODE -ne 0) {
    Write-Host "Failed to install dependencies!" -ForegroundColor Red
    exit 1
}

# Build APK
Write-Host "`nBuilding APK (release mode)..." -ForegroundColor Yellow
flutter build apk --release

if ($LASTEXITCODE -eq 0) {
    $apkPath = "build\app\outputs\flutter-apk\app-release.apk"
    if (Test-Path $apkPath) {
        $apkSize = (Get-Item $apkPath).Length / 1MB
        Write-Host "`n✓ Build successful!" -ForegroundColor Green
        Write-Host "APK location: $((Resolve-Path $apkPath).Path)" -ForegroundColor Green
        Write-Host "APK size: $([math]::Round($apkSize, 2)) MB" -ForegroundColor Green
    } else {
        Write-Host "`n⚠ Build completed but APK not found at expected location" -ForegroundColor Yellow
    }
} else {
    Write-Host "`n✗ Build failed with exit code: $LASTEXITCODE" -ForegroundColor Red
    exit 1
}
