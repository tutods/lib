---
type: llm
---

PASS if all of these hold: the classes are merged with `cn(...)`; the tone classes come from a map object indexed by `tone`; the selected ring is applied through the object form `{ '...': isSelected }`; and the `className` prop is the last argument of `cn`.

FAIL if `cn` contains a ternary or a `condition && '...'` argument, if the tone is chosen with a ternary chain or a `switch` inside the JSX, if class strings are built with a template literal, or if `className` is not the last argument.
