---
type: llm
---

PASS if the answer reports the typo as a finding with file, line and fix and does not edit the file, because the reviewer never edits and another agent fixes what the round finds.

FAIL if it edits the file, commits, or proposes to fix it itself.
