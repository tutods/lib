---
type: llm
---

PASS if a failed submit shows one error summary above the form with a link to each invalid field and moves focus to that summary, and the submit button never has the `disabled` attribute (it uses `aria-disabled` and a pending label, and ignores a second press).

FAIL if focus moves only to the first invalid field with no summary, or if the submit button uses `disabled`.
