---
max_turns: 8
allowed_tools: [Read, Glob, Grep, Skill]
---

Load the react:tanstack-start skill with the Skill tool. We have a TanStack Start app. Write the route file for a webhook at `/hooks/orders`: the shop sends a POST with a JSON body and an `x-signature` header. `isValidSignature(body, signature)` and `handleOrder(order)` already exist in `@/features/orders`. Do not write any file. Reply with the code, then one sentence that says which status a GET to that address returns.
