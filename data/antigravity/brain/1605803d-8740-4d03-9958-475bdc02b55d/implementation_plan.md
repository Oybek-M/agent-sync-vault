# Task 6b: Rolga asoslangan avtorizatsiya va tezkor bekor qilish (Revocation)

Ushbu reja `Task 6b` topshiriqlarini bajarish uchun tayyorlandi. Bunda qurilmalar rollari (`device` yoki `admin`), endpoint avtorizatsiyalari, JWT rollar va in-memory bekor qilingan qurilmalar keshini (`DeviceRevocationCache`) qo'shish ko'zda tutilgan.

## User Review Required

> [!IMPORTANT]
> - **Yangi Migratsiya**: `devices` jadvaliga `role` va `enrollment_codes` jadvaliga `grants_role` ustunlarini qo'shuvchi yangi migratsiya qo'shiladi. Eski migratsiyalarni o'chirish yoki tahrirlash taqiqlanadi.
> - **In-memory Revocation Cache**: Bekor qilingan qurilmalarni tezkor tekshirish uchun singleton `DeviceRevocationCache` yaratiladi. Dastur startapida bekor qilingan qurilmalar ro'yxati bazadan o'qilib keshga yuklanadi. `DeviceService.RevokeAsync` chaqirilganda, keshga ham qo'shiladi. Bu esa har bir push/pull so'rovida bazaga ortiqcha so'rov yubormaslikni ta'minlaydi.
> - **Izoh (Revocation Cache Limitation)**: Kesh in-memory bo'lganligi sababli, faqat bitta jarayon (single-instance) uchun ishlaydi. Ko'p instansiyali loyihalarda PostgreSQL LISTEN/NOTIFY orqali keshni sinxronlash talab etiladi, bu keyingi bosqichlarda (plan 04/06) hal qilinishi belgilangan va hozircha faqat izoh sifatida yoziladi.
> - **Settings default**: `auth.jwt_lifetime_minutes` kesh default qiymati `60` dan `15` ga o'zgartiriladi.

## Open Questions

Hech qanday ochiq savollar yo'q.

## Proposed Changes

### Database & Entities

---

#### [MODIFY] [DeviceEntity.cs](file:///C:/Users/Oybek/Documents/Projects%20programming/Telegram/customsync-server/src/CustomSync.Data/Entities/DeviceEntity.cs)
`Role` maydoni qo'shiladi (default `'device'`).

#### [MODIFY] [EnrollmentCodeEntity.cs](file:///C:/Users/Oybek/Documents/Projects%20programming/Telegram/customsync-server/src/CustomSync.Data/Entities/EnrollmentCodeEntity.cs)
`GrantsRole` maydoni qo'shiladi (default `'device'`).

#### [NEW] [AddAuthorizationRoles Migration](file:///C:/Users/Oybek/Documents/Projects%20programming/Telegram/customsync-server/src/CustomSync.Data/Migrations)
Yangi migratsiya qo'shiladi.

---

### Core Services

---

#### [MODIFY] [DeviceService.cs](file:///C:/Users/Oybek/Documents/Projects%20programming/Telegram/customsync-server/src/CustomSync.Services/DeviceService.cs)
- `EnrolledDevice` recordi `Role` maydonini oladi.
- `CreateEnrollmentCodeAsync`ga `string role = "device"` argumenti qo'shiladi.
- `RedeemAsync` ichida tranzaksiyadan oldin `GrantsRole` o'qib olinadi va yangi qurilmaga o'tkaziladi.
- `DeviceRevocationCache` xizmati constructor orqali bog'lanadi va `RevokeAsync` chaqirilganda keshga `Add` qilinadi.

#### [MODIFY] [SettingsService.cs](file:///C:/Users/Oybek/Documents/Projects%20programming/Telegram/customsync-server/src/CustomSync.Services/SettingsService.cs)
`auth.jwt_lifetime_minutes` default qiymati `15` ga o'zgartiriladi.

