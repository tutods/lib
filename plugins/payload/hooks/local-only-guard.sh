#!/usr/bin/env bash
# PreToolUse(Bash, MCP writes): Payload MCP and CLI writes reach only a local CMS or database. Guards accidents, not intent.
# PAYLOAD_LOCAL_HOSTS: comma or space separated hosts treated as local (default "localhost 127.0.0.1 ::1").
# PAYLOAD_MCP_PREFIX: only MCP tool names starting with this are checked, e.g. "mcp__cms__" (default "mcp__").
# PAYLOAD_MCP_LOCAL=1: skips the MCP check only. For a launcher with local --mcp-config servers, or a machine that manages production content.
# ponytail: sees no remote CMS behind a path other than /api/mcp, no curl, no wrapper scripts or containers.
# No `set -e`: an unreadable tool call exits 0 (allow); an unreadable MCP config denies the write.
set -uo pipefail
set -f

input=$(cat)
tool=$(printf '%s' "$input" | jq -r '.tool_name // ""' 2>/dev/null) || exit 0

decide() {
  jq -cn --arg d "$1" --arg r "$2" \
    '{hookSpecificOutput: {hookEventName: "PreToolUse", permissionDecision: $d, permissionDecisionReason: $r}}'
  exit 0
}

hosts=${PAYLOAD_LOCAL_HOSTS:-localhost 127.0.0.1 ::1}
hosts=${hosts//,/ }

is_local_url() {
  local url=$1 authority host allowed
  case "$url" in file:*) return 0 ;; esac
  # A backslash or a host= or hostaddr= parameter makes the real target differ from the authority. So does an address that
  # does not start with its scheme, such as `${CMS_URL:-http://localhost}/api/mcp`: the variable's value wins at runtime.
  [[ "$url" =~ ^[A-Za-z][A-Za-z0-9+.-]*:// ]] || return 1
  case "$url" in *\\* | *[?\&]host=* | *[?\&]hostaddr=*) return 1 ;; esac
  authority=${url#*://}
  authority=${authority%%[/?#]*}
  host=${authority##*@}
  case "$host" in
    \[*) host=${host#\[} host=${host%%\]*} ;;
    *) host=${host%:*} ;;
  esac
  for allowed in $hosts; do
    [ "$host" = "$allowed" ] && return 0
  done
  return 1
}

check_cli() {
  local cmd flat subcommand flags prefix script wrapped segment target var
  cmd=$(printf '%s' "$input" | jq -r '.tool_input.command // ""' 2>/dev/null) || exit 0
  # A continued line is one command, and the body of `sh -c "..."` is read like any other.
  flat=${cmd//$'\\\n'/ }
  flat=${flat//[\"\']/}

  subcommand='(migrate(:(down|fresh|refresh|reset))?|jobs:run|jobs:handle-schedules|run)'
  flags='(--filter|-F|-C|--dir|--config|-c|-p|--project)[[:space:]]+[^[:space:]]+|-[^[:space:]]+'
  prefix="^[[:space:]]*((([A-Za-z_][A-Za-z0-9_]*=[^[:space:]]*|npx|pnpm|yarn|bun|bunx|npm|doppler|dotenv|cross-env|exec|dlx|run|env|time|nohup|nice|sudo|command|xargs|sh|bash|zsh|$flags)[[:space:]]+))*"
  script='migrate(:(down|fresh|refresh|reset))?'
  # A secrets wrapper takes any flags, so look for the write anywhere after it.
  wrapped="^[[:space:]]*([A-Za-z_][A-Za-z0-9_]*=[^[:space:]]*[[:space:]]+)*(doppler|dotenv|infisical|op)[[:space:]](.*[[:space:]\"'/])?(payload[[:space:]]+(($flags)[[:space:]]+)*${subcommand}|(pnpm|yarn|bun|npm[[:space:]]+run)[[:space:]]+((run|$flags)[[:space:]]+)*${script})([[:space:]\"']|\$)"
  segment=$(printf '%s\n' "$flat" | tr ';&|()' '\n\n\n\n\n' |
    grep -E -m1 \
      -e "$wrapped" \
      -e "${prefix}([^[:space:]]*/)?payload[[:space:]]+(($flags)[[:space:]]+)*${subcommand}([[:space:]]|\$)" \
      -e "^[[:space:]]*([A-Za-z_][A-Za-z0-9_]*=[^[:space:]]*[[:space:]]+)*(pnpm|yarn|bun|npm[[:space:]]+run)[[:space:]]+((run|$flags)[[:space:]]+)*${script}([[:space:]]|\$)")
  [ -n "$segment" ] || exit 0

  # A secrets wrapper overrides whatever this process can see.
  if printf '%s' "$segment" | grep -Eq '(^|[[:space:]])(doppler|dotenv|infisical|op)[[:space:]]'; then
    decide ask "This Payload command writes to a database whose address comes from a secrets wrapper. Confirm it is local."
  fi

  target=$(printf '%s' "$cmd" | grep -Eo '(DATABASE_URI|DATABASE_URL|POSTGRES_URL)=[^[:space:];&|]+' | tail -n1)
  target=${target#*=}
  target=${target//[\"\']/}
  if [ -z "$target" ]; then
    for var in DATABASE_URI DATABASE_URL POSTGRES_URL; do
      target=${!var:-}
      [ -n "$target" ] && break
    done
  fi

  case "$target" in
    '' | *\$*) decide ask "This Payload command writes to a database and its address is not visible. Confirm it is local." ;;
  esac
  is_local_url "$target" || decide deny "This Payload command targets a database that is not local. Allowed hosts: $hosts (PAYLOAD_LOCAL_HOSTS)."
  exit 0
}

check_mcp() {
  local rest server name project root home_config urls url path
  case "$tool" in "${PAYLOAD_MCP_PREFIX:-mcp__}"*) ;; *) exit 0 ;; esac
  # A server name may hold `__`, a Payload tool name never does.
  rest=${tool#mcp__}
  server=${rest%__*}
  name=${rest##*__}
  [[ "$name" =~ ^(create|update|delete|upload)[A-Z] ]] || exit 0
  [ "${PAYLOAD_MCP_LOCAL:-}" = 1 ] && exit 0

  project=${CLAUDE_PROJECT_DIR:-$(printf '%s' "$input" | jq -r '.cwd // "."')}
  root=$project
  # A worktree: Claude Code keys the local scope by the main checkout.
  if [ -f "$project/.git" ]; then
    root=$(<"$project/.git")
    root=${root#gitdir: }
    root=${root%%/.git/*}
  fi
  home_config="${CLAUDE_CONFIG_DIR:-$HOME}/.claude.json"

  urls=$(
    for file in "$home_config" "$project/.mcp.json"; do
      [ -f "$file" ] || continue
      jq -r --arg s "$server" --arg p "$project" --arg r "$root" '
        def under($path): . == $path or startswith(($path | rtrimstr("/")) + "/");
        [ .mcpServers,
          ((.projects // {}) | to_entries[]
            | .key as $k
            | select(($p | under($k)) or ($r | under($k)))
            | .value.mcpServers) ]
        | .[] | objects | to_entries[]
        | select((.key | gsub("[^a-zA-Z0-9_-]"; "_")) == $s)
        | "defined", (.value.url | strings), (.value.args[]? | strings | select(test("://|\\$\\{")))
      ' "$file" 2>/dev/null || exit 1
    done
  ) || decide deny "An MCP config file cannot be read, so the target of $tool is unknown."

  if [ -z "$urls" ]; then
    # No config file defines these, and other vendors' create tools live behind them.
    case "$server" in claude_ai_* | plugin_*) exit 0 ;; esac
    decide ask "MCP server '$server' is not defined in the user, local or project scope, so its URL is unknown. Confirm it is not a remote CMS, or set PAYLOAD_MCP_LOCAL=1 or PAYLOAD_MCP_PREFIX."
  fi

  while IFS= read -r url; do
    [ "$url" = defined ] && continue
    path=$(printf '%s' "${url%%[?#]*}" | tr '[:upper:]' '[:lower:]' | tr -s '/')
    case "$path" in */api/mcp*) ;; *) continue ;; esac
    # Userinfo makes URL parsers disagree on the host.
    if [[ "$url" =~ ^[^:]+://[^/?#]*@ ]] || ! is_local_url "$url"; then
      decide deny "MCP server '$server' points at a Payload CMS that is not local. Allowed hosts: $hosts (PAYLOAD_LOCAL_HOSTS)."
    fi
  done <<<"$urls"
  exit 0
}

case "$tool" in
  Bash) check_cli ;;
  mcp__*) check_mcp ;;
esac
exit 0
