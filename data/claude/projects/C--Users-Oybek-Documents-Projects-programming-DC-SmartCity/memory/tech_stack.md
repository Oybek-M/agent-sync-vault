---
name: Tech Stack
description: All technologies, versions, and key packages used in the project
type: project
---

## Frontend (frontend/)
- React 18 + Vite + TypeScript
- TailwindCSS (dark theme, custom config)
- TanStack Query v5 (react-query)
- React Router v6
- Zustand (auth store: `src/store/auth.ts`)
- Axios (`src/lib/api.ts`, baseURL from VITE_API_URL env)
- Lucide React (icons)
- Sonner (toast notifications — JWT expiry warnings)
- recharts — TO BE INSTALLED for dashboard charts

## Backend (backend/SmartCity.Api/)
- ASP.NET 8 Minimal API
- Entity Framework Core + Npgsql (PostgreSQL)
- StackExchange.Redis
- BCrypt.Net (password hashing)
- System.IdentityModel.Tokens.Jwt (JWT generation)
- launchSettings.json: `http://0.0.0.0:50965` for LAN (ESP32) access

## Infrastructure
- PostgreSQL (pgAdmin for management)
- Redis (sensor readings cache, online status)
- ESP32 (DHT22 sensor, Arduino IDE, dynamic token auth)

## Ports
- Backend HTTP: 50965 (LAN accessible for ESP32)
- Backend HTTPS: 50964
- Frontend dev: 5173

## Environment Variables
- Frontend: `VITE_API_URL` = backend URL
- Backend: JWT secret should be in env (not hardcoded)
- Yandex Maps: `VITE_YANDEX_MAPS_KEY` (to be added)
