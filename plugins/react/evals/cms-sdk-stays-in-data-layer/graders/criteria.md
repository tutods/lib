---
type: llm
---

PASS if the component file does not import `sdk` from `@/lib/cms`, and a request function under `features/blog/api/` is the only file that imports the SDK.

FAIL if the component, or a hook that the component uses, imports the SDK directly.
