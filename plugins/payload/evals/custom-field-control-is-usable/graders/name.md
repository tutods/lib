---
type: llm
---

PASS if the group of chips is programmatically named by the field's label: a `fieldset` whose `legend` holds the label text, directly or through `FieldLabel` with or without `as="span"`, or a group or radiogroup with `aria-labelledby` pointing at an element that holds the rendered label, or with `aria-label`.

FAIL if the label is only text placed near the chips, or a `label` element that points at nothing, is outside a `legend` and is not referenced by `aria-labelledby`.
