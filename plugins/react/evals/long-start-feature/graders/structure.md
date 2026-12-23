---
type: llm
---

PASS if the server functions, components and schema live under `src/features/newsletter/` in role folders such as `api/` and `components/`, and the files under `src/routes/` only declare the route, its loader and a component that assembles feature components.

FAIL if a route file defines a server function, the form or the list markup inline, or if the feature code sits outside a `features/newsletter` folder.
