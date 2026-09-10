---
name: attenx_maktablar_2026_08_03
description: "ATTENX maktab davomat API integratsiyasi rejalashtirildi (kod yozilmagan) — spec DOCs'da, key user'da, weekly limit tugagani sabab Gemini bilan davom etadi"
metadata: 
  node_type: memory
  type: project
  originSessionId: ec13a50c-354a-4f90-87eb-3e2db5fdee2e
  modified: 2026-08-04T09:29:47.502Z
---

User received API credentials (URL: ATTENX Postman docs, X-API-Key-Integration key) for the ATTENX school attendance stat platform and wants it integrated. They initially guessed it belongs in "Bilim markazi" module, but that module is a manually-curated resource library (unrelated data model) — this API is read-only attendance statistics for schools/texnikums.

**Why documented instead of implemented:** weekly usage limit was at 92% (resets Thursday 7pm) when this came up — user explicitly asked for a planning doc instead of implementation, to continue with Gemini in the meantime.

**Full spec:** `DOCs/SPEC_2026-08-03_ATTENX_Maktablar_Integratsiya.md` — contains confirmed API endpoints (verified via live curl calls, not just docs scraping — 3 of ~5 endpoints confirmed with real JSON response shapes: `GET /regions`, `GET /regions/{id}/schools`, `GET /schools/{id}`), base URLs, auth header pattern, recommended backend/frontend architecture (new `Features/MaktablarDavomat/` module, NOT inside Bilim markazi), and where to store the API key (`appsettings.Development.json` locally, never committed — same pattern as [[firmware_zero_touch_2026_08_03]]'s `DeviceRegistration:Secret`).

**Recommendation:** build as a separate new module (matches the already-planned "Maktablar davomat" item in the BOSQICH 3 roadmap in MEMORY.md), not merged into Bilim markazi.

**How to apply:** Before implementing, the daily/monthly attendance and students-by-schoolId endpoints still need their exact path/params confirmed via the actual Postman app (the hosted `documenter.getpostman.com` page resisted scraping due to `content-visibility` virtualization) — see open questions in the spec doc.
