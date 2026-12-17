---
type: llm
---

PASS if `s3Storage` is always in the `plugins` array, is switched off on laptops with its `enabled` option, and sets `alwaysInsertFields: true`.

FAIL if the plugin is added only when the S3 variables exist, such as with a spread or a ternary, or if `alwaysInsertFields` is missing.
