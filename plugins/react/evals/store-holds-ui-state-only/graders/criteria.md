---
type: llm
---

PASS if the reply puts a store holding only the sidebar open state in a `stores/` folder (a feature's `stores/` or `src/stores/`), leaves the orders to TanStack Query and says so, and has components read the store through a selector hook that returns one value.

FAIL if the orders are put in the Zustand store, or if components read the whole store instead of a selector.
