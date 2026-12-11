#!/usr/bin/env bash
# PreToolUse(Write): block creating a Payload migration by hand. Editing a generated one stays allowed.
# PAYLOAD_HAND_MIGRATIONS=1: allow it, for a repo that writes migrations by hand on purpose.
# No `set -e`: every failure path must exit 0 (allow).
set -uo pipefail

[ "${PAYLOAD_HAND_MIGRATIONS:-}" = 1 ] && exit 0

file=$(jq -r '.tool_input.file_path // ""' 2>/dev/null) || exit 0
[[ $file =~ /migrations/[0-9]{8}_[0-9]{6}[^/]*\.ts$ ]] || exit 0
[ -e "$file" ] && exit 0

jq -cn '{hookSpecificOutput: {hookEventName: "PreToolUse", permissionDecision: "deny", permissionDecisionReason: "Do not write a migration from scratch. Generate it with `payload migrate:create <name>`, then edit the result if needed."}}'
