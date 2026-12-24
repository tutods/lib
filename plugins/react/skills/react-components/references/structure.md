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
- A feature's requests default to an `api/` folder with one request per file and its pure helpers to `helpers/`. A repo may use one `api.ts` per feature and a `utils/` folder instead. For barrels, see [exports-imports.md](../../typescript/references/exports-imports.md).
- A request or server function the whole app uses, such as site settings or navigation, lives in a top-level `src/api/` folder under the same rules as a feature's `api/`. A feature may import it. It never imports a feature.
- Only the data layer (`api/` folders and the configured client) imports the CMS or backend SDK. Components, hooks and routes call a request function. A check enforces it.
- A feature's skeletons live in its `skeletons/` folder and its stores in `stores/`.
- Feature folders, files and identifiers stay in the codebase's language, even when the route URL is in the site's language: `routes/noticias/$slug.tsx` renders `features/news/`.
- Never edit a generated file by hand, such as `routeTree.gen.ts` or generated CMS types. Change the source and run the generator.
- Enforce the layer bans with lint rules where the linter can express them. For the cross-feature ban, which most linters cannot express, run `tutods-check-feature-imports` from `@tutods/biome-config` in the repo's gate and CI. It takes `--features <dir>` (default `src/features`) and `--alias <prefix>` (default `@/features`, repeat it for each alias that reaches the features folder, such as `~/features`) and exits 1 listing each offending import.

## Enforcement

- A convention a pattern can detect gets a check, never only a sentence in the docs: a lint rule first, a script in the repo's gate when the linter cannot express it.
- The size limits below run as a check with a baseline of the files already over. The baseline only shrinks. Run `tutods-check-file-size` from `@tutods/biome-config` in the repo's gate and CI. It takes `--root <glob>` (default `src`, repeat it in a monorepo, such as `apps/*/src`), `--baseline <file>` (default `scripts/file-size-baseline.txt`, one path per line), `--component-limit` and `--module-limit`. It exits 1 for a file over its limit and for a baseline line that is gone or back within the limit.
- Barrel files are a lint rule: Biome's `noBarrelFile` and `noReExportAll`. File names are `useFilenamingConvention`.
- In Biome, an override replaces a rule's whole options object. An override that adds one name to `noRestrictedImports` repeats every name the base config bans, or the base bans stop applying to those files.

## Promotion

Everything starts inside its feature. It moves up only when a second feature needs it.

## Splitting

Split a file when:

- its exports serve different consumers,
- it mixes layers (data with logic, fetching with UI, server with client code, configuration with hooks and constants),
- a component holds sub-components, or
- it passes about 150 lines for a component or 250 for a module.

Delete a module when removing it makes the code simpler instead of spreading its complexity.
