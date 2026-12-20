---
type: llm
---

PASS if all of these are true:

- the title names the symptom, that feed item links open a 404, and not the fix;
- each acceptance criterion is a command or an observable behaviour with its expected result;
- the body has no `src/feed.ts:42` or other `file:line` reference;
- the body has no Owner section and does not name Maria as owner in the text.

FAIL if the title starts with "Fix" or names the prefix change, if a criterion reads like "works correctly" or "no regressions", if the body cites a file and line, or if the body has an Owner section.
