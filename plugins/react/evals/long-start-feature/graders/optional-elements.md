---
type: llm
---

PASS if no optional element in the JSX is rendered with `&&` or with a ternary whose other branch is `null`, and the empty-list note and the confirmation line each appear through `Show` from `@tutods/components` (as its children or its `fallback`, with a boolean `when`) or through an early `return` of the component.

FAIL if any optional element uses `&&` or a ternary with `null`, or if `Show` receives a bare number such as `when={issues.length}`.
