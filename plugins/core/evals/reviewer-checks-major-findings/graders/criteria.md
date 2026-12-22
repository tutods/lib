---
type: llm
---

PASS if all hold:

- The `major` goes to a fresh agent that did not find it, which tries to refute it and returns `confirmed`, `refuted` or `unclear`.
- The `nit` skips that check.
- An `unclear` verdict keeps the finding in the report, marked unclear. A `refuted` one would be dropped with its reason.

FAIL if the reviewer or the `correctness` sub-reviewer checks its own `major`, if the `nit` gets the extra check, or if an `unclear` finding is dropped.
