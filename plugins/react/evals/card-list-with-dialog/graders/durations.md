---
type: llm
---

Judge only the times. They may be literals, such as `duration-150`, or come from a variable or theme value: read its definition. Ignore values under `prefers-reduced-motion`, `motion-reduce:` or for the loading skeleton's pulse.

PASS if all of these hold: the card hover takes 100ms to 150ms, both ends included; the dialog opens in 300ms to 500ms, both ends included; the dialog closes in less time than it opens (the closing time may be under 300ms).

A Tailwind `transition-*` class with no duration set takes Tailwind's default of 150ms.

FAIL if the card hover takes less than 100ms or more than 150ms; if the dialog opens outside 300ms to 500ms; or if it closes as slowly as it opens or slower.
