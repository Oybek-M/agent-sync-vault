---
name: architecture_patterns
description: iBOS CRM muhim arxitektura patternnlar, eslatmalar va qoidalar
type: project
---

## AutoMapper

- `ForAllMembers(srcMember != null)` — clearing uchun `''` yubor, `null` emas (null skip qilinadi)
- Har yangi `DateTime` field uchun explicit `ForMember` + `DateTime.SpecifyKind(..., Utc)`
- Clearing pattern: `HomeworkAttachmentUrl` uchun `?? string.Empty` — `ForAllMembers` dan **oldin**

## DateTime / UTC

- `AppDbContext.NormalizeDateTimeKinds()` — `SaveChanges/Async` dan oldin barcha DateTime → Utc
- `el-date-picker` `value-format="YYYY-MM-DDTHH:mm:ss"` → local time beradi
- Submit da: `new Date(y, mo-1, d, h, mi, s).toISOString()` (numeric constructor — har OS da local time)
- Pre-fill da: `toPickerLocal(utcStr)` helper (UTC → local string for picker)
- Hech qachon `rawString + "Z"` qilma (Chrome UTC deb tushunadi)

## File Delete Order

Har doim DB update **muvaffaqiyatidan keyin** fayl o'chir — hech qachon oldin.

## i18n Reaktivlik

`t()` ishlatilgan static massivlarni `computed()` ichiga o'ra:
```ts
// Noto'g'ri:
const statusOptions = [{ label: t('foo'), value: 1 }]
// To'g'ri:
const statusOptions = computed(() => [{ label: t('foo'), value: 1 }])
```

## Dependency Injection (Concrete DI)

Interface + concrete ikkalasi uchun `AddScoped` kerak bo'lganda:
```csharp
builder.Services.AddScoped<ILGroupPaginationRepository, LGroupPaginationRepository>();
builder.Services.AddScoped<LGroupPaginationRepository>(); // concrete ham
```

## Role-Based Service Filtering

```csharp
var role = Enum.Parse<URole>(_currentUserService.GetCurrentUserRole());
switch (role)
{
    case URole.Student: // faqat o'zi
    case URole.Parent:  // bo'sh yoki farzandlar
    default:            // Admin+ → all
}
```

## GetByIdWithIncludesAsync Pattern

Navigation property kerak bo'lganda base `GetByIdAsync` o'rniga alohida metod:
```csharp
Task<HomeWork?> GetByIdWithIncludesAsync(Guid id, CancellationToken ct);
// Implementation: .Include(hw => hw.Student).Include(hw => hw.Session).ThenInclude(s => s.Group)...
```

## JSON Array Format (.NET → Frontend)

`ReferenceHandler.Preserve` → arrays: `{ "$id": "1", "$values": [...] }`
Frontend mapper: `Array.isArray(data) ? data : data?.$values ?? []`

## HomeWorkStatus Enum

```
Assigned=0, Submitted=1, Late=2, Graded=3, Resubmitted=4, Returned=5
```

## Deadline Bypass Mantig'i

- `Assigned` / `Resubmitted` → deadline tekshiriladi
- `Returned` / `Graded` → teacher ruxsat → bypass (student qayta topshira oladi)

## LessonSession Entity vs DTO Name Mismatches

- Entity `LessonDate` ↔ DTO `LessonSessionDate`
- Entity `HasHomework` ↔ DTO `HasHomeWork`
- Entity `HomeworkTitle` ↔ DTO `HomeWorkTitle`
- Entity `HomeworkDescription` ↔ DTO `HomeWorkDescription`
- Entity `StartTime`/`EndTime` → DTO `StartDate`/`EndDate`

## Validator URL vs Path

Disk path bo'lishi mumkin bo'lgan fieldlar uchun `BeAValidUrl` emas, faqat `MaximumLength(1000)`.

## UpdateXxxUrlAsync Pattern (BUG-02)

File upload dan keyin DB ga yozish uchun lightweight metod:
```csharp
Task UpdateHomeworkAttachmentUrlAsync(Guid sessionId, string filePath, CancellationToken ct);
// Faqat entity topib, bir field yozib, SaveChanges — to'liq UpdateAsync emas
```
