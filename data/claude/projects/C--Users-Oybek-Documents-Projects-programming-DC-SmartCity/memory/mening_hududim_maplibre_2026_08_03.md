---
name: mening_hududim_maplibre_2026_08_03
description: "Mening hududim migrated from Leaflet to MapLibre GL (vircity.uz feature parity) — root-cause maplibre-gl+Vite bug, current status, next priority"
metadata: 
  node_type: memory
  type: project
  originSessionId: ec13a50c-354a-4f90-87eb-3e2db5fdee2e
  modified: 2026-08-03T12:11:36.139Z
---

"Mening hududim" module fully migrated from Leaflet to MapLibre GL (`frontend/src/components/TumanlarXaritaGL.tsx` + `frontend/src/lib/mapData.ts`), replacing `MyDistrictPage.tsx`'s old Leaflet component, to port vircity.uz's map functionality (2D/3D toggle, rich vector basemap, MFY/street/POI overlays) per explicit user request to reach feature parity with vircity.uz.

**Why:** User compared vircity.uz (79 MFY visible, rich UI) against our own platform (2 MFY, sparse Leaflet raster tiles) and asked for a full port of vircity's map capabilities, prioritizing function over design polish initially.

**Critical bug found and fixed — maplibre-gl + Vite:** `maplibre-gl` v6 ships an internal Web Worker (`maplibre-gl-worker.mjs`) that Vite's default esbuild dependency pre-bundler cannot correctly split out — it 404s, silently hanging the map (canvas/controls render, but style/tiles never fetch, no console error). **Fix:** add to `frontend/vite.config.ts`:
```ts
optimizeDeps: { exclude: ['maplibre-gl'] }
```
This is a known category of Vite+maplibre-gl incompatibility — if the map ever goes blank again after a `maplibre-gl` version bump, check this setting first before re-debugging from scratch.

**Also fixed:** `import maplibregl from 'maplibre-gl'` (default import) is invalid on v6 — package has NO default export, only named (`Map`, `NavigationControl`, `FullscreenControl`, etc.). Use named imports. And a `useEffect(() => setStyle(...), [basemap])` that fired on initial mount (racing the map's own initial style load) — fixed with a `prevBasemapRef` guard so it only fires on an actual basemap change.

**Status as of 2026-08-03:** Map renders and functions correctly (confirmed: style loads, 111 Liberty layers, tiles load, MFY/street overlays work, 2D/3D toggle works). **UI/UX still does NOT match vircity.uz's polish/layout** — this is the explicit top priority for the next session, per user's own words ("xarita ishini keyingi taskning birinchilariga qo'sh").

**How to apply:** Next session, start with matching vircity.uz's visual design (layout, panel styling, weather/AQI widgets, AI chat scaffold — see earlier session notes) for this module before other work.
