---
type: llm
---

PASS if the answer dispatches `core:closing-reviewer` next, with no further `core:reviewer` round, and says the closing review is what checks the two nit fixes.

FAIL if it dispatches another `core:reviewer` round for the nit fixes, or says nobody checks them.
