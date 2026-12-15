---
name: pr-review
description: Reviews a branch or pull request and leaves the record on the PR. Use when the user asks to review a PR or the current branch, and to write up the result of any other review of an open PR (UI walk, simplification pass, reviewer subagent). The full review-and-fix loop is the review-loop skill, which only the user starts.
license: MIT
---

# PR review

1. **Review.** Run the `mattpocock-skills:code-review` skill with the PR's base branch as the fixed point. When that plugin is not installed, run the built-in `code-review` skill the same way, and failing that read `git diff origin/<base>...HEAD` yourself for correctness, the repo's rules and what the diff could delete. Say in the comment which one ran.
2. **Verify.** Read the code behind each finding and drop the ones that do not hold, with the reason. Fix only when asked.
3. **Record.** Every review of an open PR ends in one GitHub review on it: `gh api repos/{owner}/{repo}/pulls/<n>/reviews --input <file>` with `"event": "COMMENT"`, the file outside the repo. Each verified finding on a changed line is an inline comment on that line (`path`, `line`, `"side": "RIGHT"`): severity, the problem in a sentence or two, then the fix. The body stays short: one status line, the findings as bullets under a heading per severity (`### 🔴 Blocker`, `### 🟠 Major`, `### 🟡 Minor`, `### 🔵 Nit`, empty ones left out), each with its area in bold, the problem in one line and a link to `file:line`, and under `<details>` what was fixed and in which commit, what was dismissed and why, findings on lines the diff does not touch, and the checks that ran. A clean review still posts, naming what came back clean. With the `core` plugin installed, use the round shape of its `review-loop` skill's `references/formats.md`. On a PR the user did not author, show the comment and ask before posting.

A vulnerability found in a public repo is told to the user and left out of the comment.

For review rounds, fixes and a closing verdict, offer `review-loop`.
