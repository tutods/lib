# Release process

Releases are automatic. Conventional Commits decide the versions, Nx writes the changelogs, and two GitHub Actions workflows do the rest. You review and merge one pull request.

## The flow

![A push to main runs release-pr.yaml, which runs nx release, force-pushes release/next and opens the release PR. Merging it runs release.yaml, which publishes to npm, pushes version tags and creates one GitHub release](./diagrams/release-flow.svg)

## Step 1: the release pull request

`.github/workflows/release-pr.yaml` runs on every push to `main` that touches `packages/**`, `configs/**` or `plugins/**`, and on manual dispatch. It skips itself when the head commit message contains `[release]` or `release/next`, so a release never triggers another one.

1. Runs `nx release --skip-publish`. Nx reads the commits since each project's last tag, bumps `package.json` and writes the project's `CHANGELOG.md`.
2. Commits the result as `chore(release): version packages [release]`.
3. Runs `scripts/sync-plugin-versions.mjs` and amends the commit, so each plugin's `.claude-plugin/plugin.json` carries the same version as its `package.json`.
4. Force-pushes the commit to `release/next`.
5. Opens or updates the pull request `chore(release): version packages`, labelled `release` and `automated`, with the list of new versions.

When no commit since the last tags is releasable, or a specifier matches the current version, the workflow stops with a notice and opens nothing.

Before you merge, check that the version bumps match what you expect and that the changelogs read correctly. Merge with a merge commit.

### Pick the version with a specifier

Dispatch `release-pr.yaml` manually with `specifier` and `projects` (for example `0.3.0` and `@tutods/plugin-core`). That run versions only those projects.

- On `0.x`, only an exact version gives the minor: Nx shifts keywords down, so `minor` gives a patch and `major` gives a minor.
- The changelog lists the commits that touched the project since its last tag, as a normal run does. It reads "a version bump only" when there are none.
- The run replaces any open release pull request. Bumps pending for other projects drop out of it and come back on the next push to `main` that touches a package, config or plugin, or on a plain `gh workflow run release-pr.yaml`.
- Merge its pull request before the next such push. That push reruns the workflow without the specifier and force-pushes `release/next` over it.

## Step 2: publish

`.github/workflows/release.yaml` runs when a pull request from `release/next` is merged into `main`, and on manual dispatch. Every job checks out the merge commit of the release pull request, so a commit that lands on `main` during the run is neither published nor tagged.

![build-and-publish runs first, tag runs only when it succeeds, and github-releases runs only after tag. A failed publish leaves no tags and no release](./diagrams/release-jobs.svg)

| Job                 | What it does                                                                                                                                                                                                                    |
| ------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `build-and-publish` | Builds everything, then runs `npm publish --provenance --access public` for each public package under `packages/` and `configs/`. A version already on npm is skipped. Then it points the `latest` dist-tag at the new versions |
| `tag`               | Creates an annotated tag `<package name>@<version>` for every package, config and plugin, and pushes them. Existing tags are skipped                                                                                            |
| `github-releases`   | Runs `scripts/create-github-release.sh`, which creates one GitHub release for the run                                                                                                                                           |

Tags come after the publish on purpose. A failed publish leaves no tag behind, so Nx never anchors the next release on a version that does not exist on npm.

### npm authentication

The publish step authenticates with the `NPM_ACCESS_TOKEN` repository secret. The job also holds `id-token: write`, which signs the provenance attestation. The token is written to a user-level npmrc in the runner's temp directory, because `npm publish` runs inside each package folder and ignores the root `.npmrc` there. Leave that setup as it is.

## Version rules

Versions are independent per project. The rules come from `release.conventionalCommits` in `nx.json`:

| Commit type                                          | Bump                                          |
| ---------------------------------------------------- | --------------------------------------------- |
| `feat`                                               | Minor, or patch while the project is on `0.x` |
| `fix`                                                | Patch                                         |
| `docs`, `refactor`, `style`, `ci`, `chore`, `revert` | Patch                                         |
| `test`, `build`                                      | None                                          |
| Breaking change (`!` or a `BREAKING CHANGE` footer)  | Major, or minor while the project is on `0.x` |

Nx takes every commit since the project's last tag and applies the highest bump among them. A commit counts for a project when it touches that project's files.

Three things follow from this:

- A mislabeled commit ships the wrong version. Pick the type with the release in mind.
- A change to `nx.json` or the lockfile can make every project look affected, which patch-bumps all of them once.
- A plugin scope (`core`, `workflow`, `tooling` and the rest) matches no project name, since the projects are `@tutods/plugin-<name>`. Nx then bumps patch for every releasable scoped plugin commit, `feat` and breaking included. To ship a plugin minor or major, pick the version with a specifier.

## Tags and GitHub releases

Version tags follow `releaseTag.pattern` in `nx.json`, `{projectName}@{version}`:

```
@tutods/components@0.9.9
@tutods/biome-config@0.15.16
@tutods/plugin-core@0.2.27
```

Only the release workflow creates them. `nx release` itself commits and does not tag or push.

Each run also creates one GitHub release, tagged `release-<date>-<short sha>`. That name never matches the version pattern, so Nx does not read it as a version. The release notes hold one section per bumped project, taken from its changelog. Preview the notes locally with:

```bash
DRY_RUN=1 bash scripts/create-github-release.sh
```

## Plugins in the pipeline

Plugins are private packages that never reach npm, and they still get versions and tags:

- `release.projects` in `nx.json` lists `plugins/*`, because Nx skips private projects unless they are listed.
- The version lands in `plugins/<name>/package.json` and is synced into `plugin.json`, which is the version consumers see.
- The publish and dist-tag loops read only `packages/*` and `configs/*`, and skip a private package.
- The tag loop tags every project, private or not, because the tag anchors the next release.

`configs/renovate-config` is private too: consumers extend the preset from GitHub, so it is versioned and tagged but never published.

## Running it by hand

| You want to                                     | Do this                                                                                                                       |
| ----------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------- |
| Rebuild the release pull request                | `gh workflow run release-pr.yaml`                                                                                             |
| Pick a version for one project                  | `gh workflow run release-pr.yaml -f specifier=0.3.0 -f projects=@tutods/plugin-core`, see "Pick the version with a specifier" |
| Retry a publish that failed part-way            | `gh workflow run release.yaml`. Published versions and existing tags are skipped                                              |
| See the next versions without changing anything | `pnpm exec nx release --skip-publish --dry-run`                                                                               |

## When something goes wrong

| Situation                                         | What happened                                                                      | What to do                                                                                                            |
| ------------------------------------------------- | ---------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------- |
| Publish failed                                    | No tags were pushed and no release was created                                     | Read the job log, fix the cause, then run `release.yaml` again                                                        |
| A bad version is on npm                           | The version is permanent                                                           | Ship a `fix` commit. Do not unpublish: the same version can never be published again and consumers break              |
| The release pull request was merged by accident   | The versions are published and tagged                                              | If the content is fine, accept it. If not, ship a fix                                                                 |
| The release pull request shows an unexpected bump | A commit carried the wrong type, or a shared file made every project look affected | Decide whether the bump is acceptable. The next push to `main` rebuilds `release/next`, so nothing is lost by waiting |

## Related

- [CONTRIBUTING.md](../CONTRIBUTING.md) for commit types and scopes
- [ADDING_PACKAGES.md](./ADDING_PACKAGES.md) for the first release of a new package
- [nx.json](../nx.json) for the release configuration
