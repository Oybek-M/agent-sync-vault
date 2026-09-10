---
name: test-platform-project
description: "Imtihon/test platformasi (Kompyuter savodxonligi kursi va keyingilari uchun) — arxitektura, holat, deploy rejasi"
metadata: 
  node_type: memory
  type: project
  originSessionId: 075c6577-0735-4e0e-8959-ec271ea3d9a4
  modified: 2026-07-24T02:25:39.208Z
---

**Loyiha:** `C:\Users\Oybek\Documents\Projects programming\DC\test-platform` — mustaqil repo (`git init` qilingan, iBOS/UFL'ga aloqasi yo'q). Admin savol/guruh/imtihon boshqaradi, o'quvchilar TOTP rotatsion parol bilan auth'siz kirib test topshiradi.

**Stack:** FastAPI + SQLAlchemy + Alembic + PostgreSQL (backend/), Vue 3 + Vite + TypeScript + Pinia (frontend/). Lokal Postgres: `postgres/1234@localhost:5432/test_platform` (dev-only parol, `.venv` Python 3.12).

**Hujjatlar:** `docs/2026-07-23-test-platform-design.md` (spec) va `docs/2026-07-23-test-platform-plan.md` (implementation plan, 3 faza) — kelgusi sessiyalarda davom ettirish uchun shu ikkalasini o'qish kifoya.

**Holat (2026-07-24):** **Faza 1 (MVP) to'liq tugallandi va sinovdan o'tdi** — 19 ta commit, backend 74 pytest test o'tadi, frontend build toza. To'liq e2e ssenariy (admin login → kurs/savol/guruh/o'quvchi/imtihon yaratish → jonli TOTP kod → o'quvchi test topshirishi → natija → qayta-kirish bloklanishi → admin natijalar jadvali) brauzerda qo'lda tekshirildi va ishladi.

**Faza 2 — deploy qismi tugallandi (2026-07-24):** VPS'ga (`root@109.199.108.248`, parol `C:\Users\Oybek\Desktop\TXTs\credentials.txt`da) Docker Compose orqali deploy qilindi: `/var/www/test-platform/` (backend+postgres containerlar, `docker-compose.yml`), host nginx vhost `/etc/nginx/sites-available/test-platform` → `test.2007.uz` (frontend static `frontend/dist` + `/api` proxy `127.0.0.1:8001`ga). Admin bootstrap qilindi (username `admin`, parol faqat shu paytdagi chatda ko'rsatilgan — DBda faqat hash). To'liq e2e oqim (login→kurs→savol→guruh→talaba→imtihon→TOTP→topshirish→natija) curl orqali production'da 100% muvaffaqiyatli tekshirildi.

**MUHIM — DNS muammosi (SABABI TOPILDI):** `2007.uz` domeni 2026-07-23'da yangi ro'yxatdan o'tgan va hali `.uz` registry tomonidan faollashtirilmagan ("Domen nomi faollashtirishni kutmoqda" — cctld.uz moderatsiyasi dushanba-jumagacha ish vaqtida, keyin yana 24 soatgacha serverga ulanish). Bu VPS resolver/Google DNS'da NXDOMAIN ko'rinishining sababi edi — `ns1.uz`/`ns2.uz`/`ns3.uz` (registry serverlarining o'zi) to'g'ridan-to'g'ri so'ralganda ham hech qanday NS yozuvi yo'qligi tasdiqlangan (propagatsiya emas, faollashtirilmagan domen).

**Vaqtinchalik yechim — FAOL (2026-07-24):** `2007.uz` faollashguncha **`https://test.ibos.uz`** ishlatilmoqda — A-yozuv `109.199.108.248`ga yo'naltirilgan, certbot orqali Let's Encrypt sertifikati o'rnatilgan (2026-10-22gacha, avtomatik yangilanadi), HTTP→HTTPS redirect ishlaydi. nginx vhost (`/etc/nginx/sites-available/test-platform`) ikkala nom uchun ham sozlangan (`server_name test.ibos.uz test.2007.uz`). Admin: `admin` / parol shu sessiyada chatda ko'rsatilgan (DBda faqat hash saqlanadi). `2007.uz` faollashgach (`.uz` registry moderatsiyasidan so'ng), xohlasa `certbot --nginx -d test.2007.uz` bilan qo'shimcha domen sifatida ulash mumkin.

**Qolgan Faza 2/3 ishlar (hali boshlanmagan):** docx import, natijalar xlsx eksport, keyingi sessiyada birgalikda professional UI/UX polish.

**Faza 3:** natijalar analitikasi, mavzu statistikasi, keyingi kurslar uchun test-generatsiya oqimi (Oybek chatga qaytib "falon kurs uchun test tuz" deganda to'g'ridan-to'g'ri bazaga qo'shish).

**Muhim texnik qarorlar:**
- Admin paroli DB'da faqat bcrypt-hash; `.env`da hech qachon saqlanmaydi (repo public bo'ladi). Boshlang'ich admin `scripts/create_admin.py` CLI orqali yaratiladi, keyin UI (Profil sahifa) orqali o'zgartiriladi.
- `bcrypt` versiyasi `passlib`bilan mos kelishi uchun `bcrypt==4.0.1`ga pin qilingan (4.1+ passlib bilan `__about__` xatosi beradi).
- `Attempt.question_snapshot` (JSON) — har urinish uchun aralashtirilgan variantlar+mahalliy correct_index saqlaydi, chunki `shuffle_options` savolning asosiy `correct_index`ini o'zgartirmaydi, faqat taqdimotni.
- SQLite (testlarda) timezone-aware datetime'ni saqlamaydi — `_as_aware_utc()` helper bilan bu farq yashiringan (Postgres'da muammo yo'q).
