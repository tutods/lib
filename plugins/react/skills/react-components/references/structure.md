# Structure

For apps. A component library follows its own package layout.

## Layers

Imports flow one way:

```text
shared and lib -> app-wide components, hooks and providers -> features -> routes
```

- One folder per feature, owning its requests, components, hooks, schemas, constants and types. Create a subfolder only when it has a file.
- Routes are thin. UI and data access come from features.
- A feature never imports another feature. Compose features in the route, or promote what both need.
- Shared data (types, enums, constants, schemas) stays apart from functions. A utility folder is pure: no domain code, no React.
- `lib/utils` holds pure functions only: no side effects, no React, no CMS or network runtime imports. A type-only import is fine. A file there that exports a constant with no function around it belongs in a `constants/` folder.
- Role folders named `enums/`, `types/`, `schemas/` and `constants/` exist at the shared level and, created on demand, inside a feature. A label map sits in the same file as its enum.
- Enforce the layer bans with lint rules where the linter can express them.

## Defaults and repo variants

The default is one folder per feature with an `api/` folder (one request or server function per file, named after the symbol minus the domain), a `helpers/` folder for feature-local functions, and one barrel, `index.ts`, as the feature's public door. See [exports-imports.md](exports-imports.md).

A repo may choose differently, and its own `AGENTS.md` wins:

- One `api.ts` per feature for its server functions and fetchers, and a `utils/` folder for pure helpers instead of `api/` and `helpers/`.
- No barrels at all, with features imported by direct path and the boundaries enforced by lint.

Pick one variant per repo and apply it everywhere.

## Promotion

Everything starts inside its feature. It moves up only when a second feature needs it.

## Splitting

Split a file when:

- its exports serve different consumers,
- it mixes layers (data with logic, fetching with UI, server with client code),
- a component holds sub-components, or
- it passes about 150 lines for a component or 250 for a module.

Delete a module when removing it makes the code simpler instead of spreading its complexity.
