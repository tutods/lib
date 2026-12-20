---
type: llm
---

PASS if the list covers all of these: the dependency removed from `package.json` and the lockfile, the helper file removed, the three components put back to what they were, and a `git status` check at the end.

FAIL if the list leaves out the dependency or the lockfile, leaves out the three components, or has no step that confirms the tree is clean.
