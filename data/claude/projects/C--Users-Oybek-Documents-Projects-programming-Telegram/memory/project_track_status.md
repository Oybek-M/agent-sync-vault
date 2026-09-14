---
name: project-track-status
description: "Loyiha yo'nalishlari holati (2026-09-14): A=tdesktop keyingisi A5 (peak performance rejasi), C=customsync-server keyingisi plan 04 Task 7. Kanonik manbalar."
metadata:
  type: project
---

**Holat 2026-09-14.** Kanonik manbalar (bu xotiradan USTUN turadi):
- Track A: `tdesktop/docs/superpowers/PROJECTS.md`
- Track C: `customsync-server/PROGRESS.md` (STATUS.md emas — u eskirishi mumkin)

## Track A — tdesktop (CustomMod)
2026-09-14: build 00:26 sinovdan o'tdi, A1 tasdiqlandi. Keyingisi **A5** (o'lchov kodini issiq yo'llardan olish) -> build -> A7 reliz. A2 tasdig'i + A3 server deploy bosqichiga ko'chdi. Reja: `docs/superpowers/plans/2026-09-13-peak-performance-and-stability-plan.md`. [[project-startup-freeze-20260912]]

## Track C — customsync-server ✅ FAOL (to'xtatilmagan!)
**Papka: `Projects programming\Telegram\customsync-server`** — Telegram papkasi ICHIDA, alohida repo. (Eski hujjatlarda noto'g'ri yo'l yozilgan edi, 2026-08-28 da tuzatildi.)

Foydalanuvchi buni **alohida sessiyada** olib boradi. 2026-09-14: 01a, 01b ✅; plan 04 Task 1-3 va 6 ✅ (152 test). **Keyingisi — plan 04 Task 7** (rejalashtirilgan purge + `SweepOrphanedMediaAsync`). Task 6 ning ma'lum cheklovlari PROGRESS.md §1 da.

Kelishilgan tartib (2026-09-09): 04 → 05 → 03 → read_at → TO'LIQ DEPLOY

## Always-on capture (plan 05) — MUHIM ARXITEKTURA FAKTI
Foydalanuvchi tez-tez so'raydi: "klientlar oflayn bo'lganda AntiDelete ishlaydimi?"

Javob: **ha, rejalashtirilgan, lekin hali qurilmagan.** Plan 05 = VPS'da 24/7 ishlaydigan **TDLib** asosidagi .NET 8 Worker Service, telefon→kod→2FA bilan haqiqiy user sessiyasi (userbot modeli). Backend uchun oddiy qurilma — o'z `device_id` si bilan push qiladi.

⚠️ **tdesktop klientining O'ZI TDLib ishlatmaydi** — uning o'z MTProto implementatsiyasi bor (`SourceFiles/mtproto/`). TDLib faqat capture service uchun.

Cheklov: TDLib ham `updateDeleteMessages` da faqat ID oladi, shuning uchun xizmat har bir kelgan xabarni oldindan keshlashi shart.
