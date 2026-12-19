---

name: tanstack-router
description: Route, loader, auth guard and environment rules for client-only React apps on TanStack Router without TanStack Start. Use when editing routes, the router setup, loaders, search params or route guards in a project that depends on @tanstack/react-router and not on @tanstack/react-start. For a TanStack Start app use tanstack-start instead.
license: MIT
---

# TanStack Router, client-only

Applies only when the project depends on `@tanstack/react-router` and not on `@tanstack/react-start`. The repo's own `AGENTS.md`, `CLAUDE.md` and linter config win over these rules.

The whole app runs in the browser and talks to a separate API. Load `react-data-and-errors` for requests and TanStack Query, and `typescript` for every file.

Each section carries an impact tag (CRITICAL, HIGH, MEDIUM or LOW) and sections run highest first. When rules compete or time is short, the higher tag wins.

## No server (CRITICAL)

- Everything in the bundle is public. No secret, private key or server-only URL in the code or in a build-time variable.
- No server functions and no loader that needs a server at request time. All data comes from the API through the HTTP client.
- The session lives in an `HttpOnly` cookie the API sets. Never keep a token in web storage, a store or the router context. When the API cannot set a cookie, say so and keep the token in memory only, never in web storage.
- A route guard shapes the interface. The API still authorizes every request.

## Auth (HIGH)

- The current user comes from one session query, shared by the guards and the interface.
- Guard in `beforeLoad` on a pathless layout route, never in a component or a `loader`.
- The guard awaits the session query and throws `redirect` only for a 401 or 403. Any other failure rethrows, so the route's error component can offer a retry.
- A 401 during use is handled in one place, the query cache `onError` or the HTTP client's interceptor: clear the cache, then navigate to sign-in with the path to return to. That handler skips the session query itself, or it loops.
- A return path taken from the URL after sign-in is a relative path on this site.

## Routes and loaders (HIGH)

- File-based routes with the router plugin and `autoCodeSplitting`. A repo whose routes are already defined in code keeps that.
- Never edit `routeTree.gen.ts`.
- The router context carries the `queryClient`, through `createRootRouteWithContext`.
- A loader calls `context.queryClient.ensureQueryData(options)` with the same `queryOptions` the hook uses, so preloading warms data and both share one cache entry.
- `validateSearch` is a schema and `loaderDeps` lists every search value the loader reads.
- The router sets `defaultPreload: 'intent'` and `defaultPreloadStaleTime: 0`, so the query's `staleTime` decides reuse.
- The router sets default pending, error and not-found components. A route adds its own only for a distinct layout.

## Structure (MEDIUM)

- Route files are thin: route declaration, search and loader wiring, and the page composed from a feature.
- One factory creates the query client and the router together. The entry file and the tests both call it.
- The router plugin already splits every route. Add no `React.lazy` around a feature component, except a heavy one few visits need.
- Devtools load lazily and only in development.

## Environment (MEDIUM)

- Public variables are read in one module that parses them with a schema when the app loads, and the rest of the code imports that module.
- A missing variable fails loudly, at build time where the bundler can check it. No silent fallback to a localhost URL.

## References

- Read [setup.md](references/setup.md) when creating the router, a guard or the 401 handler, or when testing a route.
- Read [bundlers.md](references/bundlers.md) when touching the bundler config, an environment variable, a path alias, Tailwind setup or an SVG import, in Vite or in Rsbuild and Rspack.
