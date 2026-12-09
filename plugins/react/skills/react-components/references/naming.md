# Naming

## Files

- Kebab-case: `user-badge.tsx` exports `UserBadge`, `format-date.ts` exports `formatDate`.
- Inside a folder that already names the domain, the file drops the domain and the export keeps it: `features/users/api/get-all.ts` exports `getAllUsers`, `features/users/components/card.tsx` exports `UserCard`.
- No role suffixes such as `.schema.ts`, `.type.ts` or `.constant.ts`: the folder carries the role. Keep only suffixes with runtime or tooling meaning, such as `.server.ts` or `.test.ts`, one per file.
- Route and generated files follow their tool's naming.

## Identifiers

- PascalCase for components, types, enums and enum members.
- camelCase for functions, variables and properties.
- Hooks start with `use`.
- `SCREAMING_SNAKE_CASE` for shared lookup values and fixed configuration, including enum maps (`STATUS_LABELS`).
- Single-letter or abbreviated names only for standard terms such as `id` and `url`.
