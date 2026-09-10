# SmartCity Project Memory Index

- [Project Overview](project_overview.md) — IoT monitoring platform for Andijon viloyati
- [Tech Stack](tech_stack.md) — React+Vite+TS, ASP.NET 8 Minimal API, PostgreSQL, Redis, ESP32
- [Output Language](feedback_language.md) — All assistant responses in Uzbek Latin script
- [Architecture](architecture.md) — Backend/frontend patterns, RBAC roles, key types
- [User Preferences](user_prefs.md) — collaboration style, autonomy, response length
- [Confirm before acting](feedback_confirm_before_acting.md) — questions ("qila olasanmi?") aren't commands; wait for explicit "bajar"/"qilib ber", especially for system actions (shutdown/restart/sleep)
- [Org-scoping decisions](org_scoping_2026_07_03.md) — District branch model, Employee data reset, scope of rollout
- [Kill Switch full-termination](kill_switch_2026_07_10.md) — DB wipe design reversal, Telegram-only control, NOT yet deployed
- [Firmware zero-touch rewrite](firmware_zero_touch_2026_08_03.md) — ESP32 v3.0: WiFiManager+auto-register, NOT hardware-tested yet, full spec in DOCs
- [Mening hududim MapLibre migration](mening_hududim_maplibre_2026_08_03.md) — Leaflet→MapLibre done, maplibre-gl+Vite worker bug fix, UI/UX polish still pending (top priority next session)
- [ATTENX maktablar integratsiyasi](attenx_maktablar_2026_08_03.md) — planning-only (weekly limit), API key + confirmed endpoints in DOCs spec, NOT Bilim markazi — new module recommended

---

## Production Server
- **IP:** `5.133.122.216` | port `4001` | path `/root/SmartCity/SmartCity.Backend/`
- **Github:** `Oybek-M/SmartCity.Backend.git` — branch `Oybek` (master ga merge qilinmagan)
- **Deploy:** `npm run build` → `.\scripts\push-image.ps1` → server: `docker compose pull backend && docker compose up -d --force-recreate backend`

## Wialon EID (har ~20 soatda yangilash)
1. https://2.wialon.uz → login: `Ibragimova_Shahnoza` / `Biotex2025#`
2. F12 → Console: `wialon.core.Session.getInstance().getId()`
3. Dashboard → `/settings/wialon` → "Manual EID" → paste → Save

## Telegram Bot
- Token: `8966484473:AAEIh8Od0JAQJMO3BYqYJOp7M9HKRBPJcV8` | AdminChatId: `1474449522` | `@doimiy_murojaat_bot`

## Frontend build
- `vite.config.ts` → `outDir: ../backend/SmartCity.Api/wwwroot/` | `noUnusedLocals: false`
- `wwwroot/` git ga commit qilinadi (deploy uchun kerak)

---

## Yakunlangan ishlar

| FAZA | Tarkib | Sana |
|------|--------|------|
| FAZA 0 | i18n (4 locale) + Transliteratsiya TS+C# engine | 2026-06-22 |
| FAZA 1 | Excel Import — IImportModule, drag-drop UI, GPS parser | 2026-06-22 |
| FAZA 2 | Obodonlashtirish entitilar + 107 qabriston seed + 4-tab sahifa | 2026-06-23 |
| FAZA 3 | Kill Switch (ES256) + DB Backup + Brute-force + Audit Log | 2026-06-23 |
| FAZA 4 | Org-based+role-based data scoping (Employees/MedCheckup/Obodonlashtirish) + Organization.District filial modeli | 2026-07-03 |
| FAZA 5 | Obodonlashtirish 4 sub-modul OrgId scoping + data reset + Excel import orgId; Murojaat org-scoping + bot tashkilot tanlash; Mening hududim OSM GeoJSON bordered xarita | 2026-07-04 |
| FAZA 6 | Obodonlashtirish import/export to'liq QA + Loyiha Deadline UTC bug fix; Kill Switch full-termination (DB wipe+host watchdog) implement+test qilindi — **deploy hali qilinmagan**, tafsilot [[kill_switch_2026_07_10]] | 2026-07-10 |

To'liq eski reja: `DOCs/REJA_2026-06-22_Excel_Obodonlashtirish_Xavfsizlik.md`
Org-scoping arxitekturasi: `DOCs/ARXITEKTURA_Org_Scoping.md`

---

## Keyingi bosqichlar (2026-06-27)

To'liq reja: `DOCs/REJA_2026-06-27_Implementation_Plan.md`

**BOSQICH 1** — mavjud modullarni yaxshilash:
1. ✅ Murojaat: MFY+tashkilot tanlash, deadline, TG peer-to-peer, Excel export + org-scoping + bot tashkilot tanlash (2026-07-04)
2. ✅ Mening hududim: bordered tuman xaritasi — OSM GeoJSON bilan (2026-07-04, MFY-darajasidagi polygon hali yo'q — GIS manba yo'q)
3. ESP32 navigatsiyadan olib tashlash → Ogohlantirishlar ga ko'chirish
4. Issiqlik/suv nazorat UI to'g'irlash
5. Kamera: Xavfsizlik patruli + Janjal ogohlantirishlar birlashtirish

**BOSQICH 2** — auth + Wialon:
6. ✅ Role-based + Model-based auth (`UserModule`, `UserOrganization`, `UserDistrict`) + backend org-scoping (2026-07-03, `DOCs/ARXITEKTURA_Org_Scoping.md`)
7. Wialon Token API (EID avto) + smooth movement + track history polyline
8. Toza Hudud: mashina grafigi + kamera/gaz datchigi integratsiya

**BOSQICH 3** — yangi modullar (data/API kelgach):
- Maktablar davomat, Sog'liq, Bozorlar, Farovon hayot, Yoshlar, Giyovvandlik, Tez yordam, Jamoat transporti GPS, Iqtisodiy tahlil, AI to'liq

---

## Credentials kutilmoqda
- **Wialon official API token** — admin bilan kelishilmoqda (EID muammosi hal bo'ladi)
- **LLM API** (korporativ server) → AI assistent to'liq versiyasi
- **Kamera nazorat access** (Abduqodir bilan)

---

## Muhim qoidalar
- ❌ commit ga `Co-Author` qo'SHILMAYDI — hech qachon
- ❌ Lokal `docker-compose.yml` ni server ga push qilmang
- ❌ `~/.git-credentials` (server) ga tegmang — Abduqodir tokeni
- ✅ Yangi paket qo'shilsa: `docker compose build --no-cache backend`
- ✅ Dark mode mavjud: `store/theme.ts` (light/dark/night)
