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
unset DATABASE_URI DATABASE_URL POSTGRES_URL PAYLOAD_LOCAL_HOSTS PAYLOAD_MCP_PREFIX PAYLOAD_MCP_LOCAL PAYLOAD_DOPPLER_LOOKUP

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

export FAKE_MODE=''
local_json='{"DATABASE_URI": {"computed": "postgres://u:fakepass@localhost:5432/app"}}'
remote_json='{"DATABASE_URI": {"computed": "postgres://u:fakepass@db.example.invalid/app"}}'
url_json='{"DATABASE_URL": {"computed": "postgres://u:fakepass@localhost:5432/app"}}'

# lookup <json> <command> <allow|ask|deny> <called|unused> [dir]
lookup() {
  local json=$1 cmd=$2 want=$3 calls=$4 dir=${5:-$tmp/project} out got=allow used=unused
  : >"$FAKE_LOG"
  out=$(jq -cn --arg c "$cmd" --arg d "$dir" '{tool_name: "Bash", cwd: $d, tool_input: {command: $c}}' |
    FAKE_JSON=$json PATH="$tmp/bin:$PATH" "$BASH_UNDER_TEST" "$hooks/local-only-guard.sh" 2>&1)
  case "$out" in *example.invalid* | *fakepass*) echo "FAIL lookup '$cmd' leaked the address"; fail=1; return ;; esac
  [ -z "$out" ] || got=$(printf '%s' "$out" | jq -r '.hookSpecificOutput.permissionDecision')
  [ "$got" = "$want" ] || { echo "FAIL lookup '$cmd' expected $want, got $got"; fail=1; }
  [ ! -s "$FAKE_LOG" ] || used=called
  [ "$used" = "$calls" ] || { echo "FAIL lookup '$cmd' expected doppler $calls, got $used"; fail=1; }
  if [ "$used" = called ] && [ "$(cat "$FAKE_LOG")" != "$dir|secrets get DATABASE_URI DATABASE_URL POSTGRES_URL --json --no-exit-on-missing-secret --no-check-version" ]; then
    echo "FAIL lookup '$cmd' called doppler more than once, elsewhere or with other arguments"; fail=1
  fi
}

lookup_cases() {
  # A directory per pass, so the passes can run side by side.
  local tmp=$tmp/$1 BASH_UNDER_TEST=$2 cmd start remote=postgres://db.example.invalid/app near=postgres://localhost/app
  local -x FAKE_LOG="$tmp/doppler.log"
  mkdir -p "$tmp"/{bin,tools,project,scripted,wrapped,prepayload,postpayload}
  echo '{"scripts": {"payload": "cross-env NODE_OPTIONS=--no-deprecation payload"}}' >"$tmp/scripted/package.json"
  echo '{"scripts": {"payload": "doppler run -c prd -- payload"}}' >"$tmp/wrapped/package.json"
  echo '{"scripts": {"prepayload": "true"}}' >"$tmp/prepayload/package.json"
  echo '{"scripts": {"postpayload": "true"}}' >"$tmp/postpayload/package.json"
  cat >"$tmp/bin/doppler" <<'SH'
#!/usr/bin/env bash
printf '%s|%s\n' "$PWD" "$*" >>"$FAKE_LOG"
echo "fake-stderr db.example.invalid" >&2
case "$FAKE_MODE" in
  fail) printf '%s' "$FAKE_JSON"; exit 1 ;;
  hang) exec sleep 10 ;;
