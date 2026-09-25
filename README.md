# 🔄 Agent-Sync Vault

Antigravity (Google Gemini) va Claude Desktop/Code agentlarining chat xotirasini, transkriptlarini va sessiyalarini kompyuterlar (Laptop <-> PC) o'rtasida xavfsiz sinxronlashtiruvchi shaxsiy repozitoriy.

Endi **PowerShell** va **CMD (Command Prompt)** terminallarida birdek ishlaydi!

---

## 🔒 Xavfsizlik qoidalari

* **Mutlaqo saqlanmaydi:** `.credentials.json`, `.claude.json` (machine-id), OAuth tokenlar, login parollari.
* **Claude Desktop sessiya indeksi sinxronlanmaydi** (`%APPDATA%\Claude\claude-code-sessions`). U mashinaga bog'langan: har bir yozuvda o'sha kompyuterning yo'llari va sessiya holati bor. Ikkala kompyuterda bir chat uchun fayl nomi bir xil, mazmuni har xil bo'lgani uchun git konflikt beradi va `<<<<<<< HEAD` belgilarini faylga yozib yuboradi — natijada chat ochilmay qoladi va boshqa kompyuterdan ulangandek ko'rinadi. **Chatlarning mazmuni** esa `projects/*.jsonl` orqali sinxronlanaveradi.
* **Og'ir fayllar chetlatilgan:** Python virtual muhitlari (`agent-sdk-venv`), `node_modules/`, vaqtinchalik bazalar (`scratch/*.sqlite`), `.dll`, `.exe`, loglar.
* **Faqat haqiqiy kontekst saqlanadi:** `brain/` transkriptlari, `conversations/*.db` (suhbatlar indeksi), `projects/*.jsonl` (Claude loyiha chatlari), `sessions/`, `skills/`.
* **Ichki git repolari chetlatilgan:** Antigravity ba'zi `brain/` papkalarini o'zining git repo'si qilib saqlaydi. Agar ular `.git` bilan birga ko'chirilsa, git ularni *gitlink* deb yozadi va **mazmuni sinxronlanmay qoladi** — GitHub'ga faqat SHA ko'rsatkichi boradi, fayllar emas. Shuning uchun `.git` papkalari ko'chirilmaydi. (Jonli Antigravity papkangizdagi `.git` ga tegilmaydi.)

---

## 🚀 Ishlatish bo'yicha qo'llanma (CMD va PowerShell)

Istalgan terminalda (CMD yoki PowerShell):

### 1. Laptop'dan chiqishdan oldin:
```cmd
agent-sync push "Oxirgi o'zgarishlar va chatlar"
```
*(Yoki qisqacha: `agent-sync save`)*

### 2. PC (stol kompyuteri)ga o'tirganda:
```cmd
agent-sync pull
```
*(Yoki qisqacha: `agent-sync load`)*

> Skript avtomatik ravishda barcha suhbatlar va xotiralarni `.gemini` va `.claude` papkalariga joy-joyiga qo'yadi. Qo'lda hech narsa ko'chirish shart emas!

### 3. Holatni tekshirish:
```cmd
agent-sync status
```

---

## ⚠️ Natijani albatta o'qing

`push` tugagach ekranda quyidagilardan biri chiqadi:

| Xabar | Ma'nosi |
|---|---|
| `[MUVAFFAQIYATLI] Ma'lumotlar GitHub'ga yuklandi!` | Haqiqatan yuklandi |
| `[XATO] GitHub'ga push BAJARILMADI (chiqish kodi: N)` | Commit **mahalliy** saqlandi, GitHub'da YO'Q |
| `[TO'XTATILDI] Push bajarilmadi` | Repozitoriy holati muammoli — pastdagi bo'limga qarang |

> Ilgari skript push yiqilsa ham `[MUVAFFAQIYATLI]` deb yozardi (sabab: `git` — tashqi dastur, u yiqilganda PowerShell'ning `try/catch` i ishlamaydi). Shu sababli ba'zi sinxronizatsiyalar GitHub'ga yetib bormagan. Endi chiqish kodi tekshiriladi.

---

## 🔧 Muammolar va yechimlar

### `[XATO] HEAD hech qaysi branchga ulanmagan (detached HEAD)`
```cmd
git checkout main
```

### `[XATO] Repozitoriyada yarim qolgan rebase bor`
To'xtab qolgan rebase repo'ni detached holatda qoldiradi. Yakunlash:
```cmd
git rebase --continue
```
yoki bekor qilish:
```cmd
git rebase --abort
```

### `error: cannot pull with rebase: You have unstaged changes`
Repozitoriyda commit qilinmagan o'zgarish bor. Nima ekanini ko'ring:
```cmd
git status
```

### Antigravity yoki Claude ochiq bo'lsa
`pull` ogohlantiradi va tasdiq so'raydi — dasturlarni yopish ma'qul, aks holda fayllar yarim holatda yangilanishi mumkin. Baribir davom ettirish kerak bo'lsa:
```cmd
agent-sync pull -Force
```

---

## 💻 Yangi kompyuterda (PC) 1 martalik sozlash:

1. Repozitoriyni klon qiling:
   ```powershell
   git clone https://github.com/Oybek-M/agent-sync-vault.git C:\Users\Oybek\agent-sync-vault
   ```
2. O'rnatish skriptini ishga tushiring:
   ```powershell
   powershell -ExecutionPolicy Bypass -File C:\Users\Oybek\agent-sync-vault\install.ps1
   ```
   *(Bu skript `agent-sync` ni ham PowerShell profiliga, ham tizim PATH o'zgaruvchisiga (CMD uchun) ulab beradi).*
3. Terminalni (CMD yoki PowerShell) yangitdan oching va sinxronizatsiyani boshlang:
   ```cmd
   agent-sync pull
   ```

---

## 📁 Repozitoriy yo'li haqida

Yuqorida `C:\Users\Oybek\agent-sync-vault` ishlatilgan, lekin **yo'l ixtiyoriy** — skriptlar o'z joylashuvini `$PSScriptRoot` orqali aniqlaydi. Masalan PC'da `D:\...\Projects programming\agent-sync-vault` bo'lishi mumkin. `install.ps1` qaysi papkadan ishga tushirilsa, o'shani ro'yxatdan o'tkazadi.
