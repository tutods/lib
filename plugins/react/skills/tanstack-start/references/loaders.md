# Loaders

```tsx
export const Route = createFileRoute('/items/')({
  validateSearch: itemsSearchSchema,
  loaderDeps: ({ search }) => ({ page: search.page }),
  loader: async ({ deps }) => {
    const [items, categories] = await Promise.all([getAllItems({ data: deps }), getAllCategories()]);

    return { items, categories };
  },
  component: ItemsPage,
});
```

- `validateSearch` is a schema, never a hand-written parser with `as` casts. Give each search param a `.catch()` fallback so a bad URL renders the default view.
- Without `loaderDeps`, the loader does not re-run when search values change.
- Environment-dependent work goes in a server function that the loader calls.
- Read loader data from the route. Never copy it into state.
- A server function throws the app's not-found error for a missing record and never imports the router, so a server route or a script can call it too. The loader maps that error to `notFound()` and rethrows the rest:

```tsx
loader: async ({ params }) => {
  try {
    return await getPostBySlug({ data: { slug: params.slug } });
  } catch (error) {
    if (isAppError(error, 'NOT_FOUND')) {
      throw notFound();
    }

    throw error;
  }
},
```

- Throw `notFound()` directly in the loader for route-level conditions, such as a page past the last one.
- For non-critical data, return the promise unawaited and render it with `Await` inside `Suspense`.
