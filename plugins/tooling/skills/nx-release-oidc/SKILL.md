---

name: nx-release-oidc
description: Release flow for an Nx monorepo that publishes to npm from GitHub Actions with a release pull request. Use when setting up or debugging nx release, version bumps from Conventional Commits, npm publishing, provenance, or release tags.
license: MIT
---

# nx release with a release PR

## Shape

1. A push to `main` runs a release-PR workflow: `nx release --skip-publish` computes bumps from Conventional Commits, force-pushes `release/next` and opens or updates a pull request.
2. Merging that pull request runs a publish workflow: build, `npm publish --provenance --access public` per public package, then tags and GitHub Releases. Trigger it on `pull_request` with type `closed`, guarded by `merged == true` and the head branch. Since December 2026 GitHub blocks `pull_request_target` by default on public repositories: the run ends in `startup_failure` with no jobs, the PR checks stay green and nothing is published.

## Rules

- Commit types decide shipped versions. A mislabeled commit publishes a wrong version.
- Nx attributes a commit to projects by the files it changed, not by its scope.
- Tags are created only after a successful publish, so a failed publish never leaves a tag for a version that does not exist. The tag is the anchor for the next bump.
- The publish step skips versions already in the registry, so a manual retry is safe.
- Nx skips `private: true` projects unless `release.projects` lists them.
- A change to a root file such as `nx.json` can make every project look affected.
- Never push a release commit by hand.

## Publishing auth

- `id-token: write` on the publish job is what signs `--provenance`.
- `npm publish` runs inside each package directory and ignores the root `.npmrc`, so write auth to a user-level npmrc and point `NPM_CONFIG_USERCONFIG` at it.
- Publish auth is easy to break and slow to debug. Do not tidy these steps while changing something else.

## Verify

`nx release --dry-run --skip-publish` shows the bumps without changing files. Confirm only the intended projects bump before merging. After the merge, confirm the new versions are on npm and tagged.
