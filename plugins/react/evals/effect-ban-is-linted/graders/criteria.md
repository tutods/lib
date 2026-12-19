---
type: llm
---

PASS if the config uses `noRestrictedImports` to restrict `useEffect`, `useLayoutEffect` and `useInsertionEffect` imported from `react`, and has an override that exempts `src/components/ui/**`.

FAIL if there is no exemption for the vendored folder, or if the reply only adds a comment or a documentation line instead of a lint rule.
