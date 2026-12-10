#!/usr/bin/env bash
# SessionStart: print the must-hold rules digest; Claude Code adds stdout to the session context.
set -euo pipefail

cat "${CLAUDE_PLUGIN_ROOT}/hooks/digest.md"
