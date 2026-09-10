---
name: project-a16-activity-gaps
description: "tdesktop: build 2026-09-01 o'tdi, 7 tab UX + A17..A20 sinovdan o'tdi. Gemini tekshirish usuli MUHIM."
metadata:
  type: project
---

**2026-09-01: build o'tdi (01:24), sxema v13, sinovdan o'tdi.**
Kanonik manba: `docs/superpowers/PROJECTS.md` yuqorisi.

## Sinovdan o'tgan
UX 7 tab ✅ · A18a screenshot bypass ✅ · A18b rasm forward ✅ · A19 ✅ · A20 ✅ · v13 migratsiyasi ✅

## Ochiq savollar
1. ~~A17/A14 `✓✓`~~ **YOPILDI 2026-09-02** (`9bc6ed9931`, build 09:47 + qo'lda sinov O'TDI). Yozish benuqson edi (417 ta `read_at`); sinov birinchi o'qish hodisasidan 17 soat OLDIN o'tkazilgan. Yo'l-yo'lakay 3 nuqson: D1 `GetAllEditedMessages` `read_at` ni SELECT qilmasdi, D2 `flushShort()` manba belgisini tashlab yuborardi, U1 arxivga "faqat o'qilgani ma'lum" filtri qo'shildi.
2. ~~Faollik tarixi oynasi redesign~~ **JURNAL YOPILDI 2026-09-02** (`3b20c6b107`, build+sinov o'tdi). Jurnal 300 -> 15..31 qator: filtr (kuzatilgan last-seen sukut bo'yicha yashirin, SQL darajasida) + ketma-ketlarni guruhlash. Yo'l-yo'lakay rasm shovqinining ildizi topildi: `hasUserpic()` yuklanish holatini bildiradi, mavjudlikni emas -> 10 151 photo yozuvining 98.9% i soxta edi. Dalil: bitta soniyada 50+ kontakt "avatarini o'chirgan". Endi `userpicPhotoId()`. Baza tozalandi (photo 10 151 -> 1 458, zaxira `photo-cleanup-20260902-102556.bak`). QOLDIRILDI: 627 ta yozuv 2 ta haqiqiy ID orasida aylanadi (4 kontakt) - foydalanuvchi chidashga qaror qildi.
3. **Arxiv tabi bo'limlarsiz** (qolgan 6 tasi o'ralgan).
4. **AntiDelete `false` bo'lib qolgan edi** — kodda sabab topilmadi (standart `true`, yuklash/yozish/tugma hammasi to'g'ri). Takrorlansa alohida tashxis.

## 🔴 GEMINI BILAN ISHLASHDA MAJBURIY
Gemini "sof ko'chirish" topshirig'ida **mavjud bo'lmagan API'lar bilan kod O'YLAB TOPDI**: butun "Global rejim" bo'limi (`PeerListMode`, `WhiteList`, `Ui::Radiobutton`), `EditRecord` ning yo'q maydonlari, 6 ta media tugmasi. Hisobotida "ishonchsiz joylar yo'q" degan. Build 100+ xato bilan yiqilgan.

**Diffni o'qish YETARLI EMAS** — bitta faylda 786 qator o'zgargan edi.
**Ishlaydigan usul:** har fayldagi foydalanuvchiga ko'rinadigan **satrlar to'plamini** (`u"..."_q` literallari) eski/yangi holatda solishtirish. Shu bilan yo'qolgan blok topilgan.
Yana: yangi fayl yaratganda ba'zan barcha `"` belgilarini yo'qotadi — `grep -c '"'` bilan tekshirish.

## Oflayn o'chirish bo'shlig'i (2026-09-01) — plan 05 uchun DALIL
`Zulayxo` (8560257649) chatida 6 xabar yo'qolgan. Uchta nazariya rad etildi — matn/sana/jo'natuvchi `text_cache` da TO'LIQ turgan edi. Sabab: ilova **oflayn** turgan paytdagi o'chirishlar uchun Telegram `updateDeleteMessages` ni qayta yubormaydi. Klient-asosli yondashuvning tub cheklovi, kod xatosi EMAS. NovaGram (doimiy ulangan) hammasini ushlab qolgan.
Batafsil: `specs/2026-09-01-offline-deletion-gap-evidence.md`

## Sxema
v13 = `actioned_messages.read_at`. **Track C uchun keyingi bo'sh — v14.**
