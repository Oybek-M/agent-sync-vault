---
name: project-track-status
description: "Loyiha yo'nalishlari holati: A=tdesktop (build kutmoqda), C=customsync-server FAOL (01b Task 6 keyingi). Kanonik manbalar."
metadata:
  type: project
---

**Holat 2026-08-28.** Kanonik manbalar (bu xotiradan USTUN turadi):
- Track A: `tdesktop/docs/superpowers/PROJECTS.md`
- Track C: `customsync-server/PROGRESS.md` (STATUS.md emas — u eskirishi mumkin)

## Track A — tdesktop (CustomMod)
Kod tayyor, **BUILD KUTILMOQDA**: A16 §1/§2/§3, sxema v11, A15 bot token 1-bosqich. Batafsil: [[project_a16_activity_gaps]].
Yopilgan: sxema v10, arvoh yozuvlar (218→15), baza buzilishi.

## Track C — customsync-server ✅ FAOL (to'xtatilmagan!)
**Papka: `Projects programming\Telegram\customsync-server`** — Telegram papkasi ICHIDA, alohida repo. (Eski hujjatlarda noto'g'ri yo'l yozilgan edi, 2026-08-28 da tuzatildi.)

Foydalanuvchi buni **alohida sessiyada** olib boradi. 01a tugagan, **01b Task 1-5 tugagan, keyingi — 01b Task 6 (WebSocket)**. 85 test o'tadi.

Tartib: 01a → 01b → 02 → 03 → 04 → 05 → 06

## Always-on capture (plan 05) — MUHIM ARXITEKTURA FAKTI
Foydalanuvchi tez-tez so'raydi: "klientlar oflayn bo'lganda AntiDelete ishlaydimi?"

Javob: **ha, rejalashtirilgan, lekin hali qurilmagan.** Plan 05 = VPS'da 24/7 ishlaydigan **TDLib** asosidagi .NET 8 Worker Service, telefon→kod→2FA bilan haqiqiy user sessiyasi (userbot modeli). Backend uchun oddiy qurilma — o'z `device_id` si bilan push qiladi.

⚠️ **tdesktop klientining O'ZI TDLib ishlatmaydi** — uning o'z MTProto implementatsiyasi bor (`SourceFiles/mtproto/`). TDLib faqat capture service uchun.

Cheklov: TDLib ham `updateDeleteMessages` da faqat ID oladi, shuning uchun xizmat har bir kelgan xabarni oldindan keshlashi shart.
