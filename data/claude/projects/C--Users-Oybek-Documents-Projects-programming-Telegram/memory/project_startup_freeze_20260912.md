---
name: project-startup-freeze-20260912
description: "2026-09-12: startdagi 30+ soniyalik qotish HAL QILINDI (~69 s -> ~1.9 s). Sabab so'rovlarda emas, bitta SQLite ulanishi ustidagi raqobatda edi; avto-zaxira har startda ishlardi."
metadata: 
  node_type: memory
  type: project
  originSessionId: 25c9aa91-ce37-4b89-8936-66cf1c54b1e3
  modified: 2026-09-12T19:35:25.222Z
---

**Natija:** startdagi bloklar ~69 soniyadan ~1.9 soniyaga tushdi
(o'lchangan, 18:35 startida). To'liq hujjat repo ichida:
`docs/superpowers/specs/2026-09-12-startup-freeze-diagnosis.md`.

**Asosiy sabab:** `StartAutoBackup()` da `QTimer::singleShot(5000, ...)` --
avto-zaxira HAR ishga tushirishda, oxirgi zaxira qachon qilingani
tekshirilmasdan. Dalil: zaxira zip nomlari har launch vaqtidan +5..6 s.

**Eng muhim saboq (buni unutma):** bir xil so'rov bo'sh mashinada 374 ms,
ilova ichida raqobat ostida **37 927 ms** bo'ldi (~100x). So'rovlar sekin
emas edi -- ular navbatda turgan edi (barcha oqimlar bitta
`SQLITE_OPEN_FULLMUTEX` ulanishida). Shu sababdan "sekin so'rovni
keshlaymiz/optimallashtiramiz" gipotezasi uch marta ketma-ket ishlamadi.

**Usul (keyingi safar shundan boshla):** uch marta noto'g'ri gipoteza --
asbob qo'yish signali. `sqlite3_trace_v2(SQLITE_TRACE_PROFILE)` + nomlangan
`CustomDB::PerfScope` registri, stall watchdog blokni sezgach ikkalasini
log'ga chiqaradi va nollaydi. User'ning "balki bir nechta muammo ketma-ket"
farazi shu dizaynga sabab bo'ldi va to'g'ri chiqdi.

**Tuzatishlar:** `7c8479b441` (kesh), `27d61ee760` (asbob), `f8e26268f5`
(asosiy), `d689e15b8d` (start+90 s), `009d3c7a21` (sync arm + checkpoint
PASSIVE), `f143015a1d` (WS xabarnomasi), `852d7d6f37` (docs).

**"Nega upstream'dan keyin" javobi:** merge'ning o'zi emas. Bizning
startdagi ishlar 24-avgustgacha, ma'lumot sentyabrda sakramagan, upstream
diffi logout xavfsizligi. Qolgan tushuntirish -- merge bilan bir kunlarda
(08-sen, `148cc7b719`) tushgan WebSocket sync xabarnomalari.

**Ochiq qolgan:**
- 2-bosqich navbati BAJARILDI; "bo'laklar orasida nafas" kerak emas ekan;
  tranzaksiyalar 4-bosqichga ko'chdi (umumiy ulanishda xavfli). 3-bosqich
  QAYTA LOYIHALANDI: server kerak emas (bo'sh pull serverda arzon), faqat
  klient keshlari + bo'sh siklni o'tkazib yuborish. 4-bosqich: alohida
  SQLite ulanishi. Vaqt byudjeti (compaction bo'laklash) hali.
- O'lchov kodi hali kodda va har chaqiriqda mutex oladi -- tasdiqlangach
  olib tashlash kerak (spec §9 da fayllar).

**2026-09-13 stabil nuqta:** tag `custommod-stable-20260913` (`d054d03a7b`),
build 09-12 23:40, sinov 09-13 00:17 -> bloklar 1453/420/492 ms. Maintenance
navbati tasdiqlandi. Keyingi reja repo'da:
`docs/superpowers/plans/2026-09-13-peak-performance-and-stability-plan.md`
(A2 = 3-bosqich faqat klient, `/sync/head` bekor; A3 = alohida ulanish).

**2026-09-14:** build 00:26 / sinov 00:47 — A1 tasdiqlandi (90-s blok yo'q, compaction bir marta). Start bloki 3451 ms (bizning kod emas, Qt/audio init; qayta o'lchanadi). Watchdog endi >10 daq kechikishni uyqu deb alohida yozadi. Keyingisi A5; A2/A3 deploy'ga ko'chdi.

**How to apply:** startdagi qotish qaytsa, gipoteza qurishdan OLDIN
log'dagi `CustomMod Scope` / `CustomMod SQL` jadvallariga qara. Har qanday
davriy texnik xizmat ishiga "oxirgi marta qachon bajarilgan?" tekshiruvi
qo'y. [[project-account-misattribution-20260911]]
