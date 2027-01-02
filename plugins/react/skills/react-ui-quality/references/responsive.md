# Responsive

- Keep the framework's default breakpoint names and values unless the repo defines its own.
- One page container sets gutters and maximum width. Pages do not repeat that padding.
- A fixed-width sidebar stacks where it would crowd the content. Derive the breakpoint from its width.
- A horizontal scroller shows that it scrolls.
- Text from users or a CMS survives a very long value: it wraps, clamps or truncates on purpose. A flex child that truncates needs `min-width: 0`.
- Cut text shows that it is cut, and the whole of it can be reached.
- A scrolling dialog, drawer or sheet sets `overscroll-behavior: contain`, so the page behind it stays still.
- The 44px target holds up to the breakpoint where the navigation expands. A bare text or icon link gets a shared utility for it if the repo has one. A control that already has a box sets a minimum height, or a minimum height and width only below that breakpoint when it stays smaller on desktop.
- A control that looks small reaches 44px of hit area with a pseudo-element.
- Uppercase labels and badges sit at 12px. Readable text such as notes, addresses, metadata, links and button labels is 14px or larger. Round an arbitrary size below 12px up.
- Anchor targets and focused controls clear sticky or fixed bars, using `scroll-padding`. A banner that appears later publishes its measured height as a CSS variable for that padding.
- Check changed layouts at 320px, 768px and 1440px, the widths the `ui-walk` skill uses, plus the repo's own breakpoints.
