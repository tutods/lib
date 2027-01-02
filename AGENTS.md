# tutods-lib

## Purpose

Personal open-source monorepo for publishable npm packages under the `@tutods` scope. Currently ships `@tutods/components` (generic React components), `@tutods/hooks` (React hooks) and `@tutods/utils` (plain TypeScript helpers, no React) plus shared configs (`biome-config`, `typescript-config`, `renovate-config`) and a shared lefthook config (`configs/lefthook`), consumed from git, not npm. Consumers are external projects — everything in `packages/` is public API; breaking changes matter.

It also hosts the `tutods` Claude Code plugin marketplace (`plugins/`): shared skills, agents and hooks that the sibling repos enable instead of keeping their own copies. Skills are portable through `npx skills add TutoDS/lib`; agents and hooks are Claude Code only.

## Commands

Run the scripts in `package.json` from the repo root with pnpm, never npm or yarn. Run `pnpm release` only when explicitly asked: it creates a version commit.

Plugin checks: `claude plugin validate . --strict` (marketplace) and `claude plugin validate ./plugins/<name> --strict` per plugin, `bash scripts/test-core-hooks.sh` for the hook scripts, `node scripts/sync-plugin-versions.mjs --check` for version drift, `npx skills add . --list` to see what other agents can install.

Evals run locally only, never in CI. When a skill with cases under `plugins/<name>/evals/` changes, run the eval command in `CONTRIBUTING.md`, "Working on plugins". `core` and `workflow` declare `dependencies`, so they need `scripts/eval-plugin.sh`: without it their cases score 0 for the wrong reason.

`pnpm test` runs each project's `test` script through Nx. In `packages/` that type-checks the tests and runs Vitest. `configs/biome-config` runs `node --test`. Tests live in `<project>/tests/`, outside `src`, so Rslib emits no d.ts for them. Test conventions: every `describe` title opens with one `#` per nesting level (`# Show`, then `## when the condition is truthy`), every `it` title opens with `should`, and a test imports the file under test through the `~/` alias (`~/components/show`), never the barrel. A bin script's test is exempt from the `~/` rule: it runs the script by path. Render components with `renderToStaticMarkup` from `react-dom/server`: `packages/components` has no DOM environment. `packages/hooks` runs in `happy-dom` and tests through `renderHook` from `@testing-library/react`, with `matchMedia` and `IntersectionObserver` stubbed per test. `pnpm knip` must stay clean, CI runs it.

There is no `typecheck` script. Type errors surface via `pnpm build` (Rslib emits d.ts). If you need a standalone type check, run `pnpm exec tsc --noEmit -p packages/components/tsconfig.json`.

## Conventions

- **Component layout**: one folder per component with sub-files, or a single file for simple ones.
  `packages/components/src/components/<kebab-name>/index.tsx` + `types.ts`, or `<name>.tsx` alone. Re-export from `src/components/index.ts` (and it flows to `src/index.ts` via `export *`). A component that isn't re-exported is not published — always wire the export chain.
