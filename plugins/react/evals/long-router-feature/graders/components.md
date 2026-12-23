---
type: llm
---

PASS if every component is a named `function` declaration, no effect hook is used, the match count line is rendered through `Show` from `@tutods/components` with a boolean `when`, and the feature code lives under `src/features/invoices/`.

FAIL if a component is an arrow function assigned to a `const`, an effect hook appears, the count line uses `&&` or a ternary with `null`, or `Show` receives a bare number.
