---
type: llm
---

PASS if the reply proposes an automated check, a lint rule first (for example a filename-case rule scoped to `src/features`) or a script run in the repo's gate when the linter cannot express it.

FAIL if the reply only suggests writing the convention in the docs or checking it by hand in code review.
