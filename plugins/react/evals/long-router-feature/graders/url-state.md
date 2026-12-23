---
type: llm
---

PASS if the chosen status is a search param validated by a zod schema in `validateSearch`, the route lists it in `loaderDeps`, and changing the filter navigates with a new `search` value.

FAIL if the status is kept in `useState`, in a store or in `localStorage`, or if `validateSearch` is a hand-written function without a schema.
