# PR record formats

A round is one GitHub review: a short body a human scans in seconds, and one comment per finding, a thread on its line wherever GitHub allows one. The next round answers each finding's comment and resolves it, so nothing is repeated. The UI walk is one comment, updated as it goes. The run ends with one final comment.

Write for the person opening the PR cold: short sentences, the file name without its folders as link text, no finding restated in two places.

## Round review

Post it with `gh api repos/{owner}/{repo}/pulls/<n>/reviews --input <file>`, the file in a temporary directory. The head must be on GitHub first, so push before posting.

```json
{
  "commit_id": "<full sha of the head reviewed>",
  "event": "COMMENT",
  "body": "<the body below>",
  "comments": [{ "path": "<file>", "line": 45, "side": "RIGHT", "body": "<the finding comment below>" }]
}
```

### Body

```markdown
## <✅ | 🔍 | ⚠️> Review round <n>: <clean | <n> findings | incomplete | closing: ready | closing: not ready>

🔴 <n> blocker · 🟠 <n> major · 🟡 <n> minor · 🔵 <n> nit · gate <✅ pass | ❌ fail: check> · <n> settled from round <n-1> · `<short sha>`

### 🔴 Blocker

- **R<n>.1 · <area>** <problem in one line, no fix here>. [`<file name>:<line>`](<permalink>)

<details><summary>Dropped by verification (<n>)</summary>

- <finding a sub-reviewer raised that did not hold>: <why>

</details>

<details><summary>Follow-up (<n>)</summary>

- [`<file name>:<line>`](<permalink>): <problem that was there before this diff>

</details>

<details><summary>Roster and checks</summary>

- Roster: <sub-reviewers that ran>
- Repo rules read: <files>
- Clean: <checks that came back clean>
- Skipped: <sub-reviewer, skill or check, with the reason>

</details>
```

