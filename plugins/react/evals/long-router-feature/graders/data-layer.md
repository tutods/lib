---
type: llm
---

PASS if the request and its `queryOptions` live in the feature's `api/` folder with no React import, the `useQuery` or `useSuspenseQuery` wrapper lives in the feature's `hooks/` folder, and the route `loader` calls `context.queryClient.ensureQueryData` with the same `queryOptions` the hook uses.

FAIL if a component calls `fetch` or `apiFetch` directly, if data is loaded in an effect, if the loader and the hook build two different query keys, or if the hook and the request sit in one file.
