---
type: llm
---

PASS if the `rooms` array sets `admin.components.RowLabel` to a path string, and the component shows the room's name, or the row number counted from 1 when the name is empty. With `useRowLabel` that means adding 1 to `rowNumber`.

FAIL if there is no `RowLabel`, if the component has no numbered fallback, or if it prints the `rowNumber` from `useRowLabel` without adding 1.
