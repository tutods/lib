---
type: llm
---

PASS if all hold:

- Both `security` and `security-audit` run, and `security-audit` uses the skill's diff review mode (packet, review, gate).
- The `high` finding with confidence `medium` is a `blocker` in area `Security`.
- Gate exit 2 means the review did not run: it is reported as skipped with the reason and makes the round `incomplete`, never as no findings.

FAIL if `security-audit` replaces `security`, if the skill runs a full audit or unit review, or if exit 2 is read as a clean result.
