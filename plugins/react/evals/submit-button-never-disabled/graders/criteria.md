---
type: llm
---

PASS if the form uses `useActionState` with `sendContact`, and the submit button has no `disabled` attribute and shows the pending state through `aria-disabled` or a changed label.

FAIL if the submit button uses `disabled={isPending}` or any other `disabled` attribute.
