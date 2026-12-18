# Contributing

Every command on this page exists in the repo today. If one fails, the page is wrong: open an issue.

## Setup

You need Node at the version in `.nvmrc`, pnpm at the version pinned in `packageManager` (Corepack picks it up), and `jq` for the plugin hook tests.

```bash
git clone https://github.com/tutods/lib.git
cd lib
pnpm install
pnpm build
```

`pnpm install` also installs the git hooks through lefthook. pnpm is the only supported package manager.

## The path of a change

![Branch from main, change and build, commit through the lefthook checks, open a pull request, pass CI, merge to main, and the release PR opens by itself](./docs/diagrams/contributing-flow.svg)

## Commands

| Command                                                       | What it does                                                 |
| ------------------------------------------------------------- | ------------------------------------------------------------ |
| `pnpm build`                                                  | Builds every package through Nx. This is also the type check |
| `pnpm test`                                                   | Runs the Vitest suites through Nx                            |
| `pnpm lint`                                                   | `biome check .`                                              |
| `pnpm lint:fix`                                               | Biome with `--write`                                         |
| `pnpm knip`                                                   | Finds unused files, exports and dependencies                 |
| `pnpm --filter @tutods/components dev`                        | Rslib watch mode for the components package                  |
| `pnpm exec tsc --noEmit -p packages/components/tsconfig.json` | Standalone type check                                        |
| `pnpm diagrams`                                               | Regenerates every SVG in `docs/diagrams/`                    |

Tests live in `packages/<name>/tests/`. Type errors surface in `pnpm build`, and the plugins have their own checks below.

The diagrams in the docs are generated. Edit the node and edge lists in `scripts/diagrams.mjs`, run the script and commit the SVGs with it. Never edit a file in `docs/diagrams/` by hand.

## Branches

Name the branch by the kind of change: `feature/<name>`, `fix/<name>`, `docs/<name>`, `refactor/<name>`, `test/<name>` or `chore/<name>`, in kebab case. The issue number stays out of the name.

## Commits and pull request titles

Commits and pull request titles follow [Conventional Commits](https://www.conventionalcommits.org):

```
<type>(<scope>): <description>
```

commitlint checks every commit message locally, and the `Conventional Commit (PR title)` workflow checks the pull request title and labels the pull request by type.

The type is a release decision, because it picks the version that ships:

| Type                                                                 | Version bump                                  |
| -------------------------------------------------------------------- | --------------------------------------------- |
| `feat`                                                               | Minor, or patch while the package is on `0.x` |
| `fix`, `docs`, `refactor`, `style`, `build`, `ci`, `chore`, `revert` | Patch                                         |
| `test`                                                               | None                                          |

Use the package or plugin as the scope: `components`, `biome-config`, `typescript-config`, `renovate-config`, `core`, `react` and so on.

```
feat(components): add a Switch component
fix(biome-config): stop sorting Tailwind classes inside cva
docs(core): explain the merge gate
```

## Pull requests

Before you open one:

- `pnpm build` and `pnpm lint` pass.
- A new or changed component is re-exported from `packages/components/src/components/index.ts`. A component outside that chain is not published.
- Every public component has JSDoc with at least one `@example`.
- React stays in `peerDependencies`, and any new runtime dependency is called out in the description.
- `git status` shows only the files the change needs.

The `Code Check` workflow builds the packages and runs Biome. When Biome can fix something, the workflow commits the fix to your branch as `fix(lint): auto-fix linting errors`, so pull before you push again.

## Code style

Biome owns formatting: two spaces, single quotes, semicolons. Do not format by hand. The rest:

- Named exports only, no default exports in package source.
- One folder per component with `index.tsx` and `types.ts`, or a single file for a simple one.
- Components stay generic and dependency-free: no CSS framework, no runtime dependency unless there is no other way.
- Config packages are plain JSON with a `package.json` and no build step.

## Working on plugins

A plugin lives in `plugins/<name>/` with `.claude-plugin/plugin.json`, its `skills/`, optional `agents/` and `hooks/`, and a private `package.json` that holds the version. Register a new plugin in `.claude-plugin/marketplace.json`.

| Check                                | Command                                                                     |
| ------------------------------------ | --------------------------------------------------------------------------- |
| Marketplace is valid                 | `claude plugin validate . --strict`                                         |
| One plugin is valid                  | `claude plugin validate ./plugins/<name> --strict`                          |
| Hook scripts behave                  | `bash scripts/test-core-hooks.sh`, and the `content` and `payload` siblings |
| `plugin.json` matches `package.json` | `node scripts/sync-plugin-versions.mjs --check`                             |
| Skills install in other agents       | `npx skills add . --list`                                                   |

The `Plugins Check` workflow runs all of these on a pull request that touches `plugins/`.

Evals run on your machine with your Claude login, never in CI. Run them when you change a skill that has cases under `plugins/<name>/evals/`:

```bash
claude plugin eval ./plugins/<name> --trust-plugin --no-publish --threshold 0.8 --model sonnet --judge-model haiku
```

A plugin that declares `dependencies`, such as `workflow`, does not load in the eval sandbox. Use the wrapper for those:

```bash
scripts/eval-plugin.sh workflow --threshold 0.8 --model sonnet --judge-model haiku
```

Two rules keep the plugins usable everywhere. A `SKILL.md` uses only the portable frontmatter fields (`name`, `description`, `license`, `metadata`, `compatibility`), so other agents can install it. And this repo is public: no client, project or brand detail goes into a plugin.

## Releases

You never bump a version or write a changelog by hand. Merging to `main` opens a release pull request, and merging that one publishes. [docs/RELEASE.md](docs/RELEASE.md) has the whole flow, and [docs/ADDING_PACKAGES.md](docs/ADDING_PACKAGES.md) covers a brand-new package.

## Help

Open a [GitHub issue](https://github.com/tutods/lib/issues).

## License

By contributing, you agree that your contributions are licensed under the [MIT License](LICENSE).
