---
name: upstream-sync-plan
description: "tdesktop fork'ni official upstream (telegramdesktop/tdesktop) bilan sinxronlash rejasi — 552 commit orqada, bosqichma-bosqich merge strategiyasi"
metadata:
  node_type: memory
  type: project
  originSessionId: ac5c4a52-ab2f-49b0-9613-a2bbd2179d6d
---

2026-07-11 da user upstream'dan 550+ commit orqada qolganimizni aytdi va
sync qilish kerakmi deb so'radi. `git fetch upstream` orqali aniq holat
tekshirildi va to'liq reja yozildi:
`docs/superpowers/plans/2026-07-11-upstream-sync-552-commits.md`
(commit `598d5bbf1b`, `origin/Oybek`ga push qilingan).

## Asosiy topilmalar
- Merge-base: `7f8c690d85` (2026-06-30). Biz 552 commit orqada, 49 commit
  oldinda (o'zimizning custom ish).
- Upstream 379 fayl o'zgartirgan, biz 56 ta, **24 tasi ikkalasida ham**
  — aynan eng nozik CustomMod integratsiya joylari: `apiwrap.cpp`
  (Forward Bypass), `history_item.cpp` (delete/edit arxiv), `data_session.cpp`
  (foto hook), `data_peer.cpp`/`data_channel.cpp`/`data_user.cpp`.
- `lib_ui` submodule ham ikkala tomonda merge-base'dan farqli commit'ga
  ishora qiladi — bizda mahalliy Qt5-moslik patch bor (faqat lokal,
  hech qachon push qilinmagan), bu alohida hal qilinishi kerak.

## Tavsiya (Claude'ning fikri, user so'ragan edi)
HA, sync qilish kerak (xavfsizlik/protokol yangilanishlari uchun,
kechiktirish texnik qarzni jamg'aradi), lekin BITTA katta merge emas —
**bosqichma-bosqich** (3-5 partiya), alohida branch/worktree'da, har
partiyadan keyin build+regression test bilan, faqat tasdiqlangach
`Oybek`ga qo'shish. Vaqt taxmini: 6-10 soat, bir necha sessiyaga
bo'lingan holda.

## Holat (2026-07-11 — merge BAJARILDI, build kutilmoqda)

Merge muvaffaqiyatli yakunlandi:
- Worktree: `.worktrees/upstream-sync-wip` (branch `upstream-sync-wip`),
  asosiy `Oybek` branch (main worktree) HECH TEGILMAGAN.
- Merge commit: `c19741a864` — bitta yo'la (A varianti, staged emas —
  chunki haqiqiy konflikt kutilganidan kam chiqdi: 24 ta "ikkalasi ham
  o'zgargan" fayldan atigi 6 tasida (3 kod + 2 submodule) haqiqiy
  konflikt bor edi, qolgan 21 tasi avtomatik, muammosiz birlashdi).
- Hal qilingan konfliktlar: `history.cpp` (ikkala tomon qo'shimchasi
  saqlandi), `history_view_element.cpp` (bizning AntiDelete overlay +
  upstream'ning `richPage()`→`translatedRichPage()` rename'i),
  `info_media_grid_zoom.cpp` (bizning Qt5/Qt6 guard upstream'ning
  soddaroq `e->pos()` yechimi bilan almashtirildi), `tgcalls` submodule
  (upstream pointer olindi), `lib_ui` submodule (upstream pointer +
  bizning Qt6.5+ accessibility guard patch qayta qo'llandi, chunki
  o'sha aniq fayl ikkala tomonda o'zgarmagan edi).
- Build'dan oldingi qo'shimcha tekshiruv (grep-based, kod o'qib): barcha
  asosiy CustomMod hook nuqtalari (AntiDelete, photo-hook, forward
  bypass, media save, style tokenlar) sog'lom. User buyicha qaror: 21 ta
  auto-merge bo'lgan faylni qatorma-qator qayta ko'rib chiqish SHART
  EMAS — C++ compile-error'lari API mos kelmasligini grep'dan aniqroq
  topadi, shuning uchun qolgan tekshiruv BUILD orqali qilinadi.
- **Backup**: `pre-upstream-sync-2026-07-11` tag (`origin`ga push
  qilingan) — kerak bo'lsa shu holatga qaytish mumkin.

**2026-07-11, kechqurun — YAKUNLANDI (Oybek'ga qo'shildi)**: User uyga
qaytgach, worktree'da alohida tekshirish/build shart emas dedi
("qanday bo'lsa ham 0'dan build qilamiz") — shuning uchun
`upstream-sync-wip` to'g'ridan-to'g'ri `Oybek`ga merge qilindi
(konfliktsiz, `fd398caf43`), `origin`ga push qilindi, keyin worktree +
branch tozalandi (`git worktree remove --force` + `git branch -d`).

**Tuzatilgan xato**: worktree o'chirilganda undagi `lib_ui` submodule'ga
yaratilgan mahalliy Qt5-patch commit (`72fb332`) yo'qoldi (submodule
git-katalogi asosiy `.git/modules` bilan ulashilmagan ekan) — bu
`Oybek`ga push qilingan commit'ni vaqtincha noto'g'ri holga keltirdi.
Saqlab qo'yilgan patch-diff fayl orqali tuzatildi (yangi commit
`70e6f7f`, asosiy repo'da doimiy), alohida fix commit `8cb4494e47` bilan
push qilindi. **Saboq**: worktree ichida submodule'ga patch/commit
yaratilsa, worktree o'chirishdan OLDIN diff'ni faylga saqlab qo'yish
kerak — worktree submodule git-katalogi asosiy repo bilan har doim
ham ulashilmaydi.

**Yakuniy holat**: `Oybek` = upstream/dev (552 commit) + bizning barcha
commit'lar, to'liq sinxron, `origin`da (`878157154d`). Worktree/branch
yo'q, faqat `Oybek` (asosiy papkada) qoldi. Submodule'lar to'liq init
qilingan va toza (faqat `range-v3/doc/gh-pages` — Doxygen hujjat, C++
build'ga ta'siri yo'q — Windows fayl-nomi uzunligi tufayli to'liq emas).

**Qolgan**: Faqat BUILD (Visual Studio, asosiy `tdesktop` papkasida,
`configure.bat` orqali — bu YANGI, boshidan build, chunki `out/`
oldingi Oybek holati uchun edi). User buni o'zi qiladi. Build
muvaffaqiyatli bo'lgach: to'liq CustomMod funksional sinovi (device
spoof, AntiDelete/AntiEdit, Forward Bypass, Backup/Restore, media
hook'lar).

**How to apply**: Keyingi sessiyada bu mavzu davom etsa — reja/merge
bosqichi TO'LIQ TUGAGAN, hech narsani qaytadan boshlash SHART EMAS.
Agar build xatolari kelsa, ular ko'pincha yuqoridagi hal qilingan
konflikt joylariga yaqin bo'lishi mumkin (ayniqsa `lib_ui` qayta-patch
qilingan joy va `history_view_element.cpp`dagi rename).
[[custom-mod-v2-plan-status]] (CustomMod v2.0 ishi)dan mustaqil, alohida
initsiativa — lekin ikkalasi ham bir xil fayllarga tegadi, shuning
uchun build muvaffaqiyatsiz bo'lsa CustomMod v2.0 funksiyalarini ham
qayta tekshirish kerak bo'ladi.
