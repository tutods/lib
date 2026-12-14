# Naming

## Files

- Kebab-case: `user-badge.tsx` exports `UserBadge`, `format-date.ts` exports `formatDate`.
- Inside a folder that already names the domain, the file drops the domain and the export keeps it: `features/users/api/get-all.ts` exports `getAllUsers`, `features/users/components/card.tsx` exports `UserCard`.
- Inside a folder that names a role, the file drops the role and the export adds it: `endpoints/review.ts` exports `reviewEndpoint`.
- A component folder with one file is flattened into that file: `components/detail.tsx`, not `components/detail/detail.tsx`. A component folder with sub-folders keeps the component in `index.tsx`.
- No role suffixes such as `.schema.ts`, `.type.ts` or `.constant.ts`: the folder carries the role. Keep only suffixes with runtime or tooling meaning, such as `.server.ts` or `.test.ts`, one per file.
- A folder that holds a single file is flattened: `badge/index.tsx` becomes `badge.tsx`.
- A file that groups related helpers or hooks is named after their domain, not one export.
- Route and generated files follow their tool's naming.

## Identifiers

- PascalCase for components, types, enums and enum members.
- camelCase for functions, variables and properties.
- React hooks start with `use`. Other kinds of hook, such as CMS lifecycle hooks, do not.
- `SCREAMING_SNAKE_CASE` for shared lookup values and fixed configuration, including enum maps (`STATUS_LABELS`).
- Single-letter or abbreviated names only for standard terms such as `id` and `url`.
- Icons from `lucide-react` keep their `Icon` suffix at the import: `SearchIcon`, never `Search`, which collides with components of the same name.
