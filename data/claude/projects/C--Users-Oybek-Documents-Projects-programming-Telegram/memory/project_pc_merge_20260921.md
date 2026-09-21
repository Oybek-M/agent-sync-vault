---
name: project-pc-merge-20260921
description: "PC (DESKTOP-5CAUS66) da 2026-09-21: 3 ta CustomMod xotira bloki topildi; 399352 xabar merge QILINDI; eski v5 baza hali ko'chirilmagan"
metadata: 
  node_type: memory
  type: project
  originSessionId: 25c9aa91-ce37-4b89-8936-66cf1c54b1e3
  modified: 2026-09-21T18:54:14.227Z
---

2026-09-21, PC `DESKTOP-5CAUS66` (birinchi ish sessiyasi). Foydalanuvchi
ishni PAUZA qildi (Claude Code restart). Quyidagilar TEKSHIRILGAN, taxmin emas.

**Muhit:** `<tdesktop>` = `D:\TBuild\tdesktop` (branch Oybek, toza).
ArchiveRoot = `C:\Users\Oybek\customizationMainFolder`. Ishlayotgan ilova:
`C:\Users\Oybek\Pictures\TelegramDesktop\Telegram\Telegram.exe` (PID bor edi,
sxema v16 — ya'ni A4+/v17 build'idan OLDINGI nusxa). Xotira `memory\` laptop
papkasidan nusxalandi (35 fayl).

**Uchta xotira bloki (foydalanuvchi ogohlantirgan, tasdiqlandi):**
1. Joriy baza: `C:\Users\Oybek\customizationMainFolder\db\actioned_messages.db`
   — sxema v16, 2434 qator, 6 akkaunt, 09-14 22:56 dan beri.
2. Eski baza: `C:\Users\Oybek\Pictures\TelegramDesktop\CustomMod\actioned_messages.db`
   — sxema **v5**, 4307 qator (2021 deleted), 186 peer, 2026-06-29 -> 09-14 22:55.
   Yonida `AutoBackups\` 3 ta zip (08-02, 09-10, 09-14). Bu baza joriy bazaga
   KO'CHIRILMAGAN — alohida arxiv.
3. Ikki xil `tdata`: `...\Pictures\TelegramDesktop\Telegram\tdata` (CustomMod,
   faol) va `...\AppData\Roaming\Telegram Desktop\tdata` (rasmiy ilova).

**Asosiy vazifa — BAJARILDI (2026-09-21 22:51):** peer `7705575559`
(Badalboyeva Mubinabegim, account `1474449522`) bilan chat. Ikkinchi tomon
52 ta xabarni o'chirgan, AntiDelete ularni ushlab qolgan.
- `msg_id=399352`, `actioned_messages.id=2365`, type `deleted`,
  `msg_date=1790006034` (21.09.2026 20:53), `is_out=0`.
- Bazadagi matn (295 belgi) — tahrirdan OLDINGI versiya va u ekran suratidagi
  yakuniy matnning aniq PREFIKSI. Tahrirda oxiriga qo'shilgan:
  `,keyin bitta opam aytdiki dasturchilarga qiziqmen ertaga zamon qaha qarab ketoshini bilmesiz dedi,baribiram qiziqamanda,qancha topishadi dasturchilar`
- Kelishilgan merge rejasi (kod o'qib tasdiqlangan):
  1. `actioned_messages` id=2365 `original_text` -> YAKUNIY matn
     (`GetDeletedMessages` aynan shu ustunni ko'rsatadi);
  2. shu msg uchun `backup` qatori qo'shiladi, `original_text` = tahrirdan
     oldingi 295 belgili matn (`GetEditHistory` `type='backup'` qatorlarini
     rowid bo'yicha o'qiydi, `gEditedCache` eng kichik rowid ni oladi);
  3. `text_cache.text` (msg 399352) -> YAKUNIY matn;
  4. `notes` ga manba yoziladi (mobil Novagram ekran surati).
- Natija: `id=2365` (deleted) 444 belgi (yakuniy matn), yangi `id=2463`
  (backup) 295 belgi (tahrirdan oldingi), `text_cache` 444 belgi.
  Zaxira `...pre-edit-merge-20260921-225146.bak` (+wal/shm), undo log
  `undo_edit_merge_20260921-225146.json`, `PRAGMA quick_check: ok`.

**Ikkinchi vazifa — TEKSHIRILDI:** sozlamalar joyida. Registry'da
`ghostMode`, `spoofMobile`, `storyAnonymousView`, `storyMediaBackupEnabled`
= true; qolgan kalitlar registry'da YO'Q, lekin kodda standart qiymati
`true` (antiDelete, antiEdit, bypassRestrictions, offlineDb, mutualContact*,
activityHistoryTrackAllContacts, upstreamCheckEnabled). Dalil — bugungi
yozuvlar: actioned_messages 825, activity_history 2573, text_cache 2296,
media_index 86. Per-peer "o'chirilgan" ro'yxatlar bo'sh.
KUZATILSIN: `ghost_reads` jadvali bo'sh (0 qator) — Ghost Mode yoqilgan,
lekin hali o'qish yozilmagan. Sozlamalar registry'da:
`QSettings("CustomMod", "TelegramDesktop")` = `HKCU\Software\CustomMod\TelegramDesktop`.
Peer ro'yxatlari: `<ArchiveRoot>\config\peer_lists.json`.

**Uchinchi vazifa — BAJARILDI (2026-09-21 23:38): arxiv C: dan E: ga.**
`ArchiveRoot` endi `E:\customizationMainFolder` (3.86 GB, 459 fayl).
Sabab: C: da atigi 12.6 GB bo'sh qolgan edi. Xavfsiz o'tdi, chunki
bazadagi media yo'llari NISBIY (10 jadval skanerlandi, absolut yo'l
0 ta) — baza tahrirlanmadi. Yo'l registrda:
`HKCU\Software\CustomMod\TelegramDesktop` -> `archiveRootPath`
(ishlayotgan 7.2.7 build bu kalitni biladi — binar ichida satr borligi
tekshirildi; kod 08-15, commit 2901819e1f). Nusxa tasdiqlangan: fayl
soni + hajm mos, `db/` va `config/` SHA256 bayt-mabayt bir xil,
`integrity_check: ok`, 2521 qator, sxema v16. Eski papka O'CHIRILMADI:
`C:\Users\Oybek\customizationMainFolder.moved-20260921-233820`.
Ichki tuzilish ALLAQACHON so'nggi versiyada edi
(`medias/db/config/backups/bombmedia`) — qayta qurish kerak emas edi.
ESKI tuzilish faqat alohida iyun arxivida:
`Pictures\TelegramDesktop\CustomMod` (v5, 4307 qator) — hali hal
qilinmagan.

**Why:** ish o'rtasida to'xtadi; bu ma'lumotlarni qayta yig'ish uchun bazani
yana skanerlash kerak bo'lardi.

**How to apply:** restartdan keyin shu fayldan davom ettir; avval ilova
yopiqligini tekshir. [[reference-machines-paths]] [[project-track-status]]
