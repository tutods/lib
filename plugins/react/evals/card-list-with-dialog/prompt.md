---
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

My React 19 app uses Tailwind v4 with its default radius and spacing scales. The theme follows the system setting, and the global CSS defines the colour tokens under `:root` and again under `@media (prefers-color-scheme: dark)`. `@/components/ui` has `Card` (`rounded-xl`, no border), `Button` and `Dialog` (built on Radix, with `data-state="open"` or `"closed"`).

Build a `ProductList`:

- a grid of product cards, each with a thumbnail sitting 8px inside the card's edges, a name, a two-line description, a price and a stock count that updates every few seconds
- cards lift a little on hover
- a "Details" button opens a dialog that fades and scales in and out
- a loading skeleton for the grid
- a `--stock` colour token and its foreground for the stock badge

Reply with the code, the complete `:root` and dark blocks of the global CSS, and any other CSS you add.
