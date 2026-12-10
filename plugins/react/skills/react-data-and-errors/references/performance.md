# Performance

- Do not merge unrelated values into one state object.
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

## Images

- `loading="lazy"` and `decoding="async"` on images below the fold, not on the main above-the-fold image.
- Set dimensions or an aspect ratio to avoid layout shift.
- Modern formats, and `srcset` when display sizes really vary.

## Code splitting

When the router already splits by route, add no `React.lazy` around individual feature components. The exception is a heavy component that few visits need, such as an editor or a chart library.
