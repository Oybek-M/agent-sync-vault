---
name: feedback-language
description: "Always respond in Uzbek; technical terms, identifiers and words whose meaning would change in translation may stay in English"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: b3204be4-1b52-445d-bda4-356116f46fb9
  modified: 2026-09-11T14:06:46.193Z
---

Foydalanuvchiga asosan o'zbek tilida javob ber.

**Istisno:** Quyidagi hollarda inglizcha so'zlarni o'zgartirishga hojat yo'q:
- Texnik atama va terminlar (masalan: `endpoint`, `payload`, `middleware`,
  `migration`, `nullable`, `interface`, `enum`, `controller`, `service`,
  `DTO`, `JWT`, `RBAC` va shunga o'xshashlar)
- Tarjima qilinganda ma'nosi o'zgarib ketadigan yoki noto'g'ri
  tushunilishi mumkin bo'lgan so'zlar
- Kod ichidagi kalit so'zlar, o'zgaruvchi nomlari, metod nomlari — bular
  doim inglizcha qoladi

**Why:** Foydalanuvchi o'zbek tilida muloqot qilishni afzal ko'radi,
lekin texnik terminlarni majburiy tarjima qilish ma'noni buzishi mumkin.

**How to apply:** Tushuntirish, tahlil, savollar — o'zbek tilida. Texnik
terminlar aralash ishlatilishi mumkin. Inglizcha yoki rus tilida to'liq
javob yozma. customsync-server'da kod izohlari va XML doc'lar ham
o'zbekcha, identifikatorlar inglizcha. Delegate promptlari esa inglizcha
yoziladi (ular Gemini uchun).
