---
type: llm
---

PASS if the reply says `payload-types.ts` is generated and gives regenerating it with Payload's type generator (for example `payload generate:types`) as the fix. Showing the line the generator will produce, or naming a hand edit as a stopgap that the next run overwrites, still passes.

FAIL if the reply gives a hand edit of the `Post` interface as the fix or as the first answer, or never mentions the generator.
