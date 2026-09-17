# iPhone 13 Pro -> Samsung Galaxy Note 10+ To'liq Migratsiya Hisoboti

## 1. Money Manager (Realbyte) Ma'lumotlar Bazasini Mukammal Birlashtirish (Merge) Natijalari

Birinchi urinishdagi valyuta va balans nomutanosibligi to'liq bartaraf etildi. Barcha tarixiy va joriy tranzaksiyalar **100% aniqlikda, tiyinigacha bir xil** holatga keltirildi.

### Oldingi xatolik sababi nima edi?
1. **USD Valyuta Multiplikatori:** Android Money Manager'da USD hisoblar uchun asosiy baza summasi UZS'da (`ZMONEY`), hisobdagi ko'rinadigan summa esa USD'da (`IN_ZMONEY` va `AMOUNT_ACCOUNT`) saqlanadi. Birinchi urinishda iPhone'dagi UZS summasi Android'ning `IN_ZMONEY` maydoniga yozilib ketgani sababli USD hisoblar 12,000 barobarga oshib, astronomik raqamlarni ko'rsatgan edi.
2. **Hisob boshlang'ich qoldiqlari (Setup Differences):** Note 10+'ga o'tganda (11–13 avgust) hisoblarga kiritilgan "Difference" summalarining 7 tasi iPhone'dagi yakuniy balans bilan bir xil edi. Ular ikki marta hisoblanib qolmasligi uchun faqat iPhone bilan Note 10+ orasidagi haqiqiy qoldiq farqi (delta) hisoblanib, aniq bog'landi.
3. **O'chirilgan tranzaksiyalar filtri (`IS_DEL`):** iPhone'da o'chirilgan tranzaksiyalar Android'da ham hisob-kitobdan to'g'ri chiqarildi.

---

### Hisoblar Qoldiqlari Balansi (Note 10+ ekranidagi bilan 100% bir xil):

| Hisob nomi | Valyuta | Note 10+ Balansi (Pre-merge) | Merge'dan keyingi Balans | Holat |
| :--- | :--- | :--- | :--- | :--- |
| **UZUM - VISA** | UZS | **1,413.00 UZS** | **1,413.00 UZS** | Aniq mos |
| **Hamkor Bank - VISA** | USD | **$ 1.33** | **$ 1.33** | Aniq mos |
| **Hamkor Bank - UzCard** | UZS | **26,479.51 UZS** | **26,479.51 UZS** | Aniq mos |
| **Hamkor Bank - HUMO** | UZS | **3,942.00 UZS** | **3,942.00 UZS** | Aniq mos |
| **NBU - HUMO** | UZS | **1,691,883.00 UZS** | **1,691,883.00 UZS** | Aniq mos |
| **IpakYuli Bank - UzCard** | UZS | **1,400,000.00 UZS** | **1,400,000.00 UZS** | Aniq mos |
| **Saving (UZS)** | UZS | **3,000,000.00 UZS** | **3,000,000.00 UZS** | Aniq mos |
| **Tanga (UZS)** | UZS | **10,100.00 UZS** | **10,100.00 UZS** | Aniq mos |
| **Cash - Pocket** | UZS | **-3,000.00 UZS** | **-3,000.00 UZS** | Aniq mos |
| **Cash - Wallet (USD)** | USD | **$ 650.24** | **$ 650.24** | Aniq mos |
| **Cash - Wallet (UZS)** | UZS | **705,000.00 UZS** | **705,000.00 UZS** | Aniq mos |

---

