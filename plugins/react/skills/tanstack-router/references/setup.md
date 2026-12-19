# Setup

## Router and query client

```tsx
type RouterContext = {
  queryClient: QueryClient;
};

function createAppClients() {
  const queryClient = new QueryClient({
    defaultOptions: { queries: { staleTime: 30_000 } },
  });

  const router = createRouter({
    routeTree,
    context: { queryClient },
    defaultPreload: 'intent',
    defaultPreloadStaleTime: 0,
    defaultPendingComponent: PagePending,
    defaultErrorComponent: PageError,
    defaultNotFoundComponent: PageNotFound,
    scrollRestoration: true,
  });

  return { queryClient, router };
}

export type { RouterContext };
export { createAppClients };
```

- The root route is `createRootRouteWithContext<RouterContext>()`.
- The router `Register` augmentation is the one place for `interface`.
- Retry is off for client errors: a 4xx answer does not change on a second try.

## Loader

```tsx
export const Route = createFileRoute('/customers/')({
  validateSearch: customersSearchSchema,
  loaderDeps: ({ search }) => search,
  loader: ({ context, deps }) => context.queryClient.ensureQueryData(customerListOptions(deps)),
  component: CustomersPage,
});
```

A literal `{ queryKey, queryFn }` in the loader hashes to a different cache entry than the hook's, so the page fetches twice. Import the shared `queryOptions`.

## Guard

```tsx
export const Route = createFileRoute('/_authenticated')({
  beforeLoad: async ({ context, location }) => {
    try {
      await context.queryClient.ensureQueryData(sessionOptions);
    } catch (error) {
      if (isAppError(error, 'UNAUTHORIZED') || isAppError(error, 'FORBIDDEN')) {
        throw redirect({ to: '/login', search: { next: location.href } });
      }

      throw error;
    }
  },
  errorComponent: SessionCheckError,
});
```

- `beforeLoad` also runs on preload, so it has no side effect beyond throwing `redirect`.
- The sign-in route has the inverse guard: a signed-in visitor is sent to the app.
- A permission check for one section is a `beforeLoad` on that section's layout route, reading the same session data.

## A 401 during use

- One handler, in the query cache `onError` or the HTTP client's response interceptor.
- It ignores the session query, clears the query cache and navigates to sign-in with the current path.
- It navigates through the router. A full page load is the fallback when the router is not ready.

## Tests

- Render the real router and a fresh query client from the factory, inside the same providers the app uses.
- Set the starting URL through the router's history, not by mocking the router.
- Answer requests with MSW, covering signed out, forbidden, a 401 during use and a failed session check.
