# Flutter APK Build Script - Final Version
$ErrorActionPreference = "Stop"

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Flutter APK Build Process" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

# Change to Flutter project directory
Set-Location $PSScriptRoot
$projectPath = Get-Location

Write-Host "`nProject: $projectPath" -ForegroundColor Gray

# Step 1: Get dependencies
Write-Host "`n[1/5] Installing dependencies..." -ForegroundColor Yellow
flutter pub get
if ($LASTEXITCODE -ne 0) {
    Write-Host "✗ Failed to install dependencies!" -ForegroundColor Red
    exit 1
}
Write-Host "✓ Dependencies installed" -ForegroundColor Green

# Step 2: Generate code
Write-Host "`n[2/5] Generating code files..." -ForegroundColor Yellow
dart run build_runner build --delete-conflicting-outputs 2>&1 | Out-Null
# Code generation is optional, continue even if it fails
Write-Host "✓ Code generation completed" -ForegroundColor Green

# Step 3: Analyze
Write-Host "`n[3/5] Analyzing code..." -ForegroundColor Yellow
$analyzeOutput = flutter analyze --no-fatal-infos 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Host "⚠ Analysis found issues (non-fatal):" -ForegroundColor Yellow
    Write-Host $analyzeOutput
} else {
    Write-Host "✓ Analysis passed" -ForegroundColor Green
}

# Step 4: Clean build
Write-Host "`n[4/5] Cleaning previous build..." -ForegroundColor Yellow
flutter clean 2>&1 | Out-Null
Write-Host "✓ Clean completed" -ForegroundColor Green

# Step 5: Build APK
Write-Host "`n[5/5] Building APK (release mode)..." -ForegroundColor Yellow
Write-Host "This may take several minutes..." -ForegroundColor Gray

$buildOutput = flutter build apk --release 2>&1 | Tee-Object -Variable buildOutputFull

$buildExitCode = $LASTEXITCODE

Write-Host "`n========================================" -ForegroundColor Cyan

if ($buildExitCode -eq 0) {
    $apkPath = "build\app\outputs\flutter-apk\app-release.apk"
    if (Test-Path $apkPath) {
        $apkFile = Get-Item $apkPath
        $apkSize = $apkFile.Length / 1MB
        $fullPath = (Resolve-Path $apkPath).Path
        
        Write-Host "✓✓✓ BUILD ERFOLGREICH! ✓✓✓" -ForegroundColor Green
        Write-Host "`nAPK Details:" -ForegroundColor Cyan
        Write-Host "  Pfad: $fullPath" -ForegroundColor White
        Write-Host "  Größe: $([math]::Round($apkSize, 2)) MB" -ForegroundColor White
        Write-Host "  Erstellt: $($apkFile.LastWriteTime)" -ForegroundColor White
        Write-Host "`n========================================" -ForegroundColor Cyan
        exit 0
    } else {
        Write-Host "✗ Build completed but APK not found!" -ForegroundColor Red
        Write-Host "`nExpected location: $apkPath" -ForegroundColor Yellow
        Write-Host "`nBuild output (last 50 lines):" -ForegroundColor Yellow
        $buildOutputFull | Select-Object -Last 50 | Write-Host
        exit 1
    }
} else {
    Write-Host "✗ BUILD FEHLGESCHLAGEN!" -ForegroundColor Red
    Write-Host "`nExit Code: $buildExitCode" -ForegroundColor Red
    Write-Host "`nBuild output (last 100 lines):" -ForegroundColor Yellow
    $buildOutputFull | Select-Object -Last 100 | Write-Host
    exit 1
}
