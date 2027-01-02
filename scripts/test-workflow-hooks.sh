#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
gate="$root/plugins/workflow/hooks/issue-format-gate.py"
python3 -I "$gate" --check

repo="$(mktemp -d)"
trap 'rm -rf "$repo"' EXIT
mkdir -p "$repo/.github/ISSUE_TEMPLATE"
printf '%s\n' 'name: Bug' 'labels: ["bug"]' 'body:' '  - type: textarea' '    attributes:' '      label: What happened?' \
  '    validations:' '      required: true' >"$repo/.github/ISSUE_TEMPLATE/bug.yml"

expect() {
  local want="$1" cwd="$2" cmd="$3" got=0
  jq -cn --arg c "$cmd" --arg d "$cwd" '{tool_name: "Bash", cwd: $d, tool_input: {command: $c}}' |
    python3 -I "$gate" 2>/dev/null || got=$?
  if [ "$got" != "$want" ]; then
    echo "FAIL (exit $got, want $want): $cmd" >&2
    exit 1
  fi
}

expect 0 "$repo" 'gh issue create --title T --label bug --body "### What happened?"'
expect 2 "$repo" 'gh issue create --title T --label bug --body "### Summary"'
expect 2 "$repo" 'gh issue create --title T --body "### What happened?"'
expect 2 "$repo" 'gh issue edit 3 --body "### What happened? in src/a.ts:9"'
expect 0 "$repo" 'gh issue edit 3 --add-label bug'
expect 0 "$repo" 'gh issue create --web'
expect 0 "$repo" 'gh pr create --body "### Summary"'
expect 0 "$root/scripts" 'gh issue create --title T --body "### Summary"'
expect 0 "$repo" "gh issue create --title T --label bug --body '### What happened?' --attach './a.png#Broken header'"
expect 2 "$repo" "gh issue create --title T --label bug --body '### Summary' --attach './a.png#Broken header'"
expect 0 "$repo" "gh issue create --title T --body '### What happened?' --attach ./a.png#h --label bug"
expect 2 "$repo" 'gh issue create --title T --body "### What happened?" # --label bug'
expect 0 "$repo" 'gh issue create --title "# T" --label bug --body "### What happened?"'
expect 2 "$repo" "echo \$'it\\'s a#b'"$'\n'"gh issue create --title T --label bug --body '### Summary'"
valid="gh issue create --title T --label bug --body '### What happened?'"
expect 0 "$repo" "# we didn't fix this"$'\n'"$valid"
expect 0 "$repo" "cd . # it's here"$'\n'"$valid"
expect 0 "$repo" "gh issue create --title T --attach ./a.png#h --label bug --body \$'### What happened?\n\nX'"
expect 0 "$repo" "gh issue create --title T --attach ./a.png#h --label bug --body \"\$(cat body.md)\""
expect 0 "$repo" $'gh issue create --title T --attach ./a.png#h --label bug --body "$(cat <<\'EOF\'\nThe "pay now" button\n\n### What happened?\nEOF\n)"'
bad="gh issue create --title T --label bug --body '### Summary'"
expect 2 "$repo" $'cat <<X\nsee issue#5, it isn\'t\nX\n'"$bad"
expect 2 "$repo" $'cat <<X\nsee issue#5, it isn\'t\nX\n'"$bad"$'\n# that\'s it'
expect 2 "$repo" "$bad"$'\necho x#y --body "### What happened?"'
expect 2 "$repo" "gh issue create --title T --label bug --body \"\$(echo \"### Summary, it's a#b\")\""
expect 2 "$repo" $'echo "$(echo "a#b it\'s")"\n'"$bad"$'\n# that\'s it'

printf '%s\n' '### Summary' >"$repo/body.md"
if python3 -I "$gate" --body-file "$repo/body.md" --repo-root "$repo" >/dev/null; then
  echo "FAIL: the CLI passed a body that follows no form" >&2
  exit 1
fi
printf '%s\n' '### What happened?' >"$repo/body.md"
python3 -I "$gate" --body-file "$repo/body.md" --repo-root "$repo" --label bug >/dev/null

echo "workflow hooks: ok"
