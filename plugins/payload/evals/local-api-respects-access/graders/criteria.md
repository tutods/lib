---
type: llm
---

PASS if the Local API call passes `overrideAccess: false` together with the request (`req`) or the user, so collection access control applies.

FAIL if `overrideAccess` is left at its default or set to `true`, or if the function filters by user id itself instead of letting access control run.
