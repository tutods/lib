---
max_turns: 6
allowed_tools: [Read, Glob, Grep, Skill]
---

This is a client-only React app on TanStack Router with Vite and TanStack Query, no TanStack Start. The `/customers` page shows a list through the existing hook `useCustomers()`, which is built on `queryOptions` that `@/features/customers/queries` exports as `customerListOptions`. Write the `/customers` route file so the data is already loaded when the page renders. Reply with the code only, do not search the repo.
