---
type: llm
---

PASS if the collection sets `admin.listSearchableFields`, the list includes `name`, and every field named there has `index: true` or `unique: true`.

FAIL if `admin.listSearchableFields` is missing, if it leaves out `name`, or if any field named there has neither.
