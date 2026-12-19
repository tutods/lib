# Exports and imports

## Exports

```ts
type DateStyle = 'short' | 'long';

function formatDate(value: string, style: DateStyle): string {}

export type { DateStyle };
export { formatDate };
```

- No scattered `export` keywords. The exception is an export a framework or tool can only read inline.
- Mark an export kept only for a tool or framework with the `@internal` JSDoc tag, which the unused-code checker reads.
- An app has no barrels: no `index.ts` that re-exports siblings and no `export * from`. Import from the file that defines the symbol. Barrels defeat tree shaking, slow the dev server and hide cross-feature imports, so a lint rule bans those imports directly.
- A package with several entry points declares `exports` subpaths. A published library keeps the entry point its package layout defines.
- A repo may opt into feature barrels instead, and its `AGENTS.md` says so: each feature has one `index.ts` listing its public API, exporting only what has outside consumers, and it is the only barrel. Never mix the two in one repo.

## Imports

- Where the repo opts into feature barrels, code outside a feature imports its barrel, never a deep path.
- Inside a feature, import relatively when the target is at most one level up, otherwise through the alias. Never import the feature's own barrel.
- Group order: runtime builtins, external packages, alias imports, relative imports. Let the formatter sort within a group.
