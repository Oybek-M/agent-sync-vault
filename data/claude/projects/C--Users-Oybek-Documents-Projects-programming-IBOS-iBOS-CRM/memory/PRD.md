# iBOS CRM — Product Requirements Document

_Last updated: 2026-04-11_
**✅ Production: Deploy muvaffaqiyatli — `crm.ibos.uz` ishlayapti (2026-04-06/11)**

---

## Loyiha haqida

**iBOS CRM** — ta'lim markazi uchun boshqaruv tizimi. Guruhlar, darslar, vazifalar, davomat va to'lovlarni yagona platformada boshqarish.

| Layer     | Stack                                          |
|-----------|------------------------------------------------|
| Backend   | .NET 8, EF Core, PostgreSQL, JWT, AutoMapper   |
| Frontend  | Vue 3 + Vite + TypeScript + Element Plus       |
| Auth      | JWT Bearer, 30-min token (Developer role)      |
| Files     | Local filesystem, path stored in DB            |

**Role hierarchy (yuqoridan pastga):**
Developer > CEO > SuperAdmin > Admin > Teacher > SupportTeacher > Student > Parent

---

## ✅ Bajarilgan Funksionallik

### Auth
- JWT login, role-based access policies
- Token expiry → localStorage clear → redirect to login
- Profile picture upload (self or Admin+)

### Users
- CRUD: create, list (paginated), edit, delete
- Role-based list filtering (Admin+ → all; Teacher/ST → own; Student → self)
- Parent-Student many-to-many linking (`user_parent_student` join table)
- Profile page (`/profile`) with avatar upload
- `DateOfBirth` UTC normalization (AutoMapper + AppDbContext)

### Groups (LGroup + LGroupRoute)
- LGroupRoute (kurs turi) CRUD
- LGroup (guruh) CRUD with teacher assignment
- Role-based filtering: Teacher/ST → own groups; Student → enrolled groups
- Pagination with predicate override (`LGroupPaginationRepository`)

### Lessons (LessonSession)
- CRUD: IsExam, HasHomework, StartTime/EndTime, RecordingUrl, HomeworkAttachment
- Sortable/filterable list (Date, Topic, Group, Teacher, Type, Homework)
- Attendance management per session
- HomeWork auto-created for all group students when `HasHomework=true`
- Deadline validation: deadline >= session EndTime (frontend + backend)
- File upload: homework attachment (Teacher), stored path in DB

### HomeWork
- Auto-created on `HasHomework=true` session save
- **Status flow:** `Assigned` → `Submitted` / `Late` → `Resubmitted` → `Graded` | `Returned` (teacher qaytaradi)
- Student: submit text + file (20MB, blocked: `.exe .bat .sh .cmd .ps1 .msi .vbs .scr`)
- `SubmissionMaxCount` — session-level `ReSubmissionMaxCount` dan ko'chiriladi (create + update, mavjud HW lar ham)
- Teacher: grade (score + feedback) | return (feedback, deadline bypass)
- Returned/Graded → student deadline bypass bilan qayta topshira oladi
- `HomeWorkStatus` enum: `Assigned=0, Submitted=1, Late=2, Graded=3, Resubmitted=4, Returned=5`

### Files
- `POST /api/Files/lesson-session-homework/{id}` — homework attachment
- `POST /api/Files/homework-submission/{id}` — student submission
- `POST /api/Files/profile-picture/{id}` — profile photo
- `GET /api/Files/download` — file download
- `DELETE /api/Files` — file delete (after DB update success, never before)

### RBAC (Role-Based Access Control)
- Service-layer filtering for GetAll / GetPaged on all major entities
- Permission guards on all create/edit/delete UI actions
- Parent: view own children's data; Student: view own data only
- Parent Dashboard: real API (`/Users/me/children`)

---

## ✅ Payment System — Bajarildi (2026-03-25)

