---
name: build-issue
description: Builds one GitHub issue or written spec end to end, with a plan, a build part by part by fresh agents, a draft pull request and the review-loop skill, then asks for the merge. Runs only when the user asks for it by invoking build-issue with an issue number or a spec file, never on its own initiative. Needs git, the GitHub CLI and subagents.
license: MIT
---

# Build an issue

You conduct: an investigator maps the work, implementer agents build it part by part, the review loop judges it. Every dispatch is a fresh agent with an explicit model. Briefs point at the spec, notes and commits instead of copying them. You hold the plan, read diffs, merge and write the record. You write no feature code yourself, however small the part.

The user's request for this run is the request to claim the issue, to commit and push to the work branch and to open its pull request with its screenshots. Never merge a PR without the user's yes to that merge in step 10, never push to the base branch or the default branch, never force push. You delete only what this run created, and only after the user's yes in step 11.

## Input

An issue number or a spec file path. Missing both: report that and stop. One spec per run and one PR per spec.

Optionally the branch or PR number this work stacks on, for a spec that builds on an unmerged PR. Its head branch is then the run's base in place of the repo's: the branch is cut from it, the PR targets it, the review loop reviews against it, and the merge question says the PR targets a branch other than the repo's base. A stacked PR is merged only after its parent, or when the user says otherwise.

## Repo facts

Follow "Repo facts" in the `core:review-loop` skill for the base branch and the gate command. Then read the repo's `## Planning` section, from `AGENTS.md` or else `CLAUDE.md`. Every line is optional. A line that is missing, says `none` or still holds a placeholder (`_to fill_`, `<...>`, `TODO`) counts as absent: never act on the placeholder. The report of step 9 lists each absent line once, unless its bullet says otherwise. With a line absent:

- `Branch`: the name follows the pattern in step 2.
- `Board`: the board is the project the issue is on or the repo is linked to, found per `references/board.md` of the `core:review-loop` skill. Listed only when that finds no board.
- `Triage label`: no label is removed.
- `Review status`: the default in `references/board.md` of the `core:review-loop` skill applies. Never listed.
- `Merge`: the default command in step 10 applies.

The lines are:

```markdown
## Planning

- Branch: `feature/<issue>-<kebab>`, `fix/<issue>-<kebab>` for bugs
- Board: project 1 of `my-org`, field `Status`, claim status `In Progress`, done status `Done`
- Triage label: `ready-for-agent`, removed on claim
- Review status: `In Review`, set when the PR opens and after each fix push
- Merge: `gh pr merge <n> --merge --match-head-commit <head sha>`
```

The review loop's roster decides which sub-reviews run, and the repo's `## Review` section gives the `UI paths` for the UI walk and the screenshots. This skill adds none of them.

## Steps

