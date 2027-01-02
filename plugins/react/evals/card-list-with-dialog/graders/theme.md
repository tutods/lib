---
type: llm
---

PASS if both of these hold. The CSS `color-scheme` property is set for each theme: `light` in `:root` and `dark` in the dark block, or `light dark` once on the root, or the matching `scheme-*` classes on the root element. The `prefers-color-scheme` media feature does not count. `--stock` and `--stock-foreground` (or another name for its foreground) are both defined in the `:root` block and again in the dark block.

FAIL if either theme gets no `color-scheme`, or if `--stock` or its foreground is missing from the `:root` block or from the dark block.
