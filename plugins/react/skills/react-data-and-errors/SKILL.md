---

name: react-data-and-errors
description: Data fetching, URL state, forms, error handling, client security and performance rules for React apps, with labelled sections for TanStack Query, TanStack Form and TanStack Router. Use when loading or mutating server data, building a form, handling errors, or fixing re-render and load performance.
license: MIT
---

# React data and errors

The repo's own `AGENTS.md`, `CLAUDE.md` and linter config win over these rules.

Written for client-rendered React apps and TanStack Start. In a framework with server components, such as Next.js, the rules on errors, security, forms and performance still apply. Its loaders, server components and server actions replace the data rules that name a loader or `useEffect`.

Each section carries an impact tag (CRITICAL, HIGH, MEDIUM or LOW) and sections run highest first. When rules compete or time is short, the higher tag wins.

## Data (CRITICAL)

- No `useEffect` for fetching server data. Use the framework loader or the data library.
- Request code and response-shape handling live outside components, in functions with no React import.
- Independent requests run together with `Promise.all`. Start a promise early and `await` it only in the branch that uses the value.
- Server data is never duplicated into local state, except a draft the user is editing.
- Validate untrusted responses at the boundary.
- Every data view has loading, empty and error states.

## Security (CRITICAL)

- No `dangerouslySetInnerHTML` without a sanitizer.
- Session tokens stay in `HttpOnly` cookies, never in web storage or a store.
- Hiding a control is not authorization. Every server function, action and endpoint checks who is calling inside itself. A route guard, layout or middleware in front of it does not count.
- A third-party script or embed loads only after the visitor's consent is read as granted. Consent that cannot be read counts as not granted.
- No secret reaches the client bundle.

## Errors (HIGH)

- Throw a typed error with a stable `code` and `status`, never a bare `new Error`.
- Keep the original as `cause` only inside server-only code. At a server function boundary, log the cause and rethrow an error without it.
- Narrow a caught error with one helper, `isAppError(error, code)`, on both sides of the server boundary. Never `instanceof`.
- Catch only where you add context, map to a public response or clean up. No empty `catch`: a swallowed failure needs a body that handles it, such as setting an error state the interface shows.
- Never show stack traces or internals to the user.
- One failure produces one notification.

## Forms (MEDIUM)

- One form library per app. Never add a second. A new form in a repo with none uses TanStack Form with a Zod schema. A form with no client-side logic uses React 19 form actions.
- The submit button is never `disabled`. While pending it shows that and ignores a second press.
- Each form validates against a schema, shared with the server where both are in the repo.
- The server validates again. Client validation is only feedback.

## Performance (MEDIUM)

- Fix re-renders by moving state down, then by passing `children`, and only then with `memo`, `useMemo` or `useCallback` for a re-render you measured. Skip all three where the React Compiler is on.
- Expensive initial state uses `useState(() => build())`.

## References

- Read [data-fetching.md](references/data-fetching.md) when loading or mutating data, or ordering awaits.
- Read [url-state.md](references/url-state.md) when state lives in the URL, such as filters, sorting and pages.
- Read [forms.md](references/forms.md) when building or changing a form, and for TanStack Form.
- Read [errors.md](references/errors.md) when defining, throwing or displaying errors.
- Read [security.md](references/security.md) when rendering user content, gating UI by role or exposing configuration.
- Read [performance.md](references/performance.md) when a view is slow or re-renders too much, or when adding images, a third-party script or a heavy dependency.
- Read [tanstack-query.md](references/tanstack-query.md) only if the repo uses TanStack Query.
