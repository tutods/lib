#!/usr/bin/env bash
# One GitHub Release per release run, built from the package tags on its commit.
# Usage: create-github-release.sh [sha] | --tag-only <name@version>. DRY_RUN=1 prints instead of creating.
# The release tag must never match nx's `{projectName}@{version}` pattern, which anchors versions.
set -euo pipefail

git fetch --tags --quiet

notes=$(mktemp)
trap 'rm -f "$notes"' EXIT

render() {
  local tag name version old dir body npm rows='' sections='' bumps=''
  for tag in "$@"; do
    name=${tag%@*}
    version=${tag##*@}
    old=$(git tag -l "$name@*" --sort=-v:refname | awk -v t="$tag" 'found { print; found = 0 } $0 == t { found = 1 }')
    old=${old##*@}
    dir=$(jq -r --arg n "$name" 'select(.name == $n) | input_filename' {packages,configs,plugins}/*/package.json)
    dir=${dir%/package.json}
    [ -n "$dir" ] || { echo "No package directory for $name" >&2; return 1; }
    body=$(awk -v ver="$version" '
      /^##? / { flag = ($2 == ver); next }
      /^### .*Thank You/ { flag = 0 }
      flag && (started || NF) { started = 1; print }' "$dir/CHANGELOG.md")

    npm='—'
    if [[ $dir != plugins/* && -n $(npm view "$tag" version 2>/dev/null) ]]; then
      npm="[npm](https://www.npmjs.com/package/$name/v/$version)"
    fi
    rows+="| \`$name\` | ${old:+$old → }$version | $npm |"$'\n'

    if [[ $body == *'version bump only'* && $body != *'###'* ]]; then
      bumps+="${bumps:+, }$name $version"
    else
      sections+=$'\n'"## $name $version"$'\n\n'"${body:-No changelog entry.}"$'\n'
    fi
  done

  printf '| Package | Version | Published |\n| --- | --- | --- |\n%s%s' "$rows" "$sections"
  [ -z "$bumps" ] || printf '\nVersion bump only: %s\n' "$bumps"
}

if [ "${1:-}" = --tag-only ]; then
  render "$2"
  exit
fi

sha=${1:-}
if [ -z "$sha" ]; then
  # A merge commit carries the tags itself; a later retry has to find the release commit.
  sha=HEAD
  [ -n "$(git tag -l --points-at HEAD '@tutods/*')" ] ||
    sha=$(git log -1 --format=%H --grep='^chore(release): version packages')
fi
[ -n "$sha" ] || { echo "No release commit found" >&2; exit 1; }
sha=$(git rev-parse "$sha^{commit}")

tags=()
while IFS= read -r t; do tags+=("$t"); done < <(git tag -l --points-at "$sha" '@tutods/*')
[ ${#tags[@]} -gt 0 ] || { echo "No package tags on $sha"; exit 0; }

date=$(git show -s --format=%cs "$sha")
pr=$(git show -s --format=%s "$sha" | grep -oE '#[0-9]+' | head -n1 || true)
tag="release-${date}-${sha:0:7}"
title="$date${pr:+ ($pr)}"
render "${tags[@]}" >"$notes"

if [ -n "${DRY_RUN:-}" ]; then
  printf 'tag: %s\ntitle: %s\n\n' "$tag" "$title"
  cat "$notes"
elif gh release view "$tag" >/dev/null 2>&1; then
  echo "GitHub Release $tag already exists, skipping"
else
  gh release create "$tag" --target "$sha" --title "$title" --notes-file "$notes" ${LATEST:+--latest="$LATEST"}
fi
