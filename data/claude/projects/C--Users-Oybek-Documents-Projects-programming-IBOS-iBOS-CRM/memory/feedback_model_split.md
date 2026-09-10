---
name: feedback-model-split
description: "Implement Sonnet 5 da, tekshiruv Opus 5 da — limit tejash uchun"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 06905149-a5b5-489f-b2b6-110f9b3d2b59
  modified: 2026-08-25T18:09:15.773Z
---

Oybek limitni tejash uchun ishni model bo'yicha bo'ladi: **asosiy
implement Sonnet 5 da**, **tekshiruv/review Opus 5 da**. Opus'da uzoq
implement qilinmasin. (2026-08-25)

**Why:** Opus'da implement qilish 5-soatlik va haftalik limitni tez
yeb qo'yadi. Sonnet arzon, tekshiruv esa qisqa bo'lgani uchun Opus'da
qilish arzonga tushadi. Oybek shuningdek "Ant Colony Ai" loyihasini
to'g'irlagach, implement'ning bir qismini o'sha yerda deyarli tekinga
bajarishni rejalashtirgan.

**How to apply:** Opus sessiyasida uzun implement boshlashdan oldin
so'rang. Opus'da — hujjat o'qish, arxitektura qarori, review, handoff
tayyorlash. Sonnet'da — task-by-task kod yozish.

Limit tugagach Oybek o'zi qachon davom etishni aytadi — kutilmagan
holda yangi sessiya boshlanmasin.

Bog'liq: [[feedback-single-session]]
