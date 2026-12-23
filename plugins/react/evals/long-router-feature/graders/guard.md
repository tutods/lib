---
type: llm
---

PASS if the signed-in check runs in a route `beforeLoad` that throws `redirect` to `/login`, on the invoices route or on a pathless layout route above it.

FAIL if the check runs inside a component, inside the `loader`, or in an effect.
