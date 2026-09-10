<#
.SYNOPSIS
    Agent-Sync vositasini tizim PowerShell profiliga o'rnatish.
    Ushbu skriptni ishga tushirgandan so'ng, istalgan papkadan turib
    'agent-sync push' yoki 'agent-sync pull' buyruqlarini ishlatish mumkin bo'ladi.
#>

$ScriptPath = Join-Path $PSScriptRoot "agent-sync.ps1"

if (-not (Test-Path $ScriptPath)) {
    Write-Error "agent-sync.ps1 fayli topilmadi: $ScriptPath"
    exit 1
}

$ProfilePath = $PROFILE
$ProfileDir  = Split-Path $ProfilePath -Parent

if (-not (Test-Path $ProfileDir)) {
    New-Item -ItemType Directory -Path $ProfileDir -Force | Out-Null
}

if (-not (Test-Path $ProfilePath)) {
    New-Item -ItemType File -Path $ProfilePath -Force | Out-Null
}

$profileContent = Get-Content $ProfilePath -Raw -ErrorAction SilentlyContinue
if (-not $profileContent) { $profileContent = "" }

$functionDef = @"

# >>> AGENT-SYNC AUTOMATION >>>
function agent-sync {
    & "$ScriptPath" @args
}
# <<< AGENT-SYNC AUTOMATION <<<
"@

if ($profileContent -match "# >>> AGENT-SYNC AUTOMATION >>>") {
    # Yangilash
    $pattern = '(?s)# >>> AGENT-SYNC AUTOMATION >>>.*?# <<< AGENT-SYNC AUTOMATION <<<'
    $newContent = [regex]::Replace($profileContent, $pattern, $functionDef.Trim())
    Set-Content -Path $ProfilePath -Value $newContent -Encoding utf8
    Write-Host "[OK] agent-sync PowerShell profilida muvaffaqiyatli yangilandi!" -ForegroundColor Green
} else {
    # Qo'shish
    Add-Content -Path $ProfilePath -Value "`n$functionDef" -Encoding utf8
    Write-Host "[OK] agent-sync PowerShell profiliga muvaffaqiyatli qo'shildi!" -ForegroundColor Green
}

Write-Host "`nProfil manzili: $ProfilePath" -ForegroundColor Gray
Write-Host "Endi PowerShell terminalingizda istalgan joydan 'agent-sync' deb chaqirishingiz mumkin." -ForegroundColor Cyan
Write-Host "O'zgarish darhol kuchga kirishi uchun yangi PowerShell oynasini oching yoki quyidagini yozing:" -ForegroundColor Gray
Write-Host "  . `$PROFILE`n" -ForegroundColor Yellow
