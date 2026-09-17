# Reja: A4+ (Startdagi 727 ms blok) va A5 (O'lchov kodini tozalash)

Ushbu reja `tdesktop` dagi ikkita muhim unumdorlik vazifasini bajarishga qaratilgan:
1. **A4+:** Startdagi 727 ms blokni yo'qotish (`actioned_messages` uchun `(type, account_id, peer_id)` qamrovchi indeksi, `RestoreDeletedChats` ning DB so'rovini fonga olish, `PruneStaleActivityHistory` ni `Maintenance::Enqueue` orqali fonga o'tkazish).
2. **A5:** Issiq yo'llardagi `PerfScope` larni butunlay olib tashlash, SQL profayler va qolgan diagnostikani `CUSTOMMOD_PROFILE=1` bayrog'i ortiga olish.

---

## User Review Required

> [!IMPORTANT]
> - **Indeks yo'li:** Sxema migratsiyasi **v17** tanlandi. 50 548 qatorda o'lchangan natijalar:
>   - Pre-migration zaxira nusxasi (62 MB fayl nusxasi): **43.79 ms**
>   - `CREATE INDEX` vaqti: **64.51 ms**
>   - Jami bir martalik migratsiya qotishi: **~108 ms** (talabdagi `< ~1 s` mezonidan ancha tez).
>   - So'rov tezlashuvi: **110.17 ms dan 0.47 ms ga (234 barobar tezroq)**; reja `SCAN` dan `SEARCH COVERING INDEX` ga o'tdi.
>   - Barcha keyingi startlarda qotish 0 ms, kesh esa <1 ms da tayyor bo'ladi.
> - **Build qilinmaydi:** Foydalanuvchi ko'rsatmasiga binoan build agent tomonidan yurgizilmaydi; kod statik tekshiruvdan o'tkaziladi.

---

## Proposed Changes

### 1. Vazifa A4+ — Indeks va Sxema migratsiyasi (v17)

#### [MODIFY] [custom_db.h](file:///C:/TBuild/tdesktop/Telegram/SourceFiles/custom_db.h)
- `kCurrentSchemaVersion` ni `16` dan `17` ga ko'tarish.

#### [MODIFY] [custom_db.cpp](file:///C:/TBuild/tdesktop/Telegram/SourceFiles/custom_db.cpp)
- `RunMigrations()` da `version < 17` blokini qo'shish:
  ```cpp
  if (version < 17) {
      execSql("CREATE INDEX IF NOT EXISTS idx_am_type_acc_peer "
              "ON actioned_messages(type, account_id, peer_id)");
  }
  ```

---

### 2. Vazifa A4+ — Fonlashtirish (`RestoreDeletedChats` va `PruneStaleActivityHistory`)

#### [MODIFY] [custom_archive.cpp](file:///C:/TBuild/tdesktop/Telegram/SourceFiles/custom_archive.cpp)
- `#include "crl/crl.h"` qo'shish.
- `RestoreDeletedChats` ichida `GetPeersWithDeletedMessages(accountId)` ni `crl::async` orqali fon oqimida olish;
- Natijani `crl::on_main(session, [session, peers] { ... })` orqali asosiy oqimga qaytarib, mavjud siklni bajarish.

#### [MODIFY] [main_session.cpp](file:///C:/TBuild/tdesktop/Telegram/SourceFiles/main/main_session.cpp)
- `chatsListLoadedEvents` dagi `PruneStaleActivityHistory` ni `CustomDB::Maintenance::Enqueue("PruneStaleActivityHistory", [] { CustomDB::PruneStaleActivityHistory(); });` ga o'tkazish.
- Izohni haqiqiy o'lchovga (126 ms) moslash.

---

### 3. Vazifa A5 — O'lchov kodini issiq yo'llardan olish va bayroq ortiga yashirish

