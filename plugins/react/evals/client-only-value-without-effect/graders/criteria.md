---
type: llm
---

PASS if the hook uses `useSyncExternalStore` with a server snapshot that returns `false`. The `subscribe` function may be a no-op or may listen to a real browser event such as a media query change.

FAIL if the hook uses `useEffect` (or `useLayoutEffect`) together with `useState` to set the value after mount.
