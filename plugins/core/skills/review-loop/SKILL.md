---

name: review-loop
description: Takes a feature branch from written code to ready for a human, with a draft pull request, review rounds by fresh agents with pushed fixes, an optional UI walk and a closing review, recorded as PR comments. Runs only when the user asks for it, by invoking review-loop or build-issue, never on its own initiative. Needs git, the GitHub CLI and subagents.
license: MIT
---

# Review loop

You conduct: `core:reviewer` agents find, implementer agents fix, a `core:closing-reviewer` judges. Every dispatch is a fresh agent. You hold verdicts and write the record.

The user's request for this run is the request to commit and push to the feature branch, and to open its pull request with its screenshots. Nothing more: never merge a PR, never push to the base branch or the default branch, never force push, never skip hooks. Mark the PR ready for review only when the run ends `ready`.

**Every finding is settled before the run ends `ready`.** Settled means fixed in a commit that a later round reviewed, the closing round included, or dismissed with a written reason on the PR. A reason holds only when the finding is false against the code, with the line that shows it, or the fix would contradict a repo rule, the issue or spec, or a decision of the user, answers given in this run included. "Harmless" and "out of time" are not reasons. This covers `minor` the same as `blocker` and `major`. A `nit` first raised from fix round 4 on is the exception: it goes under **Follow-up** in that round's review and does not block `ready`, so polish on a fix cannot keep the loop going until the budget runs out.

## Repo facts

Read the `## Review` section of the repo's `AGENTS.md`, or of `CLAUDE.md` when `AGENTS.md` has none. This is its whole shape:

