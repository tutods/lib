---

name: payload-conventions
description: Conventions and pitfalls for Payload CMS 3 projects. Use when adding or changing a collection, global, field, block, access rule, hook, endpoint, admin component, MCP tool or migration, or when reviewing such a diff. Complements the upstream payload skill, which documents the APIs.
license: MIT
---

# Payload conventions

These rules sit on top of the upstream `payload` skill. Install it separately for API reference: `npx skills add payloadcms/skills`. Where the two differ on generated types, commit and verify them as described here. The repo's own `AGENTS.md` and `CLAUDE.md` win over these rules, except the local-only checks of the plugin's hooks.

## Before changing code

- Read the installed `payload` version. Confirm internal or `@experimental` behaviour in `node_modules` before relying on it, and again on every upgrade.

## Collections and fields

- One collection or global config per file. Its own hooks, components and endpoints live beside it.
- Promote shared code on its second consumer, not before.
- Several collections with the same shape get one factory that builds drafts, access, hooks and fields.
- Check whether a layout change moves data: unnamed tabs, rows and collapsibles do not, named tabs and groups do and need a migration.
- Entry file `collections/<slug>/<slug>.ts`. Admin components are named exports referenced as `path#Name`.

Detail: [references/collections-and-fields.md](references/collections-and-fields.md), [references/structure.md](references/structure.md)

## Admin UI

- Custom admin UI uses Tailwind without preflight and pins the scale to pixels under one scope class.
- A single-theme admin sets `admin.theme` and ships no second palette.
- An admin component is a server component by default. Add `'use client'` only to the file that uses state, a handler or a Payload client hook, and keep those client parts in `partials/` beside the server shell.
- `'use server'` and `'use client'` appear only in admin components and their actions. Hooks, endpoints, access functions and config are plain server modules.
- `getNavGroups` and `admin.dashboard` are internal or experimental, so recheck them on every upgrade. A widget passes `req` with `overrideAccess: false`.

Detail: [references/admin-ui.md](references/admin-ui.md)

## Editor experience

- A field whose label does not say what it is for gets `admin.description`, in every admin language.
- A field that does not apply is hidden with `admin.condition`, which also skips its validation but neither clears the stored value nor limits access.
- A custom `validate` replaces the built-in one, so it calls the built-in first, and its message says how to fix the value.
- A slow validator returns early on `event: 'onChange'` and does its work on save. A draft save skips validation unless `versions.drafts.validate` is set.
- An array sets `admin.components.RowLabel`: text from the row, else its number (`useRowLabel().rowNumber` starts at 0).
- A collection editors browse sets `admin.defaultColumns` and `admin.listSearchableFields`, and each searched field is indexed.
- A field of no use as a column sets `admin.disableListColumn`, and one of no use as a filter sets `admin.disableListFilter`. Rich text, JSON and internal bookkeeping fields usually set both.
- A custom control has an accessible name, works by keyboard and shows focus. One that opens a popover or drawer returns focus on close. State never rests on colour alone, and a status change is announced.
- A custom component that loads data handles empty and error, and shows loading when it loads in the browser.
- A client field component that needs another field's live value reads it through `useFormFields` with a narrow selector, so it re-renders only for that value.
- A new root view wraps itself in `DefaultTemplate`. A view that replaces a built-in screen, or sits under a collection or global, already has a template.

Detail: [references/editor-experience.md](references/editor-experience.md)

## Access control

- Access functions live in one module. Collections import them, no inline `access` callbacks.
- Every draft-enabled collection sets `access.readVersions`. Undefined means any logged-in user reads every draft through the versions endpoints.
- Local API calls for a user pass `overrideAccess: false`, `req`, and on updates `overrideLock: false` (it defaults to `true`).
- An internal, staff-only or otherwise sensitive field gets field-level access that sets `read` as well as `update`: `update` alone still returns the value to everyone who can read the document. When the request does not name who may read such a field, set `read` to the predicate that guards `update` and say so, rather than leaving it open with a comment.
- A custom admin view, server action or endpoint authenticates itself (`payload.auth` with the request headers, or `req.user`) and checks the role it needs. A signed-in user is not enough, since every role reaches the admin, and the admin route guard does not cover it.
- Input to a server action or endpoint is `unknown` until a schema parses it.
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
- A replaced file takes the new file's name. To keep the URL, `beforeOperation` sets `req.file.name` to the stored name and `args.overwriteExistingFiles` to `true`.
- A storage plugin adds fields such as `prefix`, and drops them when it is off. Always register it, switch it with `enabled`, and set `alwaysInsertFields: true`, or migrations generated without the bucket miss a column.

Detail: [references/uploads.md](references/uploads.md)

## MCP server

- A key acts as its owner. Custom tools pass `overrideAccess: false` themselves.
- New permissions default to off, custom tools included.
- Writes to draft collections save drafts. No publishing, no bulk operations.
- A JSON-RPC batch is refused whole when it holds a tool that writes on the shared `req`, and always when localization is on.
- Linked user data is stripped from responses.

Detail: [references/mcp.md](references/mcp.md)

## Schema and codegen

- Set `push: false` on the database adapter. Every schema change ships with a generated migration in the same commit.
- Never hand-edit generated files: types, import map, the `(payload)` app routes. The admin stylesheet Payload scaffolds there (`custom.scss` or `custom.css`) is the hand-written exception. Generate migrations too; `PAYLOAD_HAND_MIGRATIONS=1` allows writing one by hand ([when that is justified](references/codegen-and-migrations.md#migrations)).
- After a field change: `payload migrate:create <name>`, `payload generate:types`, commit both.
- After adding or moving an admin component: `payload generate:importmap`.
- Run migrations and CLI writes against a local database only. The plugin's hook enforces this and has no opt-out for it. `PAYLOAD_LOCAL_HOSTS` names extra local hosts such as a compose service, never a remote server.
- The hook also blocks MCP writes to a remote CMS. Managing production content over MCP is a per-machine opt-in ([details](references/mcp.md#client-side)).

Detail: [references/codegen-and-migrations.md](references/codegen-and-migrations.md)

## Done

- Typecheck, lint and build pass.
- Generated types and migrations show no drift.
- Access changes are exercised as each role, anonymous included.
