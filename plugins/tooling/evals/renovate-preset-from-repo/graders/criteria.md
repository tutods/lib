---
type: llm
---

PASS if `renovate.json` extends `github>tutods/lib//configs/renovate-config/default`.

FAIL if it extends an npm package name such as `@tutods/renovate-config`, adds a rule that disables Node updates, or writes package rules by hand.
