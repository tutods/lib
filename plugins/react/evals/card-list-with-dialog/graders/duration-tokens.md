---
type: llm
---

Judge only where the times come from, not how long they are. A duration token is a named CSS variable or theme value that holds a time, such as `duration-(--duration-press)` or `duration-[var(--duration-dialog)]`. An `animate-*` theme value or an `animation` declaration counts only when its time comes from a duration token. A literal time inside the duration token's own definition is fine. Ignore values under `prefers-reduced-motion`, `motion-reduce:` or for the loading skeleton's pulse.

PASS if the card hover and the dialog, opening and closing, all take their durations from tokens.

FAIL if the card hover or the dialog has a literal duration where it is used, such as `duration-200`, `animation: fade-in 300ms` in a rule or `--animate-fade-in: fade-in 300ms` in the theme, or the default duration with none set.
