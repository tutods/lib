---

name: payload-admin
description: Rules for a Payload CMS 3 app hosted on Next.js, covering custom admin components, server and client components, server actions, custom endpoints, collection hooks, access control and generated files. Use when editing collections, globals, fields, hooks, endpoints, admin components or views in a project that depends on payload and @payloadcms/next. Not for a public Next.js site and not for the frontend that reads the CMS.
license: MIT
---

# Payload admin on Next.js

Applies only when the project depends on `payload` and `@payloadcms/next`. The repo's own `AGENTS.md`, `CLAUDE.md` and linter config win over these rules.

Next.js is only the shell that serves the admin and the API here. Load `typescript` for every file and `react-components` for an admin component. Payload and Next.js both change between minors, so read the installed version's docs before using an API you have not seen in this repo.

Each section carries an impact tag (CRITICAL, HIGH, MEDIUM or LOW) and sections run highest first. When rules compete or time is short, the higher tag wins.

## Access and trust (CRITICAL)

- A server action or a custom admin view authenticates and authorizes itself: `payload.auth({ headers: await headers() })`, then a role or state check. A signed-in user is not enough: every role can reach the admin, so check the role the action needs. The admin route guard does not cover it.
- A custom endpoint checks `req.user` and the permission before it reads or writes anything.
- A Local API call made for a user passes `overrideAccess: false` and `user`, so collection access and hooks still run. The default skips access control.
- Collections, globals and fields take `access` from named predicates in one module, never an inline callback.
- Field-level `access` on a sensitive field sets `read` as well as `update`. `update` alone still returns the value.
- Input to a server action or endpoint is `unknown` until a schema parses it.

## Generated files (HIGH)

- Never edit the scaffolded `app/(payload)/**` files, the generated types, the import map or a generated migration by hand. Change the source and run the generator.
- After moving an admin component or changing its path string, regenerate the import map.
- A schema change ships as a migration created by the migrate command. Never rely on schema push outside local development.

## Admin components (HIGH)

- A custom component is registered in the config as a path string, `'@/path/to/file#ExportName'`, never imported there.
- A component is a server component by default. Add `'use client'` only to the file that uses state, a handler or a Payload client hook.
- A server component with interactive parts keeps the server shell in `index.tsx` and the client parts in `partials/`.
- Type props with Payload's own types for that slot, such as `UIFieldServerProps`, `TextFieldClientProps` or `DefaultCellComponentProps`. Never a hand-written copy.
- No `'use server'` or `'use client'` outside admin components and their actions. Hooks, endpoints, access functions and config are plain server modules.

## Hooks (MEDIUM)

- A Payload hook is not a React hook: camelCase, no `use` prefix.
- A hook that writes back to Payload sets a flag on `context` and returns early when it sees it, or it recurses. Namespace the key, since every hook shares `context`.
- Pass `req` to every Local API call and helper made from a hook, so the work joins the request's transaction.
- Derive a field value in `beforeValidate` or `beforeChange`, never in `afterChange` with a second write.
- A side effect such as search indexing or cache revalidation runs after the transaction commits, never inside a hook whose write can still roll back.
- No network request in a hook unless the editor must wait for its result.

## Structure (MEDIUM)

- A collection lives in `collections/<slug>/<slug>.ts`, with `hooks/`, `fields/`, `components/`, `endpoints/` and `helpers/` beside it, each created when it has a file. Globals follow the same shape.
- Code starts in its collection's folder and moves to a shared folder when a second collection imports it.
- A collection never imports another collection's folder.

## References

- Read [components.md](references/components.md) when writing an admin field, cell, view, widget or provider, or a server action.
- Read [hooks-and-endpoints.md](references/hooks-and-endpoints.md) when writing a collection hook, a custom endpoint or an access function.
