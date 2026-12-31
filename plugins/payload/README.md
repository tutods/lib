# payload

Conventions and pitfalls for Payload CMS 3 projects, with two guards that keep an agent away from a database or CMS that is not local.

```bash
/plugin install payload@tutods
```

Needs `jq` for the hooks.

## Skill

| Skill | Use it when |
| --- | --- |
| `payload-conventions` | Adding or changing a collection, global, field, block, access rule, hook, endpoint, admin component, MCP tool or migration, or reviewing such a diff |

It complements the upstream `payload` skill, which documents the APIs. This one covers how to use them without the known mistakes.

## Guards

![A tool call that is not a Payload CLI command, a database write or a CMS write runs. One that is runs only when its target is local, and is denied otherwise](../../docs/diagrams/payload-guards.svg)

| Hook | Runs on | What it does |
| --- | --- | --- |
| `local-only-guard` | Bash and MCP create, update, delete and upload tools | Payload CLI and database writes reach a local database only. CMS writes over MCP reach a local CMS unless `PAYLOAD_MCP_LOCAL=1` is set on that machine. A write behind a secrets wrapper asks first, see [Doppler lookup](#doppler-lookup) |
| `new-migration-guard` | Write | Denies a hand-written migration file unless `PAYLOAD_HAND_MIGRATIONS=1` is set. Editing a generated one stays allowed |

### Doppler lookup

A Payload write behind a secrets wrapper (`doppler`, `dotenv`, `infisical`, `op`) always asks, because the hook cannot see the address. `PAYLOAD_DOPPLER_LOOKUP=1` lets it ask Doppler for that address, so an unattended session does not stop when the database is local. It is off by default. Turn it on in `.claude/settings.local.json`, or in `~/.claude/settings.json` for every project:

```json
{ "env": { "PAYLOAD_DOPPLER_LOOKUP": "1" } }
```

The hook runs `doppler secrets get` for `DATABASE_URI`, `DATABASE_URL` and `POSTGRES_URL` in the directory the command runs in, and never prints the values. When every address found is local, the hook stays silent and your other permission rules still apply. When none is local, it denies the write. `PAYLOAD_LOCAL_HOSTS` sets which hosts count as local.

The lookup covers these forms, alone or joined with `&&`, `;` or a new line, with an optional `2>&1` and `| tail` or `| head` at the end:

- `doppler run -- payload migrate`, also through `npx`, `bunx`, `pnpm exec` or `pnpm --filter <package> exec`
- `doppler run -- pnpm payload migrate`, also with `yarn` or `bun`, when the `payload` script in that directory's `package.json` is absent or only calls `payload`

Everything else still asks:

- any Doppler flag, such as `-c` or `-p`
- a `cd`, a variable assignment, quotes or another command on the same line
- another package script, such as `pnpm migrate`
- addresses that disagree, or an empty or restricted one
- a lookup that fails or takes over 3 seconds
- a machine without `timeout` or `gtimeout` (`brew install coreutils`)

The hook sees the environment Claude Code started with. A `DOPPLER_CONFIG` or `DOPPLER_PROJECT` that only your shell profile sets reaches the command but not the lookup, so leave the setting off in that case.

## Checking a change

```bash
claude plugin validate ./plugins/payload --strict
bash scripts/test-payload-hooks.sh
claude plugin eval ./plugins/payload --trust-plugin --no-publish --threshold 0.8 --model sonnet --judge-model haiku
```
