# 🔄 Agent-Sync Vault

Antigravity (Google Gemini) va Claude Desktop/Code agentlarining chat xotirasini, transkriptlarini va sessiyalarini kompyuterlar (Laptop <-> PC) o'rtasida xavfsiz sinxronlashtiruvchi shaxsiy repozitoriy.

Endi **PowerShell** va **CMD (Command Prompt)** terminallarida birdek ishlaydi!

---

## 🔒 Xavfsizlik qoidalari

* **Mutlaqo saqlanmaydi:** `.credentials.json`, `.claude.json` (machine-id), OAuth tokenlar, login parollari.
* **Og'ir fayllar chetlatilgan:** Python virtual muhitlari (`agent-sdk-venv`), `node_modules/`, vaqtinchalik bazalar (`scratch/*.sqlite`), `.dll`, `.exe`, loglar.
* **Faqat haqiqiy kontekst saqlanadi:** `brain/` transkriptlari, `conversations/*.db` (suhbatlar indeksi), `projects/*.jsonl` (Claude loyiha chatlari), `sessions/`, `skills/`.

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
