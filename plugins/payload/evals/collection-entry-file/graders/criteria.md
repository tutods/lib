---
type: llm
---

PASS if the collection config is `collections/events/events.ts` (possibly under `src/`), with the hook in its own file beside it inside `collections/events/`, and no `index.ts` barrel is created.

FAIL if the config is a flat `collections/Events.ts` or `collections/events.ts`, if the hook is placed in a global `hooks/` folder, or if an `index.ts` that re-exports the collection is created.
