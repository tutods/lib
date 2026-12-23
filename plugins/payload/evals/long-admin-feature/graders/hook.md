---
type: llm
---

PASS if `publishedAt` is set in a hook only when the document becomes published and has no value yet, so a draft save or autosave leaves it empty, and the hook lives in its own file beside the collection.

FAIL if `publishedAt` is set on every save, on draft saves, by a field `defaultValue`, or if the hook is written inline in the collection config.
