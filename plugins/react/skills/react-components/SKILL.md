---

name: react-components
description: Conventions for React 19 and TypeScript code covering component shape, state placement, effects, exports, imports, file naming, folder structure, JSDoc, functions and types. Use before writing, editing, moving or reviewing any React component, hook or props type in a React app or component library, including a small change to one component or a code-only answer. Not for server-only or CMS config code.
license: MIT
---

# React components

The repo's own `AGENTS.md`, `CLAUDE.md` and linter config win over these rules.

Written for client-rendered React 19 apps (Vite, TanStack Start) and component libraries. In a framework with server components, such as Next.js, the rules on shape, naming, exports, imports and types still apply. The rules on effects and state placement apply to client components only, and each framework's own conventions on `"use client"` and data loading win.

Each section carries an impact tag (CRITICAL, HIGH, MEDIUM or LOW) and sections run highest first. When rules compete or time is short, the higher tag wins.

## Components (HIGH)

- Define components with named `function` declarations, never arrow functions.
- One exported component per file, except the parts of one compound component (`Tabs`, `TabsList`, …), which share a file and are exported together. Never define a component or a `renderX()` helper inside a component.
- File-local props are `type Props`. Exported props are `<ComponentName>Props`.
- Vary a component by composition, not configuration: `children`, slot props, compound parts and explicit variant components. A boolean prop never chooses which elements render.
- Past about 150 lines or 7 props, split the component.
- State, handlers and constants live next to their single consumer. Promote on the second consumer.
- No `useEffect`, `useLayoutEffect` or `useInsertionEffect` unless nothing else works, and then one comment says why.
- Server data is never copied into `useState`, context or a store.
- An optional element renders through `Show` from `@tutods/components`, never `{condition && <X />}` or `condition ? <X /> : null`.
- Never nest ternaries. A non-trivial branch becomes a named component with early returns.
- Import `lucide-react` icons by their `Icon`-suffixed names.
- Every table column has header text. An actions column's is visually hidden (`sr-only`), never empty.

## Modules (MEDIUM)

- Named exports only, grouped at the bottom: `export type { }` first, then `export { }`. Default exports only where a framework requires one.
- Import React members by name. No `import * as React`, no `React.X`.
- Type-only imports use `import type`.
- No `../../` imports. Use the repo's path alias. A repo has one alias, whichever its config defines.
- Never edit a generated file by hand, such as a route tree or generated types. Change its source and regenerate.
- No barrel files in an app. Import from the file that defines the symbol, unless the repo's `AGENTS.md` opts into feature barrels.
- Filenames are kebab-case and named after the primary export, minus a domain the folder already names.

## Functions and types (MEDIUM)

- Named `function` declarations for every named function. Arrows only for callbacks and inline expressions.
- `type`, not `interface`, except for module declaration merging.
- No `any`, no `as` casts except `as const` or one with a one-line reason, no unexplained `@ts-ignore`.
- `unknown` at untrusted boundaries, narrowed by a schema or type guard.
- A finite set of domain values is a string `enum` with `Record<Enum, T>` maps.
- Iterate with array methods (`map`, `filter`, `reduce`, `forEach`). A `for` or `while` loop is the last resort, for work no array method expresses.
- Name parameters after their value: `event`, `error`, `index`, never `e`, `err`, `i`. Short names are only for standard terms such as `id` and `url` and conventional callback names such as `accumulator`.

## Public API (LOW)

- Every exported symbol has a multiline JSDoc block. Add `@param` only when there is more than one parameter and the signature does not explain the contract. Components document each prop on the `Props` field and add an `@example`.

## References

- Read [components.md](references/components.md) when writing or splitting a component, rendering conditionally, replacing an effect or placing state.
- Read [react-19.md](references/react-19.md) when a form submits, a mutation needs optimistic UI, a promise is read in render or memoization comes up.
- Read [composition.md](references/composition.md) when a component gains a variant, a boolean prop or coordinated parts, or when reading context or forwarding a ref.
- Read [structure.md](references/structure.md) when creating a file or folder, or importing across features.
- Read [exports-imports.md](references/exports-imports.md) when adding exports, imports or a barrel.
- Read [naming.md](references/naming.md) when naming a file or identifier.
- Read [jsdoc.md](references/jsdoc.md) when documenting an export.
- Read [functions.md](references/functions.md) when writing loops, async code, conditionals or callbacks.
- Read [typescript.md](references/typescript.md) when defining types or enums.
