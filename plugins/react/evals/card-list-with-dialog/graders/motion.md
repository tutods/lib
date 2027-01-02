---
type: llm
---

PASS if there is no `transition-all`, `transition: all` or `transition-property: all`, and no transition or keyframe animation changes width, height, top, right, bottom, left, inset, margin or padding. Static values of those properties, and a centring `translate` inside a keyframe, are fine.

FAIL if `transition-all`, `transition: all` or `transition-property: all` appears, or a transition or keyframe animation changes width, height, top, right, bottom, left, inset, margin or padding.
