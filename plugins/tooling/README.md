# tooling

Helps a repo adopt the shared `@tutods` presets, and set up or debug an Nx release that publishes to npm from GitHub Actions.

```bash
/plugin install tooling@tutods
```

## Skills

| Skill | Use it when |
| --- | --- |
| `tutods-configs` | Setting up linting, formatting, `tsconfig` or Renovate in a repo, or a lint, type or dependency-bot rule looks wrong in a repo that uses the presets |
| `nx-release-oidc` | Setting up or debugging `nx release`, version bumps from Conventional Commits, npm publishing, provenance or release tags |

## The presets it adopts

| Preset | Docs |
| --- | --- |
| `@tutods/biome-config` | [configs/biome-config](../../configs/biome-config/README.md) |
| `@tutods/typescript-config` | [configs/typescript-config](../../configs/typescript-config/README.md) |
| `@tutods/renovate-config` | [configs/renovate-config](../../configs/renovate-config/README.md) |

A rule that looks wrong in a consumer repo is fixed in the preset, here, and then rolled out. Patching the rule inside one repo's local config hides the problem from every other repo.

The release flow this repo itself runs is described in [docs/RELEASE.md](../../docs/RELEASE.md).

## Checking a change

```bash
claude plugin validate ./plugins/tooling --strict
claude plugin eval ./plugins/tooling --trust-plugin --no-publish --threshold 0.8 --model sonnet --judge-model haiku
```
