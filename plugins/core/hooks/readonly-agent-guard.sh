#!/usr/bin/env bash
# PreToolUse(Bash): the read-only review agents (reviewer, closing-reviewer, ui-walker) never change the repo or the PR. Their "never edits" rule is prose; this makes it a block.
# Needs `agent_type` in the hook input. Without it (main session, or a Claude Code that does not send the field) every command is allowed, so check in a live run that the field arrives. No `set -e`: every failure path must exit 0.
set -uo pipefail

input=$(cat) || exit 0
agent=$(printf '%s' "$input" | jq -r '.agent_type // ""' 2>/dev/null) || exit 0
case "${agent##*:}" in
  reviewer | closing-reviewer | ui-walker) ;;
  *) exit 0 ;;
esac

cmd=$(printf '%s' "$input" | jq -r '.tool_input.command // ""' 2>/dev/null) || exit 0
[ -n "$cmd" ] || exit 0

deny() {
  jq -cn --arg r "$1" \
    '{hookSpecificOutput: {hookEventName: "PreToolUse", permissionDecision: "deny", permissionDecisionReason: $r}}' 2>/dev/null
  exit 0
}

segment_start='(^|[;&|(`]|\$\()[[:space:]]*((env|command|sudo|nohup|time)[[:space:]]+)*'

if printf '%s' "$cmd" | grep -Eq "${segment_start}git[[:space:]]+(-[Cc][[:space:]]+[^[:space:]]+[[:space:]]+)*(add|am|apply|branch[[:space:]]+-[dDmM]|checkout|cherry-pick|clean|commit|merge|mv|pull|push|rebase|reset|restore|revert|rm|switch|tag[[:space:]]+[^-])([[:space:]]|$)"; then
  deny "This agent is read-only: no git command that changes the working tree, the index, a branch or a remote."
fi

# `git stash` alone saves, `git stash list` and `git worktree list` read.
if printf '%s' "$cmd" | grep -Eq "${segment_start}git[[:space:]]+(-[Cc][[:space:]]+[^[:space:]]+[[:space:]]+)*(stash([[:space:]]*($|[;&|)])|[[:space:]]+(push|pop|apply|drop|clear|save|create|store)([[:space:]]|$))|worktree[[:space:]]+(add|remove|move|prune|lock|unlock|repair)([[:space:]]|$))"; then
  deny "This agent is read-only: no git command that changes the working tree, the index, a branch or a remote."
fi

if printf '%s' "$cmd" | grep -Eq "${segment_start}gh[[:space:]]+(pr[[:space:]]+(comment|create|edit|merge|ready|close|reopen|review)|issue[[:space:]]+(comment|create|edit|close)|api[[:space:]]+[^;&|]*(-X|--method)[[:space:]]*(POST|PUT|PATCH|DELETE))"; then
  deny "This agent is read-only: the conductor posts to the pull request, never a reviewer or walker."
fi

# `gh api` posts as soon as it carries a field or an input file, with no `-X`. An explicit GET and a GraphQL query stay reads.
while IFS= read -r call; do
  [ -n "$call" ] || continue
  printf '%s' "$call" | grep -Eq '(^|[[:space:]])(-[fF]|--field|--raw-field|--input)' || continue
  printf '%s' "$call" | grep -Eq '(-X|--method)[[:space:]=]*GET' && continue
  if printf '%s' "$call" | grep -Eq 'api[[:space:]]+graphql([[:space:]]|$)' && ! printf '%s' "$call" | grep -iq 'mutation'; then
    continue
  fi
  deny "This agent is read-only: the conductor posts to the pull request, never a reviewer or walker."
done <<EOF
$(printf '%s' "$cmd" | grep -Eo "${segment_start}gh[[:space:]]+api[[:space:]][^;&|]*")
EOF

if printf '%s' "$cmd" | grep -Eq "${segment_start}(rm|mv|cp|mkdir|touch|chmod|ln|truncate|install|tee)[[:space:]]|sed[[:space:]]+(-[a-zA-Z]*i|--in-place)|perl[[:space:]]+-[a-zA-Z]*i"; then
  # Writes under a temporary directory (screenshots, scratch files) stay allowed.
  if ! printf '%s' "$cmd" | grep -Eq '(^|[[:space:]])(/tmp/|/private/tmp/|/var/folders/|\$TMPDIR|\$\{TMPDIR\})'; then
    deny "This agent is read-only: no command that creates, moves, edits or deletes a file outside a temporary directory."
  fi
fi

if printf '%s' "$cmd" | grep -Eq "${segment_start}(curl|wget|http|https|xh)[[:space:]]([^;&|]*[[:space:]])?(-X[[:space:]]*(POST|PUT|PATCH|DELETE)|--request[[:space:]=]+(POST|PUT|PATCH|DELETE)|-d[[:space:]=]*[^[:space:]]|--data[a-z-]*|-F[[:space:]]*[^[:space:]]|--form[a-z-]*|-T[[:space:]]|--upload-file|--post-data|--post-file|--method[[:space:]=]+(POST|PUT|PATCH|DELETE))"; then
  deny "This agent is read-only: no request that sends data (POST, PUT, PATCH, DELETE, form or file upload)."
fi

# Redirects: /dev/null, file descriptors and temporary directories are fine, any other target writes a file.
while IFS= read -r target; do
  case "$target" in
    '' | '&'* | /dev/null | /tmp/* | /private/tmp/* | /var/folders/* | '$TMPDIR'* | '${TMPDIR}'*) ;;
    *) deny "This agent is read-only: a redirect writes $target. Write only under a temporary directory." ;;
  esac
done < <(printf '%s' "$cmd" | grep -Eo '[0-9]*>>?[[:space:]]*[^[:space:];&|)]*' | sed -E 's/^[0-9]*>>?[[:space:]]*//')

exit 0
