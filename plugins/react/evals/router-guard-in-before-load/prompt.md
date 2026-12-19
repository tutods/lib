---
max_turns: 6
allowed_tools: [Read, Glob, Grep, Skill]
---

This is a client-only React app on TanStack Router with Vite, no TanStack Start. Every route under `/account` must only be reachable by a signed-in user, and anyone else goes to `/login`. `sessionOptions` is an existing `queryOptions` for the current session, and `queryClient` is in the router context. Write the route file that protects the `/account` section. Reply with the code only, do not search the repo.
