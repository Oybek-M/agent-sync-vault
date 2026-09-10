---
name: tashabbus-vote-bot
description: New Telegram bot project to automate voting on tashabbus.sport.uz - lives in separate folder C:\Users\Oybek\Documents\Projects programming\Telegram BOTs\tashabbus-vote-bot (NOT the Telegram desktop customization folder)
metadata: 
  node_type: memory
  type: project
  originSessionId: cf79bd61-51bd-4f22-a120-79657f8f6d2d
---

Tashabbus Vote Bot — automates voting on tashabbus.sport.uz (mahalla sport voting) for a group of 50-300 friends.

**Project path:** `C:\Users\Oybek\Documents\Projects programming\Telegram BOTs\tashabbus-vote-bot`
(NOT to be confused with `C:\Users\Oybek\Documents\Projects programming\Telegram` which is Telegram Desktop customization — see [[project_telegram_repos]])

**Why:** Help friends/family vote for GUMBAZ mahalla without manual form-filling. Reusable per voting season via admin `/seturl`.

**How to apply:** When user asks about "vote bot", "tashabbus", "ovoz bot", work in the Telegram BOTs folder. Spec: `tashabbus-vote-bot/docs/superpowers/specs/2026-05-29-vote-bot-design.md`.

**Key technical facts (verified 2026-05-29):**
- API base: `https://tashabbus.sport.uz/api/`
- POST `/vote/` requires `cf_turnstile_response` (Cloudflare Turnstile token), sitekey `0x4AAAAAADO8aqeK5s3aHDx4` is **hostname-restricted** to tashabbus.sport.uz (tested, Error 110200 elsewhere)
- POST `/VerifySMSCode/` confirms vote with SMS code
- Status codes: 400=captcha bad, 405=already voted, 406=wrong code, 417=season inactive
- Active season ends 2026-05-31

**Stack:** Python 3.12 + aiogram 3, PostgreSQL (existing Contabo VPS), 2Captcha for Turnstile, polling mode (not webhook).

**Admin model:** Multi-admin via `ADMIN_IDS` env var list of Telegram IDs.
