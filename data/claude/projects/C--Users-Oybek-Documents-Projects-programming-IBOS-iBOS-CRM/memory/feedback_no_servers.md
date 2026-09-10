---
name: no-server-startup
description: "Never start any dev server, with one narrow exception granted 2026-09-07 for HawkScan DAST runs on customsync-server"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: b3204be4-1b52-445d-bda4-356116f46fb9
  modified: 2026-09-07T14:35:07.478Z
---

Hech qachon hech qanday serverni ishga tushirma — na frontend (Vite), na backend (.NET), na preview_start.

**Why:** Foydalanuvchi boshqa katta ilovada ham ishlaydi, server ishga tushirish unga jiddiy noqulaylik va zarar keltiradi.

**How to apply:** preview_start, `npm run dev`, `dotnet run` yoki boshqa server buyruqlarini hech qachon ishlatma. Tekshirish kerak bo'lsa, faqat kod o'qib mantiqiy tahlil qil. Foydalanuvchi o'zi server ishga tushiradi.

**Istisno (2026-09-07):** HawkScan (DAST) uchun `customsync-server` ni ishga
tushirishga ruxsat berildi — agentga ham, Gemini'ga ham. Faqat shu maqsad
uchun; boshqa hech qanday server bu istisnoga kirmaydi. Skan tugagach
serverni to'xtat. Skanni ishlab turgan `customsync` bazasiga emas, bir
martalik nusxaga qarshi yurgiz — DAST hujum trafigi yuboradi va ma'lumot
yozib qo'yishi mumkin. Og'ir build taqig'i o'z kuchida qoladi:
[[feedback_no_heavy_builds]].
