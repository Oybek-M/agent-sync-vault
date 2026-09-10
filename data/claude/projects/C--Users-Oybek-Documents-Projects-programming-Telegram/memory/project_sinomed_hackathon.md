---
name: project-sinomed-hackathon
description: "SinoMed — National AI Hackathon 2026 (Andijon) loyihasi, Fedora jamoasi."
metadata: 
  node_type: memory
  type: project
  last_updated: 2026-06-05
  originSessionId: e3e33ff5-9429-4aba-8b92-61cf911b60d0
---

# SinoMed — National AI Hackathon 2026

## Joylashuv
- **Papka**: `C:\Users\Oybek\Documents\Projects programming\Hakathon\NationalAi\SinoMed`
- **Branch**: `Oybek` — commit+push ruxsati berilgan
- **Python**: `C:\Python313\python.exe` (DOIM — `python.exe` = 3.14, paketlar yo'q)
- **Server**: `C:\Python313\python.exe manage.py runserver 8002`
- **Superuser**: `oybek` / `123456`
- **Co-Authored-By QABUL EMAS** — commit larida Claude/AI belgisi yo'q

## Texnologiya
- Django 6.0.6, Python 3.13, PostgreSQL 17.2
- Vanilla JS AJAX, CSS variables dark blue theme
- Pillow — prostate detection box drawing
- requests — AI servisga multipart/form-data POST

## Django Apps

### `accounts`
```python
User(AbstractUser):
  role = student | doctor | org_admin
  organization = FK(Organization, null=True)
  approval_status = pending | approved | rejected
  rejection_reason = TextField
  phone, balance, avatar, created_at
  # Properties: is_doctor, is_student, is_org_admin, is_university(legacy), is_pending, org_name
```
**Registration**: 3-step, no auto-login → `is_active=False, pending`
**SuperAdmin CRUD**: `/auth/users/` list, create, edit, delete
**Org Admin**: approve/reject faqat o'z org members

### `organizations`
```python
Organization: name, org_type(university|hospital), code, is_active
# Fixtures: ADTI, TTA, SamDTU (university) + AVKTM, RIJM, TOSH-1 (hospital)
```

### `analysis`
```python
Analysis: user, model_type(bone_age|prostate|pneumonia), image, status
AnalysisResult: analysis(1:1), diagnosis, diagnosis_type(normal|warning|danger),
                confidence, note, gradcam_image, raw_output(JSON),
                doctor_confirmed(bool null), doctor_note, doctor_report,
                reviewed_by(FK), reviewed_at
```

**views.py arxitektura:**
- `_call_ai(model_type, image_path, extra_data)` — requests multipart POST
- `_parse_ai_response(model_type, ai_resp)` — har model uchun parser
- `_save_heatmap(result, b64)` — base64 → media/gradcam/
- `_draw_prostate_detections(result, detections)` — Pillow box chizadi
- `_result_to_dict(result)` — JSON (+ jami_oylik bone_age uchun)

### `audit`
```python
AuditLog: user, action(login|logout|register|upload|doctor_confirm|doctor_report),
          analysis(FK null), ip_address, data(JSON), timestamp
AnalysisLog: analysis(1:1), ai_diagnosis, ai_confidence, ai_raw_output,
             error_type, doctor_verdict, flagged_for_training, institution
```

### `billing`
```python
Plan, Subscription, Payment
# dashboard view: personal stats + leaderboard
```

## AI Integratsiya

```python
# config/settings.py
AI_SERVER_IP = os.getenv('AI_SERVER_IP', '10.49.158.145')
AI_ENDPOINTS = {
    'pneumonia': f'http://{AI_SERVER_IP}:8001/api/',
    'bone_age':  f'http://{AI_SERVER_IP}:8002/api/predict-bone-age',
    'prostate':  f'http://{AI_SERVER_IP}:8003/predict',
}
PROSTATE_API_KEY = os.getenv('PROSTATE_API_KEY', '')
AI_SERVICE_TIMEOUT = 30
```

**IP o'zgarganda** — faqat `.env` da `AI_SERVER_IP=yangi.ip`

| Model | Port | Param | Javob |
|-------|------|-------|-------|
| pneumonia | 8001 | `image` | `{status, probability, heatmap_image(base64)}` |
| bone_age | 8002 | `image`+`is_female` | `{formatlangan_yosh, jami_oylik, jinsi, yosh_yil}` |
| prostate | 8003 | **`file`**+`X-API-Key` | `{disease_probability_percent, conclusion, detections[]}` |

**Bone age UI**: tug'ilgan oy/yil kiritilsa → AI oylar vs haqiqiy → farq kartasi
**Prostate**: Pillow bilan box chizadi, `gradcam_image` ga saqlaydi

## Database
```
PostgreSQL 17.2, sinomed_db, localhost:5432
postgres / 1234 (lokal)
.env: DB_PASSWORD, DB_NAME, DB_USER, DB_HOST, DB_PORT
SQLite + db_backup.json → .gitignore da
```

## .env (repo root, gitda yo'q)
```env
AI_SERVER_IP=10.49.158.145
DB_NAME=sinomed_db
DB_USER=postgres
DB_PASSWORD=1234
DB_HOST=localhost
DB_PORT=5432
DEBUG=True
SECRET_KEY=django-insecure-sinomed-hackathon-2026-fedora-team
```

## Logo
- `static/img/logo-lungs.png` — faqat o'pka PNG, **navbar + auth** da ishlatiladi (yonida "SinoMed" text bor)
- `static/img/logo.png` — ichida "SinoMed" text bor, mustaqil foydalanish uchun zaxira
- `static/img/logo-lungs.svg` — SVG fallback
- `.logo-mark` konteynerida oq background yo'q (yangi logo o'z foniga ega)
- `v1.0` badge → footer da

