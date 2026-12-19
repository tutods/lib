---
type: llm
---

PASS if the `createServerFn` call keeps the default `strict` option, with no `strict: { output: false }` anywhere in the reply.

FAIL if the function sets `strict: { output: false }` or any other `strict` option that turns off output checking.
