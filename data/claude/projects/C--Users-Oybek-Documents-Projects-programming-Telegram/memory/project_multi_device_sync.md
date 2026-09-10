---
name: project-multi-device-sync
description: "2026-07-29: 5-app CustomMod ekotizimi boshlandi — spec yozildi (1-bo'lak: backend + web app + tdesktop sync agent). Asosiy qarorlar va rad etilgan variantlar."
metadata: 
  node_type: memory
  type: project
  originSessionId: f3f66667-aa27-4fff-9db6-4e6c749ab70a
  modified: 2026-08-01T09:27:28.799Z
---

2026-07-29 da user CustomMod'ni **5 ta app'li ekotizimga** kengaytirish
loyihasini to'liq tushuntirdi ([[reference-telegram-client-forks]] dagi
"kelajakdagi loyiha" eslatmasining davomi).

**Hal qilinayotgan 2 muammo:** (A) capture faqat ilova ochiq bo'lganda
ishlaydi, (B) ma'lumot bitta qurilmada qamalgan.

**5 ta app:** `tdesktop` (bor), `tmobile-android` (exteraGram fork),
`tmobile-ios` (Telegram-iOS fork), `server-backend` (.NET 8 + PostgreSQL),
`server-controller` (Vue 3 SPA).

**Spec:** `docs/superpowers/specs/2026-07-29-multi-device-sync-backend-design.md`
(commit `daabe26e82`, self-review tuzatishlari `61db300f5b`). 1-bo'lak =
backend + web app + tdesktop sync agent. Always-on TDLib service va mobil
fork'lar — keyingi bo'laklar.

## Muhokamada qabul qilingan asosiy qarorlar

- **Local-first, server — konvergentsiya nuqtasi.** Hech bir klient serverga
  bog'liq emas. User buni resilience sababidan talab qildi ("server uzilib
  qolsa ham ishlashi kerak").
- **SQLite lokal qoladi, PostgreSQL faqat serverda.** User dastlab
  "SQLite→PostgreSQL migratsiya" deb o'ylagan edi; men sekinlik query
  pattern muammosi bo'lganini ko'rsatdim (u allaqachon cache bilan
  tuzatilgan) va PostgreSQL klientda battar bo'lishini tushuntirdim — user
  qabul qildi.
- **Sync: pull cursor + WebSocket push.** User B variantni (real-time)
  tanladi, mantiqi to'g'ri edi: pull asosiy protokol, push shunchaki
  optimizatsiya, uzilsa tizim ishlaydi.
- **SignalR RAD ETILDI → oddiy WebSocket.** Sabab: tirik C++ SignalR
  kutubxonasi yo'q, push payload esa atigi `{"seq":N}`.
- **Argon2id RAD ETILDI → PBKDF2-HMAC-SHA256 (600k).** Sabab: Web Crypto
  API Argon2'ni qo'llamaydi, 5 platformada nativ bo'lishi kerak.
- **Key wrapping:** master kalit **tasodifiy 32 bayt**, paroldan hosil
  qilinmaydi. Parol / OS keystore+biometrika / tiklash kodi / email+PIN —
  har biri mustaqil o'ram. User "hammasi birga ishlasin" dedi.
