---

name: typescript
description: Conventions for any TypeScript code covering exports, imports, file naming, functions, loops, async code, types, enums and JSDoc. Use before writing, editing, moving or reviewing any .ts or .tsx file, including server-only code, CMS config, hooks and endpoints, shared packages, scripts and plain utility functions, and for a small change or a code-only answer. React component rules are in react-components.
license: MIT
---

# TypeScript

The repo's own `AGENTS.md`, `CLAUDE.md` and linter config win over these rules.

These rules apply to every TypeScript file: app code, server-only code, CMS config, shared packages and scripts. For a React component or hook, load `react-components` too.

Each section carries an impact tag (HIGH, MEDIUM or LOW) and sections run highest first. When rules compete or time is short, the higher tag wins.

## Types (HIGH)

- `type`, not `interface`, except for module declaration merging.
- No `any`, no `as` casts except `as const` or one with a one-line reason, no unexplained `@ts-ignore`.
- `unknown` at untrusted boundaries, narrowed by a schema or type guard.
- A finite set of domain values is a string `enum` with PascalCase members and `Record<Enum, T>` maps.

## Modules (MEDIUM)

- Named exports only, grouped at the bottom: `export type { }` first, then `export { }`. Default exports only where a framework requires one.
- Type-only imports use `import type`.
- No `../../` imports. Use the repo's path alias. A repo has one alias, whichever its config defines.
- No barrel files in an app. Import from the file that defines the symbol, unless the repo's `AGENTS.md` opts into feature barrels.
- Filenames are kebab-case and named after the primary export, minus a domain the folder already names.
- Never edit a generated file by hand, such as a route tree or generated types. Change its source and regenerate.

## Functions (MEDIUM)

- Named `function` declarations for every named function. Arrows only for callbacks and inline expressions.
- Iterate with array methods (`map`, `filter`, `reduce`, `forEach`). A `for` or `while` loop is the last resort, for work no array method expresses.
- Early returns over nesting. A ternary picks between two plain values and is never nested.
- One `??` or `||` per expression, with a plain fallback (literal, variable or property read). A second fallback, or one that calls a function, goes in an `if` with an early return.
- Name parameters after their value: `event`, `error`, `index`, never `e`, `err`, `i`. Short names are only for standard terms such as `id` and `url` and conventional callback names such as `accumulator`.

## Public API (LOW)

- A symbol a consumer imports from a package has a multiline JSDoc block. An export used only inside the app has none. Add `@param` only when there is more than one parameter and the signature does not explain the contract.

## References

- Read [typescript.md](references/typescript.md) when defining types or enums.
- Read [functions.md](references/functions.md) when writing loops, async code, conditionals or callbacks.
- Read [exports-imports.md](references/exports-imports.md) when adding exports, imports or a barrel.
- Read [naming.md](references/naming.md) when naming a file or identifier.
- Read [jsdoc.md](references/jsdoc.md) when documenting an export.
