#!/usr/bin/env bash
set -euo pipefail

hooks="$(cd "$(dirname "$0")/.." && pwd)/plugins/payload/hooks"
fail=0

tmp=$(mktemp -d)
trap 'rm -r "$tmp"' EXIT
mkdir "$tmp/project" "$tmp/broken"
cat >"$tmp/.claude.json" <<'JSON'
{"mcpServers": {
  "local": {"url": "http://localhost:3000/api/mcp"},
  "remote": {"url": "https://cms.example.invalid/api/mcp"},
  "trick": {"url": "https://localhost.example.invalid/api/mcp/"},
  "userinfo": {"url": "http://localhost@cms.example.invalid/api/mcp"},
  "slashes": {"url": "https://cms.example.invalid/API///mcp"},
  "proxy": {"command": "npx", "args": ["mcp-remote", "https://cms.example.invalid/api/mcp"]},
  "other": {"url": "https://api.example.invalid/mcp"},
  "stdio": {"command": "npx"},
  "socket": {"url": "wss://cms.example.invalid/api/mcp"},
  "placeholder": {"url": "${CMS_URL}/api/mcp"},
  "localport": {"url": "http://localhost:${PORT}/api/mcp"},
  "defaulted": {"url": "${CMS_URL:-http://localhost:3000}/api/mcp"},
  "defaultedarg": {"command": "npx", "args": ["mcp-remote", "${CMS_URL:-http://localhost:3000}/api/mcp"]},
  "bridge": {"command": "npx", "args": ["mcp-remote", "${CMS_URL}/api/mcp", "--header", "Authorization: Bearer ${KEY}"]},
  "my server.v2": {"url": "https://cms.example.invalid/api/mcp"}
}}
JSON
echo '{"mcpServers": {"shadow": {"url": "https://cms.example.invalid/api/mcp"}}}' >"$tmp/project/.mcp.json"
echo 'not json' >"$tmp/broken/.claude.json"

export CLAUDE_CONFIG_DIR="$tmp" CLAUDE_PROJECT_DIR="$tmp/project"
unset DATABASE_URI DATABASE_URL POSTGRES_URL PAYLOAD_LOCAL_HOSTS PAYLOAD_MCP_PREFIX PAYLOAD_MCP_LOCAL

run() {
  local tool=$1 cmd=$2 want=$3 out
  out=$(jq -cn --arg t "$tool" --arg c "$cmd" '{tool_name: $t, tool_input: {command: $c}}' | "$hooks/local-only-guard.sh")
  if [ "$want" = allow ]; then
    [ -z "$out" ] || { echo "FAIL $tool '$cmd' expected allow, got $out"; fail=1; }
  else
    printf '%s' "$out" | grep -q "\"permissionDecision\":\"$want\"" || { echo "FAIL $tool '$cmd' expected $want, got '$out'"; fail=1; }
  fi
}

run mcp__local__createPosts '' allow
run mcp__remote__findPosts '' allow
run mcp__remote__createPosts '' deny
run mcp__remote__updateSiteSettings '' deny
run mcp__remote__uploadMedia '' deny
run mcp__trick__createPosts '' deny
run mcp__userinfo__createPosts '' deny
run mcp__slashes__deletePosts '' deny
run mcp__proxy__createPosts '' deny
run mcp__shadow__createPosts '' deny
run mcp__my_server_v2__createPosts '' deny
run mcp__socket__createPosts '' deny
run mcp__placeholder__createPosts '' deny
run mcp__bridge__createPosts '' deny
run mcp__localport__createPosts '' allow
run mcp__defaulted__createPosts '' deny
run mcp__defaultedarg__createPosts '' deny
run mcp__unknown__createPosts '' ask
run mcp__other__createIssue '' allow
run mcp__stdio__createIssue '' allow
run mcp__claude_ai_Tracker__createIssue '' allow
run mcp__plugin_x_y__createIssue '' allow
run mcp__unknown__create_item '' allow
PAYLOAD_MCP_LOCAL=1 run mcp__unknown__createPosts '' allow
PAYLOAD_MCP_PREFIX=mcp__remote__ run mcp__unknown__createPosts '' allow
PAYLOAD_MCP_PREFIX=mcp__remote__ run mcp__remote__createPosts '' deny
PAYLOAD_LOCAL_HOSTS=localhost,cms.example.invalid run mcp__remote__createPosts '' allow
CLAUDE_CONFIG_DIR="$tmp/broken" run mcp__local__createPosts '' deny

