---
name: features_completed
description: iBOS CRM da bajarilgan barcha feature lar (FEAT-01 dan FEAT-54 gacha)
metadata: 
  node_type: memory
  type: project
  originSessionId: 2f639650-873e-477e-a845-d592784f5019
---

## Sessiya 2026-07-06 — FEAT-54: Role-Based Foydalanuvchilarni Excel'ga Export qilish

Foydalanuvchi tomonidan qo'lda test qilindi va tasdiqlandi ("Excel file yaratildi aynan men hohlaganimdek"). Git'ga commit + push qilindi (VPS'ga hali deploy qilinmagan).

**Ruxsat modeli:**
- Developer — istalgan rol(lar)ni (Developer dahil) tanlab export qiladi
- CEO, SuperAdmin, Admin — Developer'dan tashqari barcha rollarni export qiladi
- Teacher, SupportTeacher — admin-darajali rollar + faqat OZ guruhidagi studentlar
- Student, Parent — kirish yo'q

**Backend fayllar (commit `6566b3d`, iBOS_Back):**
- `iBOS_Back.Service/DTOs/Export/ExportUsersRequestDto.cs` (yangi) — `ExportUsersRequestDto`, `RoleExportSelectionDto`, `ExportOptionsDto`
- `iBOS_Back.Service/Services/Export/UserExportFieldCatalog.cs` (yangi) — har rol uchun mavjud maydonlar katalogi (BaseFields hammaga, Student +Groups/Parents, Parent +Children)
- `iBOS_Back.Data/Repositories/Users/UserRepository.cs` — `GetByRoleWithRelationsAsync()` (Groups.GroupRoute, Parents, Children eager-load)
- `iBOS_Back.Service/Services/Export/ExportService.cs` — `AllowedTargetRoles` dictionary, `ExportUsersAdvancedAsync()`, `GetAvailableExportOptions()`, `CreateSheetForRole()` (har rol = alohida Excel sheet)
- `iBOS_Back/Controllers/Files/ExportController.cs` — `GET excel/users/available-options`, `POST excel/users/advanced` (`TeacherOrHigher` policy, ichkarida nozikroq tekshiruv)

**Frontend fayllar (commit `6d6ea78`, iBOS_Front):**
- `iBOS_Front/src/api/client.ts` — `downloadFilePost()` (POST + blob)
- `iBOS_Front/src/api/users.ts` — `usersApi.getExportOptions()`
- `iBOS_Front/src/types/permission.ts` + `config/permissions.ts` — `USER_EXPORT` permission
- `iBOS_Front/src/views/users/UserList.vue` — export tugma + inline dialog (`UserDetail.vue` dagi `balanceDialog` patterniga mos, alohida component fayl emas)
- `iBOS_Front/src/i18n/index.ts` — yangi kalitlar: `user.exportUsers`, `user.exportSelectRoles`, `user.exportSelectFields`, `user.exportSuccess`, `user.exportFailed`, `user.selectAtLeastOneRole`, `user.selectFieldsForEachRole`, `common.selectAll`, `common.clearAll`

**Xavfsizlik qarori:** Fayl diskka saqlanmaydi, to'g'ridan-to'g'ri memory'dan `File(bytes,...)` orqali stream qilinadi. Eski `[AllowAnonymous]` `/api/files/download` endpoint `Exports/` prefiksi uchun endi login+admin-rol talab qiladi — [[bugs_fixed]] BUG-42 ga qarang.

**Why:** Foydalanuvchi darhol o'quvchilar ro'yxatini kerak qildi (guruh+ota-ona ma'lumotlari bilan), avval qo'lda SQL orqali yechildi, keyin doimiy funksionallik sifatida so'raldi.

## Sessiya 2026-03-12

### FEAT-01 ✅ — LessonDetail: barcha maydonlar to'liq
StartTime, EndTime (formatTime helper), HomeworkDescription, HomeworkAttachmentUrl (download link).

### FEAT-02 ✅ — LessonEdit: StartTime/EndTime pre-fill
`extractTime(session.startDate)` bilan amalga oshirilgan.

### FEAT-03 ✅ — LessonEdit: RecordingUrl maydoni
Allaqachon mavjud edi, tasdiqlandi.

### FEAT-04 ✅ — LessonEdit: role-filtered teacher dropdownlar
`teacherOptions` → `mainTeacherOptions` (Teacher) + `supportTeacherOptions` (SupportTeacher).

### FEAT-05 ✅ — LessonEdit: homework attachment UI
Fayl nomi `<a href>` link, extension + hajm (`fetchExistingFileMeta` HEAD request), "Download" olib tashlandi.

## Sessiya 2026-03-15

### FEAT-06 ✅ — HomeWorkDeadline validatsiya
Deadline ≥ session EndTime. `minDeadlineDate` computed + validator rule (LessonCreate + LessonEdit ikkalasida).

## Sessiya 2026-03-16 — RBAC + Profile Picture (to'liq)

### Backend
- Role-based `GetAllAsync`: UserService, LGroupService, LessonSessionService, HomeWorkService
- Admin+ → all; Teacher/ST → own; Student → enrolled; Parent → empty/children
- `IUserService.UpdateProfilePictureUrlAsync` + `FilesController.UploadProfilePicture`
- `GetCurrentUserRole()` → `string`, `Enum.Parse<URole>(...)` bilan convert

### Frontend
- Permission guards (canCreate/canUpdate/canDelete): UserList, UserDetail, GroupList, GroupDetail, GroupRouteList, GroupRouteDetail, LessonDetail, HomeworkList
- `AvatarUpload.vue` — `src/components/common/`: userId, currentUrl, name, size, readonly props; 5MB, image/*
- `Profile.vue` — `src/views/profile/`: current user info + AvatarUpload
- Router `/profile` + Sidebar "Profile" link
- `filesApi.uploadProfilePicture` — `lessons.ts` da (alohida `files.ts` emas!)

## Sessiya 2026-03-19 — RBAC Chunk 2-3

### T7 ✅ — Open API policies
`GroupsController`, `LessonSessionsController`, `HomeWorksController` read endpoints: `[Authorize(Policy = "TeacherOrHigher")]` → `[Authorize]`.

### T8 ✅ — LGroupPagination role-based predicate
`LGroupPaginationRepository.cs`: `GetPagedAsync(..., predicate, ct)` overload.
`LGroupService.cs`: concrete type inject. `Program.cs`: `AddScoped<LGroupPaginationRepository>()` ikki marta.

### T9 ✅ — LessonSession role filtering
Student → o'z groupId lari bilan filter; Parent → bo'sh `PagedResult`.

### T10 ✅ — HomeWork role filtering
Student → `studentId = currentId`; Parent → bo'sh result.

### T11 ✅ — Parent-Student many-to-many
`AppDbContext.OnModelCreating`: `UsingEntity<Dictionary<string, object>>("user_parent_student", ...)`.
Migration: `AddParentStudentRelation` → qo'llandi.

### T12 ✅ — UserService: linking metodlar
`LinkParentToStudentAsync`, `UnlinkParentFromStudentAsync`, `GetChildrenAsync`, `GetParentsAsync`.

### T13 ✅ — UsersController: 5 endpoint
`POST/DELETE /Users/students/{studentId}/parents/{parentId}`, `GET /Users/{id}/children`, `GET /Users/{id}/parents`, `GET /Users/me/children`.

### T14 ✅ — Frontend API: users.ts 5 metod
`linkParent`, `unlinkParent`, `getChildren`, `getParents`, `getMyChildren`.

### T15 ✅ — UserDetail.vue: Parent-Student Admin UI
Student uchun: Parents table + "Link Parent" dialog. Parent uchun: Children table (read-only).

### T16 ✅ — ParentDashboard.vue: real API
`fetchChildren` → `usersApi.getMyChildren()`.

## Sessiya 2026-03-20

### FEAT-07 ✅ — HomeworkDetail to'liq qurildi
Student: submission text + file upload (20MB, blocked extensions).
Teacher: grade dialog (score + feedback).
DueDate overdue → submit disabled, danger alert.
`FilesController.UploadHomeworkSubmission`: faqat fayl yuklaydi.

### FEAT-08 ✅ — LessonList sort columns
`LessionSessionRepository.cs`: `"teacher"`, `"type"`, `"homework"` sort cases.

### FEAT-09 ✅ — LessonDetail: HomeWork Title link
Student: `/homework/{studentHwId}`; Teacher+: `/homework?sessionId={sessionId}`.

### FEAT-10 ✅ — HomeworkList: URL ?sessionId pre-fill
`route.query.sessionId` → `filters.sessionId` onMounted.

## Sessiya 2026-03-21

### FEAT-11 ✅ — HomeWork Return (Teacher qaytarish)
Backend: `HomeWorkStatus.Returned = 5`; `ReturnHomeWorkDto`; `HomeWorkService.ReturnHomeWorkAsync`; `POST /{id}/return`.
Frontend: Return button + dialog (Submitted/Resubmitted da); `Returned` badge + alert.

### FEAT-12 ✅ — Resubmission after Returned/Graded (deadline bypass)
Backend: Returned/Graded → `requiresDeadlineCheck = false`.
Frontend: `canSubmitAction` computed da `bypassDeadline = true` → isDueDatePassed check skip.

### FEAT-13 ✅ — GroupDetail: Student/Parent uchun text (link yo'q)
GroupRoute, MainTeacher, SupportTeacher: `v-if="!isStudent && !isParent"` → `el-link` vs `<span>`.

### FEAT-14 ✅ — LessonList: Edit tugmasi + Teacher/ST canManage
`canManage` computed: Teacher va SupportTeacher ham. Actions column da Edit icon.

### FEAT-15 ✅ — HomeworkList: Student nomi clickable link
`row.studentName` → `el-link` → `/users/{row.studentId}`. Returned status filter va badge.

### FEAT-16 ✅ — Submission attachment: friendly text
`HomeworkDetail.vue`: disk path o'rniga `t('homework.submissionAttachment')`.

## Sessiya 2026-03-25 — Payment System Bugfix & Separation

### FEAT-17 ✅ — PaymentList: Asosiy jadval va Oylik to'lovlar ajratildi
**Backend:** `GetPagedAsync` ga `bool excludeMonthlyFee = false` parametri → interface + service + controller.
**Frontend:**
- Asosiy jadval: `excludeMonthlyFee: true` (MonthlyFee ko'rinmaydi, pagination to'g'ri).
- Filter dropdown dan MonthlyFee option olib tashlandi.
- Yangi "Tasdiqlangan oylik to'lovlar" bo'limi: `paymentType=MonthlyFee` + non-Pending filter, student bo'yicha filter, alohida pagination.
- Accept qilinganda confirmed bo'lim avtomatik yangilanadi.
- MonthlyFee summasi qizil rang (`amount-text-monthly`).

### FEAT-18 ✅ — UserDetail: route watcher (same-component navigation)
`watch(() => route.params.id, ...)` → Parent "eye" tugmasi to'g'ri ishlaydi.

## Sessiya 2026-03-26 — Settings Frontend UI + Telegram Backend

### FEAT-19 ✅ — AuditLog Frontend UI
`AuditLogList.vue` (`/settings/audit-logs`, DeveloperOnly):
- Filter form: Action, EntityType, IsSuccess (select), From/To (datetime picker), IpAddress
- `el-table` expand row: OldValues/NewValues JSON prettify + ErrorMessage
- Action tag color: create=success, update=primary, delete=danger, login=warning
- Cleanup dialog: `keepDays` input (default 90) → `DELETE /api/AuditLogs/cleanup?keepDays=N`
- `auditLogs.ts` API: `search(filter)`, `getById`, `cleanup(keepDays)`
- i18n: 28 ta `auditLog.*` kalit (uz/en/ru)

### FEAT-20 ✅ — SystemSettings Frontend UI
`SystemSettings.vue` (`/settings/system-settings`, Developer/SuperAdmin):
- Jadval: Category tag, Key (monospace), Value (inline edit), Description, UpdatedDate
- Inline edit: pencil icon → input → Enter/Esc → `PUT /SystemSettings/{id}`
- Create dialog: Key (required), Value (required), Description, Category
- Clear Cache: `POST /SystemSettings/clear-cache` + ElMessageBox confirm
- Delete: `DELETE /SystemSettings/{id}` + ElMessageBox confirm
- `systemSettings.ts` API: getAll, getById, getByKey, create, update, delete, clearCache
- i18n: 22 ta `setting.*` kalit (duplikat fix: `setting.pageDescription`)

### FEAT-21 ✅ — Settings Infratuzilma (Router + Menu + Sidebar + i18n)
- Router: `/settings/audit-logs` (Developer), `/settings/system-settings` (Developer/SuperAdmin)
- `menu.ts`: Settings → `el-sub-menu` bilan 2 ta child (AuditLogs, SystemSettings)
- `AppSidebar.vue`: `activeMenu` computed ga settings sub-route lar qo'shildi
- i18n: `menu.auditLogs`, `menu.systemSettings`, `page.auditLogList`, `page.systemSettings`

### FEAT-22 ✅ — Telegram Commands Backend
`TelegramCommandService.cs` + `TelegramWebhookController.cs`:
- `POST /api/Telegram/webhook?secretToken=xxx`
- `/status` → DB statistikasi (users, groups, lessons, payments, uptime)
- `/backup` → manual DB backup + Telegram ga yuborish
- `/help` → komandalar ro'yxati
- `appsettings.json`: `BotToken`, `WebhookToken`, `AllowedChatId`

## Sessiya 2026-03-27 — SystemSettings UI Yaxshilanishi + Runtime Config

### FEAT-23 ✅ — SystemSettings UI: Ko'p maydonli inline edit
`SystemSettings.vue` to'liq qayta yozildi:
- `editingField` ref qo'shildi (qaysi ustun tahrir qilinayotganini kuzatadi)
- `startEdit(row, field)` — 'Value', 'Category', 'Key', 'Description' qabul qiladi
- `saveEdit(row)` — Key o'zgartirishda alohida ElMessageBox confirm
- Category ustun: `el-tag` display, tahrirlash imkoni
- Key ustun: `<code class="key-text">` monospace display
- Barcha `ElMessageBox.confirm` — `customClass: 'compact-msgbox'` (kichik, ixcham)
- Global CSS (non-scoped) `.compact-msgbox`: width 360px, reduced padding
- Qidiruv `Category` maydonini ham qamrab oladi
- i18n: `setting.keyChangeTitle`, `setting.keyChangeConfirmMsg` kalitlari qo'shildi

### FEAT-24 ✅ — AutoMapper Group→Category fix
`AutoMapperProfile.cs` da explicit `ForMember` qo'shildi:
- `SystemSetting → SystemSettingDto`: `Group` → `Category`
- `CreateSystemSettingDto → SystemSetting`: `Category` → `Group`
- `UpdateSystemSettingDto → SystemSetting`: `Category` → `Group`
- `UpdateSystemSettingDto` ga `Key` va `Category` maydonlari qo'shildi
**Root cause:** Category ustun "—" ko'rsatar edi, by-category filter bo'sh edi.

### FEAT-25 ✅ — Telegram bot sozlamalari SystemSettings ga ko'chirildi
`AppDbContext.cs` seed entrylar (migration: `AddTelegramBotSettings`):
- `telegram.bot.token` (ID=31, Group=Telegram, IsSensitive=true)
- `telegram.admin.chat.id` (ID=32, Group=Telegram, IsSensitive=true)
`TelegramBotService.cs` qayta yozildi:
- Constructor based init olib tashlandi
- `GetBotContextAsync()` — har chaqiruvda DB dan token+chatId, fallback: appsettings.json

### FEAT-26 ✅ — AuthService: JWT lifetime SystemSettings dan
`AuthService.cs`:
- `ISystemSettingsService` inject qilindi
- `GetTokenLifetimeAsync(role)` — `jwt.lifetime.{roleLowerCase}` kalit bo'yicha DB
- Fallback: `JwtCustomSettings:JwtTokenLifeTime_{Role}` → 30 min default

### FEAT-27 ✅ — SoftDeleteCleanupService: kalit to'g'irlandi
`"SoftDeleteRetentionDays"` → `"softdelete.retention.days"` (SystemSettings seed kalit bilan mos)

### FEAT-28 ✅ — SoftDeleteCleanupWorker: dinamik interval
- Hardcoded `TimeSpan.FromHours(6)` olib tashlandi
- Har loop da `softdelete.cleanup.interval.hours` SystemSettings dan o'qiladi (default: 24)
- Xatolik bo'lsa 1 soat kutib qayta urinadi

### FEAT-29 ✅ — DatabaseBackupWorker: barcha sozlamalar runtime
- Constructor dan `IConfiguration` va barcha hardcoded field'lar olib tashlandi
- Har backup sikl da quyidagilar DB dan o'qiladi:
  - `backup.daily/weekly/monthly.retention.days`
  - `backup.send.daily/weekly/monthly.telegram`
  - `telegram.notifications.enabled`
- `RunBackupCycleAsync` endi mavjud scope va parametrlar bilan ishlaydi

## Sessiya 2026-03-28 — UI/UX & i18n Yaxshilanishlari

### BUG-FIX ✅ — TD-02: FluentValidation.ValidationException → 400
`ExceptionHandleMiddleware.cs` da `catch(ValidationException ex)` bloki qo'shildi (FluentValidation namespace).
Avval generic `catch(Exception)` → 500 qaytarardi. Endi 400 Bad Request.

### FEAT-30 ✅ — Global dark mode CSS (main.css)
Quyidagi Element Plus teleported komponentlari uchun dark mode overrides:
- `el-select-dropdown`, `el-menu--popup`, `el-dialog`, `el-message-box`
- `el-pagination`, `el-popover`, `el-loading-mask`, `el-divider`, `el-tag--plain`
- Scrollbar, card, form, input dark mode overrides

### FEAT-31 ✅ — compact-msgbox CSS klassi
`main.css` da `.compact-msgbox` (width 400px, ixcham padding) + dark mode support.
`SystemSettings.vue` da barcha `ElMessageBox` uchun `customClass: 'compact-msgbox'` ishlatilgan.

### FEAT-32 ✅ — Homework status badge to'g'irlandi
`HomeworkList.vue`, `HomeworkDetail.vue`, `StudentDashboard.vue`:
- `Returned: 'warning'` → `Returned: ''` (gray, Submitted (yellow) dan farqlash)
- `StudentDashboard.vue` da `getHomeworkStatusLabel()` qo'shildi — i18n tarjimalari

### FEAT-33 ✅ — Lesson status i18n (TeacherDashboard + GroupLessons)
Yangi i18n kalitlar: `lesson.statusScheduled/InProgress/Completed/Cancelled`
`TeacherDashboard.vue`: `getLessonStatusLabel()` — raw `lesson.status` o'rniga tarjima
`GroupLessons.vue`: `useI18n` import, barcha hardcoded English string → i18n, `getLessonStatusLabel()`

### FEAT-34 ✅ — Yangi common i18n kalitlar
`common.startDate`, `common.endDate`, `common.more` kalitlari qo'shildi (uz/en/ru)

### FEAT-35 ✅ — AppSidebar UX fixes
- Collapsed sub-menu `.el-sub-menu__title .el-icon { margin: 0 auto }` — icon to'g'ri markazda
- Dark mode popup hover styling qo'shildi

## Sessiya 2026-03-29 — Dashboard API + AppSidebar Redesign

### FEAT-36 ✅ — Dashboard Role-Based API (Backend)
3 yangi DTO + service metod + controller endpoint:
- `TeacherDashboardDto`: totalGroups, studentsCount, upcomingLessons[], recentHomeworks[]
- `StudentDashboardDto`: totalGroups, balance, attendancePercentage, pendingHomeworksCount, averageScore, groups[], upcomingLessons[], pendingHomeworks[]
- `ParentDashboardDto`: totalChildren, children[{childId, childName, childUserID, balance, attendancePercentage, pendingHomeworksCount, averageScore, totalGroups, groups[]}]
- `GET /Dashboard/teacher` — Teacher/SupportTeacher
- `GET /Dashboard/student` — Student
- `GET /Dashboard/parent` — Parent

### FEAT-37 ✅ — Dashboard Vue Components qayta yozildi
Mock data va mavjud bo'lmagan endpoint larga murojaat to'liq olib tashlandi:
- `AdminDashboard.vue` → `/Dashboard/overview`
- `TeacherDashboard.vue` → `/Dashboard/teacher` (real API)
- `StudentDashboard.vue` → `/Dashboard/student` (real API, ECharts olib tashlandi)
- `ParentDashboard.vue` → `/Dashboard/parent` (real API, child selector, selectedChild computed)
- `dashboard.ts` API: `getTeacherDashboard`, `getStudentDashboard`, `getParentDashboard`

### FEAT-38 ✅ — AppSidebar AdminKit Redesign
`el-menu` o'rniga to'liq custom HTML nav:
- `SECTION_MAP` + `menuWithHeaders` computed — 5 ta bo'lim sarlavhasi
- Collapsed: `el-tooltip` (oddiy link) + `el-popover` (submenu popup)
- Expanded: `<Transition name="accordion">` smooth open/close
- `syncOpenGroups()` to'liq qayta yozildi — route o'zgarganda `new Set()` quriladi, faqat faol group ochiq
- Ranglar: `#22c55e` yashil (iBOS logo), dark `#1a1a1a` neytral qora fon
- **Mobile fix**: overlay z-index `999`, sidebar z-index `1001` — kliklar ishlaydi
- i18n: `menu.section.main/management/finance/education/system` (uz/en/ru)

## Sessiya 2026-03-30 — Responsive + Dashboard Analytics

### FEAT-39 ✅ — Responsive fix: 6 ta view (LessonList, HomeworkList, GroupList, GroupRouteList, UserList, PaymentList)
`v-if="!isMobile"` — mobil qurilmada keraksiz ustunlar DOM dan olib tashlandi (CSS-only hide emas).
`actionsColumnWidth` = 144px (mob/tab) — 3 ta icon button to'g'ri sig'adi.
`PaymentList`: `td.el-table-fixed-column--right` explicit `bg-color` — skroll orqasidagi kontent yashirildi.

### FEAT-40 ✅ — Dashboard Analytics: 5 ta yaxshilanish
1. **PascalCase fix** — `overview.TotalStudents`, `ActiveGroups`, `TotalRevenueAllTime`, `RevenueThisMonth`
2. **hasTrend fix** — 0-qiymatli grafik ham ko'rsatiladi
3. **Ko'p tilli chartlar** — `roleLabels`, `genderLabels`, `actionLabels`, `monthsShort` computed (30+ i18n kalit)
4. **Dark/Light mode** — `MutationObserver` + `themeColors` computed; 12 ta chart avtomatik ranglar
5. **Responsive** — education tab `:sm="4"` → `:sm="8" :md="4"`

### FEAT-41 ✅ — StatCard responsive (2026-03-31)
`StatCard.vue` + 4 dashboard (Developer/Admin/CEO/SuperAdmin):
- `:xs="12" :sm="12" :md="6"` — tablet da 2x2 layout
- `row-gap: 16px` — barcha `.stats-row` da
- Mobile: icon 36px, font-size 14px, `overflow-wrap: anywhere`

## Sessiya 2026-04-02 — Role-Based Access Fixes

### FEAT-42 ✅ — PaymentList stats cards: faqat Developer
`PaymentList.vue`:
- `<el-row v-if="isDeveloper" class="stats-row">` — 4 ta stats card boshqa rollar uchun yashirildi
- `onMounted`: `if (isDeveloper.value) loadStatistics()` — API call ham bloklanadi
- `handleSearch`, `handleCreate`, `handleUpdate`, `handleDelete`, `handleAcceptPending` ichida ham `isDeveloper` guard

### FEAT-43 ✅ — LessonList + HomeworkList: Teacher/SupportTeacher auto-filter
`LessonList.vue`: `loadSessions()` — `isTeacherLevel.value` bo'lsa `teacherIds = [authStore.user?.id]` avtomatik qo'yiladi.
`HomeworkList.vue`: `loadHomework()` — `isTeacherLevel.value` bo'lsa `teacherId = authStore.user?.id` avtomatik qo'yiladi.
Backend allaqachon bu filtrlarni qo'llab-quvvatlagan edi — frontend tomonida yetishmagan edi.

### FEAT-44 ✅ — Dashboard Attendance tab: barcha rollar (2026-04-05)
`AnalyticsDashboard.vue` da yangi "Attendance" tab qo'shildi:
- `fetchAttendance()` — `/Dashboard/attendance-list` dan ma'lumot, `$values` unwrap
- `attendanceStats` — total/present/absent/late/excused/rate computed
- Donut chart (holat bo'yicha), Stacked bar trend (sana bo'yicha), Horizontal bar (guruh bo'yicha, faqat AdminOrTeacher)
- Parent uchun `props.childId` → `studentId` param sifatida beriladi
- `onFilterChange` va `watch(childId)` da parallel `fetchAttendance` chaqiruvi
- 6 ta i18n kalit qo'shildi: `analytics.attendance*`
- Parent sidebar: `LESSON_VIEW_OWN` olib tashlandi → Lessons va Attendance linki yashirildi

### FEAT-45 ✅ — BUG-G Fix: Parent attendance (2026-04-05)
Backend `GetAttendanceListAsync`: `GetAllAsync(ct)` → `GetAllAsync(ct, u => u.Children)`
Parent roli uchun `childIds` endi to'g'ri to'ldiriladi.

## Sessiya 2026-04-06 — Build Fix + VPS Production Deploy

### FEAT-46 ✅ — TeacherDashboard.vue build fix (2026-04-06)
20x `TS6133` xatosi bartaraf etildi — barcha qo'llanilmagan import va funksiyalar tozalandi:
- Olib tashlangan importlar: `Reading`, `User`, `Calendar`, `Document`, `Plus`, `ArrowRight`, `StatCard`, `formatDate`, `formatTime`, `useRouter`
- Olib tashlangan funksiyalar: `viewGroups`, `viewStudents`, `viewLessons`, `viewHomework`, `createLesson`, `viewLesson`, `markAttendance`, `gradeHomework`, `viewGroup`, `createLessonForGroup`, `getLessonTimeType`, `getAttendanceColor`
- `npm run build` muvaffaqiyatli o'tadi

### FEAT-47 ✅ — appsettings.Production.json doimiy fix (2026-04-06)
Manba kodidagi `appsettings.Production.json` to'g'ri production qiymatlar bilan yangilandi:
- `ConnectionStrings`: `Host=localhost;Database=ibos_crm;Username=ibos_user;Password=ibos_secure_2026`
- `Cors.AllowedOrigins`: `["https://crm.ibos.uz", "https://api.ibos.uz"]`
- `Jwt.SecretKey`: production key
- Har `dotnet publish` + `scp` dan keyin VPS da fayl to'g'ri bo'ladi — manual fix shart emas

## Sessiya 2026-04-10 — Soft Delete Management UI

### FEAT-48 ✅ — Soft Delete Management UI (Developer Only)
**Backend:**
- `DeletedEntityDto.cs` — Id, EntityType, DisplayName, SubInfo, DeletedDate, DeletedByName, CreatedDate
- `ISoftDeleteService` — `GetDeletedAsync`, `RestoreAsync`, `HardDeleteAsync`
- `SoftDeleteService` — switch on entityType: user/group/payment/lesson/homework; DevGetAllAsync() + IsDeleted filter
- `SoftDeleteController` — `[Authorize(Policy="DeveloperOnly")]`
  - `GET /api/SoftDelete?entityType=user&page=1&pageSize=20`
  - `POST /api/SoftDelete/{entityType}/{id}/restore`
  - `DELETE /api/SoftDelete/{entityType}/{id}`
- `Program.cs`: `AddScoped<ISoftDeleteService, SoftDeleteService>()`

**Frontend:**
- `src/api/softDelete.ts` — `softDeleteApi.getDeleted/restore/hardDelete`
- `src/views/settings/SoftDeletedList.vue` — tabs (5 ta entity turi), restore/hardDelete tugmalari
- `router/index.ts`: `/settings/soft-delete` route (roles: ['Developer'])
- `menu.ts`: Settings children ga `Delete` ikonli "O'chiriganlar" item
- `AppSidebar.vue`: activeMenu ga `/settings/soft-delete` case qo'shildi
- i18n: 16 ta `softDelete.*` + `menu.softDelete` + `page.softDeleteList` kalitlar (uz/en/ru)

## Sessiya 2026-06-16 — Telegram Deep Link + Gender Filter

### FEAT-52 ✅ — Telegram Deep Link (bir bosishda ulash) (2026-06-16)
**Backend (`TelegramCommandService.cs`):** `/start <code>` handler qo'shildi — auth tekshiruvidan **oldin**, chunki parent admin chat emas. `HandleLinkAsync` ni qayta ishlatadi — `/link <code>` bilan bir xil mantiq. `/help` matni yangilandi.
**Frontend (`Profile.vue`):** `telegramDeepLink` computed (`https://t.me/iBOS_CRM_Bot?start=<code>`). Eski ikki qadam yo'riqnoma → yagona "📲 Bir bosishda ulash" ko'k tugma. Bosish → Telegram ochiladi → "Start" tugmasi → akkaunt ulanadi. Qo'lda uslub `el-link` toggle orqali yashirilgan.
**i18n (`index.ts`):** `profile.telegram.openBotBtn`, `profile.telegram.openBotHint`, `profile.telegram.manualToggle` (uz/en/ru).

### FEAT-53 ✅ — Gender filter (UserList) — backend-native (2026-06-16)
**Backend:**
- `IUserService.GetPagedAsync`: `string? gender` parametri qo'shildi (`role` va `isActive` orasida)
- `UserService.GetPagedAsync`: `Enum.TryParse<Gender>(gender, true, out parsedGender)` + predicate ga `(!filterGender || u.Gender == parsedGender)` sharti
- `UsersController.GetPagedUsers`: `[FromQuery] string? gender` qo'shildi, service ga uzatildi
**Frontend:**
- `users.ts` API: `gender?: string` filter parametri
- `UserList.vue`: `filters.gender` (null), `<el-select>` filter bloki (Male/Female/Unspecified), `fetchUsers` ga `gender` uzatish, `handleReset` da `filters.gender = null`
- Filter tartibi: `Search → Role → Gender → [Group (Student uchun)] → Status`
**Gender enum:** `Unspecified=1, Male=2, Female=3` — API ga string: `"Male"/"Female"/"Unspecified"`
**Verified production:** `GET /api/Users?role=Student&gender=Female` → 4 female, `gender=Male` → 91 male ✅

## Sessiya 2026-04-11 — DateTime UTC fix + Deploy

### FEAT-49 ✅ — DateTime UTC fix + To'liq redeploy (2026-04-11)
**Backend fix (8 joy):**
- `PaymentRepository.cs` — `GetMonthlyFeePendingAsync` va `BuildQuery`: 4 ta `DateTime.SpecifyKind(x, DateTimeKind.Utc)` (BUG-28)
- `LessionSessionRepository.cs` — `GetPagedFilteredAsync` (`.Date` prop bilan) va `BuildQuery`: 4 ta `DateTime.SpecifyKind(x, DateTimeKind.Utc)` (BUG-29)

**Frontend fix:**
- `i18n/index.ts`: `auth.login` kaliti qo'shildi — router meta title xatosi bartaraf etildi (BUG-30)

**Tooling fix:**
- `scripts/upload_backend.py`: `local_dir` noto'g'ri yo'l to'g'irlandi (BUG-31)
- `scripts/upload_frontend.py`: nginx static deploy (frontend 116 files)

**VPS fix:**
- `appsettings.Production.json` placeholder qiymatlar → to'g'ri production qiymatlar (CORS + DB) (BUG-32)
- Telegram bot token va chatId — UI (SystemSettings) orqali kiritildi va restart qilindi

**Natija:** `https://crm.ibos.uz` login + barcha funksiyalar ishlayapti ✅
