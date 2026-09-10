---
name: Custom Mod — Persistence holati
description: Telegram Desktop custom mod da o'chirilgan/tahrirlangan xabarlarni restartdan keyin saqlash implementatsiyasi holati
type: project
originSessionId: cda0d39a-6508-4405-a2d3-671a7ac5e532
---
# CustomMod — O'chirilgan/Tahrirlangan xabarlar persistence

## Nima qilindi (2026-05-18)

Restart dan keyin xabarlar ko'rinmay qolishi muammosi ildizdan tuzatildi.

**Ildiz sabab:** `loadDeletedMessages()` funksiyasida `isEmpty()` guard bor — history blocks bo'sh paytda chaqirilganda skip qilar edi. Restartdan keyin blocks avval bo'sh bo'ladi, shuning uchun deleted messages hech qachon inject bo'lmadi.

**Tuzatish:** `history.cpp` da server dan xabarlar yuklangandan keyin chaqiriluvchi ikki joyga hook qo'shildi:
- `addOlderSlice()` oxiri → `loadDeletedMessages()` (line ~1789)
- `addNewerSlice()` oxiri → `loadDeletedMessages()` (line ~1843)

## Arxitektura

| Komponent | Fayl | Vazifa |
|---|---|---|
| `CustomDB::SaveMessage()` | custom_db.cpp | Har bir edit oldidan backup yozadi (type='backup') |
| `CustomDB::FlushPendingWrites()` | custom_db.cpp | 100ms timer + Application destructor da flush |
| `CustomDB::LoadRestoreCache()` | custom_settings.cpp:58 | Startup da gDeletedCache ni to'ldiradi |
| `restoreFromCustomDB()` | history_item.cpp:501 | Constructor da edit tarixi va deleted state ni qaytaradi |
| `loadDeletedMessages()` | history.cpp | O'chirilgan xabarlarni lokal DB dan history ga inject qiladi |

## Backup zanjirlash mantig'i

- Har `applyEdition()` chaqiruvi `SaveMessage(this)` orqali `_text` ni saqlaydi
- `_text` har editda to'planib boradi: "v1\n\n—— TAHRIRLANDI 1 ——\nv2\n\n—— TAHRIRLANDI 2 ——\nv3"
- `GetEditHistory().last()` = to'liq zanjir → restart da shuni + server text qo'shiladi

## UI (O'zbekcha)
- O'chirilgan: `—— O'CHIRILDI ——`
- Tahrirlangan: `—— TAHRIRLANDI N ——` (N = necha marta tahrirlangan)

## Why/How to apply
**Why:** Restart da xabarlar saqlanmagan ko'rinardi, lekin aslida DB to'g'ri yozilayotgandi — faqat inject vaqti noto'g'ri edi.
**How to apply:** Keyingi o'zgarishlarda `loadDeletedMessages()` chaqiruv joylarini tekshir — blocks bo'sh bo'lganda chaqirilsa ya'ni `isEmpty()` guard skip qiladi.
