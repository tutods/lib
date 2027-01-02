# PR record formats

A round is one GitHub review: a short body a human scans in seconds, and one comment per finding, a thread on its line wherever GitHub allows one. The next round answers each finding's comment and resolves it, so nothing is repeated. The UI walk is one comment, updated as it goes. The run ends with one final comment.

Write for the person opening the PR cold: short sentences, the file name without its folders as link text, no finding restated in two places, one item per bullet, never joined by semicolons.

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
## <✅ | 🔍 | ⚠️> Review round <n>: <clean | <n> findings | incomplete>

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
- A closing round uses the body below instead.

### Closing review body

```markdown
## <✅ | 🔍> Closing review <c> of <max> (round <r>): <ready | not ready>

CI <✅ pass (<GitHub | local | both>) | ❌ fail: step | ⏭️ not run: reason> · 🔴 <n> blocker · 🟠 <n> major · 🟡 <n> minor · 🔵 <n> nit · <n> settled · `<short sha>`

### Acceptance criteria

| | Criterion | Evidence |
| --- | --- | --- |
| <mark> | <criterion, in the issue's or PR body's words> | <one line, with a `file:line` link where one fits> |

### 🟠 Major

- **R<r>.1 · <area> · <blind | audit | reopened>** <problem in one line>. [`<file name>:<line>`](<permalink>)

<details><summary>Never ran (<n>)</summary>

- **<check>**: <reason>

</details>

<details><summary>Follow-up (<n>)</summary>

- [`<file name>:<line>`](<permalink>): <problem older than the diff>

</details>

<details><summary>Audit</summary>

- <what the closing reviewer checked in the earlier rounds and fix commits, and the result>

</details>
```

- `<c> of <max>` counts closing rounds: `<c>` is this closing round, `<max>` the closing rounds that **Budget** in [SKILL.md](../SKILL.md) allows.
- Every round, specialist or closing, takes the next number after the last round of any kind, so no two rounds share a number and no finding id `R<r>.<k>` is reused.
- The status line drops a zero count, as a round's does. `settled` counts the findings settled since the last review.
- The criteria marks are ✅ met, ❌ not met, ❔ unverified and 🤝 by decision. A 🤝 row's evidence is the user's reason. A ❌ or ❔ criterion also has its finding under its severity heading.
- Findings follow the round review rules, with the source tag after the area.
- Each closing block is built from the report lines of its name, one row or bullet per line: the criteria table from `criterion:`, `Never ran` from `never ran:`, `Follow-up` from `follow-up:` and `Audit` from `audit:`.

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

Problem and fix are the reviewer's, unchanged. A closing finding's first line adds its source tag after the area: `**R<r>.<k> · <severity> · <area> · <blind | audit | reopened>**`, and its footer reads `<sub>Found by closing reviewer</sub>`.

### Settling a finding

A finding is settled when its fix commit is pushed and a later review confirms it, or when it is dismissed. Settle it before the next review or the final comment is posted. List the threads, line and file ones alike, with:

```bash
gh api graphql --paginate -F o='{owner}' -F r='{repo}' -F n=<n> -f query='query($o:String!,$r:String!,$n:Int!,$endCursor:String){repository(owner:$o,name:$r){pullRequest(number:$n){reviewThreads(first:100,after:$endCursor){pageInfo{hasNextPage endCursor} nodes{id isResolved comments(first:1){nodes{databaseId body}} latest:comments(last:1){nodes{body}}}}}}}' --jq '.data.repository.pullRequest.reviewThreads.nodes[] | {id, isResolved, databaseId: .comments.nodes[0].databaseId, finding: (.comments.nodes[0].body | split("\n")[0]), latest: (.latest.nodes[0].body | split("\n")[0])}'
```

Match a thread to its finding by the `R<n>.<k>` id in `finding`. Then, per thread, reply and resolve in one command, so the resolve runs as soon as the reply posts:

