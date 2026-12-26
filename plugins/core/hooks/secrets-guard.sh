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

env_files() {
  LC_ALL=C grep -E '(^|/)\.env(\.[^/]*)?/*$' | LC_ALL=C grep -Ev '(^|/)\.env\.(example|sample|template)/*$'
}

if printf '%s' "$cmd" | grep -Eq '(^|[;&|(])[[:space:]]*(env|printenv|set|export[[:space:]]+-p|declare[[:space:]]+-[xp])[[:space:]]*($|[;&|)])'; then
  deny "Dumping the environment prints every secret. Read one variable by name instead."
fi

if printf '%s' "$cmd" | grep -Eq '(^|[;&|(])[[:space:]]*doppler[[:space:]]+run[[:space:]][^;&|]*--[[:space:]]+(printenv([[:space:]]|$|[;&|)])|env[[:space:]]*($|[;&|)]))'; then
  deny "This prints Doppler secret values. Run the command that needs them, not an environment dump."
fi

# `set`, `upload` and `delete` print the secrets table too, unless `--silent`.
while IFS= read -r segment; do
  printf '%s' "$segment" | grep -Eq '[[:space:]]--only-names([[:space:]]|$)' && continue
  printf '%s' "$segment" | grep -Eq '[[:space:]](set|upload|delete)([[:space:]]|$)' &&
    printf '%s' "$segment" | grep -Eq '[[:space:]]--silent([[:space:]]|$)' && continue
  deny "This prints secret values. Use 'doppler secrets --only-names' to check that a key exists, or add --silent to set, upload and delete."
done < <(printf '%s\n' "$cmd" | tr ';&|()' '\n' | grep -E '^[[:space:]]*doppler[[:space:]]+secrets([[:space:]]|$)')

if printf '%s' "$cmd" | grep -Eq '(^|[;&|(])[[:space:]]*git[[:space:]]+add[[:space:]]'; then
  # Unquoted $cmd splits and globs on purpose; an IFS= before read would stop the split on bash 3.2.
  if read -r word < <(printf '%s\n' $cmd | LC_ALL=C tr -d "\"'" | LC_ALL=C grep -v '^-' | env_files); then
    deny "Do not stage $word: .env files hold secrets and stay out of git."
  fi
fi

if printf '%s' "$cmd" | grep -Eq '(^|[;&|(])[[:space:]]*git[[:space:]]+commit([[:space:]]|$)'; then
  if IFS= read -r file < <(git diff --cached --name-only 2>/dev/null | env_files); then
    deny "$file is staged: .env files hold secrets and stay out of git."
  fi
fi

exit 0
