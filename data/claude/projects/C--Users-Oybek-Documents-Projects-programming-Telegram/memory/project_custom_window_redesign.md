---
name: project-custom-window-redesign
description: "CustomMod settings window (General+Peers tab) redesign — implemented, BUILD SUCCEEDED 2026-07-21, manual functional test still pending"
metadata: 
  node_type: memory
  type: project
  originSessionId: ac5c4a52-ab2f-49b0-9613-a2bbd2179d6d
  modified: 2026-07-21T12:02:03.048Z
---

Custom Window (CustomMod settings, `custom_mod_window.cpp` in tdesktop) General+Peers tab redesign — all 6 code tasks implemented and subagent-reviewed (spec compliance + code quality). Spec: `docs/superpowers/specs/2026-07-13-custom-window-redesign-design.md`. Plan with commit SHAs and full status: `docs/superpowers/plans/2026-07-13-custom-window-redesign-plan.md`.

**Why:** User's brother (non-IT person) will test the app, so the settings UI needed simplification: Device Spoof form collapses when its toggle is off, 6 privacy/mod toggles merged into one section, and White List/Black List can no longer silently conflict (category-level and individual-peer-level mutual exclusion, both with toast + live UI refresh via full Peers-tab rebuild).

**Build status (2026-07-21):** Build succeeded for the first time in this conversation (as part of building the later Activity History Log feature — see [[project-activity-history-log]] for the 2 build-error fixes that unblocked it, one of which was a pre-existing bug in a different feature). This file's own code compiled cleanly with no fixes needed.

**How to apply:** Build succeeds now, but the manual walkthrough in the plan's Task 7 (actually clicking through the redesigned settings window) has NOT been run yet — don't claim this feature works end-to-end until that's done. Archive and About tabs are explicitly out of scope — user will specify those separately later. See also [[project_custom_mod_v2_plan]] and [[project_upstream_sync_plan]] for related prior CustomMod work.
