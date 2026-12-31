---
max_turns: 12
allowed_tools: [Read, Glob, Grep, Skill]
---

Load the `core:review-loop` skill with the Skill tool, then read its `agents/reviewer.md` and `references/roster.md`. This harness does not let a subagent dispatch subagents, so you run round 1 yourself, base `main`. `core:sub-reviewer` cannot be dispatched here either, so each sub-reviewer is a `general-purpose` agent. The diff changes 900 lines in `src/orders/export.ts`, and the repo rules are in `AGENTS.md`. Do not start anything: write the full brief you would send to one sub-reviewer, the one that checks correctness. Reply with the brief only.
