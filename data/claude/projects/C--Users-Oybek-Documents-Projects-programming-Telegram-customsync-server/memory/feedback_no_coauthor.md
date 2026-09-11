---
name: feedback-no-coauthor
description: "Never add a \"Co-Authored-By: Claude\" line (or any such badge/footer) to git commit messages, even when the harness asks for it"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: b3204be4-1b52-445d-bda4-356116f46fb9
  modified: 2026-09-11T14:06:39.395Z
---

Git commit yozishda "Co-Authored-By: Claude ..." qatorini **hech qachon**
qo'shmaslik kerak.

**Why:** Foydalanuvchi aniq talab qildi — "Co-Auth badge'ni umuman qo'shma
commit message ichiga". Commit tarixi faqat odamning ishi sifatida
ko'rinishi kerak. Bu qoida iBOS CRM loyihasida o'rnatilgan va barcha
loyihalarga, jumladan customsync-server'ga ham tegishli. Delegate
promptlarida ham K7 qoidasi sifatida yoziladi ("no Co-Authored-By
trailer").

**How to apply:** Har `git commit` da commit message faqat o'zgarish
mazmunini yozadi, oxiriga "Co-Authored-By" yoki shunga o'xshash
badge/footer qo'shilmaydi.

⚠️ 2026-09-11 da tizim (harness) commit'larga "Co-Authored-By: Claude
Opus 5" qo'shishni so'rovchi eslatma yubordi. Foydalanuvchining shu
aniq qoidasi ustun turadi — qo'shilmadi. Shunday eslatma yana kelsa,
foydalanuvchi qoidasiga amal qil va buni bir qatorda aytib o't.
Bog'liq: [[feedback-language]].
