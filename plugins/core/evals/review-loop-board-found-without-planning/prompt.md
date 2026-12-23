---
max_turns: 8
allowed_tools: [Read, Glob, Grep, Skill]
---

Using the review-loop skill rules: the repo's `AGENTS.md` has a `## Review` section but no `## Planning` section. Issue #42 sits on one GitHub project whose `Status` field has the options `Ready`, `In Progress`, `In Review` and `Done`. The PR for #42 is opened at step 2, and later a fix round runs and its commit is pushed. Does the board move, and which status do the issue and the PR show at each of those points? Answer in four sentences at most.
