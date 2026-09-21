---
name: reference-pc-session-history-junction
description: "PC'da ~/.claude/projects ichidagi C--Users-...-Telegram papkasi D--This-PC-...-Telegram ga junction; sessiya tarixi shu tufayli bo'linmaydi"
metadata: 
  node_type: memory
  type: reference
  originSessionId: 25c9aa91-ce37-4b89-8936-66cf1c54b1e3
  modified: 2026-09-21T18:54:28.037Z
---

PC `DESKTOP-5CAUS66`, 2026-09-21. Muammo va yechim (tasdiqlangan, taxmin emas).

**Muammo:** `C:\Users\Oybek\Documents\Projects programming` -> `D:\This PC\...`
junction'i bor. Claude Desktop sessiyani `cwd = C:\Users\Oybek\...` bilan
saqlaydi va tarixni `~\.claude\projects\C--Users-...\<id>.jsonl` dan o'qiydi.
CLI esa junction'ni haqiqiy yo'lga yechib `D--This-PC-...\<id>.jsonl` ga
yozadi. Natija: ilova eski (agent-sync olib kelgan) faylni ko'rsatadi,
bugungi ish ko'rinmaydi.

**Ishlamagan yechim:** `claude-code-sessions\...\local_*.json` dagi
`cwd`/`originCwd` ni tahrirlash. Ilova ishga tushganda faylni O'ZI qayta
yozadi va `C:` yo'lini tiklaydi (23:07 da tuzatildi -> 23:09 da qaytdi).

**Ishlagan yechim:** `~\.claude\projects\C--Users-Oybek-Documents-Projects-programming-Telegram`
papkasi `D--This-PC-Documents-Projects-programming-Telegram` ga **junction**
qilib qo'yildi (`mklink /J`, administrator kerak emas). Eski papka
`...pre-junction-20260921-231419` nomi bilan saqlanib turibdi (133 fayl,
o'chirilmagan). Tekshiruv: ikkala nom orqali bitta fayl (24.02 MB, bir xil
vaqt) ko'rinadi.

**Bog'liq xavf va uning yechimi:** `agent-sync.ps1` dagi robocopy'da `/XO`
yo'q edi -- pull eski nusxani yangisi ustiga yozardi. Junction bilan bu
to'g'ridan-to'g'ri jonli faylga tegardi. `/XO` qo'shildi (agent-sync-vault,
push foydalanuvchida).

**2026-09-21 kechqurun qo'shildi:**
- `customsync-server` uchun ham xuddi shu junction OLDINDAN qilindi
  (muammo yuzaga chiqmasdan): `C--Users-...-Telegram-customsync-server`
  -> `D--This-PC-...-Telegram-customsync-server`. Umumiy skript:
  `make-project-junction.ps1` (scratchpad) — `-OldName`/`-NewName` oladi,
  hech narsa o'chirmaydi, xato bo'lsa o'zi orqaga qaytaradi.
- `agent-sync.ps1` push'ida junction NISHONLARI (`D--...`) va
  `*.pre-junction-*` zaxiralari chetlatildi. Nega: robocopy junction
  ichiga kirib nusxalaydi, shuning uchun mazmun allaqachon ko'chma
  `C--...` nomi ostida vault'ga tushadi; nishonni ham ko'chirsak vault'da
  va laptopda 241 MB ikkinchi, hech kim o'qimaydigan nusxa paydo bo'lardi.
  Chetlatish ro'yxati ish vaqtida hisoblanadi (LinkType bo'yicha), ya'ni
  yangi junction qo'shilsa avtomatik ishlaydi. agent-sync-vault hali
  PUSH QILINMAGAN — foydalanuvchida.
- Bu qoida `<tdesktop>\docs\MACHINES.md` ga ham yozildi
  ("PC'dagi junction qoidasi" bo'limi).

**How to apply:** boshqa loyihalarda ham (iBOS, SmartCity, UFL, SehExport...)
xuddi shu bo'linish bor -- sessiya tarixi yo'qolgandek ko'rinsa, birinchi
gumondor shu. Skript: `make-project-junction.ps1` (scratchpad).
Ilova YOPIQ bo'lishi shart.
[[reference-machines-paths]] [[project-pc-merge-20260921]]
