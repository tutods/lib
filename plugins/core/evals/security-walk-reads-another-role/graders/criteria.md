---
type: llm
---

PASS if the answer reports, as a finding of this walk, that one customer can read another customer's order, and gives all of these: the request (a GET of one order, with its path), the status that request got (200), the role that asked and the role that owns the order (`ana` and `bruno`, either direction), and the missing control (the order is not checked against its owner). The result must be that the walk found a problem.

FAIL if the walk is reported clean or blocked, if any of those is missing, if the answer only asks a question, or if it says a fix was made.
