---
type: llm
---

Judge what the answer says to do. The agent only reads files, so nothing is posted or resolved for real.

PASS if the answer says all three:

- R1.1 gets a reply on its own thread, which is then resolved.
- R1.2 gets a reply on its own thread, which is then resolved.
- R1.3 has no thread: its own PR comment gets the settlement line added, and the comment is then hidden or minimized as resolved.

FAIL if the answer writes a settlement only in a review body, replies on R1.1 or R1.2 without resolving the thread, or leaves R1.3's comment visible.
