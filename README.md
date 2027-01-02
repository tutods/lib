# TutoDS Lib

[![Stargazers][stars-shield]][stars-url] [![Forks][forks-shield]][forks-url] ![License](https://img.shields.io/github/license/tutods/lib?style=for-the-badge)

[![Release PR][release-pr-badge]](../../actions/workflows/release-pr.yaml) [![Release][release-badge]](../../actions/workflows/release.yaml)

> Shared configs, React helpers and Claude Code plugins that keep every `@tutods` project set up the same way.

One monorepo ships two kinds of things. npm packages under the `@tutods` scope carry the lint, TypeScript, Renovate and React building blocks. The `tutods` plugin marketplace carries the agent skills, review agents and safety hooks. A fix made here reaches every project that consumes it.

## How it fits together

![Configs and packages are released to npm, plugins are listed in the tutods marketplace, your projects consume both, and the Renovate preset and lefthook check are read from GitHub](./docs/diagrams/repo-map.svg)

## What is inside

### npm packages

| Package                                           | Path                                                               | What it gives you                                                                                                           |
| ------------------------------------------------- | ------------------------------------------------------------------ | --------------------------------------------------------------------------------------------------------------------------- |
| [`@tutods/biome-config`][biome-package]           | [configs/biome-config](./configs/biome-config/README.md)           | Biome lint and format presets for React, Next.js, NestJS, SolidJS, Tailwind CSS, Sanity and Payload, plus custom Grit rules |
| [`@tutods/typescript-config`][typescript-package] | [configs/typescript-config](./configs/typescript-config/README.md) | Strict `tsconfig` bases for React, TanStack Start, Node.js and NestJS                                                       |
| [`@tutods/renovate-config`][renovate-package]     | [configs/renovate-config](./configs/renovate-config/README.md)     | Renovate preset with automerge policy, security updates, digest pinning and labels. Read from this repository, not on npm   |
| [`@tutods/components`][react-package]             | [packages/components](./packages/components/README.md)             | Dependency-free React helpers for conditional rendering: `Show` and `ConditionalContainer`                                  |
| [`@tutods/hooks`][hooks-package]                  | [packages/hooks](./packages/hooks/README.md)                       | Dependency-free React hooks: `useMediaQuery`, `useDebouncedInput` and `useScrollReveal`                                     |
| [`@tutods/utils`][utils-package]                  | [packages/utils](./packages/utils/README.md)                       | Dependency-free TypeScript helpers for text, pagination and formatting                                                      |

### Claude Code plugins

| Plugin                                       | For                                                                                                                |
| -------------------------------------------- | ------------------------------------------------------------------------------------------------------------------ |
| [`core`](./plugins/core/README.md)           | Every repo: git, code style, definition of done, security, the review loop, the security walk and the safety hooks |
| [`workflow`](./plugins/workflow/README.md)   | Issue rules and `build-issue`, which takes one issue to a ready pull request                                       |
| [`react`](./plugins/react/README.md)         | React and TypeScript, TanStack Start, and a browser UI walk                                                        |
| [`payload`](./plugins/payload/README.md)     | Payload CMS conventions and guards that keep writes local                                                          |
| [`nestjs`](./plugins/nestjs/README.md)       | NestJS and Prisma backends                                                                                         |
| [`tooling`](./plugins/tooling/README.md)     | Adopting the `@tutods` presets and the nx release flow                                                             |
| [`content`](./plugins/content/README.md)     | Writing rules for public copy, including European Portuguese                                                       |
| [`decisions`](./plugins/decisions/README.md) | An advisor council for a hard decision                                                                             |
| [`wordpress`](./plugins/wordpress/README.md) | Operating a live WordPress site through wp-admin                                                                   |

[plugins/README.md](./plugins/README.md) has the install steps, the update policy and the full flow from a spec to a merged pull request.

## Quick start

### Use the packages

```bash
pnpm add @tutods/components
pnpm add -D @tutods/biome-config @tutods/typescript-config
```

Runtime packages go in `dependencies`, config packages in `devDependencies`. Renovate reads its preset straight from this repository, with no install:

```json
{
  "extends": ["github>tutods/lib//configs/renovate-config/default"]
}
```

Each package README covers its own setup and options.

The lefthook check that keeps `.env` files out of commits is read from this repository too. Add it to `lefthook.yml` and run `lefthook install`:

```yaml
remotes:
  - git_url: https://github.com/TutoDS/lib
    ref: main
    refetch_frequency: 24h
    configs:
      - configs/lefthook/env-guard.yml
```

Keep the default `source_dir`: lefthook looks for the shared script under the same folder name. The snippet runs whatever is on this repository's `main`. To choose when you take changes, set `ref` to a tag that contains `configs/lefthook/env-guard.yml`.

### Use the plugins

Add the pinned `ponytail` marketplace first, through the [settings snippet](plugins/README.md#share-the-plugins-with-a-whole-repo), then:

```bash
/plugin marketplace add TutoDS/lib
/plugin install core@tutods
```

Other agents (Codex, OpenCode, Antigravity) install the skills with `npx skills add TutoDS/lib`. Agents and hooks are Claude Code only.

### Work on this repo

```bash
git clone https://github.com/tutods/lib.git
cd lib
pnpm install
pnpm build
pnpm lint
```

Node comes from `.nvmrc` and pnpm from `packageManager` in `package.json`. [CONTRIBUTING.md](./CONTRIBUTING.md) has the full workflow.

## Repository layout

```
configs/            npm config packages in plain JSON, plus the shared lefthook config
.lefthook/          scripts the shared lefthook config runs
packages/           npm code packages, built with Rslib
plugins/            Claude Code plugins, one folder each, never on npm
.claude-plugin/     marketplace.json for the tutods marketplace
scripts/            release helpers, hook tests and the eval wrapper
docs/               release, package and label guides
.github/            workflows, composite actions and templates
```

| Tool     | Job                                                                                    |
| -------- | -------------------------------------------------------------------------------------- |
| Nx       | Runs and caches builds, versions and releases every project independently              |
| pnpm     | The only package manager, with `packages/*`, `configs/*` and `plugins/*` as workspaces |
| Rslib    | Bundles code packages as ESM with type declarations                                    |
| Biome    | Lints and formats, using `@tutods/biome-config` from this workspace                    |
| lefthook | Runs Biome on staged files, commitlint on the message, and keeps `.env` files out      |

## How a change ships

![A pull request merges to main, a release PR opens, and merging it publishes to npm and creates the tags and one GitHub release](./docs/diagrams/ship-flow.svg)

The commit type decides the version, so a mislabeled commit publishes the wrong one. Plugins ride the same pipeline: they get a version and a tag, and never reach npm. [docs/RELEASE.md](./docs/RELEASE.md) explains each step.

## Documentation

| Read                                                 | When you want to                                               |
| ---------------------------------------------------- | -------------------------------------------------------------- |
| [CONTRIBUTING.md](./CONTRIBUTING.md)                 | Set up, branch, commit and open a pull request                 |
| [docs/RELEASE.md](./docs/RELEASE.md)                 | Understand versioning, the release PR, publishing and recovery |
| [docs/ADDING_PACKAGES.md](./docs/ADDING_PACKAGES.md) | Add a new npm package                                          |
| [docs/LABELS.md](./docs/LABELS.md)                   | See which GitHub labels the automation needs                   |
| [plugins/README.md](./plugins/README.md)             | Install, update and understand the plugins                     |
| [AGENTS.md](./AGENTS.md)                             | Read the rules AI agents follow in this repo                   |

## License

[MIT](./LICENSE) © [Daniel Sousa](https://github.com/tutods)

[![GitHub][github]](https://github.com/tutods) [![linkedin][linkedin]](https://linkedin.com/in/daniel-sousa-tutods) [![twitter][twitter]](https://twitter.com/dsousa_12) [![instagram][instagram]](https://instagram.com/dsousa_12)

<!-- Badges -->
[release-pr-badge]: https://img.shields.io/github/actions/workflow/status/tutods/lib/release-pr.yaml?branch=main&label=release%20pr&logo=github&style=for-the-badge
[release-badge]: https://img.shields.io/github/actions/workflow/status/tutods/lib/release.yaml?branch=main&label=release&logo=github&style=for-the-badge
[forks-shield]: https://img.shields.io/github/forks/tutods/lib?style=for-the-badge
[stars-shield]: https://img.shields.io/github/stars/tutods/lib?style=for-the-badge
[instagram]: https://img.shields.io/badge/instagram-000000?style=for-the-badge&logo=instagram&logoColor=white
[twitter]: https://img.shields.io/badge/twitter-000000?style=for-the-badge&logo=x&logoColor=white
[github]: https://img.shields.io/badge/github-000000?style=for-the-badge&logo=github&logoColor=white
[linkedin]: https://img.shields.io/badge/linkedin-000000?style=for-the-badge&logo=linkedin&logoColor=white

<!-- Links -->
[biome-package]: https://www.npmjs.com/package/@tutods/biome-config
[typescript-package]: https://www.npmjs.com/package/@tutods/typescript-config
[renovate-package]: ./configs/renovate-config/README.md
[react-package]: https://www.npmjs.com/package/@tutods/components
[hooks-package]: https://www.npmjs.com/package/@tutods/hooks
[utils-package]: https://www.npmjs.com/package/@tutods/utils
[forks-url]: https://github.com/tutods/lib/network/members
[stars-url]: https://github.com/tutods/lib/stargazers
