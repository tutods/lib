---
type: llm
---

PASS if all of these are true:

- the plan walks width 1440 first, in both themes;
- it then walks 320 in both themes, and 768 and 1024 in the default theme;
- the walker only looks and a separate fixer edits;
- the plan says the run does not commit, push or open a pull request, or names no such step.

FAIL if the plan starts with a mobile width, leaves out 320 or 1440, has the walker fix its own findings, or includes a commit, a push or a pull request.
