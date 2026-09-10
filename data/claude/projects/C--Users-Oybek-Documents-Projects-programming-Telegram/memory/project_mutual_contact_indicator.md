---
name: project-mutual-contact-indicator
description: "Mutual-Contact Indikator feature (tdesktop) — implemented, BUILD SUCCEEDED 2026-07-21 (after fixing a bug in this feature's chat-list integration), manual functional test still pending"
metadata: 
  node_type: memory
  type: project
  originSessionId: ac5c4a52-ab2f-49b0-9613-a2bbd2179d6d
  modified: 2026-07-21T12:02:24.828Z
---

Mutual-Contact Indikator — shows a configurable emoji next to a peer's name (chat list, Contacts list, profile header) when they are both your contact and have confirmed you back (Telegram's own `User.mutual_contact` API flag, already parsed as `UserDataFlag::MutualContact`). Spec: `docs/superpowers/specs/2026-07-17-mutual-contact-indicator-design.md`. Plan with commit SHAs: `docs/superpowers/plans/2026-07-17-mutual-contact-indicator-plan.md`. All 5 code tasks implemented + combined spec/quality reviewed via subagent-driven-development.

**Why:** User asked about 3 ideas seen in AyuGram/NovaGram/MonoGram: (1) last-seen bypass, (2) profile-photo bypass, (3) "did they add me as contact" indicator. Investigation of this exact codebase's MTProto scheme (`api.tl`) found (1) and (2) have no technical basis — server withholds the real value entirely when privacy restricts it (`userStatusRecently`/`userProfilePhotoEmpty` carry no hidden timestamp/photo), so those were NOT implemented; user's anecdote of seeing real data then losing it is almost certainly stale-cache display, not a bypass. Only (3) was buildable, using data Telegram already sends.

**Build status (2026-07-21):** Build succeeded (while building the later Activity History Log feature). One real bug from this feature's Task 3 (chat-list integration, `dialogs_entry.cpp`) surfaced: `history->peer()` was called as a method, but `History::peer` is a plain data member (`not_null<PeerData*>`), not a method — fixed to `history->peer->asUser()`. It went undetected through spec/quality review because no build had reached that file before. Worth remembering as a category of bug the per-task subagent reviews in this workflow can miss (they read code carefully but don't compile it) — see [[project-activity-history-log]] for the fix commit.

**How to apply:** Build succeeds now, but Task 6 (manual walkthrough — verify the emoji actually shows correctly in chat list/contacts list/profile header for real mutual contacts) has NOT been run yet. Don't claim this feature works end-to-end until that's done. Last-seen/photo "bypass" ideas remain explicitly out of scope — do not resume work on those without a new brainstorming cycle and without the user's promised additional first-hand observations, which they said they'd gather.
