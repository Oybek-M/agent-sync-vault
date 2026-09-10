---
name: custom-mod-v2-plan-status
description: "CustomMod v2.0 implementation reja holati va topilgan root-cause'lar (backup freeze, startup freeze, multi-device overwrite)"
metadata: 
  node_type: memory
  type: project
  originSessionId: ac5c4a52-ab2f-49b0-9613-a2bbd2179d6d
---

2026-07-10 da to'liq implementation reja tuzildi va saqlandi:
`docs/superpowers/plans/2026-07-10-custom-mod-v2-improvements.md`
(tdesktop repo ichida, o'zbek tilida, 4 faza, ~38 soat baholash).

## Nima uchun bu reja yozildi
Dynamic device spoof feature (2026-06-30 plan) tugab, build muvaffaqiyatli
bo'lgach, user 2026-05-19 dagi eski spec'ni qayta ko'rib chiqishni so'radi —
qaysi itemlar bajarilgan, qaysilari qolgan. Tekshiruv paytida yangi jiddiy
bug'lar topildi, user ham o'zining kuzatuvlarini qo'shdi.

## Topilgan root-cause'lar (kod bilan tasdiqlangan, 2026-07-10 holatiga ko'ra)
- **Startup freeze:** `custom_db.cpp:256` `LoadRestoreCache()` — ilova
  ochilganda BUTUN `actioned_messages` jadvalini (user'da 167,224 o'chirilgan
  + 43,045 tahrirlangan = 210k+ qator) sinxron SQL scan + QHash insert qiladi.
- **Backup/Restore freeze:** `custom_db.cpp:1072/1167` `ExportFullBackup`/
  `ImportFullBackup` — PowerShell (`Compress-Archive`/`Expand-Archive`) va
  registry export'ni `QProcess::waitForFinished()` bilan SINXRON chaqiradi,
  to'g'ridan-to'g'ri `custom_mod_window.cpp:1687/1707` dagi UI click
  handler'da — dastur "Not Responding" bo'lib qoladi.
- **Multi-device data loss:** `ImportFullBackup` joriy DB'ni import
  qilingan bilan TO'LIQ ALMASHTIRADI, merge qilmaydi. User real holatda
  buni boshdan kechirgan: laptop (2-4 hafta data) + home-pc (6-7 kun data)
  — restore qilganda home-pc data'si yo'qolgan.
- **Media backup kamligi:** photo uchun saqlash hook'i umuman yo'q
  (`data_photo.cpp`), document/video esa eski `~/Downloads/Telegram_AntiDelete/`
  yo'lini ishlatadi (`data_document.cpp:1057`) — unified
  `~/customizationMainFolder` emas. `ExportFullBackup` shu unified papkani
  backup qiladi, shuning uchun bu ikkitasi tuzatilsa media backup'ga
  AVTOMATIK qo'shiladi.
- **UI mojibake:** `custom_mod_window.cpp`da 10 joyda `u"\xF0\x9F..."`
  hex-escape UTF-8 baytlar UTF-16 literal ichiga noto'g'ri yozilgan edi —
  **2026-07-10 da FIX QILINDI VA PUSH QILINDI** (commit `57ee8b766d`).

## Rejadagi asosiy arxitektura qarorlari
- Async: `crl::async`/`crl::on_main` (tdesktop'da mavjud infra)
- Startup: lazy per-peer cache (butun jadval o'rniga)
- Multi-device: timestamp-based merge, user'ga "Merge vs Almashtirish" tanlovi

## Holat (2026-07-11 yangilanish)
Fase 1 (Threading & Cache) va Fase 2 (Media Asosi) — 5 ta vazifa — TO'LIQ
IMPLEMENT QILINDI va `origin/Oybek`ga push qilindi:
- Vazifa 1.1 (async backup/export) — commit `e416d30274`
- Vazifa 1.2 (startup freeze, lazy per-peer cache) — commit `c045264db6`
- Vazifa 2.1 (media yo'llarini unifikatsiya) — commit `2b7b042aa2`
- Vazifa 2.2 (rasm proaktiv saqlash hook'i) — commit `ddbd54daf4`
- Vazifa 2.3 (multi-device restore merge, overwrite emas) — commit `a69e20a902`
- Doc status yangilanishi — commit `ec7a2dfed4`

Amalga oshirish paytida rejaning ko'p joylarida (xayoliy fayl nomlari,
mavjud bo'lmagan funksiyalar kabi) haqiqiy koddan farq topildi va
to'g'irlab implement qilindi — batafsili
`docs/superpowers/plans/2026-07-10-custom-mod-v2-improvements.md`dagi
"Holat (2026-07-11 yangilanish)" bo'limida.

**2026-07-11 yakuniy yangilanish**: Fase 3 ham yakunlandi (commit
`4b184c42a9`), user aniq ravishda build kutmasdan davom etishni so'radi:
- **Vazifa 3.1 (Forward Bypass)** — tekshiruv shuni ko'rsatdiki
  `apiwrap.cpp:3546+` da ALLAQACHON to'liq implement qilingan edi
  (`CustomSettings::BypassRestrictions()` bilan boshqariladigan fresh-
  upload kaskadi) — reja buni noto'g'ri "implement qilinmagan" deb
  hisoblagan edi. Kod o'zgarishi kerak emas edi.
- **Vazifa 3.2 (UI/UX audit)** — `custom_mod_window.cpp` to'liq
  o'qildi: mojibake allaqachon tuzatilgan, "XAVFLI HUDUD" vizual
  ogohlantirish (attentionBoxButton + sarlavha) allaqachon mavjud,
  spacing izchil. Rejaning pseudocode'i (Ui::RoundButton'da
  setStyleSheet, Ui::GridLayout) haqiqiy tdesktop kod bazasiga mos
  kelmaydi — build/vizual tekshiruvsiz xavfli o'zgarish kiritilmadi.

**2026-07-11 to'liq yakun**: Vazifa 4.1 (backup manifest'ga media/arxiv
sonlarini qo'shish, commit `c9782b59c7`) ham bajarildi. Reja bo'yicha
BARCHA 9 ta vazifa (Fase 1-4) endi tugallangan/tekshirilgan holatda,
`origin/Oybek`ga to'liq push qilingan (oxirgi commit `bebafcbac7`).

Yagona bajarilmagan narsa — **Vazifa 4.2 (qo'lda build+sinov)** — bu
tabiatan agent bajara olmaydigan ish (GUI'ni ishga tushirish, UI
freeze'ni o'lchash, real ma'lumot bilan sinash talab qiladi). Buning
o'rniga plan fayliga 7 bandli, haqiqiy kodga bog'langan qo'lda
tekshirish ro'yxati yozildi (Vazifa 4.2 bo'limi, "Holat (2026-07-11)").

**MUHIM: hali hech qanday BUILD qilinmagan** shu sessiyada qilingan 7 ta
kod o'zgarishidan (custom_db.cpp, data_document.cpp, data_session.cpp,
custom_mod_window.cpp) beri — user buni bila turib "build kutmasdan
davom et" deb aniq ruxsat berdi.

**How to apply:** Keyingi sessiyada CustomMod haqida so'ralsa: reja
to'liq bajarilgan, keyingi tabiiy qadam — build + plan fayldagi 7
bandli qo'lda tekshirish ro'yxatidan o'tish. Agar userdan yangi
UI shikoyati (masalan yangi skrinshot) yoki yangi g'oya kelsa, ular
uchun rejaga yangi Vazifa/Fase qo'shish kerak — mavjud 9 tasi yopiq
deb hisoblansin.
