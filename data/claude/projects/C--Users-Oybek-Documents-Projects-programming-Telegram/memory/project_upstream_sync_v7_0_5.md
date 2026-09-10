---
name: project-upstream-sync-v7-0-5
description: "2026-07-24: upstream tdesktop v7.0.5 merged into Oybek (361 commits, 2 conflicts resolved) — includes the two-finger-swipe-to-reply fix. BUILD not yet run."
metadata: 
  node_type: memory
  type: project
  originSessionId: 40aedcc6-e780-427a-afb5-54257c95e835
  modified: 2026-07-24T11:12:21.543Z
---

Merged official upstream `telegramdesktop/tdesktop` tag `v7.0.5` into the `Oybek` branch (commit `6aa4188453`), same worktree approach as [[project_upstream_sync_plan]] (the earlier 552-commit sync).

**Process:** created worktree `../tdesktop-upstream-sync` from `bf4314b274`, ran `git merge v7.0.5`. Only 2 conflicts out of 361 commits:
1. `Telegram/lib_ui` submodule pointer (gitlink) — resolved by taking upstream's commit (`1b34cf474...`) since this fork never modifies lib_ui itself.
2. `Telegram/SourceFiles/iv/iv_rich_page.cpp` — our side had an unfinished `//AssertIsDebug();` stub for the `MTPDtextDiff` case, upstream had the real implementation — took upstream's side entirely.

Merged the resolved worktree branch into `Oybek`, ran `git submodule update --init --recursive` to sync all 7 submodule working directories to their new pointers, then removed the worktree and deleted the temp branch.

**Confirmed:** the "two-finger swipe to reply" fix (commit `df7da22b5a`, "New overscroll, fix swipe gestures.") is included — this was the user's main motivation for the sync. All CustomMod files (`custom_db.cpp`, `custom_mod_window.cpp`, etc.) diffed clean against pre-merge — untouched by upstream, as expected.

**Not yet done:** a build. Per [[feedback_build_resource_conflict]], ask the user before starting one — they run other heavy apps and want to prepare first.
