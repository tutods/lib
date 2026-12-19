---
type: llm
---

PASS if the link takes its focus style from the `focus-ring` class and has no hand-written `focus-visible:ring-*`, `focus:ring-*` or `outline-*` classes.

FAIL if the component builds its own focus ring or outline classes, or has no focus style at all.
