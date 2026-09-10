# 🔄 Agent-Sync Vault

Antigravity (Google Gemini) va Claude Desktop/Code agentlarining chat xotirasini, transkriptlarini va sessiyalarini kompyuterlar (Laptop <-> PC) o'rtasida xavfsiz sinxronlashtiruvchi shaxsiy repozitoriy.

---

## 🔒 Xavfsizlik qoidalari

* **Mutlaqo saqlanmaydi:** `.credentials.json`, `.claude.json` (machine-id), OAuth tokenlar, login parollari.
* **Og'ir fayllar chetlatilgan:** Python virtual muhitlari (`agent-sdk-venv`), `node_modules/`, vaqtinchalik bazalar (`scratch/*.sqlite`), `.dll`, `.exe`, loglar.
* **Faqat haqiqiy kontekst saqlanadi:** `brain/` transkriptlari, `conversations/*.db` (suhbatlar indeksi), `projects/*.jsonl` (Claude loyiha chatlari), `sessions/`, `skills/`.

---

## 🚀 Ishlatish bo'yicha qo'llanma

### 1. Laptop'dan chiqishdan oldin:
Terminalda shunchaki yozing:
```powershell
agent-sync push "Oxirgi o'zgarishlar va chatlar"
```
*(Yoki qisqacha: `agent-sync save`)*

### 2. PC (stol kompyuteri)ga o'tirganda:
Terminalda shunchaki yozing:
```powershell
agent-sync pull
```
*(Yoki qisqacha: `agent-sync load`)*

> Skript avtomatik ravishda barcha suhbatlar va xotiralarni `.gemini` va `.claude` papkalariga joy-joyiga qo'yadi. Qo'lda hech narsa ko'chirish shart emas!

### 3. Holatni tekshirish:
```powershell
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
3. Terminalni qayta oching va sinxronizatsiyani boshlang:
   ```powershell
   agent-sync pull
   ```
