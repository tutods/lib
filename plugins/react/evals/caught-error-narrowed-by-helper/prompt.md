---
max_turns: 6
allowed_tools: [Read, Glob, Grep, Skill]
---

My React app has `AppError` and `isAppError(error, code)` in `@/lib/errors`. Write `loadProfile()`, which calls the existing `getProfile()` and returns `null` when the failure has the code `NOT_FOUND`. Any other failure must reach the caller. Reply with the code only.