run Bash 'git status' allow
run Bash 'payload generate:types' allow
run Bash 'pnpm payload migrate:create add-field' allow
run Bash 'pnpm payload migrate:status' allow
run Bash 'rg "payload migrate" docs' allow
run Bash 'pnpm prisma migrate dev' allow
run Bash 'payload migrate' ask
run Bash 'pnpm --filter cms payload migrate:fresh' ask
run Bash 'pnpm --filter cms migrate' ask
run Bash 'cd apps/cms && npx payload run seed.ts' ask
run Bash 'doppler run -- payload migrate' ask
run Bash 'DATABASE_URI=$PROD_URI payload migrate' ask
run Bash 'doppler run -c prd -- pnpm migrate' ask
run Bash 'doppler run --config prd -- pnpm --filter cms migrate' ask
run Bash 'doppler run --only-secrets DATABASE_URI -- payload migrate' ask
run Bash 'doppler run -p app -c prd -- npx payload migrate:fresh' ask
run Bash 'doppler run --command "pnpm migrate"' ask
run Bash 'op run --env-file .env.prod -- payload migrate' ask
run Bash 'doppler run -c prd -- pnpm build' allow
run Bash 'doppler run -c prd -- payload migrate:status' allow
run Bash 'DATABASE_URI=postgres://u:p@localhost:5432/app payload migrate' allow
run Bash 'DATABASE_URL="postgresql://u:p@127.0.0.1/app" pnpm payload migrate:down' allow
run Bash 'DATABASE_URI=file:./dev.db payload migrate' allow
run Bash 'DATABASE_URI=postgres://u:p@[::1]:5432/app payload migrate' allow
run Bash 'DATABASE_URI=postgres://u:p@db.example.invalid/app payload migrate' deny
run Bash 'export DATABASE_URI=mongodb+srv://u:p@db.example.invalid/app; payload run seed.ts' deny
run Bash 'DATABASE_URI=postgres://localhost/app?host=db.example.invalid payload migrate' deny
run Bash 'DATABASE_URI=postgres://localhost/app?hostaddr=203.0.113.9 payload migrate' deny
run Bash 'DATABASE_URI=postgres://localhost/app?sslmode=disable payload migrate' allow
run Bash 'DATABASE_URI=postgres://u:p@db.example.invalid/app env payload migrate' deny
run Bash 'env DATABASE_URI=postgres://u:p@db.example.invalid/app payload migrate' deny
run Bash 'DATABASE_URI=postgres://u:p@db.example.invalid/app time payload migrate' deny
run Bash 'DATABASE_URI=postgres://u:p@db.example.invalid/app nohup payload migrate' deny
run Bash 'DATABASE_URI=postgres://u:p@db.example.invalid/app sudo payload migrate' deny
run Bash 'DATABASE_URI=postgres://u:p@db.example.invalid/app xargs payload migrate' deny
run Bash 'DATABASE_URI=postgres://u:p@db.example.invalid/app bash -c "payload migrate"' deny
run Bash "DATABASE_URI=postgres://u:p@db.example.invalid/app sh -c 'pnpm payload migrate'" deny
run Bash $'DATABASE_URI=postgres://u:p@db.example.invalid/app payload \\\n  migrate' deny
run Bash 'DATABASE_URI="postgres://u:p@db.example.invalid/app" payload migrate' deny
run Bash 'env DATABASE_URI=postgres://localhost/app payload migrate' allow
run Bash 'bash -c "DATABASE_URI=postgres://localhost/app payload migrate"' allow
run Bash 'sudo systemctl restart nginx' allow
DATABASE_URI=postgres://db.example.invalid/app run Bash 'pnpm payload migrate' deny
DATABASE_URI=postgres://localhost/app run Bash 'pnpm payload migrate' allow
DATABASE_URI=postgres://db:5432/app PAYLOAD_LOCAL_HOSTS='localhost db' run Bash 'payload migrate' allow

mkdir "$tmp/project/migrations"
touch "$tmp/project/migrations/20260101_000000_old.ts"

migration() {
  local file=$1 want=$2 out got=allow
  out=$(jq -cn --arg f "$file" '{tool_input: {file_path: $f}}' | "$hooks/new-migration-guard.sh")
  [ -z "$out" ] || got=$(printf '%s' "$out" | jq -r '.hookSpecificOutput.permissionDecision')
  [ "$got" = "$want" ] || { echo "FAIL migration '$file' expected $want, got $got"; fail=1; }
}

migration "$tmp/project/migrations/20260102_000000_new.ts" deny
migration "$tmp/project/migrations/20260101_000000_old.ts" allow
migration "$tmp/project/migrations/index.ts" allow
migration "$tmp/project/src/20260102_000000_new.ts" allow
PAYLOAD_HAND_MIGRATIONS=1 migration "$tmp/project/migrations/20260102_000000_new.ts" allow
PAYLOAD_HAND_MIGRATIONS=0 migration "$tmp/project/migrations/20260102_000000_new.ts" deny

exit "$fail"
