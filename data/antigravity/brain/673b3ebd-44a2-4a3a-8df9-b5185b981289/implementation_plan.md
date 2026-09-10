# SQLite Multi-Account DB Isolation Implementation Plan

Ushbu reja 12 ta akkaunt bitta SQLite bazaga yozganda ma'lumot aralashib ketayotgan xatoni tuzatish (akkaunt izolyatsiyasi) va media placeholder'lariga oid bir nechta muammolarni hal qilishga qaratilgan.

## User Review Required

Ushbu o'zgarishlar loyihadagi muhim ma'lumotlar ustida amallar bajaradi. Quyidagi holatlar e'tiborga olinishi lozim:
- **Sxema v10 migratsiyasi:** `account_id` ustuni qo'shilgan va migratsiyalar oxirgi commit'da allaqachon bajarilgan. Biz ma'lumotlarni o'chirmasdan, faqat `account_id` bo'yicha filtrlaymiz hamda eski `account_id = 0` yozuvlarini retroaktiv qo'llab-quvvatlaymiz.
- **Faollik tarixi (`activity_history`):** Ushbu jadval qasddan akkauntlar bo'yicha ajratilmaydi (spec §0.13). Faqat provenans uchun `account_id` yoziladi, lekin o'qishda barcha akkauntlar ma'lumotlari birlashtirilgan holda o'qiladi.

## Open Questions

Hozircha hech qanday ochiq savollar yo'q. Rejada barcha talablar aniq belgilangan.

## Proposed Changes

### Component: Database Access (`CustomDB`)

#### [MODIFY] [custom_db.cpp](file:///C:/TBuild/tdesktop/Telegram/SourceFiles/custom_db.cpp)
Quyidagi funksiyalar tanasini `QString peerId` o'rniga `PeerKey key` parametrlaridan foydalanadigan qilib va `account_id` ni hisobga oladigan qilib yangilaymiz:
- `CacheMessageText`: `account_id` bind qilinadi.
- `GetCachedText` va `GetCachedTextAndDate`: `AND account_id IN (0, ?)` qo'shiladi.
- `RecordBackgroundEdit`: `key` uzatiladi, keshlar `key` bo'yicha yangilanadi.
- `UpsertMediaIndex`: `account_id` bind qilinadi hamda `ON CONFLICT` da to'g'ri yangilanadi.
- `SetMediaIndexStatus` va `HasPresentMediaIndexEntry`: `AND account_id IN (0, ?)` qo'shiladi.
- `PermanentlyDeleteMessage`: SQLite o'chirishda va in-memory keshdan o'chirishda `key` ishlatiladi.
- `ScheduleUserDelete`, `IsUserDeletePending`, `ClearUserDeletePending`: `gUserDeletePending` keshini `Pair<PeerKey, msgId>` bo'yicha ishlatadi.
- `SaveActivityHistoryEntry`: `account_id` ustuniga `key.accountId` yozadi, lekin o'qish funksiyalariga tegmaydi.
- `GetPeersWithDeletedMessages`: faqat berilgan `accountId` (va 0) ga tegishli peer'larni qaytaradi.

---

### Component: Call Sites (Task 3.3)

Header imzolari o'zgargani sababli loyiha bo'yicha chaqiruv joylarini to'g'rilaymiz.
Fayllar ro'yxati:
- `Telegram/SourceFiles/data/data_session.cpp`
- `Telegram/SourceFiles/history/history_item.cpp`
- `Telegram/SourceFiles/history/history.cpp`
- `Telegram/SourceFiles/history/view/history_view_element.cpp`
- `Telegram/SourceFiles/data/data_histories.cpp`
- `Telegram/SourceFiles/data/data_document.cpp`
- `Telegram/SourceFiles/apiwrap.cpp`
- `Telegram/SourceFiles/custom_archive.cpp`
- `Telegram/SourceFiles/custom_activity_history.cpp`
- `Telegram/SourceFiles/main/main_session.cpp`
- `Telegram/SourceFiles/custom_mod_window.cpp` (bu yerda joriy faol sessiyani ishlatishni alohida ko'rib chiqamiz)

---

### Component: ID Range Checks (Task 4)

#### [MODIFY] [history.cpp](file:///C:/TBuild/tdesktop/Telegram/SourceFiles/history/history.cpp)
- `loadDeletedMessages` da server xabarlaridan eng kichik ID va uning sanasini hisoblaymiz.
- Agar `msg.accountId == 0` bo'lib, uning ID'si serverdagi eng kichik ID'dan kichik, lekin sanasi kechroq bo'lsa, u boshqa akkauntning ID fazosiga tegishli deb hisoblanib, ko'rsatish chetlab o'tiladi.
- `DeletedMessage` struct'iga `qint64 accountId` qo'shib, `GetDeletedMessages` dan qaytaramiz.

---

### Component: Media Placeholder Binding (Task 5)

#### [MODIFY] [history.cpp](file:///C:/TBuild/tdesktop/Telegram/SourceFiles/history/history.cpp)
- `loadDeletedMessages` da media fayli diskda yoki arxivda borligini tekshiramiz.
- Agar fayl mavjud bo'lsa, `owner().document(...)` yordamida `DocumentData` yaratib, unga `setLocation(...)` beramiz va `item->setMedia(...)` orqali placeholder'ga biriktiramiz.
- Matnda fayl nomi ko'rsatiladi.

---

### Component: Media Relative Path & Scope (Task 6)

#### [MODIFY] [custom_db.cpp](file:///C:/TBuild/tdesktop/Telegram/SourceFiles/custom_db.cpp)
- `MarkDeleted()` da `mediaPath` agar `ArchiveRoot()` bilan boshlansa, uni nisbiy qilib bazaga saqlaymiz.
- O'qishda esa arxiv root yo'li bilan birlashtirib qaytaramiz.
- Migratsiyada eski absolyut yo'llarni nisbiyga almashtirish so'rovi `ArchiveRoot()` dan dinamik olinadigan qilinadi.

#### [MODIFY] [data_session.cpp](file:///C:/TBuild/tdesktop/Telegram/SourceFiles/data/data_session.cpp)
- `processMessagesDeleted` da xabar xotirada bo'lmasa, `GetArchivedMediaPath` orqali arxivdagi media yo'lini topib, uni `MarkDeleted()` ga uzatamiz.

---

## Verification Plan

### Automated Tests
- Loyiha to'liq build qilinadi (Task 7 ga binoan build boshlashdan oldin userdan ruxsat so'raladi).

### Manual Verification
- SQLite bazada tekshiruv so'rovlarini ishga tushirish:
  1. `SELECT COUNT(*) FROM actioned_messages WHERE account_id = 0 AND timestamp > date('now');` (kutilgan: 0)
  2. `SELECT COUNT(*) FROM actioned_messages WHERE media_path LIKE 'C:/%' OR media_path LIKE '/%';` (kutilgan: 0)
  3. `SELECT COUNT(*) FROM media_index WHERE account_id = 0 AND archived_at > date('now');` (kutilgan: 0)
- Akam chatini ochib, "(media xabar)" arvohlari yo'qolganini ko'rish.
- Ikki akkaunt bo'ylab alohida va to'g'ri o'chirilgan xabarlar chiqayotganini tekshirish.
- Faollik tarixi ikkala akkauntda ham bir xil, to'liq ekanligini ko'rish.
- `STATUS.md` faylida sxema v10 ga yangilanganini tekshirish.