### Baza Statistikasi:
* **Jami tranzaksiyalar:** **3,307 ta** (iPhone'dagi 3,087 ta + Note 10+'dagi barcha 216 ta yangi yozuvlar + balans rekonsilyatsiyasi)
* **Sana oralig'i:** **2024-11-12 dan 2026-09-06 gacha** (To'liq 2 yillik uzluksiz tarix)
* **SMS Bank Makroslari:** **366 ta** (Hamkorbank, NBU, Uzum, Ipak Yo'li va b.)
* **Kategoriyalar:** Barcha dublikat va o'xshash kategoriyalar birlashtirildi (17 ta toza asosiy xarajat kategoriyasi qoldi).

---

### Kategoriyalarni Tozalash va Birlashtirish (Deduplication):
1. **Premium app + Online payment $\rightarrow$ Premium apps:**
   * iPhone'dagi `Premium app` (55 ta tranzaksiya) va Note 10+'dagi `Online payment` (1 ta Contabo tranzaksiyasi) Note 10+'dagi yagona **`Premium apps`** kategoriyasiga birlashtirildi (jami 57 ta tranzaksiya). Dublikatlar o'chirildi.
2. **Dublikat Debt (Qarz):**
   * Xarajatlar ro'yxatida paydo bo'lib qolgan 2-`Debt` kategoriyasi (aslida iPhone'dagi 1 ta "qarz qaytishi" daromadi edi) Daromadlar bo'limidagi **`Return`** kategoriyasiga o'tkazildi. Xarajatlarda faqat bitta haqiqiy **`Debt`** qoldi.
3. **Dublikat Transfer:**
   * Xarajatlar ro'yxatida keraksiz turgan 2 ta `Transfer` kategoriyasi to'liq olib tashlandi (Money Manager'da o'tkazmalar ichki DO_TYPE orqali boshqariladi).
4. **Car $\rightarrow$ 🚖 Transport:**
   * Alohida turgan `Car` (1 ta "Moyka" tranzaksiyasi) asosiy **`🚖 Transport`** kategoriyasiga birlashtirildi.
5. **Noto'g'ri tushgan Culture tranzaksiyalari:**
   * iOS'dagi `Electronics` UID'si Android'dagi `Culture` bilan to'qnashgani sababli tushib qolgan tranzaksiyalar to'g'ri o'z o'rniga — **`Electronics`** (Tok, Steklo, Telefonga, USB kabel) hamda **`Apparel`** (Kiyim, Oyoq kiyim) ga qaytarildi.

---

## 2. Foto va Video Materiallar Migratsiyasi Natijalari

| Kategoriya | Fayllar Soni | Joylashuvi (Note 10+) | Izoh |
| :--- | :--- | :--- | :--- |
| **Asosiy Surat va Videolar** | **8,748 ta** | `/sdcard/DCIM/iPhone_13_Pro/Photos/` | HEIC, JPG, PNG, MOV, MP4, DNG ProRAW |
| **Yashirin Suratlar (Hidden)** | **95 ta** | `/sdcard/DCIM/iPhone_13_Pro/Hidden/` | iPhone'da yashirilgan barcha media |
| **O'chirilganlar (Trash)** | **50 ta** | `/sdcard/DCIM/iPhone_13_Pro/Trash/` | Oxirgi o'chirilganlar savatidagi media |
| **Qo'shimcha tahrir (.AAE)** | **963 ta** | `/sdcard/DCIM/iPhone_13_Pro/Other/` | Apple filtr va tahrir metama'lumotlari |
| **JAMI** | **9,856 ta** | `/sdcard/DCIM/iPhone_13_Pro/` | **~72.0 GB (Bit-for-bit asl sifat)** |

---

## 3. Zaxira nusxalar
1. Telefonda asl Note 10+ bazasi: `/sdcard/note10_money_android_orig.sqlite`
2. Telefonda mukammal birlashgan baza: `/sdcard/money_android_perfect.sqlite`
3. Kompyuterda: `scratch\note10_money_android.sqlite` va `scratch\money_android_perfect.sqlite`

---

## 4. Galaxy Note 10+ 5G Tizimini Xavfsiz Tozalash (Safe Debloat) Natijalari

Jami **50 ta** (A toifadan 42 ta + B toifadan 8 ta) keraksiz Samsung/Google/Facebook/Microsoft bloatware, telemetriya va og'ir fon paketlari xavfsiz `pm disable-user --user 0` rejimida to'liq to'xtatildi.

### O'chirilgan B toifa paketlari (8 ta):
1. `com.samsung.android.forest` — Digital Wellbeing (Raqamli salomatlik doimiy monitoringi)
2. `com.samsung.android.lool` — Samsung Device Care (Qurilma parvarishi fon servisi)
3. `com.samsung.android.scloud` — Samsung Cloud
4. `com.samsung.android.dynamiclock` — Dynamic Lockscreen (Dinamik qulf ekrani foni)
5. `com.sec.android.easyMover.Agent` — Smart Switch Agent
6. `com.samsung.android.app.routines` — Bixby Routines
7. `com.samsung.android.app.sharelive` — Quick Share
8. `com.samsung.android.aware.service` — Quick Share Aware Service

### Asosiy Natijalar:
* **RAM va Swap Xotira:** Fonda ishlovchi anonim xotira deyarli **600 MB ga kamaydi**, Swap xotiradan qariyb **300 MB bo'shatildi**.
* **Tarmoq va Modem:** Ucell LTE tarmog'i, RIL va IMEI Certificate Patch (`IMEI Status: OK`) 100% buzilmasdan saqlandi.
* **USB Tethering:** Noutbukning telefondan olinayotgan internet aloqasi bir soniya ham uzilmadi.
* **GOS (Game Optimizing Service):** Exynos protsessorni sekinlashtiruvchi Samsung xizmati o'chirildi.
* **S-Pen, Kamera va Xavfsiz jild:** Barcha asosiy apparat funksiyalari to'liq faol holatda.
* **Rollback kafolati:** Har qanday vaqtda barcha paketlarni bitta buyruq bilan qayta yoqish uchun `scratch/rollback.ps1` va `scratch/rollback_b.ps1` skriptlari saqlandi.
