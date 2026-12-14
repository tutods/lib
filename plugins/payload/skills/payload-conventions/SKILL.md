---

name: payload-conventions
description: Conventions and pitfalls for Payload CMS 3 projects covering collection and field layout, access control, drafts and versions, hooks, uploads, auth, MCP servers, migrations and generated files. Use when adding or changing a collection, global, field, block, access rule, hook, endpoint, admin component, MCP tool or migration, or when reviewing such a diff. Complements the upstream payload skill (npx skills add payloadcms/skills), which documents the APIs.
license: MIT
---

# Payload conventions

These rules sit on top of the upstream `payload` skill. Install it separately for API reference: `npx skills add payloadcms/skills`. Where the two differ on generated types, commit and verify them as described here. The repo's own `AGENTS.md` and `CLAUDE.md` win over these rules, except the local-only checks of the plugin's hooks.

## Before changing code

- Read the installed `payload` version. Confirm internal or `@experimental` behaviour in `node_modules` before relying on it, and again on every upgrade.

## Collections and fields

- One collection or global config per file. Its own hooks, components and endpoints live beside it.
- Promote a field builder, hook or helper to a shared folder when a second collection imports it, not before.
- Several collections with the same shape get one factory that builds drafts, access, hooks and fields.
- Check whether a layout change moves data: unnamed tabs, rows and collapsibles do not, named tabs and groups do and need a migration.
- The entry file is named after the slug: `collections/<slug>/<slug>.ts`. Admin components are named exports referenced as `path#Name`, never default exports.

Detail: [references/collections-and-fields.md](references/collections-and-fields.md), [references/structure.md](references/structure.md)

## Admin UI

- Custom admin UI uses Tailwind without preflight, with one `@source` line per folder that holds classes.
- Pin the scale to pixels under one scope class, because Payload's root font size is 13px. Put the class on every portal content element too.
- A single-theme admin sets `admin.theme` and ships no second palette.
- A custom `Nav` builds its groups with `getNavGroups`. A dashboard `defaultLayout` keeps the `collections` widget. A widget queries with `overrideAccess: false`.

Detail: [references/admin-ui.md](references/admin-ui.md)

## Access control

- Access functions live in one module. Collections import them, no inline `access` callbacks.
- Every draft-enabled collection sets `access.readVersions`. Undefined means any logged-in user reads every draft through the versions endpoints.
- Local API calls for a user pass `overrideAccess: false`, `req`, and on updates `overrideLock: false` (it defaults to `true`).
- Sensitive fields get field-level access.
- A custom admin view or endpoint checks the session itself.
- First-user registration is open while the users collection is empty. Bootstrap the admin before the CMS is public.

## Drafts and hooks

- A draft save or autosave writes only the versions table. Side effects (cache purge, search index, webhooks) act only when the live document changes.
- On a draft collection `originalDoc` can be the latest draft. Read the live row to know whether a document is published.
- Skip derive-once hooks on autosave, or they freeze the first words typed.

Detail: [references/access-and-hooks.md](references/access-and-hooks.md)

## Uploads

- Decide the file type from the bytes, never from the client's name or MIME type.
- Sanitise SVG before it is stored.
- Guard file replacement in `beforeOperation`: Payload removes old files before `beforeChange` runs.

Detail: [references/uploads.md](references/uploads.md)

## MCP server

- A key acts as its owner. Custom tools pass `overrideAccess: false` themselves.
- New permissions default to off, custom tools included.
- Writes to draft collections save drafts. No publishing, no bulk operations, no deletes in a JSON-RPC batch.
- Linked user data is stripped from responses.

Detail: [references/mcp.md](references/mcp.md)

## Schema and codegen

- Set `push: false` on the database adapter. Every schema change ships with a generated migration in the same commit.
- Never hand-edit generated files: types, import map, the `(payload)` app routes. Generate migrations too; `PAYLOAD_HAND_MIGRATIONS=1` allows writing one by hand ([when that is justified](references/codegen-and-migrations.md#migrations)).
- After a field change: `payload migrate:create <name>`, `payload generate:types`, commit both.
- After adding or moving an admin component: `payload generate:importmap`.
- Run migrations and CLI writes against a local database only. The plugin's hook enforces this and has no opt-out for it. `PAYLOAD_LOCAL_HOSTS` names extra local hosts such as a compose service, never a remote server.
- The hook also blocks MCP writes to a remote CMS. Managing production content over MCP is a per-machine opt-in ([details](references/mcp.md#client-side)).

Detail: [references/codegen-and-migrations.md](references/codegen-and-migrations.md)

## Done

- Typecheck, lint and build pass.
- Generated types and migrations show no drift.
- Access changes are exercised as each role, anonymous included.
