# Samsung Galaxy Note 10+ 5G (SM-N976B) — Optimizatsiya va Rollback Hujjati (DOC)

Ushbu hujjat Note 10+ tizimida amalga oshirilgan barcha o'zgarishlar, ularning texnik asosi va agar kelajakda kerak bo'lsa, **1 soniyada ortga qaytarish (Rollback)** buyruqlarini o'z ichiga oladi.

---

## 💾 Xotira Ta'siri: RAM vs ROM
- **Qayerdan joy oladi?** 
  Kompilyatsiya qilingan ARM64 `.odex` va `.vdex` binar fayllari **ROM (Doimiy xotira)** dagi `/data/dalvik-cache/arm64` katalogida saqlanadi. U har bir ilova uchun 10–30 MB joy oladi (Note 10+ da 163 GB bo'sh joy borligi uchun bu zarracha sezilmaydi).
- **RAM (Operativ xotira) esa aksincha — TEJALADI!**
  Oldindan kompilyatsiya qilingan mashina kodi to'g'ridan-to'g'ri mmap orqali xotiraga yuklanadi. Protsessor JIT kompilyatsiyasi uchun ortiqcha RAM va CPU quvvati sarflamaydi.

---

## 🎨 0. Animatsiyalar Tezligi (0.4x Custom Scale)

### Amalga oshirilgan o'zgarishlar:
Standart Developer options'da faqat `0.5x` va `1.0x` bor. ADB orqali silliqlik va tezlik balansi eng yaxshi bo'lgan maxsus qiymat o'rnatildi:
- `window_animation_scale`: `0.4`
- `transition_animation_scale`: `0.4`
- `animator_duration_scale`: `0.4`

### 🔄 Rollback (0.5x yoki 1.0x ga qaytarish buyrug'i):
```bash
# 0.5x ga qaytarish:
adb shell "settings put global window_animation_scale 0.5; settings put global transition_animation_scale 0.5; settings put global animator_duration_scale 0.5"

# 1.0x standart zavod holiga qaytarish:
adb shell "settings put global window_animation_scale 1.0; settings put global transition_animation_scale 1.0; settings put global animator_duration_scale 1.0"
```

---

## 📋 1. Kernel va VM Xotira Sozlamalari (ZRAM & Swappiness)

### Amalga oshirilgan o'zgarishlar:
- **`vm.swappiness`:** `160` dan `60` ga tushirildi.
  - *Nega?* 12 GB jismoniy RAM turganida Exynos protsessorining xotirani doimiy LZ4 siqish/ochish hisob-kitobini to'xtatadi. Qizish va mikro-frizlarni yo'qotadi.
- **`vm.vfs_cache_pressure`:** `100` dan `80` ga tushirildi.
  - *Nega?* Fayllar tizimi va kataloglar keshini jismoniy RAM'da uzoqroq saqlaydi, fayl boshqaruvi tezlashadi.
- **`vm.dirty_ratio` (20) & `vm.dirty_background_ratio` (5):** Xotiradagi ma'lumotlarni xotira blokiga yozish oqimini silliqlaydi.
- **Doimiylik (Persist):** Qayta yoqilganda o'chib ketmasligi uchun Magisk yuklagichiga joylandi:
  `file:///data/adb/service.d/01-perf-tune.sh`

### 🔄 Rollback (Asl holiga qaytarish buyrug'i):
```bash
adb shell "su -c '
sysctl -w vm.swappiness=160
sysctl -w vm.vfs_cache_pressure=100
sysctl -w vm.dirty_ratio=20
sysctl -w vm.dirty_background_ratio=10
rm -f /data/adb/service.d/01-perf-tune.sh
'"
```

---

## 🛑 2. Ijtimoiy Tarmoqlar va Og'ir Ilovalar Foni (AppOps Standby)

### Amalga oshirilgan o'zgarishlar:
Quyidagi ilovalar o'chirilmagan, ular ekranda ochilganda 100% to'liq quvvatda ishlaydi. Faqat siz ilovadan chiqqaningizda ularning fonda yashirincha CPU va RAM yeyishi to'xtatildi (`RUN_IN_BACKGROUND ignore`):
- `com.facebook.katana` (Facebook)
- `com.instagram.android` (Instagram)
- `com.instagram.barcelona` (Threads)
- `com.google.android.googlequicksearchbox` (Google App / Assistant)

### 🔄 Rollback (Asl holiga qaytarish buyrug'i):
```bash
adb shell "su -c '
cmd appops set com.facebook.katana RUN_IN_BACKGROUND allow
cmd appops set com.facebook.katana RUN_ANY_IN_BACKGROUND allow
cmd appops set com.instagram.android RUN_IN_BACKGROUND allow
cmd appops set com.instagram.android RUN_ANY_IN_BACKGROUND allow
cmd appops set com.instagram.barcelona RUN_IN_BACKGROUND allow
cmd appops set com.instagram.barcelona RUN_ANY_IN_BACKGROUND allow
cmd appops set com.google.android.googlequicksearchbox RUN_IN_BACKGROUND allow
cmd appops set com.google.android.googlequicksearchbox RUN_ANY_IN_BACKGROUND allow
'"
```

---

## 🔒 3. Google Play Services (GMS) Telemetriyasi

### Amalga oshirilgan o'zgarishlar:
Google Play Store, Google Maps, Bank ilovalari, Play Integrity va Push bildirishnomalarga **mutlaqo tegilmadi**. Faqat orqa fonda tinimsiz analitika va telemetriya hisobotlarini jo'natuvchi parazit xizmatlar to'xtatildi:
- `com.google.android.gms.measurement.AppMeasurementService` (DISABLED)
- `com.google.android.gms.measurement.service.MeasurementBrokerService` (DISABLED)
- `com.google.android.gms.analytics.AnalyticsService` (DISABLED)

### 🔄 Rollback (Asl holiga qaytarish buyrug'i):
```bash
adb shell "su -c '
pm enable com.google.android.gms/com.google.android.gms.measurement.AppMeasurementService
pm enable com.google.android.gms/com.google.android.gms.measurement.service.MeasurementBrokerService
pm enable com.google.android.gms/com.google.android.gms.analytics.AnalyticsService
'"
```

---

## 🧊 4. Samsung Bloatware (Xavfsiz Muzlatilgan Tizim Paketlari)

### Amalga oshirilgan o'zgarishlar:
Hech qanday fayl o'chirilmadi, faqat fonda CPU va mikrofonni uyg'otib turuvchi xizmatlar `disabled-user` holatiga o'tkazildi:
- `com.samsung.android.bixby.wakeup` (Bixby ovozli uyg'onish)
- `com.samsung.android.bixby.agent` (Bixby asosiy agenti)
- `com.samsung.android.bixby.service` (Bixby foni)
- `com.samsung.android.app.spage` (Bixby Home / Samsung Free yon ekrani)
- `com.samsung.android.kidsinstaller` (Samsung Bolalar rejimi o'rnatuvchisi)
- `com.samsung.android.aremoji` (AR Emoji foni)

### 🔄 Rollback (Asl holiga qaytarish buyrug'i):
```bash
adb shell "su -c '
pm enable com.samsung.android.bixby.wakeup
pm enable com.samsung.android.bixby.agent
pm enable com.samsung.android.bixby.service
pm enable com.samsung.android.app.spage
pm enable com.samsung.android.kidsinstaller
pm enable com.samsung.android.aremoji
'"
```

---

## ⚡ 5. ART Dexopt (AOT Mashina Kodiga Kompilyatsiya Qilingan Ilovalar)

### Muvaffaqiyatli kompilyatsiya qilingan ilovalar:
1. **Tizim:**
   - `com.android.systemui` (Bildirishnomalar va qulf ekrani)
   - `com.sec.android.app.launcher` (One UI Home)
   - `com.sec.android.app.camera` (Kamera)
2. **Messendjerlar:**
   - `org.telegram.messenger` (Rasmiy Telegram)
   - `org.aka.messenger` (Aka Messenger)
   - `org.telegram.plus` (Plus Messenger)
   - `uz.codingtech.messengerapp` (CodingTech Messenger)
3. **Bank va to'lov ilovalari:**
   - `com.hamkorbank.mobile` (Hamkorbank)
   - `air.com.ssdsoftwaresolutions.clickuz` (Click Super App)
   - `uz.uzum.app` (Uzum App)
   - `uz.kapitalbank.android` (Kapitalbank)
4. **Multimedia:**
   - `ru.yandex.music` (Yandex Music)

### 🔄 Rollback (Asl JIT rejimiga qaytarish buyrug'i):
```bash
adb shell "su -c 'cmd package compile --reset <package_name>'"
```

---

## 👆 6. Biometrika va Barmoq Izi Skaneri Optimizatsiyasi

### Amalga oshirilgan o'zgarishlar:
1. **AOT Mashina Kodi:** `com.samsung.android.biometrics.app.setting` to'liq `speed` rejimida ARM64 ga kompilyatsiya qilindi. Skaner tekshiruvi kodi JIT kechikishisiz ishlaydi.
2. **Doze Whitelist (Doimiy tayyorlik):** Biometrik xizmat Android energiya tejash (DeviceIdle) uyqusidan chiqarildi. Ekran o'chiq turganda ham skaner drayveri darhol javob beradi (150-250ms uyg'onish kechikishi yo'qoladi).

### Qo'shimcha tavsiya etiladigan parametrlar:
- **Ripple (To'lqin) effektini o'chirish:** Barmoq tekkan paytdagi suv to'lqini animatsiyasini olib tashlab, ekranni 250ms tezroq ochish:
  `adb shell "settings put secure fingerprint_effect 0"`
- **Double-Enrollment (Apparat hiylasi):** Bosh barmoqni ikki xil burchakda 2 ta barmoq izi sifatida kiritish.

### 🔄 Rollback:
```bash
adb shell "su -c '
dumpsys deviceidle whitelist -com.samsung.android.biometrics.app.setting
settings put secure fingerprint_effect -1
cmd package compile --reset com.samsung.android.biometrics.app.setting
'"
```

