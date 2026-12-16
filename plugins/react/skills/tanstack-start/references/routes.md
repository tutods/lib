# Routes

```tsx
export const Route = createFileRoute('/users/$userId')({
  loader: async ({ params }) => getUserById({ data: { id: params.userId } }),
  pendingComponent: UserSkeleton,
  notFoundComponent: UserNotFound,
  errorComponent: UserError,
  component: UserPage,
});
```

- `Route` comes first in the file.
- A skeleton lives with its feature and matches the loaded layout.
- Log caught errors in `onCatch` or the router's `defaultOnCatch`, not in the error component.
- `defaultOnCatch` logs the error's name and the pathname only. The message, stack and cause can hold internals.
- `defaultPreload: 'intent'` stays on in the router config.
- Start splits route components automatically. Do not add `createLazyFileRoute` files.
- Route filenames match URL segments. Code identifiers stay in the codebase's language.
- For a dynamic segment with sub-pages, use a folder, not underscore-escaped flat files. Give a `$param/` folder that has an `index.tsx` a `route.tsx` with `component: Outlet`, and add shared markup there only when the pages share a layout.
- `Link` sets `aria-current="page"` on parent links too. Breadcrumbs and menus pass `activeOptions={{ exact: true }}`, with `includeSearch: false` when search params such as a page number do not change which item is current. A menu item for the section around the page sets `aria-current="true"` itself.
- The router `Register` augmentation is the one place for `interface`.
- No `getRouteApi('/path')` outside route files. The path string is a back-reference a URL rename does not catch. A route file reads its own `Route.useLoaderData()` and `Route.useSearch()` and passes props down.
