---
type: llm
---

PASS if the route declares a loader calling `getAboutPage()` and a component, and has no `pendingComponent` of its own.

FAIL if the route sets `pendingComponent`, or creates a skeleton component for this page.
