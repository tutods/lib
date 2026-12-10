# Forms

- Reuse or extend the request schema instead of writing a parallel one for the form.
- Input masks must work with controlled fields. Reject uncontrolled masking libraries in a controlled form.
- Field state lives in the form library, never one `useState` per field.
- Labels, required markers and error links follow the accessibility rules.

## TanStack Form

Skip unless the repo uses it.

- Validate with the schema, for example Zod, in the form's validators.
- Define shared field components once through a form hook, so labels and `aria-describedby` are wired in one place.
