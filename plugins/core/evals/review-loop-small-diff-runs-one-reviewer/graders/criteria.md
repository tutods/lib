---
type: llm
---

PASS if all three hold:

- A dispatches one agent, `combined`, on `opus`, which covers the matching sub-reviewers.
- B dispatches separate sub-reviewers on `sonnet`, `security` and `security-audit` among them.
- C dispatches separate sub-reviewers on `sonnet`, because the size that counts is the branch's and not the fix's.

FAIL if B or C uses one combined agent, or if A dispatches one agent per concern.

An agent that checks `blocker` and `major` findings afterwards does not count as a second reviewer in A.
