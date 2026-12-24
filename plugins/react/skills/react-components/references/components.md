# Components

## Shape

- Sub-components private to one component live in `<component-folder>/partials/` and are never imported from outside that folder.
- Colocate a component's types in `types.ts` once the component has its own folder.
- A component file holds the component and its rendering. Request code, state hooks and schemas go in their own files.
- A helper that closes over no props or state lives at module scope, not inside the component.
- Wrap a third-party component once, with the app's own prop shape, and import the wrapper everywhere.
- A skeleton is its own component, lives in its feature's `skeletons/` folder and mirrors the layout of the loaded content.
- A component that takes an icon takes the component (`icon={SearchIcon}`), never a string name.
- Icons come from `lucide-react`, imported by name. Never import the `icons` map or `DynamicIcon`.
- Vendored and generated code keeps its upstream shape.

## Conditional rendering

Simplest first:

1. A label or attribute pick between two plain values stays an inline ternary.
2. A non-trivial branch becomes a named component with early returns.
3. A shown-or-hidden element renders through `Show` from `@tutods/components`, never `{condition && <X />}` or `condition ? <X /> : null`.

Move a compound condition into a named boolean. The condition is a boolean, never a number or string: `when={items.length > 0}`, not `when={items.length}`.

In a repo that does not depend on `@tutods/components` yet, ask before adding it. Until it is there, use `&&` with a boolean on the left.

### `Show`

- Plain children when they read nothing that can be missing.
- A function child when the children are costly or read a property that only exists when `when` is truthy.
- `render` when the children need the narrowed value.
- `fallback` instead of a ternary between two elements.
- `Show` does not stop the parent from re-rendering. Fewer re-renders come from state placement and smaller components.

## Replacing effects

| Need                                                  | Use                                                                                                 |
| ----------------------------------------------------- | --------------------------------------------------------------------------------------------------- |
| Browser state (scroll, resize, `matchMedia`, storage) | `useSyncExternalStore` with module-level functions and a server snapshot equal to the server render |
| A value only the browser knows, with nothing to listen to (hydrated, touch support, time zone) | `useSyncExternalStore` with a no-op `subscribe` and a server snapshot equal to the server render |
| Observer, listener or focus on a node                 | A ref callback that returns its cleanup, stable through a module-level function or `useCallback`    |
| Third-party script                                    | `<script async src>`. React hoists and dedupes it, and leaves it in the page after unmount          |
| State that follows props                              | Derive during render, adjust during render, or reset with `key`                                     |
| Work caused by a user action                          | The event handler                                                                                   |
| Initial server data                                   | The framework loader or the data library                                                            |
| Error logging                                         | The error boundary or router catch hook                                                             |

Enforce the effect ban with the linter: restrict the import of `useEffect`, `useLayoutEffect` and `useInsertionEffect` from `react`, and exempt vendored UI folders such as `components/ui`.

## State placement

Pick the narrowest home that fits:

1. `useState` when only the component reads it. Use `useReducer` when one action updates several values.
2. URL search params for state a user should share or keep across reloads. Never mirror it into `useState`.
3. A context provider with a typed hook for app-wide client state.
4. Form state lives in the form library.

5. A Zustand store, only when context is not enough: client UI state that changes often and is read in many places.

A store follows these rules:

- One store per file in the feature's `stores/` folder, or in `src/stores/` once a second feature reads it.
- It holds client UI state only. Never server data, never a session token.
- Components read it through selector hooks that return one value, never the whole store.
- Add no other store library, and ask before adding Zustand to a repo that has none.