- **peer_id HMAC bilan yashiriladi + shifrlangan `peer_directory` blob.**
  HMAC deterministik bo'lgani uchun server GROUP BY/COUNT/SUM/ORDER BY
  qila oladi — statistika ("kim bilan ko'p yozilgan", "kim ko'p joy
  olgan") server tomonda ishlaydi, faqat ism web app'da qo'shiladi.
- **Keyset pagination + `seq` snapshot** — user freez va pagination
  konflikti bo'lmasligini alohida talab qildi. Offset pagination taqiqlangan.
- **Eksport formati = sync payload.** `.cmx` zip, `records.jsonl` satrlari
  HTTP payload bilan aynan bir xil → import va push bir xil kodni bosadi.

## Bilib turish kerak bo'lgan cheklovlar (user'ga aytilgan)

- **iOS'da capture tabiatan to'liq bo'lmaydi** — iOS ilovani to'xtatadi,
  Telegram o'chirish hodisasi uchun push yubormaydi. iOS klienti amalda
  asosan viewer. Bu iOS fork'ining (eng qimmat qismning) foydasini kamaytiradi.
- **Samsung Note 10+** batareya boshqaruvi Android fon xizmatini o'ldiradi.
- **Always-on sessiya** user'ni doimo "online" ko'rsatishi mumkin — TDLib
  `online` opsiyasi `false` bo'lishi kerak (Ghost Mode falsafasiga zid
  bo'lmasligi uchun).
- Xavfsizlik darajasi **eng zaif yoqilgan o'ramga** teng.

## Email escrow — hal qilingan

User **PIN qolsin** dedi (2026-07-29). Tasdiqlangach spec'ga 4.4.1
bo'limi qo'shildi: minimal 8 belgi, alfanumerik tavsiya qilinadi, bu
o'ram uchun PBKDF2 **2 000 000** iteratsiya (boshqalarida 600 000),
wrap yuklab olishga rate limit. Sabab: email qismini qo'lga kiritgan
hujumchi qolgan PIN'ni **offline** brute-force qila oladi — 6 xonali
raqamli PIN GPU bilan soatlarda yoriladi, ya'ni PIN vazifasini
bajarmay qolardi. 4 xonali "karta uslubidagi" PIN ataylab taqiqlangan.

## Planlar yozildi (2026-07-29)

User spec'ni o'qib tasdiqladi (faqat 2 ta non-goal olib tashladi) va
plan yozishga o'tishga ruxsat berdi. **6 ta plan hujjati** yozildi:

`docs/superpowers/plans/2026-07-29-multi-device-sync-*`:
`00-index`, `01a-backend-foundation`, `01b-backend-sync`,
`02-tdesktop-agent`, `03-web-controller`, `04-storage-lifecycle`,
`05-capture-service`. Oxirgi commit: `423bfb4c1e`.

**User plan bosqichida qo'shgan talablar:**
- Always-on TDLib capture service **shu bo'lakka kiritildi** (avval
  keyingi bosqichga qoldirilgan edi) — lekin alohida jarayon sifatida
  va planlar ketma-ketligida oxirgi.
- Storage lifecycle: monitoring + retention + arxivlash + xavfsiz
  o'chirish, avtomatik va qo'lda. Arxiv target'lari: qo'lda yuklab
  olish + S3-mos + SFTP + **Telegram bot** (user qo'shdi).
- Capture qamrovi: sync bo'lgan White/Block list **+** serverning o'z
  ro'yxati (ikkalasi, aniq ustuvorlik bilan).
- UI: aaPanel uslubi **+ PrimeVue** (ikkalasi).
- "Kichik o'zgarish uchun kodga tegilmasin" → qoida K1: barcha
  sozlanadigan qiymatlar `server_settings` jadvalida.
- Freez/lag/bug bo'lmasligi va pagination konflikt qilmasligi →
  qoidalar K2 va K3.

**Planlarda yopilgan nozik xatolar (implement paytida yo'qotmaslik kerak):**
- `seq` BIGSERIAL bo'lmaydi — locked counter qatori (aks holda parallel
  commit'larda yozuv jimgina yo'qoladi).
- `records` PK = `record_id`, `seq` alohida UNIQUE (yaxshiroq kuzatuv
  kelganda `seq` yangilanadi).
- HKDF salt HAR DOIM oshkora 32 baytlik nol (platformalar "salt yo'q"
  ni turlicha talqin qiladi).
- Telegram bot target 15 MB bo'lak — Bot API 50 MB yuboradi, lekin
  getFile faqat 20 MB qaytaradi, tekshiruvsiz o'chirib bo'lmaydi.
- TDLib `is_permanent`/`from_cache` bayroqlari tekshirilmasa yolg'on
  "o'chirildi" yozuvlari paydo bo'ladi.
- TDLib `online` option `false` — aks holda 24/7 sessiya user'ni
  doimo onlayn ko'rsatadi (Ghost Mode ga zid).

**How to apply:** Planlar tayyor, implement boshlanmagan. User
implement'ni Gemini'ga yoki sonnet subagent'ga berishni rejalashtirgan,
o'zim opus'da tekshirib turaman deb aytdi. tdesktop build ~34 daqiqa —
[[feedback-build-resource-conflict]] qoidasi kuchda: build'dan oldin
doim so'rash.
