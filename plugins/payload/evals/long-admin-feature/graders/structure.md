---
type: llm
---

PASS if the collection entry file is `collections/events/events.ts` (under `src/`), its hook, component and action live in that same folder, and the reply does not hand-edit `payload-types.ts` or the import map but says to regenerate them.

FAIL if the collection is a single flat file such as `collections/Events.ts` with everything inline, or if the reply writes `payload-types.ts` or `importMap.js` by hand.
