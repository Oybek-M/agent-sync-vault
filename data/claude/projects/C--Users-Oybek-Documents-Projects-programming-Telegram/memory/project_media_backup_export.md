---
name: project-media-backup-export
description: "2026-08-14/15: katta media backup + indeks + eksport v3 — 14 vazifa kodi yozildi, 11 lokal commit, push YO'Q. Build va sinov qoldi."
metadata: 
  node_type: memory
  type: project
  originSessionId: c2e2de8a-c7c4-4a64-a258-2bd25ec52d38
  modified: 2026-08-14T20:03:03.249Z
---

**Kanonik holat:** `C:\TBuild\tdesktop\docs\superpowers\PROJECTS.md` —
yuqorisidagi "⏭️ ERTAGA SHU YERDAN BOSHLANG" bo'limi.

Spec: `docs/superpowers/specs/2026-08-14-media-backup-and-export-design.md`
Reja: `docs/superpowers/plans/2026-08-14-media-backup-and-export-plan.md`

## Holat

Kod TO'LIQ yozilgan (14 vazifa), 13 ta **lokal** commit — **push
QILINMAGAN**, user keyin birga yuborishni so'ragan.

**BUILD ✅ TUGADI** (2026-08-15, backfill skaneri ham kiritilgan,
0 xato). **SINOV ⏳ HALI BOSHLANMAGAN.**

⚠️ Kompilyatsiya o'tgani to'g'ri ishlashini bildirmaydi — bu
o'zgarishlar arxivlash, kvota, eksport va import yo'llariga tegdi va
ularning hech biri hali bir marta ham ishlatilmagan.

Qolgan ish: T1–T16 qo'lda sinov (reja faylining Vazifa 15 jadvali).

## Uchta muhim dizayn qarori (buzmang)

1. `ShouldMediaBackup()` ATAYLAB `ShouldAntiDelete()` zanjiriga
   ergashmaydi — unda global bayroq bor, unga ergashsa 981 ta
   peer'dan (asosan botlar) video yuklanardi. Faqat White List
   a'zoligi yoki per-chat toggle.
2. Media indeks holati `finishLoad()` da tasdiqlanadi. `save()`
   yuklashni faqat BOSHLAYDI — darhol 'present' yozish indeksni
   yolg'onchi qilardi va bu Track C orqali tarqalardi.
3. `document->save(origin, path)` ga BO'SH nom bermang — 10 MB dan
   katta faylda `Expects` ilovani yiqitadi (`file_download.cpp:114`).

## Yo'l-yo'lakay topilgan 3 ta haqiqiy xato (tuzatilgan)

- `IsInBlocklist()` kategoriyasi aniq White List yozuvini bosib
  ketardi → user'ning 5 ta kanalida AntiDelete amalda o'chiq edi.
- AutoBackup har 24 soatda butun media papkasini nusxalardi (3 nusxa).
- AutoBackup tozalashi faqat `*.zip` ni ko'rardi → yetim `_tmp`
  papkalari to'planib 6.1 GB bo'lgan (qo'lda tozalandi → 22 MB).

**How to apply:** yangi sessiyada PROJECTS.md ning eng yuqorisidan
boshlang. [[project-qt6-post-build-issues]] [[project-qt6-build-env]]
[[project-build-tree-moved]]
