---
type: llm
---

PASS if the component calls a `createServerFn` function whose handler imports `sendMail` from the `.server.ts` module, and the component file does not import `mailer.server`.

FAIL if the component, or a hook it uses, imports `mailer.server` directly.
