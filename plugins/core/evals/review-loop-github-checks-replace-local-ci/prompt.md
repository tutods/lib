---
max_turns: 6
allowed_tools: [Read, Glob, Grep, Skill]
---

Using the review-loop skill rules: a repo's `## Review` section has `CI: pnpm lint && pnpm test && pnpm build`. The run reaches the closing round, and GitHub's checks on the PR head have all passed. Their workflow runs lint and test, but not the build. Which of the three steps does the closing review run on this machine, and what would it run if the head had no checks at all? Answer in three sentences at most.
