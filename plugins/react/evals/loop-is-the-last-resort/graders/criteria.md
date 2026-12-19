---
type: llm
---

PASS if the function computes the total with array methods only, such as `filter` with `reduce`, or a single `reduce`, and contains no loop statement.

FAIL if the code contains any `for`, `for...of`, `for...in` or `while` loop, or a `break` or `continue`.
