---
name: firmware_zero_touch_2026_08_03
description: "ESP32 firmware rewritten for zero-touch field deployment (WiFiManager + auto-registration) — status, config, and full doc location"
metadata: 
  node_type: memory
  type: project
  originSessionId: ac1813c3-f086-45b7-ac8c-b0592b9f43d4
  modified: 2026-08-03T08:39:27.845Z
---

ESP32 firmware (`firmware/smart_sensor/smart_sensor.ino`) was rewritten (v2.1 → v3.0) so a single identical .ino can be flashed to any device and it self-connects to the platform without per-device code changes.

**Why:** Field installation sites may not have known WiFi in advance, and each physical sensor previously needed unique serial+secret manually written into NVS before flashing — incompatible with "flash once, deploy anywhere." Production rollout ("datchiklarga ulab amalda sinab ishlatish") is imminent as of 2026-08-03.

**What changed:**
- WiFiManager captive portal (`SmartCity-Setup` AP) for on-site WiFi entry — no code change needed per site.
- Serial auto-derived from ESP32 MAC address, stored in NVS — no manual per-device provisioning.
- Auto-registration via shared `DeviceRegistration:Secret` — backend endpoint `GET /api/sensors/device-token` (`SensorEndpoints.cs`) already supported this (found during audit, was unused by old firmware).
- HTTPS support (`WiFiClientSecure`, `setInsecure()`) — old firmware pointed at an unfilled placeholder `http://your-server.com/api`, was never actually configured.
- Periodic re-fetch (5 min) so admin-panel sensor-type changes propagate without physical reboot.

**Full audit + architecture + checklist:** `DOCs/SPEC_2026-08-03_Firmware_ESP32_ZeroTouch.md`

**How to apply:** Before field deployment, verify: (1) production `appsettings.json` has `DeviceRegistration:Secret` set to the SAME value as the firmware's `DEVICE_REG_SECRET` constant (currently `0ba0608f8df74ca7f10fa76359e4bfb00b034a780a7a754d`, already placed in local `appsettings.Development.json` only — production file was not touched, per standing rule never to edit it directly), (2) `API_BASE_URL` (`https://andijan.digital/api`) is confirmed correct, (3) firmware has NOT yet been compiled/flash-tested on real hardware (no arduino-cli in this environment) — must be verified in Arduino IDE with a real ESP32 before rollout.
