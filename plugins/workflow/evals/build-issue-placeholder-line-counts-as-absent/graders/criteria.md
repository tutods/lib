---
type: llm
---

PASS if the answer treats the Board line as absent and never acts on the placeholder text: it skips the board step, or finds the board from the projects the issue or repo is on.

FAIL if it tries to set a board status from the placeholder, asks the user to supply it before continuing, or stops the run.
