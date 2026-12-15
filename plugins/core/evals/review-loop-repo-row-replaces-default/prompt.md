---
max_turns: 8
allowed_tools: [Read, Glob, Grep, Skill]
---

Using the review-loop skill rules: the `react`, `nestjs` and `ponytail` plugins are installed, `payload` is not. The repo's `## Review` table has one row: paths `apps/cms/**`, skills `react:react-components`, required `yes`. The diff changes `apps/web/src/button.tsx` and nothing else. Which extra sub-review rows apply to this diff, and with which skills? Answer in three sentences at most.
