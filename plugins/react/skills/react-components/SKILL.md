---

name: react-components
description: Conventions for React 19 components and hooks covering component shape, props, composition, conditional rendering, state placement, effects and folder structure. Use before writing, editing, moving or reviewing any React component, hook or props type in a React app or component library, including a small change to one component or a code-only answer. General TypeScript rules are in the typescript skill.
license: MIT
---

# React components

The repo's own `AGENTS.md`, `CLAUDE.md` and linter config win over these rules.

Written for client-rendered React 19 apps (Vite, TanStack Start) and component libraries. In a framework with server components, such as Next.js, the rules on shape and structure still apply. The rules on effects and state placement apply to client components only, and each framework's own conventions on `"use client"` and data loading win.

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
- An optional element never renders through `{condition && <X />}` or `condition ? <X /> : null`. Use `Show` when `@tutods/components` is a dependency of the package, otherwise a named component with an early return.
- Never nest ternaries. A non-trivial branch becomes a named component with early returns.
- A conditional class inside `cn()` uses the object form, `cn('base', { 'ring-2': isSelected }, className)`. Never `condition && 'class'` and never a ternary there, and the `className` prop goes last.
- Import `lucide-react` icons by their `Icon`-suffixed names.
- Every table column has header text. An actions column's is visually hidden (`sr-only`), never empty.

## TypeScript (MEDIUM)

The rules on exports, imports, file naming, functions, loops, types, enums and JSDoc live in the `typescript` skill. Load it with this one. The ones that shape every component file:

- Exports and types follow the `typescript` skill: named exports grouped at the bottom, and `type` over `interface`.
- Import React members by name. No `import * as React`, no `React.X`.
- Filenames are kebab-case.
- A component's JSDoc documents each prop on the `Props` field and adds an `@example`.

## References

- Read [components.md](references/components.md) when writing or splitting a component, rendering conditionally, replacing an effect or placing state.
- Read [react-19.md](references/react-19.md) when a form submits, a mutation needs optimistic UI, a promise is read in render or memoization comes up.
- Read [composition.md](references/composition.md) when a component gains a variant, a boolean prop or coordinated parts, or when reading context or forwarding a ref.
- Read [structure.md](references/structure.md) when creating a file or folder, or importing across features.
- Load the `typescript` skill for exports, imports, naming, functions, types, enums and JSDoc.
