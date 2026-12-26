#!/usr/bin/env bash
# PreToolUse(Bash): block environment dumps and committing .env files. Reading or creating .env stays allowed: some repos use it on purpose.
# No `set -e`: every failure path must exit 0 (allow). No `pipefail`: `grep -q` exits early, and the SIGPIPE would skip a deny.
set -u

cmd=$(jq -r '.tool_input.command // ""' 2>/dev/null) || exit 0
[ -n "$cmd" ] || exit 0

deny() {
  jq -cn --arg r "$1" \
    '{hookSpecificOutput: {hookEventName: "PreToolUse", permissionDecision: "deny", permissionDecisionReason: $r}}'
  exit 0
}

env_name='(^|/)\.env(\.[^/]*)?/*$'

env_files() {
  LC_ALL=C grep -E "${1:-$env_name}" | LC_ALL=C grep -Ev '(^|/)\.env\.(example|sample|template)/*$'
}

# Also matches what sits inside a `.env` directory. Only for git's own file lists, so that `source .env/bin/activate` stays allowed.
listed_env_files() {
  LC_ALL=C tr '\0' '\n' | env_files "$env_name|(^|/)\.env/"
}

# What `git add` or `git commit -a` in this same command could put in the index, which the hook runs too early to see.
would_commit() {
  local -x LC_ALL=C
  local raw bare both ignored=--exclude-standard redirect='s/[<>][&|]|&>/ /g'
  # \f stands in for a newline so that sed sees a quoted string that spans lines.
  raw=$(printf '%s' "$cmd" | tr '\n' '\f' | sed -E -e $'s/\\\\\f//g' -e "s/[\"']//g" -e "$redirect" | tr '\f' '\n')
  bare=$(printf '%s' "$cmd" | tr '\n' '\f' | sed -E -e "s/(\\\\.)|\"([[:alnum:]-]*)\"|'([[:alnum:]-]*)'/\1\2\3/g" \
    -e $'s/(^|[[:space:];&|()])#[^\f]*'"|\\\\.|\"([^\"\\\\]|\\\\.)*\"|'[^']*'/\\1/g" -e "$redirect" | tr '\f' '\n')
  # A quote left over means the pairing is wrong and may have hidden a command.
  [[ $bare != *[\"\']* ]] || bare+=$'\ngit commit -a'
  # `git add` is also read from `raw`: stray quotes in comments or heredocs can pair up and hide it from `bare`.
  both=$raw$'\n'$bare
  if printf '%s' "$both" | grep -Eq 'git[[:space:]]+add[[:space:]]'; then
    printf '%s' "$both" | grep -Eq 'git[[:space:]]+add[[:space:]]([^;&|]*[[:space:]])?(-[a-zA-Z]*f|--f)' && ignored=
    git ls-files -z --others $ignored -- ':(top,glob)**/.env*' ':(top,glob)**/.env*/**' 2>/dev/null
  else
    printf '%s' "$bare" | grep -Eq 'git[[:space:]]+commit[[:space:]]([^;&|]*[[:space:]])?(-[einopqsvz]*a|--all([^[:alnum:]-]|$))' || return
  fi
  git diff --name-only -z --diff-filter=d 2>/dev/null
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
  if read -r word < <(printf '%s\n' $cmd | LC_ALL=C tr -d "\"'" | LC_ALL=C grep -v '^-[^/]*=' | env_files); then
    deny "Do not stage $word: .env files hold secrets and stay out of git."
  fi
fi

if printf '%s' "$cmd" | grep -Eq '(^|[;&|(])[[:space:]]*git[[:space:]]+commit([[:space:]]|$)'; then
  if IFS= read -r file < <(git diff --cached --name-only -z --diff-filter=d 2>/dev/null | listed_env_files); then
    deny "$file is staged: .env files hold secrets and stay out of git."
  fi
  if IFS= read -r file < <(would_commit | listed_env_files); then
    deny "$file could be committed: .env files hold secrets and stay out of git. Stage the other files by name, then run git commit on its own without -a, or add an untracked .env to .gitignore. An unpaired quote makes this guard assume commit -a, and it also reads git add inside a commit message."
  fi
fi

exit 0
