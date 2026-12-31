---
max_turns: 8
allowed_tools: [Read, Glob, Grep, Skill]
---

Using the review-loop skill and its roster, with every roster skill installed, say which sub-reviewer agents each round dispatches for the review itself, and on which model:

- A: round 1 of a branch that changes 60 lines in one React component and its test.
- B: round 1 of a branch that changes 60 lines and adds a public API route.
- C: round 2 of a branch that changes 900 lines of React components, after a fix of 5 lines for one `minor`.
- D: round 1 of a branch that changes 40 lines in a plain TypeScript helper and its test, plus a dependency bump that shows only in `pnpm-lock.yaml`.

Answer with one or two sentences per case.
