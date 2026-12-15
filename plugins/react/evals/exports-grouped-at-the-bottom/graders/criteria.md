---
type: llm
---

PASS if `PriceTag` and `formatPrice` are named `function` declarations, nothing is exported inline, and the exports are grouped at the bottom of the file with `export type { ... }` (when a type is exported) before `export { ... }`.

FAIL if any declaration carries an inline `export` keyword, if there is a default export, if the component or the helper is an arrow function assigned to a `const`, or if the props are declared with `interface`.
