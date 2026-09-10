---
name: kill_switch_2026_07_10
description: "Kill Switch full-termination implementation state — DB wipe design reversal, Telegram-only control, deploy pending"
metadata: 
  node_type: memory
  type: project
  originSessionId: b0d0fad8-681b-4e87-8c4c-f9b5d80080db
---

**Status as of 2026-07-10: code complete + locally tested, NOT yet deployed to production.**

## What changed vs. the original design
`DOCs/SPEC_Kill_Switch_Crypto.md` (2026-06-22, Opus-reviewed) deliberately did **not** implement
data deletion ("purge") — explicitly called it too dangerous, v1 was access-block-only (503).
On 2026-07-10 the user explicitly asked to reverse this: `terminated` status must now (a) back up
the DB to Telegram, (b) **wipe it completely**, (c) tear down the Docker container/image on the
host. This is a deliberate, informed reversal of a prior documented decision — flagged to the user
mid-session, they confirmed and want to proceed. See `DOCs/KILL_SWITCH_DEPLOY.md` for the full
implementation + a banner added to the original SPEC noting the reversal.

## Architecture implemented
- `LicenseTerminationService` (new): on terminated token → `DbBackupService.BackupNowAsync()` →
  `TRUNCATE` all tables except `license_settings` → write signal file → Telegram notify. Idempotent
  (checks `IsTerminated` flag first, won't re-wipe on repeat polls of the same token).
- Two-layer design for the actual container/image teardown: the .NET app runs **inside** Docker, so
  it can't safely `docker rm` itself (would require mounting the Docker socket → container-escape
  risk). Instead the app just writes a status file to a bind-mounted host directory; a separate
  **host-level** systemd-timer script (`scripts/license-watchdog.sh`, outside the container) polls
  that file every minute and does `docker compose down` + `docker rmi` when it sees `TERMINATED`.
- Control channel: **Telegram only** (`/license <token>`, `/license_refresh` — reuses the existing
  `@doimiy_murojaat_bot` / `AdminChatId`, already live for the Murojaat module, no new bot needed).
  `License:PrimaryUrl`/`MirrorUrl` (an alternate VPS-hosted-static-file auto-poll channel) were
  built and tested but the user chose to leave them empty/unused for now — explicitly confirmed
  after asking whether control should live on Oybek's own VPS vs. Telegram; Telegram won.
- Deliberately **NOT automated**: deleting the GitHub source repo. Giving the app a repo-delete-scope
  GitHub token was judged too risky (a leaked token destroys the whole repo history) relative to the
  benefit — that step stays manual, via GitHub UI, if a contract violation ever gets that far.
- Deploy target confirmed by the user: `5.133.122.216` (Contabo VPS) — same server as the existing
  `Oybek-M/SmartCity.Backend` GHCR-image deploy flow, not a separate "org's own local server".

## Two real bugs found + fixed during local testing (not in the original design)
1. **Restart-persistence gap**: `LicenseBackgroundService` only restored `lastSeq` from DB on
   startup, not the `IsTerminated` flag — so a container restart after termination reset the
   in-memory state to `Unknown`, which the middleware treats as "allow", silently un-blocking a
   wiped app. Fixed: `LicenseState.Initialize(lastSeq, isTerminated)` now restores both.
2. **Middleware ordering gap**: `LicenseGuardMiddleware` ran *after* `UseAuthentication`/
   `UseAuthorization` in `Program.cs`, so unauthenticated requests got a plain 401 from ASP.NET's
   own auth middleware before ever reaching the license check — the "xizmat to'xtatildi" 503 never
   showed for anonymous traffic. Fixed by moving `UseMiddleware<LicenseGuardMiddleware>()` before
   `UseAuthentication()`.

Both were caught only via an actual full local test cycle (isolated `smartcity_killswitch_test` DB,
restored from a `pg_dump`/`pg_restore` of the real dev DB since this project's migration history
can't rebuild a schema from zero — the earliest migration references tables from an already-deleted
baseline migration). Test artifacts (test ES256 keypair, `license-token-gen.js` output) were all in
the session scratchpad, not committed.

## Known gap — not yet fixed, explicitly deferred by the user
`LicenseTerminationService.TerminateAsync()` currently proceeds to wipe the DB **even if the Telegram
backup send fails** (network error, bot misconfigured, etc.) — it only logs the failure. This should
arguably be a hard precondition (abort wipe, stay in a blocked-but-recoverable state, alert loudly)
before this is used for real. User said they'd finish other manual testing first, then decide the
next concrete step together — this fix was *discussed and recommended* but is NOT implemented yet.

## What's left before this is actually live
1. Fix the backup-must-succeed-before-wipe gap above (recommended, not yet actioned).
2. Real deploy to `5.133.122.216`: set `License__Enabled=true` + `License__PublicKey` in the
   server's `docker-compose.yml` (template ready: `scripts/server-docker-compose-template.yml`),
   redeploy, then send a long-lived (`--hours 8760`, ~1yr) `active` token via `/license` in Telegram
   to arm the state (nothing is blocked until a token is applied — `Enabled=true` alone is safe).
   Full step-by-step runbook: `DOCs/KILL_SWITCH_DEPLOY.md`. Claude has no SSH access to this VPS in
   this environment, so every server-side step in the runbook must be run by the user manually.
3. Install `scripts/license-watchdog.sh` + the two systemd unit files on that same server (also
   manual, same SSH constraint).
4. offline ES256 keypair generation (`openssl ecparam ...`, documented in the runbook, not yet
   actually generated for real — only a throwaway test keypair was generated and discarded).

## Related tooling (all committed, in the repo — not memory-only)
- `scripts/license-token-gen.js` — offline Node.js ES256 JWT generator, no external npm deps.
- `scripts/license-watchdog.sh` + `smartcity-license-watchdog.{service,timer}` — host-level teardown.
- `DOCs/KILL_SWITCH_DEPLOY.md` — full runbook, written for someone with SSH access to run manually.
