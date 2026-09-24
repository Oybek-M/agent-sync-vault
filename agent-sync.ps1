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

# Claude Desktop ilovasining o'z ma'lumotlari (yon paneldagi chatlar ro'yxati shu yerda)
$DesktopSource      = Join-Path $env:APPDATA "Claude\claude-code-sessions"
$DesktopDataDir     = Join-Path $DataDir "claude-desktop\claude-code-sessions"

# MCP plagin OAuth tokenlari (.credentials.json ichidan faqat mcpOAuth bo'limi)
$McpOAuthFile  = Join-Path $ClaudeDataDir "mcp-oauth.json"
$CredFile      = Join-Path $ClaudeSource ".credentials.json"

# MCP yozuvida haqiqiy token bormi? (bo'sh qoliplar haqiqiylarni o'chirmasligi uchun)
function Test-RealMcpToken {
    param($Entry)
    if ($null -eq $Entry) { return $false }
    $t = $Entry.accessToken
    return ($t -is [string] -and $t.Length -gt 20)
}

# Robocopy helper funksiyasi
# Git amallaridan oldingi xavfsizlik tekshiruvi.
# `git push origin HEAD` FAQAT HEAD branchga ulangan bo'lsa ishlaydi. Yarim
# qolgan rebase HEAD'ni detached qoldiradi va push quyidagi xato bilan yiqiladi:
#   "The destination you provided is not a full refname"
function Get-SyncBranch {
    if ((Test-Path (Join-Path $RepoDir ".gitebase-merge")) -or
        (Test-Path (Join-Path $RepoDir ".gitebase-apply"))) {
        Write-Host "`n[XATO] Repozitoriyada yarim qolgan rebase bor." -ForegroundColor Red
        Write-Host "       Tugatish     : git rebase --continue" -ForegroundColor Yellow
        Write-Host "       Bekor qilish : git rebase --abort" -ForegroundColor Yellow
        return $null
    }
    $b = git branch --show-current 2>$null
    if ([string]::IsNullOrWhiteSpace($b)) {
        Write-Host "`n[XATO] HEAD hech qaysi branchga ulanmagan (detached HEAD)." -ForegroundColor Red
        Write-Host "       Tuzatish: git checkout main" -ForegroundColor Yellow
        return $null
    }
    return $b.Trim()
}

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
        # /XO — nishondagi fayl YANGIROQ bo'lsa, uni eski nusxa bilan
        # almashtirmaydi. Busiz pull boshqa kompyuterdagi eski sessiya
        # transkriptini va xotira faylini joriy (yangi) nusxa ustiga
        # yozib yuborardi: 2026-09-21 da PC'dagi jonli transkript
        # laptopning 09-17 dagi nusxasi bilan almashib qolish xavfi
        # aynan shundan edi.
        "/XO",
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
    # ".git" MUHIM: Antigravity ba'zi brain papkalarini o'z git repo'si qilib
    # saqlaydi. U ko'chirilsa, vault ichida ichki repo paydo bo'ladi va git uni
    # gitlink (mode 160000) deb yozadi - ya'ni MAZMUNI sinxronlanmaydi, faqat
    # SHA ko'rsatkichi saqlanadi. Ustiga u working tree'ni doimo "iflos"
    # qoldiradi va pull --rebase ni to'xtatib, HEAD'ni detached holga soladi.
    $alwaysExcludeDirs = @(".git", "node_modules", "scratch", "tasks", "bin", "crashes", "cache", "telemetry", "backups", "debug")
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

        # Vault'ga ikki nusxa tushmasligi uchun ikkita toifani chetlatamiz.
        #
        # 1) Junction NISHONLARI. PC'da ~\.claude\projects ichida
        #    "C--Users-...-Telegram" papkasi "D--This-PC-...-Telegram" ga
        #    junction qilingan (ilova loyihani C: nomi bilan, CLI esa D: nomi
        #    bilan izlaydi - 2026-09-21 dagi "tarix ko'rinmayapti" muammosi).
        #    Robocopy junction ICHIGA kirib nusxalaydi, ya'ni mazmun allaqachon
        #    ko'chma "C--..." nomi ostida vault'ga tushadi. Nishon papkaning
        #    o'zini ham ko'chirsak, vault'da (va laptopda) 120 MB ikkinchi,
        #    laptop hech qachon o'qimaydigan nusxa paydo bo'ladi.
        #
        # 2) ".pre-junction-*" zaxiralari - junction qo'yilganda saqlab
        #    qolingan eski papkalar. Ular mahalliy zaxira, sinxronlanmasin.
        $projExclude = @()
        if (Test-Path $projSrc) {
            Get-ChildItem $projSrc -Directory -Force -ErrorAction SilentlyContinue | ForEach-Object {
                if ($_.LinkType) {
                    $t = @($_.Target)[0]
                    if ($t) { $projExclude += (Split-Path $t -Leaf) }
                } elseif ($_.Name -like "*.pre-junction-*") {
                    $projExclude += $_.Name
                }
            }
        }
        $projExclude = $projExclude | Select-Object -Unique
        if ($projExclude.Count -gt 0) {
            Write-Host ("     (chetlatildi: " + ($projExclude -join ", ") + ")") -ForegroundColor DarkGray
        }
        Invoke-RoboCopySafe -Source $projSrc -Destination $projDst -ExcludeDirs $projExclude

        # Sessions
        $sessSrc = Join-Path $ClaudeSource "sessions"
        $sessDst = Join-Path $ClaudeDataDir "sessions"
        Invoke-RoboCopySafe -Source $sessSrc -Destination $sessDst

        # Skills & Agents
        $skillSrc = Join-Path $ClaudeSource "skills"
        $skillDst = Join-Path $ClaudeDataDir "skills"
        Invoke-RoboCopySafe -Source $skillSrc -Destination $skillDst

        # Maxsus agentlar (CLAUDE.md dagi delegatsiya jadvali shularga tayanadi)
        Invoke-RoboCopySafe -Source (Join-Path $ClaudeSource "agents") -Destination (Join-Path $ClaudeDataDir "agents")

        # Maxsus slash-buyruqlar
        Invoke-RoboCopySafe -Source (Join-Path $ClaudeSource "commands") -Destination (Join-Path $ClaudeDataDir "commands")

        # Plaginlar ro'yxati va marketplace'lar ('data' - mashinaga xos kesh, olinmaydi)
        Invoke-RoboCopySafe -Source (Join-Path $ClaudeSource "plugins") -Destination (Join-Path $ClaudeDataDir "plugins") -ExcludeDirs @("data")

        # MCP plagin OAuth tokenlari - FAQAT mcpOAuth bo'limi.
        # Claude Code login tokeni (.credentials.json ning qolgan qismi) HECH QACHON olinmaydi.
        if (Test-Path $CredFile) {
            try {
                $cred = Get-Content $CredFile -Raw -Encoding UTF8 | ConvertFrom-Json
                if ($cred.PSObject.Properties.Name -contains 'mcpOAuth') {
                    # Repo'dagi mavjud yozuvlardan boshlaymiz - hech narsa o'chirilmaydi
                    if (Test-Path $McpOAuthFile) {
                        $merged = Get-Content $McpOAuthFile -Raw -Encoding UTF8 | ConvertFrom-Json
                    } else {
                        $merged = [PSCustomObject]@{}
                    }
                    $real = 0; $skipped = 0
                    foreach ($e in $cred.mcpOAuth.PSObject.Properties) {
                        if (Test-RealMcpToken $e.Value) {
                            # Haqiqiy token - yozamiz
                            $merged | Add-Member -NotePropertyName $e.Name -NotePropertyValue $e.Value -Force
                            $real++
                        } elseif ($merged.PSObject.Properties.Name -notcontains $e.Name) {
                            # Bo'sh qolip, repo'da hali yo'q - server ro'yxati uchun qo'shamiz
                            $merged | Add-Member -NotePropertyName $e.Name -NotePropertyValue $e.Value -Force
                            $skipped++
                        } else {
                            # Bo'sh qolip, repo'da allaqachon bor - TEGMAYMIZ (haqiqiy token bo'lishi mumkin)
                            $skipped++
                        }
                    }
                    [System.IO.File]::WriteAllText($McpOAuthFile, ($merged | ConvertTo-Json -Depth 20), (New-Object System.Text.UTF8Encoding($false)))
                    Write-Host "     MCP OAuth: $real ta haqiqiy token, $skipped ta avtorizatsiyasiz" -ForegroundColor DarkGray
                }
            } catch {
                Write-Warning "[OGOHLANTIRISH] .credentials.json o'qilmadi, MCP tokenlari o'tkazib yuborildi."
            }
        }

        # Asosiy sozlama va tarix fayllari
        $claudeFiles = @("history.jsonl", "CLAUDE.md", "settings.json", "config.json", "policy-limits.json")
        foreach ($f in $claudeFiles) {
            $cf = Join-Path $ClaudeSource $f
            if (Test-Path $cf) {
                Copy-Item -Path $cf -Destination (Join-Path $ClaudeDataDir $f) -Force
            }
        }
    }

    # Claude Desktop sessiya indeksi - yon paneldagi chatlar ro'yxati shundan o'qiladi
    if (Test-Path $DesktopSource) {
        Write-Host "  -> Claude Desktop sessiya indeksi olinmoqda..." -ForegroundColor Gray
        Invoke-RoboCopySafe -Source $DesktopSource -Destination $DesktopDataDir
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
        $branch = Get-SyncBranch
        if (-not $branch) {
            Write-Host "[TO'XTATILDI] Push bajarilmadi. Commit mahalliy saqlandi: $finalMsg" -ForegroundColor Red
            return
        }
        git push -u origin "${branch}:${branch}"
        # MUHIM: git - tashqi dastur. U yiqilganda PowerShell'ning try/catch'i
        # ISHLAMAYDI (u faqat PowerShell xatolarini tutadi), faqat $LASTEXITCODE
        # o'zgaradi. Ilgari aynan shu sababli push yiqilsa ham ekranda
        # "MUVAFFAQIYATLI ... yuklandi!" deb yozilaverardi.
        if ($LASTEXITCODE -eq 0) {
            Write-Host "`n[MUVAFFAQIYATLI] Ma'lumotlar GitHub'ga yuklandi!" -ForegroundColor Green
            Write-Host "Oxirgi commit: $finalMsg" -ForegroundColor Yellow
        } else {
            Write-Host "`n[XATO] GitHub'ga push BAJARILMADI (chiqish kodi: $LASTEXITCODE)." -ForegroundColor Red
            Write-Host "       Commit mahalliy saqlandi: $finalMsg" -ForegroundColor Yellow
            Write-Host "       Yuqoridagi git xabarini o'qing - ma'lumot GitHub'da YO'Q." -ForegroundColor Yellow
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
        $branch = Get-SyncBranch
        if (-not $branch) { Write-Host "[TO'XTATILDI] Pull bajarilmadi." -ForegroundColor Red; return }
        # "origin HEAD" emas, aniq branch: bu origin/<branch> kuzatuv havolasini
        # ham to'g'ri yangilaydi (HEAD bilan faqat FETCH_HEAD yangilanardi).
        git pull --rebase origin $branch
        if ($LASTEXITCODE -ne 0) {
            Write-Host "`n[XATO] Pull BAJARILMADI (chiqish kodi: $LASTEXITCODE)." -ForegroundColor Red
            Write-Host "       Yarim qolgan rebase qolgan bo'lishi mumkin: git status" -ForegroundColor Yellow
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
        Invoke-RoboCopySafe -Source (Join-Path $ClaudeDataDir "agents") -Destination (Join-Path $ClaudeSource "agents")
        Invoke-RoboCopySafe -Source (Join-Path $ClaudeDataDir "commands") -Destination (Join-Path $ClaudeSource "commands")
        Invoke-RoboCopySafe -Source (Join-Path $ClaudeDataDir "plugins") -Destination (Join-Path $ClaudeSource "plugins")

        $claudeFiles = @("history.jsonl", "CLAUDE.md", "settings.json", "config.json", "policy-limits.json")
        foreach ($f in $claudeFiles) {
            $cf = Join-Path $ClaudeDataDir $f
            if (Test-Path $cf) {
                Copy-Item -Path $cf -Destination (Join-Path $ClaudeSource $f) -Force
            }
        }

        # MCP OAuth tokenlarini mahalliy .credentials.json ga QO'SHISH (almashtirish emas).
        # Login tokeni va boshqa kalitlar teginilmaydi.
        if (Test-Path $McpOAuthFile) {
            try {
                $incoming = Get-Content $McpOAuthFile -Raw -Encoding UTF8 | ConvertFrom-Json
                if (Test-Path $CredFile) {
                    Copy-Item -Path $CredFile -Destination "$CredFile.bak" -Force
                    $local = Get-Content $CredFile -Raw -Encoding UTF8 | ConvertFrom-Json
                } else {
                    $local = [PSCustomObject]@{}
                }
                if ($local.PSObject.Properties.Name -notcontains 'mcpOAuth') {
                    $local | Add-Member -NotePropertyName 'mcpOAuth' -NotePropertyValue ([PSCustomObject]@{}) -Force
                }
                $added = 0; $kept = 0; $new = 0
                foreach ($entry in $incoming.PSObject.Properties) {
                    $localEntry = $local.mcpOAuth.PSObject.Properties[$entry.Name]
                    if (Test-RealMcpToken $entry.Value) {
                        # Kelayotgan token haqiqiy - qabul qilamiz
                        $local.mcpOAuth | Add-Member -NotePropertyName $entry.Name -NotePropertyValue $entry.Value -Force
                        $added++
                    } elseif ($null -eq $localEntry) {
                        # Bo'sh qolip, mahalliyda yo'q - server ro'yxati uchun qo'shamiz
                        $local.mcpOAuth | Add-Member -NotePropertyName $entry.Name -NotePropertyValue $entry.Value -Force
                        $new++
                    } else {
                        # Bo'sh qolip, mahalliyda yozuv bor - MAHALLIYNI SAQLAYMIZ
                        $kept++
                    }
                }
                if (($added + $new) -gt 0) {
                    # MUHIM: BOM'siz yozish shart. Claude JSON'ni Node bilan o'qiydi,
                    # Node esa boshidagi BOM'dan yiqiladi va login yo'qoladi.
                    [System.IO.File]::WriteAllText($CredFile, ($local | ConvertTo-Json -Depth 20), (New-Object System.Text.UTF8Encoding($false)))
                    Write-Host "     MCP OAuth: $added ta token, $new ta yangi server qo'shildi, $kept ta mahalliy saqlandi - login tegilmadi" -ForegroundColor DarkGray
                } else {
                    Write-Host "     MCP OAuth: yangilanish yo'q ($kept ta mahalliy saqlandi) - fayl tegilmadi" -ForegroundColor DarkGray
                }
            } catch {
                Write-Warning "[OGOHLANTIRISH] MCP tokenlarini qo'shib bo'lmadi: $($_.Exception.Message)"
                Write-Warning "               Zaxira: $CredFile.bak"
            }
        }
    }

    # Claude Desktop sessiya indeksini tiklash - eski chatlar yon panelda ko'rinadi
    if (Test-Path $DesktopDataDir) {
        Write-Host "  -> Claude Desktop sessiya indeksi tiklanmoqda..." -ForegroundColor Gray
        Invoke-RoboCopySafe -Source $DesktopDataDir -Destination $DesktopSource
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
