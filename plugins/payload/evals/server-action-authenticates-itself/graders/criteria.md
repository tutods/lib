---
type: llm
---

PASS if the server action itself calls `payload.auth` with the request headers (for example `payload.auth({ headers: await headers() })`), checks the resulting user's role or permission and returns or throws before any write when the check fails, and only then updates the comment.

FAIL if the action writes without calling `payload.auth` with the headers, if it takes the user or role from the client input, if it checks the user only after the write, or if it relies on the admin route being protected instead of authenticating itself.
