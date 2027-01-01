#!/usr/bin/env bash
# PreToolUse(Bash, MCP writes): Payload MCP and CLI writes reach only a local CMS or database. Guards accidents, not intent.
# PAYLOAD_LOCAL_HOSTS: comma or space separated hosts treated as local (default "localhost 127.0.0.1 ::1").
# PAYLOAD_MCP_PREFIX: only MCP tool names starting with this are checked, e.g. "mcp__cms__" (default "mcp__").
# PAYLOAD_MCP_LOCAL=1: skips the MCP check only. For a launcher with local --mcp-config servers, or a machine that manages production content.
# PAYLOAD_DOPPLER_LOOKUP=1: looks up the database address behind a plain `doppler run -- payload <write>` in Doppler, so a
# local one needs no prompt. A detected write in another wrapped form, or a failed lookup, keeps the prompt. Needs `timeout`
# or `gtimeout`. Off by default.
# ponytail: the lookup sees the environment of Claude Code, no alias, direnv, shell profile or session env file that changes Doppler.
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

deny_remote() {
  decide deny "This Payload command targets a database that is not local. Allowed hosts: $hosts (PAYLOAD_LOCAL_HOSTS)."
}

# Exits when every write in the command is confirmed local or not local. Returns when anything is uncertain.
check_doppler() {
  local cmd=$1 subcommand=$2 cwd limit json parts part name value missing='' dir file
  local ws='[[:blank:]]+' word='[A-Za-z0-9_./:@%+,-]+' plain local_seen='' remote_seen='' script=''
  cwd=$(printf '%s' "$input" | jq -r '.cwd // ""' 2>/dev/null) || return
  [[ "$cwd" == /* ]] || return

  # The whole command must match, unquoted: no Doppler flag, assignment, `cd` or expansion can then change the address.
  plain="^[[:blank:]]*doppler${ws}run${ws}--${ws}((npx|bunx|pnpm${ws}exec)${ws}|(pnpm|yarn|bun)(${ws}run)?${ws})?"
  plain+="payload${ws}${subcommand}(${ws}${word})*(${ws}2>&1)?([[:blank:]]*[|][[:blank:]]*(tail|head)(${ws}-(n[[:blank:]]*)?[0-9]+)?)?[[:blank:]]*\$"
  parts=${cmd//&&/$'\n'}
  parts=${parts//;/$'\n'}
  while IFS= read -r part; do
    [[ "$part" =~ ^[[:blank:]]*$ ]] && continue
    [[ "$part" =~ $plain ]] || return
    [ -z "${BASH_REMATCH[3]}" ] || script=1
  done < <(printf '%s\n' "$parts")

  # `pnpm payload` runs a package script of that name first, and a script can set its own address.
  if [ -n "$script" ]; then
    jq -e '(.scripts // {}) | (has("prepayload") or has("postpayload") | not)
      and ((.payload // "payload") | test("^(cross-env )?(NODE_OPTIONS=--no-deprecation )?payload$"))' \
      "$cwd/package.json" >/dev/null 2>&1 || return
  fi

  # The address stays out of arguments, here-strings (a temp file in older bash) and every message.
  limit=$(command -v timeout || command -v gtimeout) || return
  json=$(cd "$cwd" 2>/dev/null && "$limit" -s KILL 3 doppler secrets get DATABASE_URI DATABASE_URL POSTGRES_URL \
    --json --no-exit-on-missing-secret --no-check-version </dev/null 2>/dev/null) || return
  # Without an address in Doppler itself, nothing shows which one the app reads.
  printf '%s' "$json" | jq -e 'has("DATABASE_URI") or has("DATABASE_URL") or has("POSTGRES_URL")' >/dev/null 2>&1 || return

  for name in DATABASE_URI DATABASE_URL POSTGRES_URL; do
    # `doppler run` passes on a variable that Doppler does not hold.
    value=$(printf '%s' "$json" | jq -r --arg n "$name" 'if has($n)
      then .[$n].computed | if test("\\S") then . else error("empty") end
      else env[$n] // "" end' 2>/dev/null) || return
    if [ -z "$value" ]; then
      missing+="${missing:+|}$name"
    elif is_local_url "$value"; then
      local_seen=1
    else
      remote_seen=1
    fi
  done

  # Payload fills a missing name from the nearest directory with a dotenv file. Reading a named pipe would hang.
  if [ -n "$missing" ]; then
    dir=$(cd "$cwd" && pwd -P) || return
    while :; do
      for file in "${dir%/}"/.env{,.development,.production,.test}{,.local}; do
        [ -e "$file" ] || continue
        [ -f "$file" ] || return
        LC_ALL=C grep -Eaq "^[^A-Za-z0-9_#]*(export[[:space:]]+)?($missing)[[:space:]]*[=:]" "$file" 2>/dev/null
        [ $? = 1 ] || return
      done
      [ -n "${dir%/}" ] || break
      dir=${dir%/*}
    done
  fi

  # Which of the names the app reads is unknown, so they must agree.
  case "$local_seen:$remote_seen" in
    1:) exit 0 ;;
    :1) deny_remote ;;
  esac
}

check_cli() {
  local cmd flat subcommand flags prefix script wrapped segments segment target var
  local address='(DATABASE_URI|DATABASE_URL|POSTGRES_URL)=[^[:space:];&|]+' wrapper='(^|[[:space:]])(doppler|dotenv|infisical|op)[[:space:]]'
  local inline='' bare='' doubt=''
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
  segments=$(printf '%s\n' "$flat" | tr ';&|()' '\n\n\n\n\n' |
    grep -E \
      -e "$wrapped" \
      -e "${prefix}([^[:space:]]*/)?payload[[:space:]]+(($flags)[[:space:]]+)*${subcommand}([[:space:]]|\$)" \
      -e "^[[:space:]]*([A-Za-z_][A-Za-z0-9_]*=[^[:space:]]*[[:space:]]+)*(pnpm|yarn|bun|npm[[:space:]]+run)[[:space:]]+((run|$flags)[[:space:]]+)*${script}([[:space:]]|\$)")
  [ -n "$segments" ] || exit 0

  if [ "${PAYLOAD_DOPPLER_LOOKUP:-}" = 1 ]; then
    while IFS= read -r segment; do
      if printf '%s' "$segment" | grep -Eq "$wrapper"; then
        doubt=1
        continue
      fi
      target=$(printf '%s' "$segment" | grep -Eo "$address" | tail -n1)
      target=${target#*=}
      case "$target" in
        '') bare=1 ;;
        *\$*) ;;
        *)
          inline=1
          is_local_url "$target" || deny_remote
          ;;
      esac
    done < <(printf '%s\n' "$segments")
    [ -z "$inline" ] || [ -z "$bare" ] || doubt=1
    # An exported address, or one cut at a quoted `&`, belongs to no segment.
    while IFS= read -r target; do
      target=${target#*=}
      [[ "$target" != *\$* ]] && is_local_url "$target" || doubt=1
    done < <(printf '%s' "$flat" | grep -Eo "$address")
  fi
  segment=${segments%%$'\n'*}

  # A secrets wrapper overrides whatever this process can see.
  if printf '%s' "$segment" | grep -Eq "$wrapper"; then
    [ "${PAYLOAD_DOPPLER_LOOKUP:-}" = 1 ] && check_doppler "$cmd" "$subcommand"
    decide ask "This Payload command writes to a database whose address comes from a secrets wrapper. Confirm it is local."
  fi

  target=$(printf '%s' "$cmd" | grep -Eo "$address" | tail -n1)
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
  is_local_url "$target" || deny_remote
  [ -z "$doubt" ] || decide ask "Not every database address this Payload command uses is confirmed local. Confirm they are."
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
