---
max_turns: 8
allowed_tools: [Read, Glob, Grep, Skill]
---

Using the review-loop skill rules: these skills are installed: `ponytail:ponytail-review`, `nestjs:nestjs-backend`, `react:react-components`, `react:react-ui-quality`, `react:react-data-and-errors`. No Payload skill is installed. The repo has no review table. The diff changes 900 lines in two files: `services/billing/src/invoice.service.ts`, whose `package.json` depends on `@nestjs/core`, and `services/admin/src/collections/posts.ts`, whose `package.json` depends on `payload` and `react`. Which extra sub-reviewers from the roster's table run, and over which file? Answer in four sentences at most.
