# Styling

Skip the library sections the repo does not use.

## Tokens

- Add a token instead of writing a literal colour.
- Define each colour token for every theme and check contrast in each: 4.5:1 for text, 3:1 for interface graphics.
- A surface is `--<name>` and the content on it `--<name>-foreground`.
- `--<name>-text` is the variant of `--<name>` used as text on page surfaces. Add it when `--<name>` itself fails 4.5:1 there.
- `--<name>-hover` is the hover fill of `--<name>`. Text on it stays `--<name>-foreground`, so check that pair's contrast too.
- A colour that only works on one surface takes that surface's name as a prefix, such as `--sidebar-danger`.

## Tailwind CSS

- Merge classes with the repo's `cn()` helper. Never interpolate class strings, which hides them from Tailwind's scanner.
- Conditional classes use the object form, including a choice between two sets:

```tsx
cn('rounded-md border px-3', { 'object-contain': fitted, 'object-cover': !fitted }, className);
```

- No ternary inside `cn()`, and no bare `className={condition && 'x'}`.
- Argument order is base classes, then variant and condition classes, then the `className` prop last, so the caller wins a conflict.
- A variant picks its classes from a map object, `variantClass[variant]`. A ternary that picks a plain value for a variant function, `buttonVariants({ variant: active ? 'outline' : 'ghost' })`, is not a class set and stays a ternary.
- Arbitrary values are fine for layout, never for colour. Opacity modifiers on a token are fine once contrast holds.
- Never name a theme token with a core size key such as `--container-sm` or `--container-lg`: it overrides `max-w-sm` and `w-lg` across the app. Use semantic names.
- In Tailwind v4, tokens that change per theme map through `@theme inline`: define the raw value under `:root` and each theme selector, then map it as `--color-<name>: var(--<name>)`. Plain `@theme` resolves `var()` once at `:root`, so overrides under a theme selector are ignored.
- Keep global CSS in one file in shadcn's order: imports, plugins, custom variants, `@theme inline`, token values, `@layer base`, then custom `@utility` definitions.
- A theme-invariant colour is still written under every theme selector.
- Page container, card grid and link styles are shared `@utility` definitions. Never rebuild `mx-auto max-w-* px-*` at the call site, and never pair the container with a page-level `max-w-*`.
- A background band (background, border, vertical padding) is a full-width wrapper with the container as its child, so only the background reaches the edges. Inside the container, `max-w-*` sets a text measure and stays left-aligned with the page grid.

## shadcn

- Use an existing primitive before adding one.
- Limit edits in the vendored folder to classes, tokens, added variants and translating built-in accessible names, so a re-vendor can be re-applied by diff. Never change props or behaviour there, and never re-add a component with `--overwrite`.
