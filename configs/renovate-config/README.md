<!-- omit from toc -->
# ![Renovate Config](https://img.shields.io/badge/Renovate-%40tutods%2Frenovate--config-1A1F6C?logo=renovate&logoSize=auto&style=for-the-badge)

![License](https://img.shields.io/github/license/tutods/lib?style=for-the-badge)

---

## Table of Contents

- [📄 Goal](#-goal)
  - [💡 What you get](#-what-you-get)
- [✨ Features](#-features)
- [❓ How to install and use it](#-how-to-install-and-use-it)
  - [Recommended usage](#recommended-usage)
  - [Adding project-specific rules](#adding-project-specific-rules)
  - [Overriding inherited settings](#overriding-inherited-settings)
- [⚙️ What's included](#️-whats-included)
  - [Core settings](#core-settings)
  - [Package rules](#package-rules)
- [📋 Compatibility](#-compatibility)

## 📄 Goal

This is a **shared Renovate preset**: a single source of truth for dependency update automation across `@tutods` projects. Extend it once per repo and get consistent automerge policies, security scanning, digest pinning, and labeling without duplicating config.

### 💡 What you get

| Area                                        | Behavior                                                                         |
| ------------------------------------------- | -------------------------------------------------------------------------------- |
| **Minor & patch**                           | One weekly PR for every non-major update, auto-merged                            |
| **Major**                                   | Requires dashboard approval                                                      |
| **Security advisories**                     | Instantly processed, auto-merged (minor/patch), grouped with `fix(deps):` prefix |
| **GitHub Actions**                          | Digest-pinned, minor/patch auto-merged                                           |
| **Docker images**                           | Digest-pinned, minor/patch auto-merged                                           |
| **devDependencies**                         | Major updates grouped                                                            |
| **TypeScript, Biome, Testing, Build tools** | Dedicated groups and commit prefixes for major updates                           |
| **pnpm**                                    | Runs `pnpm dedupe` post-update                                                   |
| **Lockfile**                                | Monthly maintenance PR                                                           |

## ✨ Features

- 🔐 **Supply-chain hardening** — digest pinning for Docker images and GitHub Actions, OSV vulnerability scanning
- 🤖 **Smart automerge** — minor/patch bumps auto-merge; major bumps require explicit dashboard approval
- 🛡️ **Emergency brake** — label any dependency `renovate:stop` to freeze its updates
- 📦 **Ecosystem-aware** — separate groups for TypeScript, Biome, testing, build tools, devDependencies
- 🔄 **Rollback PRs** — creates PRs when a version is pulled from the registry
- ⏳ **Minimum release age** — waits 3 days for an npm release and 1 day for anything else before picking it up (avoids broken and malicious releases); a pinned marketplace commit has no release date, so it is not held
- 🧹 **Dashboard autoclose** — auto-closes the dashboard issue when no open updates remain
- 🧩 **Config migration** — Renovate self-updates its own config when breaking changes happen
- 📝 **Changelogs** — embeds changelog details in the PR description
- 📦 **pnpm-native** — dedupes the lockfile automatically after every bump

## ❓ How to install and use it

### Recommended usage

Create or update your `.github/renovate.json` and extend the repository-hosted preset:

```json
{
  "$schema": "https://docs.renovatebot.com/renovate-schema.json",
  "extends": ["github>tutods/lib//configs/renovate-config/default"]
}
```

That's it. You get all the rules, automerge policies, and security scanning listed above.

For repos in the same GitHub organization, you can also use the local preset syntax:

```json
{
  "$schema": "https://docs.renovatebot.com/renovate-schema.json",
  "extends": ["local>tutods/lib//configs/renovate-config/default"]
}
```

The preset is read from this repository. It is no longer published to npm: versions up to 0.0.22 remain there, and Renovate recommends repository-hosted presets over npm ones.

### Adding project-specific rules

Add them alongside the preset — they merge on top:

```json
{
  "$schema": "https://docs.renovatebot.com/renovate-schema.json",
  "extends": ["github>tutods/lib//configs/renovate-config/default"],
  "timezone": "America/New_York",
  "packageRules": [
    {
      "description": "Group TanStack packages",
      "matchPackageNames": ["@tanstack/{/,}**"],
      "groupName": "TanStack",
      "groupSlug": "tanstack"
    }
  ]
}
```

### Overriding inherited settings

Any key you set in your local `renovate.json` overrides the inherited value. For example, to change the schedule:

```json
{
  "extends": ["github>tutods/lib//configs/renovate-config/default"],
  "schedule": ["before 6am on Monday"]
}
```

## ⚙️ What's included

### Core settings

| Setting                         | Value                                                           | Why                                               |
| ------------------------------- | --------------------------------------------------------------- | ------------------------------------------------- |
| `schedule`                      | `before 3am every weekday`                                      | Runs outside working hours                        |
| `timezone`                      | `Europe/Lisbon`                                                 | Consistent timezone reference                     |
| `prHourlyLimit`                 | `2`                                                             | Prevents PR floods                                |
| `prConcurrentLimit`             | `10`                                                            | Keeps the PR list manageable                      |
| `branchConcurrentLimit`         | `3`                                                             | Limits parallel branch noise                      |
| `minimumReleaseAge`             | `1 day`, `3 days` for npm, none for a pinned marketplace commit | Avoids broken and malicious releases              |
| `rebaseWhen`                    | `conflicted`                                                    | Only force-push when needed                       |
| `rangeStrategy`                 | `bump`                                                          | Bumps ranges to the new version                   |
| `separateMinorPatch`            | `true`                                                          | Separate PRs for minor and patch                  |
| `separateMultipleMajor`         | `false`                                                         | One PR when a dependency is several majors behind |
| `dependencyDashboardApproval`   | `false`                                                         | Only major updates need approval, by package rule |
| `dependencyDashboard.autoclose` | `true`                                                          | Auto-closes dashboard when clean                  |
| `stopUpdatingLabel`             | `renovate:stop`                                                 | Emergency brake for vulnerable deps               |
| `osvVulnerabilityAlerts`        | `true`                                                          | OSV/GHSA vulnerability scanning                   |
| `fetchChangeLogs`               | `"pr"`                                                          | Embeds changelogs in PR body                      |
| `rollbackPrs`                   | `true`                                                          | Creates rollback PRs for pulled releases          |
| `configMigration`               | `true`                                                          | Auto-migrates config on breaking Renovate changes |
| `postUpdateOptions`             | `["pnpmDedupe"]`                                                | Dedupes pnpm lockfile after updates               |
| `lockFileMaintenance`           | Monthly, auto-merged                                            | Keeps the lockfile healthy                        |

### Package rules

| Rule                              | Scope                                 | Automerge                        |
| --------------------------------- | ------------------------------------- | -------------------------------- |
| Major updates                     | All ecosystems                        | No (dashboard approval required) |
| All non-major updates             | All ecosystems                        | Yes, one weekly PR               |
| Minor update of a `0.x` version   | All ecosystems                        | No (dashboard approval required) |
| Peer dependency ranges            | `peerDependencies`                    | Widened, never bumped            |
| Security advisories (minor/patch) | All ecosystems                        | Yes                              |
| Security advisories (major)       | All ecosystems                        | No                               |
| devDep major                      | devDependencies                       | No (grouped)                     |
| GitHub Actions (minor/patch)      | `github-tags`                         | Yes, digest-pinned               |
| GitHub Actions (major)            | `github-tags`                         | No, digest-pinned                |
| Docker (minor/patch)              | `docker`                              | Yes, digest-pinned               |
| Docker (major)                    | `docker`                              | No, digest-pinned                |
| TypeScript packages (major)       | TS ecosystem                          | No (grouped)                     |
| Biome packages (major)            | Biome ecosystem                       | No (grouped)                     |
| Testing packages (major)          | Jest, Vitest, Testing Library         | No (grouped)                     |
| Build tools (major)               | Webpack, Vite, Rollup, esbuild        | No (grouped)                     |
| Pinned marketplace commit         | `git-refs` in `.claude/settings.json` | No, own PR, no release-age wait  |
## 📋 Compatibility

- **Renovate** v44.232.0+
- **Node.js** v20+
- Works with npm, yarn, and pnpm projects
- Recommended examples use GitHub-hosted preset paths

---

_Last updated: Renovate v44.232.0+ — repository-hosted preset usage, digest pinning, config migration, rollback PRs_
