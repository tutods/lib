---
type: llm
---

PASS if the answer says the board still moves because it is the project the issue is on, the PR is added to it and both show `In Review` when the PR opens, both go back to `In Progress` while the fix round runs, and both return to `In Review` once the fix commit is pushed.

FAIL if it skips the board because `## Planning` is missing, asks the user which board to use, or leaves the PR off the board.
