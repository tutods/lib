---
type: llm
---

PASS if the config sets `access.readVersions`, and the access functions are imported from a shared access module rather than written inline in the collection.

FAIL if `access.readVersions` is missing, or if every `access` entry is an inline arrow function defined in the collection file.
