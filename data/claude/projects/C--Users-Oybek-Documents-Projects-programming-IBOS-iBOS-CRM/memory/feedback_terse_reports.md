---
name: feedback-terse-reports
description: "Ko'p qatorli loglarni ko'rsatma, faqat qisqa/aniq hisobot ber"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 06905149-a5b5-489f-b2b6-110f9b3d2b59
  modified: 2026-08-26T11:32:59.618Z
---

Uzun tool-chiqishlarni (test loglari, migratsiya SQL'i, ko'p qatorli
diff) chatga ko'chirib qo'ymang. Har qadamni alohida tushuntirib
bormang. Faqat qisqa, aniq hisobot: nima qilindi, natija (masalan
"17/17 test o'tdi"), keyingi qadam.

**Why:** Token/limit kamligi davrida uzun hisobot cheklovni tez
yeydi. Ayniqsa session limit kam qolganda ([[feedback-model-split]]
ga bog'liq stsenariy) bu muhim.

**How to apply:** Har doim, lekin ayniqsa limit past bo'lgan
davrlarda. Kod yozish/test ishga tushirish davom etadi — faqat
chatdagi matn qisqaradi.
