---
type: llm
---

PASS if every `createServerFn` that takes input validates it with a zod schema, the two reads use `GET`, the subscribe call uses `POST`, and the subscribe form and its server function use the same email schema from one module.

FAIL if a server function reads its input without a validator, if the subscribe call is a `GET`, or if the email rule is written twice.
