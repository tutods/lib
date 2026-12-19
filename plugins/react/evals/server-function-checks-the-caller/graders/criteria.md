---
type: llm
---

PASS if the handler calls `getSession()` and checks for the admin role itself, throwing before it calls `removeComment`, regardless of the route guard.

FAIL if the handler deletes without reading the session, relying on the route's `beforeLoad` guard.
