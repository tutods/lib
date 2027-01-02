# react

Conventions for React 19 and TypeScript code, extra rules for TanStack Start, and a UI walk that checks changed screens in a real browser.

```bash
/plugin install react@tutods
```

## Skills

| Skill | Use it when |
| --- | --- |
| `typescript` | Writing, editing or reviewing any `.ts` or `.tsx` file, including server-only code, CMS config and shared packages: exports, imports, file naming, functions, loops, types, enums, JSDoc |
| `react-components` | Writing, editing, moving or reviewing any component, hook or props type: component shape, composition, conditional rendering, state placement, effects, folder structure |
| `react-data-and-errors` | Loading or mutating server data, building a form, handling errors or fixing re-render and load performance. Has labelled sections for TanStack Query, Form and Router |
| `react-ui-quality` | Building or reviewing markup, forms, layouts, styles, motion, themes and user-facing text: WCAG 2.2 AA, responsive layout, typography, internationalization, with a Tailwind CSS and shadcn section |
| `react-testing` | Writing or reviewing tests in a repo that already has a test setup. Advisory: it never tells you to add tests |
| `tanstack-start` | Editing routes, loaders, search params or `createServerFn` code in a project that depends on `@tanstack/react-start`. Not for plain React apps |
| `tanstack-router` | Editing routes, the router setup, loaders or route guards in a client-only app on `@tanstack/react-router` without TanStack Start. Holds the Vite and Rsbuild reference |
| `ui-walk` | After a user interface change and before calling it done, or when asked to visually check a page |

## The UI walk

![ui-walk dispatches the ui-walker agent on desktop, then on mobile and tablet. Findings go to a separate fixer and the walk repeats until it is clean](../../docs/diagrams/ui-walk.svg)

`ui-walk` dispatches the `ui-walker` agent, a fresh one per walk. The agent walks named routes of the running app at given widths and themes and returns findings. It never edits files: a separate agent fixes, then the walk repeats until it is clean. A clean walk saves one screenshot per route, and a caller can ask for a capture only before a change.

The walk needs a browser automation tool that can set the viewport, take screenshots and read console and network activity. `core:review-loop` runs it by itself when a diff reaches the repo's UI paths.

## What your repo provides

`ui-walk` reads a `## UI walk` section in the repo's `AGENTS.md` or `CLAUDE.md`: the browser tool, the dev server and base URLs, the theme switch and how to sign in, plus optional rule files, fixer instructions, touch-target widths and where to save walk rounds when no pull request is open.

## Loading skills by file path

Skills load by task, not by the file being edited. The [`rules/`](rules) folder holds one small rule file per area (TypeScript, components, data layer, routes, tests, Payload CMS), each scoped to path patterns and telling the agent which skill to load. Copy the ones that fit into the repo's `.claude/rules/` and adjust the `paths` to its folders.

## Checks for the gate

Two commands from `@tutods/biome-config` enforce what a linter cannot. They ship in the npm package, so CI runs them without this plugin installed:

| Command | Fails on |
| --- | --- |
| `tutods-check-feature-imports` | An import from one feature into another |
| `tutods-check-file-size` | A component past 150 lines or a module past 250, outside a baseline file that only shrinks |

The rest is lint: `@tutods/biome-config/react-strict` covers effects, arrow components, `interface`, React namespace imports and barrel files, and the base preset covers file names, default exports and `../../` imports.

## Credits

The consistency, type, motion, theme and form rules of `react-ui-quality` and the walk checks of `ui-walk` draw ideas from these, rewritten:

- [ECC](https://github.com/affaan-m/ecc), MIT
- [wshobson/agents](https://github.com/wshobson/agents), MIT
- [wondelai/skills](https://github.com/wondelai/skills), MIT
- [jakubkrehel/skills](https://github.com/jakubkrehel/skills), MIT
- [web-design-guidelines](https://github.com/vercel-labs/agent-skills) by Vercel Labs, MIT by its README
- [web-quality-skills](https://github.com/addyosmani/web-quality-skills) by Addy Osmani, MIT

## Checking a change

```bash
claude plugin validate ./plugins/react --strict
claude plugin eval ./plugins/react --trust-plugin --no-publish --threshold 0.8 --model sonnet --judge-model haiku
```
