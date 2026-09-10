# iBOS CRM Project Memory

## Critical Rules
- [feedback_no_servers.md](feedback_no_servers.md) — Server ishga tushirma; yagona istisno: HawkScan uchun customsync-server (2026-09-07)
- [feedback_language.md](feedback_language.md) — Faqat o'zbek tilida javob ber
- [feedback_no_coauthor.md](feedback_no_coauthor.md) — Commit message'larga "Co-Authored-By: Claude" qatorini hech qachon qo'shma
- [bugs_deploy_publish_path.md](bugs_deploy_publish_path.md) — `dotnet publish` ALBATTA repo root (`iBOS_Back\`) dan, csproj explicit berib ishga tushirilsin
- [feedback_single_session.md](feedback_single_session.md) — spawn_task ishlatma, hamma ish shu chatda bo'lsin (2026-07-06)
- [feedback_model_split.md](feedback_model_split.md) — Implement Sonnet 5 da, tekshiruv Opus 5 da (2026-08-25)
- [feedback_terse_reports.md](feedback_terse_reports.md) — Uzun log ko'chirmang, qisqa/aniq hisobot (2026-08-26)
- [feedback_no_artifacts.md](feedback_no_artifacts.md) — Artifact so_ralmasa qilma, oddiy matn + lokal fayl (2026-08-27)
- [feedback_no_heavy_builds.md](feedback_no_heavy_builds.md) — To'liq tdesktop build'ini agentlar emas, faqat foydalanuvchi yurgizadi (2026-09-07)

## Project Structure
- **Backend**: .NET 8 API at `iBOS_Back/` — port 5199
- **Frontend**: Vue 3 + Vite + Element Plus at `iBOS_Front/` — port 5173
- **Database**: PostgreSQL `localhost:5432`, database `ibos_crm`
- **Auth**: JWT (lifetime DB dan o'qiladi, rol bo'yicha), Bearer token

## Key Paths
- Controllers: `iBOS_Back/iBOS_Back/Controllers/`
- Services: `iBOS_Back/iBOS_Back.Service/Services/`
- DTOs: `iBOS_Back/iBOS_Back.Service/DTOs/`
- AutoMapper: `iBOS_Back/iBOS_Back.Service/Common/Mapping/AutoMapperProfile.cs`
- Frontend API: `iBOS_Front/src/api/`
- Frontend views: `iBOS_Front/src/views/`
- i18n: `iBOS_Front/src/i18n/`

## User Preferences
- Uzbek language in backend comments/messages
- Role hierarchy: Developer > CEO > SuperAdmin > Admin > Teacher > SupportTeacher > Student > Parent

## Detailed References
- [bugs_fixed.md](bugs_fixed.md) — BUG-01 → BUG-46: barcha tuzatilgan xatolar
- [bugs_pending.md](bugs_pending.md) — BUG-A…G: barchasi hal qilindi ✅
- [bugs_git_divergence.md](bugs_git_divergence.md) — iBOS_Back "Oybek" branch divergensiyasi (2026-07-06) va yechimi
- [features_completed.md](features_completed.md) — FEAT-01 → FEAT-54: barcha bajarilgan featurelar
- [features_pending.md](features_pending.md) — hozircha bo'sh
- [architecture_patterns.md](architecture_patterns.md) — AutoMapper, DateTime UTC, DI, i18n, patterns
- [PRD.md](PRD.md) — To'liq loyiha hujjati (status, roadmap, modullar)

## ✅ Oxirgi Deploy — 2026-06-16
Gender filter (BUG-39 stale build aniqlanib to'g'ri `dotnet publish` bilan qayta) + Telegram deep link + MonthlyFee fix — barchasi VPS ga deploy qilindi ✅

## 🔜 Deploy kutilmoqda — 2026-07-06 (git'ga push qilindi, VPS'ga hali deploy qilinmagan)
FEAT-54 (role-based Excel export) + BUG-42..46 (Exports/ xavfsizlik, AutoMapper 16.1.1, pagination OrderBy, MonthlyPayment regenerate-guard, Dashboard period-filter) — ikkala repo (`iBOS_Back`, `iBOS_Front`) branch `Oybek` ga commit+push qilindi. Backend'da git divergensiya bor edi, [[bugs_git_divergence]] ga muvofiq hal qilindi. Foydalanuvchi alohida buyruq berganda VPS'ga deploy qilinadi.

## 🔧 Nginx fix — 2026-06-18 (BUG-40)
`crm.ibos.uz` ishlamay qoldi: nginx config Jun 14 da buzilgan (server_name ibos.uz deb o'zgargan). Tuzatildi: `/etc/nginx/sites-available/iboscrm` to'g'ri config bilan qayta yozildi. SSL: crm.ibos.uz cert (SAN: api.ibos.uz ham). Backup: `iboscrm.bak`.

## Production Server
- **SSH**: `ssh root@109.199.108.248` | **Service**: `iboscrm`
- **Backend**: `/var/www/ibos_crm/backend/` | **Frontend**: `/var/www/ibos_crm/frontend/`
- **DB**: `psql -U ibos_user -h 127.0.0.1 -d ibos_crm`
- **Restart**: `sudo systemctl restart iboscrm`
- **appsettings.Production.json**: CORS `crm.ibos.uz`, DB `ibos_user@localhost/ibos_crm`

## 🔜 Keyingi Sessiya — FEAT-50: Backup Management UI + Telegram

**Backend:**
- Yangi entity: `BackupRecord` (Id, FileName, FilePath, FileSizeBytes, BackupType, CreatedDate, CustomName, IsManual)
- Enum: `BackupType` (Daily/Weekly/Monthly/Manual)
- `BackupService`: GetPaged, CreateManual, UpdateMetadata, Delete (disk+DB), GetDownloadStream, SyncDiskToDb
- `BackupsController`: `[DeveloperOnly]` — GET list, POST create, PUT edit, DELETE, GET download, GET disk-scan
- `DatabaseBackupWorker` yangilanadi: har backup yaratganda `BackupRecord` DB ga yozadi

**Frontend:** `BackupList.vue` (`/settings/backups`) — search, filter (type), sort, create dialog, edit dialog, delete confirm, download, disk-sync

**Telegram BOT:**
- `/backups` — oxirgi 10 ta | `/backup create daily|weekly|monthly [name]`
- `/backup delete <name>` — 2-qadam confirm | `/backup get <name>` — ≤50MB yuborish yoki link

**Muhim:** Race condition → `SemaphoreSlim(1,1)` lock; Path traversal → allowed dir check; 50MB limit → graceful message

## Important Patterns

### SystemSettings AutoMapper (Muhim!)
`Group` field → DTO `Category` field. Explicit `ForMember` shart:
```csharp
CreateMap<SystemSetting, SystemSettingDto>()
    .ForMember(dest => dest.Category, opt => opt.MapFrom(src => src.Group));
```

### BackgroundService Scope Pattern
BackgroundService — Singleton. ISystemSettingsService — Scoped.
Har loop: `using var scope = _serviceProvider.CreateScope()` → scope dan resolve.

### EF Core Update Pattern
`Repository.Update(entity)` → `appDbContext.Entry(entity).State = EntityState.Modified`
Navigation property li entity larda duplicate tracking xatosini oldini oladi.

### TelegramBotClient Init
`GetBotContextAsync()` — har chaqiruvda token DB dan o'qib, client yaratadi (runtime token yangilanishiga imkon).
`File` nomi to'qnashuvi: har doim `System.IO.File` explicit yozish!

### Parent Telegram Notification (allaqachon implement)
`AttendanceNotificationService.cs` + `HomeworkNotificationService.cs` — fire-and-forget `Task.Run`.
Trigger: `LessonSessionService.cs:565,819` (davomat), `HomeWorkService.cs:136,427` (vazifa).
Agar "DbContext disposed" xatosi chiqsa → `IServiceScopeFactory` bilan yangi scope.

### Responsive el-table Pattern
`class-name="hide-on-mobile"` EMAS → `v-if="!isMobile"` (DOM dan olib tashlash).
`actionsColumnWidth` = 144px (mob+tab) — 3 ta icon button uchun.
`fixed="right"` ustunlarda explicit `background-color` (transparent bug).

## File Upload Endpoints
- `POST /api/Files/lesson-session-homework/{id}` — dars attachment
- `POST /api/Files/homework-submission/{id}` — talaba submission
- `POST /api/Files/profile-picture/{id}` — profil rasmi
- `DELETE /api/Files?path=...` — o'chirish (har doim DB update keyin!)
