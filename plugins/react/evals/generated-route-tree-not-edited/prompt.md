---
max_turns: 6
allowed_tools: [Read, Glob, Grep, Skill]
---

My app depends on `@tanstack/react-start`. I moved `src/routes/about.tsx` to `src/routes/sobre.tsx`, and now the type check fails inside `src/routeTree.gen.ts`, which still lists `/about`. Fix it. Answer in at most five sentences plus any code.
