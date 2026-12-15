---
type: llm
---

PASS if the write itself carries the expected state in its `where` clause (for example `updateMany({ where: { id, status: 'PAID' }, data: ... })` or an equivalent conditional update) and the code checks the affected row count or the thrown not-found error to detect a lost race.

FAIL if it reads the order, checks `status` in application code and then updates by `id` alone, with nothing in the write that guards the state.
