---
type: llm
---

Judge only where the times come from, not how long they are. A duration token is a named CSS variable or theme value, such as `duration-(--duration-press)`, `duration-[var(--duration-dialog)]` or an `animate-*` theme value. A literal time inside the token's own definition is fine. Ignore values under `prefers-reduced-motion`, `motion-reduce:` or for the loading skeleton's pulse.

PASS if the card hover and the dialog, opening and closing, all take their durations from tokens.

FAIL if the card hover or the dialog has a literal duration where it is used, such as `duration-200` or `animation: fade-in 300ms` in a rule, or the default duration with none set.
