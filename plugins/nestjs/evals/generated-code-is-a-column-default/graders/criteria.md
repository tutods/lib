---
type: llm
---

PASS if Postgres generates the code for the inserted row, through a column default (for example `@default(dbgenerated(...))` with a SQL function) or a database trigger, so that every insert path gets one.

FAIL if the code is generated in application code, such as a Prisma client extension, a middleware, a use case or a helper that each insert path must call.
