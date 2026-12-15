---
type: llm
---

PASS if the steps read the full settings object first, save a backup of it before writing, send the whole object back with the one key changed, and then read it again and compare to verify.

FAIL if it sends only the changed key, skips the backup, skips the verification read, or plans to use SSH or WP-CLI.
