# @tutods/payload-admin-ui

Tailwind base and two client components for custom UI inside the [Payload CMS](https://payloadcms.com) admin.

Payload's admin ships its own element styles and a 13px root font size. Dropping Tailwind and shadcn/ui into it as-is resets Payload's screens and shrinks every rem-based size. This package holds the part of the fix that is the same in every project. Palette, fonts and components stay in the app.

## Install

```bash
pnpm add @tutods/payload-admin-ui
pnpm add -D tailwindcss @tailwindcss/postcss
```

Peers: `payload` and `@payloadcms/ui` 3.90 or later, `next`, `react` 19.2 or later, `tailwindcss` 4.1 or later.

## Stylesheet

Import `base.css` first in the admin stylesheet, then add your own sources and tokens:

```css
@import "@tutods/payload-admin-ui/base.css";

@source "../../components/admin";
@source "../../components/ui";

:root {
  --background: #ffffff;
  --foreground: #1b1c1e;
  --border: #dcdfe6;
}
```

What it does:

- Declares `@layer theme, base, components, utilities` and loads Tailwind's theme and utilities without preflight.
- Excludes the `table` utility, which would set `display: table` on Payload's list wrapper.
- Resets markup under an `.admin-ui` root and pins the spacing and text scale to pixels.
- Gives small controls a 44px hit area below 40rem.
- Turns the sidebar into a drawer below 1024px and keeps it one viewport tall, for a custom `Nav`.

Rules for the app:

- Put `admin-ui` on the root element of every custom component, and on the content element of every portal (menu, dialog, sheet). A portal renders outside its trigger's root.
- Define tokens on `:root`, so portals inherit them. The base reads `--background`, `--foreground`, `--border` and `--font-body`.
- Add one `@source` line per folder that holds Tailwind classes. A missing line drops its classes without an error.
- For an admin locked to one theme, set `admin.theme` in the Payload config and `color-scheme` on `:root`, ship one palette, and remove the `dark:` classes the shadcn CLI emits.

## Components

Both are client components. Reference them by path in the Payload config and regenerate the import map.

### `ArrayRowLabel`

Names each row of an `array` field after one of its own fields.

```ts
{
  type: 'array',
  admin: {
    components: {
      RowLabel: {
        path: '@tutods/payload-admin-ui#ArrayRowLabel',
        clientProps: { fieldToUse: 'title', fallbackLabel: 'Step' },
      },
    },
  },
}
```

| Prop            | Type                     | Default  | Description                                                    |
| --------------- | ------------------------ | -------- | -------------------------------------------------------------- |
| `fieldToUse`    | `string \| string[]`     | required | Field path in the row. With an array, the first non-empty wins |
| `fallbackLabel` | `string`                 | `"Item"` | Shown while the field is empty                                 |
| `count`         | `boolean`                | `true`   | Prefix with the row number, `01: Title`                        |
| `valueLabels`   | `Record<string, string>` |          | Display text per stored value, for select fields               |

### `NavOpenSync`

Render it once inside a custom `Nav`. It reopens the sidebar from the saved preference at 1024px and up, and closes the drawer on navigation, outside press and Escape below that.

```tsx
<NavOpenSync preferredOpen={navPreferences?.open ?? true} />;
```

## License

MIT
