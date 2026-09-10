---
name: git-commits-by-user
description: "User handles all git commits and messages themselves. Claude only writes code. If a commit is needed, user will explicitly ask."
metadata: 
  node_type: memory
  type: feedback
  originSessionId: cf79bd61-51bd-4f22-a120-79657f8f6d2d
---

User handles all git commits and commit messages themselves. Claude only writes code, never runs `git commit` or `git add` proactively. Plans that include commit steps should skip them — leave files staged or unstaged and let the user commit.

**Why:** User prefers full control over commit history, messages, and granularity. Stated explicitly during tashabbus-vote-bot work.

**How to apply:** When executing implementation plans, write/edit files but skip `git add` + `git commit` steps. Tell the user files are ready for them to commit if relevant. If user explicitly says "commit qil" / "commit kerak" / etc., then run the commit.
