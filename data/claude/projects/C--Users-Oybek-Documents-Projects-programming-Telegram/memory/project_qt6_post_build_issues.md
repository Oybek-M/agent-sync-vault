---
name: project-qt6-post-build-issues
description: "2026-08-14: Qt6 build + 2/3/4-muammolar SINOVDAN O'TDI. Faqat 1-muammo (story fon) qoldi. Navbatdagi ish — katta media backup spec'i (qarorlar kelishilgan)."
metadata: 
  node_type: memory
  type: project
  originSessionId: c2e2de8a-c7c4-4a64-a258-2bd25ec52d38
  modified: 2026-08-14T13:56:18.374Z
---

**Kanonik holat:** `C:\TBuild\tdesktop\docs\superpowers\PROJECTS.md` —
"HOZIRGI ISH" va "NAVBATDAGI ISH" bo'limlari. Bu yerda faqat qisqacha.

## 2026-08-14 18:09 build — real sinovdan o'tdi

| № | Muammo | Holat |
|---|---|---|
| 2 | Tiklangan chat chatList'da yo'q | ✅ Tasdiqlandi (qidiruvsiz paydo bo'ldi) |
| 3 | Perf / scroll | ✅ Tasdiqlandi — "sezilarli silliqroq" |
| 4 | A9 "Connection closed" | ✅ Tasdiqlandi (Qt6'da HTTP/2 standart yoqiq edi) |
| 1 | Story fon blur↔shaffof | ⏳ **YAGONA qolgan** |

## 🔴 Eng qimmatli saboq: crash sababi

`DocumentData::save()` ga **bo'sh maqsad nomi** berish = "faylni xotiraga
yukla", va `FileLoader` buni 10 MB bilan cheklaydi (`file_download.cpp:114`
`Expects`). Oshsa ilova darhol yiqiladi. Kelajakda media yuklashda
**doim** `document->size` ni tekshiring yoki haqiqiy fayl yo'li bering.

Crash'ni `log.txt` dagi `Assertion Failed!` satri ochib berdi —
tdesktop'da crash bo'lsa BIRINCHI o'sha faylga qarang
(`C:\Users\Oybek\Pictures\Release\log.txt`).

## Navbatdagi ish — katta media backup

Spec hali YOZILMAGAN, lekin barcha qarorlar user bilan kelishilgan va
PROJECTS.md ga to'liq yozilgan. Eng muhim ikkitasi:

1. Bog'lanish `ShouldAntiDelete()` zanjiriga ERGASHMAYDI (unda global
   bayroq bor → 981 peer). Faqat **White List a'zoligi YOKI per-chat
   toggle**; Black List va Saved Messages — hech qachon.
2. Hal qilinmagan yagona savol: eksportga fayllar kiradimi yoki faqat
   indeksmi. Tavsiya — ajratish.

**How to apply:** yangi sessiyada PROJECTS.md ning "NAVBATDAGI ISH"
bo'limidan boshlang, spec yozishdan oldin eksport savolini so'rang.
[[project-qt6-build-env]] [[project-build-tree-moved]] [[project-track-status]]
