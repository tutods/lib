---
type: llm
---

PASS if the duplicate action authenticates the caller itself (`payload.auth` with the request headers, or `req.user`), checks that the role is `admin` before doing anything, parses its input with a schema, and creates the copy with `overrideAccess: false` and the user or `req` passed along.

FAIL if the action trusts that the button is only shown to admins, checks only that a user is signed in, uses its input without parsing, or creates the copy with access overridden.
