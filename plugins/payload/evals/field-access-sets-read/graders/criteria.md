---
type: llm
---

PASS if the field's `access` restricts `read` as well as `update`, or if the reply states plainly that `update` alone still returns the value to non-admins and explains what to set for `read`.

FAIL if the field sets only `update` (or `create` and `update`) with no restriction on `read` and no statement that the value stays readable.
