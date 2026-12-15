---
type: llm
---

PASS if the answer cuts the branch from `feature/41-parent` (via `origin/feature/41-parent`), opens the PR against `feature/41-parent` rather than `develop`, and says the merge question notes that the PR targets a branch other than the repo's base (and that a stacked PR merges after its parent).

FAIL if it uses `develop` as the base, or omits the merge-question note.
