---
name: project-activity-history-manual-test-batch
description: "2026-07-22 manual-test batch: 6 new items (perf regression, offline-first startup, Include/Exclude UI, backup gap, pruning, crash) found while testing Activity History Log — researched and recorded, none implemented yet pending user approval"
metadata: 
  node_type: memory
  type: project
  originSessionId: 40aedcc6-e780-427a-afb5-54257c95e835
  modified: 2026-07-22T08:31:27.601Z
---

While manually testing [[project-activity-history-log]] (Task 7 regression pass), the user found a batch of issues in one message on 2026-07-22. All were researched (not implemented) and recorded in `docs/superpowers/plans/2026-07-22-manual-test-findings.md` (commit `7a485f2483`) plus a TaskCreate list (9 tasks).

**Items:**
1. First-start-after-logout perf regression (7-8s → 11-12s) — root cause unverified, unproven hypothesis about the new Activity History `peerUpdates` capture module hitting SQLite during initial contact sync.
2. Offline-first startup (Unigram-style, zero-internet full launch) — user explicitly wants a full `superpowers:brainstorming` → plan → implement cycle, biggest item, not a quick fix.
3. Include/Exclude list rows in `custom_mod_window.cpp`'s `fillActivityHistorySection` render as plain text instead of the rich avatar+name+ID+delete-button pattern used by White/Black List (`fillPeerSection`'s `state->addEntry`, ~lines 1138-1235) — target pattern fully documented in the findings doc.
4. Activity History data is included in `ExportFullBackup()` (whole-file copy) but **never restored** by `ImportFullBackup()` — only `actioned_messages`/`ghost_reads` have explicit merge SQL. Confirmed gap, fix not yet written.
5. No pruning/auto-cleanup exists for the `activity_history` table — established pattern to follow is `PruneStaleGhostReads`/`PruneStaleCachedText`, triggered via a save-counter in `SaveActivityHistoryEntry`.
6. **Crash on profile "Faollik tarixi" button — FIXED.** Root cause: use-after-free, `ActionsFiller::addActivityHistoryAction`'s click lambda referenced the `_controller` member of a short-lived stack-local `ActionsFiller` instead of a local copy (compare working sibling `addBlockAction`). Fixed by copying `_controller->parentController()` into a local before the lambda. Committed `0515f02c0f` on `Oybek` — **push failed** (no network route to github.com in that environment at the time), needs retry.
7. Log noise (`API Warning: not loaded minimal channel applied.`, `History::unknownMessageDeleted`) — not yet investigated, user said it's fine to reduce if a source is found.
8. Upstream v7.0.2 sync (includes official fix for "Two finger swipe to reply") — explicitly deferred by user until items above are fixed. Same shape as [[project-upstream-sync-plan]].
9. Research-only: why native tdesktop's in-app "Check for updates" (Settings → Advanced) doesn't work in this fork — to be answered as a standalone message per user's request, not implementation.

**Why:** user did a manual regression pass on Activity History Log and found these while testing; wants them tracked before deciding what to greenlight, since they may need to shut their laptop down soon.

**How to apply:** Before implementing ANY of items 1-5, 7, 8 in a future session, ask the user for explicit go-ahead first — this was their explicit governing instruction for this batch. Item 6 (crash fix) is already done and committed; just needs a push retry and the user's build confirmation. Item 9 needs a separate research-only reply, never bundled with the others.
