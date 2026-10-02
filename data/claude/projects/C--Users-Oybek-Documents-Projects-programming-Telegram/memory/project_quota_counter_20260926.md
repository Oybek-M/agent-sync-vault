---
name: project-quota-counter-20260926
description: "Kvota hisoblagichi faqat oshardi - ResyncFromDisk() qo'shildi (2de92da355); ogohlantirish vaqti hali tuzatilmagan"
metadata:
  node_type: memory
  type: project
  originSessionId: 25c9aa91-ce37-4b89-8936-66cf1c54b1e3
  modified: 2026-09-26T07:44:32.907Z
---

2026-09-26, laptop. Kvota dialogi "10.4 GB / 10.0 GB" deb chiqdi, lekin
papka Explorer'da 5.23 GB edi. **Foydalanuvchi xato qilmagan va kvota ham
o'sha lahzada xato qilmagan** — ular turli vaqtdagi holatni ko'rsatgan.

**Nima bo'lgan (hammasi diskdan/logdan o'qilgan):**
- Kvota raqami `SUM(size) FROM media_index WHERE status='present'` dan
  olinadi = 10 633 MB.
- Shundan 5 364 MB — atigi 2 qator: `SAMFW...fac.part1.rar` (3072 MB) va
  `part2.rar` (2292 MB), `layer=l1`, 26-09 da 01:27/01:37 da arxivlangan.
- Foydalanuvchi ularni ~12:20 da O'ZI o'chirgan (tasdiqladi).
- `ReconcileMediaIndex` 12:01:59 da ishlagan, ya'ni o'chirishdan OLDIN —
  shuning uchun qatorlar hamon `present` bo'lib qolgan.
- Qolgan 4153 qatorning hajmi diskdagi fayl bilan BAYTMA-BAYT mos —
  indeks umuman ishonchsiz emas.

**Asosiy kamchilik:** `gUsedBytes` faqat OSHARDI. `Init()` bir marta
o'rnatadi, fon skaneri faqat kattaroq qiymatga almashtiradi, `AddBytes()`
qo'shadi. Seans o'rtasida fayl yo'qolsa raqam yuqoriligicha qolardi.

**Tuzatish (`2de92da355`):** `CustomMediaQuota::ResyncFromDisk()` — SQL
yig'indisi va papka skanerini QAYTA o'qib, `store()` bilan yozadi
(`fetch_max` EMAS — maqsad pasaytira olish). `ReconcileMediaIndex()` dan
keyin, o'sha Maintenance navbatida chaqiriladi. **BUILD QILINMAGAN.**

**Ikkinchi tuzatish (`5e2ab33bb4`):** `ShowQuotaAlertIfNeeded()` ham
resync'dan keyinga ko'chirildi (foydalanuvchi 2-variantni tanladi —
"ogohlantirish to'g'ri raqam bilan chiqsin"). Endi u Maintenance
navbatidan, `crl::on_main` orqali GUARD'SIZ lambda bilan chaqiriladi:
guard'li shakl fon oqimida use-after-free berardi (A4+ dagi xato).
Yon ta'siri foydali — ilgari har Session (har akkaunt) uchun ishlardi,
endi jarayon davomida bir marta. Dialog endi startdan ~90 soniya keyin
chiqadi.

**Foydali bilim:** kvota dialogi noto'g'ri raqam ko'rsatsa, Telegramni
qayta ishga tushirish o'zini-o'zi tuzatadi (reconcile ishlaydi).
Log: `<Release papkasi>\log.txt`, `CustomMod Maintenance:` qatorlari
qaysi ish qachon ishlaganini aniq ko'rsatadi.

**Why:** xato faqat baza, disk va log birga solishtirilganda ko'rindi.

**How to apply:** build'dan keyin sinab ko'r — arxivdan katta fayl
o'chirilsa, keyingi reconcile'dan keyin kvota raqami PASAYSIN.
[[project-stray-photo-archive-20260926]] [[reference-machines-paths]]
