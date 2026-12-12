#!/usr/bin/env bash
# PreToolUse(Bash|EnterWorktree): when Orca or wt manages worktrees, block raw git worktree and the built-in EnterWorktree.
# No `set -e`: every failure path must exit 0 (allow).
set -uo pipefail

git_wt='git([[:space:]]+-C[[:space:]]+[^[:space:]]+)?[[:space:]]+worktree[[:space:]]+(add|remove|move)'

if [ -n "${ORCA_CLI_COMMAND:-}${ORCA_TERMINAL_HANDLE:-}" ]; then
  reason="Inside Orca: create, open or remove worktrees only with orca worktree create|activate|rm, then continue the task in that worktree."
  pattern="$git_wt|(^|[;&|(])[[:space:]]*wt[[:space:]]+(switch.*[[:space:]](-c|--create)([[:space:]=]|$)|remove)"
elif command -v wt >/dev/null 2>&1; then
  reason="wt is installed: use wt switch --create <branch>, wt list and wt remove. Never git worktree or EnterWorktree."
  pattern=$git_wt
else
  exit 0
fi

input=$(cat)
tool=$(jq -r '.tool_name // ""' <<<"$input" 2>/dev/null) || exit 0
if [ "$tool" != EnterWorktree ]; then
  cmd=$(jq -r '.tool_input.command // ""' <<<"$input" 2>/dev/null) || exit 0
  printf '%s' "$cmd" | grep -Eq "$pattern" || exit 0
fi

jq -cn --arg r "$reason" '{hookSpecificOutput: {hookEventName: "PreToolUse", permissionDecision: "deny", permissionDecisionReason: $r}}'
exit 0
