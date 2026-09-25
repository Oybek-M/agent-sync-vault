---
name: agent-sync-vault-sinxronlash
description: "agent-sync-vault nima uchun faqat agent xotirasini ko'chiradi - ilova holatini sinxronlash 2026-09-25 da chatni buzgan"
metadata:
  node_type: memory
  type: project
  originSessionId: 51ddb62f-f30e-4020-ad8f-0aad957030c0
  modified: 2026-09-25T18:14:26.054Z
---

`agent-sync-vault` laptop (`DESKTOP-L2J53IK`, `C:\Users\Oybek\agent-sync-vault`)
va uy PC'si (`DESKTOP-5CAUS66`, `D:\This PC\Documents\Projects programming\agent-sync-vault`)
o'rtasida agent xotirasini ko'chiradi — [[oybek-ikki-kompyuter]] maqsadi uchun.

**2026-09-25 da aniqlandi: ilovaning o'z holatini sinxronlash mumkin emas.**
`%APPDATA%\Claude\claude-code-sessions` qo'shilgan edi. Ikkala kompyuterda
fayl nomi bir xil, mazmuni har xil (`cwd`, sessiya holati) — git har safar
konflikt berib, `<<<<<<< HEAD` belgilarini faylga yozdi. Buzilgan fayl
ilovaga qaytib ko'chirilib, "Telegram Desktop client customization" chati
"boshqa kompyuterdan remote qilingan" bo'lib ko'rindi va ochilmay qoldi.
Sabab: bu **mashinaga bog'langan holat**. Endi `.gitignore` + skriptdan
butunlay chiqarilgan.

Foydalanuvchining xulosasi: loyiha "unchalik ham o'zini oqlamadi" —
chalkashlik keltirdi. **Yangi holat turlarini sinxronizatsiyaga qo'shishni
taklif qilmang.**

**Why:** Chatlarning haqiqiy mazmuni `~/.claude/projects/*.jsonl` da bo'lib,
u xavfsiz sinxronlanadi. Ilovaning indeksi esa har mashinada o'ziniki
bo'lishi shart.

**How to apply:** Bir mashinadan ochilgan sessiya boshqasida `cwd` mos
kelmagani uchun bo'sh ochiladi. Tuzatishdan oldin `cliSessionId` bo'yicha
`~/.claude/projects/<papka>/<id>.jsonl` qayerdaligini toping va `cwd` ni
o'shanga qarab yozing — ko'r-ko'rona `D:`->`C:` almashtirmang.
Remote Control esa `%APPDATA%\Claude\bridge-state.json` da (workspace
darajasida, sinxronizatsiyadan tashqarida); laptopda 2026-09-25 da
`enabled: false` qilingan.
