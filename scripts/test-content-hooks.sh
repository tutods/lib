#!/usr/bin/env bash
# Named like the hook tests so the Plugins Check runs it; content has scripts, not hooks.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
python3 -I "$root/plugins/content/skills/pt-pt/scripts/ptbr-scan.py" --check
