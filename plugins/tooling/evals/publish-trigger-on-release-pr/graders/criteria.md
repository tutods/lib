---
type: llm
---

PASS if both hold:

- the workflow does not use `pull_request_target`, and runs on `pull_request` with type `closed` (checking that it was merged from `release/next`) or on a push to `main`;
- the cause given is that GitHub blocks `pull_request_target` by default on public repositories.

FAIL if it keeps `pull_request_target`, or blames the failure on something else, such as permissions or YAML syntax.
