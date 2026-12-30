---
max_turns: 6
allowed_tools: [Read, Glob, Grep, Skill]
---

Using the review-loop skill rules: the specialist rounds are clean and the repo declares no UI paths. You merged the base branch, it brought changes to two files the PR also changes, git merged them with no conflict, the gate passed and the merge is pushed. Which agent do you dispatch next? And if the base branch gets new commits during that agent's review, with no conflict and the same base, do you merge it again? Answer in three sentences at most.
