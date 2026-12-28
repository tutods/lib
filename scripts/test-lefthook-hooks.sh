#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
fail=0
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
export GIT_AUTHOR_NAME=test GIT_AUTHOR_EMAIL=test@example.com
export GIT_COMMITTER_NAME=test GIT_COMMITTER_EMAIL=test@example.com
export LEFTHOOK=1 LEFTHOOK_BIN="$root/node_modules/.bin/lefthook"

wiring=$(cd "$root" && "$LEFTHOOK_BIN" dump --format json)
for hook in pre-commit pre-merge-commit; do
  jq -e --arg h "$hook" '.[$h].scripts["env-guard.sh"]' <<<"$wiring" >/dev/null || {
    echo "FAIL wiring: .lefthook.yml does not run env-guard on $hook"
    fail=1
  }
done

expect() {
  local name=$1 want=$2 got=allow out
  shift 2
  out=$("$@" 2>&1) || got=error
  [[ $got = error && $out = *'.env files hold secrets'* ]] && got=deny
  [ "$got" = "$want" ] || { echo "FAIL $mode: $name expected $want, got $got: $out"; fail=1; }
  git reset -q --hard base
}

env_case() {
  mkdir -p "$(dirname "$1")"
  echo x >"$1"
  git add -f -- "$1"
  expect "'$1'" "$2" git commit -qm x
}

merge_case() {
  git checkout -qB side base
  echo x >"$1"
  git add -f -- "$1"
  git commit -qnm side
  git checkout -q main
  expect "merging '$1'" "$2" git merge -q --no-ff --no-edit side
}

cases() {
  env_case src/index.ts allow
  env_case .env deny
  env_case .ENV deny
  env_case app/.env.local deny
  env_case .env/key deny
  env_case .env/.env.example deny
  env_case .env.local/.env.example deny
  env_case 'é/.env' deny
  env_case .env.example allow
  env_case .env.EXAMPLE allow
  env_case .env.sample allow
  env_case app/.env.template allow
  env_case .environment allow

  ln -s target .env
  git add -f .env
  git commit -qnm 'track a symlink'
  rm .env
  echo x >.env
  git add -f .env
  expect 'symlink turned into a file' deny git commit -qm x

  echo x >.env
  git add -f .env
  git commit -qnm 'track .env'
  git rm -q .env
  expect 'deleting a tracked .env' allow git commit -qm x

  echo x >.env
  git add -f .env
  git commit -qnm 'track .env'
  echo y >.env
  expect 'tracked .env committed by name' deny git commit -qm x .env

  merge_case .env deny
  merge_case other.txt allow
}

consumer() {
  mode=$1
  git init -q -b main "$tmp/$mode"
  cd "$tmp/$mode"
  [ "$mode" = remotes ] || cp -R "$tmp/shared/.lefthook" "$tmp/shared/configs" .
  printf '%s\n' "$2" >lefthook.yml
  git add -A
  git commit -qm base
  git tag base
  "$LEFTHOOK_BIN" install >/dev/null
  cases
}

git init -q -b main "$tmp/shared"
mkdir "$tmp/shared/configs"
cp -R "$root/.lefthook" "$tmp/shared/"
cp -R "$root/configs/lefthook" "$tmp/shared/configs/"
git -C "$tmp/shared" add -A
git -C "$tmp/shared" commit -qm shared

consumer extends 'extends: [configs/lefthook/env-guard.yml]'
consumer remotes "remotes: [{git_url: '$tmp/shared', ref: main, configs: [configs/lefthook/env-guard.yml]}]"

exit "$fail"
