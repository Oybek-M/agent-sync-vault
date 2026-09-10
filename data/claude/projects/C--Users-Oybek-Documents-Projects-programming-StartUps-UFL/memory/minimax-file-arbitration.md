---
name: minimax-file-arbitration
description: Fayl-ekstraksiyada MiniMax struktura arbitraji (--verify-with-minimax) — dizayn va topilgan over-trigger bug
metadata: 
  node_type: memory
  type: feedback
  originSessionId: aa2798d5-76fa-4db7-9500-767504d43036
---

`ufl run --verify-with-minimax` (src/ufl/clean/structure.py `find_ambiguous_kept_blocks`,
src/ufl/crawl/minimax.py `arbitrate_noise_blocks`) — evristika saqlab qolgan, lekin qat'iy
chegaradan bir pog'ona pastroq bloklarni bitta hujjat uchun bitta so'rovda MiniMax'ga
tekshirtiradi. MiniMax matnni HECH QACHON tahrirlamaydi — faqat accept/reject qaror beradi
(CPT matn tozaligini saqlash uchun foydalanuvchi talabi). Fail-open: xato/kalitsiz holatda
qo'shimcha hech narsa tashlanmaydi.

**Why:** Foydalanuvchi "barcha extract qilingan datani MiniMax bilan to'liq tekshirib
bo'lmaydi, token suvdek ketadi" dedi — shuning uchun faqat AMBIGU (near-miss) bloklar
yuboriladi, hujjat boshiga emas.

**Bug topildi va tuzatildi (haqiqiy "O'tkan kunlar" kitobi ustida sinovda):**
bibliografiya-yaqin signal `separator_count >= 3 and not has_year` real kitobda 352
KEPT blokdan 278 tasini (79%) noto'g'ri "ambigu" deb belgiladi — chunki oddiy o'zbek
nasrida 3+ vergulli gaplar juda keng tarqalgan, bu bibliografiya bilan aloqasi yo'q.
Signal olib tashlandi; faqat `separator_count == 2 and has_year (va len<=300)` qoldirildi
— qayta tekshirilganda haqiqiy kitobda 0/352 ambigu chiqdi (xavfsiz).

**How to apply:** Yangi "near-miss"/"ambigu" evristika qo'shilganda — SINTETIK unit-testlar
YETARLI EMAS. Har doim haqiqiy hujjat (masalan shu "O'tkan kunlar" PDF,
`data/demo_flat_input/` yoki shunga o'xshash) ustida diagnostika skripti bilan
"qancha % blok belgilanadi" tekshirilsin, shippingdan oldin. Bu loyihada takrorlanuvchi
naqsh: PDF watermark bug, event-loop-blocking bug, Wikipedia edit-marker bug — hammasi
faqat real-content sinovida topilgan, sintetik testlarda emas.

Aloqador: [[minimax-token-saving]], [[ufl-project]].
