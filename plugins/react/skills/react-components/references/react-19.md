# React 19

Skip on React 18 or earlier. The repo's form library and data library win over the primitives here: use these where the repo has none, or for a form that needs no schema.

## Forms and mutations

- A form that posts to your own request code takes a function as `action`. React resets uncontrolled fields after it succeeds and tracks the pending state.
- `useActionState(action, initialState)` holds the result and the pending flag of that action. Return the error or the success value from the action. Do not set it from a `try`/`catch` in a handler.
- A submit button is never `disabled`, which takes it out of the tab order and hides why nothing happens. While pending it sets `aria-disabled`, changes its label and ignores a second press.
- `useFormStatus()` reads the pending state of the parent `<form>` from a child, such as a submit button. It must render inside the form.
- `useOptimistic(value, reducer)` shows the expected result while the request runs and falls back to the real value when it settles. Pair it with a failure message in a `role="status"` region.
- Validation and `aria-describedby` wiring follow [forms.md](../../react-data-and-errors/references/forms.md) and the accessibility rules, whichever way the form submits.

```tsx
function ignorePress(event: MouseEvent<HTMLButtonElement>) {
  event.preventDefault();
}

function NewsletterForm() {
  const [state, submit, isPending] = useActionState(subscribe, { message: '' });

  return (
    <form action={submit}>
      <label htmlFor="email">Email</label>
      <input id="email" name="email" type="email" required aria-describedby="email-status" />
      <button type="submit" aria-disabled={isPending} onClick={isPending ? ignorePress : undefined}>
        {isPending ? 'Subscribing…' : 'Subscribe'}
      </button>
      <p id="email-status" role="status">
        {state.message}
      </p>
    </form>
  );
}
```

## Reading a promise in render

- `use(promise)` suspends until the promise settles. The promise comes from a loader, a cache or a parent, never created in the same render, or it restarts on every render.
- Put a `Suspense` boundary above it for the loading state and an error boundary for the failure, so the view still has loading, empty and error states.

## Memoization

- Where the repo runs the React Compiler (`babel-plugin-react-compiler` or the framework's `reactCompiler` option), write plain code: no `memo`, `useMemo` or `useCallback` unless a measured case needs one, and leave existing ones alone.
- Without the compiler, memoization follows the performance rules: move state down, pass `children`, then memoize what you measured.
