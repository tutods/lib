#!/usr/bin/env bash
# SessionStart: print the must-hold rules digest; Claude Code adds stdout to the session context.
set -euo pipefail

cat "${CLAUDE_PLUGIN_ROOT}/hooks/digest.md"

root=$(git rev-parse --show-toplevel 2>/dev/null || pwd)
if command -v graphify >/dev/null 2>&1 && [ -f "$root/graphify-out/graph.json" ]; then
  echo "- Graph: graphify is set up here. Answer structural questions (what calls X, what a change reaches, how A connects to B) with graphify affected, explain or path before searching; a one-symbol lookup stays on rg."
fi
if [ -n "${ORCA_CLI_COMMAND:-}${ORCA_TERMINAL_HANDLE:-}" ]; then
  echo "- Worktrees: inside Orca. Create, open or remove them only with orca worktree create|activate|rm, then continue the task in that worktree."
elif command -v wt >/dev/null 2>&1; then
  echo "- Worktrees: use wt (wt switch --create <branch>, wt list, wt remove), never git worktree or EnterWorktree."
fi
