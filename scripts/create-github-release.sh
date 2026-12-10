#!/usr/bin/env bash
# One GitHub Release per release run, with a section per bumped package. DRY_RUN=1 prints instead of creating.
# The tag must never match nx's `{projectName}@{version}` pattern, which anchors versions.
set -euo pipefail

sha=${1:-$(git log -1 --format=%H --grep='^chore(release): version packages')}
[ -n "$sha" ] || { echo "No release commit found" >&2; exit 1; }
date=$(git show -s --format=%cs "$sha")
tag="release-${date}-${sha:0:7}"
notes=$(mktemp)
trap 'rm -f "$notes"' EXIT

while IFS= read -r pkg_json; do
  old=$(git show "$sha^:$pkg_json" 2>/dev/null | jq -r '.version' || true)
  name=$(git show "$sha:$pkg_json" | jq -r '.name')
  version=$(git show "$sha:$pkg_json" | jq -r '.version')
  [ "$old" != "$version" ] || continue

  {
    printf '## %s %s\n\n' "$name" "$version"
    git show "$sha:$(dirname "$pkg_json")/CHANGELOG.md" | awk -v ver="$version" '
      /^## / { flag = ($2 == ver); next }
      /^### .*Thank You/ { flag = 0 }
      flag'
  } >>"$notes"
done < <(git diff --name-only "$sha^" "$sha" -- 'packages/*/package.json' 'configs/*/package.json' 'plugins/*/package.json')

[ -s "$notes" ] || { echo "No version bumps in $sha"; exit 0; }

if [ -n "${DRY_RUN:-}" ]; then
  printf 'tag: %s\ntitle: %s\n\n' "$tag" "$date"
  cat "$notes"
elif gh release view "$tag" >/dev/null 2>&1; then
  echo "GitHub Release $tag already exists, skipping"
else
  gh release create "$tag" --target "$sha" --title "$date" --notes-file "$notes"
fi
