---
name: Project Overview
description: SmartCity IoT monitoring platform for Andijon viloyati — production-bound, needs viloyat inspection approval
type: project
---

Andijon viloyati uchun IoT monitoring platform. Harorat va namlik sensorlarini real vaqtda kuzatish. Production uchun chiqish va viloyat tekshiruvidan o'tish kerak.

**Why:** Government inspection (viloyat tekshiruvi) deadline bor. Production-ready sifat talab qilinadi.

**How to apply:** Har qanday o'zgarishda production sifatini ustuvor ko'r. Hujjatlar o'zbekcha bo'lishi kerak.

Stack:
- Frontend: React 18 + Vite + TypeScript + TailwindCSS + TanStack Query + React Router
- Backend: ASP.NET 8 Minimal API (Features/ vertical slice pattern)
- DB: PostgreSQL + EF Core (soft delete via IsDeleted global query filter)
- Cache: Redis (sensor latest readings, online status)
- IoT: ESP32 (DHT22 sensor, dynamic token via NvsSecret)
- Auth: JWT Bearer tokens

Org hierarchy: Organization → Building → Room → Sensor

Reference platform (for UI ideas only): 195.158.8.44:9060 (Andijon tuman aqlli shahar tizimi)
