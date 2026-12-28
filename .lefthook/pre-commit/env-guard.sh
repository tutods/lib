#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C
shopt -s nocasematch

env_files() {
  local path
  while IFS= read -r -d '' path; do
    case "/$path" in
      */.env/* | */.env.*/*) ;;
      */.env.example | */.env.sample | */.env.template) continue ;;
      */.env | */.env.*) ;;
      *) continue ;;
    esac
    printf '%s\n' "$path"
  done
}

found=$(git -c diff.relative=false diff --cached --name-only -z --diff-filter=d | env_files)
[ -z "$found" ] && exit 0
printf '.env files hold secrets and stay out of git. Unstage them with git restore --staged:\n%s\n' "$found"
exit 1
