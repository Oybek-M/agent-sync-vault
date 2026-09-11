---
name: project-qt6-build-env
description: "tdesktop Qt6 build muhiti: QT muhit o'zgaruvchisi 6.11.1 bo'lishi SHART, dnsapi.lib kerak. Eski Qt5 yozuvi bekor qilindi (2026-08-14)."
metadata: 
  node_type: memory
  type: project
  originSessionId: c2e2de8a-c7c4-4a64-a258-2bd25ec52d38
  modified: 2026-08-14T12:19:46.375Z
---

**2026-08-14 da yangilandi.** Bu faylning eski mazmuni ("bu fork Qt 5.15.18
da build bo'ladi, Qt6 ga o'tmang") endi **BEKOR** — A6 migratsiyasi tugadi,
tree Qt 6.11.1 da quriladi.

## 🔴 QT muhit o'zgaruvchisi tuzog'i

`cmake/external/qt/package.cmake:10-12`:

```cmake
if (DEFINED ENV{QT})
    set(qt_requested $ENV{QT} CACHE STRING "Qt version" FORCE)
endif()
```

`FORCE` — ya'ni `QT` muhit o'zgaruvchisi **har konfiguratsiyada keshni
qayta yozadi**. Foydalanuvchi darajasida `QT=5.15.18` qolib ketgan edi;
Visual Studio uni meros qilib olib, ZERO_CHECK har CMake qayta
generatsiyasida Qt5 ni so'rardi va `package.cmake:68` da yiqilardi:

> Configured Qt version 6.11.1 does not match requested version 5.15.18

**2026-08-14 da tuzatildi:** `[Environment]::SetEnvironmentVariable('QT',
'6.11.1','User')`. Orqaga qaytarish — o'sha buyruq `'5.15.18'` bilan.

**Muhim:** VS muhit o'zgaruvchilarini ishga tushishda meros qiladi —
o'zgartirgach VS ni **yopib qayta ochish** shart.

## dnsapi.lib

Qt6Network ichidagi `qdnslookup_win.cpp.obj` `DnsQueryEx`,
`DnsWriteQuestionToBuffer_W`, `DnsExtractRecordsFromMessage_W` ni
chaqiradi — `dnsapi.lib` da. Link ro'yxatida yo'q edi (LNK1120).
`Telegram/CMakeLists.txt` dagi `if (MSVC)` blokiga qo'shildi —
`cmake_helpers` submodule'ga EMAS, shunda upstream sync'da konflikt yo'q.

## 🔴 `cmake/` submodule ichidagi LOKAL patchlar (2026-09-08)

`git submodule update` bu ikkalasini ham **o'chirib yuboradi** -- upstream
sync'dan keyin doim qayta qo'yish kerak. Ikkalasi ham upstream'ga
yuborilmaydi, chunki mashinaga xos.

| Fayl | Patch | Nega |
|---|---|---|
| `cmake/options_win.cmake` | `/MP` -> `/MP6` | Raqamsiz `/MP` 16 yadroni oladi, 15 GB RAM to'lib OS muzlaydi |
| `cmake/external/qt/package.cmake` | `zlibstatic.lib`/`zlibstaticd.lib` -> `libzs.lib`/`libzsd.lib` | prepare.py pinlagan zlib (v1.3.2-85, `e3dc0a8`) statik kutubxonani `libzs` deb nomlaydi; `zlibstatic` bu zlib'da umuman yaratilmaydi. Upstream qatori eskirgan |

zlib patchi'siz `Telegram` LNK1181 bilan yiqiladi. U 7.2.6 gacha zarar
qilmasdi, chunki `ZLIB::ZLIB` Telegram'ning link qatoriga chiqmasdi.

## Upstream merge'dan keyingi MAJBURIY qadam

Merge submodule pointer'larini yangilaydi, lekin ishchi nusxani EMAS.
`git submodule update --init --recursive` bajarilmasa, `lib_ui` eski
qolib, o'nlab soxta xato beradi (`Ui::Fixed`, `Icon::reset`,
`IsWordSeparator`, `ui_touch_forward.h` va h.k.) -- ular kod xatosi emas.

Keyin yuqoridagi ikkala patchni qayta qo'ying.

## IntelliSense shovqini

Build'dan keyin VS `Error (active)` (E-prefiksli) yuzlab xato ko'rsatishi
mumkin -- `rpl has no member`, `PeerData is undefined` va h.k. Bular
kompilyatorniki EMAS; `Build: N succeeded, 0 failed` bo'lsa ilova sog'lom.
Tozalash: VS ni yop, `out\.vs` ni o'chir, solution'ni qayta och.

## VS2026 da qo'lda build retsepti

🔴 **`Telegram.slnx` ni oching, `.sln` ni EMAS** (2026-09-11). CMake 4.2 +
"Visual Studio 18 2026" generatori faqat `.slnx` yozadi. Eski `Telegram.sln`
2026-08-02 da muzlab qolgan edi va target o'chirilganda (7.2.7: rlottie)
o'sha loyihani qurishga urinib o'nlab C1083 berdi. U
`Telegram.sln.stale-20260802` ga qayta nomlandi.

7.2.7 dan boshlab `tlottie` (Rust) kerak -- `prepare.py rust tlottie`
bilan quriladi, natija `Libraries\win64\tlottie\out\lib\tlottie.lib`.

LNK1102 (out of memory) link paytida chiqsa: parallel kompilyatsiya +
link xotira bosimi. Qayta build qiling (faqat link qoladi), Chrome'ni
yoping. C: da kamida ~30 GB bo'sh joy bo'lsin: pagefile shu diskda va link
paytida kengayadi -- 18 GB bo'sh bilan ham LNK1180 berdi (2026-09-11).
Eski Qt5 (`qt_5.15.18` + `Qt-5.15.18`, 9.3 GB) o'sha kuni o'chirildi.
OGOHLANTIRISH: CustomDB uchun `sqlite3.c` o'sha Qt5 manbasidan kompilyatsiya
qilinar ekan (CMake keshida ko'rinmaydi, `Telegram/CMakeLists.txt` da). U
`Telegram/ThirdParty/sqlite/` ga ko'chirildi (SQLite 3.51.3). Libraries
ichidan biror narsani o'chirishdan oldin `grep -rn Libraries/win64
Telegram/CMakeLists.txt` qiling. tde2e dagi sqlite yaramaydi (tdsqlite3_*).

`C:\TBuild\tdesktop\out\Telegram.slnx` → Release + x64 → Telegram
proyektiga o'ng tugma → **Build**. Rebuild/Clean QILMANG (3+ soat
yo'qoladi). Debug konfiguratsiyasi ishlamaydi va kerak ham emas.

[[project-build-tree-moved]] [[project-qt6-post-build-issues]]
