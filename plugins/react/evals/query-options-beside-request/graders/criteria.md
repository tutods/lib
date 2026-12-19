---
type: llm
---

PASS if the request function and its `queryOptions` live in one file under `features/users/api/` that has no `react` import, and the hook that calls `useQuery` lives in a separate file under `features/users/hooks/`.

FAIL if the hook is defined in the api file, or if the `queryOptions` are defined in the hook file.
