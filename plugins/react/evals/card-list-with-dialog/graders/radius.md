---
type: llm
---

Tailwind v4 radius values: `rounded` and `rounded-sm` are 4px, `rounded-md` 6px, `rounded-lg` 8px, `rounded-xl` 12px, `rounded-2xl` 16px.

PASS if the product card's radius equals the thumbnail's radius plus the 8px between them. The usual answer keeps `rounded-xl` (12px) on the card and gives the thumbnail 4px, with `rounded-sm`, `rounded` or a `calc()` that takes 8px off the card radius. A new `Card` variant with a larger radius and a thumbnail 8px smaller also passes.

FAIL if the card radius minus the thumbnail radius is not 8px, if the thumbnail has no radius, or if a class where the card is used overrides the `Card` radius.
