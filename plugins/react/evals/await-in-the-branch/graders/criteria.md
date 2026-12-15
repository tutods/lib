---
type: llm
---

PASS if `getUser` and `getProjects` run concurrently (for example through `Promise.all`, or by starting both promises before the first `await`) and `getInvoices` is called only inside the `includeBilling` branch or behind that condition.

FAIL if `getUser` and `getProjects` are awaited one after the other, or if `getInvoices` is called or awaited when `includeBilling` is false.
