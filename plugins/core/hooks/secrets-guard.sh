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
  LC_ALL=C grep -iE "$env_name" | LC_ALL=C grep -ivE '(^|/)\.env\.(example|sample|template)/*$'
}

# Also matches what sits inside a `.env` or `.env.*` directory, templates included. Only for git's own file lists, so that `source .env/bin/activate` stays allowed.
listed_env_files() {
  local list
  list=$(LC_ALL=C tr '\0' '\n')
  printf '%s\n' "$list" | LC_ALL=C grep -iE '(^|/)\.env(\.[^/]*)?/[^/]'
  printf '%s\n' "$list" | env_files
}

# What `git add` or `git commit -a` in this same command could put in the index, which the hook runs too early to see.
would_commit() {
  local -x LC_ALL=C
  local flat ignored=--exclude-standard
  # \f stands in for a newline: sed can join continuations, and `git add` flags still stop at a line end.
  flat=$(printf '%s' "$cmd" | tr '\n' '\f' | sed -E -e $'s/\\\\\f//g' -e "s/[\"']//g" -e 's/[<>][&|]|&>/ /g')
  if printf '%s' "$flat" | grep -Eq 'git[[:space:]]+add[[:space:]]'; then
    printf '%s' "$flat" | grep -Eq $'git[[:space:]]+add[[:space:]]([^;&|\f]*[[:space:]])?(-[a-zA-Z]*f|--f)' && ignored=
    git ls-files -z --others --full-name $ignored -- ':(top,glob,icase)**/.env*' ':(top,glob,icase)**/.env*/**' 2>/dev/null
  else
    printf '%s' "$flat" | grep -Eq 'git[[:space:]]+commit[[:space:]](.*[[:space:]])?(-[einopqsvz]*a|--all([^[:alnum:]-]|$))' || return
  fi
  git -c diff.relative=false diff --name-only -z --diff-filter=d 2>/dev/null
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

word_re="(\"[^\"]*\"|'[^']*'|[^;&|)[:space:]]+)"

# `git -C dir` and `cd dir` move a commit elsewhere, so every directory the command names gets checked.
dirs=(.)
while IFS= read -r dir; do
  dir=${dir%[\"\']}
  dir=${dir#[\"\']}
  dirs+=("${dir/#\~/$HOME}")
done < <(printf '%s\n' "$cmd" | grep -oE "(git[[:space:]]+(-c[[:space:]]+$word_re[[:space:]]+)*-C|(^|[;&|(])[[:space:]]*cd)[[:space:]]+$word_re" | sed -E "s/.*(-C|cd)[[:space:]]+//")
cmd=$(printf '%s\n' "$cmd" | sed -E "s/git([[:space:]]+-[Cc][[:space:]]+$word_re)+[[:space:]]+/git /g")

if printf '%s' "$cmd" | grep -Eq '(^|[;&|(])[[:space:]]*git[[:space:]]+add[[:space:]]'; then
  # Unquoted $cmd splits and globs on purpose; an IFS= before read would stop the split on bash 3.2.
  if read -r word < <(printf '%s\n' $cmd | LC_ALL=C tr -d "\"'" | LC_ALL=C grep -v '^-[^/]*=' | env_files); then
    deny "Do not stage $word: .env files hold secrets and stay out of git."
  fi
fi

if printf '%s' "$cmd" | grep -Eq '(^|[;&|(])[[:space:]]*git[[:space:]]+commit([[:space:]]|$)'; then
  # A tracked env file named after `git commit` is recorded without being staged.
  named=()
  while IFS= read -r word; do
    named+=("$word")
  done < <(printf '%s\n' $cmd | LC_ALL=C tr -d "\"'" | env_files)
  for dir in "${dirs[@]}"; do
    pushd "$dir" >/dev/null 2>&1 || continue
    if IFS= read -r file < <(git -c diff.relative=false diff --cached --name-only -z --diff-filter=d 2>/dev/null | listed_env_files); then
      deny "$file is staged: .env files, and anything inside a .env or .env.* directory, hold secrets and stay out of git."
    fi
    if IFS= read -r file < <(would_commit | listed_env_files); then
      deny "$file could be committed: .env files, and anything inside a .env or .env.* directory, hold secrets and stay out of git. Stage the other files by name, then run git commit on its own without -a, or add an untracked .env to .gitignore. If it already was a lone git commit, its message mentions -a, --all or git add: put the message in a file and use git commit -F <file>."
    fi
    if [ "${#named[@]}" -gt 0 ] && IFS= read -r file < <(git -c diff.relative=false diff --name-only -z --diff-filter=d HEAD -- "${named[@]}" 2>/dev/null | listed_env_files); then
      deny "$file is tracked and changed, and this commit names it: .env files hold secrets and stay out of git."
    fi
    popd >/dev/null
  done
fi

exit 0
