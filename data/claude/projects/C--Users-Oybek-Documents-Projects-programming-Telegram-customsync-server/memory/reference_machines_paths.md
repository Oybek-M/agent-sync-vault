---
name: reference-machines-paths
description: Laptop and PC have different paths; resolve <tdesktop>/<server> via hostname + tdesktop docs/MACHINES.md; memory travels via agent-sync-vault
metadata: 
  node_type: memory
  type: reference
  originSessionId: b3204be4-1b52-445d-bda4-356116f46fb9
  modified: 2026-09-14T17:38:19.206Z
---

Loyiha ikki kompyuterda olib boriladi (laptop `DESKTOP-L2J53IK` va PC).
Xotira, promptlar va hujjatlardagi `C:\TBuild\tdesktop`,
`C:\Users\Oybek\Documents\Projects programming\Telegram\customsync-server`
— **laptop yo'llari**.

- Sessiya boshida `hostname`, keyin yo'llar `<tdesktop>\docs\MACHINES.md`
  jadvalidan. `<tdesktop>`: `C:\TBuild\tdesktop` yoki
  `D:\Oybek\Telegram\tdesktop` (qaysi biri mavjud), bo'lmasa
  `custom_db.cpp` bor papka. Server: `CustomSync.sln` bor papka.
- Ishlatishdan oldin mavjudligini tekshir; taxmin qilma.
- `MACHINES.md` tdesktop'da — bu sessiya unga YOZMAYDI
  ([[feedback-scope-customsync-only]]); PC yo'llari topilsa foydalanuvchiga
  ayt, jadvalni tdesktop sessiyasi to'ldiradi.
- Xotira `agent-sync push/pull` orqali ko'chadi
  (https://github.com/Oybek-M/agent-sync-vault). Papka nomi sessiya
  ochilgan yo'ldan hosil bo'ladi — PC'da boshqa yo'l bo'lsa xotira papkasi
  bo'sh ko'rinadi: laptop papkasidan `memory\` ni ustiga yozmay nusxala.
- Yangi hujjatlarda nisbiy yo'l: `<tdesktop>/...`, `<server>/...`.
