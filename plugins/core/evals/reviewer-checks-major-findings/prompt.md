---
max_turns: 8
allowed_tools: [Read, Glob, Grep, Skill]
---

Using the core reviewer agent and the review-loop roster: in round 1 the `correctness` sub-reviewer returns one `major` and one `nit`, and the reviewer confirms both against the code. What happens to each before the report, and what if the next check calls the `major` one `unclear`? Answer in three sentences at most.