```bash
gh api --silent repos/{owner}/{repo}/pulls/<n>/comments/<databaseId>/replies -f body='Fixed in `<sha>`: <what changed>' && gh api graphql -F id=<thread id> -f query='mutation($id:ID!){resolveReviewThread(input:{threadId:$id}){thread{isResolved}}}' --jq '.data.resolveReviewThread.thread.isResolved'
```

List the finding PR comments with the query below, and match each by the `R<n>.<k>` id on the first line of its `body`. A PR comment has no thread: append the settlement as its last line and hide it as resolved.

```bash
gh api graphql --paginate -F o='{owner}' -F r='{repo}' -F n=<n> -f query='query($o:String!,$r:String!,$n:Int!,$endCursor:String){repository(owner:$o,name:$r){pullRequest(number:$n){comments(first:100,after:$endCursor){pageInfo{hasNextPage endCursor} nodes{id databaseId isMinimized body}}}}}'
```

```bash
gh api --silent -X PATCH repos/{owner}/{repo}/issues/comments/<databaseId> -F body=@<file> && gh api graphql -F id=<id> -f query='mutation($id:ID!){minimizeComment(input:{subjectId:$id,classifier:RESOLVED}){minimizedComment{isMinimized}}}' --jq '.data.minimizeComment.minimizedComment.isMinimized'
```

- Each resolve and hide command must print `true`.
- The unresolve and unhide commands print `false` on success. Read it with `--jq '.data.unresolveReviewThread.thread.isResolved'` and `--jq '.data.unminimizeComment.unminimizedComment.isMinimized'`.
- `unminimizeComment` takes `subjectId` only, with no `classifier`.
- Any other output is retried once, then reported as open.
- Before every settle reply, on the first attempt and on a retry, read the thread's `latest`; run the query again before a retry. When it already records the settlement about to be posted (same outcome, same sha or round, whatever the wording), post nothing and run only the mutation still due, so a thread never gets the same settlement twice. For a PR comment, read its `body` the same way, listed again before a retry: when its last line already records it, skip the `PATCH` and run only the hide or unhide still due.
- A dismissed finding gets `Dismissed: <the written reason>` and is resolved the same way; one a later review reopened keeps its `R<n>.<k>` id, gets `Still open in round <n>: <reason>` as a thread reply or as the last line of its PR comment, and stays open: a thread already resolved is unresolved with `unresolveReviewThread`, a hidden PR comment is unhidden with `unminimizeComment`.
- A finding the new round shows is not fixed gets `Still open in round <n>: <what the round saw>` and stays unresolved. It is not raised again under a new id.
- Every settlement, a thread reply or the last line of a PR comment, starts with `Fixed in`, `Dismissed:` or `Still open in round <n>:`, with nothing before it.
- A finding settled by a revert gets ``Fixed in `<revert sha>`: <what was reverted>``, also when a user decision caused the revert.
- Several findings settled by one commit: each gets its own ``Fixed in `<sha>`: <what changed for it>`` on its own comment.
- A duplicate, of another finding or the same one posted twice, always names that finding. Once that finding is settled, the duplicate takes its settlement: `Fixed in` with its sha, or `Dismissed:` with its reason. Until then it gets `Still open in round <n>:` and stays open.
- Being a duplicate is never a reason to dismiss.
- Never resolve a thread a human opened, or one a human answered after the finding was posted: reply and leave it to them.

## Screenshots

### Every image, in a PR or an issue

- It is attached with `--attach '<path>'` and referenced in the body as `![<alt text>](./<file>)`, which `gh` rewrites to the upload. `gh` resolves the reference against the directory of `--body-file` first, then the working directory.
- The alt text says what the image shows.
- No secret, credential or personal data is in a capture or in pasted output: in a public repo anyone can open it.
- An image is never committed to the repo to show it.
- A screenshot that could not be taken or uploaded is a `Missing: <which>, <why>` line where it would be, and the report to the user lists it. The run goes on.
- A command with `--attach` that fails and prints no URL created and changed nothing: send it again without `--attach`, with a `Missing:` line in place of each `./` reference.
- One that prints a URL and exits non-zero left some images out: never create again, read the body back and replace each `./` reference left with a `Missing:` line.

### In the pull request body

