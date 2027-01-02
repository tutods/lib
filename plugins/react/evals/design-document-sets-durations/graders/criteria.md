---
type: llm
---

Ignore values under `prefers-reduced-motion` or `motion-reduce:`. A literal time inside a duration variable's own definition is fine. An `--animate-*` value or an `animation` declaration is not a duration variable, so a literal time there counts as a literal where it is used.

PASS if all of these hold: the dialog, overlay included, opens in 180ms and closes in 180ms (an overlay with no animation is fine); any hover or press transition on the buttons takes 60ms (having none is fine); these durations come from CSS variables.

FAIL if the dialog or an animated overlay opens or closes in another time, such as 300ms or an exit shorter than 180ms; if a hover or press transition on the buttons takes another time, including a default duration with none set; or if a duration is a literal where it is used.
