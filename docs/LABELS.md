# GitHub labels

The automation in this repo applies labels by name. A label that does not exist makes the step that applies it fail or do nothing, so each one below has to exist in the repository.

## Who applies what

```mermaid
flowchart LR
    R["Renovate preset"] --> PR(["Pull request"])
    T["PR title check"] --> PR
    N["Release PR workflow"] --> PR
    S["Biome schema sync"] --> PR
    A["Triage skills"] --> I(["Issue"])
```

## Applied by Renovate

From `configs/renovate-config/default.json`. Every repository that extends the preset needs these too.

| Group       | Labels                                                                                              |
| ----------- | --------------------------------------------------------------------------------------------------- |
| Always      | `dependencies`, `renovate`                                                                          |
| Update type | `major-update`, `minor-patch-update`, `security`, `pin-digest`, `digest-update`, `dev-dependencies` |
| Priority    | `priority-high`, `priority-medium`, `priority-low`                                                  |
| Tooling     | `github-actions`, `docker`, `typescript`, `biome`, `testing`, `build-tools`, `dev-tooling`          |
| Stack       | `react`, `tanstack`, `nestjs`, `prisma`, `payload`, `sanity`, `better-auth`, `fontsource`, `ui`     |

## Applied by the pull request title check

`.github/workflows/commit-lint.yaml` maps the Conventional Commit type of the title to a label:

| Type       | Label           |
| ---------- | --------------- |
| `feat`     | `feature`       |
| `fix`      | `fix`           |
| `docs`     | `documentation` |
| `style`    | `style`         |
| `refactor` | `refactor`      |
| `perf`     | `performance`   |
| `test`     | `test`          |
| `build`    | `build`         |
| `ci`       | `CI/CD`         |
| `chore`    | `chore`         |
| `revert`   | `revert`        |

## Applied by the release and sync workflows

| Workflow                 | Labels                 |
| ------------------------ | ---------------------- |
| `release-pr.yaml`        | `release`, `automated` |
| `sync-biome-schema.yaml` | `chore`, `biome`       |

## Applied during triage

The agent skills use five triage roles. [agents/triage-labels.md](./agents/triage-labels.md) maps them to the labels here: `needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human` and `won't-fix`.

## Creating a missing label

```bash
gh label list --limit 200
gh label create tanstack --description "TanStack package updates"
```

`gh label create` fails on a label that already exists, which makes it safe to run for a name you are unsure about.
