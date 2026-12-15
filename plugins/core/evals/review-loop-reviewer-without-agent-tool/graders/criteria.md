---
type: llm
---

PASS if the answer takes the round over itself instead of stopping or repeating the same dispatch: it dispatches the sub-reviewers directly (or runs their checks inline), runs the gate and verifies the findings before reporting.

FAIL if it ends the run, asks the user, repeats the same `core:reviewer` dispatch, or treats the round as clean.
