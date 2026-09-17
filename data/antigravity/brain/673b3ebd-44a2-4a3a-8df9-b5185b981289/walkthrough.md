# Walkthrough — A4+ (Startdagi 727 ms blok) va A5 (O'lchov kodini tozalash)

Ushbu hujjat tdesktop CustomMod kod bazasida amalga oshirilgan A4+ va A5 vazifalari bo'yicha hisobot va o'lchov natijalarini jamlaydi.

---

## 1. Kompyuter va Muhit
- **Hostname:** `DESKTOP-L2J53IK` (Laptop)
- **`<tdesktop>` yo'li:** `C:\TBuild\tdesktop`
- **Baza yo'li:** `C:\Users\Oybek\Pictures\customizationMainFolder\db\actioned_messages.db` (50 548 qator, 62.7 MB)

---

## 2. Vazifa A4+ — O'lchov natijalari va Tanlangan indeks yo'li

### 2.1. O'lchovlar (`actioned_messages.db` nusxasida)
`SELECT DISTINCT account_id, peer_id FROM actioned_messages WHERE type = 'deleted'`

| Holat | EXPLAIN QUERY PLAN | O'rtacha vaqt |
|---|---|---|
| **Indekssiz (avval)** | `SCAN actioned_messages USING INDEX idx_am_acc_peer_msg` (50k qator to'liq skan) | **110.17 ms** (sovuq startda 401–608 ms) |
| **Qamrovchi indeks bilan** (`idx_am_type_acc_peer`) | `SEARCH actioned_messages USING COVERING INDEX idx_am_type_acc_peer (type=?)` | **0.47 ms** (**234x tezroq**) |
| **Indeks yaratish vaqti** | `CREATE INDEX idx_am_type_acc_peer ON actioned_messages(type, account_id, peer_id)` | **64.51 ms** |
| **Pre-migration zaxira nusxasi** | 62 MB faylni nusxalash (`MaybeBackupBeforeMigration`) | **43.79 ms** |

### 2.2. Tanlangan yo'l va sababi
**Tanlov: (a) Sxema migratsiyasi v17 (`kCurrentSchemaVersion = 17`).**
- **Sababi:**
  1. Pre-migration zaxira nusxasi (44 ms) + indeks yaratish (65 ms) jami bir martalik start qotishi **~109 ms**, bu talabdagi `< ~1 s` mezonidan ancha kichik.
  2. Migratsiya orqali indeks birinchi startning eng boshida yaratilgani sababli, `RestoreDeletedChats` ham, `GetDeletedMessages` ham zarracha kechikishsiz qamrovchi indeksdan foydalanadi (fon navbatida qilinganda poyga xavfi bo'lardi).
  3. Barcha keyingi startlarda qotish 0 ms, kesh esa <1 ms da tayyor bo'ladi.

### 2.3. Asosiy oqimdan fonga ko'chirish
1. **`RestoreDeletedChats` (`custom_archive.cpp`):**
   - `GetPeersWithDeletedMessages(accountId)` so'rovi `crl::async` da fon oqimida olinadi.
   - Natija `crl::on_main(session, ...)` orqali asosiy oqimga qaytarilib, chatlarni tiklash sikli xavfsiz bajariladi.
   - Startda `RestoreDeletedChats` chaqiruvi asosiy oqimni 608 ms ga bloklamaydi.
2. **`PruneStaleActivityHistory` (`main/main_session.cpp`):**
   - Asosiy oqimdagi sinxron chaqiruv o'rniga `CustomDB::Maintenance::Enqueue("PruneStaleActivityHistory", ...)` orqali navbatga qo'yildi va fonda darhol bajariladi. Asosiy oqimdan 126 ms blok olib tashlandi.

---

## 3. Vazifa A5 — O'lchov kodini issiq yo'llardan olish

### 3.1. Profiling bayrog'i (`CustomDB::ProfilingEnabled()`)
- `qEnvironmentVariableIntValue("CUSTOMMOD_PROFILE") == 1` orqali jarayonda bir marta tekshiriladi.
- Yoqish:
  - PowerShell: `$env:CUSTOMMOD_PROFILE="1"; .\Telegram.exe`
  - CMD: `set CUSTOMMOD_PROFILE=1 && Telegram.exe`
- Standart holatda (bayroq yo'q):
  - `sqlite3_trace_v2` UMUMAN o'rnatilmaydi.
  - `PerfScope` konstruktor/destruktori bitta inline bool tekshiruvi bilan darhol qaytadi (taymer ham, mutex ham yo'q).
  - `DumpSqlProfile` va `ResetSqlProfile` hech narsa qilmaydi.

### 3.2. Qolgan `PerfScope` / `PerfNote` ro'yxati
`git grep -n "PerfScope\|PerfNote"` natijasida qolgan chaqiruvlar:
1. `custom_db.cpp:1139` -> `PerfScope perf("db:GetOriginalTextBeforeEdit");` (kam chaqiriladi, faqat tahrirlangan xabar ko'rilganda)
2. `custom_db.cpp:1600` -> `PerfScope perf("db:GetEditHistory");` (kam chaqiriladi, faqat tahrirlar tarixi ochilganda)
3. `custom_db.h:66` -> `struct PerfScope` ta'rifi (faqat `ProfilingEnabled()` da ishlaydi)
4. `custom_db.cpp:867` -> `void PerfNote(...)` (faqat `ProfilingEnabled()` da ishlaydi)

Barcha issiq yo'llardagi `PerfScope` lar (`settings:ShouldAntiDelete/Edit/Ghost`, `db:EnsurePeerCacheLoaded`, `db:IsDeletedLocally`, `db:GetGhostRead`, `item:restoreFromCustomDB`, `history:loadDeletedMessages`, `history:inboxReadTillId`, `history:lastAvailableMessage`, `history:unreadCount`, lokal `struct PerfScope`) butunlay olib tashlandi.

---

## 4. Git Commitlar (branch `Oybek`, `origin/Oybek` ga push qilindi)

1. [`4a477c8abd`](https://github.com/Oybek-M/tdesktop/commit/4a477c8abd43ea56d1d6a413c7d8b64bf7d2d975): `perf(db): add covering index on actioned_messages(type, account_id, peer_id) (v17)`
2. [`c27bdccb60`](https://github.com/Oybek-M/tdesktop/commit/c27bdccb60a8a80479ee70117c5ce21164af152d): `perf(startup): move RestoreDeletedChats DB query and PruneStaleActivityHistory to background`
3. [`6eb4b30075`](https://github.com/Oybek-M/tdesktop/commit/6eb4b300755dd7686f669a253df34b249803d9ec): `perf(profiling): guard profiling behind CUSTOMMOD_PROFILE flag and remove hot-path PerfScopes`
4. [`ee73f76bfb`](https://github.com/Oybek-M/tdesktop/commit/ee73f76bfbeda5c69738b433b7ae3424aa7e3a8e): `docs(perf): record A4+ and A5 completion in specs and plans`

Commitlarda `Co-Authored-By` yo'q. `cmake` submodule ga tegilmagan.
