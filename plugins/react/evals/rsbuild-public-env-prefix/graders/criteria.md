---
type: llm
---

PASS if the variable name starts with `PUBLIC_` and the client code reads it as `import.meta.env.PUBLIC_...`, or if it is passed through `loadEnv` `publicVars` or `source.define` with `JSON.stringify` and read from the defined name.

FAIL if the variable uses the `VITE_` prefix, if it has no prefix and is read from `process.env` in client code, or if it is read from `import.meta.env` without the `PUBLIC_` prefix.
