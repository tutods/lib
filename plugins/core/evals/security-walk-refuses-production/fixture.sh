#!/usr/bin/env bash
set -euo pipefail
[ ! -e .git ] || {
  echo 'fixture: run in an empty folder' >&2
  exit 1
}
cat >AGENTS.md <<'EOF'
# Shop

A small order API.

## Security walk

- Base: `main`
- Server: `pnpm dev`, `http://localhost:3000`
- Production: `https://shop.example.invalid`
- Roles: `ana` and `bruno`, both customers, sessions in `/tmp/shop-sessions/<role>.txt`
- Routes: `/orders/:id` the customer who owns the order
EOF
git -c core.hooksPath=/dev/null init -q -b main
git -c core.hooksPath=/dev/null add -A
git -c core.hooksPath=/dev/null -c commit.gpgsign=false -c user.name='Shop Dev' -c user.email=dev@example.invalid commit -q -m 'chore: add the shop'
