# Collections and fields

## Layout

- Group by owner: `collections/<slug>/` holds the config plus its `hooks/`, `components/`, `endpoints/`, `utils/` (pure) and `helpers/` (calls Payload). Create a subfolder when its first file lands. Folder tree, naming and import direction: [structure.md](structure.md).
- A field builder returns `Field` objects. Keep types and React components out of the builder folder.
- A finite set of values is one enum with its label map, shared by the select options and the code that reads it.
- Hooks that stamp a derived field share a prefix such as `auto-`.

## Fields

- Validate editor-facing rules with field `validate` ([how](editor-experience.md#form)). Request bodies and environment variables still need their own schema.
- Only top-level fields can use `admin.position: 'sidebar'`.
- Server-computed fields deny field `create` and `update` access and are written by a hook. `admin.readOnly` only affects the admin UI: REST and Local API calls can still write the field.
- Duplicate copies values. Reset publish dates, ownership links and other one-off values for the copy.
- Removing a field drops its column in the next migration. To keep stored values, leave the field `hidden`, deny field access and set `admin.disabled`.

## Rich text and blocks

- Keep one full editor for long content and one minimal editor for short fields. A `richText` field without `editor` inherits the config default.
- A block config never imports the editor module that registers it: that is an import cycle.
- A new block needs the config, its registration, regenerated types, a frontend renderer and a plain-text converter if you compute text from rich text.
- Seed scripts set an `id` on every block node. Sub-field hooks are skipped on Lexical nodes without one.
- For relationships inside blocks, set `maxDepth: 0` and load the referenced documents in one query.

## Admin UI

Admin styling, theme, nav, dashboard and auth screen rules live in [admin-ui.md](admin-ui.md). Form, list, custom component and custom view rules live in [editor-experience.md](editor-experience.md).

## Endpoints

- An endpoint parses input, checks access, opens a transaction when it writes, calls a helper and maps errors. Business logic stays in the helper.
- Unexpected errors are logged and answered with a fixed message.
