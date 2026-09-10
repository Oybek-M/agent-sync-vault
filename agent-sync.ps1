<#
.SYNOPSIS
    Agent-Sync: Antigravity (Gemini) va Claude Desktop/CLI agentlarining chat xotirasini
    kompyuterlar o'rtasida xavfsiz sinxronizatsiya qilish vositasi.

.DESCRIPTION
    Faqatgina kerakli chat tarixi, transkriptlar, loyiha xotiralari va sessiyalarni 
    yig'ib oladi. Maxfiy tokenlar (.credentials.json), og'ir virtual muhitlar (venv), 
    node_modules va vaqtinchalik fayllarni mutlaqo chetlab o'tadi.

.EXAMPLE
    agent-sync push "Laptopdagi bugungi ishlar"
    agent-sync pull
    agent-sync status
#>

param(
    [Parameter(Position=0)]
    [ValidateSet("push", "pull", "status", "help", "save", "load")]
    [string]$Action = "help",

    [Parameter(Position=1)]
    [string]$Message = "",

    [switch]$Force
)

$ErrorActionPreference = "Continue"

# Asosiy manzillar (dinamik, barcha kompyuterlarga mos keladi)
$RepoDir       = $PSScriptRoot
$DataDir       = Join-Path $RepoDir "data"
$GeminiDataDir = Join-Path $DataDir "antigravity"
$ClaudeDataDir = Join-Path $DataDir "claude"

$UserProfile   = $env:USERPROFILE
$GeminiSource  = Join-Path $UserProfile ".gemini\antigravity"
$ClaudeSource  = Join-Path $UserProfile ".claude"

# Robocopy helper funksiyasi
function Invoke-RoboCopySafe {
    param(
        [string]$Source,
        [string]$Destination,
        [string[]]$ExcludeDirs = @(),
        [string[]]$ExcludeFiles = @()
    )

    if (-not (Test-Path $Source)) { return }
    if (-not (Test-Path $Destination)) {
        New-Item -ItemType Directory -Path $Destination -Force | Out-Null
    }

    $params = @(
        $Source,
        $Destination,
        "/E",
        "/R:1",
        "/W:1",
        "/NFL",
        "/NDL",
        "/NJH",
        "/NJS",
        "/nc",
        "/ns",
        "/np"
    )

    # Doimiy chetlatiladigan kataloglar
    $alwaysExcludeDirs = @("node_modules", "scratch", "tasks", "bin", "crashes", "cache", "telemetry", "backups", "debug")
    $mergedDirs = ($ExcludeDirs + $alwaysExcludeDirs) | Select-Object -Unique

    if ($mergedDirs.Count -gt 0) {
        $params += "/XD"
        $params += $mergedDirs
    }

    # Doimiy chetlatiladigan fayllar
    $alwaysExcludeFiles = @(".credentials.json", ".claude.json", "installation_id", "*.dll", "*.exe", "*.pyd", "*.pyc", "*.log", "*.tmp")
    $mergedFiles = ($ExcludeFiles + $alwaysExcludeFiles) | Select-Object -Unique

    if ($mergedFiles.Count -gt 0) {
        $params += "/XF"
        $params += $mergedFiles
    }

    & robocopy.exe @params | Out-Null

    if ($LASTEXITCODE -ge 8) {
        Write-Warning "[OGOHLANTIRISH] Robocopy xatolik berdi (ExitCode: $LASTEXITCODE) - Manba: $Source"
    }
}

