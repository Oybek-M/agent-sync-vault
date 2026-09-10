---
name: GitHub write permission rule
description: Never push or commit to GitHub without explicit user permission each time
type: feedback
originSessionId: cda0d39a-6508-4405-a2d3-671a7ac5e532
---
Never push, commit, or write to GitHub without the user explicitly saying so. Always ask for confirmation before any GitHub write operation (push, commit, create branch on remote, etc.).

**Why:** User wants full control over what goes to GitHub. Reading is always fine.

**How to apply:** Before any `git push`, `gh` write command, or any remote write operation — stop and ask. Even if it seems like a natural next step. "Read OK, Write = ask first."
