# Walkthrough — Plan 04 Task 6 Tekshiruv Tuzatishlari (K1–K3, T1–T3)

Bu hujjat `customsync-server` repository'sida Plan 04 Task 6 bo'yicha mustaqil tekshiruvda aniqlangan 3 ta kod xatosi (K1–K3), 3 ta mutatsiya testi (T1–T3) va mayda tuzatishlarning to'liq bajarilishi va sinov natijalarini jamlaydi.

---

## 1. Amalga oshirilgan o'zgarishlar

### `PurgeService.cs`
- **K1 — `ConfirmAsync` da `RetentionEvaluator` qayta baholash:**
  - `RetentionEvaluationContext` va umumiy `FilterMatchedRecordsAsync` yordamchisi joriy etildi.
  - `ConfirmAsync` arxivlangan yozuvlar ro'yxatini bazadan qayta yuklab, `FilterMatchedRecordsAsync` orqali baholaydi. Uzoq kutish davrida operator tomonidan qo'shilgan yangi `never_delete` yoki o'zgartirilgan siyosatlar yozuvlarni himoya qiladi.
- **K2 — Yetim media o'chirish poygasini bartaraf etish (`SweepOrphanedMediaAsync`):**
  - Tekshirish va o'chirish bitta atomar SQL so'roviga birlashtirildi:
    ```sql
    DELETE FROM media_blobs mb
    WHERE mb.orphaned_at IS NOT NULL
      AND mb.orphaned_at <= @cutoff
      AND NOT EXISTS (SELECT 1 FROM record_media rm WHERE rm.hash = mb.hash)
    RETURNING mb.storage_path;
    ```
  - Alohida qisqa tranzaksiyada `LOCK TABLE record_media IN SHARE MODE` ostida bajariladi. Fayllar diskdan faqat tranzaksiya commit bo'lgandan keyin o'chiriladi.
  - Task 7 uchun `public async Task<int> SweepOrphanedMediaAsync(DateTime now, CancellationToken ct = default)` ko'rinishida taqdim etildi.
- **K3 — Keyset sahifalash orqali starvation (nomzodlar ochligi) ning oldi olinishi:**
  - `GetMatchedRecordsAsync` metodida `query.Take(limit)` olib tashlanib, `(received_at, seq)` bo'yicha keyset pagination tatbiq etildi (`MaxScanLimit = 50_000`). Eng eski yozuvlar `never_delete` ostida bo'lsa ham, undan keyingi yaroqli yozuvlar topiladi.
- **T3 — Arxiv yozuvlari sonini tekshirish:**
  - `public static void VerifyArchiveRecordCount(int actualCount, int expectedCount)` ajratildi.
- **Mayda yaxshilanishlar:**
  - `ConfirmAsync` da agar `!archiveStream.CanSeek` bo'lsa, oqim vaqtinchalik disk fayliga buferlanadi.
  - `archive_runs` jadvalida statusni yangilash atomar shart bilan bajariladi (`WHERE run_id = @id AND status = 'awaiting_confirmation'`).
  - `ExecuteAsync` da arxiv yaratish yoki yuklashdagi istisnolar ushlanib, `failed_verification` va `failed_upload` holatlari run jadvaliga yoziladi.

### `PurgeSafetyTests.cs`
- `Test_K1_Confirm_re_evaluates_retention_protecting_newly_added_never_delete`: Run kutish vaqtida qo'shilgan `never_delete` himoyasini tekshiradi.
- `Test_K2_Sweep_orphaned_media_atomic_not_exists_check`: Havolasi bor yetim blob o'chirilmasligini tekshiradi.
- `Test_K3_Candidate_starvation_keyset_skips_protected_and_deletes_eligible`: Eng eski himoyalangan nomzodlardan keyin yaroqli nomzod topilib o'chirilishini tekshiradi.
- `Test_T1_Execute_policy_id_mismatch_never_deletes_record_won_by_higher_priority`: Yuqori ustuvorlikdagi siyosat yutgan yozuv quyi siyosat tomonidan o'chirilmasligini tekshiradi.
- `Test_T2_Archive_includes_referenced_media_blobs_and_counts_missing`: Arxivga kiritilgan media baytlari, hajmi, noncelari va `MissingMedia` sanalishini tekshiradi.
- `Test_T3_VerifyArchiveRecordCount_throws_on_mismatch_and_succeeds_on_match`: `VerifyArchiveRecordCount` xato sonida `InvalidDataException` chiqarishini tekshiradi.
- Test 1 dagi global siyosat `finally` blokida tozalanishi ta'minlandi.

---

## 2. Mutatsiya sinovlari natijalari

Har bir tuzatish uchun kodda tegishli shart olib tashlanib, testning haqiqatan sinishi isbotlandi:
1. **K1 mutatsiyasi:** `FilterMatchedRecordsAsync` olib tashlanganda `Test_K1` yiqildi (`Expected: 0, Actual: 1`).
2. **K2 mutatsiyasi:** `NOT EXISTS` olib tashlanganda `Test_K2` yiqildi (`Expected: 0, Actual: 1`).
3. **K3 mutatsiyasi:** Keyset loop o'rniga `Take(limit)` qo'yilganda `Test_K3` yiqildi (`Expected: 1, Actual: 0`).
4. **T1 mutatsiyasi:** `PolicyId == expectedPolicyId` olib tashlanganda `Test_T1` yiqildi (`Expected: 0, Actual: 1`).

---

## 3. Yakuniy tekshiruv va Git holati

- **Build:**
  ```
  dotnet build
  0 Warning(s)
  0 Error(s)
  ```
- **Test:**
  ```
  dotnet test
  Passed! - Failed: 0, Passed: 152, Skipped: 0, Total: 152, Duration: 5 s
  ```
- **Commit:**
  - SHA: `388d6f4`
  - Branch: `Oybek`
  - Push: `origin/Oybek` ga to'g'ridan-to'g'ri push qilindi.
  - `Co-Authored-By` mavjud emas.
