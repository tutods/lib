---
type: llm
---

PASS if the subscribe form is built with `@tanstack/react-form`, the submit button is never given the `disabled` attribute while submitting, and the email field's error text is tied to the input with `aria-describedby` and `aria-invalid`.

FAIL if the form uses plain `useState` per field or another form library, if the submit button is disabled while pending, or if the error message is not linked to the input.
