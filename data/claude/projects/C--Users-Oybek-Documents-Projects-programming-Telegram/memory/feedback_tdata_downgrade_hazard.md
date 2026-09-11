---
name: feedback-tdata-downgrade-hazard
description: "Eski tdesktop build ni yangi tdata ustiga ishga tushirish key_datas ni qayta yozadi va barcha akkauntlarni yo'qotadi -- A/B test uchun hech qachon taklif qilma"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 25c9aa91-ce37-4b89-8936-66cf1c54b1e3
  modified: 2026-09-11T10:17:14.004Z
---

Eski Telegram Desktop build ini YANGI build allaqachon yozgan `tdata` ustiga
ishga tushirish MUMKIN EMAS. Eski build yangi formatdagi ma'lumotni o'qiy
olmaydi, "toza holat" dan boshlaydi va `tdata/key_datas` ni O'RNIGA yozadi.
Shundan keyin akkaunt papkalari diskda qolsa ham, ularni ochadigan lokal
kalit butunlay yo'qoladi -- barcha akkauntlar chiqib ketadi va qayta
login (telefon + kod) dan boshqa yo'l qolmaydi.

2026-09-11 da aynan shu sodir bo'ldi: men v7.2.7 merge aybdorligini
tekshirish uchun "eng arzon test" deb `Telegram_OLD.exe` (merge'dan oldingi
09-08 build) ni ishga tushirishni taklif qildim va downgrade xavfi haqida
OGOHLANTIRMADIM. Natija: 15:08 da eski build `key_datas` ni qayta yozdi,
15:10 da yangi build `could not decrypt map` bilan yiqildi, 9 ta akkaunt
yo'qoldi. Tiklash yo'li topilmadi (shadow copy, File History, OneDrive --
hammasi yo'q).

**Why:** `key_datas` JOYIDA qayta yoziladi, ya'ni amal qaytarilmaydi. Bu
oddiy "ikki versiyani solishtirish" testi emas -- bu ma'lumot yo'qotish
operatsiyasi. Men buni xavfsiz test sifatida taqdim etdim va bu xato edi.

**How to apply:** Build'larni A/B solishtirish kerak bo'lsa, eski build ni
ASLO asosiy ish papkasida ishga tushirmaslik kerak. To'g'ri yo'l: `tdata`
ni to'liq nusxalab alohida papkaga qo'yish va eski build ni `-workdir`
bilan o'sha nusxada ishga tushirish; yoki umuman boshqa yondashuvni
tanlash (dump olish, sozlamani o'zgartirish). Downgrade taklif qilishdan
oldin user'ga xavfni ANIQ aytish va `tdata` zaxirasini olish SHART.
CustomMod ma'lumotlari (`customizationMainFolder\db`, `config`, registr)
`tdata` dan tashqarida -- ular bu hodisada zarar ko'rmadi, faqat Telegram
sessiyalari yo'qoldi. Qarang: [[project-build-tree-moved]],
[[project-qt5-lib-ui-patch]]
