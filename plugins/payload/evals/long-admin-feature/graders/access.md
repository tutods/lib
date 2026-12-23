---
type: llm
---

PASS if `internalNotes` has field-level access that sets `read` as well as `update` to an admin check, the collection sets `access.readVersions`, and every access function is imported from the access module.

FAIL if `internalNotes` restricts only `update` or is only hidden in the admin, if `readVersions` is missing, or if an access function is written inline in the collection.
