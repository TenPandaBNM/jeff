<#
.SYNOPSIS
  Generates a Windows Authenticode certificate and Android release keystore.
.NOTES
  Output is written to ./signing-export/ (ignored by .gitignore).
#>
param(
    [string]$PublisherName = "TenPandaBNM",
    [string]$KeyAlias = "thora-release",
    [string]$OutDir = ".\signing-export"
)

$ErrorActionPreference = "Stop"
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
$OutFull = (Resolve-Path $OutDir).Path

Write-Host "`n=== 1. Windows Code-Signing Certificate (Self-Signed) ===" -ForegroundColor Cyan
$winPassPlain = Read-Host "Enter export password for Windows .pfx certificate"
if ([string]::IsNullOrWhiteSpace($winPassPlain)) {
    throw "Windows certificate password cannot be empty."
}
$winPass = ConvertTo-SecureString -String $winPassPlain -Force -AsPlainText

$cert = New-SelfSignedCertificate `
    -Type CodeSigningCert `
    -Subject "CN=$PublisherName" `
    -CertStoreLocation "Cert:\CurrentUser\My" `
    -NotAfter (Get-Date).AddYears(5)

$pfxPath = Join-Path $OutFull "windows-cert.pfx"
$cerPath = Join-Path $OutFull "windows-cert.cer"
$pfxB64Path = Join-Path $OutFull "WINDOWS_CERTIFICATE.b64.txt"

Export-PfxCertificate -Cert $cert -FilePath $pfxPath -Password $winPass | Out-Null
Export-Certificate -Cert $cert -FilePath $cerPath | Out-Null
[Convert]::ToBase64String([IO.File]::ReadAllBytes($pfxPath)) |
    Set-Content -NoNewline -Path $pfxB64Path

Write-Host "Created Windows PFX: $pfxPath"
Write-Host "Thumbprint: $($cert.Thumbprint)"
Write-Host "Public cert: $cerPath"
Write-Host "GitHub Secret value: $pfxB64Path -> WINDOWS_CERTIFICATE"

Write-Host "`n=== 2. Android Release Keystore (.jks) ===" -ForegroundColor Cyan
$keytool = Get-Command keytool -ErrorAction SilentlyContinue
if (-not $keytool) {
    Write-Warning "JDK 'keytool' was not found on PATH. Install JDK 17 and re-run."
} else {
    $storePass = Read-Host "Enter password for Android keystore"
    if ($storePass.Length -lt 6) {
        throw "Android keystore password must be at least 6 characters."
    }

    $jksPath = Join-Path $OutFull "android-release.jks"
    $jksB64Path = Join-Path $OutFull "ANDROID_KEYSTORE_BASE64.b64.txt"
    if (Test-Path $jksPath) {
        Remove-Item -Force $jksPath
    }

    & keytool -genkeypair -v `
        -keystore $jksPath `
        -storetype PKCS12 `
        -keyalg RSA `
        -keysize 2048 `
        -validity 10000 `
        -alias $KeyAlias `
        -storepass $storePass `
        -keypass $storePass `
        -dname "CN=$PublisherName, OU=Release, O=$PublisherName, L=Blackpool, C=GB"

    [Convert]::ToBase64String([IO.File]::ReadAllBytes($jksPath)) |
        Set-Content -NoNewline -Path $jksB64Path

    Write-Host "Created Android keystore: $jksPath"
    Write-Host "Key Alias: $KeyAlias -> ANDROID_KEY_ALIAS"
    Write-Host "GitHub Secret value: $jksB64Path -> ANDROID_KEYSTORE_BASE64"
}

Write-Host "`nDone! Keep $OutFull backed up securely offline." -ForegroundColor Green
