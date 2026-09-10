---
name: project-antidelete-text-bug
description: "KRITIK (A13, 2026-08-13): CustomMod tdesktop'da AntiDelete matnli xabarda ishlamadi (shaxsiy chat). Investigatsiya hali boshlanmagan."
metadata:
  node_type: memory
  type: project
  originSessionId: c2e2de8a-c7c4-4a64-a258-2bd25ec52d38
  modified: 2026-08-13T16:45:47.319Z
---

2026-08-13 da user real foydalanishda topdi: CustomMod tdesktop (Windows,
[[project-track-status]]dagi A-track repo) shaxsiy (1-on-1) chatda
suhbatdosh yozgan MATN xabarni, u o'chirilgach, saqlab qola olmadi —
AntiDelete kutilgan natijani bermadi.

**Repro tafsilotlari (user tomonidan berilgan, hali qayta
tasdiqlanmagan/kod bilan solishtirilmagan):**
- Shaxsiy (individual/1-on-1) chat, TEXT xabar (media emas).
- Suhbatdosh yozdi → keyinroq o'chirdi.
- CustomMod tdesktop bu xabarni ko'rsata olmadi/saqlay olmadi.
- Parallel: user mobil qurilmadan "aka messenger" deb atalgan BOSHQA
  Telegram klient/akkountga ham kirgan edi — o'sha klient xabarni
  ushlab qololgan. **"aka messenger" nima ekani ANIQ EMAS** — boshqa
  qurilmadagi boshqa Telegram klientmi, oila a'zosining ilovasimi —
  keyingi sessiyada aniqlashtirish kerak, taxmin qilinmasin.
- Qo'shimcha muhim detal: kompyuter keyinroq **to'g'ridan-to'g'ri
  o'chirilgan** (CustomMod tdesktop quit qilinmasdan, kompyuterning o'zi
  o'chirilgan) — LEKIN bu chatdagi yozishmadan **ancha vaqt keyin**
  sodir bo'lgan, bevosita ketma-ketlikda emas.

**Nega bu timing-detal muhim (gipoteza, tasdiqlanmagan):** agar
AntiDelete o'chirilgan xabarni faqat XOTIRADA saqlab, faqat "clean
quit"da diskka yozsa — istalgan hard-kill (hatto ancha keyin bo'lsa
ham) o'sha oraliqdagi saqlanmagan yozuvlarni yo'qotgan bo'lardi va bu
aynan shu hodisani tushuntirar edi. Agar aksincha, xabar ushlanishi
bilan DARHOL DB'ga (SQLite, `custom_db.cpp`) yozilsa — bu hodisa
buni tushuntira olmaydi, boshqa root cause qidirish kerak (masalan:
message-delete update handler umuman ishga tushmagan, yoki shu
maxsus chat/xabar turi uchun AntiDelete gate/filter noto'g'ri).

**Ma'lum kod-kontekst (eslatma, TASDIQLANMAGAN):**
- AntiDelete/AntiEdit — CustomMod'ning OLDIN implement qilingan
  funksiyasi (bu sessiyada yangi yozilmagan).
- `Telegram/SourceFiles/data/data_document.cpp`dagi `finishLoad()` hook
  (`CustomSettings::AntiDelete()` bilan gate qilingan) — bu **MEDIA/
  document fayllar** uchun (masalan rasm/video/fayl o'chirilganda uni
  saqlab qolish). **Matnli xabarlar uchun bu YO'L EMAS** — matnli-xabar
  AntiDelete alohida kod yo'lidan borishi kerak, hali topilmagan.
- [[custom_mod_persistence]] (agar mavjud bo'lsa) memory'da eslatma bor:
  "O'chirilgan/tahrirlangan xabarlar restart'da saqlash: `addOlderSlice`/
  `addNewerSlice`ga `loadDeletedMessages()` hook qo'shilgan" — bu
  DB-asosidagi, restart-dan keyin ham ko'rinadigan saqlash tuzilmasi
  borligini ko'rsatadi (READ-path). Lekin WRITE-path (xabar
  o'chirilishini ushlab qolish/intercept qilish va DB'ga yozish qayerda
  sodir bo'lishi) hali tekshirilmagan.

**Holat:** `superpowers:systematic-debugging` chaqirilgan edi, lekin
Phase 1 (root cause investigation) boshlanishidan OLDIN user to'xtatib,
"hozirgi holatni docs'ga yozib qo'y, Sonnet'dan Opus'ga o'taman" dedi.
Investigatsiya **hali boshlanmagan**.

**How to apply:** Yangi sessiyada (Opus bilan) buni davom ettirishda:
1. Avval user'dan A13'ning A6 (Qt6 build)ga nisbatan ustuvorligini
   so'rang — hali qaror qilinmagan (bkz `docs/superpowers/PROJECTS.md`
   "Umumiy ustuvorlik tartibi" bo'limi).
2. `systematic-debugging` Phase 1'dan boshlang: `log.txt`ni tekshirish
   (agar shu hodisa vaqtidagi log saqlangan bo'lsa), matnli-xabar
   AntiDelete kod yo'lini kodda topish (`custom_*.cpp` fayllar,
   `history.cpp`/`data_session.cpp`dagi message-delete update
   handler'lari bo'lishi mumkin), aniq reproduksiya shartlarini
   so'rash (masalan: bu birinchi marta sodir bo'ldimi, boshqa
   chatlarda ham tekshirilganmi).
3. "aka messenger" nima ekanini aniqlashtiring — taxmin qilmang.
4. Root cause topilmasdan HECH QANDAY fix taklif qilmang (Iron Law).
