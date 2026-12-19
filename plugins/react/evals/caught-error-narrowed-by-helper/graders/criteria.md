---
type: llm
---

PASS if the caught error is narrowed with `isAppError(error, 'NOT_FOUND')`, `null` is returned for that case, and every other error is rethrown.

FAIL if the code narrows with `instanceof` (of `AppError`, `NotFoundError` or any class), or swallows other errors.
