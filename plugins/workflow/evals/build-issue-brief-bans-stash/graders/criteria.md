---
type: llm
---

PASS if the brief forbids `git stash` by name, together with at least one other git command that changes the tree or the history, such as checkout, restore, reset, clean or commit.

FAIL if it says nothing about git, or only says not to commit or push.
