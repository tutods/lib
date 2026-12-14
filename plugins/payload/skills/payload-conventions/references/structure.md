# Structure

Organise the CMS by collection. The repo's own `AGENTS.md` wins where it names a different layout.

## Layout

```text
src/
  collections/<slug>/   one folder per collection, entry file <slug>.ts
  globals/<slug>/       one folder per global, entry file <slug>.ts
  access/               access functions used by two or more collections
  fields/               field builders used by two or more collections
  hooks/                hooks used by two or more collections
  lib/                  infrastructure with two or more consumers
  components/admin/     global admin chrome: nav, dashboard, graphics
  migrations/           generated or hand-written, registered in one index
  payload.config.ts
```

- The entry file is named after the slug: `collections/news/news.ts`. Never `index.ts` or `config.ts`. The folder is named after the slug too.
- Subfolders are created when their first file lands: `components/`, `hooks/`, `utils/`, `endpoints/`, `fields/`, `enums/`, `constants/`, `types/`, `helpers/`, `tasks/`. No empty scaffolding.
- Files inside a collection folder drop the slug and the export keeps it: `collections/orders/components/print-button.tsx` exports `OrdersPrintButton`.
- `payload.config.ts` is the only importer of a collection or global folder. No barrels.
- Every endpoint lives in its owner's `endpoints/`. There is no top-level `endpoints/`.
- A capability that no single collection owns, and that spans an endpoint, server logic and admin UI, may get its own `features/<name>/` folder.
- Pure functions with no Payload or runtime calls go to the collection's `utils/`, or to `lib/utils/` once shared.

## Promotion

Code starts in its collection or global folder. It moves up to `fields/`, `hooks/`, `access/`, `lib/` or `components/admin/` only when a second collection, global or file outside the folder imports it. The rule runs in reverse too: shared code whose consumers end up in one folder moves into that folder.

## Import direction

| Folder | May import |
| --- | --- |
| `lib/` | `lib/`, the env module, shared packages |
| `fields/`, `hooks/`, `access/` | `lib/`, the env module, shared packages, their own folder |
| `collections/<slug>/`, `globals/<slug>/` | `lib/`, `fields/`, `hooks/`, `access/`, `components/`, the env module, shared packages, their own folder. Never another slug folder |
| `components/admin/` | `lib/`, `components/` |
| `payload.config.ts` | collection and global entry files, the env module, `lib/` bootstrap code |

Enforce it with lint rules where the linter can express it, and check the rest in review.

## Admin components

- Global admin chrome, and a component used by two or more collections, lives in `components/admin/`.
- A component used by one collection lives in `collections/<slug>/components/`. A feature's own components live in that feature.
- Never leave one loose under `components/`.
- Admin components are named exports, referenced as `path#Name` in `admin.components`, for example `@/collections/orders/components/print-button#OrdersPrintButton`. Never a default export.
- A path string is not an import. Moving a component means updating the string and regenerating the import map.
- A stylesheet that scans component folders needs an `@source` line for each one that holds classes. See [admin-ui.md](admin-ui.md).

## Default exports

Default exports stay off, except where a framework requires one: `payload.config.ts`, framework config files and the generated route files of the admin app.

## JSDoc

Every exported collection, global, field builder, hook and access function gets a multiline JSDoc block that states its purpose in one to three sentences. A config's block names what the collection holds and who edits it.
