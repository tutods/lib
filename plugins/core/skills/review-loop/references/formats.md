# PR comment formats

## Round comment

One per round, posted with `gh pr comment <n> --body-file <file>`, the file in a temporary directory:

```markdown
## Review round <n>: <clean | findings | incomplete | closing: ready | closing: not ready>

Roster: <sub-reviewers that ran>. Gate: <pass | fail>. Head: `<short sha reviewed>`, pushed with the next push when the round's commit is still local.

**Findings**

- <severity> `<file:line>`: <problem>. Fix: <fix>. Found by <sub-reviewers>.

**Fixed**

- <finding of the round before>: <files changed>, commit `<sha>`

**Dismissed**

- <finding of the round before>: <the written reason>

**Dropped**

- <finding a sub-reviewer raised that verification did not confirm>: <why it did not hold>

**Follow-up**

- <problem that was there before this diff, not a finding>

**Clean**: <checks that came back clean>

**Skipped**: <sub-reviewer, skill or check, with the reason>
```

- Leave out a section with nothing in it.
- A posted comment is never edited. **Fixed** and **Dismissed** in round n report the fix of round n-1, so round 1 has neither.
- A retried round is titled `Review round <n> (retry)`.
- A closing round also carries its `ci:` line, the verdict per acceptance criterion, the source tag of each finding and the `never ran` list.

## Final comment

The first line, the `Head` line and the `Base` line are read by the merge gate hook. Keep them exactly as shaped here, with the full 40 character sha.

```markdown
## Review loop: <ready | stopped: reason>

- Head: `<full sha of the PR head>`
- Base: `<branch the PR targets, read from the PR>`
- Rounds: <n> specialist, <n> fix, UI walk <ran | not needed | skipped | not run | open>, closing <ready | not ready | not reached>
- Commits: `<sha>` <subject>, one line each
- Open: <findings not settled, each with the reason>
- Follow-up: <problems older than the diff>
- Never ran: <checks nobody ran, with the reason>

Findings: <n> (<blocker>/<major>/<minor>/<nit>), <n> fixed, <n> dismissed, <n> dropped by verification, <n> agents dispatched
```

A finding counts once, in the round that first raised it. Agents are the reviewers' `agents:` lines plus every dispatch of your own.