# 1. PUSH (Eksport va Gitga chiqarish)
function Invoke-Push {
    param([string]$CommitMsg)

    Write-Host "`n[*] [1/3] Agent ma'lumotlarini saralab olish boshlandi..." -ForegroundColor Cyan

    # Antigravity'dan saralab olish
    if (Test-Path $GeminiSource) {
        Write-Host "  -> Antigravity (Gemini) chatlari va transkriptlari olinmoqda..." -ForegroundColor Gray
        
        # Brain (transcripts va markdown artefaktlar)
        $brainSrc = Join-Path $GeminiSource "brain"
        $brainDst = Join-Path $GeminiDataDir "brain"
        Invoke-RoboCopySafe -Source $brainSrc -Destination $brainDst -ExcludeFiles @("*.sqlite", "*.sqlitedb")

        # Conversations (*.db)
        $convSrc = Join-Path $GeminiSource "conversations"
        $convDst = Join-Path $GeminiDataDir "conversations"
        Invoke-RoboCopySafe -Source $convSrc -Destination $convDst -ExcludeFiles @("*.lock")

        # Holat fayllari
        $stateFiles = @("antigravity_state.pbtxt", "agyhub_summaries_proto.pb", "user_settings.pb", "mcp_config.json")
        foreach ($f in $stateFiles) {
            $sf = Join-Path $GeminiSource $f
            if (Test-Path $sf) {
                Copy-Item -Path $sf -Destination (Join-Path $GeminiDataDir $f) -Force
            }
        }
    }

    # Claude'dan saralab olish
    if (Test-Path $ClaudeSource) {
        Write-Host "  -> Claude (Desktop/Code) loyihalari va sessiyalari olinmoqda..." -ForegroundColor Gray
        
        # Projects (Loyiha chatlari va xotirasi)
        $projSrc = Join-Path $ClaudeSource "projects"
        $projDst = Join-Path $ClaudeDataDir "projects"
        Invoke-RoboCopySafe -Source $projSrc -Destination $projDst

        # Sessions
        $sessSrc = Join-Path $ClaudeSource "sessions"
        $sessDst = Join-Path $ClaudeDataDir "sessions"
        Invoke-RoboCopySafe -Source $sessSrc -Destination $sessDst

        # Skills & Agents
        $skillSrc = Join-Path $ClaudeSource "skills"
        $skillDst = Join-Path $ClaudeDataDir "skills"
        Invoke-RoboCopySafe -Source $skillSrc -Destination $skillDst

        # Asosiy sozlama va tarix fayllari
        $claudeFiles = @("history.jsonl", "CLAUDE.md", "settings.json", "config.json", "policy-limits.json")
        foreach ($f in $claudeFiles) {
            $cf = Join-Path $ClaudeSource $f
            if (Test-Path $cf) {
                Copy-Item -Path $cf -Destination (Join-Path $ClaudeDataDir $f) -Force
            }
        }
    }

    Write-Host "[+] [2/3] Ma'lumotlar xavfsiz papkaga yig'ildi." -ForegroundColor Green

    # Git operatsiyalari
    Set-Location $RepoDir
    $status = git status --porcelain 2>$null
    if (-not $status) {
        Write-Host "[OK] Hech qanday yangi o'zgarish yo'q. Barcha chatlar allaqachon sinxronlangan!" -ForegroundColor Green
        return
    }

    Write-Host "[*] [3/3] GitHub repozitoriyasiga yuklanmoqda..." -ForegroundColor Cyan
    git add -A

    $defaultMsg = "Agent sync: " + (Get-Date -Format "yyyy-MM-dd HH:mm")
    $finalMsg = if ([string]::IsNullOrWhiteSpace($CommitMsg)) { $defaultMsg } else { $CommitMsg }

    git commit -m "$finalMsg" | Out-Null

    # Remote mavjudligini tekshirish
    $remotes = git remote 2>$null
    if ($remotes -contains "origin") {
        try {
            git push -u origin HEAD
            Write-Host "`n[MUVAFFAQIYATLI] Ma'lumotlar GitHub'ga yuklandi!" -ForegroundColor Green
            Write-Host "Oxirgi commit: $finalMsg" -ForegroundColor Yellow
        } catch {
            Write-Warning "[OGOHLANTIRISH] GitHub'ga push qilishda xatolik bo'ldi. Internet yoki SSH/HTTPS ulanishini tekshiring."
        }
    } else {
        Write-Host "`n[MAHALLIY] Repozitoriy lokal saqlandi (remote 'origin' hali ulanmagan)." -ForegroundColor Yellow
        Write-Host "Commit: $finalMsg" -ForegroundColor Gray
    }
}

# 2. PULL (GitHub'dan tortib olish va agentlarga tarqatish)
function Invoke-Pull {
    Write-Host "`n[*] [1/3] GitHub'dan oxirgi ma'lumotlar tekshirilmoqda..." -ForegroundColor Cyan

    Set-Location $RepoDir
    $remotes = git remote 2>$null
    if ($remotes -contains "origin") {
        try {
            git pull --rebase origin HEAD
        } catch {
            Write-Warning "[OGOHLANTIRISH] Pull qilishda xatolik bo'ldi. Mahalliy o'zgarishlar bilan konflikt bo'lishi mumkin."
            return
        }
    }

    # Ishlab turgan agent jarayonlarini tekshirish
    $runningAgents = Get-Process | Where-Object { $_.ProcessName -match '^(Antigravity|claude)$' }
    if ($runningAgents -and (-not $Force)) {
        Write-Host "`n[DIQQAT] Antigravity yoki Claude dasturlari hozir ishlab turibdi!" -ForegroundColor Yellow
        Write-Host "Fayllar to'liq va buzilishlarsiz yangilanishi uchun dasturlarni vaqtincha yopish tavsiya etiladi." -ForegroundColor Yellow
        $resp = Read-Host "Shunga qaramasdan yangilashni davom ettiraylikmi? (y/N)"
        if ($resp -ne "y" -and $resp -ne "Y") {
            Write-Host "[BEKOR QILINDI] Amaliyot to'xtatildi. Dasturlarni yopib, qayta urinib ko'ring." -ForegroundColor Red
            return
        }
    }

    Write-Host "`n[*] [2/3] Yangi chatlar va xotiralar agent papkalariga joylashtirilmoqda..." -ForegroundColor Cyan

    # Antigravity'ga joylash
    if (Test-Path $GeminiDataDir) {
        Write-Host "  -> Antigravity (Gemini) yangilanmoqda..." -ForegroundColor Gray
        Invoke-RoboCopySafe -Source (Join-Path $GeminiDataDir "brain") -Destination (Join-Path $GeminiSource "brain")
        Invoke-RoboCopySafe -Source (Join-Path $GeminiDataDir "conversations") -Destination (Join-Path $GeminiSource "conversations")

        $stateFiles = @("antigravity_state.pbtxt", "agyhub_summaries_proto.pb", "user_settings.pb", "mcp_config.json")
        foreach ($f in $stateFiles) {
            $sf = Join-Path $GeminiDataDir $f
            if (Test-Path $sf) {
                Copy-Item -Path $sf -Destination (Join-Path $GeminiSource $f) -Force
            }
        }
    }

    # Claude'ga joylash (LOCAL .credentials.json va .claude.json ASLO o'chirilmaydi yoki almashtirilmaydi)
    if (Test-Path $ClaudeDataDir) {
        Write-Host "  -> Claude (Desktop/Code) yangilanmoqda..." -ForegroundColor Gray
        Invoke-RoboCopySafe -Source (Join-Path $ClaudeDataDir "projects") -Destination (Join-Path $ClaudeSource "projects")
        Invoke-RoboCopySafe -Source (Join-Path $ClaudeDataDir "sessions") -Destination (Join-Path $ClaudeSource "sessions")
        Invoke-RoboCopySafe -Source (Join-Path $ClaudeDataDir "skills") -Destination (Join-Path $ClaudeSource "skills")

        $claudeFiles = @("history.jsonl", "CLAUDE.md", "settings.json", "config.json", "policy-limits.json")
        foreach ($f in $claudeFiles) {
            $cf = Join-Path $ClaudeDataDir $f
            if (Test-Path $cf) {
                Copy-Item -Path $cf -Destination (Join-Path $ClaudeSource $f) -Force
            }
        }
    }

    Write-Host "`n[OK] BARCHA MA'LUMOTLAR MUVAFFAQIYATLI YANGILANDI!" -ForegroundColor Green
    Write-Host "Endi bemalol Antigravity yoki Claude'ni ochib, ishingizni davom ettirishingiz mumkin." -ForegroundColor Green
}