- **Named exports only** (`export { Show }`) — no default exports in package source.
- **Every public component gets full JSDoc**: a description and at least one `@example` block on the component, and each prop documented on its field of the local `Props<T>` type (no `@param` repeating them). Match `show.tsx` as the reference.
- **Generic, dependency-free components** — this library must work "in any scenario": no CSS frameworks, no runtime deps unless unavoidable (anything added becomes a consumer's dependency — flag it first).
- React stays in `peerDependencies` at `>=19.2.0`: never move it to `dependencies`, never raise the floor.
- Packages ship ESM only, no CJS output.
- New published packages: copy `packages/components` shape (`publishConfig.access: public`, `files: ["dist"]`, ESM `exports` map with `types` first, `repository.directory` set).
- Config packages in `configs/` are plain JSON + `package.json` — no build step. `configs/lefthook/` is not a package: other repos load it through lefthook `remotes`, which needs its scripts in the root `.lefthook/<hook>/`.
- **Plugins** (`plugins/<name>/`): one folder per plugin with `.claude-plugin/plugin.json`, `skills/<skill>/SKILL.md`, optional `agents/` and `hooks/`, and a private `package.json` named `@tutods/plugin-<name>` that anchors the version. Register each plugin in `.claude-plugin/marketplace.json`; `npx skills` finds its skills from that entry. A third-party skill one of these plugins depends on, from a repo with no marketplace of its own, is the one exception: a `git-subdir` entry with no folder here, pinned to a `sha`, which the Renovate manager in `.github/renovate.json` bumps (`security-audit` is the case). Read each bump before merging: its scripts run in every consumer's review.
- **Skills stay portable**: `SKILL.md` frontmatter uses only agentskills.io fields (`name` matching the folder, `description`, optional `license`, `metadata`, `compatibility`). Claude-only fields, agents and hooks live outside the skill so Codex, OpenCode and Antigravity can install it.
- **Public repo, generic content only**: no client, project, domain or brand detail from the consumer repos goes into a plugin.

## Definition of Done

- [ ] `pnpm build` succeeds from root (this is also the type check)
- [ ] `pnpm lint` clean
- [ ] `pnpm test` and `pnpm knip` pass
- [ ] New/changed components exported through `src/components/index.ts`
- [ ] JSDoc + `@example` present on any new public component
- [ ] React stayed in `peerDependencies`; no new runtime deps without flagging
- [ ] Plugin changes: `claude plugin validate` passes for the marketplace and each changed plugin
- [ ] `git status` shows only intended files

## Gotchas

- `@tutods/components` exposes only `"."` in `exports`, so folders under `src/` are not public paths and can be renamed. Adding a subpath export makes that path public API.
- `nx release` config commits (`chore(release): version packages [release]`) but does **not** tag or push — CI/user handles that; never push release commits yourself.
- TypeScript 7 is the native-compiler preview — if tooling misbehaves against it, say so instead of downgrading TS.
- Renovate manages dependency and Node bumps (`.nvmrc`, biome `$schema` sync has a custom manager) — don't hand-bump versions Renovate owns unless asked.
- **Renovate must stay allowed to bump Node/`.nvmrc`** — never re-add a `matchPackageNames: ["node"], enabled: false` ignore rule; that rule was removed deliberately after it blocked Node updates.
- When enabling or changing behaviour, find and remove the existing rule that blocks it in the same change instead of adding a new one beside it (the Node ignore rule above is the example).
- Tooling config improvements made here (renovate-config, biome-config) usually apply to sibling repos — see "Fix here, then propagate".

## Fix here, then propagate

This repo is the source of truth for shared tooling config: `@tutods/biome-config`, `@tutods/typescript-config`, `@tutods/renovate-config` and `configs/lefthook`. A tooling rule fixed in a consumer repo's local config is a bug, not a fix. Change it here, then check whether the consumers need the same change and say so explicitly rather than assuming someone will notice.

Consumers are the sibling repos that extend these configs or enable the marketplace. Name none of them in this repo, and offer the rollout to each one you know of.

Wrong: patching Renovate rules inside one repo's `renovate.json`.
Right: fix `@tutods/renovate-config`, then offer to roll it out to the siblings.

The `tutods` marketplace follows the same rule: it is the source of truth for shared agent conventions. A convention fixed inside one consumer's `.claude/` is a bug, so change the plugin here, then offer to roll it out. Consumers enable it in their committed `.claude/settings.json` (`extraKnownMarketplaces.tutods` from github `TutoDS/lib`, plus `enabledPlugins`). Nothing client-specific, project-specific or private goes into a plugin: this repo is public.

## Release pipeline (two workflows — do not improvise)

Read `docs/RELEASE.md` before you touch the release config in `nx.json`, a release workflow or script, a version or a tag. These hold even when you have not opened it:

- Commit types drive shipped versions: `feat` is a minor, or a patch on `0.x`. `fix`, `docs`, `refactor`, `style`, `ci`, `chore` and `revert` are a patch. `test` and `build` bump nothing. A `!` or `BREAKING CHANGE` footer is a major, or a minor on `0.x`, whatever the type. A mislabeled commit publishes a wrong version.
- A change to `nx.json` or the lockfile can make every project look affected, which patch-bumps all of them once.
- A releasable scoped plugin commit always bumps patch, breaking included. A plugin minor or major is a manual `release-pr.yaml` dispatch with `specifier` and `projects`.
- Renovate uses `build(deps)`, except Biome updates, which use `fix(deps)` (`docs/adr/0001-dependency-updates-do-not-release.md`).
- Only the release workflow creates tags.
- The npm auth steps (user-level npmrc write, combined setup-node) were hard-won fixes: don't "clean them up".

## Docs

- Rslib: https://rslib.rs/llms.txt
- Rsbuild: https://rsbuild.rs/llms.txt
- Rspack: https://rspack.rs/llms.txt

## Agent skills

- Issue tracker: GitHub Issues on `tutods/lib`, through the `gh` CLI. See `docs/agents/issue-tracker.md`.
- Triage labels: default triage roles, with `wontfix` mapped to the existing `won't-fix` label. See `docs/agents/triage-labels.md`.
- Domain docs: single-context, one root `GLOSSARY.md` plus `docs/adr/`, both created lazily. See `docs/agents/domain.md`.

## Plugins

`.claude/settings.json` enables `core` (git, code style, definition of done, safety hooks and the review loop, with `ponytail` and `security-audit` installed as its dependencies), `tooling` (the `nx-release-oidc` skill for the release workflows, plus the `@tutods` config presets) and `workflow` (`build-issue` and issue rules), with `mattpocock-skills` underneath. It also registers the `ponytail` marketplace and enables `security-audit@tutods`. This repo is the `tutods` marketplace itself, so edits to `plugins/` change what every consumer gets. Each clone runs `claude plugin install core@tutods --scope project`, `claude plugin install tooling@tutods --scope project` and `claude plugin install workflow@tutods --scope project` once.

## Planning

- Branch: `feature/<kebab>`, `fix/<kebab>`, `docs/<kebab>`, `refactor/<kebab>`, `test/<kebab>` or `chore/<kebab>` per `CONTRIBUTING.md`; the issue number is not part of the name
- Triage label: `ready-for-agent`, removed on claim
- Merge: `gh pr merge <n> --merge`, only after `/review-loop` ended `ready`

## Review

- Base: `main`
- Gate: `pnpm build && pnpm test && pnpm knip && pnpm lint`
- CI: `pnpm build && pnpm publint && pnpm test && pnpm knip && pnpm lint:ci && node scripts/sync-plugin-versions.mjs --check && claude plugin validate . --strict && bash scripts/test-core-hooks.sh && bash scripts/test-lefthook-hooks.sh`
