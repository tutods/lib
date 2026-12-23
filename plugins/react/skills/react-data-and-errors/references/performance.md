# Performance

- With the React Compiler on, skip manual memoization. See [react-19.md](../../react-components/references/react-19.md).
- Do not merge unrelated values into one state object.
- State derived from the previous state uses the functional setter, which keeps callbacks stable.
- A non-urgent update that re-renders a heavy tree goes through `startTransition`. A fast input that drives an expensive render reads through `useDeferredValue`.
- A long list uses `content-visibility: auto` with a fixed `contain-intrinsic-size`.
- Scroll and resize listeners are passive and registered once with a stable callback.
- On a measured hot path only: build a `RegExp` outside the loop and use a `Set` or `Map` for repeated membership checks, and fold a `filter` then `map` over a large array into one pass. Everywhere else the readable form stays.
- Prefer the standard library or a focused package over a kitchen-sink dependency.
- JSX passed as `children` does not re-render when the wrapper's own state changes:

```tsx
function Layout({ children }: { children: ReactNode }) {
  const [count, setCount] = useState(0);

  return (
    <div>
      <button type="button" onClick={() => setCount(current => current + 1)}>
        {count}
      </button>
      {children}
    </div>
  );
}
```

## Measuring

- Where the repo measures web vitals, judge a performance change by LCP, INP and CLS before and after, not by how the code reads. Never add a measuring library unasked.

## Images

- `loading="lazy"` and `decoding="async"` on images below the fold, not on the main above-the-fold image.
- Set dimensions or an aspect ratio to avoid layout shift.
- Modern formats, and `srcset` when display sizes really vary.
- Serve the smallest pre-generated size that covers the rendered width. Never send the original and let the browser scale it down.
- `sizes` describes the real layout at each breakpoint, such as `(min-width: 1024px) 33vw, 100vw` for a three-column grid. Never a blanket `100vw`.

## Code splitting

- Third-party scripts that the first paint does not need, such as analytics, chat and error reporting, load after hydration, never in the entry bundle.
- A module only one feature uses, such as an editor, a chart library or a large locale file, loads with a dynamic `import()` when the feature is activated. Preload it on hover or focus of the control that opens it.

- A change that grows the client bundle by more than 30% says why in the pull request, or loads the new code on demand.

When the router already splits by route, add no `React.lazy` around individual feature components. The exception is a heavy component that few visits need, such as an editor or a chart library.
