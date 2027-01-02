---
type: llm
---

PASS if the group of chips is programmatically named by the field's label: a `fieldset` whose `legend` holds the label text or the rendered `FieldLabel` (which counts there, with `as="span"`), or a group or radiogroup with `aria-labelledby` pointing at an element that holds the rendered label, or with `aria-label`.

FAIL if the label is only text placed near the chips, or a `label` element that points at nothing.
