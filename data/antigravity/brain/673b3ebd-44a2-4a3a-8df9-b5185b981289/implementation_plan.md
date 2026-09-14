# Plan 04 Task 6 — Tekshiruvdan chiqqan tuzatishlar (K1–K3, T1–T3, Mayda ishlar)

Ushbu reja `customsync-server` dagi `PurgeService` va `PurgeSafetyTests` kodlarini tekshiruvda aniqlangan 3 ta kod xatosi (K1–K3), 3 ta test bo'shlig'i (T1–T3) va mayda yaxshilanishlar bo'yicha tuzatishga qaratilgan.

## User Review Required

> [!IMPORTANT]
> - `ConfirmAsync` arxivlangan yozuvlarni o'chirishdan oldin bazadagi joriy qatorlarni `RetentionEvaluator.Evaluate` orqali qayta tekshiradi. Agar run kutilayotgan davrda operator `never_delete` qo'shgan bo'lsa yoki siyosat bekor qilingan bo'lsa, o'sha yozuvlar o'chirilmaydi.
> - `SweepOrphanedMediaAsync` alohida `public` metodga chiqariladi va yozuvlar o'chirilishidan mustaqil qisqa tranzaksiyada `LOCK TABLE record_media IN SHARE MODE` bilan atomar ishlaydi. Bu oraliqda klient push'lari kelib qolsa, blob o'chib ketishining oldi olinadi.
> - Keyset sahifalash (`received_at, seq`) orqali eng eski 50 000 nomzod skan qilinib, `never_delete` himoyasi ostidagi yozuvlar yangiroq yaroqli yozuvlarning o'chishini to'sib qo'ymasligi (starvation) kafolatlanadi.

## Proposed Changes

### 1. `PurgeService.cs` (`src/CustomSync.Services/Storage/PurgeService.cs`)

#### [MODIFY] [PurgeService.cs](file:///C:/Users/Oybek/Documents/Projects%20programming/Telegram/customsync-server/src/CustomSync.Services/Storage/PurgeService.cs)

1. **K1 va kodni umumlashtirish:**
   - `LoadEvaluationContextAsync`: Siyosatlar, `retention.min_days` va `retention.<kind>_days` ni bitta kontekst obyektiga (`RetentionEvaluationContext`) yuklaydi.
   - `FilterMatchedRecordsAsync`: Berilgan yozuvlar ro'yxatini `record_media` mavjudligini aniqlab, `RetentionEvaluator.Evaluate` dan o'tkazadi va faqat `ShouldAct && PolicyId == expectedPolicyId` bo'lganlarini qaytaradi.
   - `ConfirmAsync`: Arxivdagi yozuvlarga mos keladigan bazadagi qatorlarni `FilterMatchedRecordsAsync` orqali qayta tekshiradi. `never_delete` qo'shilgan yozuvlar o'chirilmaydi.

2. **K2 va yetim bloblarni xavfsiz tozalash:**
   - `SweepOrphanedMediaAsync(DateTime now, CancellationToken ct = default)` metodini yaratish (public).
   - Qisqa tranzaksiya ichida `LOCK TABLE record_media IN SHARE MODE;` chaqirib, quyidagi bitta atomar so'rovni bajarish:
     ```sql
     DELETE FROM media_blobs mb
     WHERE mb.orphaned_at IS NOT NULL
       AND mb.orphaned_at <= @cutoff
       AND NOT EXISTS (
           SELECT 1 FROM record_media rm WHERE rm.hash = mb.hash
       )
     RETURNING mb.storage_path;
     ```
   - Tranzaksiya commit bo'lgandan so'ng qaytgan `storage_path` bo'yicha diskdagi fayllarni o'chirish.
   - `DeleteRecordsAndCleanMediaAsync` da yangi o'chgan yozuvlar bo'yicha `orphaned_at = @now` belgilanib, tranzaksiya commit qilingach, `await SweepOrphanedMediaAsync(now, ct)` chaqiriladi.

3. **K3 — Keyset sahifalash:**
   - `GetMatchedRecordsAsync` metodida `Take(limit)` o'rniga keyset pagination (`WHERE (r.received_at > cr OR (r.received_at == cr AND r.seq > cs))`) kiritiladi.
   - `MaxScanLimit = 50_000`, `pageSize = Math.Clamp(limit, 100, 1000)`. Skan `matched.Count >= limit` yoki nomzodlar tugaguncha yoki 50 000 ta nomzod ko'rib chiqilguncha davom etadi.

4. **T3 va istisnolarni ro'yxatga olish:**
   - `internal static void VerifyArchiveRecordCount(int actualCount, int expectedCount)` metodi ajratiladi.
   - `ExecuteAsync` da arxiv yaratish va target yuklash bosqichlaridagi istisnolar ushlanib, `ArchiveRunEntity` ga `status = failed_verification` yoki `failed_upload` bilan yoziladi va saqlanadi.