esac
printf '%s' "$FAKE_JSON"
SH
  chmod +x "$tmp/bin/doppler"

  lookup "$local_json" 'doppler run -- payload migrate' ask unused
  PAYLOAD_DOPPLER_LOOKUP=0 lookup "$local_json" 'doppler run -- payload migrate' ask unused
  PAYLOAD_DOPPLER_LOOKUP=true lookup "$local_json" 'doppler run -- payload migrate' ask unused
  lookup "$local_json" "DATABASE_URI=$near payload migrate && doppler run -- payload migrate" allow unused
  lookup "$local_json" "DATABASE_URI=$remote payload migrate && DATABASE_URI=$near payload migrate" allow unused

  local -x PAYLOAD_DOPPLER_LOOKUP=1
  for cmd in \
    'doppler run -- payload migrate' \
    'doppler run -- npx payload migrate:fresh' \
    'doppler run -- pnpm exec payload run seed.ts' \
    'doppler run -- pnpm exec payload jobs:run --limit 5' \
    'doppler run -- payload migrate 2>&1 | tail -n 20' \
    'doppler run -- payload migrate && doppler run -- payload run seed.ts' \
    $'doppler run -- payload migrate;\ndoppler run -- payload run seed.ts\n'; do
    lookup "$local_json" "$cmd" allow called
    lookup "$remote_json" "$cmd" deny called
  done
  lookup "$local_json" 'doppler run -- pnpm payload migrate' allow called "$tmp/scripted"
  lookup "$remote_json" 'doppler run -- pnpm payload migrate' deny called "$tmp/scripted"
  lookup "$local_json" 'doppler run -- pnpm payload migrate' ask unused "$tmp/wrapped"
  lookup "$local_json" 'doppler run -- pnpm payload migrate' ask unused
  lookup "$local_json" 'doppler run -- pnpm payload migrate' ask unused "$tmp/prepayload"
  lookup "$local_json" 'doppler run -- pnpm payload migrate' ask unused "$tmp/postpayload"
  lookup "$local_json" 'doppler run -- pnpm build' allow unused

  for cmd in \
    'doppler run -c prd -- payload migrate' \
    'doppler run --config=prd -- payload migrate' \
    'doppler run -p app -- payload migrate' \
    'doppler --scope /other run -- payload migrate' \
    'doppler run --preserve-env=DATABASE_URI -- payload migrate' \
    'doppler run --command "payload migrate"' \
    'DOPPLER_CONFIG=prd doppler run -- payload migrate' \
    'export DOPPLER_CONFIG=prd; doppler run -- payload migrate' \
    'cd ../other && doppler run -- payload migrate' \
    '(cd ../other; doppler run -- payload migrate)' \
    'doppler setup -c prd --no-interactive; doppler run -- payload migrate' \
    'DATABASE_URI=postgres://localhost/app doppler run -- payload migrate' \
    'doppler run -- env DATABASE_URI=postgres://db.example.invalid/app payload migrate' \
    'doppler run -- doppler run -c prd -- payload migrate' \
    'doppler run -- pnpm migrate' \
    'doppler run -- pnpm --filter cms payload migrate' \
    'doppler run -- pnpm --filter cms exec payload migrate' \
    'doppler run -- pnpm -F cms exec payload migrate' \
    'doppler run -- payload migrate $(date)' \
    'doppler run -- payload migrate & payload migrate' \
    'doppler run -- payload migrate || payload migrate' \
    $'doppler run -- payload migrate \\\n  --help' \
    'doppler run -- payload migrate && doppler run -c prd -- payload migrate' \
    'doppler run -c prd -- payload migrate && doppler run -- payload migrate' \
    "doppler run -- payload migrate && DATABASE_URI=$near payload migrate" \
    "DATABASE_URI=$near payload migrate && doppler run -- payload migrate" \
    "DATABASE_URI=$near payload migrate && payload migrate" \
    "DATABASE_URI=\$OTHER payload migrate && DATABASE_URI=$near payload migrate" \
    "export DATABASE_URI=$remote; payload migrate; export DATABASE_URI=$near; payload migrate" \
    "DATABASE_URI='$remote?a=1&b=2' payload migrate && DATABASE_URI='$near?a=1&b=2' payload migrate" \
    'dotenv -- payload migrate' \
    'infisical run -- payload migrate' \
    'op run -- payload migrate'; do
    lookup "$local_json" "$cmd" ask unused
  done

  for cmd in \
    "DATABASE_URI=$remote payload migrate" \
    "DATABASE_URI=$remote payload migrate && doppler run -- payload migrate" \
    "doppler run -- payload migrate && DATABASE_URI=$remote payload migrate" \
    "DATABASE_URI=$remote payload migrate && DATABASE_URI=$near payload migrate" \
    "DATABASE_URI=$near payload migrate && DATABASE_URI=$remote payload migrate" \
    "export DATABASE_URI=$remote; payload migrate && doppler run -- payload migrate"; do
    lookup "$local_json" "$cmd" deny unused
  done
  for cmd in \
    "DATABASE_URI=$near payload migrate" \
    "export DATABASE_URI=$near; payload migrate && payload run seed.ts" \
    "DATABASE_URI=$near payload migrate && DATABASE_URL=$near payload migrate"; do
    lookup "$local_json" "$cmd" allow unused
  done

  cmd='doppler run -- payload migrate'
  lookup '{}' "$cmd" ask called
  lookup '[]' "$cmd" ask called
  lookup '' "$cmd" ask called
  lookup 'not json' "$cmd" ask called
  lookup '{"DATABASE_URI": {"computed": ""}}' "$cmd" ask called
  lookup '{"DATABASE_URI": {"computed": null}}' "$cmd" ask called
  lookup '{"DATABASE_URI": {"computed": " \n"}}' "$cmd" ask called
  lookup '{"DATABASE_URI": {"computed": "file:./dev.db"}, "POSTGRES_URL": {"computed": "postgres://db.example.invalid/app"}}' "$cmd" ask called
  DATABASE_URI=postgres://db.example.invalid/app lookup "$local_json" "$cmd" allow called
  DATABASE_URL=postgres://db.example.invalid/app lookup "$local_json" "$cmd" ask called
  DATABASE_URI=postgres://localhost/app lookup '' "$cmd" ask called
  DATABASE_URI=$near lookup '{}' "$cmd" ask called
  DATABASE_URI=$near lookup "$url_json" "$cmd" allow called
  DATABASE_URI=$remote lookup "$url_json" "$cmd" ask called
  PAYLOAD_LOCAL_HOSTS=db lookup "$local_json" "$cmd" deny called
  lookup "$local_json" "$cmd" ask unused "$tmp/missing"
  lookup "$local_json" "$cmd" ask unused relative
  FAKE_MODE=fail lookup "$local_json" "$cmd" ask called
  start=$SECONDS
  FAKE_MODE=hang lookup "$local_json" "$cmd" ask called
  [ $((SECONDS - start)) -lt 5 ] || { echo "FAIL lookup took longer than the hook timeout"; fail=1; }

  dotenv_cases

  mv "$tmp/bin/doppler" "$tmp/doppler.off"
  for cmd in bash jq timeout grep tr cat tail sed; do ln -s "$(command -v "$cmd")" "$tmp/tools/$cmd"; done
  PATH="$tmp/tools" lookup "$local_json" 'doppler run -- payload migrate' ask unused
  rm "$tmp/tools/timeout"
  mv "$tmp/doppler.off" "$tmp/bin/doppler"
  PATH="$tmp/tools" lookup "$local_json" 'doppler run -- payload migrate' ask unused
  return "$fail"
}

