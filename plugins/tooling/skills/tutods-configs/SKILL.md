---

name: tutods-configs
description: Adopts and maintains the shared @tutods Biome, TypeScript and Renovate presets. Use when setting up linting, formatting, tsconfig or Renovate in a repo, or when a lint, type or dependency-bot rule looks wrong in a repo that uses these presets.
license: MIT
---

# Shared tooling presets

## Fix upstream, then propagate

A rule fixed in a consumer's local config is a bug, not a fix. Change the preset in `tutods/lib`, then offer to roll it out to the other repos that use it. A change is not done while a rule that contradicts it survives: remove the blocker instead of adding a second rule beside it.

## Biome

Install `@tutods/biome-config` and `@biomejs/biome` as dev dependencies, then extend the base plus the variant that matches the project.

```json
{
  "extends": ["@tutods/biome-config", "@tutods/biome-config/react"]
}
```

Variants: `react`, `nextjs`, `tailwind`, `nestjs`, `solidjs`, `sanity`. Biome owns formatting and linting, so never hand-format and never add ESLint or Prettier beside it.

## TypeScript

Extend one preset from `@tutods/typescript-config`: `base.json`, `react.json`, `tanstack-start.json`, `node.json` or `nestjs.json`.

```json
{ "extends": "@tutods/typescript-config/react.json" }
```

TanStack Start apps use `tanstack-start.json`, which differs from `react.json` in `verbatimModuleSyntax`.

## Renovate

Extend the preset from the repository, not from npm.

```json
{ "extends": ["github>tutods/lib//configs/renovate-config/default"] }
```

Renovate owns Node and dependency bumps, `.nvmrc` included. Do not add a rule that disables Node updates, and do not hand-bump a version Renovate manages unless asked.

## Check

Run the repo's own lint and type commands after any change. Name which ran.