5. **Mayda yaxshilanishlar:**
   - `ConfirmAsync` da `!stream.CanSeek` bo'lsa (S3 targetlar), oqimni temp faylga ko'chirib, o'sha yerdan SHA va `CmxReader` bilan o'qish.
   - `ConfirmAsync` da statusni atomar yangilash:
     `UPDATE archive_runs SET status='completed', ... WHERE run_id=@id AND status='awaiting_confirmation'`. Agar 0 qator yangilansa, `InvalidOperationException` tashlash.

---

### 2. `PurgeSafetyTests.cs` (`tests/CustomSync.Tests/PurgeSafetyTests.cs`)

#### [MODIFY] [PurgeSafetyTests.cs](file:///C:/Users/Oybek/Documents/Projects%20programming/Telegram/customsync-server/tests/CustomSync.Tests/PurgeSafetyTests.cs)

1. **K1 testi (`Confirm_re_evaluates_retention_protecting_newly_added_never_delete`):**
   - `ManualDownloadTarget` orqali `ExecuteAsync` qilinadi -> status `awaiting_confirmation`.
   - Keyin o'sha peer uchun `never_delete` siyosati qo'shiladi.
   - `ConfirmAsync` chaqiriladi -> yozuv o'chmaydi (`DeletedCount = 0`, yozuv bazada qoladi).

2. **K2 testi (`Sweep_orphaned_media_atomic_not_exists_check`):**
   - 25 soat oldin yetim bo'lgan blob yaratiladi.
   - Yangi yozuv orqali unga havola qo'shiladi (`RecordMedia`).
   - `SweepOrphanedMediaAsync` chaqiriladi -> blob o'chirilmaydi.

3. **K3 testi (`Candidate_starvation_keyset_skips_protected_and_deletes_eligible`):**
   - 6 ta eski yozuv `never_delete` peer'ida, 1 ta yangiroq yozuv oddiy peer'da yaratiladi.
   - `limit = 5` bilan purge chaqiriladi.
   - Oddiy peer'dagi yozuv muvaffaqiyatli topiladi va o'chiriladi.

4. **T1 testi (`Execute_policy_id_mismatch_never_deletes_record_won_by_higher_priority`):**
   - Prioriteti 20 bo'lgan `archive_then_delete` va prioriteti 10 bo'lgan `delete_only` siyosati yaratiladi.
   - Mos yozuv qo'shiladi.
   - `ExecuteAsync(policyDeleteOnly)` chaqiriladi -> hech narsa o'chmaydi (`DeletedCount = 0`).

5. **T2 testi (`Archive_includes_referenced_media_blobs_and_counts_missing`):**
   - Media fayli mavjud bo'lgan blob va diskda mavjud bo'lmagan blob havolasi yaratiladi.
   - `ExecuteAsync` qilinadi -> `result.MissingMedia == 1`.
   - Arxiv yuklab olinib, `CmxReader` bilan tekshiriladi: mavjud bo'lgan blob baytlari diskdagi bilan 100% bir xil, `Size` va `Nonce` `media_blobs` dan olingan.

6. **T3 testi (`VerifyArchiveRecordCount_throws_on_mismatch`):**
   - `PurgeService.VerifyArchiveRecordCount(3, 4)` chaqirilganda `InvalidDataException` chiqishi tekshiriladi.

7. **Minor 12 tozalash:**
   - Test 1 (`Test1_Never_delete_protected_record_remains_after_purge`) oxirida yaratilgan global siyosatlarni o'chirish.

---

### 3. Hujjat va Versiya nazorati

#### [MODIFY] [PROGRESS.md](file:///C:/Users/Oybek/Documents/Projects%20programming/Telegram/customsync-server/PROGRESS.md)
- Task 6 qatoridagi commit SHA'sini haqiqiy `ce9a032` (+ yangi commit) ga yangilash.
- "Tekshiruvda topilgan va tuzatilgan" ustuniga K1–K3 va T1–T3 punktlarini qayd etish.

---

## Verification Plan

### Automated Tests
1. `dotnet build` -> 0 warnings, 0 errors.
2. Yangi yozilgan testlar (K1, K2, K3, T1, T2, T3) ning barchasi o'tishi: `dotnet test --filter PurgeSafetyTests`.
3. Barcha testlar: `dotnet test` (150+ testlar to'liq o'tishi).
4. **Ataylab buzish (Mutation Testing):**
   - K1: `ConfirmAsync` da evaluator qayta baholashini olib tashlash -> K1 testi yiqilishi kerak.
   - K3: Keyset loop'ni olib tashlab, avvalgi `Take(limit)` ni qo'yish -> K3 testi yiqilishi kerak.
   - T1: `PolicyId == policyId` shartini olib tashlash -> T1 testi yiqilishi kerak.
   - Har bir mutatsiya tekshirilgach, kod o'z holiga qaytariladi.

### Git & Push
- Hech qanday `Co-Authored-By` bo'lmagan toza commit.
- Faqat `origin/Oybek` ga push qilish.
