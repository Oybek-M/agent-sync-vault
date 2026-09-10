# Walkthrough — Task 6b: Rolga asoslangan avtorizatsiya va tezkor bekor qilish

Ushbu hujjatda Task 6b doirasida amalga oshirilgan ishlar, integratsion testlar va qo'llanilgan yechimlar umumlashtiriladi.

## Amalga Oshirilgan Ishlar

1. **Ma'lumotlar sxemasi yangilandi**:
   - `devices` jadvaliga `role` (default `'device'`) ustuni qo'shildi.
   - `enrollment_codes` jadvaliga `grants_role` (default `'device'`) ustuni qo'shildi.
   - Buni ta'minlash uchun `AddAuthorizationRoles` nomli yangi EF Core migratsiyasi qo'shildi.

2. **Core Services yangilandi**:
   - `DeviceService.cs` dagi `EnrolledDevice` recordi `Role` maydoni bilan yangilandi.
   - `CreateEnrollmentCodeAsync`ga rol argumenti qo'shildi, natijada admin ulovchi kodlar yaratish imkoni paydo boildi.
   - `RedeemAsync` ichida grants_role atomar claim tranzaksiyasi buzilmagan holda so'rab olindi va yangi qurilmaga o'rnatildi.
   - `SettingsService.cs` default sozlamalaridagi `auth.jwt_lifetime_minutes` qiymati `15` ga o'zgartirildi.

3. **In-Memory Revocation Cache joriy etildi**:
   - `CustomSync.Services` loyihasi ichida circular dependency xatoligini oldini olish maqsadida `DeviceRevocationCache` sinfi yaratildi.
   - `Program.cs` startapida bekor qilingan (revoked) qurilmalar ID'lari bazadan keshga yuklandi.
   - `DeviceService.RevokeAsync` bekor qilingan qurilmalarni keshga qo'shadigan qilib yangilandi.
   - `JwtBearerEvents.OnTokenValidated` hodisasi orqali keshdagi bekor qilingan qurilmalardan kelayotgan JWT tokenlar darhol rad etiladigan bo'ldi (database roundtrip'larsiz).

4. **Avtorizatsiya va Endpointlar cheklovlari**:
   - JWT tokeniga `ClaimTypes.Role` sifatida qurilmaning roli yozildi.
   - `Program.cs` da `admin` siyosati (policy) qo'shildi.
   - `GET /devices`, `POST /devices/codes` va `/settings` endpointlariga admin roli talab etilishi belgilandi (`RequireAuthorization("admin")`).
   - `DELETE /devices/{deviceId}` endpointida faqat o'z qurilmasini bekor qilish yoki admin bo'lishi tekshirildi.

5. **Integratsion testlar yozildi**:
   - `tests/CustomSync.Tests/AuthorizationTests.cs` fayli orqali 6 ta integratsion test qo'shildi va barcha testlar muvaffaqiyatli yakunlandi.
   - `DeviceAuthTests.cs` dagi `new DeviceService` chaqiruvlari yangilandi.

## Test Natijalari

Barcha 33 test muvaffaqiyatli o'tdi:

```bash
Passed!  - Failed:     0, Passed:    33, Skipped:     0, Total:    33, Duration: 2 s - CustomSync.Tests.dll (net8.0)
```

Build muvaffaqiyatli yakunlandi:
- 0 Warning
- 0 Error

## Commit ma'lumotlari

```bash
git show --stat HEAD
```
```text
commit 59f2de791e86dbe101aaeef78279badf7e3d784f
Author: Oybek-M <muxtaraliyevoybek@gmail.com>
Date:   Thu Aug 27 14:11:49 2026 +0500

    feat: add role-based authorization and fast device revocation
    
    Implements authorization roles (device and admin), maps corresponding
    endpoint policies, and adds an in-memory revocation cache for
    immediate session validation.
    
    Key changes:
    - Created EF migration to add role and grants_role to devices and enrollment_codes tables.
    - Updated DeviceService to read grants_role during code redeem, and return the role on enroll/refresh.
    - Added role claim verification to JwtIssuer.
    - Set up "admin" policy and wired JwtBearerEvents to immediately reject revoked deviceIds using a singleton cache.
    - Mapped GET /devices, POST /codes, /settings GET/PUT to admin policy; self-revoke or admin on DELETE.
    - Set default auth.jwt_lifetime_minutes to 15.
    - Created DeviceRevocationCache inside CustomSync.Services to prevent circular dependencies.
    - Added 6 integration tests in AuthorizationTests to verify role policies and immediate revocation.

 src/CustomSync.Api/Auth/JwtIssuer.cs               |   7 +-
 src/CustomSync.Api/Endpoints/DeviceEndpoints.cs    |  12 +-
 src/CustomSync.Api/Endpoints/SettingsEndpoints.cs  |   2 +-
 src/CustomSync.Api/Program.cs                      |  31 +-
 src/CustomSync.Data/Entities/DeviceEntity.cs       |   1 +
 .../Entities/EnrollmentCodeEntity.cs               |   1 +
 ...0260827090832_AddAuthorizationRoles.Designer.cs | 359 +++++++++++++++++++++
 .../20260827090832_AddAuthorizationRoles.cs        |  40 +++
 .../Migrations/SyncDbContextModelSnapshot.cs       |  10 +
 src/CustomSync.Services/DeviceRevocationCache.cs   |  16 +
 src/CustomSync.Services/DeviceService.cs           |  45 +--
 src/CustomSync.Services/SettingsService.cs         |   2 +-
 tests/CustomSync.Tests/AuthorizationTests.cs       | 109 +++++++
 tests/CustomSync.Tests/DeviceAuthTests.cs          |   6 +-
 14 files changed, 610 insertions(+), 31 deletions(-)
```
