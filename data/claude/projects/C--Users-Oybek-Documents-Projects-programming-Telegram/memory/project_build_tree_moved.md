---
name: project-build-tree-moved
description: "MUHIM: tdesktop build daraxti 2026-08-14 da C:\\TBuild ga ko'chirildi (eski yo'ldagi bo'sh joy prepare.py ni buzardi). Repo endi C:\\TBuild\\tdesktop."
metadata: 
  node_type: memory
  type: project
  originSessionId: c2e2de8a-c7c4-4a64-a258-2bd25ec52d38
  modified: 2026-08-14T01:44:18.463Z
---

**2026-08-14: build daraxti ko'chirildi.**

| Eski | Yangi |
|---|---|
| `C:\Users\Oybek\Documents\Projects programming\Telegram\Telegram\tdesktop` | **`C:\TBuild\tdesktop`** |
| `...\Telegram\Telegram\Libraries` | `C:\TBuild\Libraries` |
| `...\Telegram\Telegram\ThirdParty` | `C:\TBuild\ThirdParty` |
| `...\Telegram\Telegram\DesktopPrivate` | `C:\TBuild\DesktopPrivate` (maxfiy kalitlar) |

**Sabab:** upstream `prepare.py` bo'sh joyli yo'llarni qo'llab-quvvatlamaydi
— 42 ta tirnoqsiz `%LIBS_DIR%` / `%THIRDPARTY_DIR%` ishlatilishi bor. Eski
yo'lda "Projects **programming**" degan bo'sh joy bor edi va `dav1d`
bosqichi `'C:\Users\Oybek\Documents\Projects' is not recognized` xatosi
bilan yiqilardi. Rasmiy `docs/building-win.md` ham aynan shunday qisqa yo'l
tavsiya qiladi (`D:\TBuild`).

**Nima uchun butun `Projects programming` papkasi qayta nomlanmadi
(user'ning dastlabki g'oyasi):** Claude sessiyasining o'zi o'sha papkani
ushlab turadi (ishchi papka), shuning uchun sessiya ichidan qayta nomlab
bo'lmaydi — "Access denied". Faqat ostki papkani (build daraxtini)
ko'chirish mumkin bo'ldi. Qolgan 23 ta loyiha o'z joyida qoldi.

**Diqqat:** eski sessiyalarning ishchi papkasi hamon eski yo'lni
ko'rsatadi va Bash tool har chaqiruvda cwd ni o'shanga qaytaradi (papka
endi yo'q). Shuning uchun **doim absolyut yo'l ishlating**
(`C:\TBuild\tdesktop`), yoki PowerShell'da `Set-Location` bilan boshlang.

**How to apply:** yangi sessiyada tdesktop bilan ishlaganda repo yo'li
`C:\TBuild\tdesktop`. Xotira va hujjatlardagi eski yo'llar (bu faylgacha
yozilganlar) eskirgan. Kanonik holat:
`C:\TBuild\tdesktop\docs\superpowers\PROJECTS.md`.
[[project-track-status]] [[project-qt5-lib-ui-patch]]