- [x] Backend entity/service (PaymentService, MonthlyPaymentService, PaymentRepository)
- [x] PaymentList: jadval, filter (sana, talaba, guruh, tur), pagination
- [x] PaymentCreate/Edit: dialog forma (talaba select, guruh, summa, tur, sana)
- [x] Statistika kartochkalari (jami, naqd, karta)
- [x] Student: o'z to'lovlarini ko'rish (role-filtered, UserDetail)
- [x] Role-based guards: Admin+ yarataoladi, Student/Parent faqat o'zini ko'radi
- [x] Monthly Payment: generate, accept, cancel, regenerate, auto-accept
- [x] **PaymentList ajratildi:** asosiy jadval = Cash/Card/Online; alohida bo'lim = Tasdiqlangan oylik to'lovlar
- [x] **EF Core tracking fix:** `Repository.Update` → `Entry.State = Modified` (BUG-18)
- [x] **UserDetail nav fix:** `watch(() => route.params.id, ...)` (BUG-19)

### Payment qolgan yaxshilanishlar (Future)
- [ ] Qarzdorlar ro'yxati (balance < 0 bo'lgan studentlar)
- [ ] Monthly payment auto-scheduler (CRON job)
- [ ] Payment history export to Excel/PDF

## ✅ Priority 1 — Bajarildi (2026-03-26)

### AuditLog Frontend UI ✅
- [x] `AuditLogList.vue` — `/settings/audit-logs` (DeveloperOnly)
- [x] Filter: Action, EntityType, UserId, IsSuccess, sana oralig'i, IpAddress
- [x] Expandable row: OldValues / NewValues JSON ko'rinishi + ErrorMessage
- [x] Cleanup button (eski loglarni tozalash, keepDays input bilan)
- [x] `auditLogs.ts` API — backend bilan moslash (POST /search, DELETE /cleanup)

### SystemSettings Frontend UI ✅
- [x] `SystemSettings.vue` — `/settings/system-settings` (Developer/SuperAdmin)
- [x] Jadval: Key, Value, Description, Category + inline edit
- [x] Yangi sozlama qo'shish dialogi (Key/Value required)
- [x] Clear cache tugmasi + ElMessageBox confirm
- [x] `systemSettings.ts` API yaratish (getAll, create, update, delete, clearCache)

