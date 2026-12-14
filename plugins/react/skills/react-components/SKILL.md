---

name: react-components
description: Conventions for React 19 and TypeScript code covering component shape, state placement, effects, exports, imports, file naming, folder structure, JSDoc, functions and types. Use when writing, editing, moving or reviewing React components, hooks and their props in a React app or component library. Not for server-only or CMS config code.
license: MIT
---

# React components

The repo's own `AGENTS.md`, `CLAUDE.md` and linter config win over these rules.

## Components

- Define components with named `function` declarations, never arrow functions.
- One exported component per file. Never define a component or a `renderX()` helper inside a component.
- File-local props are `type Props`. Exported props are `<ComponentName>Props`.
- Past about 150 lines or 7 props, split the component or compose with `children` and slot props.
- State, handlers and constants live next to their single consumer. Promote on the second consumer.
- No `useEffect`, `useLayoutEffect` or `useInsertionEffect` unless nothing else works, and then one comment says why.
- Server data is never copied into `useState`, context or a store.
- The left side of a JSX `&&` is a boolean, never a number or string.
- Never nest ternaries. A non-trivial branch becomes a named component with early returns.
- Import `lucide-react` icons by their `Icon`-suffixed names.

## Modules

- Named exports only, grouped at the bottom: `export type { }` first, then `export { }`. Default exports only where a framework requires one.
- Import React members by name. No `import * as React`, no `React.X`.
- Type-only imports use `import type`.
- No `../../` imports. Use the repo's path alias.
- Filenames are kebab-case and named after the primary export, minus a domain the folder already names.

## Functions and types

- Named `function` declarations for every named function. Arrows only for callbacks and inline expressions.
- `type`, not `interface`, except for module declaration merging.
- No `any`, no `as` casts except `as const` or one with a one-line reason, no unexplained `@ts-ignore`.
- `unknown` at untrusted boundaries, narrowed by a schema or type guard.
- A finite set of domain values is a string `enum` with `Record<Enum, T>` maps.
- Name parameters after their value: `event`, `error`, `index`, never `e`, `err`, `i`. Short names are only for standard terms such as `id` and `url` and conventional callback names such as `accumulator`.

## Public API

- Every exported symbol has a multiline JSDoc block. Add `@param` only when there is more than one parameter and the signature does not explain the contract. Components document each prop on the `Props` field and add an `@example`.

## References

- Read [components.md](references/components.md) when writing or splitting a component, rendering conditionally, replacing an effect or placing state.
- Read [structure.md](references/structure.md) when creating a file or folder, or importing across features.
- Read [exports-imports.md](references/exports-imports.md) when adding exports, imports or a barrel.
- Read [naming.md](references/naming.md) when naming a file or identifier.
- Read [jsdoc.md](references/jsdoc.md) when documenting an export.
- Read [functions.md](references/functions.md) when writing loops, async code, conditionals or callbacks.
- Read [typescript.md](references/typescript.md) when defining types or enums.
