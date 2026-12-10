#!/usr/bin/env bash
# PreToolUse(Bash): block environment dumps and committing .env files. Reading or creating .env stays allowed: some repos use it on purpose.
# No `set -e`: every failure path must exit 0 (allow).
set -uo pipefail

cmd=$(jq -r '.tool_input.command // ""' 2>/dev/null) || exit 0
[ -n "$cmd" ] || exit 0

deny() {
  jq -cn --arg r "$1" \
    '{hookSpecificOutput: {hookEventName: "PreToolUse", permissionDecision: "deny", permissionDecisionReason: $r}}'
  exit 0
}

is_env_file() {
  case "$(basename "$1")" in
    .env.example | .env.sample | .env.template) return 1 ;;
    .env | .env.*) return 0 ;;
  esac
  return 1
}

if printf '%s' "$cmd" | grep -Eq '(^|[;&|(])[[:space:]]*(env|printenv|set|export[[:space:]]+-p|declare[[:space:]]+-[xp])[[:space:]]*($|[;&|)])'; then
  deny "Dumping the environment prints every secret. Read one variable by name instead."
fi

if printf '%s' "$cmd" | grep -Eq '(^|[;&|(])[[:space:]]*doppler[[:space:]]+run[[:space:]][^;&|]*--[[:space:]]+(printenv([[:space:]]|$|[;&|)])|env[[:space:]]*($|[;&|)]))'; then
  deny "This prints Doppler secret values. Run the command that needs them, not an environment dump."
fi

# `set`, `upload` and `delete` print the secrets table too, unless `--silent`.
while IFS= read -r segment; do
  printf '%s' "$segment" | grep -Eq '^[[:space:]]*doppler[[:space:]]+secrets([[:space:]]|$)' || continue
  printf '%s' "$segment" | grep -Eq '[[:space:]]--only-names([[:space:]]|$)' && continue
  printf '%s' "$segment" | grep -Eq '[[:space:]](set|upload|delete)([[:space:]]|$)' &&
    printf '%s' "$segment" | grep -Eq '[[:space:]]--silent([[:space:]]|$)' && continue
  deny "This prints secret values. Use 'doppler secrets --only-names' to check that a key exists, or add --silent to set, upload and delete."
done < <(printf '%s\n' "$cmd" | tr ';&|()' '\n')

if printf '%s' "$cmd" | grep -Eq '(^|[;&|(])[[:space:]]*git[[:space:]]+add[[:space:]]'; then
  for tok in $cmd; do
    tok=${tok//[\"\']/}
    is_env_file "$tok" && deny "Do not stage $tok: .env files hold secrets and stay out of git."
  done
fi

if printf '%s' "$cmd" | grep -Eq '(^|[;&|(])[[:space:]]*git[[:space:]]+commit([[:space:]]|$)'; then
  while IFS= read -r file; do
    is_env_file "$file" && deny "$file is staged: .env files hold secrets and stay out of git."
  done < <(git diff --cached --name-only 2>/dev/null)
fi

exit 0
