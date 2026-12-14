# Accessibility

## Structure

- Use the most specific element: `article` for self-contained content, `section` for a named group, `nav` only for real navigation.
- Collections are lists. A card grid is a `ul` with one `li` per card.
- Tables are for tabular data only.
- Card titles in a listing sit below the section heading, normally `h3`.
- A skip link to the main content is visible on focus.
- A link styled as a button stays a link: give the `<a>` or router link the button's class variants. Never render a link through a button component that sets `role="button"` or changes its semantics.
- Never use a `<button>` that only navigates, or an `<a>` with an `onClick` that only acts.
- Never wrap a card in a link when the card holds other links or buttons. Stretch one link over the card and raise the others above it.
- Links that repeat on a page, such as "Read more" on each card, get a name that says where they go: the title as visible text, or an `aria-label` that starts with the visible words.

## Headings and landmarks

- The route component sets the one `<h1>`. A listing has section headings at `h2` and card titles at `h3`. A detail page has major sections at `h2` and subsections at `h3`. Never skip a level.
- `header`, `nav`, `main` and `footer` appear once, set by the root layout. A component inside `main` never adds another `main`.
- Use `nav` for site-level or major in-page navigation, not for a group of buttons.

## Focus

- Never remove the focus outline without an equal replacement.
- Closing an overlay or inline form returns focus to its trigger.
- When activating a control unmounts it, move focus to what it revealed.
- Programmatic focus needs a `:focus` style, because `:focus-visible` may not match.

## Forms

- Required fields set `aria-required="true"`. An asterisk only complements it.
- A spam honeypot is off screen with `aria-hidden="true"`, `tabIndex={-1}` and `autoComplete="off"`.
- Do not set `maxLength` on a long text field, which cuts a paste silently. Show a counter and validate.

## Announcements

- Status messages use `role="status"`. Errors that must interrupt use `role="alert"`.

## Motion

- Wrap animation and transitions in Tailwind's `motion-safe:` variant, or short-circuit them under `prefers-reduced-motion: reduce`.
- Smooth scrolling is off under reduced motion.

## Icons

- Decorative icons are `aria-hidden`.
- Size an icon with a class, not a `size` prop. A brand logo draws in `currentColor`, never the brand's own colour.
- Alt text describes what the image shows, not its styling and not the word "image".

## Checks

- Tab through every changed page.
- Run a screen reader over forms: labels, errors and success are announced.
- Run an automated audit such as Lighthouse accessibility and aim for 95 or higher.
