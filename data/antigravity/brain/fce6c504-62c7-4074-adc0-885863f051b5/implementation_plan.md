# Money Manager (Realbyte) Ma'lumotlar Bazasini Birlashtirish (Merge) Rejasi

Ushbu reja **iPhone 13 Pro** shifrlangan zaxira nusxasidagi 3,087 ta tarixiy tranzaksiyalarni (2024-yil noyabrdan to 2026-yil avgustgacha) **Samsung Galaxy Note 10+** telefoningizdagi joriy Money Manager bazasi (228 ta yangi tranzaksiya: 2026-08-11 dan to bugungacha) bilan bitta yaxlit bazaga xavfsiz birlashtirish (merge) uchun ishlab chiqildi.

---

## User Review Required

> [!IMPORTANT]
> **Xavfsizlik choralari:**
> 1. Note 10+ dagi joriy baza telefonda alohida xavfsiz joyga (`/sdcard/money_android_backup_before_merge.sqlite`) va kompyuterga 100% zaxiralab olingan. Har qanday holatda 1 soniyada orqaga qaytarish kafolatlangan.
> 2. iPhone (2024-11-12 dan 2026-08-10 gacha) va Android (2026-08-11 dan 2026-09-06 gacha) vaqtlari bir-biriga mukammal ulanadi (oraliqda uzilish yoki tushib qolgan kunlar yo'q).

> [!NOTE]
> **Boshlang'ich qoldiqlar (Difference balansi) bo'yicha yechim:**
> Siz Note 10+ ga o'tganingizda (11–13-avgust) kartalar va naqd pullarning haqiqiy qoldiqlarini "Difference" (Tuzatish) sifatida kiritgan ekansiz. 
> iPhone'dagi 3,087 ta tarixiy yozuvlar qo'shilgach, barcha kartalarning o'sha kungi balansi o'z-o'zidan to'g'ri chiqadi (masalan, UzCard Ipak Yo'li = 1,050,000, NBU Humo = 694,479 va h.k.). 
> Shu sababli yangi bazada summa ikki marta hisoblanib ketmasligi uchun o'sha 12 ta boshlang'ich "Difference" tranzaksiyasi iPhone yakuniy qoldig'i bilan Android boshlang'ich qoldig'i orasidagi aniq farq (Delta) ga moslashtiriladi. Natijada **joriy balansingiz ham, o'tmishdagi barcha xarajatlaringiz ham bir tiyinigacha aniq chiqadi**.

---

## Proposed Changes

### 1. Hisoblar (Accounts / Kartalar) bog'lanishi
iPhone va Android hisoblarining nomlari va valyutalari 100% moslashtiriladi:
* `UzCard (HB)` $\rightarrow$ `Hamkor Bank - UzCard`
* `Humo (HB)` $\rightarrow$ `Hamkor Bank - HUMO`
* `VISA (HB)` $\rightarrow$ `Hamkor Bank - VISA`
* `Cash B-day (UZS)` $\rightarrow$ `Saving (UZS)`
* `Tanga` $\rightarrow$ `Tanga (UZS)`
* `Humo (NBU)` $\rightarrow$ `NBU - HUMO`
* `Cash (Pocket)` $\rightarrow$ `Cash - Pocket`
* `VISA (UZUM)` $\rightarrow$ `UZUM - VISA`
* `UzCard (Ipak yuli)` $\rightarrow$ `IpakYuli Bank - UzCard`
* `Cash (Wallet - USD)` $\rightarrow$ `Cash - Wallet (USD)`
* `Cash (Wallet - UZS)` $\rightarrow$ `Cash - Wallet (UZS)`
* Tarixda bo'lgan `ATTO (Virtual)` (1 ta tx) va `Card` hisoblari ham yo'qolib ketmasligi uchun Android `ASSETS` jadvaliga kiritiladi.

### 2. Kategoriyalar (`ZCATEGORY`) bog'lanishi
* 54 ta kategoriya ikkala tizimda bir xil UID ga ega.
* Qolgan 8 ta kategoriya (`Debt`, `Party`, `Government`, `Return`, `Premium apps`, `Transfer`) o'zaro nomlari bo'yicha to'liq bog'lanadi, etishmayotganlari qo'shiladi.

### 3. Tranzaksiyalar (`INOUTCOME`) birlashishi
* iPhone'dagi 3,087 ta yozuv Android sxemasiga o'giriladi (`ZDATE` ms ga, `ZTXDATESTR` $\rightarrow$ `WDATE`, `ZMEMO` $\rightarrow$ `ZDATA`).
* 3,087 ta eski yozuv + 228 ta yangi yozuv $\rightarrow$ **Jami 3,315 ta tranzaksiya** bitta xronologik jadvalga birlashadi.

### 4. SMS Bank Makroslari (`MESSAGEMACRO2`)
* iPhone'da shakllangan 366 ta avtomatik bank SMS tanish qoidalari (Hamkorbank, NBU, Uzum, Ipak Yo'li va h.k.) yangi karta UID lariga ulanib, Android bazasiga to'liq o'tkaziladi. Android'da SMS kelganda ilova kartalarni yana avtomatik taniydi.

---

## Verification Plan

### Avtomatlashtirilgan tekshiruv:
1. `PRAGMA integrity_check` $\rightarrow$ Baza strukturasining butunligini tekshirish.
2. Tranzaksiyalar sonini tekshirish (`count(*) = 3315`).
3. Barcha hisoblardagi joriy qoldiqlarni Note 10+ dagi hozirgi balans bilan solishtirib ko'rish.

### Qurilmadagi amaliy tekshiruv:
1. Note 10+ da Money Manager ilovasini to'xtatish (`am force-stop`).
2. Birlashgan `money_android.sqlite` bazasini ilova papkasiga joylashtirish va ruxsatlarni to'g'rilash (`chmod 660`, `chown u0_a315:u0_a315`).
3. Foydalanuvchi Money Manager ilovasini ochib, barcha yillar (2024, 2025, 2026) bo'yicha hisobotlar, oylar va kartalar qoldiqlari joyida ekanligini ko'zdan kechiradi.
