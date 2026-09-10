---
name: tdesktop-git-autocommit
description: "tdesktop (Oybek-M) repo uchun commit+push ruxsati berilgan — g'oyaviy bog'liq har bir fix/implement uchun, Co-Authored-By QABUL EMAS"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: ac5c4a52-ab2f-49b0-9613-a2bbd2179d6d
---

2026-07-10 da user aniq ruxsat berdi: tdesktop loyihasida (`Oybek` branch,
`origin` = `Oybek-M/tdesktop.git`) har bir g'oyaviy bog'liq qilingan
implement/fix uchun mos commit-message bilan git-commit va push qilib
borish kerak — bu umumiy [[git-commits-by-user]] qoidasidan farqli maxsus
ruxsat (xuddi [[sinomed-git-autocommit]] kabi).

**Qat'iy shartlar:**
- Commit'larda **Co-Authored-By QABUL EMAS** — hech qachon qo'shilmasin.
- Push FAQAT `origin` remote'ga (`Oybek-M/tdesktop.git`), FAQAT `Oybek`
  branch'ga. `upstream` (`telegramdesktop/tdesktop`) ga HECH QACHON push
  qilinmaydi — bu boshqa, ancha qat'iyroq va doimiy qoida (ko'ring
  [[telegram-desktop-project-repo-setup]]), tdesktop uchun bu autocommit
  ruxsatidan mustaqil ravishda amal qiladi.
- Har bir push'dan oldin `git remote -v` bilan `origin` ekanini tasdiqlash
  tavsiya etiladi (user buni 2026-07-10 da alohida tekshirtirgan edi).

**Why:** User loyihani faol rivojlantirmoqda va har safar commit/push uchun
alohida so'rashni istamaydi, lekin bir vaqtning o'zida upstream'ga
tasodifiy push ketishidan qattiq xavotirda — shuning uchun ruxsat aniq
scope bilan (faqat origin/Oybek) berildi.

**How to apply:** tdesktop repo ichida ishlaganda, mantiqiy tugallangan har
bir o'zgarish (feature, bugfix, doc update) uchun so'ramasdan commit+push
qil. Boshqa repo'larda (bu maxsus ruxsat berilmagan joylarda) odatdagi
[[git-commits-by-user]] qoidasi amal qiladi — faqat so'ralganda commit qil.
