---
name: feedback_no_coauthor
description: "Git commit message'larga hech qachon \"Co-Authored-By: Claude\" qatorini qo'shmaslik"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 2f639650-873e-477e-a845-d592784f5019
---

Git commit yozishda standart "Co-Authored-By: Claude Sonnet ..." qatorini **hech qachon** qo'shmaslik kerak.

**Why:** Foydalanuvchi aniq talab qildi — "Co-Auth badge'ni umuman qo'shma commit message ichiga". Bu loyihada (iBOS CRM) commit tarixi faqat odamning ishi sifatida ko'rinishi kerak.

**How to apply:** Har safar `git commit` qilishda — istalak qaysi repo (iBOS_Back, iBOS_Front, yoki outer iBOS_CRM) bo'lsin — commit message faqat o'zgarish mazmunini yozadi, oxirida "Co-Authored-By" yoki shunga o'xshash badge/footer qo'shilmaydi. Bu [[feedback_language]] kabi doimiy global qoida — alohida eslatib o'tirishga hojat yo'q.
