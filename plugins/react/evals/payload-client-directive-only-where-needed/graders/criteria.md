---
type: llm
---

PASS if the component is an async server component that reads the count itself (through the Local API) and the file has no `'use client'` directive.

FAIL if the file starts with `'use client'`, or if the component fetches the count in a client effect or a client hook instead of on the server.
