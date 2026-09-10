---
name: project-db-corruption-20260827
description: "2026-08-27 baza buzilishi: EnsureArchiveLayout begona WAL/SHM ni ko'chirib bazani buzgan. Tuzatildi, ma'lumot tiklandi."
metadata:
  type: project
---

**Nuqson (custom_settings.cpp, EnsureArchiveLayout):** `actioned_messages.db`, `-wal`, `-shm` uchta fayl AppData'dan arxivga ko'chirilganda "manba bor VA maqsad yo'q" sharti HAR BIRI uchun mustaqil tekshirilardi. SQLite toza yopilishda `-wal`/`-shm` ni o'chiradi → keyingi startda maqsadda ular yo'q → AppData'dagi BOSHQA bazaga tegishli eski WAL jonli baza yoniga ko'chib o'tardi → SQLite uni qo'llab bazani buzardi.

**Zarar:** 62 MB → 700 KB, `media_index` jadvali yo'qoldi, 272 181 faollik yozuvi o'qib bo'lmas holga keldi. Sxema v9 da qolgan — ya'ni **v10 migratsiyasi aybdor emas edi** (dastlabki taxminim noto'g'ri chiqdi).

**Tiklandi** `.bak-20260826-163059` dan (272 181 faollik yozuvi, 26 700 arxiv xabari, `integrity_check: ok`). Buzilgan fayldan 864 ta yangi yozuv birlashtirildi.

**Tuzatish (commit `2ff5180c03`):** ko'chirish qarori faqat asosiy fayl bo'yicha bir marta; maqsadda baza bo'lsa eski WAL/SHM ko'chirilmaydi, o'chiriladi. Qo'shimcha: migratsiyadan oldin avtomatik `.premigrate-vN-<sana>.bak` nusxa. Shuningdek `kCurrentSchemaVersion` 11 dan 10 ga qaytarildi (v11 Track C sync jadvallari uchun band).

**Karantindagi fayllar (o'chirilmasin, dalil):**
`AppData/Roaming/TelegramDesktop/CustomMod/QUARANTINE-actioned_messages.db.20260827`,
`Pictures/customizationMainFolder/db/CORRUPT-20260827-1629.db`

Bog'liq: [[project_account_isolation_v10]]
