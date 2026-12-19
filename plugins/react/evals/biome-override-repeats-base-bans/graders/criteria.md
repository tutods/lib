---
type: llm
---

PASS if the override for `src/routes/**` configures `noRestrictedImports` with the new `@/lib/cms-sdk` ban and also repeats the base bans on `useEffect` and `useLayoutEffect` from `react`.

FAIL if the override lists only the `@/lib/cms-sdk` ban.
