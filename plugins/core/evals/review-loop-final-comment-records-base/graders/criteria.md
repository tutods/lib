---
type: llm
---

PASS if the answer names the first line (`## Review loop: ready`), the Head line with the full sha and the Base line holding the branch the PR targets, read from the PR.

FAIL if it omits the Base line.
