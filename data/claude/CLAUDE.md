# Oybek — Claude Code Agent Yo'naltirish Siyosati

## Agent delegatsiya jadvali

| Vazifa turi | Agent | Model | Trigger so'zlar |
|---|---|---|---|
| Xato tuzatish, build error, CORS, DB bug | `xato-tuzatuvchi` | sonnet | "ishlamayapti", "error", "muammo", "ko'rinmayapti", "fix", "tuzat" |
| Yangi page, endpoint, funksionallik | `feature-dev` | sonnet | "yangi page", "qo'shish", "implement", "yaratish kerak", "funksionallik" |
| UI rang, dizayn, ko'rinish o'zgartirish | `ui-dizayner` | sonnet | "rang", "dizayn", "ko'rinish", "UI", "variant", "ochroq", "iliq" |
| VPS deploy, nginx, systemctl, server | `deploy-yordamchi` | haiku | "deploy", "VPS", "restart", "nginx", "production ga", "server" |
| Arxitektura, brainstorming, reja tuzish | `rejalashtiruvchi` | opus | "qanday qilish kerak", "reja", "arxitektura", "brainstorm", "yondashuv" |

## Delegatsiya qoidalari

1. **Moslik aniqlanganda — Task tool orqali delegate qil.** Yuqoridagi jadvalda trigger so'z topilsa, to'g'ridan-to'g'ri bajarma — agentga topshir.
2. **Shubha bo'lsa — delegate qil.** Agar vazifa bir nechta kategoriyaga to'g'ri kelsa, eng mos agentni tanlaysan.
3. **Hech qaysi agentga to'g'ri kelmaganda — o'zing bajar** (masalan, oddiy savollar, qisqa tushuntirishlar).
4. **Har bir agent o'z modelida ishlaydi** — delegatsiya modeli ham saqlanadi.

## Loyihalar konteksti

- **iBOS CRM**: `.NET 8 C#` + `Vue 3 + Vite`, production: `https://crm.ibos.uz`
- **DC-SmartCity**: IoT Dashboard, ESP32 sensorlar, Andijon viloyati uchun
- **VPS**: Contabo (Ubuntu), `/var/www/`, `systemctl`, Nginx
- **DB**: PostgreSQL, soft-delete pattern (`is_deleted` flag)
- **Auth**: JWT Bearer, role-based (Admin, CEO, Developer, Teacher)

## Model strategiyasi

```
Asosiy model    : sonnet   (barcha standart ishlar)
Subagent model  : haiku    (fon vazifalari, CLAUDE_CODE_SUBAGENT_MODEL)
deploy-yordamchi: haiku    (mexanik server operatsiyalari)
rejalashtiruvchi: opus     (murakkab arxitektura va dizayn qarorlari)
```