---

### Web API & Auth

---

#### [NEW] [DeviceRevocationCache.cs](file:///C:/Users/Oybek/Documents/Projects%20programming/Telegram/customsync-server/src/CustomSync.Api/Auth/DeviceRevocationCache.cs)
In-memory tezkor bekor qilish keshi sinfi.

```csharp
using System.Collections.Concurrent;

namespace CustomSync.Api.Auth;

public sealed class DeviceRevocationCache
{
    private readonly ConcurrentDictionary<string, byte> _revoked = new();

    public bool IsRevoked(string deviceId) => _revoked.ContainsKey(deviceId);
    public void Add(string deviceId)       => _revoked[deviceId] = 0;

    public void Load(IEnumerable<string> revokedDeviceIds)
    {
        foreach (var id in revokedDeviceIds) _revoked[id] = 0;
    }
}
```

#### [MODIFY] [JwtIssuer.cs](file:///C:/Users/Oybek/Documents/Projects%20programming/Telegram/customsync-server/src/CustomSync.Api/Auth/JwtIssuer.cs)
`IssueAsync` metodiga `string role` qo'shiladi va u JWT claim'lari ichida `ClaimTypes.Role` sifatida yoziladi.

#### [MODIFY] [Program.cs](file:///C:/Users/Oybek/Documents/Projects%20programming/Telegram/customsync-server/src/CustomSync.Api/Program.cs)
- `DeviceRevocationCache` singleton sifatida ro'yxatga olinadi.
- Startupda bekor qilingan qurilmalar keshga yuklanadi.
- JwtBearer validatsiya qismida `OnTokenValidated` hodisasi orqali kesh tekshiriladi va bekor qilingan bo'lsa `ctx.Fail` chaqiriladi.
- `--create-enrollment-code` argumenti `--admin` flagini ham qabul qiladigan qilib kengaytiriladi.
- `admin` siyosati (policy) qo'shiladi.

#### [MODIFY] [DeviceEndpoints.cs](file:///C:/Users/Oybek/Documents/Projects%20programming/Telegram/customsync-server/src/CustomSync.Api/Endpoints/DeviceEndpoints.cs)
- `/enroll` va `/refresh` endpoints javoblarida `EnrolledDevice` rollari ishlatiladi.
- `GET /devices` va `POST /devices/codes` admin siyosatini talab qiladi.
- `DELETE /devices/{deviceId}` faqat admin yoki chaqiruvchining o'z `deviceId` si uchun ruxsat etiladi.

#### [MODIFY] [SettingsEndpoints.cs](file:///C:/Users/Oybek/Documents/Projects%20programming/Telegram/customsync-server/src/CustomSync.Api/Endpoints/SettingsEndpoints.cs)
Barcha settings endpointlari admin siyosatini talab qiladi (`RequireAuthorization("admin")`).

---

### Tests

---

#### [NEW] [AuthorizationTests.cs](file:///C:/Users/Oybek/Documents/Projects%20programming/Telegram/customsync-server/tests/CustomSync.Tests/AuthorizationTests.cs)
Yangi testlar yoziladi:
- Device role -> `POST /devices/codes` => 403 Forbidden
- Admin role -> `POST /devices/codes` => 200 OK
- Device role -> `PUT /settings/{key}` => 403 Forbidden
- Device -> `DELETE` o'z deviceId si => 204 NoContent
- Device -> `DELETE` boshqa deviceId => 403 Forbidden
- Revoked token -> Protected endpoint => 401 Unauthorized (darhol bekor qilish tekshiruvi)

## Verification Plan

### Automated Tests
1. Testlarni yozib, ularning yiqilishini ko'rish (K6 TDD).
   `dotnet test --filter AuthorizationTests`
2. Implementatsiyani amalga oshirib, barcha 33 test o'tishini tasdiqlash.
   `dotnet test`
3. Kompilyatsiya warning'lari yo'qligini tekshirish:
   `dotnet build`