# 3. STATUS (Holatni ko'rish)
function Show-Status {
    Set-Location $RepoDir
    Write-Host "`n--- AGENT-SYNC HOLATI ---" -ForegroundColor Cyan
    
    $branch = git branch --show-current 2>$null
    $remote = git config --get remote.origin.url 2>$null
    Write-Host "Filial (Branch): $(if ($branch) { $branch } else { 'main' })" -ForegroundColor Gray
    Write-Host "Remote URL:     $(if ($remote) { $remote } else { 'Ulanmagan (Lokal)' })" -ForegroundColor Gray

    # Antigravity statistikasi
    $geminiBrainCount = if (Test-Path (Join-Path $GeminiDataDir "brain")) {
        (Get-ChildItem (Join-Path $GeminiDataDir "brain") -Directory).Count
    } else { 0 }
    Write-Host "Antigravity saqlangan suhbatlar: $geminiBrainCount ta" -ForegroundColor Yellow

    # Claude statistikasi
    $claudeProjCount = if (Test-Path (Join-Path $ClaudeDataDir "projects")) {
        (Get-ChildItem (Join-Path $ClaudeDataDir "projects") -Directory).Count
    } else { 0 }
    Write-Host "Claude saqlangan loyihalar:     $claudeProjCount ta" -ForegroundColor Yellow

    # Oxirgi commit
    $hasCommits = git rev-parse --verify HEAD 2>$null
    if ($hasCommits) {
        $lastCommit = git log -1 --pretty=format:"%h - %s (%cr)" 2>$null
        Write-Host "Oxirgi saqlash:  $lastCommit" -ForegroundColor Gray
    } else {
        Write-Host "Oxirgi saqlash:  Hali birinchi commit saqlanmagan" -ForegroundColor Gray
    }

    Write-Host "-------------------------`n" -ForegroundColor Cyan
}

# 4. HELP (Yordam)
function Show-Help {
    Write-Host @"

AGENT-SYNC FOYDALANISH QO'LLANMASI:

Buyruqlar:
  agent-sync push [xabar]   - Yangi chat va xotiralarni GitHub repoga saqlash va yuklash
                              Misol: agent-sync push "Laptopdagi bugungi ishlar"

  agent-sync pull           - GitHub'dan oxirgi chatlarni tortib olib, kompyuterga joylashtirish
                              Misol: agent-sync pull

  agent-sync status         - Hozirgi sinxronizatsiya holati va statistikasini ko'rish
                              Misol: agent-sync status

Qisqa sinonimlar:
  agent-sync save "xabar"  (push bilan bir xil)
  agent-sync load          (pull bilan bir xil)

Qo'shimcha parametrlar:
  -Force                    - Dasturlar ishlab turgan bo'lsa ham ogohlantirishsiz davom etish
"@ -ForegroundColor Cyan
}

# Buyruqni bajarish
switch ($Action.ToLower()) {
    "push"   { Invoke-Push -CommitMsg $Message }
    "save"   { Invoke-Push -CommitMsg $Message }
    "pull"   { Invoke-Pull }
    "load"   { Invoke-Pull }
    "status" { Show-Status }
    default  { Show-Help }
}
