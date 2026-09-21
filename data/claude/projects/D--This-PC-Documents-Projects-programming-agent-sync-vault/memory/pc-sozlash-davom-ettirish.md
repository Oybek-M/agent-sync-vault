---
name: pc-sozlash-davom-ettirish
description: Uy PC'sini ish holatiga keltirish tugallanmagan - qayerdan davom etishni tdesktop repo'sidagi hujjat yozadi
metadata:
  type: project
---

Uy PC'sini (`DESKTOP-5CAUS66`) to'liq ish holatiga keltirish
2026-09-21 da tugallanmagan holda to'xtadi (foydalanuvchi ishga ketdi).

**To'liq holat repo hujjatida** — bu yerda takrorlanmaydi:
`D:\TBuild\tdesktop\docs\PC-SETUP-STATE.md` (branch `Oybek`, push qilingan).
Yo'llar jadvali: `docs/MACHINES.md`.

**To'xtagan nuqta:** MSVC 14.44 toolset chala o'rnatilgan (`cl.exe` yo'q),
`vs_installer` qotgan va jarayonlari elevated. Foydalanuvchi VS Installer
GUI orqali qo'lda qo'shishi kerak, keyin `D:\TBuild\run-prepare.ps1`
o'zi Qt va 33 kutubxonani yig'a boshlaydi.

**Why:** Bu ish [[oybek-ikki-kompyuter]] maqsadiga xizmat qiladi — PC
ishlamasa laptopni ofisda qoldirib bo'lmaydi.

**How to apply:** Yangi sessiyada avval `PC-SETUP-STATE.md` ni o'qing,
holatni `type D:\TBuild\prepare-status.txt` bilan tekshiring, keyin
davom eting. Yo'llarni MACHINES.md jadvalining PC ustunidan oling.
