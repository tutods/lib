#!/usr/bin/env bash
set -euo pipefail

hooks="$(cd "$(dirname "$0")/.." && pwd)/plugins/core/hooks"
fail=0

run() {
  local hook=$1 cmd=$2 want=$3 out
  out=$(jq -cn --arg c "$cmd" '{tool_input: {command: $c}}' | "$hooks/$hook")
  if [ "$want" = allow ]; then
    [ -z "$out" ] || { echo "FAIL $hook: '$cmd' expected allow, got $out"; fail=1; }
  else
    printf '%s' "$out" | grep -q "\"permissionDecision\":\"$want\"" || { echo "FAIL $hook: '$cmd' expected $want, got '$out'"; fail=1; }
  fi
}

run destructive-guard.sh 'git push --force origin main' ask
run destructive-guard.sh 'git reset --hard HEAD~1' ask
run destructive-guard.sh 'rm -rf node_modules' ask
run destructive-guard.sh 'rm -rf /tmp/x' allow
run destructive-guard.sh 'ssh host ls' ask
run destructive-guard.sh 'git status' allow

run secrets-guard.sh 'env' deny
run secrets-guard.sh 'printenv' deny
run secrets-guard.sh 'env FOO=1 node app.js' allow
run secrets-guard.sh 'echo $HOME' allow
run secrets-guard.sh 'git add .env' deny
run secrets-guard.sh 'git add src/.env.local' deny
run secrets-guard.sh 'git add .env.example' allow
run secrets-guard.sh 'git add src/index.ts' allow

run pnpm-only.sh 'git status' allow
run pnpm-only.sh 'pnpm install' allow
run pnpm-only.sh 'npm install react' deny
run pnpm-only.sh 'yarn add react' deny
run pnpm-only.sh 'npm run build' allow

digest=$(CLAUDE_PLUGIN_ROOT="$hooks/.." "$hooks/session-digest.sh")
[ "${#digest}" -le 2500 ] || { echo "FAIL digest over 2500 chars: ${#digest}"; fail=1; }

exit "$fail"
