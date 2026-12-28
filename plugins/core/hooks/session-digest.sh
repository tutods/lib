#!/usr/bin/env bash
# SessionStart: print the must-hold rules digest; Claude Code adds stdout to the session context.
set -euo pipefail

cat "${CLAUDE_PLUGIN_ROOT}/hooks/digest.md"

command -v jq >/dev/null 2>&1 || echo "- Warning: jq is not installed, so the guard hooks allow every call unchecked. Tell the user to install jq."

root=$(git rev-parse --show-toplevel 2>/dev/null || pwd)
if command -v graphify >/dev/null 2>&1 && [ -f "$root/graphify-out/graph.json" ]; then
  echo "- Graph: graphify is set up here. Answer structural questions (what calls X, what a change reaches, how A connects to B) with graphify affected, explain or path before searching; a one-symbol lookup stays on rg."
fi
if [ -n "${ORCA_CLI_COMMAND:-}${ORCA_TERMINAL_HANDLE:-}" ]; then
  create="orca worktree create"
  remove="orca worktree rm"
  if command -v wt >/dev/null 2>&1; then create="$create or wt switch --create" remove="wt -C <path> remove"; fi
  echo "- Worktrees: inside Orca. Create them with $create, open one with orca worktree activate, then continue the task in that worktree. Remove one with $remove. Never git worktree or EnterWorktree."
elif command -v wt >/dev/null 2>&1; then
  echo "- Worktrees: use wt (wt switch --create <branch>, wt list, wt remove), never git worktree or EnterWorktree."
fi
