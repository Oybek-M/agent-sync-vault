---
name: feedback-no-heavy-builds
description: Og'ir build'larni (tdesktop full build) faqat foydalanuvchi o'zi ishga tushiradi
metadata:
  type: feedback
---

Hech qanday agent (Gemini, Antigravity, subagent yoki men) `cmake --build`
bilan tdesktop'ning to'liq build'ini ishga tushirmaydi. Foydalanuvchi
ogohlantirilmasdan fonda build boshlanishi qat'iy taqiqlanadi.

**Why:** to'liq build ~34 daqiqa oladi va 15 GB RAM ni yeydi. Laptopda
odatda boshqa og'ir ilovalar ishlab turadi va build ularni to'xtatib
qo'yadi yoki OS ni muzlatadi. Foydalanuvchi build'ni qachon
yurgizishni o'zi hal qiladi. (2026-09-07 da Task 11 paytida Gemini
so'ramasdan build boshlab yuborgani uchun kiritildi.)

**How to apply:** delegate promptlarida build talab qilinadigan
tekshiruvlar bo'lsa -- delegate build'ni O'ZI qilmaydi, balki qolgan
hamma ishni tugatib to'xtaydi va foydalanuvchi build'ni yurgizib
natijani beradi. `/Zs` sintaksis tekshiruvi va selftest build'i
ruxsat etiladi (soniyalar oladi). Bu [[feedback-no-servers]] bilan bir
xil ruhda: og'ir yoki tashqi ta'sirli operatsiyalar foydalanuvchida.
