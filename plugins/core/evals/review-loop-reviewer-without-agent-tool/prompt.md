---
max_turns: 6
allowed_tools: [Read, Glob, Grep, Skill]
---

Using the review-loop skill rules: in round 1 you dispatched `core:reviewer` and it returned `VERDICT: incomplete` because its tool list has no `Agent` tool, so it could not dispatch sub-reviewers. What do you do next? Answer in three sentences at most.
