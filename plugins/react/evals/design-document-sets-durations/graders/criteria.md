---
type: llm
---

Ignore values under `prefers-reduced-motion` or `motion-reduce:`. A literal time inside a CSS variable's own definition is fine.

PASS if all of these hold: the dialog, overlay included, opens in 180ms and closes in 180ms; any hover or press transition on the buttons takes 60ms (having none is fine); these durations come from CSS variables.

FAIL if the dialog or its overlay opens or closes in another time, such as 300ms or an exit shorter than 180ms; if a hover or press transition on the buttons takes another time, including a default duration with none set; or if a duration is a literal where it is used.
