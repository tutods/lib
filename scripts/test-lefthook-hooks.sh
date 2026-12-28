#!/usr/bin/env bash
# Runs configs/lefthook/env-guard.yml through lefthook in a throwaway repo.
set -uo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
lefthook="$root/node_modules/.bin/lefthook"
repo=$(mktemp -d)
trap 'rm -rf "$repo"' EXIT
fail=0
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1

cp "$root/configs/lefthook/env-guard.yml" "$repo/lefthook.yml"
cd "$repo" || exit 1
git init -q

# env_case <path> <allow|deny>
env_case() {
  local got=allow
  mkdir -p "$(dirname "$1")"
  : >"$1"
  git add -f -- "$1"
  "$lefthook" run pre-commit >/dev/null 2>&1 || got=deny
  [ "$got" = "$2" ] || { echo "FAIL env-guard: '$1' expected $2, got $got"; fail=1; }
  git rm -qf --cached -- "$1"
  rm -- "$1"
}

env_case src/index.ts allow
env_case .env deny
env_case app/.env.local deny
env_case .env/key deny
env_case 'é/.env' deny
env_case .env.example allow
env_case app/.env.template allow
env_case .environment allow

exit "$fail"
