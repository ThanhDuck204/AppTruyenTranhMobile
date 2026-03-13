# Script kiểm tra SHA-1 của APK release
# Chạy: powershell -ExecutionPolicy Bypass -File .\verify-apk-sha1.ps1

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  KIỂM TRA SHA-1 CỦA APK RELEASE" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# 1. Kiểm tra APK file
$apkPath = "build\app\outputs\flutter-apk\app-release.apk"
if (-Not (Test-Path $apkPath)) {
    Write-Host "❌ Không tìm thấy APK tại: $apkPath" -ForegroundColor Red
    Write-Host "   Hãy build APK trước: flutter build apk --release" -ForegroundColor Yellow
    exit 1
}

Write-Host "✅ Tìm thấy APK: $apkPath" -ForegroundColor Green
Write-Host ""

# 2. Tìm apksigner
$androidHome = $env:ANDROID_HOME
if (-Not $androidHome) {
    $androidHome = "$env:LOCALAPPDATA\Android\Sdk"
}

$buildToolsPath = Get-ChildItem "$androidHome\build-tools" -Directory | Sort-Object Name -Descending | Select-Object -First 1
if (-Not $buildToolsPath) {
    Write-Host "❌ Không tìm thấy Android build-tools" -ForegroundColor Red
    Write-Host "   Cài đặt Android SDK build-tools" -ForegroundColor Yellow
    exit 1
}

$apksigner = Join-Path $buildToolsPath.FullName "apksigner.bat"
if (-Not (Test-Path $apksigner)) {
    Write-Host "❌ Không tìm thấy apksigner tại: $apksigner" -ForegroundColor Red
    exit 1
}

Write-Host "✅ Sử dụng apksigner: $apksigner" -ForegroundColor Green
Write-Host ""

# 3. Verify APK
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  THÔNG TIN APK" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$output = & $apksigner verify --print-certs $apkPath 2>&1 | Out-String

# Lấy SHA-1 và SHA-256
if ($output -match "SHA-1 digest:\s*([a-fA-F0-9:]+)") {
    $sha1 = $matches[1]
    Write-Host "SHA-1:   " -NoNewline -ForegroundColor Yellow
    Write-Host $sha1 -ForegroundColor White
}

if ($output -match "SHA-256 digest:\s*([a-fA-F0-9:]+)") {
    $sha256 = $matches[1]
    Write-Host "SHA-256: " -NoNewline -ForegroundColor Yellow
    Write-Host $sha256 -ForegroundColor White
}

Write-Host ""

# 4. So sánh với debug keystore
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  SO SÁNH VỚI DEBUG KEYSTORE" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$debugKeystore = "$env:USERPROFILE\.android\debug.keystore"
if (Test-Path $debugKeystore) {
    $keystoreInfo = keytool -list -v -keystore $debugKeystore -alias androiddebugkey -storepass android -keypass android 2>&1 | Out-String
    
    if ($keystoreInfo -match "SHA1:\s*([a-fA-F0-9:]+)") {
        $debugSha1 = $matches[1]
        Write-Host "Debug Keystore SHA-1: " -NoNewline -ForegroundColor Yellow
        Write-Host $debugSha1 -ForegroundColor White
        
        if ($sha1 -eq $debugSha1) {
            Write-Host "✅ KHỚP! APK đã ký với debug keystore" -ForegroundColor Green
        } else {
            Write-Host "❌ KHÔNG KHỚP! APK dùng keystore khác" -ForegroundColor Red
        }
    }
} else {
    Write-Host "⚠️  Không tìm thấy debug.keystore" -ForegroundColor Yellow
}

Write-Host ""

# 5. Hướng dẫn
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  CẤU HÌNH GOOGLE CLOUD CONSOLE" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "1. Truy cập: https://console.cloud.google.com/apis/credentials" -ForegroundColor White
Write-Host "2. Tạo Android OAuth Client ID với:" -ForegroundColor White
Write-Host ""
Write-Host "   Package name:  " -NoNewline -ForegroundColor Yellow
Write-Host "com.example.demo" -ForegroundColor White
Write-Host "   SHA-1:         " -NoNewline -ForegroundColor Yellow
Write-Host $sha1 -ForegroundColor White
Write-Host ""
Write-Host "3. Đợi 15-20 phút để Google cập nhật" -ForegroundColor White
Write-Host "4. Xóa cache Google Play Services trên điện thoại" -ForegroundColor White
Write-Host "5. Cài đặt APK và test" -ForegroundColor White
Write-Host ""
Write-Host "✅ Hoàn tất!" -ForegroundColor Green

