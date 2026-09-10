---
name: bugs_fixed
description: iBOS CRM da tuzatilgan barcha xatolar (BUG-01 dan BUG-45 gacha)
metadata: 
  node_type: memory
  type: project
  originSessionId: 2f639650-873e-477e-a845-d592784f5019
---

## BUG-43 ✅ — Pagination Skip/Take OrderBy'siz (EF Core warning 10102) (2026-07-06)
**Sabab:** `PaginationRepository.cs` (generic — User/Payment/LessonSession/LGroupRoute) va `LGroupPaginationRepository.cs` (ikkala metodi) da `Skip()/Take()` tartiblashsiz ishlatilgan — natija tartibi nazariy jihatdan nondeterministik.
**Tuzatish:** Ikkala faylga `.OrderBy(e => e.CreatedDate).ThenBy(e => e.Id)` qo'shildi (mavjud de-fakto tartibni saqlab qolish uchun ascending tanlandi). Foydalanuvchi manual test qildi — UI/UX'da muammo yo'q.
**Commit:** `6ac67e6`

## BUG-44 ✅ — Guruh o'zgarganda tasdiqlangan to'lov uchun qayta payment yaratilishi (2026-07-06)
**Sabab:** `MonthlyPaymentService.GeneratePendingPaymentsAsync` studentni yangi guruhda hisoblab, shu oy uchun allaqachon `Succes` statusli to'lovi bo'lsa ham qayta pending payment yaratardi.
**Tuzatish:** `confirmedStudentIds` (shu oy uchun Succes statusli to'lovlar) hisoblanadi, loop ichida shu ro'yxatda bo'lgan studentlar skip qilinadi.
**Commit:** `9cd7952`

## BUG-45 ✅ — Dashboard analitikasida davr filtri nomuvofiqligi (2026-07-06)
**Sabab:** `DashboardService.cs` — `ByRole`, `ByGender`, `ByAgeGroup`, `Top3ByGroups/Students`, `TimeSeries` breakdown'lari butun tarix (`allUsers`/`allGroups`/`allGroupRoutes`) bo'yicha hisoblanardi, faqat `NewInPeriod` soni tanlangan davr bilan filtrlangandi — natijada breakdown va son mos kelmasdi.
**Tuzatish:** `periodUsers`/`periodGroups`/`periodGroupRoutes`/`periodGradedHws` oraliq o'zgaruvchilar qo'shildi, barcha breakdown'lar shular ustida hisoblanadi.
**Commit:** `c7ccb9f`

## BUG-46 ✅ — AutoMapper 12.0.0 xavfsizlik zaifligi (2026-07-06)
**Sabab:** NuGet "Vulnerable" deb belgilagan `AutoMapper 12.0.0` versiyasi ishlatilardi.
**Tuzatish:** `16.1.1` ga upgrade qilindi (research qilingan — v13+da major breaking change yo'q, faqat DI registratsiya sintaksisi o'zgargan: `AddAutoMapper(typeof(...))` → `AddAutoMapper(cfg => cfg.AddProfile<...>())`). `AutoMapper.Extensions.Microsoft.DependencyInjection` alohida paket endi kerak emas.
**Commit:** `b633a77`

## BUG-01 ✅ — DateTime Kind=Unspecified → PostgreSQL error (2026-03-12)
`AppDbContext.cs` ga `NormalizeDateTimeKinds()` metodi qo'shildi — `SaveChanges/Async` dan oldin barcha `DateTime` fieldlarni `DateTimeKind.Utc` ga normalize qiladi.

## BUG-41 ✅ — EPPlus license sozlanmagan → export funksiyalari runtime'da crash bo'lishi mumkin edi (2026-07-06)
**Sabab:** `ExportService.cs` konstruktorida `ExcelPackage.License.SetNonCommercialOrganization(...)` komment qilib qo'yilgan edi. EPPlus 8.x license o'rnatilmasa `new ExcelPackage()` bilan ishlaydigan HAR QANDAY export (Users, Groups, Payments, Attendance) runtime'da exception berishi mumkin.
**Tuzatish:** Komment ochildi, license doimiy o'rnatiladi. Role-based user export (FEAT-54) ishlab chiqish jarayonida topildi.

## BUG-42 ✅ — `/api/files/download` orqali Exports (PII+moliyaviy) fayllar login qilmasdan yuklab olinishi mumkin edi (2026-07-06)
**Sabab:** `FilesController.cs` dagi `[HttpGet("download")]` butunlay `[AllowAnonymous]` edi — sabab ProfilePictures `<img>` teglar orqali JWT header'siz ko'rsatilishi kerak edi, lekin bu himoyasizlik BARCHA fayl turlariga (shu jumladan Users/Groups/Payments/Attendance Excel exportlari) taalluqli bo'lib qolgan edi.
**Muhim topilma:** Dastlab barcha fayl turlariga (HomeworkAttachments, HomeworkSubmissions, LessonRecordings) login talab qilish rejalashtirilgan edi, lekin frontend tekshiruvida aniqlandiki `HomeworkDetail.vue` bu fayllarni oddiy `<a href target="_blank">` orqali ochadi (Bearer token YO'Q — faqat `apiClient` orqali so'rovlarda token bor). Shuning uchun cheklov FAQAT `Exports/` prefiksiga qaratildi (bu papka faqat yangi `apiClient`-based export dialog orqali ishlatiladi, eski `excel/users` va h.k. endpointlar frontend'da umuman chaqirilmaydi).
**Tuzatish:** `FilesController.DownloadFile` ichida `path` "Exports/" bilan boshlansa — `User.Identity.IsAuthenticated` + admin-darajali rol (Developer/CEO/SuperAdmin/Admin) tekshiriladi, aks holda 401/403. Boshqa fayl turlari (ProfilePictures, HomeworkAttachments, HomeworkSubmissions, LessonRecordings) o'zgarishsiz qoldi. Backup fayllar bu endpoint orqali umuman xizmat qilmaydi (faqat Telegram orqali) — xavfsiz edi, tasdiqlandi.
**Fayl:** `iBOS_Back/iBOS_Back/Controllers/Files/FilesController.cs:234-268`

## BUG-02 ✅ — File upload → DB save crash (FilesController) (2026-03-15)
**Sabab:** `FilesController.UploadLessonSessionHomework` `UpdateAsync` ni chaqirardi — partial DTO bilan 5xx berardi.
**Tuzatish:** Yangi `UpdateHomeworkAttachmentUrlAsync(sessionId, filePath)` metodi — faqat session topib, `HomeworkAttachmentUrl` yozadi. Interface `ILessonSessionService` + impl `LessonSessionService.cs`.

## BUG-03 ✅ — hasHomework=false → homework ma'lumotlari DBda qolib ketardi (2026-03-15)
**Sabab:** `ForAllMembers(srcMember != null)` — null qiymatlar AutoMapper skip qiladi.
**Tuzatish:** AutoMapper `HomeworkAttachmentUrl` uchun `?? string.Empty`; LessonEdit.vue da `hasHomework=false` holatda `''` yuboriladi (null emas); fayl o'chirish DB update **keyin**.

## BUG-04 ✅ — LessonAttendance "..." tugma yonida (2026-03-15)
**Sabab:** `el-table-column fixed="right"` — Element Plus ikkita DOM layer, tor columnda overflow.
**Tuzatish:** `fixed="right"` olib tashlandi, width `90 → 110`.

## BUG-05 ✅ — User yaratishda DbUpdateException (DateOfBirth Kind=Unspecified) (2026-03-15)
**Tuzatish:** `AutoMapperProfile.cs` da ikkala mapping: `CreateUserDto → User` va `UpdateUserDto → User` uchun `ForMember(DateOfBirth, DateTime.SpecifyKind(..., Utc))`.

## BUG-06 ✅ — LessonAttendance: til o'zgarganda status dropdown eski tilda qoladi (2026-03-15)
**Sabab:** `statusOptions` oddiy `const` massiv — `t()` bir marta chaqiriladi, muzlaydi.
**Tuzatish:** `const statusOptions = computed(() => [...])`.

## BUG-07 ✅ — HomeWork GetByIdAsync navigation'siz yuklash (2026-03-20)
**Sabab:** Base `GetByIdAsync` (Include yo'q) → `Session`, `Group`, `Student` null.
**Tuzatish:** `IHomeWorkRepository` + `HomeWorkRepository`: `GetByIdWithIncludesAsync` (Session→Group→GroupRoute→MainTeacher + Student).

## BUG-08 ✅ — SubmitHomeWork "Network error" (BeAValidUrl validator) (2026-03-20)
**Sabab:** `SubmitHomeWorkDtoValidator.BeAValidUrl()` disk path ni HTTP URL sifatida tekshirardi → fail.
**Tuzatish:** `BeAValidUrl` validator olib tashlandi → faqat `MaximumLength(1000)`.

## BUG-09 ✅ — DueDate UTC+5 timezone shift (5 soat xato) (2026-03-20)
**Sabab:** `rawDeadline + "Z"` → backend 5 soat xato saqlardi.
**Tuzatish (LessonEdit + LessonCreate):** Submit: `new Date(rawDeadline).toISOString()`; Pre-fill: `toPickerLocal(utcStr)` helper.

## BUG-11 ✅ — DueDate UTC+5 (LessonCreate + LessonEdit, Chrome/Windows) (2026-03-21)
**Sabab:** `new Date("YYYY-MM-DDTHH:mm:ss").toISOString()` — Chrome da string UTC deb tushunadi.
**Tuzatish:** Numeric constructor `new Date(y, mo-1, d, h, mi, s).toISOString()`.

## BUG-12 ✅ — Submit "Network error" (HomeworkSubmissions directory yo'q) (2026-03-21)
**Tuzatish:** `Directory.CreateDirectory(Path.GetDirectoryName(fullPath)!)` FileStream dan oldin.

## BUG-13 ✅ — Resubmitted deadline tekshirilmaydi (2026-03-21)
**Tuzatish:** `requiresDeadlineCheck = Assigned || Resubmitted`.

## BUG-14 ✅ — Return dialog eski feedback ni ko'rsatardi (2026-03-21)
**Tuzatish:** `openReturnDialog()` → `returnForm.feedback = ''` (avval `?? homework.feedback` edi).

## BUG-15 ✅ — GroupDetail: Parent ham teacher linkini bosa olardi (2026-03-21)
**Tuzatish:** `v-if="!isStudent"` → `v-if="!isStudent && !isParent"`.

## BUG-17 ✅ — FK_payments_users_updater_id violation (MonthlyPaymentService.Generate) (2026-03-25)
**Sabab:** `GeneratePendingPaymentsAsync` da `Payment` entity yaratilganda `UpdaterId` set qilinmagan → `Guid.Empty` default → FK fail.
**Tuzatish:** `MonthlyPaymentService.cs`: `UpdaterId = creatorId` qo'shildi.

## BUG-18 ✅ — EF Core duplicate tracking: Accept/AcceptAll Monthly Payment (2026-03-25)
**Sabab:** `Repository.Update(entity)` → `_dbSet.Update()` navigation graph ni to'liq kuzatadi. Bir nechta payment'da bir xil `PaidUser` bo'lganda, ikkinchi `Update()` chaqiruvida "already tracked" xatosi.
**Tuzatish:** `Repository.cs`: `_dbSet.Update(entity)` → `appDbContext.Entry(entity).State = EntityState.Modified` (faqat entity, graph emas). `UpdateRange` ham fix qilindi.

## BUG-19 ✅ — UserDetail: Parent "eye" tugmasi URL o'zgartirar, sahifa emas (2026-03-25)
**Sabab:** `fetchUser()` faqat `onMounted` da — Vue Router same-component reuse holatida `onMounted` qayta ishlamaydi.
**Tuzatish:** `UserDetail.vue`: `watch(() => route.params.id, (newId) => { if (newId) fetchUser() })` qo'shildi.

## BUG-20 ✅ — UserDetail payments: PaymentType "." orqali chiqardi (2026-03-25)
**Sabab:** `payTypeLabel` va `payTypeColor` da `MonthlyFee` case yo'q edi + PaymentType column 90px (tor).
**Tuzatish:** `UserDetail.vue`: `payTypeLabel` va `payTypeColor` ga `MonthlyFee` qo'shildi; column width `90 → 130`.

## BUG-21 ✅ — PaymentList: PaymentType "..." ellipsis (2026-03-25)
**Sabab:** PaymentType column `width="100"` — "Oylik to'lov" matniga tor.
**Tuzatish:** `PaymentList.vue`: column width `100 → 130`.

## BUG-16 ✅ — maxSubmissionCount o'zgartirsa ham studentlar uchun 3 qolardi (2026-03-23)
**Root cause (3 ta):**
1. `LessonSessionService.CreateAsync`: HomeWork bulk-create da `SubmissionMaxCount` set qilinmasdi (entity default 3 olardi).
2. `LessonSessionService.UpdateAsync`: Yangi talabalar uchun yaratilgan HomeWork larda ham yo'q edi.
3. `UpdateAsync`: Mavjud HomeWork larga `SubmissionMaxCount` yangilanmasdi.

**Tuzatish (`LessonSessionService.cs`):**
- `CreateAsync`: `SubmissionMaxCount = dto.ReSubmissionMaxCount` qo'shildi
- `UpdateAsync`: `snapshotReSubmissionMaxCount` qo'shildi
- `UpdateAsync`: Mavjud `existingHomeworks` ustida loop → `hw.SubmissionMaxCount = snapshotReSubmissionMaxCount` + `Update(hw)`
- Yangi talabalar uchun HomeWork ham `SubmissionMaxCount = snapshotReSubmissionMaxCount`

## Sessiya 2026-03-30/31 — Responsive + Dashboard Analytics

## BUG-22 ✅ — Mobile x-scroll va action buttons ko'rinmasligi (6 ta view) (2026-03-30)
**Sabab 1:** `class-name="hide-on-mobile"` CSS-only → `el-table` ustun kengligini DOM da hisobga oladi → x-scroll paydo bo'ladi.
**Sabab 2:** `actionsColumnWidth` mobile = 112px → 3 ta icon button (3×32 + 2×4 + 24px padding = 128px) sig'masdi.
**Sabab 3:** PaymentList `fixed="right"` ustun `background-color: transparent` → scroll orqasidagi kontent ko'rinardi.
**Tuzatish:** `v-if="!isMobile"` (DOM dan olib tashlash); `actionsColumnWidth` = 144px; PaymentList `td.el-table-fixed-column--right` ga explicit `bg-color`.

## BUG-23 ✅ — StatCard responsive (Teacher/Student/Parent dashboardlari) (2026-03-31)
**Sabab:** `:xs="12" :sm="6"` — tablet (768–992px) da 4 ta card uchun layout buzilardi.
**Tuzatish:** `StatCard.vue` + 4 dashboard: `:xs="12" :sm="12" :md="6"` + `row-gap: 16px`; icon 36px, font-size 14px mobile.

## BUG-24 ✅ — Dashboard Analytics PascalCase va hasTrend muammolari (2026-03-30)
**Sabab 1:** Backend `PropertyNamingPolicy = null` → JSON PascalCase, lekin frontend `overview.totalStudents` (camelCase) dan o'qirdi.
**Sabab 2:** `hasTrend = series.some(p => p.Count > 0)` → "Bugun" filtri 0-qiymatli grafikni yashirardi.
**Tuzatish:** Frontend `TotalStudents`, `ActiveGroups`, `TotalRevenueAllTime`, `RevenueThisMonth` (PascalCase); `hasTrend` sharti olib tashlandi.

## Sessiya 2026-04-02 — Role-Based Access Fixes

## BUG-25 ✅ — DashboardController class-level auth kumulativ muammo (2026-04-02)
**Sabab:** ASP.NET Core `[Authorize]` atributlari **kumulativ** — class-level `[Authorize(Policy = "SuperAdminOrHigher")]` + method-level `[Authorize(Policy = "TeacherOrHigher")]` → user IKKALASINI ham qondirishi kerak. Teacher → SuperAdminOrHigher emas → 403.
**Tuzatish:** `DashboardController.cs`: class → `[Authorize]` (oddiy); har admin endpointga alohida `[Authorize(Policy = "SuperAdminOrHigher")]` qo'shildi.

## BUG-26 ✅ — PaymentList: Student/Teacher rollar uchun keraksiz "permission" xabarlar (2026-04-02)
**Sabab:** `loadStatistics()` ham Student, ham Teacher uchun chaqirilar edi → 403 → `ElMessage.error` ko'rsatilardi.
**Tuzatish:** `PaymentList.vue`: stats cards `v-if="isDeveloper"`; `loadStatistics()` faqat `isDeveloper.value` holatda chaqiriladi.

## BUG-27 ✅ — Teacher/SupportTeacher barcha lesson va homeworklarni ko'rardi (2026-04-02)
**Sabab:** `LessonList.vue` va `HomeworkList.vue` teacher rollar uchun `teacherIds`/`teacherId` filter yubormasdi → backend barcha recordlarni qaytarardi.
**Tuzatish:**
- `LessonList.vue`: `loadSessions()` da `isTeacherLevel.value` bo'lsa `teacherIds = [authStore.user?.id]`
- `HomeworkList.vue`: `loadHomework()` da `isTeacherLevel.value` bo'lsa `teacherId = authStore.user?.id`

## Sessiya 2026-04-11 — DateTime UTC fix + Deploy buglar

## BUG-28 ✅ — DateTime Kind=Unspecified → PostgreSQL error (PaymentRepository) (2026-04-11)
**Sabab:** `PaymentRepository.cs` da `GetMonthlyFeePendingAsync` va `BuildQuery` metodlarida `from.Value` va `to.Value` → `DateTimeKind.Unspecified` — PostgreSQL `timestamp with time zone` faqat UTC qabul qiladi.
**Tuzatish:** 4 ta joy `DateTime.SpecifyKind(x, DateTimeKind.Utc)` bilan o'ralgan:
- `GetMonthlyFeePendingAsync`: `from.Value` va `to.Value`
- `BuildQuery`: `from.Value` va `to.Value`
**Fayl:** `iBOS_Back/iBOS_Back.Data/Repositories/Payments/PaymentRepository.cs`

## BUG-29 ✅ — DateTime Kind=Unspecified → PostgreSQL error (LessionSessionRepository) (2026-04-11)
**Sabab:** `LessionSessionRepository.cs` da `GetPagedFilteredAsync` da `.Date` property (`DateTimeKind.Unspecified`) va `BuildQuery` da raw `from.Value`/`to.Value` PostgreSQL xatosiga olib kelardi.
**Tuzatish:** 4 ta joy fix qilindi:
- `GetPagedFilteredAsync`: `dateFrom.Value.Date` → `DateTime.SpecifyKind(dateFrom.Value.Date, DateTimeKind.Utc)`; `dateTo.Value.Date.AddDays(1)` → `DateTime.SpecifyKind(..., DateTimeKind.Utc)`
- `BuildQuery`: `from.Value` va `to.Value` → `DateTime.SpecifyKind(x, DateTimeKind.Utc)`
**Fayl:** `iBOS_Back/iBOS_Back.Data/Repositories/Attendances/LessionSessionRepository.cs`

## BUG-30 ✅ — `auth.login` i18n translation key not found (2026-04-11)
**Sabab:** `src/router/index.ts` Login route da `meta: { title: 'auth.login' }` ishlatilgan, lekin `i18n/index.ts` da faqat `auth.loginSuccess` va `auth.loginError` mavjud edi — `auth.login` kaliti yo'q edi.
**Tuzatish:** `auth.login: { uz: 'Kirish', en: 'Login', ru: 'Вход' }` qo'shildi — `auth.loginSuccess` dan oldin.
**Fayl:** `iBOS_Front/src/i18n/index.ts`

## BUG-31 ✅ — upload_backend.py noto'g'ri local_dir yo'li (2026-04-11)
**Sabab:** `scripts/upload_backend.py` da `local_dir` eski/noto'g'ri yo'lni ko'rsatardi: `iBOS_Back\iBOS_Back\publish_output` — bu yo'l mavjud emas, `dotnet publish` aslida `iBOS_Back\publish_output` ga output beradi. Natijada eski (DateTime fix siz) backend yuklanayotgan edi.
**Tuzatish:** `local_dir = r'C:\Users\Oybek\Documents\Projects programming\IBOS\iBOS_CRM\iBOS_Back\publish_output'`
**Fayl:** `scripts/upload_backend.py`

## BUG-32 ✅ — VPS appsettings.Production.json noto'g'ri placeholder (2026-04-11)
**Sabab:** VPS `/var/www/ibos_crm/backend/appsettings.Production.json` eski placeholder qiymatlar bilan to'lgan edi: `Host=your-production-host`, noto'g'ri DB nomi `ibos_crm_prod`, CORS `ibos.uz/www.ibos.uz` — login uchun CORS error va DB connection error kelardi.
**Tuzatish:** To'g'ri qiymatlar yozildi — `Host=localhost`, `Database=ibos_crm`, `Username=ibos_user`, CORS `crm.ibos.uz` va `api.ibos.uz`. Paramiko orqali VPS ga yozildi + service restart.
**Eslatma:** `dotnet publish` + upload skripti har safar local `appsettings.Production.json` ni VPS ga ko'chiradi — VPS dagi maxfiy Telegram token larini UI (SystemSettings) orqali kiritish shart.

## Sessiya 2026-06-15 — UI/UX buglar (LOCAL ONLY — deploy qilinmagan)

## BUG-33 ✅ — el-table badge ".." artefakti (2026-06-15)
**Sabab:** Element Plus `.cell` elementida `overflow: hidden` — tor `width="90"` ustunda "Kutilmoqda", "Muzlatilgan" kabi uzun badge tekstlari kesib ".." ko'rsatilardi.
**Tuzatish (2 darajali):**
1. `UserDetail.vue`: payment status va group status ustunlari `width="90"` → `min-width="110"`
2. `main.css`: global root-cause fix — `.el-table .cell:has(> .el-tag:only-child) { overflow: visible; text-overflow: clip; }` — hozirgi va kelajakdagi barcha shunday joylarni qoplaydi
**Fayllar:** `iBOS_Front/src/views/users/UserDetail.vue`, `iBOS_Front/src/assets/styles/main.css`

## BUG-34 ✅ — Audit log DELETE — nima o'chirilgani ko'rinmaydi (2026-06-15)
**Sabab:** DELETE HTTP so'rovida body bo'lmaydi → middleware `OldValues=null` yozadi. `EntityId` ham hech qachon to'ldirilmagan edi.
**Tuzatish:**
- `AuditLoggingMiddleware.cs`: `ExtractEntityId(path)` helper metodi — URL path segmentlaridan GUID topib `EntityId` yozadi (masalan `/api/users/{guid}`)
- `AuditLogList.vue`: expand panelga "Tegishli obyekt" bloki — `EntityType — EntityId`, Delete bo'lganda `/settings/soft-delete` ga havola
- `i18n/index.ts`: `auditLog.affectedRecord` va `auditLog.viewDeleted` kalitlari
**Fayllar:** `iBOS_Back/iBOS_Back/Middlewares/AuditLoggingMiddleware.cs`, `iBOS_Front/src/views/settings/AuditLogList.vue`, `iBOS_Front/src/i18n/index.ts`
**Soft-delete muddati:** 7 kun (`softdelete.retention.days`), worker har 24 soatda tozalaydi.

## BUG-35 ✅ — Profile rasm ruxsati — Admin/CEO ham o'zgartira olardi (2026-06-15)
**Sabab:** `FilesController` `UploadProfilePicture`/`DeleteProfilePicture` da "owner OR AdminLevel" tekshiruvi — Admin, CEO, SuperAdmin ham boshqaning rasmini o'zgartira olardi.
**Tuzatish:**
- `FilesController.cs`: faqat `requesterId == userId || requesterRole == URole.Developer` — boshqa hamma 403
- `UserEdit.vue`: `canManageAvatar` computed — `authStore.user?.id === userId || isDeveloper.value`. Avatar bo'limi `v-if="canManageAvatar"` (Admin/CEO umuman ko'rmaydi)
**Fayllar:** `iBOS_Back/iBOS_Back/Controllers/Files/FilesController.cs`, `iBOS_Front/src/views/users/UserEdit.vue`

## BUG-36 ✅ — Tasdiqlangan oylik to'lovni qaytarish yo'q edi (PaymentList) (2026-06-15)
**Sabab:** `paymentsApi.revertConfirmedMonthly` allaqachon mavjud va UserDetail da ishlatilardi, lekin PaymentList UI da "Tasdiqlangan oylik to'lovlar" jadvalida ushbu tugma yo'q edi.
**Tuzatish:** `PaymentList.vue` tasdiqlangan oylik jadvaliga "Qaytarish" ustuni qo'shildi (Admin+ uchun, `v-if="isAdminLevel"`). `revertMonthlyPayment()` handler: confirm dialog → API call → jadval + statistika yangilash.
**Eslatma:** Ustunda `fixed="right"` ishlatilmadi (dark mode bg transparency bug — BUG-04 dan ma'lum pattern).
**Fayl:** `iBOS_Front/src/views/payments/PaymentList.vue`

## BUG-37 ✅ — Pagination client-side filtering (UserList, GroupList, GroupRouteList) (2026-06-15)
**Sabab:** `filteredX` computed property allaqachon paginated (15 ta) datani qayta filter qilardi — boshqa page lardagi ma'lumotlar ko'rinmasdi.
**Tuzatish (3 view, backend + frontend):**

**Backend:**
- `IPaginationRepository`: `GetPagedFilteredAsync` overload — `search`, `role/status/isActive` params
- `PaginationRepository`, `LGroupPaginationRepository`: `IQueryable` chaining bilan filter
- `IUserService/ILGroupService/ILGroupRouteService`: filter params qo'shildi
- `UserService/LGroupService/LGroupRouteService`: `GetPagedAsync` filter params qabul qiladi
- `UsersController/GroupsController/GroupRoutesController`: query string params parse + service ga uzatish

**Frontend:**
- `filteredUsers/filteredGroups/filteredGroupRoutes` computed OLIB TASHLANDI
- `:data="filteredX"` → `:data="X"` (jadvallar to'g'ridan-to'g'ri serverdagi datani ko'rsatadi)
- `applyFilters()` helper qo'shildi: `pagination.page = 1` → `fetchX()` (filter/search o'zgarganda 1-sahifaga qaytadi)
- `fetchX()` metodlari endi filter params backendga uzatadi
- `src/api/users.ts`, `groups.ts`, `groupRoutes.ts`: request params kengaytirildi

**VPS latency eslatmasi:** Frontend va Backend bir VPS'da (bir server), shuning uchun tarmoq latency amalda yo'q.

## BUG-38 ✅ — PaymentStatistics TotalAmount ichida MonthlyFee hisoblanardi (2026-06-15)
**Sabab:** `PaymentService.GetStatisticsAsync/ByGroup/ByUser` metodlarida `allPayments.Sum()` barcha payment type larni — `MonthlyFee` ham — hisobga olardi. Natijada PaymentsPage Jami summa (115M) Dashboard Jami daromad (46M) bilan to'g'ri kelmasdi.
**Muhim:** `MonthlyFee` — o'quvchi balansidan oylik to'lov uchun **yechiladi** (ichki hisobot), haqiqiy kirim emas. Haqiqiy kirim = faqat `Cash + Card + Online`.
**Tuzatish:** Uchala metodda `allPayments` dan keyin:
```csharp
var payments = allPayments.Where(p => p.PaymentType != PaymentType.MonthlyFee).ToList();
```
barcha hisob-kitoblar `payments` ustida bajariladi. `MonthlyFee` alohida "Tasdiqlangan oylik" bo'limida ko'rsatiladi.
**Fayl:** `iBOS_Back.Service/Services/Payments/PaymentService.cs` — commit `9f007c0`

## BUG-40 ✅ — Nginx config buzilishi: crm.ibos.uz ishlamay qoldi (2026-06-18)
**Sabab:** `iboscrm` nginx config Jun 14 da `server_name ibos.uz www.ibos.uz;` deb o'zgartirilgan (ehtimol fix_cors_vps script tomonidan). To'g'ri holat: `server_name crm.ibos.uz;` va `server_name api.ibos.uz;` bo'lishi kerak edi. Natijada: crm.ibos.uz uchun hech qanday nginx block yo'q → frontend yuklanmaydi; api.ibos.uz faqat HTTP port 80 da, HTTPS yo'q → frontend (`https://api.ibos.uz/api`) API ga ulanolmaydi.
**SSL cert:** `/etc/letsencrypt/live/crm.ibos.uz/` — ikkalasini qamrab oladi (SAN: `dns:api.ibos.uz, dns:crm.ibos.uz`).
**Tuzatish:** `/etc/nginx/sites-available/iboscrm` to'liq qayta yozildi:
- HTTP block: `crm.ibos.uz api.ibos.uz` → 301 HTTPS
- HTTPS frontend block: `crm.ibos.uz` + SSL (crm.ibos.uz cert)
- HTTPS API block: `api.ibos.uz` + SSL (crm.ibos.uz cert, SAN orqali) + proxy 5199
**Natija:** `https://crm.ibos.uz/` → 200 ✅, `https://api.ibos.uz/api/Auth/login` → 401 ✅

## BUG-39 ✅ — Stale build deploy: `dotnet publish` noto'g'ri papkadan (2026-06-16)
**Sabab:** `dotnet publish -o publish_output` loyiha subfolder `iBOS_Back\iBOS_Back\` ichidan ishga tushirilsa, output `iBOS_Back\iBOS_Back\publish_output\` ga tushadi. Lekin `upload_backend.py` `iBOS_Back\publish_output\` (repo root darajasi) dan o'qiydi — eski Jun 15 build doimiy yuklanib turardi. Gender filter, deep link va boshqa Jun 16 o'zgarishlari VPS ga yetib bormadi.
**Tuzatish:** `dotnet publish` har doim `iBOS_Back\` repo root dan ishga tushiriladi, csproj yo'li explicit beriladi:
```
cd iBOS_Back
dotnet publish iBOS_Back\iBOS_Back.Server.csproj -c Release -o publish_output
```
Deploy qilishdan oldin `publish_output\` papkasi timestamp tekshiriladi. Deploy dan keyin productionda real funksional tekshiruv (shunchaki 200 emas) bajariladi.
**Qoida:** [bugs_deploy_publish_path.md](bugs_deploy_publish_path.md) — Critical Rules ga ham qo'shilgan.
