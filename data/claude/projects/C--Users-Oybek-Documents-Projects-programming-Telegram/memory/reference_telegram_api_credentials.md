---
name: reference-telegram-api-credentials
description: "tdesktop build uchun api_id/api_hash qayerda turadi va qaysi bosqichda kerak bo'ladi"
metadata: 
  node_type: memory
  type: reference
  originSessionId: 25c9aa91-ce37-4b89-8936-66cf1c54b1e3
  modified: 2026-09-21T19:01:46.851Z
---

tdesktop build uchun `api_id` va `api_hash`.

**Qayerda:** `C:\Users\Oybek\Desktop\Credentials of Telegram-API.txt`
(PC `DESKTOP-5CAUS66`). Foydalanuvchi 2026-09-22 da undan foydalanishga
ruxsat berdi. Fayl kichik (4 qator), ichida ikkalasi ham bor.

**Qiymatlar:** `api_id` = `28454823` — bu ochiq, repoda ham bor
(`docs/superpowers/plans/2026-08-01-self-update-plan.md`). `api_hash`
esa SIR: repoga, hujjatga, commit xabariga, log'ga va chatga
YOZILMAYDI. Faqat `configure` buyrug'ida ishlatiladi.

**Qachon kerak:** `prepare` da EMAS, keyingi bosqichda — `configure`:

```
cd <tdesktop>\Telegram
configure.bat x64 qt6 -D TDESKTOP_API_ID=28454823 -D TDESKTOP_API_HASH=<hash>
```

Bir marta configure qilinsa, qiymatlar `out\CMakeCache.txt` ga tushadi
va keyingi build'larda qayta so'ralmaydi. PC'da `out/` hali yo'q, ya'ni
configure hali bir marta ham ishlamagan.

**Why:** har safar build oldidan qayerdan olishni qidirmaslik uchun;
va hash ni tasodifan hujjatga yozib yubormaslik uchun.

**How to apply:** `prepare` tugagach shu faylni o'qib, hash ni
to'g'ridan-to'g'ri `configure.bat` ga uzat; javobda yoki faylda takrorlama.
[[reference-machines-paths]] [[project-pc-merge-20260921]]
