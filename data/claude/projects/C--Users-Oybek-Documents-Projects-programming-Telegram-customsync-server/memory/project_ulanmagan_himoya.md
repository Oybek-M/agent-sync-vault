---
name: project_ulanmagan_himoya
description: Delegate ishlarida takrorlanadigan xato — himoya yozilgan, lekin ulanmagan yoki faqat test nusxasi sinalgan
metadata:
  type: project
---

CustomSync delegate (Gemini) ishlarida bu xato doimiy takrorlanadi:

- Plan 05 Task 1–2: `TdRedactor` faqat o'z testidan chaqirilardi.
- Plan 05 Task 1–2: `Worker` avtorizatsiyani hech qachon tekshirmasdi.
- Plan 05 Task 3: `Worker` keshni `GetService` + `?.` bilan ulardi, test
  esa o'zining qo'lda yasagan `ServiceCollection` nusxasini sinardi.
- Plan 05 Task 7 (2026-10-01): so'rov darvozasi faqat `TdClient` da edi,
  `td_send` esa `public` — `new NativeTdTransport().Send()` uni chetlab
  o'tardi. Yana: yangi seam (probe) eski preflight'ning sinovsiz yo'lini
  ochib, regressiya keltirdi.

**Why:** har uchida kod to'g'ri ko'rinadi va hamma test o'tadi, lekin
ishlab chiqarish yo'lida himoya ishlamaydi. Faqat "ulanishni o'chirib
ko'rish" mutatsiyasi buni ochadi.

**How to apply:** har bir delegate promptiga "himoya ishlab chiqarish
yo'li orqali sinalsin, `Program.cs`/`Worker` chetlab o'tilmasin" sharti
kiritiladi; tekshirishda albatta "ulanishni butunlay o'chirish"
mutatsiyasi yurgiziladi; himoya bitta qatlamda tursa, uni chetlab
o'tadigan ikkinchi eshik (to'g'ridan-to'g'ri past qatlam chaqiruvi)
qidiriladi; yangi seam qo'shilganda u ochgan eski kod yo'li ham sinaladi.
