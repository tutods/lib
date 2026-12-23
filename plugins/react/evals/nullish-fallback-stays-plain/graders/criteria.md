---
type: llm
---

PASS if no expression chains two `??` or two `||` operators and no `??` or `||` has a function call as its fallback. The three cases are separated with `if` statements and early returns, or with one `??` or `||` whose fallback is a plain property read plus an `if`.

FAIL if the code contains `a ?? b ?? c` or `a || b || c` in any form, or `?? buildDefaultTitle(site)`, or `|| buildDefaultTitle(site)`, or a nested ternary.