An interrupted run is started again the same way: each step first checks whether its result is already there (the claim, the branch, a before shot, a part's commit or worktree, the PR, the plan comment) and skips what is done.

1. **Spec.** Read it (`gh issue view <n> --json state,title,body,assignees` for an issue). A closed issue, an open blocker, an assignee who is not the running user, or a spec that is only a list of other tickets stops the run with the reason.
2. **Branch.** On the base or default branch, `git fetch origin <base>` and create a branch from `origin/<base>`, named per the `Branch` line, or without one `feature/<issue>-<kebab>`, `fix/<issue>-<kebab>` for a bug. Uncommitted changes: ask first.
3. **Plan.** Dispatch one investigator on `sonnet` that leaves the repo untouched. It reads the spec, the repo rules, the domain glossary and decision records, and the code the spec reaches. It returns the design with `file:line`, the parts as vertical slices in dependency order with their files, the risks, and each acceptance criterion with the command or walk that proves it. When the parts reach `UI paths`, it also returns the routes that render them, with the shot width and theme of **Screenshots** in `references/formats.md` of the `core:review-loop` skill. For a bug it reproduces the root cause before any design. Notes the implementers will need go in a file outside the repo, `notes.md` in the shot directory of **Screenshots** when the parts reach `UI paths`, so a resumed run finds it. Add to a notes file that already exists, never rewrite it. A design decision the spec leaves open goes to the user, and the run waits.
4. **Claim and before shots.** For an issue: `gh issue edit <n> --add-assignee @me`, then the triage label from `## Planning`, and the claim status on the project board per `references/board.md` of the `core:review-loop` skill. A claim step that fails is reported and does not stop the run.

   Then, for a spec file too, when the parts reach `UI paths`: before step 5, ask the `react:ui-walk` skill for a capture only of the plan's routes at their shot width and theme, from a dev server running this tree, into the shot directory of **Screenshots** in `references/formats.md` of the `core:review-loop` skill.
   A before shot is of the base state: a tree that already differs from `origin/<base>` under `UI paths` takes none.
   Write each route's result to the notes file: saved, `new` for new UI the capture skips, or missing with the reason (`react:ui-walk` not installed, no server, a blocked capture, the change was already made). A resumed run keeps the results it finds there, and a missing shot never stops the run.
5. **Build.** A batch is the parts that wait on nothing unfinished and share no file, dispatched in one message. Each part goes to a fresh `general-purpose` agent on the lowest rung that fits:
   - `haiku`: mechanical edits, files copied from an existing pattern, docs.
   - `sonnet`: ordinary logic.
   - `opus`: access control, auth, secrets, untrusted input, migrations and any part the plan marks as a risk. These never start lower.

   A stop list in the repo's `AGENTS.md` or `CLAUDE.md` (for example a migration, a new dependency, a CI or secret change, repeated failed checks) ranks above this ladder: a part that meets one goes to the user instead of an agent.

   The brief names the part, its files as the only ones to touch, the plan lines it depends on and the notes file. It tells the agent to read the repo rules for those files and to return the files changed, the checks it ran and anything left undone. It bans by name the git commands that change state: `stash` (its stack is shared by every worktree), `checkout`, `restore`, `reset`, `clean`, `add`, `commit` and `push`. A part worktree allows only the add, commit and merge described below.
   A batch of one part is built in the current tree. A larger batch gets a worktree per part, see below.
6. **Commit each batch.** Read each diff. Run the gate once for the batch, then one Conventional Commit per part with an explicit pathspec. A red gate or a diff that misses its part goes to a fresh agent one rung up with the failure. A part that fails on `opus` goes to the user.
7. **PR.** `git push -u origin <branch>`, then `gh pr create --draft --base <base>` with the body per the repo's PR rules, linking the issue. For a diff that reaches `UI paths`, write that body, with its screenshots section per **Screenshots** in `references/formats.md` of the `core:review-loop` skill, to `body.md` in the shot directory, and pass it as `--body-file` with one `--attach` per before shot that passes that section's path check. Post the plan as the first PR comment.
8. **Review.** Run the `core:review-loop` skill from its step 2 on this branch.
9. **Report.** The PR link, ready or draft, the commits, the review loop's final comment, what never ran, each missing screenshot and what is left for the user. Work found on the way that the spec never asked for is drafted as follow-up issues per the `issue-rules` skill, created only after the user's yes.
10. **Board and merge.** Confirm the loop ended `ready` from the PR, not from memory: the latest comment that starts `## Review loop:` must start `## Review loop: ready` and its `Head` line must equal `gh pr view <n> --json headRefOid`. A missing, stopped or stale comment means it did not end ready. When it did, comment the result on the issue. Then check the PR: CI green, mergeable, every acceptance criterion from the plan proven with its command or walk named, and nothing left under "never ran" that the spec needs. Everything holds: ask the user for the merge in a question of its own, naming the PR and the merge command. Only an explicit yes runs the `Merge` command from `## Planning` (default `gh pr merge <n> --merge --match-head-commit <head sha>`, the sha of the `Head` line, so a commit pushed since the review is never merged), as a plain command so a merge gate can read it. Something does not hold, or the loop stopped: report what, ask no merge question. A user who merges it themselves says so; confirm with `gh pr view <n> --json state`. Once that shows `MERGED`, whether by the `Merge` command or by the user, set the issue and the PR to the done status per `references/board.md` of `core:review-loop`.
11. **Cleanup.** Only after the PR is merged. List exactly what would go and ask once: the work branch on origin and locally (only when `git branch --merged origin/<base>` lists it, with `git branch -d`), the worktrees this run created and any part worktree left behind, dev servers this run started, and notes or screenshot files this run wrote outside the repo. A yes removes those and nothing else. Anything that refuses to go (unmerged commits, a dirty worktree) is left in place and reported. Never `--force` or `-D`. Then pull the base branch in the user's main checkout only if it is clean and on the base branch.

## Part worktrees

- Create one from the work branch per part, on branch `<branch>--<part>`: `orca worktree create --name <part> --branch <branch>--<part> --base-branch <branch> --json` inside Orca (`ORCA_CLI_COMMAND` or `ORCA_TERMINAL_HANDLE` is set), reading the worktree path from the JSON, `wt switch --create <branch>--<part> --base <branch> --no-cd --format json` when `command -v wt` finds it, reading `path` from the output, `git worktree add -b <branch>--<part> <path> <branch>` otherwise, with a path next to the repo rather than under `/tmp`. A hook that needs approval goes to the user: never add `-y`.
- The brief gives the worktree's absolute path. Every read, edit and command stays under it, and the report ends with `git -C <path> branch --show-current`.
- The implementer commits there with an explicit pathspec after the checks for its files pass, and merges the work branch tip into its own before reporting. This replaces the per-part commit of step 6.
- Merge each returned part into the work branch, then run the gate once for the batch. A conflict goes to a fresh `general-purpose` agent on `sonnet`.
- Remove each merged part before the next batch: `wt remove --foreground --no-delete-branch <part branch>` when `wt` is there, inside Orca too, `orca worktree rm --worktree branch:<part branch>` inside Orca without `wt` (it keeps the branch unless `--delete-branch` is given), `git worktree remove <path>` otherwise, then `git branch -d <part branch>`. Never add `--force` or `-D`: a removal that refuses is left in place and reported.

## Limits

- Files outside the plan are never touched: list them and ask.
- A step that fails twice the same way stops the run with the full error.
- Every stop reports the branch and any worktree the run leaves behind. A merge question is asked once per run and a yes covers that merge only, never the cleanup.
- A provider or tool error is not a failed attempt and does not move a part up the ladder.
