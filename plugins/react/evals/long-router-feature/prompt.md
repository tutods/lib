---
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

I have a client-only React 19 app: TanStack Router with file-based routes, TanStack Query, Rsbuild, `zod` and `@tutods/components`. There is no server of ours, the browser calls a REST API. The import alias is `@/` for `src/`. The app already has `@/lib/env` exporting a validated `env.PUBLIC_API_URL`, an `apiFetch(path)` helper in `@/lib/api` that throws an `AppError` with code `UNAUTHORIZED` on a 401, `isAppError(error, code)` in `@/lib/errors`, and a router context with `queryClient` and `auth.isSignedIn`.

Build an `invoices` feature:

1. `/invoices` lists invoices from `GET /invoices?status=...` and is only reachable when signed in. Anyone else goes to `/login`.
2. A status filter with the values draft, sent and paid, each with a label shown to the user. The chosen status survives a page reload and can be shared as a link.
3. A line that says how many invoices match, shown only when there is at least one.

Do not look for existing files, there are none beyond what I listed. Reply with every file you would create, each under its path, code only.
