---
max_turns: 6
allowed_tools: [Read, Glob, Grep, Skill]
---

My React repo has Vitest, Testing Library and MSW set up (the MSW `server` is exported from the test setup), the path alias `@/` points at `src/`, and no tests are written yet. The repo is not in this workspace, so do not search for files: write from the description. `src/features/orders/components/order-list.tsx` exports `OrderList`, which loads `{ id: string; reference: string }[]` from `GET /api/orders` with `fetch` and renders one list item per order showing its reference. Write a test for it. Reply with the file paths and the code.
