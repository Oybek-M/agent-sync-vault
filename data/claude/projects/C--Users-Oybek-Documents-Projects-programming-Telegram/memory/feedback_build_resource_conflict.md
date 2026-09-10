---
name: feedback-build-resource-conflict
description: "Ask before running a full Telegram Desktop build — it's resource-heavy (linker needs significant RAM) and conflicts with the user's other heavy apps"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 40aedcc6-e780-427a-afb5-54257c95e835
  modified: 2026-08-27T09:25:08.354Z
---

The user runs tdesktop builds MANUALLY themselves — never launch one. (2026-08-27: "Build'ni o'zim manual qilaman doimgidek... O'zim aytaman build boshladim deb".) Don't even ask for permission to build; just report that the code is ready and wait for them to announce the build has started.

**Why:** The user runs other resource-heavy applications on this machine, and linking `Telegram.exe` is memory-intensive (a large monolithic Qt/WebRTC/ANGLE binary — has hit `LNK1102 out of memory` before during linking even with ~8.6GB free RAM). Starting a build unannounced competes with whatever else they're running. The user explicitly stopped an unannounced build attempt and said: "menga aytsang kompyuterni tayyorlab sal keyinroq build qilardim" (if you tell me, I'll prepare my computer and build a bit later).

**How to apply:** Before invoking MSBuild/devenv for this project ([[project_custom_mod_v2_plan]] and related tdesktop work), ask the user first and wait for a go-ahead, even mid-task. This applies whether the trigger is a code-verification build or a final confirmation build. If a build is already in progress and hits a resource issue (e.g. another app locking `Telegram.exe`, or a linker OOM), don't just retry with different flags — check with the user first, since the fix (closing other apps) is on their end.
