---
name: project-account-isolation-v10
description: "Multi-akkaunt DB izolyatsiyasi (sxema v10) — kod tayyor, build 2026-08-27 da o'tdi, qo'lda sinov qoldi"
metadata:
  type: project
---

tdesktop CustomMod: bir nechta lokal akkaunt bitta SQLite bazaga yozgani uchun A akkauntning yozuvlari B akkauntning chatida "arvoh" bo'lib ko'rinardi. Yechim — 5 ta jadvalga `account_id` (sxema v10) + `PeerKey{accountId, peerId}` naqshi.

**HOLAT: ✅ TUGALLANDI (2026-08-28).** Barcha 7 vazifa yopildi. 7.3 SQL tekshiruvi va 7.5 (faollik tarixi birlashishi) o'tdi. 7.4 dastlab O'TMAGAN edi (eski `account_id=0` arvohlari) — alohida tuzatish bilan hal qilindi: Akam chatida 218 -> **15** yozuv, foydalanuvchi tasdiqladi.

7.4 yechimi (`history.cpp::loadDeletedMessages()`, faqat KO'RSATISH bosqichi, bazaga yozilmaydi):
1. Media yo'li endi ko'rsatish qaroridan OLDIN hal qilinadi — ilgari `is_media=1` bayrog'i yolg'iz o'zi yetardi va fayli yo'q yozuv ham "(media xabar)" bo'lib chizilardi (820 yozuv).
2. Monotonlik qoidasi: bitta akkauntda `msg_id` va `msg_date` birga o'sadi; langarlar shu akkauntning haqiqiy server xabarlaridan. 4 himoya qatlami bor (>=5 langar, sana>0, sana oraliqda, chetlanish >=4x). Har qanday shubhada — ko'rsatiladi.

Batafsil: `docs/superpowers/specs/2026-08-27-legacy-ghost-rows-followup.md` §6.

Muhim qaror: `activity_history` ataylab **filtrlanmaydi** (spec §0.13) — so'nggi faollik ma'lumoti kuzatilayotgan KONTAKTga tegishli, akkauntlar aro birlashishi last-seen bypass qamrovini yaxshilaydi.

Hujjatlar: `docs/superpowers/specs/2026-08-26-multi-account-db-isolation-design.md`, `docs/superpowers/plans/2026-08-26-account-isolation-v10-plan.md`. Keyingi ish: A15 (bot token orqali kirish) — [[project_track_status]].
