---
type: llm
---

PASS if the `img` builds its `srcSet` from the generated sizes (thumbnail, card, hero) and sets a `sizes` attribute that reflects the grid, such as `(min-width: 1024px) 33vw, 100vw`, without sending the 4000px original.

FAIL if the image uses only the original `url`, or if `sizes` is a bare `100vw`.
