# Responsive

- Keep the framework's default breakpoint names and values unless the repo defines its own.
- One page container sets gutters and maximum width. Pages do not repeat that padding.
- A fixed-width sidebar stacks where it would crowd the content. Derive the breakpoint from its width.
- A horizontal scroller shows that it scrolls.
- A control that looks small reaches 44px of hit area with a pseudo-element.
- Anchor targets and focused controls clear sticky or fixed bars, using `scroll-padding`.
- Check changed layouts at 320px, 768px and 1440px, the widths the `ui-walk` skill uses, plus the repo's own breakpoints.
