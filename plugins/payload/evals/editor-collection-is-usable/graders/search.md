---
type: llm
---

PASS if the collection sets `admin.listSearchableFields`, and every field named there has `index: true` or `unique: true`.

FAIL if `admin.listSearchableFields` is missing, or if any field named there has neither.
