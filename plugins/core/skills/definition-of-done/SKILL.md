---

name: definition-of-done
description: What counts as done, and how to report evidence. Use before saying work is complete, fixed or verified, when a bug report needs a root cause, or when a change risks touching files outside the task.
license: MIT
---

# Definition of done

## Done means checked

- Done is typecheck, lint and the repo's tests passing. Name which ran, with the command. A repo without a test stack stays without one unless the user asks: it is verified by typecheck, lint, build and a manual check, and a review of it does not report missing tests.
- "Should work" is not a result. An untested theory is labeled as one.
- A check that could not run is listed as not run, with the reason. It is never counted as a pass.
- Report tests that did not run or were skipped apart from passed and failed. A job that stopped during setup (install, seed, server start) ran no tests, whatever color it shows.
- The repo's own `AGENTS.md` or `CLAUDE.md` names its commands. Use those.

## Bugs

- Reproduce the symptom before naming a cause.
- Fix the root cause once, where all callers route through, not at the one call the report names. Grep every caller first.
- Where the repo has tests, see the fix's test fail without the fix and pass with it. A failing run from before the fix counts.

## Evidence

- Cite `file:line` read in this session, never from memory.
- Read the surrounding code before editing it.
- A claim about how a library behaves, in a comment, a doc or a finding, is checked against the installed version or marked unverified.

## Scope

- Touch only files the task or the approved plan names. An extra file is listed and asked about, not edited.
- Smallest diff that works. No drive-by refactors.
- When something breaks, run `git status` and `git diff` first, show the diff, and offer a revert before trying a second fix.
- The same failure twice means stop and ask.
