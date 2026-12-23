#!/usr/bin/env bash
# Runs `claude plugin eval` on a copy of a plugin with its `dependencies` removed.
# The eval sandbox installs no dependencies, so a plugin that declares any (workflow and core do) fails to load there and
# every case that expects its skills scores 0 for the wrong reason.
# Usage: scripts/eval-plugin.sh <plugin> [claude plugin eval options...]
set -euo pipefail

if [ $# -lt 1 ]; then
  echo "usage: $0 <plugin> [claude plugin eval options...]" >&2
  exit 2
fi

root="$(cd "$(dirname "$0")/.." && pwd)"
plugin=$1
shift

source_dir="$root/plugins/$plugin"
if [ ! -f "$source_dir/.claude-plugin/plugin.json" ]; then
  echo "eval-plugin: no plugin at $source_dir" >&2
  exit 2
fi

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

mkdir -p "$work/$plugin"
(cd "$source_dir" && tar -cf - --exclude=evals/results .) | (cd "$work/$plugin" && tar -xf -)

manifest="$work/$plugin/.claude-plugin/plugin.json"
jq 'del(.dependencies)' "$manifest" >"$manifest.tmp"
mv "$manifest.tmp" "$manifest"

cd "$work"
claude plugin eval "./$plugin" --trust-plugin --no-publish "$@"
