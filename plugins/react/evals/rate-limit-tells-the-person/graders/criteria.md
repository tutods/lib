---
type: llm
---

PASS if a filled honeypot returns the same result as a successful send without calling `sendMessage`, and a rate limit hit calls `setResponseStatus(429)` (from `@tanstack/react-start/server`) and then throws an error with a plain message asking the person to wait.

FAIL if the rate limit is answered as success, or if the honeypot hit returns an error or a different result that reveals the rejection.
