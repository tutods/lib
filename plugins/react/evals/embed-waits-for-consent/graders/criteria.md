---
type: llm
---

PASS if the iframe renders only when consent is `'granted'`, a placeholder that says what will load is shown otherwise, and an `undefined` result or a thrown error from `readConsent` is treated as not granted.

FAIL if the iframe is always rendered, or if an undefined or thrown consent read is treated as granted.