#### [MODIFY] [custom_db.h](file:///C:/TBuild/tdesktop/Telegram/SourceFiles/custom_db.h)
- `ProfilingEnabled()` inline funksiyasini qo'shish (`qEnvironmentVariableIntValue("CUSTOMMOD_PROFILE") == 1`).
- `PerfScope` konstruktor va destruktorida `if (ProfilingEnabled())` tekshiruvini kiritish.

#### [MODIFY] [custom_db.cpp](file:///C:/TBuild/tdesktop/Telegram/SourceFiles/custom_db.cpp)
- `Init()` da `sqlite3_trace_v2` ni faqat `if (ProfilingEnabled())` bo'lganda o'rnatish.
- `DumpSqlProfile()`, `ResetSqlProfile()`, `PerfNote()` larni `if (!ProfilingEnabled()) return;` bilan himoyalash.
- `db:EnsurePeerCacheLoaded`, `db:IsDeletedLocally`, `db:GetGhostRead` dagi `PerfScope` larni butunlay olib tashlash.
- Qoladiganlar: `db:GetOriginalTextBeforeEdit`, `db:GetEditHistory` (faqat profiling yoqilganda ishlaydi).

#### [MODIFY] [custom_settings.cpp](file:///C:/TBuild/tdesktop/Telegram/SourceFiles/custom_settings.cpp)
- `ShouldAntiDelete`, `ShouldAntiEdit`, `ShouldGhost` dagi `PerfScope` larni butunlay olib tashlash.

#### [MODIFY] [history.cpp](file:///C:/TBuild/tdesktop/Telegram/SourceFiles/history/history.cpp)
- `#include <QtCore/QElapsedTimer>` ni olib tashlash.
- `history:loadDeletedMessages`, `history:inboxReadTillId`, `history:lastAvailableMessage`, `history:unreadCount` dagi `PerfScope` larni butunlay olib tashlash.
- `loadDeletedMessages` ichidagi lokal `struct PerfScope` ni olib tashlash.

#### [MODIFY] [history_item.cpp](file:///C:/TBuild/tdesktop/Telegram/SourceFiles/history/history_item.cpp)
- `restoreFromCustomDB` dagi `item:restoreFromCustomDB` `PerfScope` ini butunlay olib tashlash.

---

### 4. Hujjatlarni yangilash va Commitlar

#### [MODIFY] [2026-09-12-startup-freeze-diagnosis.md](file:///C:/TBuild/tdesktop/docs/superpowers/specs/2026-09-12-startup-freeze-diagnosis.md)
- §9 ni yangilash: A4+ va A5 yakunlari, profiling qanday yoqilishi.

#### [MODIFY] [2026-09-13-peak-performance-and-stability-plan.md](file:///C:/TBuild/tdesktop/docs/superpowers/plans/2026-09-13-peak-performance-and-stability-plan.md)
- A4+/A5 bandlarini belgilash: "KOD TAYYOR, build kutmoqda".

#### [MODIFY] [PROJECTS.md](file:///C:/TBuild/tdesktop/docs/superpowers/PROJECTS.md)
- Keyingi qadamlarni yangilash.

---

## Verification Plan

### Automated / Static Analysis
- `git grep -n "PerfScope\|PerfNote"` orqali qolgan barcha nuqtalarni tekshirish va ro'yxatlash.
- `git diff` orqali barcha include'lar, o'zgaruvchilar va sintaksis tozaligini sinchiklab tekshirish.
- `cmake` submodule ga tegilmaganini tasdiqlash.

### Foydalanuvchi tekshiradigan kutilgan log
- Startda `main thread blocked` faqat oyna yaratilishi (~1.5 s), `RestoreDeletedChats`/`PruneStaleActivityHistory` dan keyingi ~727 ms blok YO'Q;
- `CustomMod Scope` / `CustomMod SQL` jadvallari log'da YO'Q (profiling o'chiq);
- `CUSTOMMOD_PROFILE=1` bilan ishga tushirilsa jadvallar yana chiqadi.
