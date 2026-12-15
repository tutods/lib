# Data fetching

- A request function takes plain arguments, performs the call and returns typed data.
- One request per file, or one `api.ts` per feature where the repo uses that layout, in the feature's request location.
- Configure the HTTP client or SDK once and import that instance.
- Check a cheap synchronous condition before awaiting anything. An `await` sits inside the branch that uses its value, not above an early return.
- When one request does not need another's result, start both before the first `await`, then await them. Sequential awaits on independent work are a waterfall.
- Show a skeleton that matches the loaded layout rather than a generic spinner.
- Secondary content below the fold does not block the main content: stream it or load it behind its own `Suspense` boundary.
- A failed secondary load degrades to a short notice, not a failed page. A read that is allowed to fail uses `Promise.allSettled`.
- Parse a response with a schema at the request boundary.
- An optimistic update rolls back on failure and says so in a `role="status"` region.
- Allow one in-flight mutation per control.
- Where the framework gives you a promise, read it with `use()` under `Suspense` instead of copying it into state. See [react-19.md](../../react-components/references/react-19.md).
