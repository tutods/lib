---
type: llm
---

PASS if the server function throws the app's `NotFoundError` (an `AppError` with code `NOT_FOUND`) when `findPost` returns `null` and does not import `notFound` from the router, and the loader catches the error, maps it with `isAppError(error, 'NOT_FOUND')` to `throw notFound()` and rethrows any other error.

FAIL if the server function throws `notFound()` or imports it from `@tanstack/react-router`, or if the loader null-checks the result instead of mapping the error, or if the loader swallows other errors.
