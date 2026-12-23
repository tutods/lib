# 0001. Dependency updates do not release

- **Decision**: Renovate commits use `build(deps)`, and `build` bumps nothing in `nx.json`. Biome is the exception and keeps `fix(deps)`.
- **Why**: no published package has `dependencies`, so an update changes nothing a consumer installs. A commit that touches the root `package.json` or the lockfile counts for every project, so each weekly update used to publish a patch of all of them.
- **Why Biome differs**: its update rewrites the `$schema` of the published Biome presets, which a consumer does receive.
- **Why the security-audit pin differs**: its bump changes the commit that `.claude-plugin/marketplace.json` pins, and consumers read the marketplace from main, so it reaches every consumer on merge. It keeps `build(deps)` because no package or plugin version carries it, so a release would deliver nothing more, and it gets its own PR that never automerges.
- **Cost**: a Biome update still releases every project, because the same commit touches the root files.
- **Reopen when**: a published package gains a runtime dependency.
