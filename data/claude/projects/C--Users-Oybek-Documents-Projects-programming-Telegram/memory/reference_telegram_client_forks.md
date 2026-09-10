---
name: reference-telegram-client-forks
description: "Boshqa (nooficial) Telegram klient source-code'lari — Unigram, Nekogram, SwiftGram, exteraGram, AyuGram — inspiratsiya/qiyoslash va kelajakdagi integratsiya loyihasi uchun user tomonidan topilgan"
metadata: 
  node_type: memory
  type: reference
  originSessionId: ac5c4a52-ab2f-49b0-9613-a2bbd2179d6d
---

User boshqa platformalar uchun ochiq source-code'li Telegram klientlarni topgan
(rasmiy emas, lekin publish qilingan ilovalari o'zgarishsiz/qo'shimchasiz ishlaydi
deb sinab ko'rgan) — bizning tdesktop customization'imizga o'xshab o'zgartirilgan
loyihalar. 2026-07-10/2026-07-11 da eslatib o'tildi.

| Klient | Platforma | Til/Stack | URL |
|---|---|---|---|
| tdesktop | Windows/Linux/macOS | C++ Qt | https://github.com/telegramdesktop/tdesktop (rasmiy) |
| Unigram | Windows only | .NET (C#) | https://github.com/unigramdev/unigram |
| Nekogram | Android | Java/Kotlin | https://github.com/Nekogram/Nekogram |
| SwiftGram | iOS | Swift | https://github.com/Swiftgram/Telegram-iOS |
| exteraGram | Android | Java/Kotlin | https://github.com/exteraSquad/exteraGram.git |
| AyuGramDesktop | Windows/Linux/macOS | C++ Qt (official tdesktop asosida) | manba (URL) hali topilmagan |
| AyuGramAndroid | Android | — | **Ochiq source-code repo YO'Q** (GitHub'ga qo'yilmagan). Ayugram'ning o'z docs/Telegram kanalida "🤖 Android 📅 20260329 (based on exteraGram v12.5.1)" deb yozilgan — demak exteraGram'ning fork'i/asosida, shuning uchun o'rniga exteraGram source'i tekshirilishi mumkin |

**Bizning custom loyiha:** `https://github.com/Oybek-M/tdesktop` — official tdesktop'ning
fork'i, [[telegram-desktop-project-repo-setup]] da tavsiflangan branch flow bilan.

**Qanday ishlatish:** Agar CustomMod'da yangi feature kerak bo'lsa (masalan boshqa
platformada allaqachon bor bo'lgan narsa), shu repolarni source sifatida qarab,
qanday implement qilinganini o'rganish mumkin — lekin bizning stack C++ Qt bo'lgani
uchun `tdesktop`/`AyuGramDesktop` to'g'ridan-to'g'ri kod darajasida qo'llanish mumkin,
qolganlari (Android/iOS, boshqa til/stack) faqat g'oya/UX inspiratsiyasi sifatida.

## Kelajakdagi bog'liq loyiha (2026-07-11 da eslatildi, qisman tushuntirildi)

User aniq aytdi: hozirgi tdesktop CustomMod ishlarini tugatgandan so'ng,
**shu ro'yxatga uzviy bog'liq YANA BIR loyiha** bor — uni "ishlab
chiqish va boshqalari bilan integratsiya qilish" kerak ekan.

**2026-07-11, kechqurun — qisqa INTRO berildi** (to'liq tushuntirish
hali kelmagan, user aniq aytdi: "buni bugungi ishlarni yakunlab BUILD
qilib barcha conflict va merge lar yakunlangach tushuntirib beraman"):
- Maqsad: CustomMod'ning database'ini **SQLite'dan PostgreSQL'ga
  o'tkazish** — user SQLite sekin ishlayapti deb hisoblaydi.
  [[custom-mod-v2-plan-status]]dagi startup-freeze/lazy-cache ishi bilan
  bog'liq bo'lishi mumkin, lekin user buni ALOHIDA, kattaroq migratsiya
  sifatida ko'rmoqda.
  - **Muhim texnik nuance**: [[custom-mod-v2-plan-status]] va
    [[project-custom-mod-v2-plan]]dagi 2026-07-11 ishimiz (Vazifa 1.2 —
    `EnsurePeerCacheLoaded()` lazy-loading) SQLite darajasida qilingan
    optimizatsiya edi. PostgreSQL'ga o'tish BUTUNLAY BOSHQA qatlam
    (backend/storage almashtirish) — ikkalasi bir-birini almashtirmaydi,
    ular bir-biriga qo'shimcha bo'lishi mumkin yoki PostgreSQL'ga
    o'tish SQLite-optimizatsiyasini keraksiz qilib qo'yishi mumkin.
    Keyingi safar bu mavzu ochilganda aniqlashtirish kerak.
  - **Integratsiya loyihasi** (hali nomi/tafsiloti yo'q) o'zining
    database bilan "boshqacharoq" ishlashini aytdi — ya'ni PostgreSQL
    tanlovi shu integratsiya loyihasining talabi bilan ham bog'liq
    bo'lishi mumkin (ikkala tomon bir xil DB ishlatishi kerak bo'lishi
    ehtimoli bor).
- **Manba material**: `customize` va `saidjon_track` git branch'larida
  (tdesktop repo, `git branch -vv` orqali ko'rinadi) PostgreSQL bilan
  bog'liq eski urinish bor — aniq commit: `2bf787c986` "feat: implement
  Anti-Delete hook and prepare PostgreSQL structure" (`customize`
  branch'ida, `saidjon_track` orqali ham qaytadan qo'llaniladi). User
  aytdi: bu branch'lardagi QOLGAN qismlar (Ghost Mode, Send-As-Copy
  bypass va h.k.) allaqachon `Oybek`da bor — faqat PostgreSQL qismi
  potentsial foydali bo'lishi mumkin.
- **MUHIM — branch'larni O'CHIRMASLIK**: 2026-07-11 da user aniq aytdi,
  `customize` va `saidjon_track` branch'larini PostgreSQL commit'i
  tufayli HALI o'chirmaslik kerak — ularni ko'rib chiqib, keyin qaror
  qilinadi. `SafeWall`, `Customizations`, `Oybek`, `dev` — bularning
  barchasi kerak (o'zi yaratgan yoki asosiy branch'lar).

Keyingi sessiyada bu mavzu ko'tarilsa: build+merge (upstream sync,
[[project-upstream-sync-plan]]) TUGAGANDAN KEYIN user to'liq
tushuntirish beradi — o'shanda PostgreSQL migratsiya rejasini
[[custom-mod-v2-plan-status]] bilan qanday muvofiqlashtirish
kerakligini aniqlash va integratsiya loyihasi haqida to'liq savol-javob
qilish kerak bo'ladi.
