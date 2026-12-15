# Loaders

```tsx
export const Route = createFileRoute('/items/')({
  validateSearch: itemsSearchSchema,
  loaderDeps: ({ search }) => ({ page: search.page }),
  loader: async ({ deps }) => {
    const [items, categories] = await Promise.all([getAllItems({ data: deps }), getAllCategories()]);

    return { items, categories };
  },
  pendingComponent: ItemsSkeleton,
  component: ItemsPage,
});
```

- `validateSearch` is a schema, never a hand-written parser with `as` casts. Give each search param a `.catch()` fallback so a bad URL renders the default view.
- Without `loaderDeps`, the loader does not re-run when search values change.
- Environment-dependent work goes in a server function that the loader calls.
- Read loader data from the route. Never copy it into state.
- Let the server function throw `notFound()` for a missing record, so the loader needs no null check. Throw it in the loader only for route-level conditions, such as a page past the last one.
- For non-critical data, return the promise unawaited and render it with `Await` inside `Suspense`.
