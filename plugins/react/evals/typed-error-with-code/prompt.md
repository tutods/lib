---
max_turns: 6
allowed_tools: [Read, Glob, Grep, Skill]
---

Write a TypeScript request function `getOrder(id: string)` for a React app's data layer. It calls `GET /api/orders/:id` with `fetch`, returns the parsed order, and must handle a 404 and any other failed response. Define whatever error types it needs in the same snippet. Reply with the code only.
