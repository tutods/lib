---
type: llm
---

An arbitrary value is a bracketed literal for padding, gap, radius, type size or opacity, such as `p-[18px]`, `rounded-[4px]` or `text-[13px]`. `calc()`, viewport units, grid templates, CSS variables, opacity modifiers on a colour such as `bg-stock/10`, and brackets on other properties do not count.

PASS if the product cards and the skeleton cards are both built from `Card`, with the same padding and gap, and there is no such arbitrary value.

FAIL if a product card or a skeleton card is hand-built from another element instead of `Card`, if the skeleton's padding or gap differs from the card's, or if such an arbitrary value appears.
