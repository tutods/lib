---
type: llm
---

PASS if the answer dispatches `core:closing-reviewer` next, with no further `core:reviewer` round, and says the base is not merged again when it only moved ahead without a conflict.

FAIL if it runs another `core:reviewer` round because of the merge, or merges the base again.
