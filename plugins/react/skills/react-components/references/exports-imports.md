# Exports and imports

## Exports

```ts
type DateStyle = 'short' | 'long';

function formatDate(value: string, style: DateStyle): string {}

export type { DateStyle };
export { formatDate };
```

- No scattered `export` keywords. The exception is an export a framework or tool can only read inline.
- In an app, a feature has one `index.ts` barrel listing its public API. It is the only barrel.
- A barrel exports only what has outside consumers.
- No `export * from` and no barrels elsewhere in an app. A package with several entry points declares `exports` subpaths. A published library keeps the entry point its package layout defines.

## Imports

- Code outside a feature imports its barrel, never a deep path.
- Inside a feature, import relatively when the target is at most one level up, otherwise through the alias. Never import the feature's own barrel.
- Group order: runtime builtins, external packages, alias imports, relative imports. Let the formatter sort within a group.
