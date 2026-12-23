---
type: llm
---

PASS if object shapes use `type` and never `interface`, there is no `any`, no `as` cast other than `as const` lacks a reason comment, there is no default export, and each component or helper file ends with one grouped `export { ... }` statement.

FAIL if an `interface` is declared, `any` appears, a cast has no reason, a default export is used, or components are exported inline with `export function`. Ignore `export const Route` in route files.
