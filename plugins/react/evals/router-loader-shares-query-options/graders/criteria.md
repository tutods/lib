---
type: llm
---

PASS if the loader calls `context.queryClient.ensureQueryData` (or `prefetchQuery`) with the imported `customerListOptions`, so the loader and the hook share one cache entry.

FAIL if the loader writes its own `queryKey` and `queryFn`, calls the API client directly, or does not warm the query cache at all.
