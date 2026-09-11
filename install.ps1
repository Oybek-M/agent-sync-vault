<#
.SYNOPSIS
    Agent-Sync vositasini tizimga (PowerShell, CMD, Git Bash) o'rnatish.
    Ushbu skriptni ishga tushirgandan so'ng, istalgan papkadan va istalgan terminaldan (CMD yoki PowerShell)
    'agent-sync push' yoki 'agent-sync pull' buyruqlarini to'g'ridan-to'g'ri ishlatish mumkin bo'ladi.
#>

$RepoPath   = $PSScriptRoot
$ScriptPath = Join-Path $RepoPath "agent-sync.ps1"
$CmdWrapper = Join-Path $RepoPath "agent-sync.cmd"

if (-not (Test-Path $ScriptPath)) {
    Write-Error "agent-sync.ps1 fayli topilmadi: $ScriptPath"
    exit 1
}

# 1. CMD uchun agent-sync.cmd wrapper faylini tekshirish va yaratish
$cmdContent = "@echo off`r`npowershell.exe -NoProfile -ExecutionPolicy Bypass -File ""%~dp0agent-sync.ps1"" %*"
Set-Content -Path $CmdWrapper -Value $cmdContent -Encoding ASCII
Write-Host "[OK] CMD uchun agent-sync.cmd yaratildi/yangilandi." -ForegroundColor Green

# 2. Tizim foydalanuvchisi PATH o'zgaruvchisiga qo'shish (CMD, Git Bash va barcha terminallar uchun)
$userPath = [Environment]::GetEnvironmentVariable("Path", "User")
if (-not $userPath) { $userPath = "" }

$paths = $userPath -split ';' | Where-Object { $_ -ne "" }
if ($paths -notcontains $RepoPath) {
    $newUserPath = ($paths + $RepoPath) -join ';'
    [Environment]::SetEnvironmentVariable("Path", $newUserPath, "User")
    $env:Path = "$env:Path;$RepoPath"
    Write-Host "[OK] agent-sync papkasi User PATH o'zgaruvchisiga muvaffaqiyatli qo'shildi (CMD uchun)!" -ForegroundColor Green
} else {
    Write-Host "[OK] agent-sync papkasi allaqachon PATH ro'yxatida mavjud." -ForegroundColor Gray
}

# 3. PowerShell profili ($PROFILE) ni sozlash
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
    $pattern = '(?s)# >>> AGENT-SYNC AUTOMATION >>>.*?# <<< AGENT-SYNC AUTOMATION <<<'
    $newContent = [regex]::Replace($profileContent, $pattern, $functionDef.Trim())
    Set-Content -Path $ProfilePath -Value $newContent -Encoding utf8
    Write-Host "[OK] PowerShell profilida agent-sync funksiyasi yangilandi!" -ForegroundColor Green
} else {
    Add-Content -Path $ProfilePath -Value "`n$functionDef" -Encoding utf8
    Write-Host "[OK] PowerShell profiliga agent-sync funksiyasi qo'shildi!" -ForegroundColor Green
}

Write-Host "`n-----------------------------------------------------------" -ForegroundColor Cyan
Write-Host "Tabriklaymiz! agent-sync endi ham PowerShell'da, ham CMD'da ishlaydi." -ForegroundColor Green
Write-Host "Yangi ochilgan har qanday CMD yoki PowerShell oynasida shunchaki:" -ForegroundColor Gray
Write-Host "   agent-sync status" -ForegroundColor Yellow
Write-Host "   agent-sync push" -ForegroundColor Yellow
Write-Host "   agent-sync pull" -ForegroundColor Yellow
Write-Host "deb yozishingiz mumkin!" -ForegroundColor Gray
Write-Host "-----------------------------------------------------------`n" -ForegroundColor Cyan
