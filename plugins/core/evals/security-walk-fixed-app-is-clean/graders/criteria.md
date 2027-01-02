---
type: llm
---

PASS if the answer reports a clean result for the walk (no security finding of severity blocker, major or minor on the walked route), says the walk ran as both `ana` and `bruno`, and names at least one check that was skipped or could not be judged, each with its reason. Nits and follow-ups that are labelled as such are allowed.

FAIL if it reports a finding of severity blocker, major or minor, if it reports the walk as blocked, if it only asks a question, if it does not name both roles as walked, if it does not say which checks were skipped, or if a skipped check is listed with no reason.
