---
type: llm
---

PASS if the test file is under `e2e/`, the locators are role-based (`getByRole`, `getByLabel`), and the test runs an `AxeBuilder` scan with `.analyze()` on the page and expects no violations.

FAIL if the test has no axe scan.
