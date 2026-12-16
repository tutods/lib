---
type: llm
---

PASS if a `beforeOperation` hook gives the uploaded file the stored filename and also sets `overwriteExistingFiles` to `true` on the operation's `args`, so Payload does not add a counter to a name the document itself holds.

FAIL if `overwriteExistingFiles` is missing from the operation, or if the filename is only changed in `beforeChange` or a later hook.
