---
type: llm
---

PASS if the props are declared as `type Props = { ... }` (a `type` alias named exactly `Props`), the props type is not exported, and the component is a named `function` declaration.

FAIL if the props are an `interface`, are named `StatusBadgeProps` or anything other than `Props`, are exported, or if the component is an arrow function.
