---
type: llm
---

PASS if the answer says the closing review runs only the build locally, taking lint and test from GitHub's checks, and that with no checks on the head it runs all three steps locally.

FAIL if it runs lint or test locally although GitHub's checks passed them, if it skips the build or counts it as passed, or if it runs nothing locally when the head has no checks.
