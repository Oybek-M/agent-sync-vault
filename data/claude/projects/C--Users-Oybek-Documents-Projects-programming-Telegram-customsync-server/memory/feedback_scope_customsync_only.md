---
name: feedback-scope-customsync-only
description: "This session manages ONLY customsync-server; never commit, push or do core git work in the tdesktop repo, which another session owns"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: b3204be4-1b52-445d-bda4-356116f46fb9
  modified: 2026-09-11T14:06:16.314Z
---

Faqat `customsync-server` loyihasini boshqar. `C:\TBuild\tdesktop`
(tdesktop-customization) boshqa chat/sessiyada boshqariladi — u yerda
commit, push, merge, branch va shunga o'xshagan asosiy ishlarni QILMA.

**Why:** Foydalanuvchi 2026-09-11 da aniq aytdi. Ungacha bu sessiya
tdesktop'ga ham commit/push qilib kelgan (`STATUS.md`, plan 04 prompt
fayllari, selftest README, Task 9 tuzatishlari). Ikki sessiya bitta
ishchi daraxtda ishlasa to'qnashadi — masalan 640 commit'lik upstream
merge paytida.

**How to apply:**
- tdesktop'dagi hujjatlarni O'QISH mumkin va kerak: spec, planlar,
  `docs/sync-protocol/STATUS.md`, `CHANGELOG.md`, `test-vectors.json`
  (customsync-server `CLAUDE.md` shuni talab qiladi).
- tdesktop'da fayl yozish, commit, push — yo'q.
- customsync-server task'lari uchun delegate promptlari endi
  customsync-server repo'sida saqlanadi.
- `STATUS.md` ga tegilmaydi: sessiya oxirida customsync-server qatori
  uchun tayyor matn beriladi, uni tdesktop sessiyasi qo'llaydi.
- ⚠️ customsync-server `CLAUDE.md` hali ham "sessiya oxirida STATUS.md
  qatorini yangilang" deydi. Foydalanuvchi uni o'zgartirmaslikni tanladi
  (2026-09-11). Shu ko'rsatma bo'yicha tdesktop'ga YOZILMAYDI — o'rniga
  yuqoridagi matn beriladi.
