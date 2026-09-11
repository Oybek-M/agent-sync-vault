---
name: feedback-no-servers
description: "Never start any dev server (dotnet run, npm run dev, preview_start), with one narrow exception for HawkScan DAST runs on customsync-server"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: b3204be4-1b52-445d-bda4-356116f46fb9
  modified: 2026-09-11T14:06:57.410Z
---

Hech qachon hech qanday serverni ishga tushirma — na frontend (Vite), na
backend (.NET), na preview_start.

**Why:** Foydalanuvchi boshqa katta ilovada ham ishlaydi, server ishga
tushirish unga jiddiy noqulaylik va zarar keltiradi.

**How to apply:** `preview_start`, `npm run dev`, `dotnet run` yoki boshqa
server buyruqlarini ishlatma. Tekshirish kerak bo'lsa, kod o'qib mantiqiy
tahlil qil. Foydalanuvchi o'zi server ishga tushiradi.

`dotnet test` va `dotnet build` server EMAS — ular ruxsat etilgan va
tekshiruvda majburiy. customsync-server testlari mavjud lokal PostgreSQL'ga
ulanib, har ishga tushishda alohida vaqtinchalik baza yaratadi; ular hech
qanday serverni ishga tushirmaydi.

**Istisno (2026-09-07):** HawkScan (DAST) uchun `customsync-server` ni
ishga tushirishga ruxsat berildi — agentga ham, Gemini'ga ham. Faqat shu
maqsad uchun; boshqa hech qanday server bu istisnoga kirmaydi. Skan
tugagach serverni to'xtat. Skanni ishlab turgan `customsync` bazasiga
emas, bir martalik nusxaga qarshi yurgiz — DAST hujum trafigi yuboradi va
ma'lumot yozib qo'yishi mumkin.

Holat (2026-09-11): HawkScan hali sozlanmagan — `HAWK_API_KEY`,
`stackhawk.yml` va `hawk` CLI yo'q. Commit'dan keyingi hawkscan hook'i
shuning uchun bajarilmaydi; serverni ishga tushirish bu to'siqni hal
qilmaydi.
