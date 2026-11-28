# Secret scanning script for MediRem (PowerShell / Windows / CI)
param (
    [switch]$StagedOnly
)

$ErrorActionPreference = "Stop"

$SecretPatterns = @(
    @{ Name = 'Google API Key'; Pattern = 'AIza[0-9A-Za-z\-_]{20,}' },
    @{ Name = 'Generic Private Key'; Pattern = '-----BEGIN [A-Z ]*PRIVATE KEY-----' },
    @{ Name = 'AWS Access Key ID'; Pattern = '(A3T[A-Z0-9]|AKIA|AGPA|AIDA|AROA|AIPA|ANPA|ANVA|ASIA)[A-Z0-9]{16}' },
    @{ Name = 'GitHub Token'; Pattern = '(ghp|gho|ghu|ghs|ghr)_[A-Za-z0-9_]{36}' },
    @{ Name = 'Generic Secret Pattern'; Pattern = '(?i)(api_key|apikey|secret_key|app_secret|auth_token)\s*[:=]\s*[''"][A-Za-z0-9_\-]{8,}[''"]' }
)

$BlockedFilesPattern = '\.(key|keystore|jks|p12|pem|der)$|google-services\.json|GoogleService-Info\.plist|^\.env(\..+)?$'

Write-Host "Scanning for secrets and sensitive files..." -ForegroundColor Cyan

$FoundViolation = $false

if ($StagedOnly) {
    $Files = git diff --cached --name-only
} else {
    $Files = git ls-files
}

foreach ($File in $Files) {
    if ([string]::IsNullOrWhiteSpace($File)) { continue }
    
    if ($File -match $BlockedFilesPattern -and $File -notmatch '^\.env\.example$') {
        Write-Host "BLOCKED FILE: $File matches forbidden sensitive file pattern!" -ForegroundColor Red
        $FoundViolation = $true
    }
    
    if (Test-Path $File -PathType Leaf) {
        if ($File -match '\.(png|jpg|jpeg|gif|ico|ttf|otf|jar|so|symbols)$' -or $File -match '^\.env\.example$' -or $File -match '^tool/check_secrets\.ps1$') {
            continue
        }
        
        $Content = Get-Content -Path $File -Raw -ErrorAction SilentlyContinue
        if ($null -ne $Content) {
            foreach ($Rule in $SecretPatterns) {
                if ($Content -match $Rule.Pattern) {
                    Write-Host "SECRET DETECTED: Found $($Rule.Name) in file: $File" -ForegroundColor Red
                    $FoundViolation = $true
                }
            }
        }
    }
}

if ($FoundViolation) {
    Write-Host "`nSecret scan FAILED! Remove sensitive credentials before committing." -ForegroundColor Red
    exit 1
} else {
    Write-Host "Secret scan PASSED. No secrets or forbidden files detected." -ForegroundColor Green
    exit 0
}
