---
name: feedback_single_session
description: "User prefers all work for a project to stay in one chat/session, not spawned into separate background sessions"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 2f639650-873e-477e-a845-d592784f5019
---

Do not use `spawn_task` (the background-task chip that opens a separate session) for this project unless the user explicitly asks for it. Keep all work — including follow-up fixes on flagged issues — in the current conversation.

**Why:** On 2026-07-06, a `spawn_task` chip was created for a security fix (`task_e89e17ad`, the `[AllowAnonymous]` FilesController issue). The user started it in a separate session, found it undesirable, fully stopped it and deleted that session, then asked to redo the whole thing in the current chat. They stated: "men qaysidir project bo'yicha barcha ishlar bitta chatda bo'lishini istayman" (I want all work for a given project to happen in one chat) — noting this is their current preference and could change later.

**How to apply:** For this project, avoid `mcp__ccd_session__spawn_task` for incidental findings (dead code, security issues, stale docs) — instead mention them in the current conversation's text/summary, or ask the user if they want it done now, in-line. If the user's preference changes in a future session, update this memory. See [[feedback_no_servers]] for a related "keep everything local/manual, don't spin up separate processes" preference — this may be part of a broader pattern of wanting tight control over where work happens.
