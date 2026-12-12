# Structure

For apps. A component library follows its own package layout.

## Layers

Imports flow one way:

```text
shared and lib -> app-wide components, hooks and providers -> features -> routes
```

- One folder per feature, owning its requests, components, hooks, schemas, constants and types. Create a subfolder only when it has a file.
- Routes are thin. UI and data access come from features.
- A feature never imports another feature. Compose features in the route, or promote what both need.
- Shared data (types, enums, constants, schemas) stays apart from functions. A utility folder is pure: no domain code, no React.
- Enforce the layer bans with lint rules where the linter can express them.

## Promotion

Everything starts inside its feature. It moves up only when a second feature needs it.

## Splitting

Split a file when:

- its exports serve different consumers,
- it mixes layers (data with logic, fetching with UI, server with client code),
- a component holds sub-components, or
- it passes about 150 lines for a component or 250 for a module.

Delete a module when removing it makes the code simpler instead of spreading its complexity.
