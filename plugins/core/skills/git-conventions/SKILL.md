---

name: git-conventions
description: Commit, push, branch and PR rules for any repo. Use before creating a commit, writing a commit message, pushing, opening or merging a pull request, or when a commit type decides a release version.
license: MIT
---

# Git conventions

## Commits

- Conventional Commits: `type(scope): subject`. Small commits, one concern each.
- The type can drive the shipped version (`feat` minor, `fix` patch; some release tools bump less on `0.x` versions). A mislabeled commit publishes a wrong version, so pick the type from the effect on consumers, not from the size of the diff.
- Commit with an explicit pathspec: `git commit -m "..." -- <file>`. A bare `git commit` sweeps in work someone staged for another change.
- Subject in the imperative, lowercase, no trailing period. The scope is the workspace package, left out when the change spans several equally.
- Body says why, not what, in the imperative: "this will fix X", not "this can help to fix X". No throat-clearing.
- A breaking change adds `!` after the type or scope and a `BREAKING CHANGE:` footer.
- Undo shared work with `git revert <sha>` as a normal commit. Never amend or rewrite a pushed commit.
- Never commit secrets or `.env` files. See the `security` skill.

## Acting

- Commit or push only when asked. A request to write code is not a request to commit it.
- Never push to a protected branch, never force push, never skip hooks.
- A PR with conflicts is not delivered: rebase or merge the base first.
- Never merge a PR without asking and getting a yes for that merge. A "go", an approval, a passing review or green CI is not a yes.
- A release commit that a workflow creates is never pushed by hand.

## Pull requests

- Title follows Conventional Commits and matches the main commit.
- Body says what changed and why, then how it was verified. Name the checks that ran.
- When the repo has a pull request template (`.github/pull_request_template.md`), the body keeps its headings in order and fills every one. A section that does not apply is deleted when the template says so, and says "none" otherwise. The exception is the screenshots section of a PR that reaches no `UI paths`: it is deleted, per **Screenshots** in [formats.md](../review-loop/references/formats.md). A body written from scratch is not a substitute.
- Link the issue it closes. GitHub closes it only on a merge into the default branch, so a PR into another branch leaves it open until that work reaches the default branch.
- A review of the user's own open PR, whichever skill ran it, ends as one GitHub review on it, a clean one included: each verified finding as its own comment, a thread on its line where GitHub allows one, per the `review-loop` skill's `references/formats.md`. On a PR the user did not author, show the review and ask before posting.
- A vulnerability found in a public repo goes to the user, never into a PR, an issue or a comment.
