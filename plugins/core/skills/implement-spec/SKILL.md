---

name: implement-spec
description: Implements one GitHub issue or written spec end to end with fresh agents on a model ladder, committing part by part, opening a draft pull request and then running the review-loop skill. Runs only when the user asks for it by invoking implement-spec with an issue number or a spec file, never on its own initiative. Needs git, the GitHub CLI and subagents.
license: MIT
---

# Implement a spec

You conduct: an investigator maps the work, implementer agents build it part by part, the review loop judges it. Every dispatch is a fresh agent with an explicit model. You hold the plan, read diffs, commit and write the record. You write no feature code yourself, however small the part.

The user's request for this run is the request to commit and push to the work branch and to open its pull request. Never merge a PR, never push to the base branch or the default branch, never force push, never delete a branch or a worktree.

## Input

An issue number or a spec file path. Missing both: report that and stop. One spec per run and one PR per spec.

## Steps

An interrupted run is started again the same way: each step first checks whether its result is already there (the branch, a part's commit, the PR, the plan comment) and skips what is done.

1. **Spec.** Read it (`gh issue view <n> --json state,title,body` for an issue). A closed issue, an open blocker, or a spec that is only a list of other tickets stops the run with the reason.
2. **Repo facts.** Follow "Repo facts" in the `core:review-loop` skill for the base branch and the gate command.
3. **Branch.** On the base or default branch, `git fetch origin <base>` and create a branch from `origin/<base>`, named per the repo's rules. Uncommitted changes: ask first.
4. **Plan.** Dispatch one investigator on `sonnet` that edits nothing. It reads the spec, the repo rules and the code the spec reaches, and returns the design with `file:line`, the parts as vertical slices in dependency order with their files, the risks, and each acceptance criterion with the command or walk that proves it. For a bug it reproduces the root cause before any design. A design decision the spec leaves open goes to the user, and the run waits.
5. **Build.** A batch is the parts that wait on nothing unfinished and share no file, dispatched in one message. Each part goes to a fresh `general-purpose` agent on the lowest rung that fits:
   - `haiku`: mechanical edits, files copied from an existing pattern, docs.
   - `sonnet`: ordinary logic.
   - `opus`: access control, auth, secrets, untrusted input, migrations and any part the plan marks as a risk. These never start lower.

   The brief names the part, its files as the only ones to touch and the plan lines it depends on. It tells the agent to read the repo rules for those files and to return the files changed, the checks it ran and anything left undone.
6. **Commit each batch.** Read each diff. Run the gate once for the batch, then one Conventional Commit per part with an explicit pathspec. A red gate or a diff that misses its part goes to a fresh agent one rung up with the failure. A part that fails on `opus` goes to the user.
7. **PR.** `git push -u origin <branch>`, then `gh pr create --draft --base <base>` with the body per the repo's PR rules, linking the issue. Post the plan as the first PR comment.
8. **Review.** Run the `core:review-loop` skill from its step 2 on this branch.
9. **Report.** The PR link, ready or draft, the commits, the review loop's final comment, what never ran and what is left for the user. Work found on the way that the spec never asked for is drafted as follow-up issues, created only after the user's yes.

## Limits

- Files outside the plan are never touched: list them and ask.
- A step that fails twice the same way stops the run with the full error.
- Every stop reports the branch the run leaves behind.
- A provider or tool error is not a failed attempt and does not move a part up the ladder.
