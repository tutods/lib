# Admin UI

## Basics

- `admin.custom` and `admin.autoLogin` reach the browser. Top-level `custom` does not. Pass flags, never secrets.

## Tailwind in the admin

- Custom admin UI uses Tailwind without preflight, so Payload's own element styles keep working.
- With preflight off, vendored primitives need a small reset: box-sizing, borders, margins, button and input font, list style. Scope it under the admin scope class, never globally.
- Declare the layer order and import only the theme and the utilities:

```css
@layer theme, base, components, utilities;

@import 'tailwindcss/theme.css' layer(theme);
@import 'tailwindcss/utilities.css' layer(utilities) source(none);
```

- Add one `@source` line per folder that holds classes. A folder without a line drops its classes silently.
- Add `@source not inline("table");`, which needs Tailwind 4.1 or later. Utilities are global, and the `.table` utility sets `display: table` on Payload's list wrapper.
- Payload's root font size is 13px, and 12px at the mid breakpoint, so the rem-based Tailwind scale shrinks. Pin the spacing and text scale to pixels under one scope class, and put that class on the root of every custom component.
- Portals render outside the component root: add the scope class to every portal content element, such as menus, dialogs, sheets and tooltips.
- Put design tokens on `:root`, so overlays inherit them.
- Most of Payload's CSS sits in `@layer payload-default`, but a few components ship unlayered styles. An unlayered rule beats a layered one without `!important`, so check the specific element.
- To restyle Payload's own screens, redefine its `--color-base-*` scale. Its `--theme-elevation-*` variables derive from it.
- Prefer the vendored `components/ui` primitives over hand-rolled markup.

## Single theme

- For an admin fixed to one theme, light or dark, set `admin.theme` to that value. Payload then renders `data-theme` on the server and hides its theme toggle.
- Set `color-scheme` on `:root` to match. Payload sets it only for dark, so native controls, scrollbars and autofill otherwise follow the operating system preference.
- Ship no second palette and no theme switcher.
- A component CLI reintroduces `dark:` classes, a `.dark` token block, its own `@custom-variant dark` and an unscoped `@layer base` block on every add. Remove them after each add, or key a `dark` custom variant to `data-theme` so those classes never match.
- Payload's default favicon pair follows `prefers-color-scheme`. Set `admin.meta.icons`.

## Navigation

- A custom `Nav` builds its groups with `getNavGroups(permissions, visibleEntities, config, i18n)` from `@payloadcms/ui/shared`, so `admin.group` stays the single source and read permissions filter the entries. Take `visibleEntities` from `getVisibleEntities({ req })`, or `admin.hidden` does not apply.
- `getNavGroups` is marked `@internal` in Payload. Check it after every Payload upgrade. A hand-built section map is the alternative, as long as it applies the same permission and visibility filter.
- A custom `Nav` replaces the default one, so it drops `beforeNav`, `beforeNavLinks`, `afterNav`, `afterNavLinks`, `settingsMenu` and the logout control unless it renders them.
- Wrap the nav with `NavWrapper` and `NavHamburger` from `@payloadcms/next/client`. Both are internal, so check the nav after every Payload upgrade.
- Hiding a link is not access control. A custom view or endpoint still checks the session.

## Dashboard

- `admin.dashboard` is `@experimental` in Payload 3. Check it after every upgrade.
- A user's saved layout overrides `defaultLayout`.
- Keeping the built-in `collections` widget in `defaultLayout` is the default. Leaving it out is a repo choice, and the widget stays available under "Add widget".
- A widget passes `req` (or `user`) with `overrideAccess: false`, and renders nothing without read access. Users can add any widget from the picker, so a widget never assumes it was placed for a role.

## Auth screens

Wrap `LoginView` from `@payloadcms/next/views` instead of rewriting the form, so credential handling and redirect validation stay Payload's. Register the wrapper with `admin.components.views.login: { Component: 'path#Name' }`.
