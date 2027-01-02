---

name: react-ui-quality
description: Accessibility (WCAG 2.2 AA), responsive layout, styling, typography, motion, theme and internationalization rules for React web interfaces, with a labelled Tailwind CSS and shadcn section. Use when building or reviewing markup, forms, layouts, styles, transitions, themes, user-facing text, or date, number and currency formatting.
license: MIT
---

# React UI quality

The repo's own `AGENTS.md`, `CLAUDE.md` and linter config win over these rules. Its design document, such as `DESIGN.md`, also wins over the consistency, type, motion, theme and form rules, but never over the WCAG 2.2 AA target, contrast, target size or text size.

The target is WCAG 2.2 AA.

Each section carries an impact tag (CRITICAL, HIGH, MEDIUM or LOW) and sections run highest first. When rules compete or time is short, the higher tag wins.

## Accessibility (CRITICAL)

- `<button>` acts, `<a>` navigates. No `onClick` on a `div`, no button that only navigates, no link that only acts.
- One `<h1>` per page and no skipped heading levels.
- `main` appears once and the root layout sets the page-level `header` and `footer`. Each extra `nav` gets a unique `aria-label`.
- Every control is keyboard reachable in DOM order with visible focus. No positive `tabIndex`.
- Every form field has a `<label>`. Errors are linked with `aria-describedby`.
- Every `<img>` has `alt`, empty when decorative.
- An icon-only control carries its name on the control.
- Animation respects `prefers-reduced-motion`.

## Responsive (HIGH)

- Write the narrow layout first and add breakpoints upward.
- No horizontal page scroll at 320px. Wide content scrolls inside its own container.
- Touch targets are at least 44px on small screens, a house rule stricter than WCAG 2.5.8 (24px AA).
- Inputs use at least 16px type. No text renders below 12px.

## Styling (MEDIUM)

- Colours come from design tokens, never literal values at the call site.
- Inline styles only for values computed at runtime.
- Never build class names by concatenation or template literal.
- A component's incoming `className` is merged last.
- Spacing, primitives, sibling cards and nested corners: [styling.md](references/styling.md), Consistency.
- Line length, figures, headings and fonts: [styling.md](references/styling.md), Type. Cut text: [responsive.md](references/responsive.md).
- Transitions and durations: [styling.md](references/styling.md), Motion.
- Theme and forms: [styling.md](references/styling.md), Tokens, and [accessibility.md](references/accessibility.md), Forms and Announcements.

## Text and formatting (MEDIUM)

- With i18n in the repo, no user-facing string literal in components, hooks or toasts.
- Dates, numbers and currency go through shared formatters that take the active UI locale.
- Never construct an `Intl` formatter in a component body.

## References

- Read [accessibility.md](references/accessibility.md) when building forms, overlays, lists, cards, tables or live updates.
- Read [responsive.md](references/responsive.md) when changing a layout.
- Read [styling.md](references/styling.md) when writing class names or CSS, and for Tailwind or shadcn.
- Read [i18n.md](references/i18n.md) when adding text, error messages or formatted values.
