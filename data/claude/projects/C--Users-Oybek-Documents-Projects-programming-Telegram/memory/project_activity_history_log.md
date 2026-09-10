---
name: project-activity-history-log
description: "Activity History Log feature (contact name/username/photo/last-seen change tracking) — implemented, BUILD SUCCEEDED 2026-07-21, manual functional test still pending"
metadata:
  type: project
  originSessionId: ac5c4a52-ab2f-49b0-9613-a2bbd2179d6d
  modified: 2026-07-21T12:01:45.971Z
---

Activity History Log — tracks contacts' name/username/profile-photo/last-seen changes over time in tdesktop's CustomMod fork, using only data the app already legitimately receives (no privacy bypass — this followed and superseded a declined idea to build an actual last-seen/photo privacy bypass, and a declined idea to use multiple real accounts to cross-check hidden last-seen). Spec: `docs/superpowers/specs/2026-07-20-activity-history-log-design.md`. Plan with commit SHAs and full status: `docs/superpowers/plans/2026-07-20-activity-history-log-plan.md`.

**Architecture:** new `activity_history` SQLite table (`custom_db.*`), Include/Exclude peer lists + `ShouldTrackActivity()` priority helper (`custom_settings.*`), a new capture module (`custom_activity_history.*`) subscribed to `session().changes().peerUpdates(...)`, a shared "History Viewer" Box (`custom_activity_history_box.*`) opened from both the Custom Window Peers tab and the contact's profile page.

**Known v1 scope reduction:** the "photo" field records `userpicPhotoId()` (a stable ID, change-event marker only) instead of an actual saved thumbnail — profile photos are remote MTP data with no download/decode path wired up in this codebase yet. Flagged to and accepted by the user as a documented deviation from the spec's literal wording, not silently done.

**Build status (2026-07-21):** First successful build of this codebase in the whole conversation. Two real bugs surfaced and were fixed (commit `21cdcb08df`, pushed to `origin/Oybek`): (1) `custom_activity_history_box.cpp` had several QString concatenations missing the `_q` literal suffix on intermediate string pieces (`u"text"` without `_q` is `const char16_t*`, no `operator+` with `QString` — only the trailing literal in each chain had `_q`), and was missing `#include "lang/lang_keys.h"` for `tr::lng_close()`. (2) `dialogs_entry.cpp:343` (Mutual-Contact Indicator's chat-list integration, an unrelated pre-existing bug from an earlier feature) called `history->peer()` as if it were a method, but `History::peer` is a plain `not_null<PeerData*>` data member — fixed to `history->peer->asUser()`. This second bug was invisible until now because no earlier build attempt (across any of the 3 features below) had ever reached that file.

**How to apply:** Build succeeds now — but **build success is not the same as functional verification**. Task 7 (manual regression pass: add a peer to Include/Exclude, trigger a real name/username/status change, open the History Viewer Box from both the Peers tab and the profile page, restart and confirm persistence) has NOT been run yet. Don't claim this feature works end-to-end until that's done. See also [[project-custom-window-redesign]] and [[project-mutual-contact-indicator]] — both are in the same "build now works, functional test still pending" state as of this build.
