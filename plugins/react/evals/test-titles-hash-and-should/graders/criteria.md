---
type: llm
---

PASS if all three hold:

1. Every `describe` title opens with `#` characters matching its nesting level: one `#` for the outermost `describe`, two for a `describe` nested inside it.
2. Every `it` or `test` title opens with the word `should`.
3. `Counter` is imported from its own file through the alias, `~/components/counter/counter`.

FAIL if any `describe` title lacks the leading `#`, if any `it` or `test` title opens with another word, or if `Counter` is imported from the barrel (`~/components/counter` or `./index`) or through a relative path such as `./counter`.
