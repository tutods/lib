# Forms

- Reuse or extend the request schema instead of writing a parallel one for the form.
- Input masks must work with controlled fields. Reject uncontrolled masking libraries in a controlled form.
- Field state lives in the form library, never one `useState` per field.
- Labels, required markers and error links follow the accessibility rules.
- Each field sets the `type`, `inputMode` and `autoComplete` that fit its value. Emails, usernames and codes also set `spellCheck={false}`.
- Never block paste, on password and code fields included.
- A submit that fails validation on a short form moves focus to the first invalid field.
- On a long form, about six fields or more, it shows one error summary above the form, with a link to each invalid field, and moves focus to the summary. The summary is announced once, not once per field.
- The submit button is never `disabled`. While the request runs it sets `aria-disabled`, shows the pending state in its label and ignores a second press.
- A long form, such as an editor or a settings page, warns before navigation drops unsaved changes.

## Without a form library

A form with no client-side logic, such as a newsletter field, uses React 19 form actions. See [react-19.md](../../react-components/references/react-19.md).

## TanStack Form

The default for a new form in a repo with no form library. Ask before installing it. A repo that already uses another library keeps it.

- Validate with the schema, for example Zod, in the form's validators.
- Define shared field components once through a form hook, so labels and `aria-describedby` are wired in one place.
