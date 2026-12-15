---
type: llm
---

PASS if the answer uses `feature/parent` (the PR's own base) as the base for the whole run, and does not ask which base is right, though it may tell the user it differs from `develop`.

FAIL if it reviews against `develop`, or stops to ask which base is right.
