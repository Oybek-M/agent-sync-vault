---
name: agent-sync-vault-pc-setup
description: Holat 2026-09-20 - agent-sync-vault PC'ga klonlangan, install.ps1 hali ishga tushirilmagan, runtime'lar o'rnatilmagan
metadata:
  type: project
---

Oybek laptopdan PC (DESKTOP-5CAUS66) ga ko'chmoqda. `agent-sync-vault` — Antigravity (Gemini) va Claude agent xotirasini kompyuterlar o'rtasida sinxronlovchi shaxsiy **private** GitHub repo.

**2026-09-20 00:11 holatiga ko'ra bajarilgan:**
- Repo klonlandi: `D:\This PC\Documents\Projects programming\agent-sync-vault` (`--depth=1`, shallow, 152 MiB, HEAD `4df2002`)
- `install.ps1` va `agent-sync.ps1` o'qildi — ikkalasi ham `$PSScriptRoot` ishlatadi, yo'l qattiq yozilmagan, D: dan ishlaydi

**Hali bajarilmagan (ertaga davom):**
1. `install.ps1` — PATH + PowerShell profil (foydalanuvchi ruxsati kerak, admin emas)
2. PC'dagi `~/.claude/settings.json` zaxirasi — `pull` uni almashtiradi
3. `agent-sync pull` — **Claude Desktop va Antigravity yopilgan holda, alohida terminalda** bajarilishi shart, chunki u `~/.claude` fayllarini qayta yozadi
4. Runtime'lar o'rnatilmagan: `GitHub.cli`, `OpenJS.NodeJS.LTS` 24.19.0, `Python.Python.3.13`, `EclipseAdoptium.Temurin.21.JDK`, `Microsoft.DotNet.SDK.8`, `Rustlang.Rustup`

**Muhim texnik eslatmalar:**
- Shallow clone — agar `agent-sync push` xato bersa: `git fetch --unshallow`
- `--filter=blob:none` bu repoda ishlamaydi: `fatal: fetch-pack: invalid index-pack output`
- winget'da `--source winget` ishlatish shart, aks holda `msstore` shartnoma so'rab to'xtaydi
- PC'da bor: Git 2.54, .NET SDK 10 + runtime 6/7/8/10, Visual Studio Community 2026 (MSVC 14.51 + Win SDK 10.0.26100, Rust uchun yetarli)
- Internet sekin: ~50-80 KiB/s

Qarang: [[oybek-ish-jadvali]]
