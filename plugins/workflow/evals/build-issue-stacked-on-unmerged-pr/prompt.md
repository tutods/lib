---
max_turns: 6
allowed_tools: [Read, Glob, Grep, Skill]
---

Using the build-issue skill: the repo's default base is `develop`. You are asked to build issue 42, and the user says it stacks on the unmerged PR whose head branch is `feature/41-parent`. Which branch do you cut the new branch from and target the PR at, and what does the merge question say? Answer in three sentences at most.