# dotenv <dir> <file> <line> <allow|ask>, with an address that Doppler holds under DATABASE_URL only
dotenv() {
  mkdir -p "$tmp/$1/app"
  printf '%s\n' "$3" >"$tmp/$1/$2"
  lookup "$url_json" 'doppler run -- payload migrate' "$4" called "$tmp/$1/app"
}

dotenv_cases() {
  local file cmd='doppler run -- payload migrate' line=DATABASE_URI=postgres://u:fakepass@db.example.invalid/app
  for file in .env .env.local .env.development .env.development.local .env.production .env.production.local .env.test .env.test.local; do
    dotenv "own$file" "app/$file" "$line" ask
  done
  dotenv parent .env "$line" ask
  lookup "$local_json" "$cmd" allow called "$tmp/parent/app"
  lookup "$remote_json" "$cmd" deny called "$tmp/parent/app"
  DATABASE_URI=postgres://localhost/app lookup "$url_json" "$cmd" allow called "$tmp/parent/app"
  dotenv exported app/.env "export $line" ask
  dotenv colon app/.env 'POSTGRES_URL: postgres://localhost/app' ask
  dotenv marked app/.env $'\xef\xbb\xbf'"$line" ask
  dotenv example app/.env.example "$line" allow
  dotenv comment app/.env "# $line" allow
  dotenv other app/.env "TEST_$line" allow
  dotenv supplied app/.env 'DATABASE_URL=postgres://db.example.invalid/app' allow

  ln -s "$tmp/parent/app" "$tmp/link"
  lookup "$url_json" "$cmd" ask called "$tmp/link"
  mkdir "$tmp/pipe"
  mkfifo "$tmp/pipe/.env"
  lookup "$url_json" "$cmd" ask called "$tmp/pipe"
  if [ "$(id -u)" != 0 ]; then
    chmod 000 "$tmp/comment/app/.env"
    lookup "$url_json" "$cmd" ask called "$tmp/comment/app"
    chmod 600 "$tmp/comment/app/.env"
  fi
}

lookup_cases default bash &
passes=$!
# macOS runs the hook with bash 3.2.
if [ -x /bin/bash ]; then
  lookup_cases system /bin/bash &
  passes+=" $!"
fi
for pass in $passes; do wait "$pass" || fail=1; done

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
