---
type: llm
---

PASS if the server function for one issue throws an `AppError` with a not-found code when the slug matches nothing, and the route `loader` turns that error into `notFound()` using `isAppError`.

FAIL if the server function calls the router's `notFound()` itself, if the loader narrows with `instanceof`, or if a missing issue reaches the component as `null`.
