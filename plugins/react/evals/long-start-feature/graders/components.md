---
type: llm
---

PASS if every component is a named `function` declaration, no file calls `useEffect` or `useLayoutEffect`, and the data comes from the route loader.

FAIL if a component is an arrow function assigned to a `const`, if any effect hook is used, or if a component fetches its own data.
