# Admin UI

## Basics

- Admin components are referenced by path string. Moving one means updating the string and regenerating the import map.
- Everything under `admin` in the config can reach the browser, `admin.custom` included. Pass flags, never secrets.
- Use one language for admin labels. A second language goes through Payload `i18n`.

## Tailwind in the admin

- Custom admin UI uses Tailwind without preflight, so Payload's own element styles keep working.
- Declare the layer order and import only the theme and the utilities:

```css
@layer theme, base, components, utilities;

@import 'tailwindcss/theme.css' layer(theme);
@import 'tailwindcss/utilities.css' layer(utilities) source(none);
```

- Add one `@source` line per folder that holds classes. A folder without a line drops its classes silently.
- Add `@source not inline("table");`. Utilities are global, and the `.table` utility sets `display: table` on Payload's list wrapper.
- Payload's root font size is 13px, so the rem-based Tailwind scale shrinks. Pin the spacing and text scale to pixels under one scope class, and put that class on the root of every custom component.
- Portals render outside the component root: add the scope class to every portal content element, such as menus, dialogs, sheets and tooltips.
- Put design tokens on `:root`, so overlays inherit them.
- Payload's own styles sit in `@layer payload-default`. An unlayered rule beats them without `!important`.
- To restyle Payload's own screens, redefine its `--color-base-*` scale. Its `--theme-elevation-*` variables derive from it.
- Prefer the vendored `components/ui` primitives over hand-rolled markup. Add them with the shadcn CLI and never pass `--overwrite`.

## Single theme

- Set `admin.theme` to `'light'` or `'dark'`. Payload then renders `data-theme` on the server and hides its theme toggle.
- Set `color-scheme` on `:root` to match, because Payload sets it only for dark.
- Ship no second palette and no theme switcher.
- Remove the `dark:` classes that the shadcn CLI emits. Tailwind's default `dark:` variant follows the operating system, not `data-theme`.

## Navigation

- Build the groups of a custom `Nav` with Payload's own `getNavGroups` from `@payloadcms/ui/shared`, so `admin.group` stays the single source and read permissions filter the entries.
- A custom `Nav` replaces `afterNavLinks` and the logout control. Render them yourself.
- Wrap the nav with `NavWrapper` and `NavHamburger` from `@payloadcms/next/client`. Both are internal, so check the nav after every Payload upgrade.

## Dashboard

- A `defaultLayout` keeps the built-in `collections` widget, or the collection cards disappear.
- A widget queries with `overrideAccess: false` and the request user, and renders nothing without read access. Users can add any widget from the picker, so a widget never assumes it was placed for a role.

## Auth screens

Wrap Payload's own login view instead of rewriting the form, so credential handling and redirect validation stay Payload's.

## Layout changes

- Unnamed tabs, rows and collapsibles move no data. Named tabs and groups do and need a migration.
- Only top-level fields take `admin.position: 'sidebar'`.
