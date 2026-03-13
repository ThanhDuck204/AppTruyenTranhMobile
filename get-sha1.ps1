# Script lấy SHA-1 cho Google Sign-In
Write-Host "==================================" -ForegroundColor Cyan
Write-Host "  Lấy SHA-1 Fingerprint" -ForegroundColor Cyan
Write-Host "==================================" -ForegroundColor Cyan
Write-Host ""

# Kiểm tra folder android
if (-Not (Test-Path "android")) {
    Write-Host "❌ Lỗi: Không tìm thấy folder 'android'" -ForegroundColor Red
    Write-Host "   Hãy chạy script này từ folder gốc của project Flutter" -ForegroundColor Yellow
    exit 1
}

Write-Host "📁 Tìm thấy folder android" -ForegroundColor Green
Write-Host "🔄 Đang lấy SHA-1..." -ForegroundColor Yellow
Write-Host ""

# Chạy gradlew signingReport
cd android
$output = .\gradlew signingReport 2>&1 | Out-String

# Tìm SHA-1 từ output
$sha1Pattern = "SHA1: ([A-F0-9:]+)"
$matches = [regex]::Matches($output, $sha1Pattern)

if ($matches.Count -eq 0) {
    Write-Host "❌ Không tìm thấy SHA-1" -ForegroundColor Red
    Write-Host "   Output:" -ForegroundColor Yellow
    Write-Host $output
    cd ..
    exit 1
}

Write-Host "✅ Tìm thấy SHA-1!" -ForegroundColor Green
Write-Host ""
Write-Host "==================================" -ForegroundColor Cyan
Write-Host "  PACKAGE NAME" -ForegroundColor Cyan
Write-Host "==================================" -ForegroundColor Cyan
Write-Host "com.example.demo" -ForegroundColor Yellow
Write-Host ""

Write-Host "==================================" -ForegroundColor Cyan
Write-Host "  SHA-1 FINGERPRINT" -ForegroundColor Cyan
Write-Host "==================================" -ForegroundColor Cyan

foreach ($match in $matches) {
    $sha1 = $match.Groups[1].Value
    Write-Host $sha1 -ForegroundColor Yellow
}

Write-Host ""
Write-Host "==================================" -ForegroundColor Cyan
Write-Host "  HƯỚNG DẪN" -ForegroundColor Cyan
Write-Host "==================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "1. Vào: https://console.cloud.google.com/" -ForegroundColor White
Write-Host "2. Chọn project: helical-casing-476409-p6" -ForegroundColor White
Write-Host "3. Menu → APIs & Services → Credentials" -ForegroundColor White
Write-Host "4. XÓA OAuth Client ID cũ (nếu có)" -ForegroundColor White
Write-Host "5. + CREATE CREDENTIALS → OAuth client ID" -ForegroundColor White
Write-Host "6. Application type: Android" -ForegroundColor White
Write-Host "7. Package name: com.example.demo" -ForegroundColor White
Write-Host "8. SHA-1: [COPY từ trên]" -ForegroundColor White
Write-Host "9. Click CREATE" -ForegroundColor White
Write-Host "10. Đợi 10-15 phút" -ForegroundColor White
Write-Host ""

cd ..
Write-Host "✅ Hoàn tất!" -ForegroundColor Green

