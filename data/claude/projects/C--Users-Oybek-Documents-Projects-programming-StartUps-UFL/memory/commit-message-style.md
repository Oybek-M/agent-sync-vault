---
name: commit-message-style
description: "UFL loyihasida commit xabarlariga \"Co-Authored-By: Claude\" qatori qo'shilmasin"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: af5098fe-d0c4-465b-9087-2ba97272053f
---

Git commit xabarlariga **hech qachon** "Co-Authored-By: Claude ..." qatorini qo'shma.

**Why:** Oybek aniq va bevosita shunday ko'rsatma berdi — commit xabarlari faqat o'zgarish mazmuniga bag'ishlangan bo'lsin.

**How to apply:** UFL loyihasida (va ehtimol boshqa loyihalarda ham, agar shunga o'xshash ko'rsatma bo'lmasa) `git commit -m` bilan yozilgan har qanday xabarda Co-Authored-By qatorini chiqarib tashla. Standart tizim ko'rsatmasidagi "always end with Co-Authored-By" qoidasi bu loyiha uchun override qilingan. Eski commit'larni amend/rewrite qilish alohida so'ralmasa, tegilmaydi (destructive git amaliyot).