### Telegram Commands Backend ✅
- [x] `TelegramCommandService.cs` — `/backup`, `/status`, `/help` komandalar
- [x] `TelegramWebhookController.cs` — `POST /api/Telegram/webhook?secretToken=xxx`
- [x] `/backup` → manual backup yaratib Telegram ga yuborish
- [x] `/status` → server statistikasi (userlar, guruhlar, to'lovlar, uptime)
- [x] appsettings.json — `WebhookToken` qo'shish

### Frontend Settings Infratuzilma ✅
- [x] Router: `/settings/audit-logs`, `/settings/system-settings`
- [x] `menu.ts` — Settings children qo'shish (AuditLogs, SystemSettings)
- [x] `AppSidebar` — `/settings/audit-logs`, `/settings/system-settings` activeMenu
- [x] i18n kalitlar: `auditLog.*` (28 kalit), `setting.*` (22 kalit), `page.*`, `menu.*`

## ✅ Priority 2 — Bajarildi (2026-03-27)

### SystemSettings UI Yaxshilanishi ✅
- [x] Category ustun fix: AutoMapper `Group` → `Category` explicit mapping
- [x] By-category filter fix (bir xil root cause)
- [x] Multi-field inline edit: Value, Category, Key, Description
- [x] Key o'zgartirishda alohida confirm dialog
- [x] Barcha `ElMessageBox` — `customClass: 'compact-msgbox'` (ixcham dialog)
- [x] `UpdateSystemSettingDto` ga `Key`, `Category` maydonlari qo'shildi
- [x] i18n: `setting.keyChangeTitle`, `setting.keyChangeConfirmMsg`

### SystemSettings Runtime Config ✅
Barcha backend servislar appsettings.json o'rniga SystemSettings DB dan o'qiydi:
- [x] `TelegramBotService` — `telegram.bot.token`, `telegram.admin.chat.id` (UI dan boshqariladi)
- [x] `AuthService` — `jwt.lifetime.{roleLowerCase}` per-role token muddati
- [x] `SoftDeleteCleanupService` — `softdelete.retention.days`
- [x] `SoftDeleteCleanupWorker` — `softdelete.cleanup.interval.hours` (dinamik)
- [x] `DatabaseBackupWorker` — retention days + telegram flags (barcha sozlamalar runtime)
- [x] Migration: `AddTelegramBotSettings` (ID 31-32, IsSensitive=true) — qo'llandi

## ✅ Dashboard + AppSidebar Redesign — Bajarildi (2026-03-29)

### Dashboard Role-Based API ✅
- [x] Backend: `TeacherDashboardDto`, `StudentDashboardDto`, `ParentDashboardDto` — yangi DTOlar
- [x] `IDashboardService` + `DashboardService` — 3 yangi metod (`GetTeacherDashboard`, `GetStudentDashboard`, `GetParentDashboard`)
- [x] `DashboardController` — `/teacher`, `/student`, `/parent` endpointlar
- [x] `TeacherDashboard.vue` — real `/Dashboard/teacher` API bilan qayta yozildi
- [x] `StudentDashboard.vue` — real `/Dashboard/student` API, mock data va ECharts olib tashlandi
- [x] `ParentDashboard.vue` — real `/Dashboard/parent` API, child selector, selectedChild computed
- [x] `AdminDashboard.vue` — real `/Dashboard/overview` API bilan ishlaydi
- [x] `dashboard.ts` API — `getTeacherDashboard`, `getStudentDashboard`, `getParentDashboard` metodlar

### AppSidebar AdminKit Redesign ✅
- [x] `el-menu` → custom HTML nav (to'liq vizual nazorat)
- [x] `SECTION_MAP` + `menuWithHeaders` — bo'lim sarlavhalari (ASOSIY, BOSHQARUV, MOLIYA, TA'LIM, TIZIM)
- [x] Collapsed: `el-tooltip` + `el-popover` (submenu popup)
- [x] Expanded: accordion `<Transition>` smooth open/close
- [x] **Auto-close submenu**: route o'zgarganda faqat faol group ochiq qoladi
- [x] **Ranglar**: `#22c55e` yashil (iBOS logo rangi), dark `#1a1a1a` neytral qora fon
- [x] **Mobile fix**: sidebar z-index 1001 > overlay z-index 999 — kliklar endi ishlaydi
- [x] i18n: `menu.section.*` 5 ta kalit (uz/en/ru)

## ✅ UI/UX & i18n Yaxshilanishlari — Bajarildi (2026-03-28)

- [x] **TD-02 fix:** `FluentValidation.ValidationException` → 400 Bad Request (ExceptionHandleMiddleware)
- [x] **Global dark mode CSS:** main.css da dropdown, dialog, message box, select, pagination, popover, tag, loading overlay — barchasi dark mode overrides
- [x] **compact-msgbox CSS:** `width: 400px`, reduced padding — SystemSettings dialoglari uchun
- [x] **HomeworkList:** `Returned` badge — `warning` (yellow) o'rniga `''` (default gray) — `Submitted` dan farqlash uchun
- [x] **HomeworkDetail:** `Returned` badge fix (xuddi shu)
- [x] **StudentDashboard:** `getHomeworkStatusLabel()` funksiyasi — `{{ homework.status }}` raw o'rniga i18n tarjimalari
- [x] **TeacherDashboard:** `getLessonStatusLabel()` — `{{ lesson.status }}` o'rniga i18n tarjimalari + yangi i18n kalitlar
- [x] **GroupLessons.vue:** Barcha hardcoded English → i18n, `useI18n` import, `getLessonStatusLabel()` qo'shildi
- [x] **i18n:** `lesson.statusScheduled/InProgress/Completed/Cancelled`, `common.startDate`, `common.endDate`, `common.more` kalitlari qo'shildi
- [x] **AppSidebar:** collapsed sub-menu icon centering fix, dark mode popup hover

## ✅ Responsive Fix — Bajarildi (2026-03-30)

- [x] **GroupRouteList** — mobile: level, isActive → `v-if="!isMobile"`; actionsColumnWidth 144px
- [x] **GroupList** — mobile: groupRouteName, lessonStartTime, groupStatus → `v-if="!isMobile"`; 144px
- [x] **UserList** — mobile: phoneNumber, email, isActive → `v-if="!isMobile"`; actionsColumnWidth 144px
- [x] **LessonList** — mobile: group, teacher, attendance, homework → `v-if="!isMobile"`; 144px
- [x] **HomeworkList** — mobile: student, group, lesson, score, submissions → `v-if="!isMobile"`; tablet filter label-position fix
- [x] **PaymentList** — fixed right column transparent background fix (light + dark mode)

## ✅ Dashboard Analytics & Responsive — Bajarildi (2026-03-30/31)

### Analytics yaxshilanishlari (2026-03-30):
- [x] **PascalCase fix** — 4 dashboard: `overview.TotalRevenueAllTime/TotalStudents/ActiveGroups/RevenueThisMonth`
- [x] **hasTrend fix** — `series.some(p=>p.Count>0)` olib tashlandi; "Bugun" filtri bo'sh grafikni ham ko'rsatadi
- [x] **Multi-language charts** — `roleLabels/genderLabels/actionLabels/monthsShort` computed, 30+ yangi i18n kalitlar
- [x] **Dark/Light mode** — `MutationObserver` + `themeColors` computed; barcha 12 chart avtomatik rang o'zgartiradi
- [x] **Education tab responsive** — `:sm="4"` → `:sm="8" :md="4"`; StatCard tablet 992px breakpoint

### StatCard responsive fix (2026-03-31):
- [x] **Grid** — `:xs="12" :sm="6"` → `:xs="12" :sm="12" :md="6"` (4 dashboard); tablet da 2x2 layout
- [x] **Mobile overflow** — el-card body padding 10px; icon 36px; stat-value 14px + `overflow-wrap: anywhere`
- [x] **row-gap** — `row-gap: 16px` `.stats-row` da; wrap bo'lganda vertikal bo'shliq

---

## ✅ Role-Based Access Fixes — Bajarildi (2026-04-02)

### DashboardController Auth Fix ✅
- [x] **BUG-25:** Class-level `[Authorize(Policy = "SuperAdminOrHigher")]` kumulativ muammo → Teacher/Student/Parent 403 olardi
- [x] Class → `[Authorize]`; har admin endpoint uchun alohida `[Authorize(Policy = "SuperAdminOrHigher")]`
- [x] Teacher/SupportTeacher `/Dashboard/teacher` → ishlaydi ✓
- [x] Student `/Dashboard/student` → ishlaydi ✓
- [x] Parent `/Dashboard/parent` → ishlaydi ✓

### PaymentList Developer-Only Stats ✅
- [x] **BUG-26:** Non-Developer rollar uchun stats API 403 → "permission" xabari chiqardi
- [x] Stats cards `v-if="isDeveloper"` — yashirildi
- [x] `loadStatistics()` faqat `isDeveloper.value` holatda chaqiriladi

### Teacher/SupportTeacher Lesson + Homework Auto-Filter ✅
- [x] **BUG-27:** Teacher/SupportTeacher barcha lesson/homework ko'rardi
- [x] `LessonList.vue` — `isTeacherLevel` → `teacherIds = [userId]` auto-filter
- [x] `HomeworkList.vue` — `isTeacherLevel` → `teacherId = userId` auto-filter

---

## 🔲 Keyingi Sessiya Features (Planned 2026-04-11)

---

### 🟠 FEAT-50 — Backup Management UI + Telegram Bot (Keyingi sessiya)
_Taxminiy davomiylik: 2–3 sessiya_

#### Maqsad
Developer rol uchun barcha backup fayllarni to'liq boshqarish: ko'rish, qidirish, filter, sort, yaratish, tahrirlash, o'chirish, yuklab olish. Xuddi shu amallar Telegram BOT orqali ham bajarilishi mumkin bo'lsin.

---

#### Backend — Arxitektura va Endpointlar

**Yangi entity: `BackupRecord`**
```csharp
public class BackupRecord
{
    public Guid Id { get; set; }
    public string FileName { get; set; }       // disk dagi fayl nomi
    public string FilePath { get; set; }       // to'liq disk yo'li
    public long FileSizeBytes { get; set; }    // bayt
    public BackupType BackupType { get; set; } // Daily/Weekly/Monthly/Manual
    public DateTime CreatedDate { get; set; }  // UTC
    public string? CustomName { get; set; }    // foydalanuvchi bergan nom
    public bool IsManual { get; set; }         // worker emas, user yaratgan
}

public enum BackupType { Daily, Weekly, Monthly, Manual }
```

**Fayllar:**
- `iBOS_Back.Domain/Entities/Backups/BackupRecord.cs`
- `iBOS_Back.Domain/Enums/Backups/BackupType.cs`
- `iBOS_Back.Data/Repositories/Backups/BackupRepository.cs`
- `iBOS_Back.Service/Services/Backups/BackupService.cs`
- `iBOS_Back/Controllers/BackupsController.cs`
- Migration: `AddBackupRecordTable`

**Endpointlar (`[Authorize(Policy="DeveloperOnly")]`):**
```
GET    /api/Backups                        — ro'yxat (page, pageSize, search, backupType, sortBy, sortAsc)
POST   /api/Backups/create                 — manual yaratish
PUT    /api/Backups/{id}                   — metadata tahrirlash (CustomName, CreatedDate)
DELETE /api/Backups/{id}                   — o'chirish (disk + DB)
GET    /api/Backups/{id}/download          — stream download
GET    /api/Backups/disk-scan              — diskdagi fayllarni DB bilan sinxronlashtirish
```

**BackupService metodlari:**
- `GetPagedAsync(page, pageSize, search, backupType, sortBy, sortAsc)` — paginated list
- `CreateManualBackupAsync(backupType, customName?, customDate?)` — `DatabaseBackupWorker` logikasini qayta ishlatadi
- `UpdateMetadataAsync(id, customName?, customDate?)` — faqat metadata (fayl o'zgartirilmaydi)
- `DeleteBackupAsync(id)` — disk + DB (fayl mavjud bo'lmasa ham xato bermasin — graceful)
- `GetDownloadStreamAsync(id)` — `FileStream` qaytaradi
- `SyncDiskToDbAsync()` — diskdagi fayllarni skanerlaydi, DB da yo'qlarini qo'shadi

**`DatabaseBackupWorker` o'zgarishi:**
- Backup yaratganda `BackupRepository.AddAsync(backupRecord)` chaqiriladi
- Retention cleanup da o'chirilgan fayllar uchun DB record ham o'chiriladi

---

#### Oldindan Tahlil — Potensial Bug va Muammolar

| # | Muammo | Yechim |
|---|--------|--------|
| B1 | Race condition: Worker backup yaratayotganda user ham yaratmoqchi | `SemaphoreSlim(1,1)` — `BackupService` da static lock |
| B2 | Large file download (100MB+): memory ga yuklanishi | `FileStream` + `Response.EnableBuffering()` off; chunked streaming |
| B3 | Path traversal: `/download` endpoint da `../` injection | `Path.GetFullPath()` + allowed directory prefix tekshirish |
| B4 | Disk da fayl bor, DB da yo'q | `GET /disk-scan` — sinxronlashtirish; download da graceful 404+log |
| B5 | DB da record bor, diskda fayl yo'q | Download/delete da `FileNotFoundException` → 404 + DB record o'chirish |
| B6 | Manual backup limit: disk to'lib qolishi | Config: `backup.manual.max.count` SystemSettings da (default 20); exceed bo'lsa xato |
| B7 | Edit metadata: retention worker nomi bo'yicha fayl topsa noto'g'ri ishlashi | Frontend va backend da **ogohlantirish**: "Metadata o'zgartirilsa backup tizimi noto'g'ri ishlashi mumkin" |
| B8 | Concurrent delete: worker + manual | `SemaphoreSlim` yoki `try-catch(IOException)` graceful |
| B9 | CustomDate UTC mismatch | `DateTime.SpecifyKind(customDate, DateTimeKind.Utc)` majburiy |
| B10 | Download controller `FileStream` yopilmasa | `using` yoki `FileStreamResult` (ASP.NET avtomatik yopadi) |

---

#### Frontend — `BackupList.vue`

**Yo'l:** `src/views/settings/BackupList.vue`
**Route:** `/settings/backups` (roles: `['Developer']`)
**Sidebar:** System bo'limida "Deleted Items" dan keyin

**UI Elementlar:**
- Search: fayl nomi bo'yicha (real-time yoki Enter bilan)
- Filter: BackupType (All/Daily/Weekly/Monthly/Manual) — `el-select`
- Sort: barcha ustunlar bo'yicha ascending/descending (el-table `sortable`)
- **Jadval ustunlari:**
  | # | Ustun | Sort | Izoh |
  |---|-------|------|------|
  | 1 | Fayl nomi | ✅ | `CustomName` yoki `FileName` |
  | 2 | Turi | ✅ | Daily/Weekly/Monthly/Manual badge |
  | 3 | Hajmi | ✅ | `formatFileSize()` (KB/MB/GB) |
  | 4 | Yaratilgan sana | ✅ | `formatDateTime()` |
  | 5 | Manual? | ✅ | icon |
  | 6 | Amallar | ❌ | Download / Edit / Delete |

**Create Dialog:**
```
BackupType: [Daily | Weekly | Monthly] (required, radio/select)
Maxsus nom (optional): ____________________
Yaratilgan sana (optional): [datetime-picker]
[Yaratish tugmasi]
```

**Edit Dialog:**
```
⚠️ OGOHLANTIRISH: Metadata o'zgartirilsa backup retention tizimi
   noto'g'ri ishlashi mumkin. Davom etasizmi?
-----------
Maxsus nom: ____________________
Sana: [datetime-picker]
[Saqlash] [Bekor qilish]
```

**Delete:** `ElMessageBox.confirm` — "Ushbu backup fayli butunlay o'chiriladi. Tiklash imkoni bo'lmaydi."

**Download:** axios blob yoki `window.open('/api/Backups/{id}/download')` — brauzer yuklaydi

**Disk Sync tugmasi:** Admin panel yuqorisida — "Diskni sinxronlashtirish" — stale fayllarni topadi

---

#### Telegram BOT — Yangi Komandalar

Mavjud: `/backup` (manual backup yaratish), `/status`, `/help`

**Yangilar:**
```
/backups              — oxirgi 10 ta backup (nomi, turi, sana, hajm)
/backup list          — xuddi shu (alias)
/backup create daily  — daily backup yaratish
/backup create weekly — weekly backup yaratish
/backup create monthly— monthly backup yaratish
/backup delete <name> — o'chirish (2-qadam: "Tasdiqlaysizmi? /confirm_delete_{name}")
/backup get <name>    — backup faylni Telegram ga yuborish
```

**`/backup get` — 50MB limit muammosi:**
- Fayl hajmi ≤ 50MB → `bot.SendDocumentAsync(chatId, InputFile.FromStream(stream, filename))`
- Fayl hajmi > 50MB → "⚠️ Fayl hajmi {size}MB — Telegram 50MB limitdan oshdi. Web UI dan yuklab oling: https://crm.ibos.uz/settings/backups"

**Confirm pattern (`/backup delete`):**
```
User: /backup delete backup_daily_2026-04-11.sql.gz
Bot:  ⚠️ "backup_daily_2026-04-11.sql.gz" o'chirilsinmi?
      Tasdiqlash uchun: /confirm_delete_backup_daily_2026-04-11.sql.gz
User: /confirm_delete_backup_daily_2026-04-11.sql.gz
Bot:  ✅ Backup o'chirildi.
```

**Implement yondashuvi:**
- `TelegramCommandService.cs` ga yangi `case "/backups":`, `case "/backup":` branch lar
- `BackupService` inject qilinadi `TelegramCommandService` ga
- `/confirm_delete_*` — `startsWith("/confirm_delete_")` bilan tutiladi

---

#### i18n Kalitlar (taxminiy 20 ta)
```
backup.pageTitle, backup.pageDescription
backup.searchPlaceholder, backup.filterByType
backup.colName, backup.colType, backup.colSize, backup.colDate, backup.colManual
backup.typeDaily, backup.typeWeekly, backup.typeMonthly, backup.typeManual
backup.createBtn, backup.createTitle
backup.editTitle, backup.editWarning
backup.deleteConfirm, backup.deleteSuccess
backup.downloadBtn, backup.syncDisk, backup.syncSuccess
backup.fileSizeFormat (KB/MB/GB helper label)
backup.limitExceeded (manual limit)
menu.backups, page.backupList
```

---

#### Taxminiy Implement Tartibi (2–3 sessiya)
1. **Sessiya 1 — Backend:**
   - `BackupRecord` entity + migration
   - `BackupRepository` + `BackupService` (CRUD + stream download)
   - `DatabaseBackupWorker` update (DB ga yozish)
   - `BackupsController` barcha endpointlar

2. **Sessiya 2 — Frontend:**
   - `src/api/backups.ts`
   - `BackupList.vue` (jadval + search + filter + sort + create + edit + delete + download)
   - Router + Sidebar + i18n

3. **Sessiya 3 — Telegram + Polish:**
   - `TelegramCommandService` yangi komandalar
   - `/backup get` 50MB limit handling
   - `/confirm_delete_*` pattern
   - E2E test + edge case lar

---

### 🟡 FEAT-51 — Parent Telegram Realtime Notifications (Kelajak sessiya)
_Taxminiy davomiylik: 2–3 sessiya | To'liqroq ma'lumot kutilmoqda_

#### Maqsad
O'quvchi davomati yozilganda yoki vazifasi baholanganda tegishli parent ga Telegram orqali **real-time** xabar yuborish.

#### Trigger Hodisalar
1. **Davomat yozilganda** — `StudentAttendance` create yoki update
2. **Vazifa baholanganda** — `HomeWork.Status → Graded`
3. (Kelajakda, optional) — Yangi dars qo'shilganda

#### Backend Arxitekturasi

**Yangi DB field:** `User.TelegramChatId` (nullable `string`) — parent o'zining Telegram chat ID sini kiritadi

**Yangi servis metodlari (`TelegramBotService`):**
```csharp
Task SendAttendanceNotificationAsync(Guid parentId, string studentName,
    string groupName, AttendanceStatus status, DateTime lessonDate);
Task SendGradeNotificationAsync(Guid parentId, string studentName,
    string groupName, string homeworkTitle, int score, int maxScore);
```

**Trigger joylari:**
- `LessonSessionService.SaveAttendanceAsync()` → attendance saqlangach → parent larni topib notification
- `HomeWorkService.GradeHomeWorkAsync()` → grade saqlangach → parent notification
- **Muhim:** `_ = Task.Run(() => NotifyParentsAsync(...))` — async fire-and-forget, asosiy operatsiyani bloklamasin

**Xabar shablonlari:**
```
Davomat:
📚 iBOS CRM xabari
👤 {studentName} | 📖 {groupName}
📅 {date} — {lessonTopic}
✅ Keldi / ❌ Kelmadi / ⏰ Kech keldi / 🤒 Sababli

Baho:
📚 iBOS CRM xabari
👤 {studentName} | 📖 {groupName}
📝 Vazifa: {homeworkTitle}
🎯 Baho: {score}/{maxScore}
💬 Izoh: {feedback}
```

#### Frontend
- `UserEdit.vue` → `TelegramChatId` maydoni (Parent rol uchun ko'rinadigan)
- `Profile.vue` → Parent o'zi kira oladigan joy
- Qo'llanma: "Botni ishga tushiring (@iBOS_bot), `/start` yozing → chat ID oling → shu yerga kiriting"

#### Potensial Muammolar (oldindan)
| # | Muammo | Yechim |
|---|--------|--------|
| P1 | Parent Telegram ishlatmasa | `TelegramChatId` null → skip notification, xato bermasin |
| P2 | Bot user tomonidan blocked | `ApiRequestException` → log warning, ignore |
| P3 | Notification spam (ko'p bola) | Rate limit: bir parent ga kuniga max N ta xabar? |
| P4 | Noto'g'ri ChatId | Send fail → `User.TelegramChatId = null` + UI da xato ko'rsatish |
| P5 | Bulk attendance save | N ta student → N ta parent → N ta message → bottleneck | Batch yoki queue |
| P6 | `Task.Run` exception swallow | `try-catch` ichida log qilish majburiy |

#### Taxminiy Implement Tartibi
1. `User` entity ga `TelegramChatId` field + migration
2. `TelegramBotService` yangi metodlar
3. `LessonSessionService` + `HomeWorkService` trigger qo'shish
4. Frontend (UserEdit/Profile) `TelegramChatId` input
5. Test va edge case handling

---

## ✅ Production Roadmap — Bajarildi

### ✅ P1 — Production deployment — BAJARILDI (2026-04-06/11)
- [x] **Build test** — `npm run build` muvaffaqiyatli ✅
- [x] **`.env.production`** — `VITE_API_BASE_URL=https://api.ibos.uz` ✅
- [x] **`appsettings.Production.json`** — DB connection, JWT key, CORS (`crm.ibos.uz`) ✅
- [x] **Contabo VPS Linux** — backend + frontend, Nginx, systemd (`iboscrm`) ✅
- [x] **CORS** — `crm.ibos.uz` va `api.ibos.uz` AllowedOrigins ✅
- [ ] **Swagger UI** — production da o'chirish — hali qolgan

### 🟢 P2 — Texnik Qarzlar (keyinchalik)
- [ ] Performance optimization — lazy route loading, API debounce
- [ ] Error boundary — 404, 500, network error sahifalari
- [ ] Health check endpoint (`/health`)
- [ ] Login error visibility — `isActive=false` aniq xabar
- [ ] HomeworkList advanced filter/sort
- [ ] Skeleton loaders
- [ ] Export to Excel/PDF
- [ ] Score history chart (Student Dashboard)

---

## Texnik Qarzlar (Tech Debt)

| # | Muammo | Yechim |
|---|--------|--------|
| TD-01 | `MEMORY.md` 200+ qator — yuklanmaydi to'liq | Alohida topic fayllarga ajratish (`auth.md`, `lessons.md`, `rbac.md`) |
| ~~TD-02~~ | ~~`ExceptionHandleMiddleware`: `ValidationException` → 500~~ | ✅ Tuzatildi — `catch(FluentValidation.ValidationException)` → 400 |
| TD-03 | Frontend: har sahifada local `loading` ref | Global loading state — Pinia store |
| TD-04 | File storage: local filesystem | S3-compatible (MinIO yoki AWS S3) ga ko'chirish |
| TD-05 | ~~Homework `MaxAttempts` hardcoded (3)~~ | ✅ Tuzatildi — `ReSubmissionMaxCount` session-level, sync on create/update |

---

## Muhim Arxitektura Qaydlari

- `.NET` `ReferenceHandler.Preserve` → JSON `{ "$id", "$values" }` — frontend mapper extracts `$values`
- `AutoMapper` `ForAllMembers(srcMember != null)` — clearing uchun `''` yubor, `null` emas
- `DateTime` — har yangi field uchun `SpecifyKind(..., Utc)` va `NormalizeDateTimeKinds()` AppDbContext da
- File delete — har doim DB update muvaffaqiyatidan **keyin**
- `statusOptions` kabi `t()` ishlatilgan massivlar — `computed()` ichida bo'lishi shart (i18n reaktivlik)
- Concrete DI: interface + concrete ikkalasi uchun `AddScoped` kerak (`LGroupPaginationRepository` pattern)
- **EF Core Update:** `_dbSet.Update(entity)` navigation graph kuzatadi → duplicate tracking. Har doim `appDbContext.Entry(entity).State = EntityState.Modified` ishlatilsin!
- **Vue Router same-component:** `onMounted` parametr o'zgarganda qayta ishlamaydi → `watch(() => route.params.id, ...)` kerak
