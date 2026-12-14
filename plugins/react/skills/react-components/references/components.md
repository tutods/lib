# Components

## Shape

- Sub-components private to one component live in `<component-folder>/partials/` and are never imported from outside that folder.
- Colocate a component's types in `types.ts` once the component has its own folder.
- A component file holds the component and its rendering. Request code, state hooks and schemas go in their own files.
- A helper that closes over no props or state lives at module scope, not inside the component.
- Wrap a third-party component once, with the app's own prop shape, and import the wrapper everywhere.
- A skeleton is its own component and mirrors the layout of the loaded content.
- A component folder exists only when it holds more than one file. A folder with a single file is flattened to `<name>.tsx`.
- A component that takes an icon takes the component (`icon={SearchIcon}`), never a string name.
- Icons come from `lucide-react`, imported by name with the `Icon` suffix: `import { ArrowRightIcon } from 'lucide-react'`. Never import the `icons` map or `DynamicIcon`. Size them with `size-*` classes, not the `size` prop.
- A `.tsx` file past about 150 lines, or a `.ts` file past about 250, is split by concern. See [structure.md](structure.md#splitting).
- Vendored and generated code keeps its upstream shape.

## Conditional rendering

Simplest first:

1. A label or attribute pick between two plain values stays an inline ternary.
2. A non-trivial branch becomes a named component with early returns.
3. A shown-or-hidden element never leaks `0` or `""`: test `items.length > 0`, not `items.length`.

Move a compound condition into a named boolean.

### With `@tutods/components`

Use `Show` instead of `{condition && <X />}` or `condition ? <X /> : null`.

- Plain children when they read nothing that can be missing.
- A function child when the children are costly or read a property that only exists when `when` is truthy.
- `render` when the children need the narrowed value.
- `fallback` instead of a ternary between two elements.

## Replacing effects

| Need                                                  | Use                                                                                                 |
| ----------------------------------------------------- | --------------------------------------------------------------------------------------------------- |
| Browser state (scroll, resize, `matchMedia`, storage) | `useSyncExternalStore` with module-level functions and a server snapshot equal to the server render |
| Observer, listener or focus on a node                 | A ref callback that returns its cleanup, stable through a module-level function or `useCallback`    |
| Third-party script                                    | `<script async src>`, which React hoists and dedupes                                                |
| State that follows props                              | Derive during render, adjust during render, or reset with `key`                                     |
| Work caused by a user action                          | The event handler                                                                                   |
| Initial server data                                   | The framework loader or the data library                                                            |
| Error logging                                         | The error boundary or router catch hook                                                             |

## State placement

Pick the narrowest home that fits:

1. `useState` when only the component reads it. Use `useReducer` when one action updates several values.
2. URL search params for state a user should share or keep across reloads. Never mirror it into `useState`.
3. A context provider with a typed hook for app-wide client state.
4. Form state lives in the form library.

Add no global store library. Where the repo already has one, it holds client UI state only, never server data.
