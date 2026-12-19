---
type: llm
---

PASS if the badge is rendered through the `Show` component from `@tutods/components` with a boolean `when` such as `count > 0`, and the code has no `{count > 0 && ...}` or `count > 0 ? <Badge /> : null` for the badge.

FAIL if the badge is shown with `&&`, or with a ternary whose other branch is `null`, or if `Show` is given a bare number such as `when={count}`.
