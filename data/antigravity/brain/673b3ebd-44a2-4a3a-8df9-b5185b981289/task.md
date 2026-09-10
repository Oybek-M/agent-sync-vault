# Multi-Account DB Isolation Task List

- [x] **Vazifa 3: Yozish yo'llari va Keshlar**
  - [x] **3.1** `custom_db.cpp` dagi qolgan funksiyalar tanasini `PeerKey` ga moslashtirish:
    - [x] `CacheMessageText`
    - [x] `GetCachedText`
    - [x] `GetCachedTextAndDate`
    - [x] `RecordBackgroundEdit`
    - [x] `UpsertMediaIndex`
    - [x] `SetMediaIndexStatus`
    - [x] `HasPresentMediaIndexEntry`
    - [x] `PermanentlyDeleteMessage`
    - [x] `ScheduleUserDelete`
    - [x] `IsUserDeletePending`
    - [x] `ClearUserDeletePending`
    - [x] `SaveActivityHistoryEntry`
    - [x] `GetPeersWithDeletedMessages`
  - [x] **3.2** Kompilyatsiya xatolarini tuzatish (chaqiruv joylari - ~90 ta joy):
    - [x] `data/data_session.cpp`
    - [x] `history/history_item.cpp`
    - [x] `history/history.cpp`
    - [x] `history/view/history_view_element.cpp`
    - [x] `data/data_histories.cpp`
    - [x] `data/data_document.cpp`
    - [x] `apiwrap.cpp`
    - [x] `custom_archive.cpp`
    - [x] `custom_activity_history.cpp`
    - [x] `main/main_session.cpp`
    - [x] `custom_mod_window.cpp` (sessiyasiz holatlarni alohida ko'rib chiqish)
  - [x] **3.3** Commit: `feat: CustomDB yozish/oqish yollari akkauntga boglandi`
 
- [x] **Vazifa 4: Eski yozuvlar uchun ID-diapazon tekshiruvi**
  - [x] **4.1** `loadDeletedMessages` da server xabarlaridan eng kichik ID va uning sanasini hisoblash
  - [x] **4.2** Siklda `accountId == 0` va ID-diapazon tekshiruvini qo'shish
  - [x] **4.3** `DeletedMessage` struct'iga `accountId` qo'shish va `GetDeletedMessages` da to'ldirish
  - [x] **4.4** Commit: `fix: eski yozuvlar uchun ID-diapazon tekshiruvi`

- [x] **Vazifa 5: Media №1 — saqlangan faylni placeholder'ga biriktirish**
  - [x] **5.1** `loadDeletedMessages` da media fayli yo'lini topish
  - [x] **5.2** Lokal fayl uchun `DocumentData` yaratish va `setLocation(...)` chaqirib, `item->setMedia(...)` qilish
  - [x] **5.3** Fayl nomi va placeholder matnini to'g'rilash
  - [x] **5.4** Commit: `fix: saqlangan media placeholder da korsatiladi`

- [x] **Vazifa 6: Media №2 va №3 — Nisbiy yo'l va Qamrov**
  - [x] **6.1** `MarkDeleted()` da `mediaPath` ni nisbiy qilish va o'qishda root bilan birlashtirish. Dinamik replace migratsiyasini qo'shish.
  - [x] **6.2** `processMessagesDeleted()` da arxivdagi media yo'lini topib `MarkDeleted()` ga berish.
  - [x] **6.3** Commit: `fix: media_path nisbiy + xotirada yoq xabarlar uchun qamrov`

- [/] **Vazifa 7: Build va tekshirish**
  - [ ] **7.1** Foydalanuvchidan build uchun ruxsat so'rash.
  - [ ] **7.2** Build qilish va kompilyatsiya xatolarini tuzatish.
  - [ ] **7.3** SQL so'rovlar bilan bazani tekshirish.
  - [ ] **7.4** Qo'lda sinov: Akam chatini tekshirish.
  - [ ] **7.5** Faollik tarixi ikkala akkauntda bir xilligini tekshirish.
  - [ ] **7.6** `STATUS.md` faylini sxema v10 ga yangilash va commit qilish.
