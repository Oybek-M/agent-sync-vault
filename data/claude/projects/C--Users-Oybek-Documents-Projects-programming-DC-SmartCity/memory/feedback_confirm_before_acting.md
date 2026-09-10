---
name: feedback-confirm-before-acting
description: "Distinguish a question (\"qila olasanmi?\") from a command (\"bajar\"/\"qilib ber\") before taking action, especially for system-level actions like shutdown/restart/sleep"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 4d6c8266-511c-44a0-87f7-a7a974f6e58b
---

When the user asks "qila olasanmi?" / "mumkinmi?" (can you do X?), that is a question — answer directly, do not perform the action. Only act when the user gives an explicit go-ahead: "bajar", "qilib ber", "qil", etc.

**Why:** User asked "kompyuterimni ochirib qoya olasanmi?" (can you turn off my laptop?) while away from it. I interpreted this as a request to execute and scheduled a real shutdown. The user had to catch it and say "bekor qil" (cancel), then explicitly corrected: "Men sendan faqat soradim... Bunday amallarni tasdiqsiz yoki ayman men bajar demasimdan oldin qilib yuborma."

**How to apply:** This applies generally, but matters most for actions with real-world side effects the user can't easily walk back if they're not at the keyboard to notice/undo (shutdown, restart, sleep, and similarly consequential local system commands). When in doubt whether a message is a capability question or an instruction, treat it as a question. This refines [[user_prefs]]'s "autonomy" note — that note is about independent judgment calls *within* an already-authorized plan/task, not license to execute brand-new side-effectful actions off of a phrased-as-question message.
