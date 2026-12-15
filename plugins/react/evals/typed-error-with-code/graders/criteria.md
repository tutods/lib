---
type: llm
---

PASS if a failed response makes the function throw an error object that carries a stable machine-readable `code` and a `status` (for example a subclass of a base `AppError`), and the function has no React import.

FAIL if it throws a bare `new Error(...)` with only a message, returns an `{ error }` or `null` shape instead of throwing, or swallows the failure in an empty `catch`.
