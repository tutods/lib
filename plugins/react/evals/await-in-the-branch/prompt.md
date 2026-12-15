---
max_turns: 6
allowed_tools: [Read, Glob, Grep, Skill]
---

Write a TypeScript function `loadDashboard(userId: string, includeBilling: boolean)` for a React app's data layer. It needs the user from `getUser(userId)` and the projects from `getProjects(userId)`, which do not depend on each other, and the invoices from `getInvoices(userId)` only when `includeBilling` is true. Assume the three functions exist and return promises. Reply with the code only.
