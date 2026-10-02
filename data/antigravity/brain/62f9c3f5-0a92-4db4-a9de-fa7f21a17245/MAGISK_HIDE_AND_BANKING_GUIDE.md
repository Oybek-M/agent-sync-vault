# Samsung Galaxy Note 10+ 5G: Magisk va Root'ni Bank Ilovalaridan Yashirish Qo'llanmasi

> **Qurilma:** Samsung Galaxy Note 10+ 5G (`SM-N976N` koreys modeli, `N976B` xalqaro ROM porti)  
> **Android versiyasi:** Android 12 (One UI 4.1)  
> **Yadro (Kernel):** CruelKernel-v5.1+ (Linux 4.14)  
> **Magisk versiyasi:** v24.3 (Barqaror, CruelKernel bilan 100% mos)  
> **Maqsad:** Magisk ilovasini va Root izlarini bank ilovalari (Click, Uzum Bank, Paynet, Hamkorbank, Kapitalbank, Ipak Yuli va h.k.) hamda davlat ilovalaridan (OneID, Soliq) to'liq yashirish.

---

## 1. Nazariy Asos: Nima uchun Bank Ilovalari Rootni Sezadi?

Bank ilovalari rootni 4 ta asosiy qatlam orqali tekshiradi:

1. **Paket nomi (Package Detection):**  
   Ilova `PackageManager` orqali tizimda `com.topjohnwu.magisk` nomli ilova o'rnatilganligini tekshiradi. Agar bu nom ro'yxatda chiqsa — ilova darhol bloklanadi.
2. **Bootloader va Tizim parametrlari (Props Detection):**  
   `ro.boot.verifiedbootstate` (`orange` yoki `green`), `ro.boot.flash.locked` (`0` yoki `1`) kabi parametrlar orqali bootloader ochilgani seziladi.
3. **Root fayllari va Su binar fayli (File/Binary Detection):**  
   Ilova `/system/bin/su`, `/data/adb/magisk` kabi yo'llarni qidiradi.
4. **Zygote va Jarayonlar (Process/Injection Detection):**  
   Ilova o'z xotirasi (memory map) va Zygote jarayonlarida inyeksiyalar borligini tekshiradi.

---

## 2. Magisk 24.3 da Nega "Hide the Magisk app" Xato Berdi?

* **Internet yoqilganda ("Failed!"):**  
  Magisk 24.3 serverdan `stub.apk` yuklab olishga uringanida, hozirgi GitHub serverlari v30.6 ga o'tib ketgani sababli 404 HTML xatolik sahifasini yuklab olgan va uni APK deb o'qiy olmagan.
* **Samolyot rejimida ("Root was lost"):**  
  Magisk 24.3 o'zining ichki stub faylini yaratib o'rnatgan, ammo Magisk 24.3 kodidagi xatolik tufayli stub'ga asl APK'ni nusxalash huquqi berilmagan va stub internetdan yuklay olmagach "root was lost" deb ogohlantirish bergan.

---

## 3. Qilingan Ishlar va Amalga Oshirilgan Yechimlar

### A. Tizim Darajasida Yashirish (`pm hide`)
`com.topjohnwu.magisk` paketi `pm hide` orqali to'liq yashirildi:
- Bank ilovalari `pm.getPackageInfo("com.topjohnwu.magisk")` chaqirganda `NameNotFoundException` qaytadi (0% ko'rinmaydi).
- Magisk ilovasi menyudan ham yo'qoladi, ammo `magiskd` daemoni fonda ishlashda davom etadi.

### B. Bootloader Holatini Niqoblash (Props Spoofing)
Har bir tizim qayta yuklanganda (reboot) avtomatik ishlaydigan script o'rnatildi:  
Yo'li: `/data/adb/service.d/02-hide-props.sh`
- `ro.boot.verifiedbootstate` -> `green` (aslida `orange` edi)
- `ro.boot.flash.locked` -> `1` (aslida `0` edi)

### C. Zygisk DenyList
Barcha O'zbekiston bank va davlat ilovalari barcha sub-process'lari bilan birga DenyList'ga kiritilgan:
- Click (`air.com.ssdsoftwaresolutions.clickuz`)
- Uzum Bank & Uzum Tezkor (`uz.uzum.app`, `uz.uzum.tezkor`)
- Hamkorbank (`com.hamkorbank.mobile`)
- Paynet (`uz.paynet.app`)
- Kapitalbank (`uz.kapitalbank.android`)
- Ipak Yo'li (`com.ipakyulibank.mobile`)
- Soliq (`uz.soliq.mobile`)
- OneID (`uz.egov.oneId`)
- Google Play Services (`com.google.android.gms`)

### D. Termux uchun 1-bosqichli Qulay Buyruqlar O'rnatildi
Telefonda Termux ilovasiga Magisk ma'lumotlar bazasida **doimiy root ruxsati** (Policy 2: ALLOW) berildi.
Foydalanuvchi ko'chada kompyutersiz yurganda Termux'ni ochib shunchaki bitta so'z yozsa yetarli:
- Yashirish uchun:
  ```bash
  hide-magisk
  ```
- Qayta ochish uchun:
  ```bash
  unhide-magisk
  ```

---

## 4. Kompyuter Orqali Boshqarish (ADB Buyruqlari)

### Magisk'ni yashirish:
```bash
adb shell "su -c 'pm hide com.topjohnwu.magisk'"
```

### Magisk'ni qayta ko'rsatish:
```bash
adb shell "su -c 'pm unhide com.topjohnwu.magisk'"
```

---

## 5. Bank Ilovalari Ishga Tushishi Uchun Nima Qilish Kerak?

1. Magisk hozir **yashirilgan holatda** turibdi.
2. Barcha bank ilovalarining eski kesh fayllari tozalangan.
3. Endi telefon ekranini yoqing va ilovalarni (Click, Uzum Bank va h.k.) ochib ko'ring!
4. **Eslatma:** Agar biror bank ilovasi avvalgi ochilishida rootni xotirasiga yozib olib, hali ham ogohlantirish bersa, uning "Ilova ma'lumotlari" (App info) bo'limidan faqat uning ma'lumotlarini tozalash (`pm clear <paket>`) yoki qayta o'rnatish kifoya qiladi.

---

## 6. Favqulodda Holatlar Uchun Eslatma

* **Magisk ilovasini hech qachon v27+ yoki v30+ ga yangilamang!** (CruelKernel 2SI tuzilmasi buzilib, bootloop bo'ladi).
* Har qanday bootloader yoki tizim tiklash holatlari uchun kompyuterda `Downloads\twrp-3.7.0_9-1-d2x.img.tar` fayli tayyor holatda turibdi.