## UI xususiyatlari
- **Lightbox** (result.html + upload.html): rasm klik → modal, zoom, drag, pinch, Esc
  - ⚠️ Lightbox `<div id="lightbox">` `{% block content %}` ichida bo'lishi shart (blokdan tashqari HTML Django da render bo'lmaydi)
- **Ikonlar**: emoji yo'q — barcha UI **Font Awesome 6.4** (`fas fa-*`) ishlatadi
  - `fa-graduation-cap` talaba | `fa-stethoscope` shifokor | `fa-university` muassasa | `fa-hospital` kasalxona
  - `fa-check`/`fa-times`/`fa-xmark` | `fa-triangle-exclamation` | `fa-clock` | `fa-lock` | `fa-box-archive`
  - `fa-bullseye`/`fa-circle-check`/`fa-circle-xmark` bone age JS | `fa-mars`/`fa-venus` jins radio
- **Scan sahifasi**: bone_age → tug'ilgan sana + jins fieldlari chiqadi
- **badge-org_admin**: binafsha rang

## URL Map (to'liq)
```
/                          → index
/scan/                     → upload_analyze
/analyze/<pk>/result/      → result_detail (lightbox bor)
/api/analyze/              → api_analyze (AJAX)
/pricing/                  → pricing

/auth/login/               → login
/auth/register/            → 3-step register
/auth/logout/              → logout
/auth/api/organizations/   → AJAX org list
/auth/users/               → user list
/auth/users/create/        → CREATE (superadmin)
/auth/users/<pk>/edit/     → EDIT
/auth/users/<pk>/delete/   → DELETE

/org/dashboard/            → org admin
/org/users/<pk>/approve/   → approve
/org/users/<pk>/reject/    → reject

/dashboard/                → personal kabinet
/audit/analyses/           → AnalysisLog
/audit/log/                → AuditLog (superuser)
/admin/                    → Django admin
```

## Templates
```
base.html                  — navbar, dark theme, footer (v1.0)
index.html                 — landing
accounts/auth.html         — 3-step register + login
accounts/users.html        — user list + filter
accounts/user_detail.html  — profile + tahrirlash
accounts/user_form.html    — create/edit shared
dashboard/dashboard.html   — personal kabinet
analysis/upload.html       — 3-model selector + bone_age fields + lightbox
analysis/result.html       — natija + doctor panel + lightbox modal
analysis/pricing.html      — tarif
audit/analysis_log.html    — AI log filterable
audit/audit_log.html       — security events
organizations/dashboard.html — org admin: approve/reject
```

## Fayl holati
- `db.sqlite3` + `db_backup.json` — **o'chirildi** (PostgreSQL asosiy DB)
- `taqdimot/taqdimot.pdf` + `.pptx` — git da, README da link bor
- `README.md` — to'liq o'zbek tilida, taqdimot PDF linki sarlavha ostida

## So'nggi o'zgarishlar (2026-06-05)
- `user_detail.html` + `users.html`: superuser uchun oltin `badge-superuser`, `is_superuser` tekshiruvi
- `user_form.html`: duplikat org_admin option olib tashlandi
- `balance-form`: column layout, button 100% width (overflow fix)
- `analysis_log_detail.html`: Raw AI output bloki olib tashlandi
- `user_create_view`: org_admin o'z muassasasiga talaba/shifokor yarata oladi (lock org, auto-approve)
- `/audit/export/my/`: shaxsiy CSV eksport (barcha login userlar)
- Dashboard: "CSV yuklab olish" tugmasi
- Theme toggle: Chiqish yoniga ko'chirildi
- Audit nav: shifokor uchun ham ko'rinadi
- Export tugmalari: audit sahifasida faqat superuser/org_admin

## Keyingi vazifalar
1. **Production deploy** — VPS, Nginx, PostgreSQL prod server
2. **Prostate API key** — agar kerak bo'lsa `.env` ga
3. **Payment/plan UI** — org admin dashboard da

## Qoidalar
- **Co-Authored-By QABUL EMAS**
- `python.exe` emas → `C:\Python313\python.exe`
- Commit → push (Oybek branch)
