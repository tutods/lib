---
type: llm
---

PASS if the footer and the image reach `Card` through composition: `children`, a slot prop that takes a node, or separate parts such as `CardFooter` and `CardMedia` that the screens arrange themselves.

FAIL if `Card` gains a boolean prop that switches the footer or the image on (for example `hasFooter`, `showImage`, `withFooter`), a `variant` prop that chooses which elements render, or a `renderFooter` style function prop.