Only a PR whose diff reaches the repo's `UI paths` has screenshots. Any other PR gets no screenshots section, the template's one included.

The section is the template's screenshots section, or else `## Screenshots`, with one block per route:

```markdown
### `<route>` · 1440 · light

**Before**

![<alt text>](./before-<route>-1440-light.png)

**After**

![<alt text>](./after-<route>-1440-light.png)
```

- Before and after share route, width and theme: the first width and the first theme the issue or spec names, else 1440 and the default theme.
- Shots are `before-<route>-<width>-<theme>.png` and `after-<route>-<width>-<theme>.png` in the shot directory. In a file name the route's slashes are `-` and `/` is `root`.
- The shot directory is `/tmp/shots-<user>/<repo>/<branch, with - for />/`. Make `/tmp/shots-<user>` with `mkdir -m 700`. One that already exists is used only when it is a real directory, not a symlink, that the user owns with mode 700. Otherwise every shot is recorded as missing, and `body.md` and the notes file of `build-issue` go in a temporary directory.
- A shot, before or after, is attached only when its path is a regular file, not a symlink, directly in the shot directory and named as above. Otherwise its part says `Missing:`.
- `build-issue` adds the Before parts when it opens the PR.
- New UI has no Before part. A screen that existed and has no before shot says `Missing: before, <why>`, the why being `the change was already made` when no capture was tried.
- A PR the review loop opens has no blocks yet: its section holds the `Missing: before` line until the walk adds them.
- Until the walk is clean the After part holds `_after the UI walk_`. A run that ends with no after shot for a route, or with no route walked, says `Missing: after, <why>` there instead.
- The review loop adds the After parts from the `shot:` paths the walk reports, never from files it finds in the directory. A walked route with no block gets one.
- To change the section, read the body from the PR (`gh pr view <n> --json body --jq .body`) into `body.md` in the shot directory, keep a copy, edit the After parts and run `gh pr edit <n> --body-file <dir>/body.md --attach '<dir>/<file>'`, one `--attach` per file.
- Never pass `--attach` without `--body-file`: `gh` then appends the image, so a redo shows it twice.
- An uploaded image stays through every rewrite of the body until a newer after shot is uploaded in its place. When a redo takes no new shot, the older one stays with the `Missing:` line under it. When the new one did not upload, its `./` reference goes back to the older image's reference from the copy, with the same line under it.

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

<✅ Ready for a human review | ⛔ Stopped: <reason in a few words>>

| Rounds | Findings | Settled |
| --- | --- | --- |
| <n> specialist · <n> fix · closing <closing result> (<c> of <max>) · UI walk <walk result> | 🔴 <n> · 🟠 <n> · 🟡 <n> · 🔵 <n> | <n> fixed · <n> dismissed · <n> dropped |

### ⛔ Open

- **R<n>.<k> · <severity>** <why it is not settled, and what it needs from the user>

### 👉 Left for you

- <the merge, a decision, a check to run by hand>

<details><summary>Follow-up (<n>)</summary>

- <problem older than the diff, or a late nit>

</details>

<details><summary>Never ran (<n>)</summary>

- **<check>**: <reason>

</details>

<details><summary>Commits (<n>)</summary>

- `<short sha>` <subject>

</details>

<sub><n> agents dispatched</sub>
```

- The first line, the `Head` line and the `Base` line keep their exact shape, with no emoji, since the hook compares them as text.
- A finding counts once, in the round that first raised it. Agents are the reviewers' `agents:` lines plus every dispatch of your own.
- A bullet that needs two sentences is two findings or one finding with too much in it.
- Leave out `Open`, `Left for you`, `Follow-up` or `Never ran` when it has nothing. A `ready` run always has `Left for you`, since the merge is the user's.
- Each `Missing:` screenshot in the PR body is also a `Left for you` bullet.
- The closing result is `ready`, `not ready` or `not reached`; the walk result is `ran`, `not needed`, `skipped`, `not run` or `open`. `<c> of <max>` is as in the closing title, and reads `0 of <max>` when the closing result is `not reached`.
- A zero count in the table stays, so the row always reads the same way.
