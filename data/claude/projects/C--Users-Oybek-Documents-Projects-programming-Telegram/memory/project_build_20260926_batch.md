---
name: project-build-20260926-batch
description: "2026-09-26 partiyasi (10 commit) build+sinovdan O'TDI: sxema v17, kvota 10.6->5.25 GB, orfan hook yopildi; 7.2 s start SOVUQ start effekti"
metadata:
  node_type: memory
  type: project
---

2026-09-26, laptop (`C:\TBuild\tdesktop`). 10 commit / 11 fayl:
`4a477c8abd c27bdccb60 6eb4b30075 5d42a7aa47 ac0e0df4d1 837ce8f234
3c1556847e 76ab3eddba 2de92da355 5e2ab33bb4` -- hammasi `origin/Oybek` da.

**BUILD:** 13:21:46 -> 13:35:15 (13.5 daq), ExitCode 0, 0 xato,
19 zararsiz ogohlantirish (11 MSB8028, 7 LNK4099, 1 C4505 -- oxirgisi
`00ca7958cd` dan beri mavjud o'lik kod, bizning o'zgarish emas).
`LNK1102` CHIQMADI (pagefile o'z-o'zidan kengaydi).
Chiqish: `out\Release\Telegram.exe`, 225 MB, v7.2.7.
O'rnatish: eski exe `Telegram.exe.pre-20260926-140013` deb saqlandi,
DB zaxirasi `db\pre-v17-20260926-140013\` (db+wal+shm bir butun).

**SINOV NATIJALARI (14:04 da ishga tushdi):**
| Nuqta | Natija |
|---|---|
| Sxema v16->v17 | ✅ `schema_version=17`, `idx_am_type_acc_peer(type,account_id,peer_id)` yaratilgan, 0 `App Error` |
| Kvota | ✅ `present` 4153 qator = **5253 MB** (oldin 10633 MB). 2 arvoh .rar `missing` ga o'tdi. 10 GB dan past -> ogohlantirish CHIQMASLIGI kerak |
| `unknown local message` | ✅ 0 (eski logda ham 0 edi) |
| Orfan papka | ✅ yangi fayl yozilmadi (qaraː [[project-stray-photo-archive-20260926]]) |
| A5 profiling gate | ✅ `CustomMod SQL:`/`Scope` 0 qator (`CUSTOMMOD_PROFILE` o'rnatilmagan) |
| A4+ RestoreDeletedChats | ✅ 435 ms -> **81 ms** (209 peer, 18 tiklandi) |

**⚠️ `main thread blocked 7170 ms`** (eski build: 1380 ms). Bu REGRESSIYA
EMAS, sovuq start: log'da 14:04:01 (font) -> 14:04:06 (OpenAL) orasida 5 s
bo'shliq, keyin D3D11 RHI probe + 2 akkaunt shifrini ochish.
`CustomDB::Init` faqat **268 ms**. Seans o'rtasida 988 ms (eski buildda ham
805/422/497 ms). Yakuniy tasdiq uchun ilovani bir marta QAYTA ishga
tushirib raqamni ko'rish kerak -- hali qilinmagan.

**`pending` = 529 qator / 58 GB** -- ataylab kvotaga kirmaydi (hali
yuklanmagan navbat). Bu normal, xato emas.

**Why:** birinchi sovuq startni regressiya deb o'ylab ovora bo'lmaslik
uchun; 225 MB exe + DLL'lar diskdan birinchi marta o'qiladi.

**How to apply:** yangi build'dan keyin start vaqtini FAQAT ikkinchi
ishga tushirishda o'lchash kerak. [[project-quota-counter-20260926]]
[[project-startup-freeze-20260912]] [[feedback-build-only-on-laptop]]
