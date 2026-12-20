---

name: tanstack-start
description: Route file, loader, server function and execution boundary rules for TanStack Start apps only. Use when editing routes, loaders, search params or createServerFn code in a project that depends on @tanstack/react-start. Do not apply it to plain React apps or other frameworks.
license: MIT
---

# TanStack Start

Applies only when the project depends on `@tanstack/react-start`. The repo's own `AGENTS.md`, `CLAUDE.md` and linter config win over these rules.

Each section carries an impact tag (CRITICAL, HIGH, MEDIUM or LOW) and sections run highest first. When rules compete or time is short, the higher tag wins.

## Server code (CRITICAL)

- No `"use client"` or `"use server"` directives.
- Server functions live in their feature, never inside a route or component file.
- `GET` for reads, `POST` for writes.
- Attach a schema with `.validator()` before `.handler()`.
- Every server function checks who is calling inside its handler. A `beforeLoad` guard on the route does not protect it.
- A missing record throws the app's not-found error (`AppError` with code `NOT_FOUND`), never the router's `notFound()`. The loader maps it.
- Keep the default `strict` option on `createServerFn`. Set `strict: { output: false }` only on a function that returns CMS or SDK documents whose types fail the serializable check, and state that reason once in the repo's docs.
- A `.server.ts` module is imported only from another `.server.ts` module, a `createServerFn` handler or a route's `server.handlers`.
- Thrown errors are serialized to the client, so a thrown error carries nothing private.
- Module state on the server is shared by every request. Never keep a user, session, locale or other per-request value in it. A cache of public data is fine.

## Loaders (HIGH)

- Loaders run on the server and the client. No `process.env` or secrets in them.
- `loaderDeps` lists every search value the loader reads.
- A loader turns the not-found error of a server function into `notFound()` with `isAppError(error, 'NOT_FOUND')` and rethrows anything else.

## Routes (MEDIUM)

- Route folders hold route files only. UI, skeletons and data come from features.
- A route file is named after its URL segment. The feature it renders is named in the codebase's language: `routes/noticias/$slug.tsx` renders `features/news/`.
- A route file owns the route declaration, loader and search wiring, `head`, error and not-found components, and thin page composition.
- `export const Route` is the one inline export. The page component stays private to the file.
- The router sets one `defaultPendingComponent`. A route adds its own `pendingComponent` only when its page has a distinct layout worth a skeleton.
- Never edit `routeTree.gen.ts`. Change the route files and let the generator write it.
- A renamed public route keeps its old path as a permanent redirect: `redirect({ to, statusCode: 301 })`, since the default status is 307.

## References

- Read [routes.md](references/routes.md) when adding or restructuring a route.
- Read [loaders.md](references/loaders.md) when writing a loader or handling search params.
- Read [server-functions.md](references/server-functions.md) when writing server functions or server-only or client-only code.
- Read [server-routes.md](references/server-routes.md) when writing an HTTP endpoint for outside callers, such as a webhook.
- Read [bundlers.md](../tanstack-router/references/bundlers.md) when touching the bundler config, an environment variable, a path alias, Tailwind setup or an SVG import, in Vite or in Rsbuild and Rspack.
