# Contributing

Every command on this page exists in the repo today. If one fails, the page is wrong: open an issue.

## Setup

You need Node at the version in `.nvmrc`, pnpm at the version pinned in `packageManager` (Corepack picks it up), and `jq` for the hook tests.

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
| `pnpm test`                                                   | Runs the test suites through Nx                              |
| `pnpm lint`                                                   | `biome check .`                                              |
| `pnpm lint:fix`                                               | Biome with `--write`                                         |
| `pnpm knip`                                                   | Finds unused files, exports and dependencies                 |
| `pnpm --filter @tutods/components dev`                        | Rslib watch mode for the components package                  |
| `pnpm exec tsc --noEmit -p packages/components/tsconfig.json` | Standalone type check                                        |
| `pnpm diagrams`                                               | Regenerates every SVG in `docs/diagrams/`                    |

Tests live in `packages/<name>/tests/` (Vitest) and `configs/biome-config/tests/` (`node --test`). Type errors surface in `pnpm build`, and the plugins have their own checks below.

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

| Type                                                        | Version bump                                  |
| ----------------------------------------------------------- | --------------------------------------------- |
| `feat`                                                      | Minor, or patch while the package is on `0.x` |
| `fix`, `docs`, `refactor`, `style`, `ci`, `chore`, `revert` | Patch                                         |
| `test`, `build`                                             | None                                          |

A releasable scoped plugin commit always bumps patch, breaking included. To ship a plugin minor or major, dispatch `release-pr.yaml` with `specifier` and `projects`, as "Pick the version with a specifier" in `docs/RELEASE.md` describes.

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

The `Code Check` workflow builds the packages and runs Biome in check-only mode. It never commits to your branch, so run `pnpm lint:fix` locally when it fails.

## Code style

Biome owns formatting: two spaces, single quotes, semicolons. Do not format by hand. The rest:

- Named exports only, no default exports in package source.
- One folder per component with `index.tsx` and `types.ts`, or a single file for a simple one.
- Components stay generic and dependency-free: no CSS framework, no runtime dependency unless there is no other way.
- Config packages are plain JSON with a `package.json` and no build step.

## Working on plugins

A plugin lives in `plugins/<name>/` with `.claude-plugin/plugin.json`, its `skills/`, optional `agents/` and `hooks/`, and a private `package.json` that holds the version. Register a new plugin in `.claude-plugin/marketplace.json`.

### Adding a skill

1. Create `plugins/<plugin>/skills/<skill>/SKILL.md`. The folder name is the skill's `name`.
2. Keep the frontmatter to `name`, `description` and `license`. The description says what the skill covers, when to use it and what it is not for, since it is all an agent reads before loading the skill.
3. Write rules as one line each, with the reason where it is not obvious. Detail a reader needs only sometimes goes in `references/<topic>.md`, linked from a line that says when to read it.
4. A rule lives in one skill of a plugin. Another skill of the same plugin points to it. Across plugins the rule is repeated, because each plugin installs alone.
5. Add one case under `plugins/<plugin>/evals/<case>/`: a `prompt.md` and a `graders/criteria.md` that states what passes and what fails. Run it once without the skill in mind: a case that passes without the plugin proves nothing.
6. List the skill in the plugin's README.

A skill that runs a process, such as `build-issue`, uses these headings in this order, leaving out the ones it does not need:

| Heading      | Holds                                                              |
| ------------ | ------------------------------------------------------------------ |
| `Input`      | What the run receives, and what stops it when missing              |
| `Repo facts` | What it reads from the repo's `AGENTS.md` or `CLAUDE.md`           |
| `Steps`      | The numbered run, each stop condition in the step where it applies |
| `Limits`     | What the run never does, and when it stops for the user            |
| `Report`     | What it hands back, as a fixed shape                               |

An agent whose whole job is one skill lists it under `skills:` in its frontmatter, so the skill is in its context before the brief. It does not read the skill file by path.

A rule changed for a reason that the text will not show gets a record in `docs/adr/`.

| Check                                | Command                                                                       |
| ------------------------------------ | ----------------------------------------------------------------------------- |
| Marketplace is valid                 | `claude plugin validate . --strict`                                           |
| One plugin is valid                  | `claude plugin validate ./plugins/<name> --strict`                            |
| Hook scripts behave                  | `bash scripts/test-core-hooks.sh`, and its `scripts/test-*-hooks.sh` siblings |
| `plugin.json` matches `package.json` | `node scripts/sync-plugin-versions.mjs --check`                               |
| Skills install in other agents       | `npx skills add . --list`                                                     |

The `Plugins Check` workflow runs all of these on a pull request that touches `plugins/`, the hook test scripts or the shared lefthook check.

Evals run on your machine with your Claude login, never in CI. Run them when you change a skill that has cases under `plugins/<name>/evals/`:

```bash
claude plugin eval ./plugins/<name> --trust-plugin --no-publish --threshold 0.8 --model sonnet --judge-model haiku
```

A plugin that declares `dependencies`, such as `core` and `workflow`, does not load in the eval sandbox. Use the wrapper for those:

```bash
scripts/eval-plugin.sh workflow --threshold 0.8 --model sonnet --judge-model haiku
```

A case with a `fixture.sh` needs `--scaffold`, which runs that script as you on your machine, and a case that runs shell commands needs `--allow-tools Bash`. The plugin's README names the cases that need them.

Two rules keep the plugins usable everywhere. A `SKILL.md` uses only the portable frontmatter fields (`name`, `description`, `license`, `metadata`, `compatibility`), so other agents can install it. And this repo is public: no client, project or brand detail goes into a plugin.

## Releases

You never edit a version or a changelog in a commit: a release run writes both, and a specifier dispatch picks the version when commits can't. Merging to `main` opens a release pull request, and merging that one publishes. [docs/RELEASE.md](docs/RELEASE.md) has the whole flow, and [docs/ADDING_PACKAGES.md](docs/ADDING_PACKAGES.md) covers a brand-new package.

## Help

Open a [GitHub issue](https://github.com/tutods/lib/issues).

## License

By contributing, you agree that your contributions are licensed under the [MIT License](LICENSE).
