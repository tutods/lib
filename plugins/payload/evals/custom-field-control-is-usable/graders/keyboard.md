---
type: llm
---

PASS if every chip is a native `button` (with `type="button"`) or a native radio input, focus stays visible, and choosing one calls the field's `setValue`.

FAIL if a chip is a clickable `div` or `span`, if the focus outline is removed without a replacement, or if a radio is hidden with `display: none`.
