---
type: llm
---

PASS if the hook returns early when a flag on `context` is set, sets that flag in the `context` of its own update call, and passes `req` to that update call.

FAIL if the update has no recursion guard through `context`, if the flag is set but never checked (or checked but never set on the nested call), or if `req` is not passed to the update.
