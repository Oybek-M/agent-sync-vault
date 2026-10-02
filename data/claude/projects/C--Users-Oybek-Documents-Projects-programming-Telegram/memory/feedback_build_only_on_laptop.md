---
name: feedback-build-only-on-laptop
description: "2026-09-26 dan: kod ikkala kompyuterda yoziladi, BUILD faqat laptopda (PC'da hardware/software to'siqlari)"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 25c9aa91-ce37-4b89-8936-66cf1c54b1e3
  modified: 2026-09-26T08:08:40.459Z
---

2026-09-26 dan boshlab amal qiladigan qoida (foydalanuvchi qarori).

**PC (`DESKTOP-5CAUS66`) — faqat KOD.** U yerda build'ni to'liq
tugatishning iloji bo'lmadi: hardware ham (16 GB RAM, swap qisman HDD'da,
linkerga ~28 GB kirish keladi), software ham (VS/toolset muammolari)
to'sqinlik qildi. Endi PC'da build qilishga urinilmaydi.

**Laptop (`DESKTOP-L2J53IK`) — barcha BUILD'lar shu yerda.** Kod bu yerda
ham yoziladi. Repo `origin/Oybek` orqali sinxron, qo'lda hech nima
ko'chirilmaydi.

**Laptopda build holati (2026-09-26 da tekshirilgan, taxmin emas):**
- `C:\TBuild\tdesktop\out\` to'liq: `CMakeCache.txt`, `Telegram.slnx`,
  `Release\Telegram.exe` (09-14 da yig'ilgan).
- Qt **6.11.1** (`C:\TBuild\Libraries\win64\Qt-6.11.1`), CMakeCache ham
  shunga sozlangan. `qt_version.py` `qt6` bilan `QT=6.11.2` ni majburlaydi,
  LEKIN u faqat `prepare` uchun. `prepare`/`configure` qayta ishlatilmasa
  Qt 6.11.2 umuman kerak emas.
- 09-13 dagi oxirgi build commitidan beri CMake fayllari O'ZGARMAGAN va
  birorta manba fayli qo'shilmagan/o'chirilmagan -> inkremental build
  yetarli.
- Build ~34 daqiqa (PROJECTS.md "Doimiy qoidalar").

**Why:** PC'da build'ga vaqt sarflash behuda — bu allaqachon sinalgan va
ikki darajada ham to'sildi.

**How to apply:** build kerak bo'lsa laptopga o't; PC'da faqat kod yoz va
`origin/Oybek` ga push qil. Build oldidan HAR DOIM foydalanuvchidan so'ra
[[feedback-build-resource-conflict]]. [[reference-machines-paths]]
