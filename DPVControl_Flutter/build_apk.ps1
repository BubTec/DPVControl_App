# Flutter APK Build Script
Write-Host "Starting Flutter APK build..." -ForegroundColor Cyan

# Change to Flutter project directory
Set-Location $PSScriptRoot

# Get dependencies
Write-Host "`n[1/4] Installing dependencies..." -ForegroundColor Yellow
flutter pub get
if ($LASTEXITCODE -ne 0) {
    Write-Host "Failed to install dependencies!" -ForegroundColor Red
    exit 1
}

# Generate code
Write-Host "`n[2/4] Generating code files..." -ForegroundColor Yellow
dart run build_runner build --delete-conflicting-outputs 2>&1 | Out-Null
if ($LASTEXITCODE -ne 0) {
    Write-Host "Warning: Code generation may have failed, continuing anyway..." -ForegroundColor Yellow
}

# Analyze
Write-Host "`n[3/4] Analyzing code..." -ForegroundColor Yellow
flutter analyze 2>&1 | Tee-Object -Variable analyzeOutput
if ($LASTEXITCODE -ne 0) {
    Write-Host "Warning: Analysis found issues, but continuing build..." -ForegroundColor Yellow
}

# Build APK
Write-Host "`n[4/4] Building APK (release mode)..." -ForegroundColor Yellow
$buildOutput = flutter build apk --release 2>&1 | Tee-Object -Variable buildOutputFull

$buildExitCode = $LASTEXITCODE

if ($buildExitCode -eq 0) {
    $apkPath = "build\app\outputs\flutter-apk\app-release.apk"
    if (Test-Path $apkPath) {
        $apkSize = (Get-Item $apkPath).Length / 1MB
        Write-Host "`n✓ Build successful!" -ForegroundColor Green
        Write-Host "APK location: $((Resolve-Path $apkPath).Path)" -ForegroundColor Green
        Write-Host "APK size: $([math]::Round($apkSize, 2)) MB" -ForegroundColor Green
        exit 0
    } else {
        Write-Host "`n⚠ Build completed but APK not found at expected location" -ForegroundColor Yellow
        Write-Host "Build output:" -ForegroundColor Yellow
        Write-Host $buildOutputFull -ForegroundColor Red
        exit 1
    }
} else {
    Write-Host "`n✗ Build failed with exit code: $buildExitCode" -ForegroundColor Red
    Write-Host "`nBuild output:" -ForegroundColor Yellow
    Write-Host $buildOutputFull -ForegroundColor Red
    exit 1
}
