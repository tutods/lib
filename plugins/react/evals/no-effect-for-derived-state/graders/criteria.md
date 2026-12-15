---
type: llm
---

PASS if the filtered list is computed during render from `products` and the input value, with no `useEffect`, and the component is a named `function` declaration.

FAIL if the filtered list is held in `useState` and updated from a `useEffect`, if any `useEffect`, `useLayoutEffect` or `useInsertionEffect` appears, or if `products` is copied into state.
