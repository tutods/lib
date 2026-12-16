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
- Keep the default `strict` option on `createServerFn`. Never set `strict: { output: false }`.
- Thrown errors are serialized to the client, so a thrown error carries nothing private.
- Module state on the server is shared by every request. Never keep a user, session, locale or other per-request value in it. A cache of public data is fine.

## Loaders (HIGH)

- Loaders run on the server and the client. No `process.env` or secrets in them.
- `loaderDeps` lists every search value the loader reads.
- Missing records throw `notFound()`.

## Routes (MEDIUM)

- Route folders hold route files only. UI, skeletons and data come from features.
- A route file owns the route declaration, loader and search wiring, `head`, error and not-found components, and thin page composition.
- `export const Route` is the one inline export. The page component stays private to the file.
- Every route with a `loader` has a `pendingComponent`.

## References

- Read [routes.md](references/routes.md) when adding or restructuring a route.
- Read [loaders.md](references/loaders.md) when writing a loader or handling search params.
- Read [server-functions.md](references/server-functions.md) when writing server functions or server-only or client-only code.
- Read [server-routes.md](references/server-routes.md) when writing an HTTP endpoint for outside callers, such as a webhook.
