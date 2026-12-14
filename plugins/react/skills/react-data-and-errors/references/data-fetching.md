# Data fetching

- A request function takes plain arguments, performs the call and returns typed data.
- One file per request in the feature's request folder.
- Configure the HTTP client or SDK once and import that instance.
- Show a skeleton that matches the loaded layout rather than a generic spinner.
- Secondary content below the fold does not block the main content: stream it or load it behind its own `Suspense` boundary.
- A failed secondary load degrades to a short notice, not a failed page. A read that is allowed to fail uses `Promise.allSettled`.
- Components and routes never import the raw data client. A request function or a cached fetcher wraps it, and a response is parsed with a schema at that boundary.
- An optimistic update rolls back on failure and says so in a `role="status"` region.
- Allow one in-flight mutation per control.
