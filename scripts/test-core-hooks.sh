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
run destructive-guard.sh 'docker compose down -v' ask
run destructive-guard.sh 'docker compose -f ops/c.yml down --remove-orphans --volumes' ask
run destructive-guard.sh 'docker-compose down -v' ask
run destructive-guard.sh 'docker volume rm db_data' ask
run destructive-guard.sh 'docker system prune -af --volumes' ask
run destructive-guard.sh 'docker compose down' allow
run destructive-guard.sh 'docker compose up -d' allow
run destructive-guard.sh 'docker compose logs -v' allow

run secrets-guard.sh 'env' deny
run secrets-guard.sh 'printenv' deny
run secrets-guard.sh 'env FOO=1 node app.js' allow
run secrets-guard.sh 'echo $HOME' allow
run secrets-guard.sh 'git add .env' deny
run secrets-guard.sh 'git add src/.env.local' deny
run secrets-guard.sh 'git add .env.example' allow
run secrets-guard.sh 'git add src/index.ts' allow
run secrets-guard.sh 'doppler secrets' deny
run secrets-guard.sh 'doppler secrets get API_KEY --plain' deny
run secrets-guard.sh 'cd app && doppler secrets download --no-file' deny
run secrets-guard.sh 'doppler run -- printenv API_KEY' deny
run secrets-guard.sh 'doppler run -- env' deny
run secrets-guard.sh 'doppler secrets --only-names' allow
run secrets-guard.sh 'doppler secrets set API_KEY' deny
run secrets-guard.sh 'doppler secrets delete API_KEY -y' deny
run secrets-guard.sh 'doppler secrets set API_KEY --silent' allow
run secrets-guard.sh 'doppler secrets upload dev.env --silent' allow
run secrets-guard.sh 'doppler run -- pnpm dev' allow
run secrets-guard.sh 'doppler run -- env FOO=1 node app.js' allow

run pnpm-only.sh 'git status' allow
run pnpm-only.sh 'pnpm install' allow
run pnpm-only.sh 'npm install react' deny
run pnpm-only.sh 'yarn add react' deny
run pnpm-only.sh 'npm run build' allow

digest=$(CLAUDE_PLUGIN_ROOT="$hooks/.." "$hooks/session-digest.sh")
[ "${#digest}" -le 2500 ] || { echo "FAIL digest over 2500 chars: ${#digest}"; fail=1; }

python3 -I "$hooks/merge-gate.py" --check >/dev/null || { echo "FAIL merge-gate.py --check"; fail=1; }

tmp=$(mktemp -d)
trap 'rm -r "$tmp"' EXIT
cat >"$tmp/gh" <<'GH'
#!/usr/bin/env bash
echo "$*" >>"$FAKE_GH_LOG"
[ -z "${FAKE_GH_EXIT:-}" ] || exit "$FAKE_GH_EXIT"
printf '%s' "$FAKE_GH_JSON"
GH
chmod +x "$tmp/gh"

gate_cmd=$(jq -r '.hooks.PreToolUse[].hooks[].command | select(contains("merge-gate"))' "$hooks/hooks.json")
head_sha=0123456789abcdef0123456789abcdef01234567

pr_json() {
  local base=$1 sha=$2
  jq -cn --arg b "$base" --arg h "$head_sha" --arg s "$sha" \
    '{number: 7, baseRefName: $b, author: {is_bot: false}, headRefOid: $h, comments: [{body: "## Review loop: ready\n\n- Head: `\($s)`"}]}'
}

# gate <name> <branches> <tool> <command> <pr json> <gh exit> <allow|deny|block>
gate() {
  local name=$1 branches=$2 tool=$3 cmd=$4 json=$5 gh_exit=$6 want=$7 input out rc=0
  input=$(jq -cn --arg t "$tool" --arg c "$cmd" '{tool_name: $t, tool_input: {command: $c}}')
  : >"$tmp/log"
  out=$(PATH="$tmp:$PATH" CLAUDE_PLUGIN_ROOT="$hooks/.." CORE_MERGE_GATE_BRANCHES="$branches" \
    FAKE_GH_LOG="$tmp/log" FAKE_GH_JSON="$json" FAKE_GH_EXIT="$gh_exit" \
    bash -c "$gate_cmd" <<<"$input" 2>/dev/null) || rc=$?
  case "$want" in
    allow) [ "$rc" = 0 ] && [ -z "$out" ] ;;
    deny) [ "$rc" = 0 ] && printf '%s' "$out" | grep -q '"permissionDecision":"deny"' ;;
    block) [ "$rc" = 2 ] ;;
  esac || { echo "FAIL merge-gate $name: expected $want, got rc=$rc '$out'"; fail=1; }
}

ready=$(pr_json main "$head_sha")
stale=$(pr_json main ffffffffffffffffffffffffffffffffffffffff)

gate 'off by default' '' Bash 'gh pr merge 7' "$stale" '' allow
[ ! -s "$tmp/log" ] || { echo "FAIL merge-gate: gh called while off"; fail=1; }
gate 'off, mcp tool' '' mcp__github__merge_pull_request '' "$stale" '' allow
gate 'ready on head' main Bash 'gh pr merge 7 --squash' "$ready" '' allow
gate 'stale head' main Bash 'gh pr merge 7' "$stale" '' deny
gate 'second listed branch' 'dev, main' Bash 'gh pr merge 7' "$stale" '' deny
gate 'base not gated' main Bash 'gh pr merge 7' "$(pr_json topic ffff)" '' allow
gate 'chained merge' main Bash 'gh pr merge 7 && ls' "$ready" '' deny
gate 'api merge' main Bash 'gh api -X PUT repos/o/r/pulls/7/merge' "$ready" '' deny
gate 'mcp tool' main mcp__github__merge_pull_request '' "$ready" '' deny
gate 'unrelated command' main Bash 'git status' "$ready" '' allow
gate 'gh fails' main Bash 'gh pr merge 7' "$ready" 1 block
gate 'gh garbage' main Bash 'gh pr merge 7' 'not json' '' block

exit "$fail"
