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
  tr '\0' '\n' | env_files "$env_name|(^|/)\.env/"
}

changed() {
  git diff --name-only -z --diff-filter=d -- "$@" 2>/dev/null
}

# What `git add` or `git commit -a` in this same command will put in the index, which the hook runs too early to see.
would_commit() {
  # bash 3.2 carries the caller's `IFS= read` in here, which would stop the word split below.
  local segment list word words seen update force literal target specs IFS=$' \t\n'
  local tracked=() untracked=() forced=()
  if printf '%s' "$cmd" | grep -Eq 'git[[:space:]]+commit[^;&|]*[[:space:]](-[a-zA-Z]*a|--all([[:space:]]|$))'; then
    tracked+=(:/)
  fi
  set -f
  while read -r segment; do
    # xargs honours quotes, so `"my dir"` stays one path. A quote cut open by the segment split makes it fail.
    if [[ $segment != *[\"\'\\]* ]]; then
      words=($segment)
    elif list=$(printf '%s' "$segment" | xargs printf '%s\n' 2>/dev/null); then
      IFS=$'\n'
      words=($list)
      IFS=$' \t\n'
    else
      words=($(printf '%s' "$segment" | LC_ALL=C tr -d "\"'"))
    fi
    seen='' update='' force='' literal='' target='' specs=()
    for word in "${words[@]}"; do
      if [ -z "$seen" ]; then
        [ "$word" = add ] && seen=1
      elif [ -n "$target" ]; then
        target=''
      elif [[ $word == *[\<\>]* ]]; then
        # A redirection is not a path, and a bare `>` takes the next word as its file.
        [[ $word == *[\<\>] ]] && target=1
      elif [ -n "$literal" ]; then
        specs+=("$word")
      else
        case $word in
          --) literal=1 ;;
          --update) update=1 ;;
          --force) force=1 ;;
          --*) ;;
          -*)
            [[ $word == *u* ]] && update=1
            [[ $word == *f* ]] && force=1
            ;;
          *) specs+=("$word") ;;
        esac
      fi
    done
    [ ${#specs[@]} -gt 0 ] || specs=(:/)
    tracked+=("${specs[@]}")
    if [ -n "$force" ]; then
      forced+=("${specs[@]}")
    elif [ -z "$update" ]; then
      untracked+=("${specs[@]}")
    fi
  done < <(printf '%s\n' "$cmd" | tr ';&|()' '\n' | grep -E '^[[:space:]]*git[[:space:]]+add[[:space:]]')
  set +f
  # One git call each, however many `git add` lines the command holds.
  [ ${#tracked[@]} -eq 0 ] || changed "${tracked[@]}"
  [ ${#untracked[@]} -eq 0 ] || git ls-files -z --others --exclude-standard -- "${untracked[@]}" 2>/dev/null
  [ ${#forced[@]} -eq 0 ] || git ls-files -z --others -- "${forced[@]}" 2>/dev/null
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
  if IFS= read -r file < <(git diff --cached --name-only -z 2>/dev/null | listed_env_files); then
    deny "$file is staged: .env files hold secrets and stay out of git."
  fi
  if IFS= read -r file < <(would_commit | listed_env_files); then
    deny "$file would be committed: .env files hold secrets and stay out of git."
  fi
fi

exit 0
