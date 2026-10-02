---
name: project-stray-photo-archive-20260926
description: "photoLoadDone ArchiveRoot ni chetlab o'tardi; hook o'chirildi (76ab3eddba) va 2026-09-26 build+sinovda TASDIQLANDI"
metadata:
  node_type: memory
  type: project
---

2026-09-26, laptop. `Session::photoLoadDone()` (`data_session.cpp`) rasmlarni
`ArchiveRoot()` ni CHETLAB O'TIB to'g'ridan-to'g'ri
`HomeLocation + "/customizationMainFolder/medias/images/"` ga yozardi.

**Nima uchun bu xato edi:**
- Arxiv E:/Pictures ga ko'chirilgandan keyin ham bu yo'l `C:\Users\Oybek\` da
  qolib ketgan -- registrydagi `archiveRootPath` ni o'qimaydi.
- Yozilgan 858 fayl `media_index` ga UMUMAN tushmagan (847/858 tekshirildi),
  ya'ni birorta reader ularni o'qiy olmaydi -- faqat disk egallaydi.
- Ayni ish allaqachon to'g'ri qiluvchi media backup yo'li bilan takrorlanardi.

**Tuzatish `76ab3eddba`:** hook + 4 ta QtCore include olib tashlandi, o'rniga
7 qatorli izoh (qayta qo'shmaslik uchun sabab yozilgan).

**BUILD+SINOV O'TDI (2026-09-26 14:04):** yangi build ishga tushdi, eski
papkada 13:20 dan KEYIN birorta yangi fayl paydo bo'lmadi (13:15-13:20
dagi 21 fayl -- 13:58 gacha ishlagan ESKI build'ning ishi; shuning uchun
13:12 da o'chirilgan 858 fayldan keyin ham yana 21 tasi tug'ilgan edi).
Qoldiq `C:\Users\Oybek\customizationMainFolder.orphan-20260926` ga surildi
(21 fayl, 2.1 MB) -- o'chirilmadi, foydalanuvchi qaroriga qoldirildi.

**Why:** hook manbada yopilmaguncha orfanlarni o'chirish behuda -- ishlab
turgan ilova darhol yangisini yozadi.

**How to apply:** `customizationMainFolder` qayta paydo bo'lsa, demak
`ArchiveRoot()` ni chetlab o'tuvchi yana bir joy bor -- `HomeLocation` va
`QDir::homePath()` ni grep qilib qidirish kerak.
[[project-quota-counter-20260926]] [[project-pc-merge-20260921]]
