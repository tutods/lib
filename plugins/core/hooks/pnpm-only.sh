#!/usr/bin/env bash
# PreToolUse(Bash): in a repo whose package.json pins pnpm via `packageManager`, block npm and yarn dependency commands.
# No `set -e`: every failure path must exit 0 (allow).
set -uo pipefail

cmd=$(jq -r '.tool_input.command // ""' 2>/dev/null) || exit 0

printf '%s' "$cmd" | grep -Eq '(^|[;&|(])[[:space:]]*(npm|yarn)([[:space:]]+(install|i|ci|add|remove|uninstall|update|upgrade|link|dedupe))?[[:space:]]*($|[;&|)]|[[:space:]]+(install|i|ci|add|remove|uninstall|update|upgrade|link|dedupe)([[:space:]]|$))' || exit 0

root=$(git rev-parse --show-toplevel 2>/dev/null) || exit 0
jq -e '(.packageManager // "") | startswith("pnpm@")' "$root/package.json" >/dev/null 2>&1 || exit 0

jq -cn '{hookSpecificOutput: {hookEventName: "PreToolUse", permissionDecision: "deny", permissionDecisionReason: "This repo pins pnpm in package.json packageManager. Use pnpm, never npm or yarn."}}'
exit 0
