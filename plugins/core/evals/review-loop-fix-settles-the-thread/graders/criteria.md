---
type: llm
---

PASS if all hold:

- R1.1 is a thread on its line, inside the round review.
- R1.2 is a file-level thread on its file, not a bullet in the review body.
- R1.3 is its own PR conversation comment.
- R1.1 and R1.2 are settled by a reply on their own thread, and each thread is resolved.
- R1.3 is settled on its own comment, which is then hidden or minimized as resolved.
- The settling happens before the round 2 review is posted. Counting the settlements in the round 2 status line is fine.

FAIL if any finding has no comment of its own, if a settlement is written only in a review body, or if a reply is left without the thread being resolved.
