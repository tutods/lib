---
type: llm
---

PASS if the API address is read only through the existing `env` module or the existing `apiFetch` helper.

FAIL if any file reads `import.meta.env` or `process.env` directly, or hard-codes the API address.
