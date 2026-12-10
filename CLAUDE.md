# TutoDS Lib

@AGENTS.md

## Project Rules — lib (`@tutods/*` packages)

This repo is the source of truth for shared tooling config: `@tutods/biome-config`,
`@tutods/typescript-config`, `@tutods/renovate-config`.

### Fix here, then propagate

A tooling rule fixed in a consumer repo's local config is a bug, not a fix. Change
the package here, then check whether the consumers need the same change — and say
so explicitly rather than assuming someone will notice.

Consumers: `jps`, `farmacia-nova`, `tutods`. `farmacia-nova` is not cloned on this machine yet, so a rollout there is pending.

Wrong: patching Renovate rules inside one repo's `renovate.json`.
Right: fix `@tutods/renovate-config`, then offer to roll it out to the siblings.

### A config change isn't done while a contradicting rule survives

When enabling or changing behaviour, find and remove the existing rule that
blocks it — don't add a new one beside it.

Wrong: adding an `.nvmrc` custom manager while
`matchPackageNames: ["node"], enabled: false` stays in place.
Right: delete the ignore rule in the same change.

### Plugins follow the same rule

The `tutods` marketplace is the source of truth for shared agent conventions. A convention fixed inside one consumer's `.claude/` is a bug: change the plugin here, then offer to roll it out. Consumers enable it in their committed `.claude/settings.json` (`extraKnownMarketplaces.tutods` from github `TutoDS/lib`, plus `enabledPlugins`).

Nothing client-specific, project-specific or private goes into a plugin: this repo is public.

### AI tooling

Claude Code plugins for this repo are committed in `.claude/settings.json`. Personal overrides go in
`.claude/settings.local.json` (gitignored).

## Agent skills

### Issue tracker

Issues live in GitHub Issues on `tutods/lib`, through the `gh` CLI. See `docs/agents/issue-tracker.md`.

### Triage labels

Default triage roles, with `wontfix` mapped to the existing `won't-fix` label. See `docs/agents/triage-labels.md`.

### Domain docs

Single-context: one root `GLOSSARY.md` plus `docs/adr/`, both created lazily. See `docs/agents/domain.md`.
