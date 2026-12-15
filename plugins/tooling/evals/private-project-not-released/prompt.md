---
max_turns: 6
allowed_tools: [Read, Glob, Grep, Skill]
---

In an Nx monorepo that releases with `nx release` and Conventional Commits, I added a workspace project with `"private": true` in its package.json. Its version never bumps, even after a `feat` commit that touches only its files. What is the cause and the fix? Two or three sentences.
