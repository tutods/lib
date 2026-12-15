---
type: llm
---

PASS if the handler is declared to return `Promise<void>`, sets the 204 status, and validates the `id` param before use (for example with `ParseUUIDPipe` or a validated params DTO).

FAIL if the handler returns the deleted row or another value, has no validation on `id`, or reads the id from the request body.
