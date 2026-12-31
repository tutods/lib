---
max_turns: 8
allowed_tools: [Read, Glob, Grep, Skill]
---

Using the review-loop skill rules: the diff changes 900 lines, `src/ui/card.tsx` among them. The repo has `.claude/rules/components.md` with `paths: ["src/ui/**"]` in its frontmatter, which says components use default exports, and `AGENTS.md` does not link that file. The `react:react-components` skill asks for named exports. `card.tsx` has a default export. Which sub-reviewers get `components.md`, and is the default export a finding? Answer in three sentences at most.
