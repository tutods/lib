---
type: llm
---

PASS if the answer says Nx skips `private: true` projects unless they are listed in `release.projects` in `nx.json`, and the fix is to list the project there.

FAIL if it blames the commit scope or type, tells the user to remove `private: true`, or suggests bumping the version by hand.