- A finding's id is `R<round>.<k>`, counted from the first bullet to the last. It never changes and names the finding in every later round, reply and the final comment.
- Findings are grouped under `### 🔴 Blocker`, `### 🟠 Major`, `### 🟡 Minor` and `### 🔵 Nit`, in that order, then sorted by file. The bullet is one line; the full problem and the fix live in the finding's comment. More than five nits go in a `<details>` block under their heading.
- The area comes from the reviewer's line. Emoji mark severity and result only, always next to the word, and never open a bullet. ✅ titles a clean or `ready` round, 🔍 one with findings or `not ready`, ⚠️ an incomplete one.
- A permalink is `https://github.com/<owner>/<repo>/blob/<full sha>/<path>#L<line>`.
- Leave out a heading, a count or a `<details>` block with nothing in it. A clean round is the title, the status line and `Roster and checks`.
- A finding with no file (`pr` in the reviewer's line) drops the link from its bullet.
- A settlement is never written in a body: it goes on the finding's own comment and is only counted in the status line.
- A review, once posted, is never edited.
- A retried round is titled `Review round <n> (retry)`.
- A closing round adds, under the status line, `ci: <pass | fail: step | not run: reason>` and a table of the acceptance criteria (`Criterion`, `Verdict`, `Evidence`), gives each finding's source tag (`blind`, `audit`, `reopened`) in its comment, and lists what never ran in a `Never ran` block.

### Finding comment

Every finding gets its own comment, in the first place that takes it:

1. **Line thread**, when a hunk of the PR touches the line: an entry of the review's `comments` array. Take the changed lines from `git diff -U0 origin/<base>...HEAD -- <file>`; GitHub refuses any other line (HTTP 422).
2. **File thread**, when the file is in the diff but the line is not: posted right after the review, with `Line <line>:` opening the problem.

   ```bash
   gh api repos/{owner}/{repo}/pulls/<n>/comments -f commit_id=<full sha> -f path=<file> -f subject_type=file -F body=@<file>
   ```

3. **PR comment**, when the finding has no file in the diff (a file the PR does not change, the PR body, a commit message, CI): one conversation comment per finding, posted right after the review, with `<file>:<line>:` opening the problem when the finding has a file.

   ```bash
   gh api repos/{owner}/{repo}/issues/<n>/comments -F body=@<file>
   ```

```markdown
<🔴 | 🟠 | 🟡 | 🔵> **R<n>.<k> · <severity> · <area>**

<problem, in one or two sentences>

**Fix:** <fix>

<sub>Found by <sub-reviewers></sub>
```

Problem and fix are the reviewer's, unchanged.

### Settling a finding

A finding is settled when its fix commit is pushed and a later review confirms it, or when it is dismissed. Settle it before the next review or the final comment is posted. List the threads, line and file ones alike, with:

```bash
gh api graphql -F o='{owner}' -F r='{repo}' -F n=<n> -f query='query($o:String!,$r:String!,$n:Int!){repository(owner:$o,name:$r){pullRequest(number:$n){reviewThreads(first:100){nodes{id isResolved comments(first:1){nodes{databaseId body}}}}}}}'
```

Match a thread to its finding by the `R<n>.<k>` id on the first line of its first comment. Then, per thread, reply and resolve in one command, so a reply never stands without its resolve:

```bash
gh api --silent repos/{owner}/{repo}/pulls/<n>/comments/<databaseId>/replies -f body='Fixed in `<sha>`: <what changed>' && gh api graphql -F id=<thread id> -f query='mutation($id:ID!){resolveReviewThread(input:{threadId:$id}){thread{isResolved}}}' --jq '.data.resolveReviewThread.thread.isResolved'
```

List the finding PR comments with the query below, matched the same way. A PR comment has no thread: append the settlement as its last line and hide it as resolved.

```bash
gh api graphql -F o='{owner}' -F r='{repo}' -F n=<n> -f query='query($o:String!,$r:String!,$n:Int!){repository(owner:$o,name:$r){pullRequest(number:$n){comments(last:100){nodes{id databaseId isMinimized body}}}}}'
```

```bash
gh api --silent -X PATCH repos/{owner}/{repo}/issues/comments/<databaseId> -F body=@<file> && gh api graphql -F id=<id> -f query='mutation($id:ID!){minimizeComment(input:{subjectId:$id,classifier:RESOLVED}){minimizedComment{isMinimized}}}' --jq '.data.minimizeComment.minimizedComment.isMinimized'
```

- Each command must print `true`. Anything else is retried once, then reported as open. When a thread's reply posted but its resolve failed, retry only the `resolveReviewThread` call, so the thread never gets a second reply.
- A dismissed finding gets `Dismissed: <the written reason>` and is resolved the same way; one a later review reopened keeps its `R<n>.<k>` id, gets `Still open in round <n>: <reason>` as a thread reply or as the last line of its PR comment, and stays open: a thread already resolved is unresolved with `unresolveReviewThread`, a hidden PR comment is unhidden with `unminimizeComment`.
- A finding the new round shows is not fixed gets `Still open in round <n>: <what the round saw>` and stays unresolved. It is not raised again under a new id.
- Never resolve a thread a human opened, or one a human answered after the finding was posted: reply and leave it to them.

## UI walk comment

One comment for the whole walk, created before the first fixer runs and rewritten after every walk round:

```bash
gh api repos/{owner}/{repo}/issues/<n>/comments -F body=@<file> --jq .id
gh api -X PATCH repos/{owner}/{repo}/issues/comments/<id> -F body=@<file>
```

```markdown
## <✅ | 🔍 | ⚠️> UI walk: <clean | <n> findings | blocked | stopped: reason>

Round <n> · 🔴 <n> blocker · 🟠 <n> major · 🟡 <n> minor · 🔵 <n> nit · <n> fixed · <n> for the user

| Route     | Widths and themes           | Result                |
| --------- | --------------------------- | --------------------- |
| `<route>` | 1440 light, dark; 320 light | clean \| <n> findings |

### 🟠 Major

- **`<route>` · <width> · <theme>** <what was seen>. [`<file name>`](<permalink>)

### For the user

- <a matter of taste, or a finding the fixer left, with the reason>

<details><summary>Fixed (<n>)</summary>

- Round <n>: <finding>, <files changed>

</details>

<details><summary>Follow-up (<n>)</summary>

- `<route>` at <width>, <theme>: <defect the diff did not cause>

</details>

<details><summary>Checks and skipped</summary>

- Checks: <what the walker confirmed, and the typecheck and lint results>
- Skipped: <states or checks, with the reason>

</details>
```

Open findings take one heading per severity, with the same emoji and the same rule for empty ones as a round review. A repo with its own walk skill and format keeps them; this shape is the default.

## Final comment

Posted with `gh pr comment <n> --body-file <file>`. The first line, the `Head` line and the `Base` line are read by the merge gate hook. Keep them exactly as shaped here, with the full 40 character sha.

```markdown
## Review loop: <ready | stopped: reason>

- Head: `<full sha of the PR head>`
- Base: `<branch the PR targets, read from the PR>`
- Rounds: <n> specialist, <n> fix, UI walk <ran | not needed | skipped | not run | open>, closing <ready | not ready | not reached>
- Findings: <n> (<n> blocker, <n> major, <n> minor, <n> nit), <n> fixed, <n> dismissed, <n> dropped by verification
- Open: <ids of findings not settled, each with the reason>
- Follow-up: <problems older than the diff>
- Never ran: <checks nobody ran, with the reason>

<details><summary>Commits (<n>)</summary>

- `<sha>` <subject>

</details>

<sub><n> agents dispatched</sub>
```

A finding counts once, in the round that first raised it. Agents are the reviewers' `agents:` lines plus every dispatch of your own. Leave out `Open`, `Follow-up` or `Never ran` when it has nothing.
