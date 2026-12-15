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
- A feature's requests default to an `api/` folder with one request per file and its pure helpers to `helpers/`. A repo may use one `api.ts` per feature and a `utils/` folder instead. For barrels, see [exports-imports.md](exports-imports.md).
- Enforce the layer bans with lint rules where the linter can express them. For the cross-feature ban, which most linters cannot express, run `node scripts/check-feature-imports.mjs` from this skill's folder in the repo's gate. It takes `--features <dir>` (default `src/features`) and `--alias <prefix>` (default `@/features`, repeat it for each alias that reaches the features folder, such as `~/features`) and exits 1 listing each offending import.

## Promotion

Everything starts inside its feature. It moves up only when a second feature needs it.

## Splitting

Split a file when:

- its exports serve different consumers,
- it mixes layers (data with logic, fetching with UI, server with client code),
- a component holds sub-components, or
- it passes about 150 lines for a component or 250 for a module.

Delete a module when removing it makes the code simpler instead of spreading its complexity.