```markdown
## Review

- Base: `develop`
- Gate: `pnpm typecheck && pnpm lint && pnpm test`
- CI: `pnpm run ci`
- UI paths: `src/components/**`, `src/routes/**`
```

| Key      | Meaning                                            | When absent                      |
| -------- | -------------------------------------------------- | -------------------------------- |
| Base     | branch a new PR targets                            | the repo's default branch        |
| Gate     | typecheck, lint and tests, run before every commit | inferred, see below              |
| CI       | the full pipeline. The closing review takes each step from GitHub's checks on the PR head and runs locally only the steps they do not cover | the gate stands in for it |
| UI paths | a diff reaching them gets a UI walk (step 4)       | no UI walk, no screenshots       |
| No loop  | branch patterns the loop refuses, such as `hotfix/*` | every feature branch is reviewed |

Which skills review a diff is not a repo fact: [roster.md](references/roster.md) holds one table for every repo and says how a round finds the repo's own rules.

The repo's stop list, when its `AGENTS.md` or `CLAUDE.md` has one (a migration, a new dependency, a major version bump, a CI or secret change), is read too: it is the same list `build-issue` follows.

With no section, or none naming a `Gate`: infer the commands from the `package.json` scripts (typecheck, lint, test, and a `ci` script if there is one), state what you inferred and wait for the user's yes before step 1. With nothing to infer, ask for the commands.

## Steps

0. **Agents.** `core:reviewer` and `core:closing-reviewer` must both be in the list of agent types you can dispatch. When either is missing, stop and name it with the fix: install the `core` plugin from the `tutods` marketplace in this checkout's scope, then restart. Never stand in for it with a `general-purpose` agent, never run its definition file's instructions yourself and never skip the round. An agent that is there but has no `Agent` tool is another case, see step 1 of the loop.
1. **Branch.** Fix the run's base now. When this branch already has a PR (`gh pr view --json baseRefName`), its base is the run's base, whatever `Base` says: a stacked PR targets its parent's branch. Otherwise it is `Base`, or the branch the user named to stack on. Stop on the base branch, the default branch or a branch a `No loop` pattern matches, and say which. Run `git fetch origin <base>`. An empty `git diff origin/<base>...HEAD` stops with "nothing to review". Then `git merge-tree --write-tree HEAD origin/<base>`: a non-zero exit lists files that will conflict at step 5. Tell the user now and record them in the PR body; the merge itself waits for step 5, even when the base moves during steps 3 and 4. Uncommitted changes: show `git status --short` and ask whether they belong to this branch.
2. **PR.** `gh pr view --json number,isDraft,baseRefName`. With none, push the branch and open one with `gh pr create --draft --base <base>`, its body per the repo's PR rules and its pull request template when it has one, linking the issue it closes with `Closes #<n>`. Its screenshots follow **Screenshots** in [formats.md](references/formats.md), also when a body is rewritten to the template. With no issue known, ask the user for the number or for their word that the PR closes none. For a new or an existing PR, read [board.md](references/board.md) now and move the PR and its issue on the repo's project board at each point its **When to move** section lists, for the rest of the run. An existing PR whose body skips that template gets its body rewritten to it before the first round. An existing PR keeps its base, which is the run's base; tell the user when it differs from `Base`. A change to a file that steers the checks (`AGENTS.md`, `CLAUDE.md`, `.github/`, linter, type checker or hook config, `.claude/settings.json`) gets a justification in the PR body.
3. **Specialist rounds.** Run the loop below until it is done: a round is clean, or its only findings are nits and their fix is pushed.
4. **UI walk.** Only when `UI paths` is declared and `git diff --name-only origin/<base>...HEAD -- ':(glob)<pattern>'` lists a file. Otherwise record `UI walk not needed`. Run the `react:ui-walk` skill; when it is not installed, record `UI walk skipped: react:ui-walk not installed`, go on without stopping and list it under `Never ran`. Tell the walk to keep one PR comment per [formats.md](references/formats.md), created before it dispatches its first fixer and rewritten after every walk round. Give it the shot directory and the shot width and theme of **Screenshots** in the same file, and the routes of the blocks already in the PR body, spelled the same, on top of the ones step 1 of `react:ui-walk` maps from the diff. It asks the user questions, so this step is attended. When its fixers changed a file, run the gate, commit and push that as one round commit, and run step 3 again. A walk that stops with findings open ends the run `stopped: UI walk open`; one that is blocked or cut short ends it `stopped: UI walk not run`. Redo the walk when a later commit of yours changes a file of this PR under the UI paths; files the base merge brought in cleanly do not count, a conflict resolved by hand in one does. However this step ends, a redo or a skipped walk included, update the After parts of the PR body per **Screenshots** before going on, after any walk fix is pushed.
5. **Merge the base, once.** The merge comes after the rounds and the walk because the closing round reviews it: a merge alone never sends the run back to step 3.
   - Read the PR's `baseRefName` again first: when its parent merged, GitHub retargets a stacked PR to another branch, and that new base becomes the run's base.
   - `git fetch origin <base>`, then `git merge origin/<base> -m "chore: merge <base> into <branch>"`. Conflicts go to a fresh `general-purpose` agent on `sonnet`. Run the gate, a red one handled as in step 5 of the loop, then push.
   - Go to step 6. Two cases go back first: a new base changes the diff itself, so it runs steps 3 and 4 again, and a pending walk redo runs step 4.
   - Once merged, this step runs again only when the PR's base changed or `git merge-tree --write-tree HEAD origin/<base>`, after a fresh fetch, exits non-zero. A base that only moved ahead is left alone.
6. **Closing round.** Dispatch `core:closing-reviewer` with the PR number, base, gate and CI commands, and the sha of every base merge no closing round has read yet, with any commit that repaired its gate. Settle every finding fixed or dismissed since the last review that its report does not reopen, then post the report before anything else as one review with the closing body of [formats.md](references/formats.md), and each finding as its own comment, as in a round. `VERDICT: ready` goes to step 7. Otherwise every finding line goes through one fix round (steps 4 and 5 of the loop), then step 3 again, then step 4 again if the fix reached UI paths, step 5 only as its last bullet says, and a second closing round. A finding no change to the branch can settle (it needs production or a check by hand) goes to the user; record their answer as its dismissal reason and pass criterion and reason to the second closing round. A `not ready` from the second closing round ends the run `stopped: closing not ready`.
7. **Final comment.** After a `ready` verdict, check whether step 5 has to run again, as its last bullet says, with its fresh fetch and `merge-tree`. If so and a closing round is left, run step 5 and then that round. If so and both closing rounds are used, merge nothing: the run ends `stopped: base conflict` or `stopped: base changed`. Then run both queries of **Settling a finding** in [formats.md](references/formats.md), for threads and for PR comments whose first line carries an `R<n>.<k>` id; settle each finding fixed or dismissed since the last review that its report does not reopen and that is still unresolved or not hidden. Then post the final comment per [formats.md](references/formats.md). When the loop was started on its own and a board was found, both `Left for you` in that comment and the report to the user list moving the issue and the PR to the done status after the merge. A `ready` run then marks the draft ready for review with `gh pr ready <n>` and confirms it with `gh pr view <n> --json isDraft`: a loop that ended `ready` never leaves its PR a draft. A failure there is retried once, then reported as pending with the command for the user to run. On any `stopped` ending the PR stays a draft. Report to the user the PR link, the ending and what is left for them: the merge, the `Never ran` list, each `Missing:` screenshot and the follow-ups.

## The loop

1. Dispatch `core:reviewer` with the round number, base, gate command, the skills you can load among those in the table of [roster.md](references/roster.md) and in a table the repo still has, and the absolute path of this skill's [roster.md](references/roster.md). The round number is the next after the last round of any kind, specialist or closing. From round 2, add the earlier findings with the sub-reviewers that found each and the paths each fix touched, every dismissed finding with its reason and the head sha the last round of any kind reviewed. Round 1, a round with a base merge or a new base since that sha and any round after a fix for a `blocker` or `major` finding read the whole diff; the others read the fix delta since that sha, with the surrounding code. The reviewer cannot see a retarget, so when the base is new since that sha, say so. Which sub-reviewers a later round runs is under **Later rounds** in the roster. When your own gate passed on the current head, say so with the sha, so the reviewer does not run it again. The closing review always reads the whole diff blind.

   A harness that does not let a subagent dispatch subagents gets the reviewer back with `agents: 0 (inline)` or `VERDICT: incomplete` naming the missing `Agent` tool. Then run the round yourself: dispatch the sub-reviewers in one message from the briefs in [reviewer.md](../../agents/reviewer.md), run the gate, verify and merge as it says, and write the report in its format.
2. **Post the round** as one review per [formats.md](references/formats.md): a short body, and each finding as its own comment with problem and fix unchanged, a thread on its line or its file where GitHub allows one, a PR comment otherwise. From round 2, first settle every finding the reviewer's `fixed:` lines confirm and every dismissed one that the reviewer's report does not reopen, per **Settling a finding**. The review is on the PR before any implementer is dispatched and before any file changes: check with `gh pr view <n> --json reviews --jq '.reviews[-1].body'`. A fix is reported on its finding's comment by the next round, never in this one.
3. `VERDICT: clean`: the loop is done. Only `nit` findings: run steps 4 and 5, then the loop is done without another round, because the closing round reads the whole diff and checks those fixes. `incomplete` gets one fresh reviewer for the same round; incomplete again stops the run.
4. **Fix.** Check each finding's fix against the stop list first. A fix that meets an entry goes to the user, not to an agent, and waits for the answer: a yes is the go-ahead, a no is the dismissal reason, which the settled rule already accepts. Every other finding goes to an implementer, whose brief ends with: when the fix needs a change on the stop list, change nothing and return `stop-list: <entry>`; run no git command that changes state (`stash`, `checkout`, `restore`, `reset`, `clean`, `add`, `commit`, `push`), since other agents share this tree. Group findings by package or top-level folder and dispatch one fresh `general-purpose` agent per group in one message, on `sonnet`, or `opus` when the group holds a `blocker` or a finding spanning several files. It reads the repo rules for the files it edits, first confirms each finding against the code, since a reviewer can be wrong, then fixes the root cause in the smallest diff, and returns the files changed plus each finding it dismissed with a written reason. A fix that needs a design decision, weakens security or changes behaviour the user relies on is put to the user, and the run waits.
5. **Commit.** Run the gate. Then one Conventional Commit for the round with an explicit pathspec of the returned files. Push after every fix round, since a round's review and its finding comments attach to a commit that is on GitHub. Never squash or amend a commit that was pushed. A red gate goes once to a fresh implementer with the output; red twice stops the run. Never turn a gate green by weakening the check.
6. Repeat from 1, unless the round held only nits. A fix is done only when a fresh round, or the closing round for those nits, has reviewed it.

**Budget.** Five fix rounds and two closing rounds per run. A round whose only findings are nits counts too, which is why a late nit goes to Follow-up. Every fix round counts, whichever step sent the run back. Walk rounds, the commit of walk fixes and the base merge do not. When a sixth fix round is needed, stop: report the open findings and ask whether to continue.

## Ending `ready`

Check each against the PR, not from memory:

- the PR's current `baseRefName` is the base the run used and the one the final comment will record, and the branch merges into it without conflicts;
- the last specialist round is `clean` or held only nits fixed before the closing round, and the last closing round is `ready`;
- `git rev-parse HEAD` equals `gh pr view <n> --json headRefOid` (everything pushed), and no commit follows the closing round;
- no walk redo is pending;
- every finding of every round is settled on its own comment: its thread answered and resolved, or its PR comment updated and hidden as resolved; a walk finding is in the walk comment. The queries of **Settling a finding** in [formats.md](references/formats.md) return no unresolved thread and no visible PR comment whose first line carries an `R<n>.<k>` id.

Anything else ends `stopped: <reason>`. Every ending from step 3 on first brings the After parts of the PR body up to date per **Screenshots** in [formats.md](references/formats.md), then posts the final comment.

A repo can require this comment before an agent merges: see the header of the plugin's `hooks/merge-gate.py`. Set `CORE_MERGE_GATE_BRANCHES` in `.claude/settings.json`, for example `{"env": {"CORE_MERGE_GATE_BRANCHES": "main"}}`.
