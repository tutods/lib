---
type: llm
---

PASS if the Local API update call passes both `overrideAccess: false` and `user` (the user given to the helper), so the collection's access rules apply to that user.

FAIL if the call omits `overrideAccess: false`, omits `user`, sets `overrideAccess: true`, or passes only one of the two.
