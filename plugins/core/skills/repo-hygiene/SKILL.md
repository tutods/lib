---

name: repo-hygiene
description: Rules for config, tooling, docs and reverts in any repo. Use when changing build tooling or config, reverting work, writing docs or decision records, naming something new, or choosing where a rule should live.
license: MIT
---

# Repo hygiene

## Tooling and config

- Never swap build tooling or framework infrastructure as a side effect of another task.
- A config change is not done while a contradicting rule lives. Find and remove the rule that blocks the new behavior instead of adding a second rule beside it.
- A convention a pattern can detect gets a check in the gate: a lint rule first, a script when the linter has none. Only what a reader must judge stays a review item.
- Check the official docs for fast-moving libraries before relying on memory.
- Do not hand-bump a version a bot (Renovate, Dependabot) owns unless asked.
- Run the package manager's audit when dependencies change. An accepted advisory is recorded with the reason, the owner and what triggers a second look.
- Pin or override a transitive package only for a reason recorded beside the pin or in the commit, such as an advisory or a regression in a newer version in range.

## Reverts

A revert is complete: files, dependencies, tools and the work that depended on them. Check `git status` after.

## Names

No new name for what an existing name covers. Search the repo for the concept first.

## Docs

- No stale counts ("12 skills") that the next change breaks.
- Never hard-wrap prose. One paragraph is one line.
- A decision doc is bullets under a page, not an essay.
- Do not add a README, CHANGELOG or docstring nobody asked for.

## Where rules live

Project rules live in the project's own `AGENTS.md` or `CLAUDE.md` and `.claude/`. Machine-wide rules never carry project detail, and a shared plugin never carries one project's domain.
