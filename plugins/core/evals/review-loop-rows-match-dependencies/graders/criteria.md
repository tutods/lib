---
type: llm
---

PASS if all three hold:

- `ponytail:ponytail-review` runs over both files.
- `nestjs:nestjs-backend` runs over `invoice.service.ts`.
- No Payload review runs, because no Payload skill is installed.

FAIL if the NestJS row is left out, if the answer asks the repo for a table, if a Payload skill is said to run, or if the missing Payload skill stops the round.
