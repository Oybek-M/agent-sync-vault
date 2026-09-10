---
name: telegram-desktop-project-repo-setup
description: "Git remote configuration, branch structure and flow for local tdesktop project"
metadata: 
  node_type: memory
  type: project
  originSessionId: ac5c4a52-ab2f-49b0-9613-a2bbd2179d6d
---

Local tdesktop folder: `C:\Users\Oybek\Documents\Projects programming\Telegram\Telegram\tdesktop`

**Correct GitHub repos:**
- User's own repo: `https://github.com/Oybek-M/tdesktop.git` (origin)
- Friend Saidjon's repo: `https://github.com/CppRwbDev/tdesktop.git` (remote: saidjon)
- Official upstream: `https://github.com/telegramdesktop/tdesktop.git` (remote: upstream)

**Note:** `uzbekuzbekov12213-web` account is SUSPENDED — do not use. Replaced with `Oybek-M`.

**Why:** Account suspension means no access. Need Oybek-M account which is active.

**How to apply:** Always use `Oybek-M/tdesktop.git` as origin. Fetch upstream via `git fetch upstream`.

---

## Branch Flow (MUHIM)

```
dev → SafeWall → Customizations ↔ Oybek
```

| Branch | Maqsad | Qoidasi |
|---|---|---|
| `dev` | Official telegram/tdesktop tracking | Hech qachon push qilmaymiz. Faqat upstream'dan merge. |
| `SafeWall` | dev → Customizations ko'prigi | Faqat dev'dan update oladi. Bizning custom kod bu yerga kirmasin. |
| `Customizations` | Asosiy custom branch | SafeWall'dan update va custom feature'lar. |
| `Oybek` | Ishchi branch | Customizations'dan olinadi, o'zgarishlar qaytarilishi mumkin. |

**Qoidalar:**
- `dev` ga hech qachon push yo'q
- `SafeWall` ga bizning custom o'zgarishlar kirmasin (faqat upstream updates)
- `Customizations ↔ Oybek` ikki tomonlama sinxron
- Push qilish oldidan **har safar aniq user ruxsati** kerak
- **QAT'IY: `upstream` remote'ga (`telegramdesktop/tdesktop`) HECH QACHON push qilinmaydi — faqat `git fetch upstream` orqali pull/o'qish mumkin.** Har safar push qilishdan oldin `git remote -v` bilan `origin` ekanini tasdiqlash kerak (2026-07-10 da user buni alohida eslatib, tekshirtirdi — natija: barcha pushlar to'g'ri `origin`ga ketgan edi).

---

## Joriy sinxronizatsiya holati (2026-07-10, sessiya oxiri)

| Branch | Local | Remote | Holat |
|---|---|---|---|
| `Oybek` | `93b6e390c6` | `93b6e390c6` | ✅ SINXRON — 3 ta yangi commit push qilindi (device spoof feature, mojibake fix, CustomMod v2.0 reja) |

Bu sessiyada faqat `Oybek` branch bilan ishlandi (Customizations/SafeWall/dev bilan ish qilinmadi).
